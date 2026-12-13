import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../models/eq.dart';
import '../models/loudness.dart';
import '../models/song.dart';

/// Talks to the native DSP (`DspChannel.kt`): applies settings and reports the
/// current audio output.
class DspChannel {
  DspChannel() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'outputChanged' && call.arguments is Map) {
        _outputs.add(EqDevice.fromNative(call.arguments as Map));
      }
    });
  }

  static const _channel = MethodChannel('audifac/dsp');
  final _outputs = StreamController<EqDevice>.broadcast();

  /// Fires when headphones / Bluetooth / USB audio connect or disconnect.
  Stream<EqDevice> get outputChanges => _outputs.stream;

  Future<EqDevice> currentOutput() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('outputDevice');
      return raw == null ? _speaker : EqDevice.fromNative(raw);
    } on MissingPluginException {
      return _speaker;
    }
  }

  static final _speaker = EqDevice.fromNative(const {'key': 'speaker', 'kind': 'speaker', 'name': 'Phone speaker'});

  Future<void> setConfig(Map<String, Object> config) async {
    try {
      await _channel.invokeMethod('setConfig', config);
    } on MissingPluginException {
      // Tests / non-Android.
    }
  }

  Future<void> setVolumeMatching(Map<String, Object> settings) => _invoke('setVolumeMatching', settings);

  /// Per-file gains by native key; [replace] drops files not in [gains].
  Future<void> setGains(Map<String, Gains> gains, {bool replace = true}) => _invoke('setGains', {
        'gains': {
          for (final e in gains.entries)
            e.key: {
              'trackGainDb': e.value.trackGainDb,
              'trackPeak': e.value.trackPeak,
              'albumGainDb': e.value.albumGainDb,
              'albumPeak': e.value.albumPeak,
              'mode': e.value.mode,
            },
        },
        'replace': replace,
      });

  /// What the DSP sink is doing and where audio goes (see `SignalPath.kt`).
  Future<Map<String, dynamic>?> signalPath() async {
    try {
      return await _channel.invokeMapMethod<String, dynamic>('signalPath');
    } on MissingPluginException {
      return null;
    }
  }

  static const _visualizer = EventChannel('audifac/visualizer');

  /// ~30 frames / s of spectrum bands and levels (dBFS) while listened to.
  Stream<VisualizerFrame> get visualizer => _visualizer.receiveBroadcastStream().map((e) {
        final m = e as Map;
        double d(String k) => (m[k] as num).toDouble();
        return VisualizerFrame(
          bands: [for (final b in m['bands'] as List) (b as num).toDouble()],
          peakL: d('peakL'),
          peakR: d('peakR'),
          rmsL: d('rmsL'),
          rmsR: d('rmsR'),
          fine: m['fine'] as Uint8List? ?? Uint8List(0),
          scope: m['scope'] as Float32List? ?? Float32List(0),
          correlation: (m['correlation'] as num?)?.toDouble() ?? 0,
        );
      });

  /// Crossfade length (0 = off) and the album of each queued file (no
  /// crossfade between tracks of one album).
  /// Bit-perfect USB output when nothing needs processing; false when the
  /// phone can't (Android < 14).
  Future<bool> setBitPerfect(bool on) async {
    try {
      return await _channel.invokeMethod<bool>('setBitPerfect', on) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// [song]'s loudness over time for the seek bar (see `Waveform.kt`), or
  /// null if it can't be decoded. Decodes the whole song: seconds of work.
  Future<Uint8List?> waveform(Song song) async {
    try {
      return await _channel.invokeMethod<Uint8List>('waveform', {
        'location': song.location,
        'startMs': song.clipStart?.inMilliseconds ?? 0,
        'endMs': song.clipEnd?.inMilliseconds,
        'durationMs': song.duration.inMilliseconds,
      });
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Soirée analysis of [songs] (`RhythmAnalyser.kt`): one map per song, null
  /// when it couldn't be analysed. Seconds per song.
  Future<List<Map<dynamic, dynamic>?>> analyseRhythm(List<Song> songs) async {
    try {
      final raw = await _channel.invokeListMethod<dynamic>('analyseRhythm', {
        'items': [
          for (final s in songs)
            {'location': s.location, 'startMs': s.clipStart?.inMilliseconds ?? 0, 'durationMs': s.duration.inMilliseconds},
        ],
      });
      return [for (final m in raw ?? const []) m as Map<dynamic, dynamic>?];
    } on PlatformException {
      return List.filled(songs.length, null);
    } on MissingPluginException {
      return List.filled(songs.length, null);
    }
  }

  /// Fold surround to stereo before the DSP (Downmix.kt).
  Future<void> setDownmix(bool on) => _invoke('setDownmix', on);

  /// Our high-quality resampler to the mixer rate (speaker / headphone jack).
  Future<void> setResampler(bool on) => _invoke('setResampler', on);

  Future<void> setCrossfade(int seconds, Map<String, int> albums) =>
      _invoke('setCrossfade', {'seconds': seconds, 'albums': albums});

  /// Tags or an R128 measurement for each location (every file is decoded,
  /// for dynamics and spectrum). Given a song's duration ([durationsMs], 0 for
  /// none), the same decoding also makes its seek-bar waveform (`waveform`).
  Future<List<Map<dynamic, dynamic>>> analyseLoudness(List<String> locations, {List<int>? durationsMs}) async {
    try {
      final raw = await _channel.invokeListMethod<Map<dynamic, dynamic>>('analyseLoudness', {
        'locations': locations,
        'durationsMs': ?durationsMs,
      });
      return raw ?? const [];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<void> _invoke(String method, Object arguments) async {
    try {
      await _channel.invokeMethod(method, arguments);
    } on MissingPluginException {
      // Tests / non-Android.
    }
  }

  /// A/B: hear the unprocessed signal while true.
  Future<void> setBypass(bool bypass) async {
    try {
      await _channel.invokeMethod('setBypass', bypass);
    } on MissingPluginException {
      // Tests / non-Android.
    }
  }
}

/// One visualizer frame: 32 log-spaced bands (30 Hz – 20 kHz) and per-channel
/// peak / RMS, all in dBFS.
class VisualizerFrame {
  const VisualizerFrame({
    required this.bands,
    required this.peakL,
    required this.peakR,
    required this.rmsL,
    required this.rmsR,
    required this.fine,
    required this.scope,
    required this.correlation,
  });

  final List<double> bands;
  final double peakL;
  final double peakR;
  final double rmsL;
  final double rmsR;

  /// Spectrogram column: 96 log-spaced bands, 0 = −90 dBFS … 255 = 0 dBFS.
  final Uint8List fine;

  /// Goniometer: (L, R) sample pairs, interleaved.
  final Float32List scope;

  /// Stereo correlation, −1 (out of phase) … +1 (mono).
  final double correlation;
}
