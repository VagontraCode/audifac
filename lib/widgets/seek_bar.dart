import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/theme/app_colors.dart';
import '../models/ab_loop.dart';
import '../models/song.dart';
import '../providers/player_providers.dart';
import '../providers/waveform_provider.dart';
import 'waveform_painter.dart';

/// Seek slider with elapsed / remaining time. While dragging, the thumb grows,
/// the track thickens, and the player only seeks on release.
class SeekBar extends ConsumerStatefulWidget {
  const SeekBar({super.key, required this.duration, this.color});

  final Duration? duration;

  /// Active track / thumb color (defaults to the palette's ink).
  final Color? color;

  @override
  ConsumerState<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<SeekBar> {
  static const _waveHeight = 32.0;

  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = widget.color ?? palette.ink;
    final total = widget.duration ?? Duration.zero;
    final max = total.inMilliseconds.toDouble();
    final dragging = _dragValue != null;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: dragging ? color : palette.inkMuted,
      fontWeight: dragging ? FontWeight.w700 : FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    // The song's loudness over time, once known, replaces the track.
    final song = ref.watch(currentSongProvider);
    final levels = song == null ? null : ref.watch(waveformProvider(song)).value;
    final loop = ref.watch(abLoopProvider).value ?? AbLoop.off;
    final rest = palette.ink.withValues(alpha: levels == null ? 0.12 : 0.22);

    // Only the part that shows the position rebuilds as it moves, and only
    // when something visible changes: the second shown, or the bar by about
    // a pixel. (A 10-hour audiobook moves the bar once every 45 s.)
    final step = seekBarStepMs(total);
    return Consumer(
      builder: (context, ref, _) {
        final tick = ref.watch(positionProvider.select((p) => (p.value ?? Duration.zero).inMilliseconds ~/ step));
        final value = (_dragValue ?? (tick * step).toDouble()).clamp(0.0, max);
        return _build(color, palette, total, max, value, style, song, levels, loop, rest);
      },
    );
  }

  Widget _build(
    Color color,
    AppPalette palette,
    Duration total,
    double max,
    double value,
    TextStyle? style,
    Song? song,
    Uint8List? levels,
    AbLoop loop,
    Color rest,
  ) {
    final dragging = _dragValue != null;
    final shown = Duration(milliseconds: value.round());
    final progress = max <= 0 ? 0.0 : value / max;

    final slider = TweenAnimationBuilder<double>(
      tween: Tween(end: dragging ? 1 : 0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      builder: (context, t, child) => SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: levels != null ? 2 : 4 + 4 * t,
          activeTrackColor: levels != null ? Colors.transparent : color,
          thumbColor: color,
          inactiveTrackColor: levels != null ? Colors.transparent : rest,
          overlayColor: color.withValues(alpha: 0.12),
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6 + 3 * t),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
          padding: EdgeInsets.zero,
        ),
        child: child!,
      ),
      child: Slider(
        min: 0,
        max: max <= 0 ? 1 : max,
        value: max <= 0 ? 0 : value,
        onChangeStart: max <= 0 ? null : (v) => setState(() => _dragValue = v),
        onChanged: max <= 0 ? null : (v) => setState(() => _dragValue = v),
        // Screen readers say the time, not a percentage.
        semanticFormatterCallback: (v) => formatDuration(Duration(milliseconds: v.round())),
        onChangeEnd: (v) {
          ref.read(audioHandlerProvider).seek(Duration(milliseconds: v.round()));
          setState(() => _dragValue = null);
        },
      ),
    );

    return Column(
      children: [
        SizedBox(
          height: _waveHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: levels == null ? 0 : 1,
                  duration: const Duration(milliseconds: 400),
                  child: levels == null
                      ? const SizedBox.shrink()
                      : CustomPaint(
                          painter: WaveformPainter(levels: levels, progress: progress, played: color, rest: rest),
                        ),
                ),
              ),
              if (max > 0 && !loop.isOff && loop.songId == song?.id)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _AbLoopPainter(loop: loop, totalMs: max, color: color)),
                  ),
                ),
              slider,
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(formatDuration(shown), style: style),
            Text('-${formatDuration(total - shown)}', style: style),
          ],
        ),
      ],
    );
  }
}

/// How finely the seek bar follows the position: the largest step that moves
/// the bar by at most ~2.5 pixels (1/800 of the song each) and divides a
/// second, so the elapsed time still changes exactly on each second. Every
/// step redraws the screen (~15 ms on a modest phone): a 3-minute song moves
/// twice a second, not five times.
int seekBarStepMs(Duration total) {
  final pixels = total.inMilliseconds / 800 * 2.5;
  for (final s in const [1000, 500, 250, 200]) {
    if (s <= pixels) return s;
  }
  return 100;
}

/// The A–B section: a light band from A to B, with a tick at each mark
/// (only A while B isn't set yet).
class _AbLoopPainter extends CustomPainter {
  _AbLoopPainter({required this.loop, required this.totalMs, required this.color});

  final AbLoop loop;
  final double totalMs;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    double x(Duration d) => (d.inMilliseconds / totalMs).clamp(0.0, 1.0) * size.width;
    final tick = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final a = x(loop.a!);
    if (loop.b != null) {
      final b = x(loop.b!);
      canvas.drawRRect(
        RRect.fromLTRBR(a, 2, b, size.height - 2, const Radius.circular(4)),
        Paint()..color = color.withValues(alpha: 0.16),
      );
      canvas.drawLine(Offset(b, 4), Offset(b, size.height - 4), tick);
    }
    canvas.drawLine(Offset(a, 4), Offset(a, size.height - 4), tick);
  }

  @override
  bool shouldRepaint(_AbLoopPainter old) => old.loop != loop || old.totalMs != totalMs || old.color != color;
}
