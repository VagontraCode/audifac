import 'dart:async';
import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../../models/ab_loop.dart';
import '../../models/song.dart';
import 'browse_tree.dart';
import 'queue_logic.dart';

/// Starts the background audio service. Call once, before `runApp`.
Future<AudifacAudioHandler> initAudioHandler() {
  return AudioService.init(
    builder: AudifacAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.gtongfa.audifac.playback',
      androidNotificationChannelName: 'Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      artDownscaleWidth: 512,
      artDownscaleHeight: 512,
    ),
  );
}

/// Playback somewhere else (a TV / speaker) that the handler hands its
/// controls to while it's active.
abstract class RemotePlayback {
  bool get playing;
  Duration get position;
  AudioProcessingState get processingState;
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> skipToNext();
  Future<void> skipToPrevious();
  Future<void> skipToIndex(int index);

  /// 0–1 on top of the device's own volume (a fade, 1 = untouched).
  Future<void> setFade(double volume);
}

/// The single source of truth for playback.
///
/// The UI, the media notification, the lock screen and headset/Bluetooth
/// buttons all go through this handler. It wraps `just_audio` so the engine
/// can be swapped without touching the UI.
class AudifacAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  AudifacAudioHandler() {
    _init();
  }

  final _player = AudioPlayer();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _errors = StreamController<String>.broadcast();
  var _shuffleOrder = QueueShuffleOrder();

  /// The phone player's position, or the TV's while casting (as often as its
  /// controller polls it). Only runs while someone listens.
  Stream<Duration> get positionStream => Stream.multi((out) {
        final phone = _player.positionStream.listen((p) {
          if (_remote == null) out.add(p);
        });
        final remote = _remotePositions.stream.listen(out.add);
        out.onCancel = () {
          phone.cancel();
          remote.cancel();
        };
      });
  final _remotePositions = StreamController<Duration>.broadcast();

  /// Where playback is: on the TV while casting.
  Duration get position => _remote?.position ?? _player.position;

  /// Playback on a TV / speaker (casting): the controls, the notification,
  /// headset buttons and the sleep timer act on it instead of the phone.
  RemotePlayback? _remote;

  /// True while casting.
  bool get isRemote => _remote != null;

  /// Hands playback to [remote] (null: back to the phone). Pause the phone first.
  void attachRemote(RemotePlayback? remote) {
    _remote = remote;
    _remotePositions.add(position);
    _broadcastState();
  }

  /// The remote's state changed (its controller polls it).
  void remoteChanged() {
    final remote = _remote;
    if (remote == null) return;
    _remotePositions.add(remote.position);
    _broadcastState();
  }

  /// Current item's length, when known.
  Duration? get duration => _player.duration;

  /// Index of the current item in the source order.
  int? get currentIndex => _player.currentIndex;

  /// Playback speed (pitch kept).
  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed.clamp(0.5, 3.0).toDouble());

  double get speed => _player.speed;

  /// Player volume (0–1), used for fades; the DSP gain is separate.
  Future<void> setVolume(double volume) {
    final v = volume.clamp(0, 1).toDouble();
    // Casting: a fade on top of the TV's own volume (sleep timer).
    return _remote?.setFade(v) ?? _player.setVolume(v);
  }

  double get volume => _player.volume;

  /// Human-readable messages about tracks that could not be played.
  Stream<String> get errors => _errors.stream;

  /// Sequence indices in the order they will play.
  List<int> get playOrder => _player.shuffleModeEnabled
      ? List.of(_player.shuffleIndices)
      : List.generate(queue.value.length, (i) => i);

  Future<void> _init() async {
    final session = await AudioSession.instance;
    // Music profile: pauses on calls, ducks for notifications, and just_audio
    // pauses automatically when headphones are unplugged.
    await session.configure(const AudioSessionConfiguration.music());

    _subscriptions.addAll([
      _player.playbackEventStream.listen((_) => _broadcastState(), onError: (_) {}),
      _player.playingStream.listen((_) => _broadcastState()),
      _player.shuffleModeEnabledStream.listen((_) => _broadcastState()),
      _player.shuffleIndicesStream.listen((_) => _broadcastState()),
      _player.loopModeStream.listen((_) => _broadcastState()),
      _player.speedStream.listen((_) => _broadcastState()),
      _player.currentIndexStream.listen(_onCurrentIndexChanged),
      _player.processingStateStream.listen(_onProcessingState),
      _player.playingStream.listen((playing) {
        if (playing) _idleStop?.cancel();
      }),
      _player.durationStream.listen(_onDurationChanged),
      _player.errorStream.listen(_onError),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Public API used by the UI

  /// Replaces the queue with [songs] and starts playing.
  Future<void> playSongs(
    List<Song> songs, {
    int startIndex = 0,
    bool shuffle = false,
    bool albumShuffle = false,
  }) async {
    if (songs.isEmpty) return;
    var start = shuffle ? Random().nextInt(songs.length) : startIndex;
    if (shuffle && (albumShuffle || _keepAlbumsTogether)) {
      // Albums start from their first track.
      start = songs.indexWhere((s) => s.albumId == songs[start].albumId);
    }
    await _load(songs, index: start, shuffle: shuffle, albumShuffle: albumShuffle);
    _queueStarts.add(songs[_player.currentIndex ?? start]);
    unawaited(_player.play());
  }

  final _queueStarts = StreamController<Song>.broadcast();

  /// The first song each time the user starts a new queue (not restores,
  /// not "play next"). Used to offer an EQ preset choice.
  Stream<Song> get queueStarts => _queueStarts.stream;

  /// Loads a previously saved queue without starting playback.
  Future<void> restoreSession(
    List<Song> songs, {
    required int index,
    required Duration position,
    required bool shuffle,
    required AudioServiceRepeatMode repeat,
  }) async {
    if (songs.isEmpty) return;
    await _load(songs, index: index, position: position, shuffle: shuffle);
    await setRepeatMode(repeat);
  }

  /// Inserts [songs] right after the current track.
  Future<void> playNext(List<Song> songs) => _insert(songs, InsertPlacement.afterCurrent);

  /// Appends [songs] to the end of the queue.
  Future<void> addToQueue(List<Song> songs) => _insert(songs, InsertPlacement.end);

  Future<void> removeFromQueue(int index) async {
    final items = queue.value;
    if (index < 0 || index >= items.length || index == _player.currentIndex) return;
    await _player.removeAudioSourceAt(index);
    queue.add([...items]..removeAt(index));
  }

  /// A song's file was deleted: takes every copy out of the queue, moving on
  /// to the next song first if it's the one playing (stops if none is left).
  Future<void> removeSong(int songId) async {
    bool isIt(MediaItem item) => item.extras?['songId'] == songId;
    final items = queue.value;
    final current = _player.currentIndex;
    if (current != null && current < items.length && isIt(items[current])) {
      if (!_player.hasNext || items.every(isIt)) return stop();
      await _player.seekToNext();
    }
    for (var i = queue.value.length - 1; i >= 0; i--) {
      if (isIt(queue.value[i])) await removeFromQueue(i);
    }
  }

  /// Replaces everything after the current track with [songs] (a soirée
  /// reshaped live, a guest's song spread in). The current track plays on
  /// untouched.
  ///
  /// Only what changed is swapped: the songs that stay the same at the start
  /// and end of what's coming are kept. Above all the next song, which the
  /// player may already be reading near the end of this one (gapless or a
  /// crossfade): removing it would reset the audio and cut this song's end.
  Future<void> replaceUpcoming(List<Song> songs) async {
    final items = queue.value;
    final current = _player.currentIndex;
    if (current == null || items.isEmpty) return playSongs(songs);
    final wanted = songs.map(_toMediaItem).toList();
    final edit = upcomingEdit(items.sublist(current + 1).map((i) => i.id).toList(), wanted.map((i) => i.id).toList());
    final from = current + 1 + edit.keepStart;
    final removeEnd = items.length - edit.keepEnd;
    if (from < removeEnd) await _player.removeAudioSourceRange(from, removeEnd);
    final inserted = wanted.sublist(edit.keepStart, wanted.length - edit.keepEnd);
    if (inserted.isNotEmpty) await _player.insertAudioSources(from, [for (final item in inserted) _source(item)]);
    queue.add([...items.sublist(0, from), ...inserted, ...items.sublist(removeEnd)]);
  }

  /// Moves a queue item; [to] is the index after removal (as given by
  /// `ReorderableListView.onReorderItem`).
  Future<void> moveInQueue(int from, int to) async {
    final items = queue.value;
    if (from == to || from < 0 || from >= items.length) return;
    final target = to.clamp(0, items.length - 1);
    await _player.moveAudioSource(from, target);
    queue.add(moveItem(items, from, target));
  }

  Future<void> togglePlayPause() => (_remote?.playing ?? _player.playing) ? pause() : play();

  Future<void> toggleShuffle() => setShuffleMode(
        _player.shuffleModeEnabled ? AudioServiceShuffleMode.none : AudioServiceShuffleMode.all,
      );

  Future<void> cycleRepeat() =>
      setRepeatMode(nextRepeatMode(playbackState.value.repeatMode));

  // ---------------------------------------------------------------------------
  // BaseAudioHandler overrides (also triggered by notification & headset)

  @override
  Future<void> play() => _remote?.play() ?? _player.play();

  @override
  Future<void> pause() => _remote?.pause() ?? _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) => _remote?.seek(position) ?? _player.seek(position);

  @override
  Future<void> skipToNext() => _remote?.skipToNext() ?? _player.seekToNext();

  /// Restarts the current track if more than 3 s in, like most players.
  @override
  Future<void> skipToPrevious() async {
    if (_remote case final remote?) return remote.skipToPrevious();
    if (_player.position > const Duration(seconds: 3) || !_player.hasPrevious) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  /// Goes to [index] / [position] without starting playback (casting keeps
  /// the local queue in step with the TV this way).
  Future<void> moveTo(int index, [Duration position = Duration.zero]) async {
    if (index < 0 || index >= queue.value.length) return;
    await _player.seek(position, index: index);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    if (_remote case final remote?) return remote.skipToIndex(index);
    await _player.seek(Duration.zero, index: index);
    if (!_player.playing) unawaited(_player.play());
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode != AudioServiceShuffleMode.none;
    if (enabled) await _player.shuffle();
    await _player.setShuffleModeEnabled(enabled);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) {
    return _player.setLoopMode(switch (repeatMode) {
      AudioServiceRepeatMode.none => LoopMode.off,
      AudioServiceRepeatMode.one => LoopMode.one,
      AudioServiceRepeatMode.all || AudioServiceRepeatMode.group => LoopMode.all,
    });
  }

  @override
  Future<void> onTaskRemoved() async {
    if (!_player.playing) await stop();
  }

  /// Stops and forgets the queue: the mini player and the notification go
  /// away (swipe the mini player down).
  Future<void> dismiss() async {
    _idleStop?.cancel();
    await stop();
    queue.add(const []);
    mediaItem.add(null);
  }

  /// Fires when the last song of the queue has finished (not with repeat on:
  /// then the queue never ends).
  Stream<void> get queueEnded => _queueEnded.stream;
  final _queueEnded = StreamController<void>.broadcast();

  /// How long the notification stays after the queue ended, if nothing plays.
  static const idleStopAfter = Duration(minutes: 10);
  Timer? _idleStop;

  void _onProcessingState(ProcessingState state) {
    if (state != ProcessingState.completed) return;
    // Back to the start of the last song, paused: one tap replays it.
    unawaited(() async {
      await _player.pause();
      await _player.seek(Duration.zero);
    }());
    _queueEnded.add(null);
    _idleStop?.cancel();
    _idleStop = Timer(idleStopAfter, () {
      if (!_player.playing) unawaited(stop());
    });
  }

  // ---------------------------------------------------------------------------
  // Internals

  Future<void> _load(
    List<Song> songs, {
    required int index,
    Duration position = Duration.zero,
    bool shuffle = false,
    bool albumShuffle = false,
  }) async {
    final items = songs.map(_toMediaItem).toList();
    queue.add(items);
    _shuffleOrder = QueueShuffleOrder();
    _applyAlbumShuffle(force: albumShuffle);

    await _player.setShuffleModeEnabled(false);
    await _player.setAudioSources(
      [for (final item in items) _source(item)],
      initialIndex: index.clamp(0, items.length - 1),
      initialPosition: position,
      shuffleOrder: _shuffleOrder,
    );
    if (shuffle) {
      await _player.shuffle();
      await _player.setShuffleModeEnabled(true);
    }
  }

  // ---------------------------------------------------------------------------
  // Media browsing (Android Auto, Assistant, other media apps)

  /// Set by the app whenever the library changes.
  BrowseTree? browseTree;

  @override
  Future<List<MediaItem>> getChildren(String parentMediaId, [Map<String, dynamic>? options]) async =>
      browseTree?.children(parentMediaId) ?? const [];

  @override
  Future<MediaItem?> getMediaItem(String mediaId) async {
    final hit = browseTree?.playable(mediaId);
    return hit == null ? null : _toMediaItem(hit.songs[hit.index]);
  }

  @override
  Future<void> playFromMediaId(String mediaId, [Map<String, dynamic>? extras]) async {
    final hit = browseTree?.playable(mediaId);
    if (hit == null) return;
    await playSongs(hit.songs, startIndex: hit.index, shuffle: hit.shuffle);
  }

  @override
  Future<void> playFromSearch(String query, [Map<String, dynamic>? extras]) async {
    final tree = browseTree;
    if (tree == null) return;
    // "Play music" with nothing specific: shuffle everything.
    final hits = query.trim().isEmpty ? tree.all : tree.search(query);
    if (hits.isEmpty) return;
    await playSongs(hits, shuffle: query.trim().isEmpty);
  }

  @override
  Future<List<MediaItem>> search(String query, [Map<String, dynamic>? extras]) async => [
        for (final s in browseTree?.search(query).take(BrowseTree.maxItems) ?? const <Song>[])
          MediaItem(id: '${BrowseTree.shuffleId}|song:${s.id}', title: s.title, artist: s.artist, album: s.album, playable: true),
      ];

  /// Shuffle keeps each album's tracks together and in order.
  bool get keepAlbumsTogether => _keepAlbumsTogether;
  bool _keepAlbumsTogether = false;
  set keepAlbumsTogether(bool value) {
    _keepAlbumsTogether = value;
    _applyAlbumShuffle();
  }

  void _applyAlbumShuffle({bool force = false}) {
    Object? albumOf(int i) {
      final items = queue.value;
      if (i >= items.length) return null;
      return items[i].extras?['albumId'];
    }

    _shuffleOrder.albumOf = (force || _keepAlbumsTogether) ? albumOf : null;
  }

  Future<void> _insert(List<Song> songs, InsertPlacement placement) async {
    if (songs.isEmpty) return;
    final items = queue.value;
    final current = _player.currentIndex;
    if (items.isEmpty || current == null) return playSongs(songs);

    final newItems = songs.map(_toMediaItem).toList();
    final at = placement == InsertPlacement.afterCurrent ? current + 1 : items.length;
    _shuffleOrder
      ..placement = placement
      ..currentIndex = current;
    await _player.insertAudioSources(
      at,
      [for (final item in newItems) _source(item)],
    );
    queue.add([...items]..insertAll(at, newItems));
  }

  MediaItem _toMediaItem(Song song) => MediaItem(
        // A CUE track: the file plus where the track starts (ids must differ).
        id: song.isCueTrack ? '${song.uri}#cue=${song.clipStart!.inMilliseconds}' : song.uri,
        title: song.title,
        artist: song.artist,
        album: song.album,
        duration: song.duration == Duration.zero ? null : song.duration,
        // The notification loads embedded artwork straight from an indexed
        // song's content:// URI via ContentResolver.loadThumbnail. Files
        // outside MediaStore have no such URI, so they get no notification art.
        artUri: song.isFile ? null : Uri.parse(song.uri),
        extras: {
          'songId': song.id,
          'albumId': song.albumId,
          if (!song.isFile) 'loadThumbnailUri': true,
          if (song.isCueTrack) ...{
            'uri': song.uri,
            'clipStartMs': song.clipStart!.inMilliseconds,
            'clipEndMs': ?song.clipEnd?.inMilliseconds,
          },
        },
      );

  /// What the player opens for [item]: the file, or the part of it a CUE
  /// track covers (ExoPlayer preloads the next part, so an album plays on).
  static AudioSource _source(MediaItem item) {
    final start = item.extras?['clipStartMs'] as int?;
    if (start == null) return AudioSource.uri(Uri.parse(item.id), tag: item);
    final end = item.extras?['clipEndMs'] as int?;
    return ClippingAudioSource(
      child: AudioSource.uri(Uri.parse(item.extras!['uri'] as String)),
      start: Duration(milliseconds: start),
      end: end == null ? null : Duration(milliseconds: end),
      tag: item,
    );
  }

  // ---------------------------------------------------------------------------
  // A–B repeat (enforced here, not in the UI, so it also loops in the background)

  AbLoop _abLoop = AbLoop.off;
  final _abLoopChanges = StreamController<AbLoop>.broadcast();
  StreamSubscription<Duration>? _abWatch;
  bool _abJumping = false;

  AbLoop get abLoop => _abLoop;
  Stream<AbLoop> get abLoopChanges => _abLoopChanges.stream;

  void setAbLoop(AbLoop loop) {
    if (loop == _abLoop) return;
    _abLoop = loop;
    _abLoopChanges.add(loop);
    _abWatch?.cancel();
    _abWatch = null;
    if (!loop.isLooping) return;
    // A fine position stream only while looping (20–50 ms: B is hit closely).
    _abWatch = _player
        .createPositionStream(steps: 1 << 20, minPeriod: const Duration(milliseconds: 20), maxPeriod: const Duration(milliseconds: 50))
        .listen((position) async {
      if (_abJumping || !_abLoop.shouldJump(position)) return;
      _abJumping = true;
      try {
        await _player.seek(_abLoop.a);
      } finally {
        _abJumping = false;
      }
    });
  }

  void _onCurrentIndexChanged(int? index) {
    final items = queue.value;
    if (index == null || index >= items.length) return;
    final item = items[index];
    if (!_abLoop.isOff && _abLoop.songId != item.extras?['songId']) setAbLoop(AbLoop.off);
    final cached = _artFiles[item.extras?['songId']];
    // Prefetched artwork: the song's details go out once, complete.
    mediaItem.add(cached == null ? item : _withArt(item, cached));
    _songStartedAt = DateTime.now();
    if (cached == null) unawaited(_attachArtworkFile(item));
    unawaited(_prefetchNextArtwork(index));
  }

  /// Artwork files resolved so far, by song id.
  final _artFiles = <int, Uri>{};
  DateTime _songStartedAt = DateTime.now();

  /// Media session updates reach Bluetooth headphones (AVRCP metadata and
  /// cover art) over the same link as the audio, and on many of them a
  /// mid-song update is heard as a short dropout: late artwork is kept for
  /// next time instead of being sent after this.
  static const _lateArtwork = Duration(seconds: 2);

  MediaItem _withArt(MediaItem item, Uri art) => item.copyWith(
        artUri: art,
        extras: {...?item.extras}..remove('loadThumbnailUri'),
      );

  /// Supplies a `file://` artwork image for the notification. Set by the app;
  /// covers songs whose artwork Android won't thumbnail (e.g. in Download) and
  /// files outside MediaStore.
  Future<Uri?> Function(int songId, int albumId)? artworkFileResolver;

  /// Resolves (and caches) a `file://` artwork image for [item].
  Future<Uri?> _resolveArtwork(MediaItem item) async {
    final resolver = artworkFileResolver;
    final songId = item.extras?['songId'] as int?;
    final albumId = item.extras?['albumId'] as int?;
    if (resolver == null || songId == null || albumId == null) return null;
    if (item.artUri?.scheme == 'file') return item.artUri;
    if (_artFiles[songId] case final cached?) return cached;
    final art = await resolver(songId, albumId);
    if (art != null) _artFiles[songId] = art;
    return art;
  }

  /// The current song's artwork, if it arrives early enough (see [_lateArtwork]).
  Future<void> _attachArtworkFile(MediaItem item) async {
    final art = await _resolveArtwork(item);
    if (art == null || mediaItem.value?.id != item.id) return;
    if (DateTime.now().difference(_songStartedAt) > _lateArtwork) return;
    mediaItem.add(_withArt(mediaItem.value!, art));
  }

  /// Gets the next song's artwork ready while this one plays.
  Future<void> _prefetchNextArtwork(int index) async {
    final order = playOrder;
    final pos = order.indexOf(index);
    if (pos < 0 || pos + 1 >= order.length) return;
    final next = order[pos + 1];
    final items = queue.value;
    if (next < items.length) await _resolveArtwork(items[next]);
  }

  /// MediaStore durations are sometimes missing/wrong; trust the decoder.
  void _onDurationChanged(Duration? duration) {
    final index = _player.currentIndex;
    final items = queue.value;
    if (duration == null || index == null || index >= items.length) return;
    if (items[index].duration == duration) return;

    final updated = items[index].copyWith(duration: duration);
    queue.add([...items]..[index] = updated);
    mediaItem.add(updated);
  }

  /// Unplayable/corrupt file: report it and skip instead of getting stuck.
  void _onError(PlayerException error) {
    final title = mediaItem.value?.title;
    // The title (empty when unknown); the UI words the message.
    _errors.add(title ?? '');
    if (_player.hasNext) {
      unawaited(_player.seekToNext().then((_) => _player.play()));
    } else {
      unawaited(_player.pause());
    }
  }

  void _broadcastState() {
    final remote = _remote;
    // Casting: the TV's state. "Playing" also keeps the media service in the
    // foreground, so Android doesn't freeze the app that feeds the TV.
    final playing = remote?.playing ?? _player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.skipToQueueItem,
          MediaAction.setShuffleMode,
          MediaAction.setRepeatMode,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: remote?.processingState ??
            switch (_player.processingState) {
              ProcessingState.idle => AudioProcessingState.idle,
              ProcessingState.loading => AudioProcessingState.loading,
              ProcessingState.buffering => AudioProcessingState.buffering,
              ProcessingState.ready => AudioProcessingState.ready,
              ProcessingState.completed => AudioProcessingState.completed,
            },
        playing: playing,
        updatePosition: remote?.position ?? _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: _player.currentIndex,
        shuffleMode: _player.shuffleModeEnabled
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
        repeatMode: switch (_player.loopMode) {
          LoopMode.off => AudioServiceRepeatMode.none,
          LoopMode.one => AudioServiceRepeatMode.one,
          LoopMode.all => AudioServiceRepeatMode.all,
        },
      ),
    );
  }

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _errors.close();
    await _abWatch?.cancel();
    await _abLoopChanges.close();
    _idleStop?.cancel();
    await _queueEnded.close();
    await _player.dispose();
  }
}
