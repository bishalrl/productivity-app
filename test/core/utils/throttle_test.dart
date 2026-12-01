import 'package:flutter_test/flutter_test.dart';
import 'package:mydays/core/utils/throttle.dart';

void main() {
  group('shouldAllowThrottledAction', () {
    final now = DateTime.utc(2026, 12, 1, 8);

    test('allows when never written', () {
      expect(
        shouldAllowThrottledAction(
          lastAllowed: null,
          now: now,
          interval: const Duration(minutes: 5),
        ),
        isTrue,
      );
    });

    test('blocks inside throttle window', () {
      expect(
        shouldAllowThrottledAction(
          lastAllowed: now.subtract(const Duration(minutes: 2)),
          now: now,
          interval: const Duration(minutes: 5),
        ),
        isFalse,
      );
    });

    test('allows after throttle window', () {
      expect(
        shouldAllowThrottledAction(
          lastAllowed: now.subtract(const Duration(minutes: 5)),
          now: now,
          interval: const Duration(minutes: 5),
        ),
        isTrue,
      );
    });
  });
}
