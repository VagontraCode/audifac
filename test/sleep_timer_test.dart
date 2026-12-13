import 'package:audifac/providers/sleep_timer_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fade: full until the fade starts, silent at the end, squared in between', () {
    const fade = Duration(seconds: 30);
    expect(sleepFadeVolume(const Duration(minutes: 5), fade), 1);
    expect(sleepFadeVolume(fade, fade), 1);
    expect(sleepFadeVolume(const Duration(seconds: 15), fade), closeTo(0.25, 1e-9));
    expect(sleepFadeVolume(Duration.zero, fade), 0);
    expect(sleepFadeVolume(const Duration(seconds: -3), fade), 0);
  });

  test('ticks once a second, four times a second near the end', () {
    const fade = Duration(seconds: 8);
    expect(sleepTickInterval(null, fade), const Duration(seconds: 1));
    expect(sleepTickInterval(const Duration(minutes: 3), fade), const Duration(seconds: 1));
    expect(sleepTickInterval(const Duration(seconds: 10), fade), const Duration(milliseconds: 250));
    expect(sleepTickInterval(const Duration(seconds: 2), fade), const Duration(milliseconds: 250));
  });

  test('state is equal to the second, so ticks within a second notify nobody', () {
    const a = SleepTimerState(mode: SleepMode.endOfTrack, remaining: Duration(milliseconds: 12100));
    const b = SleepTimerState(mode: SleepMode.endOfTrack, remaining: Duration(milliseconds: 12900));
    const c = SleepTimerState(mode: SleepMode.endOfTrack, remaining: Duration(milliseconds: 11900));
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == c, isFalse);
    expect(a == const SleepTimerState(mode: SleepMode.endOfQueue, remaining: Duration(milliseconds: 12100)), isFalse);
  });
}
