import 'dart:async';
import 'dart:typed_data';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/crossfade.dart';
import '../models/loudness.dart';
import '../models/song.dart';
import 'eq_providers.dart';
import 'library_providers.dart';
import 'playback_memory_provider.dart';
import 'player_providers.dart';
import 'user_data_providers.dart';
import 'waveform_provider.dart';

final volumeMatchingProvider = NotifierProvider<VolumeMatchingNotifier, VolumeMatching>(VolumeMatchingNotifier.new);

class VolumeMatchingNotifier extends Notifier<VolumeMatching> {
  static const key = 'volume';

  @override
  VolumeMatching build() => VolumeMatching.decode(ref.read(bootstrapProvider).values[key]);

  void set(VolumeMatching next) {
    state = next;
    ref.read(databaseProvider).setValue(key, next.encode());
  }
}

/// Library-wide loudness analysis progress (Settings → Volume matching).
class LoudnessScanStatus {
  const LoudnessScanStatus({this.done = 0, this.total = 0});

  final int done;
  final int total;

  bool get running => done < total;
}

final loudnessScanStatusProvider =
    NotifierProvider<LoudnessScanStatusNotifier, LoudnessScanStatus>(LoudnessScanStatusNotifier.new);

class LoudnessScanStatusNotifier extends Notifier<LoudnessScanStatus> {
  @override
  LoudnessScanStatus build() => const LoudnessScanStatus();

  void set(LoudnessScanStatus status) => state = status;
}

/// ReplayGain tags / R128 measurements by file location. Upcoming songs are
/// analysed on their own while volume matching is on; the whole library only
/// when asked.
final loudnessProvider = NotifierProvider<LoudnessNotifier, Map<String, LoudnessInfo>>(LoudnessNotifier.new);

class LoudnessNotifier extends Notifier<Map<String, LoudnessInfo>> {
  /// Waiting files, the next one first.
  final _todo = <Song>[];
  bool _running = false;

  // Library pass bookkeeping (for the progress line).
  int _libraryTotal = 0;
  int _libraryDone = 0;

  @override
  Map<String, LoudnessInfo> build() => ref.read(bootstrapProvider).loudness;

  bool isKnown(Song song) => state[song.location]?.describes(song) ?? false;

  /// Analyses [songs] before anything else waiting (the upcoming tracks).
  void prioritise(List<Song> songs) {
    final missing = songs.where((s) => !isKnown(s)).toList();
    if (missing.isEmpty) return;
    final ids = {for (final s in missing) s.location};
    _todo
      ..removeWhere((s) => ids.contains(s.location))
      ..insertAll(0, missing);
    _pump();
  }

  /// Every library song not analysed yet.
  void analyseLibrary() {
    final missing = ref.read(songsProvider).where((s) => !isKnown(s)).toList();
    final queued = {for (final s in _todo) s.location};
    _todo.addAll(missing.where((s) => !queued.contains(s.location)));
    _libraryTotal = _libraryDone + missing.length;
    _report();
    _pump();
  }

  void cancelLibrary() {
    _todo.clear();
    _libraryTotal = _libraryDone = 0;
    _report();
  }

  void _report() =>
      ref.read(loudnessScanStatusProvider.notifier).set(LoudnessScanStatus(done: _libraryDone, total: _libraryTotal));

  Future<void> _pump() async {
    if (_running) return;
    _running = true;
    try {
      while (_todo.isNotEmpty) {
        final song = _todo.removeAt(0);
        if (isKnown(song)) continue;
        // A whole-file song's waveform comes from the same decoding (a CUE
        // track's covers part of the file: the player makes it).
        final whole = !song.isCueTrack && song.duration > Duration.zero;
        final raw = await ref
            .read(dspChannelProvider)
            .analyseLoudness([song.location], durationsMs: whole ? [song.duration.inMilliseconds] : null);
        final info = raw.isEmpty
            ? LoudnessInfo(source: LoudnessSource.none, sizeBytes: song.sizeBytes, modifiedMs: song.modifiedMs)
            : LoudnessInfo.fromNative(raw.first, song);
        state = {...state, song.location: info};
        final db = ref.read(databaseProvider);
        await db.putLoudness({song.location: info});
        final levels = whole && raw.isNotEmpty ? raw.first['waveform'] : null;
        if (levels is Uint8List && levels.isNotEmpty) {
          await db.putWaveform(waveformKey(song), size: song.sizeBytes, modified: song.modifiedMs, levels: levels);
        }
        if (_libraryTotal > 0) {
          _libraryDone++;
          if (_libraryDone >= _libraryTotal) _libraryTotal = _libraryDone = 0;
          _report();
        }
      }
    } catch (_) {
      // Native side unavailable (tests): stop quietly.
      _todo.clear();
      _libraryTotal = _libraryDone = 0;
      _report();
    } finally {
      _running = false;
    }
  }
}

/// The queue as songs, in play order, and where playback is in it.
final playQueueProvider = Provider<({List<Song> songs, int current, bool shuffled})>((ref) {
  final items = ref.watch(queueProvider).value ?? const <MediaItem>[];
  final byId = ref.watch(songsByIdProvider);
  final state = ref.watch(playbackStateProvider.select((s) => (s.value?.queueIndex, s.value?.shuffleMode)));
  final shuffled = state.$2 != null && state.$2 != AudioServiceShuffleMode.none;
  final order = shuffled ? ref.read(audioHandlerProvider).playOrder : [for (var i = 0; i < items.length; i++) i];
  final songs = <Song>[];
  var current = 0;
  for (final i in order) {
    if (i >= items.length) continue;
    final song = byId[items[i].extras?['songId'] as int?];
    if (song == null) continue;
    if (i == state.$1) current = songs.length;
    songs.add(song);
  }
  return (songs: songs, current: current, shuffled: shuffled);
});


/// The queued songs, without where playback is: changes when songs are added,
/// removed or moved, or shuffle is switched, not at each new song (nor when
/// the decoder corrects a duration). What the native side is told about the
/// queue (gains, albums) depends on this alone, so a song change doesn't send
/// the whole queue again right at the transition.
final queueSongsProvider = Provider<QueueSongs>((ref) {
  final items = ref.watch(queueProvider).value ?? const <MediaItem>[];
  final byId = ref.watch(songsByIdProvider);
  final shuffle = ref.watch(playbackStateProvider.select((s) => s.value?.shuffleMode));
  return QueueSongs(
    [for (final item in items) ?byId[item.extras?['songId'] as int?]],
    shuffled: shuffle != null && shuffle != AudioServiceShuffleMode.none,
  );
});

/// Songs in queue order (not play order) and whether shuffle is on. Equal when
/// the same songs are queued in the same order: dependents aren't rebuilt.
class QueueSongs {
  const QueueSongs(this.songs, {required this.shuffled});

  final List<Song> songs;
  final bool shuffled;

  /// One album, played in order (see [isAlbumInOrder]).
  bool get albumInOrder => isAlbumInOrder(songs, shuffled: shuffled);

  @override
  bool operator ==(Object other) {
    if (other is! QueueSongs || other.shuffled != shuffled || other.songs.length != songs.length) return false;
    for (var i = 0; i < songs.length; i++) {
      if (!identical(other.songs[i], songs[i])) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(shuffled, songs.length, songs.isEmpty ? null : songs.first.id);
}

/// Keeps the native side's volume matching settings and per-file gains in
/// step with the queue's contents.
final volumeSyncProvider = Provider<void>((ref) {
  final settings = ref.watch(volumeMatchingProvider);
  final queue = ref.watch(queueSongsProvider);
  final known = ref.watch(loudnessProvider);
  final memories = ref.watch(playbackMemoryProvider);
  final channel = ref.read(dspChannelProvider);

  final albumInOrder = queue.albumInOrder;
  // Modes remembered for an album / artist travel with each file's gains.
  String? modeFor(Song s) {
    final mode = memories.forSong(s).volume;
    return mode == null ? null : VolumeMatching.nativeMode(mode, albumInOrder: albumInOrder);
  }

  channel.setVolumeMatching(settings.toNative(albumInOrder: albumInOrder));
  final matched = settings.mode != VolumeMode.off || queue.songs.any((s) => modeFor(s) != null);
  // Also when off: replaces modes remembered for songs no longer queued.
  channel.setGains(matched ? gainsFor(queue.songs, known: known, library: ref.read(songsProvider), modeFor: modeFor) : const {});
});

/// Has the current + next few songs analysed in time (follows the current song).
final loudnessPriorityProvider = Provider<void>((ref) {
  final settings = ref.watch(volumeMatchingProvider);
  final queue = ref.watch(playQueueProvider);
  final memories = ref.watch(playbackMemoryProvider);
  final upcoming = queue.songs.skip(queue.current).take(4).toList();
  final matched = settings.mode != VolumeMode.off || upcoming.any((s) => memories.forSong(s).volume != null);
  if (matched) scheduleMicrotask(() => ref.read(loudnessProvider.notifier).prioritise(upcoming));
});

/// Output options: the native side gets them when they change, not with the queue.
final dspOptionsSyncProvider = Provider<void>((ref) {
  final settings = ref.watch(settingsProvider.select((s) => (s.bitPerfectUsb, s.hqResampler, s.downmix)));
  final channel = ref.read(dspChannelProvider);
  channel.setResampler(settings.$2);
  channel.setDownmix(settings.$3);
  channel.setBitPerfect(settings.$1);
});

/// Crossfade length, album keys for the queue and album-aware shuffle.
final playbackOptionsSyncProvider = Provider<void>((ref) {
  final settings = ref.watch(settingsProvider.select((s) => (s.crossfadeSeconds, s.keepAlbumsTogether)));
  ref.read(audioHandlerProvider).keepAlbumsTogether = settings.$2;
  ref.read(dspChannelProvider).setCrossfade(settings.$1, ref.watch(crossfadeAlbumsProvider));
});

/// What the native side is told about albums for crossfades (see [crossfadeAlbums]).
final crossfadeAlbumsProvider = Provider<Map<String, int>>((ref) {
  final settings = ref.watch(settingsProvider.select((s) => (s.crossfadeSeconds, s.keepAlbumsTogether)));
  final queue = ref.watch(queueSongsProvider);
  return crossfadeAlbums(queue.songs, seconds: settings.$1, shuffled: queue.shuffled, keepAlbumsTogether: settings.$2);
});
