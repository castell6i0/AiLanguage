// The blurred Uni behind the learning pages: spins in bursts, faces the learner in between.
import 'package:ai_language/core/widgets/uni_backdrop.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double at(int ms) => UniBackdrop.turnAt(Duration(milliseconds: ms));

  test('spins, rests facing the learner, and starts over', () {
    expect(at(0), 0);
    expect(at(1100), isNot(closeTo(0, 0.01)));
    for (final ms in [2600, 3500, 4999, 5000]) {
      expect(at(ms), 0, reason: '$ms');
    }
    expect(at(6100), closeTo(at(1100), 1e-9));
  });

  test('never turns 3 times a second or faster', () {
    for (var ms = 0; ms < 5000; ms += 10) {
      final step = (at(ms + 10) - at(ms)) % 1;
      expect(step, lessThan(0.03), reason: '$ms');
    }
  });
}
