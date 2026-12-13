import 'dart:async';
import 'dart:math' as math;

import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cast/cast_server.dart';
import '../cast/cast_target.dart';
import '../cast/chromecast.dart';
import '../cast/dlna.dart';
import '../core/audio/audio_handler.dart';
import '../models/loudness.dart';
import '../models/song.dart';
import 'library_providers.dart';
import 'loudness_providers.dart';
import 'player_providers.dart';

class CastState {
  const CastState({
    this.discovering = false,
    this.devices = const [],
    this.target,
    this.connecting = false,
    this.status = const CastStatus(),
    this.song,
    this.error,
  });

  final bool discovering;
  final List<CastTarget> devices;

  /// Where audio is going (null: this phone).
  final CastTarget? target;
  final bool connecting;
  final CastStatus status;
  final Song? song;
  final String? error;

  bool get active => target != null;

  CastState copyWith({
    bool? discovering,
    List<CastTarget>? devices,
    CastTarget? Function()? target,
    bool? connecting,
    CastStatus? status,
    Song? Function()? song,
    String? Function()? error,
  }) =>
      CastState(
        discovering: discovering ?? this.discovering,
        devices: devices ?? this.devices,
        target: target == null ? this.target : target(),
        connecting: connecting ?? this.connecting,
        status: status ?? this.status,
        song: song == null ? this.song : song(),
        error: error == null ? this.error : error(),
      );
}

/// MIME type a renderer understands for [song].
String castMime(Song song) {
  final ext = (song.path ?? song.uri).split('.').last.toLowerCase();
  return switch (ext) {
    'mp3' => 'audio/mpeg',
    'flac' => 'audio/flac',
    'm4a' || 'm4b' || 'mp4' || 'aac' => 'audio/mp4',
    'ogg' || 'oga' => 'audio/ogg',
    'opus' => 'audio/ogg',
    'wav' => 'audio/wav',
    'aif' || 'aiff' => 'audio/aiff',
    'wma' => 'audio/x-ms-wma',
    _ => song.mimeType ?? 'audio/mpeg',
  };
}


/// Do two URLs name the same shared file? Renderers may report it with
/// other escaping or host form: the path (the share token) decides.
bool sameCastFile(String? a, String? b) {
  if (a == null || b == null) return false;
  if (a == b) return true;
  final pa = Uri.tryParse(a)?.path;
  final pb = Uri.tryParse(b)?.path;
  return pa != null && pa.isNotEmpty && Uri.decodeFull(pa) == Uri.decodeFull(pb ?? '');
}

final castProvider = NotifierProvider<CastNotifier, CastState>(CastNotifier.new);

/// Plays the queue on a TV / speaker instead of the phone: local playback
/// pauses, the renderer fetches each file from the phone, and the queue
/// advances when a song ends there.
///
/// While casting, the audio handler hands its controls here (notification,
/// lock screen, headset buttons, sleep timer), the phone is kept awake (it
/// serves the files and moves the queue on), the next song is queued on the
/// device so it follows without a gap where the device allows, and volume
/// matching goes through the device's volume.
class CastNotifier extends Notifier<CastState> implements RemotePlayback {
  static const _net = MethodChannel('audifac/net');

  final _server = CastServer();
  CastSession? _session;
  Timer? _poll;
  Timer? _keepAwake;
  bool _sawPlaying = false;
  bool _advancing = false;
  bool _refreshing = false;

  /// The file the device was given for the current song.
  String? _currentUrl;

  /// The song queued on the device to follow the current one.
  ({int index, int songId, String url})? _preloaded;
  bool _preloadUnsupported = false;

  /// Polls that saw the song finished while a queued one should take over.
  int _finishedPolls = 0;

  @override
  CastState build() {
    ref.onDispose(() {
      _poll?.cancel();
      _keepAwake?.cancel();
      unawaited(_castLock(false));
      _session?.close();
      _server.stop();
    });
    return const CastState();
  }

  Future<void> _multicast(bool on) async {
    try {
      await _net.invokeMethod('multicastLock', on);
    } catch (_) {}
  }

  Future<void> _castLock(bool on) async {
    try {
      await _net.invokeMethod('castLock', on);
    } catch (_) {}
  }

  Future<void> discover() async {
    if (state.discovering) return;
    state = state.copyWith(discovering: true, error: () => null);
    await _multicast(true);
    try {
      final results = await Future.wait([Chromecast.discover(), Dlna.discover()]);
      state = state.copyWith(devices: [...results[0], ...results[1]]);
    } catch (e) {
      state = state.copyWith(error: () => '$e');
    } finally {
      await _multicast(false);
      state = state.copyWith(discovering: false);
    }
  }

  Future<void> connect(CastTarget target) async {
    state = state.copyWith(connecting: true, error: () => null);
    try {
      await _server.start();
      if (_server.host == null) throw const FormatException('Not on Wi-Fi');
      _session = await target.connect();
      _preloadUnsupported = false;
      state = state.copyWith(target: () => target, connecting: false);
      final handler = ref.read(audioHandlerProvider);
      final position = handler.position;
      // The phone stops first; then its controls drive the device.
      await handler.pause();
      handler.attachRemote(this);
      await _castLock(true);
      _keepAwake = Timer.periodic(const Duration(minutes: 10), (_) => _castLock(true));
      await _startVolume();
      await _castCurrent(position);
      _schedule();
    } catch (e) {
      ref.read(audioHandlerProvider).attachRemote(null);
      _keepAwake?.cancel();
      await _castLock(false);
      await _session?.close();
      _session = null;
      state = state.copyWith(connecting: false, target: () => null, error: () => '$e');
    }
  }

  /// Back to the phone, at the position the TV was at (paused).
  Future<void> disconnect() async {
    _poll?.cancel();
    _keepAwake?.cancel();
    final handler = ref.read(audioHandlerProvider);
    handler.attachRemote(null);
    await _castLock(false);
    final position = state.status.position;
    await _session?.close();
    _session = null;
    _preloaded = null;
    _currentUrl = null;
    await _server.stop();
    state = state.copyWith(target: () => null, song: () => null, status: const CastStatus());
    final index = handler.currentIndex;
    if (index != null) await handler.moveTo(index, position);
  }

  CastMedia? _media(Song song) {
    final path = song.path;
    if (path == null) return null;
    final mime = castMime(song);
    return CastMedia(
      url: _server.share(path, mime),
      mime: mime,
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: song.duration,
    );
  }

  Song? _songAt(int index) {
    final items = ref.read(audioHandlerProvider).queue.value;
    if (index < 0 || index >= items.length) return null;
    return ref.read(songsByIdProvider)[items[index].extras?['songId'] as int?];
  }

  Future<void> _castCurrent([Duration position = Duration.zero]) async {
    final song = ref.read(currentSongProvider);
    final session = _session;
    if (song == null || session == null) return;
    final media = _media(song);
    if (media == null) {
      state = state.copyWith(error: () => 'This file can\'t be shared with the TV');
      return;
    }
    _sawPlaying = false;
    _finishedPolls = 0;
    _preloaded = null;
    state = state.copyWith(song: () => song, status: const CastStatus(playback: CastPlayback.loading), error: () => null);
    ref.read(audioHandlerProvider).remoteChanged();
    // Its level first, so it doesn't start at the previous song's.
    await _applyVolume(song);
    await session.load(media);
    _currentUrl = media.url;
    if (position > const Duration(seconds: 2)) await session.seek(position);
    await _preloadNext();
  }

  /// The song after the current one in play order, if any.
  int? _nextIndex() {
    final handler = ref.read(audioHandlerProvider);
    final order = handler.playOrder;
    final at = order.indexOf(handler.currentIndex ?? -1);
    if (at < 0 || at + 1 >= order.length) return null;
    return order[at + 1];
  }

  /// Queues the next song on the device (or replaces it, the queue having
  /// changed), so the device goes on by itself without a gap.
  Future<void> _preloadNext() async {
    final session = _session;
    if (session == null || _preloadUnsupported) return;
    final index = _nextIndex();
    final song = index == null ? null : _songAt(index);
    final p = _preloaded;
    if (p?.index == index && p?.songId == song?.id) return;
    if (p == null && song == null) return;
    final media = song == null ? null : _media(song);
    final ok = await session.preloadNext(media);
    if (!ok) {
      // The device can't: each song is loaded when the last one ends.
      if (media != null) _preloadUnsupported = true;
      _preloaded = null;
      return;
    }
    _preloaded = (media == null || index == null || song == null) ? null : (index: index, songId: song.id, url: media.url);
  }

  /// Next look at the device: every second while it plays or loads, every
  /// 3 s while it is paused or stopped (less Wi-Fi traffic, fewer wakeups).
  void _schedule() {
    _poll?.cancel();
    if (_session == null) return;
    final busy = switch (state.status.playback) {
      CastPlayback.playing || CastPlayback.loading => true,
      _ => false,
    };
    _poll = Timer(Duration(seconds: busy ? 1 : 3), _refresh);
  }

  /// Asks the device where it is. Every look ends by scheduling the next, so
  /// a look after a tap (play, seek…) also brings the next one forward.
  Future<void> _refresh() async {
    final session = _session;
    if (session == null) return;
    if (_refreshing) return; // that one schedules the next
    if (_advancing) {
      _schedule();
      return;
    }
    _refreshing = true;
    try {
      final s = await session.status();
      // Nothing changed (paused): no rebuilds, no notification update.
      if (s != state.status) {
        state = state.copyWith(status: s);
        ref.read(audioHandlerProvider).remoteChanged();
      }
      _noticeUserVolume(s.volume);
      if (s.playback == CastPlayback.playing) {
        _sawPlaying = true;
        _finishedPolls = 0;
      }
      // The device moved on to the queued song by itself.
      final p = _preloaded;
      if (p != null && sameCastFile(s.url, p.url) && !sameCastFile(s.url, _currentUrl)) {
        await _advancedTo(p);
        return;
      }
      // Ended on the TV (and it had really started): next song. A queued
      // song gets a moment to take over first.
      if (_sawPlaying && (s.playback == CastPlayback.finished || s.playback == CastPlayback.idle)) {
        if (p != null && ++_finishedPolls < 3) return;
        await next();
        return;
      }
      // The queue changed (play next, soirée, reorder): queue the right song.
      await _preloadNext();
      // Close to the end: look again sooner, so the change is followed quickly.
      final d = s.duration;
      if (s.playback == CastPlayback.playing && d != null && d - s.position < const Duration(milliseconds: 1500)) {
        Timer(const Duration(milliseconds: 350), _refresh);
      }
    } catch (_) {
      // A missed poll is fine; the next one will tell.
    } finally {
      _refreshing = false;
      _schedule();
    }
  }

  /// The device started the queued song: the phone's queue follows.
  Future<void> _advancedTo(({int index, int songId, String url}) p) async {
    _currentUrl = p.url;
    _preloaded = null;
    _finishedPolls = 0;
    final handler = ref.read(audioHandlerProvider);
    await handler.moveTo(p.index);
    // Let the current-song provider catch up with the handler.
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final song = ref.read(currentSongProvider);
    state = state.copyWith(song: () => song);
    if (song != null) await _applyVolume(song);
    await _preloadNext();
  }

  Future<void> togglePlay() async {
    if (state.status.playback == CastPlayback.playing) {
      await _session?.pause();
    } else {
      await _session?.play();
    }
    await _refresh();
  }

  @override
  Future<void> seek(Duration position) async {
    await _session?.seek(position);
    await _refresh();
  }

  /// The device volume, chosen by the user (the cast sheet's slider).
  Future<void> setVolume(double v) async {
    final g = _gain * _fade;
    if (g > 0) _level = v / g;
    _applied = v;
    await _session?.setVolume(v);
  }

  Future<void> _go(int step) async {
    if (_advancing) return;
    _advancing = true;
    try {
      final handler = ref.read(audioHandlerProvider);
      final order = handler.playOrder;
      final at = order.indexOf(handler.currentIndex ?? -1);
      final target = at + step;
      if (at < 0 || target < 0 || target >= order.length) {
        // End of the queue.
        if (step > 0) state = state.copyWith(status: const CastStatus(playback: CastPlayback.idle));
        _sawPlaying = false;
        handler.remoteChanged();
        return;
      }
      await handler.moveTo(order[target]);
      // Let the current-song provider catch up with the handler.
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await _castCurrent();
    } finally {
      _advancing = false;
    }
  }

  Future<void> next() => _go(1);

  /// Restarts the song if more than 3 s in, like the phone does.
  Future<void> previous() async {
    if (state.status.position > const Duration(seconds: 3)) return seek(Duration.zero);
    return _go(-1);
  }

  // ---------------------------------------------------------------------------
  // Volume matching through the device's volume. [_level] is the volume the
  // user wants for a song at 0 dB of gain; each song plays at level × its
  // gain × the sleep fade. The first song keeps the volume the device had,
  // and the user turning the device up or down moves the level.

  double? _level;
  double _gain = 1;
  double _fade = 1;
  double? _applied;

  double _gainFor(Song song) {
    final settings = ref.read(volumeMatchingProvider);
    if (settings.mode == VolumeMode.off) return 1;
    final gains = gainsFor([song], known: ref.read(loudnessProvider), library: ref.read(songsProvider));
    final db = settings.appliedDb(gains[nativeKey(song.uri)], albumInOrder: ref.read(queueSongsProvider).albumInOrder);
    return db == null ? 1 : math.pow(10, db / 20).toDouble();
  }

  Future<void> _startVolume() async {
    _fade = 1;
    _applied = null;
    final song = ref.read(currentSongProvider);
    _gain = song == null ? 1 : _gainFor(song);
    final now = await _session?.getVolume();
    _level = now == null ? null : now / _gain;
    _applied = now;
  }

  /// The device's volume changed without us (its remote): the new level.
  void _noticeUserVolume(double? reported) {
    final applied = _applied;
    if (reported == null || applied == null || _level == null || _fade < 1) return;
    if ((reported - applied).abs() < 0.02) return;
    _level = reported / _gain;
    _applied = reported;
  }

  Future<void> _applyVolume(Song song) async {
    final session = _session;
    if (session == null || _level == null) return;
    // Devices that don't report volume in their status (DLNA): ask first.
    if (state.status.volume == null && _fade == 1) _noticeUserVolume(await session.getVolume());
    _gain = _gainFor(song);
    await _sendVolume();
  }

  Future<void> _sendVolume() async {
    final level = _level;
    final session = _session;
    if (level == null || session == null) return;
    final v = (level * _gain * _fade).clamp(0.0, 1.0);
    if (_applied != null && (v - _applied!).abs() < 0.01) return;
    _applied = v;
    try {
      await session.setVolume(v);
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // RemotePlayback: the audio handler's controls while casting.

  @override
  bool get playing => state.status.playback == CastPlayback.playing;

  @override
  Duration get position => state.status.position;

  @override
  AudioProcessingState get processingState => switch (state.status.playback) {
        CastPlayback.loading => AudioProcessingState.buffering,
        CastPlayback.finished => AudioProcessingState.completed,
        _ => AudioProcessingState.ready,
      };

  @override
  Future<void> play() async {
    await _session?.play();
    await _refresh();
  }

  @override
  Future<void> pause() async {
    await _session?.pause();
    await _refresh();
  }

  @override
  Future<void> skipToNext() => next();

  @override
  Future<void> skipToPrevious() => previous();

  @override
  Future<void> skipToIndex(int index) async {
    if (_advancing) return;
    _advancing = true;
    try {
      await ref.read(audioHandlerProvider).moveTo(index);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await _castCurrent();
    } finally {
      _advancing = false;
    }
  }

  @override
  Future<void> setFade(double volume) async {
    _fade = volume.clamp(0, 1).toDouble();
    await _sendVolume();
  }
}
