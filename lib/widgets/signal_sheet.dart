import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/theme/app_colors.dart';
import '../data/dsp_channel.dart';
import '../models/audio_info.dart';
import '../models/eq.dart';
import '../models/signal_path.dart';
import '../providers/audio_info_providers.dart';
import '../providers/eq_providers.dart';
import '../providers/player_providers.dart';
import 'scopes.dart';
import '../l10n/l10n.dart';
import '../l10n/labels.dart';

/// Spectrum analyzer, level meters and the signal path: source → decoder →
/// DSP → Android mixer → output device.
class SignalSheet extends ConsumerStatefulWidget {
  const SignalSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const SignalSheet(),
  );

  @override
  ConsumerState<SignalSheet> createState() => _SignalSheetState();
}

class _SignalSheetState extends ConsumerState<SignalSheet> {
  static const floor = -72.0;

  StreamSubscription<VisualizerFrame>? _sub;
  Timer? _pathTimer;
  // A 30 Hz timer, not a Ticker: a Ticker asks for a frame on every vsync
  // (60 / s), and each one is drawn even when nothing changed. The analyser
  // sends 30 frames a second; drawing more would draw the same twice.
  Timer? _ticker;
  final _clock = Stopwatch()..start();
  late final AppLifecycleListener _lifecycle;
  Map<String, dynamic>? _path;
  String? _pathText;

  // Only the meters and pictures repaint on each frame, not the whole sheet,
  // and only while something on them moves.
  final _live = _Repaint();
  var _fresh = false; // a frame arrived since the last tick

  // Displayed values: rise instantly, fall at a steady rate (like a real meter).
  final _bands = List<double>.filled(32, floor);
  final _peaks = List<double>.filled(32, floor);
  final _peakHold = List<int>.filled(32, 0);
  var _target = List<double>.filled(32, floor);
  var _levels = [floor, floor, floor, floor]; // peakL, peakR, rmsL, rmsR
  final _shownLevels = [floor, floor, floor, floor];
  var _last = Duration.zero;

  // Remembered while the app runs.
  static var _visual = _Visual.spectrum;
  final _spectro = SpectrogramBuffer();
  final _trail = ScopeTrail();
  var _correlation = 1.0;
  var _targetCorrelation = 1.0;

  @override
  void initState() {
    super.initState();
    _start();
    // Left open in the background, the sheet stops: no FFTs, no frames.
    _lifecycle = AppLifecycleListener(onHide: _stop, onShow: _start);
  }

  void _start() {
    if (_sub != null) return;
    _sub = ref.read(dspChannelProvider).visualizer.listen((f) {
      _target = f.bands;
      _levels = [f.peakL, f.peakR, f.rmsL, f.rmsR];
      _targetCorrelation = f.correlation;
      _trail.add(f.scope);
      // (Decoding a column image costs: only while it's shown.)
      if (_visual == _Visual.spectrogram) _spectro.add(f.fine, _live.ping);
      _fresh = true;
      _wake();
    });
    _loadPath();
    _pathTimer = Timer.periodic(const Duration(seconds: 1), (_) => _loadPath());
    _wake();
  }

  void _stop() {
    _sub?.cancel();
    _sub = null;
    _pathTimer?.cancel();
    _pathTimer = null;
    _ticker?.cancel();
    _ticker = null;
  }

  void _wake() {
    if (_ticker != null) return;
    _last = _clock.elapsed - const Duration(milliseconds: 33);
    _ticker = Timer.periodic(const Duration(milliseconds: 33), (_) => _tick(_clock.elapsed));
  }

  Future<void> _loadPath() async {
    final p = await ref.read(dspChannelProvider).signalPath();
    // Rebuild the steps only when something in the path changed.
    final text = p.toString();
    if (!mounted || text == _pathText) return;
    setState(() {
      _path = p;
      _pathText = text;
    });
  }

  void _tick(Duration now) {
    if (!mounted) return;
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    final fall = 40 * dt; // dB per frame
    var moved = false;
    void set(List<double> list, int i, double v) {
      if ((list[i] - v).abs() > 0.01) moved = true;
      list[i] = v;
    }

    final correlation = _correlation + (_targetCorrelation - _correlation) * math.min(1, dt * 8);
    if ((correlation - _correlation).abs() > 0.001) moved = true;
    _correlation = correlation;
    for (var i = 0; i < _bands.length && i < _target.length; i++) {
      final t = math.max(floor, _target[i]);
      set(_bands, i, t > _bands[i] ? t : math.max(t, _bands[i] - fall));
      if (_bands[i] >= _peaks[i]) {
        set(_peaks, i, _bands[i]);
        _peakHold[i] = 20; // frames at 30 / s: held ~0.7 s
      } else if (_peakHold[i] > 0) {
        _peakHold[i]--;
        moved = true; // still holding: it will fall later
      } else {
        set(_peaks, i, math.max(_bands[i], _peaks[i] - fall * 0.5));
      }
    }
    for (var i = 0; i < 4; i++) {
      final l = math.max(floor, _levels[i]);
      set(_shownLevels, i, l > _shownLevels[i] ? l : math.max(l, _shownLevels[i] - fall * 0.6));
    }
    if (moved || _fresh) {
      _fresh = false;
      _live.ping();
    } else {
      // Everything has settled (paused, or silence): sleep until a frame changes it.
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker?.cancel();
    _spectro.dispose();
    _sub?.cancel();
    _pathTimer?.cancel();
    _live.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final song = ref.watch(currentSongProvider);
    final info = song == null ? null : ref.watch(songAudioInfoProvider(song));
    final eqOn = ref.watch(eqSettingsProvider.select((s) => s.enabled));
    final sound = ref.watch(activeSoundProvider).preset;
    final device = ref.watch(activeDevicePresetProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(color: palette.inkMuted);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.signal, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<_Visual>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: palette.ink,
                    selectedForegroundColor: palette.onInk,
                    foregroundColor: palette.ink,
                    side: BorderSide(color: palette.line),
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: [
                    ButtonSegment(value: _Visual.spectrum, label: Text(context.l10n.spectrum)),
                    ButtonSegment(value: _Visual.spectrogram, label: Text(context.l10n.spectrogram)),
                    ButtonSegment(value: _Visual.stereo, label: Text(context.l10n.stereoImage)),
                  ],
                  selected: {_visual},
                  onSelectionChanged: (s) => setState(() => _visual = s.first),
                ),
              ),
              const SizedBox(height: 14),
              if (_visual == _Visual.stereo)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox.square(
                      dimension: 170,
                      child: CustomPaint(
                        painter: GoniometerPainter(
                          frames: _trail.frames,
                          color: palette.ink,
                          grid: palette.line,
                          repaint: _live,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.l10n.correlation, style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          DefaultTextStyle.merge(
                            style: muted,
                            child: ListenableBuilder(
                              listenable: _live,
                              builder: (_, _) => CorrelationMeter(
                                value: _correlation,
                                track: palette.line,
                                label: _correlation.toStringAsFixed(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(context.l10n.correlationHint, style: muted),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _visual == _Visual.spectrogram
                        ? SpectrogramPainter(_spectro, background: Colors.black, repaint: _live)
                        : _SpectrumPainter(
                            bands: _bands,
                            peaks: _peaks,
                            floor: floor,
                            color: palette.ink,
                            peakColor: palette.hiRes,
                            grid: palette.line,
                            repaint: _live,
                          ),
                  ),
                ),
                if (_visual == _Visual.spectrum)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final f in ['30', '100', '500', '2k', '8k', '20k']) Text(f, style: muted),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 18),
              ListenableBuilder(
                listenable: _live,
                builder: (_, _) => Column(
                  children: [
                    _Meter(label: 'L', peak: _shownLevels[0], rms: _shownLevels[2], floor: floor),
                    const SizedBox(height: 8),
                    _Meter(label: 'R', peak: _shownLevels[1], rms: _shownLevels[3], floor: floor),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(context.l10n.meterLegend, style: muted),
              const SizedBox(height: 22),
              Text(context.l10n.signalPath, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ..._steps(info, eqOn, sound, device),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _steps(AudioInfo? info, bool eqOn, EqPreset sound, EqPreset device) {
    final l10n = context.l10n;
    final p = _path;
    final out = (p?['output'] as Map?)?.cast<String, dynamic>();
    final rate = (p?['sampleRate'] as num?)?.toInt() ?? 0;
    final bits = (p?['bits'] as num?)?.toInt();
    final mixer = (out?['mixerRate'] as num?)?.toInt();
    final gain = (p?['gainDb'] as num?)?.toDouble() ?? 0;
    final crossfade = (p?['crossfade'] as num?)?.toDouble() ?? 0;
    final processing = p?['processing'] == true;
    final bitPerfect = p?['bitPerfect'] == true;
    final blockedBy = switch (p?['bitPerfectBlocker'] as String?) {
      'crossfade' => l10n.bitPerfectByCrossfade,
      'volume' => l10n.bitPerfectByVolume,
      'eq' => l10n.bitPerfectByEq,
      'speed' => l10n.bitPerfectBySpeed,
      'resampler' => l10n.bitPerfectByResampler,
      'downmix' => l10n.bitPerfectByDownmix,
      'device' => l10n.bitPerfectByDevice(p?['bitPerfectReason'] as String? ?? '—'),
      _ => null,
    };
    final resampledTo = (p?['resampledTo'] as num?)?.toInt() ?? 0;
    // The rate that reaches Android's mixer.
    final reaching = resampledTo > 0 ? resampledTo : rate;
    final outputRate = (p?['outputRate'] as num?)?.toInt() ?? 0;
    final output16 = p?['output16'] == true;
    final levelFrames = (p?['levelFrames'] as num?)?.toInt() ?? 0;
    final peakDb = (p?['peakDb'] as num?)?.toDouble() ?? -100;
    final limitedPct = ((p?['limitedFraction'] as num?)?.toDouble() ?? 0) * 100;
    final clipped = (p?['clippedFrames'] as num?)?.toInt() ?? 0;
    final loudnessDb = (p?['loudnessBassDb'] as num?)?.toDouble() ?? 0;
    final convolution = p?['convolution'] as String? ?? '';
    final linearPhase = p?['linearPhase'] == true;
    final compressor = (p?['compressor'] as num?)?.toInt() ?? 0;
    final downmixed = p?['downmixed'] == true;
    String khz(int hz) => '${AudioInfo.formatSampleRate(hz)} kHz';

    final dspParts = [
      if (eqOn)
        'EQ: ${l10n.presetName(sound)}${device.id == BuiltInPresets.deviceNone.id ? '' : ' + ${l10n.presetName(device)}'}${linearPhase ? ' (${l10n.linearPhaseShort})' : ''}',
      if (gain.abs() >= 0.05) l10n.volumeDb(formatDb(gain)),
      if (crossfade > 0) l10n.crossfadeSeconds(crossfade.round()),
      if (loudnessDb >= 0.1) l10n.loudnessBass(formatDb(loudnessDb)),
      if (convolution.isNotEmpty) l10n.convolutionWith(convolution),
      if (compressor > 0)
        l10n.compressorIs([l10n.compressorLight, l10n.compressorMedium, l10n.compressorStrong][compressor - 1]),
    ];
    final rates = [for (final r in (out?['deviceRates'] as List? ?? const [])) (r as num).toInt()];
    final outputKind = out?['kind'] as String?;
    final losses = p == null
        ? null
        : signalLosses(
            sourceLossless: info?.quality.isLossless,
            sourceBits: info?.bitDepth,
            bitPerfect: bitPerfect,
            reachingRate: reaching,
            mixerRate: mixer,
            output16: output16,
            limitedFraction: limitedPct / 100,
            clippedFrames: clipped,
            outputKind: outputKind,
          );
    String lossLabel(SignalLoss loss) => switch (loss) {
      SignalLoss.lossySource => l10n.lossLossySource,
      SignalLoss.androidResampling => l10n.lossResampling,
      SignalLoss.reducedTo16Bit => l10n.lossTo16Bit,
      SignalLoss.limiting => l10n.lossLimiting,
      SignalLoss.bluetooth => l10n.lossBluetooth,
    };

    return [
      if (losses != null) _Verdict(losses: [for (final l in losses) lossLabel(l)]),
      _Step(
        title: l10n.fieldSource,
        value: info == null
            ? '—'
            : [
                info.codec,
                if (info.bitDepth != null) '${info.bitDepth}-bit',
                if (info.sampleRate != null) khz(info.sampleRate!),
                if (info.kbpsOrNull != null && !info.quality.isLossless) '${info.kbpsOrNull} kbps',
              ].join(' · '),
      ),
      _Step(
        title: l10n.decoded,
        value: rate == 0
            ? l10n.notThroughDsp
            : 'PCM ${bits ?? '?'}-bit · ${khz(rate)} · ${p?['channels']} ch${downmixed ? ' → ${l10n.stereo.toLowerCase()}' : ''}',
      ),
      _Step(
        title: 'audifac DSP',
        value: !processing
            ? l10n.bitTransparent
            : l10n.dspProcessing(dspParts.isEmpty ? l10n.processing : dspParts.join(' · ')),
        good: !processing,
      ),
      if (resampledTo > 0)
        _Step(title: l10n.hqResampler, value: l10n.resampledByAudifac(khz(rate), khz(resampledTo)), good: true),
      if (levelFrames > 0)
        _Step(
          title: l10n.levels,
          value: [
            l10n.peakDbfs(peakDb.toStringAsFixed(1)),
            if (limitedPct >= 0.01)
              l10n.limiterShare(limitedPct < 1 ? limitedPct.toStringAsFixed(2) : limitedPct.toStringAsFixed(1))
            else if (clipped > 0)
              l10n.clippedCount(clipped)
            else
              l10n.noClipping,
          ].join(' · '),
          good: limitedPct < 0.01 && clipped == 0,
        ),
      if (outputRate > 0 && !bitPerfect)
        _Step(title: l10n.toAndroid, value: '${output16 ? l10n.pcm16Dithered : l10n.float32} · ${khz(outputRate)}'),
      _Step(
        title: l10n.androidMixer,
        value: bitPerfect
            ? l10n.bitPerfectOn
            : mixer == null || reaching == 0
            ? '—'
            : mixer == reaching
            ? l10n.noResampling(khz(mixer))
            : l10n.resampled(khz(reaching), khz(mixer)),
        good: bitPerfect || (mixer != null && mixer == reaching),
      ),
      // Wanted but not happening: say what stops it.
      if (!bitPerfect && blockedBy != null) _Step(title: l10n.bitPerfect, value: l10n.bitPerfectPaused(blockedBy), good: false),
      if (outputKind == 'bluetooth') _Step(title: l10n.bluetoothLink, value: l10n.bluetoothReencodes, good: false),
      _Step(
        title: l10n.output,
        value: [
          out?['name'] as String? ?? l10n.phoneSpeaker,
          if (rates.isNotEmpty) l10n.accepts(rates.map(khz).join(', ')),
        ].join(' · '),
        last: true,
      ),
    ];
  }
}

/// The path in one line: nothing lost, or where quality changes.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.losses});

  final List<String> losses;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final clean = losses.isEmpty;
    final color = clean ? palette.lossless : palette.ink;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        clean ? context.l10n.nothingLost : context.l10n.qualityChangesAt(losses.join(' · ')),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.title, required this.value, this.good, this.last = false});

  final String title;
  final String value;
  final bool? good;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context);
    final dot = good == true ? palette.lossless : palette.ink;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                if (!last) Expanded(child: Container(width: 2, color: palette.line)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelMedium?.copyWith(color: palette.inkMuted, fontWeight: FontWeight.w700),
                  ),
                  Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({required this.label, required this.peak, required this.rms, required this.floor});

  final String label;
  final double peak;
  final double rms;
  final double floor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    double frac(double db) => ((db - floor) / -floor).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 16,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        Expanded(
          child: SizedBox(
            height: 10,
            // One painter, not a tree of boxes: it changes 30 times a second.
            child: CustomPaint(
              painter: _MeterPainter(
                rms: frac(rms),
                peak: frac(peak),
                track: palette.line,
                colors: [palette.lossless, palette.hiRes, const Color(0xFFD70015)],
                peakColor: peak > -0.5 ? const Color(0xFFD70015) : palette.ink,
              ),
            ),
          ),
        ),
        SizedBox(
          width: 56,
          child: Text(
            peak <= floor ? '−∞' : peak.toStringAsFixed(1),
            textAlign: TextAlign.right,
            style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()], fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// A level bar: the track, RMS filled with a green → red gradient, and a
/// 2 px peak line. [rms] and [peak] are 0…1 of the width.
class _MeterPainter extends CustomPainter {
  _MeterPainter({required this.rms, required this.peak, required this.track, required this.colors, required this.peakColor});

  final double rms;
  final double peak;
  final Color track;
  final List<Color> colors;
  final Color peakColor;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(5);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, radius), Paint()..color = track);
    final filled = Rect.fromLTWH(0, 0, size.width * rms, size.height);
    if (filled.width > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(filled, radius),
        Paint()..shader = LinearGradient(colors: colors).createShader(filled),
      );
    }
    final double x = (size.width * peak - 2).clamp(0.0, math.max(0.0, size.width - 2));
    canvas.drawRect(Rect.fromLTWH(x, 0, 2, size.height), Paint()..color = peakColor);
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.rms != rms || old.peak != peak || old.track != track || old.peakColor != peakColor;
}

/// Tells the meters and pictures that a new frame is ready.
class _Repaint extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _SpectrumPainter extends CustomPainter {
  _SpectrumPainter({
    required this.bands,
    required this.peaks,
    required this.floor,
    required this.color,
    required this.peakColor,
    required this.grid,
    super.repaint,
  });

  final List<double> bands;
  final List<double> peaks;
  final double floor;
  final Color color;
  final Color peakColor;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final db in [-12.0, -24.0, -36.0, -48.0, -60.0]) {
      final y = size.height * (db / floor);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final n = bands.length;
    final slot = size.width / n;
    final w = slot * 0.7;
    final bar = Paint()..color = color;
    final peak = Paint()..color = peakColor;
    for (var i = 0; i < n; i++) {
      final x = i * slot + (slot - w) / 2;
      final h = size.height * ((bands[i] - floor) / -floor).clamp(0.0, 1.0);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, size.height - h, w, h), const Radius.circular(2)), bar);
      final py = size.height * (1 - ((peaks[i] - floor) / -floor).clamp(0.0, 1.0));
      canvas.drawRect(Rect.fromLTWH(x, math.min(py, size.height - 2), w, 2), peak);
    }
  }

  @override
  // The lists are updated in place; new frames repaint through [repaint].
  bool shouldRepaint(_SpectrumPainter old) =>
      old.bands != bands || old.color != color || old.peakColor != peakColor || old.grid != grid;
}

enum _Visual { spectrum, spectrogram, stereo }
