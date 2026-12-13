import 'package:audifac/widgets/seek_bar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the seek bar moves by at most ~2.5 px a step, on whole seconds', () {
    expect(seekBarStepMs(const Duration(seconds: 30)), 100);
    expect(seekBarStepMs(const Duration(minutes: 1)), 100);
    expect(seekBarStepMs(const Duration(minutes: 3)), 500);
    expect(seekBarStepMs(const Duration(minutes: 10)), 1000);
    expect(seekBarStepMs(const Duration(hours: 10)), 1000);
    expect(seekBarStepMs(Duration.zero), 100);
    for (final d in [1, 30, 60, 180, 300, 600, 3600, 36000]) {
      final total = Duration(seconds: d);
      final step = seekBarStepMs(total);
      // Each step divides a second: the elapsed time still turns on the second.
      expect(1000 % step, 0);
      // And never jumps more than ~2.5 of the bar's 800 parts (short clips aside).
      if (d >= 60) expect(step / total.inMilliseconds * 800, lessThanOrEqualTo(2.5));
    }
  });
}
