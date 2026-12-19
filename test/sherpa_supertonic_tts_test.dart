// Checks how Uni's Android voice splits a reply into sentences and raises its volume.
import 'dart:typed_data';

import 'package:ai_language/features/conversation/data/tts/sherpa_supertonic_tts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a reply is split after . ! ? and blank pieces are dropped', () {
    expect(SherpaSupertonicTts.sentencesOf("So you mean, I went home. Nice!  What's next?"), [
      'So you mean, I went home.',
      'Nice!',
      "What's next?",
    ]);
    expect(SherpaSupertonicTts.sentencesOf('Hi Uni'), ['Hi Uni']);
    expect(SherpaSupertonicTts.sentencesOf('  '), isEmpty);
    expect(SherpaSupertonicTts.sentencesOf('It costs 3.50 dollars.'), ['It costs 3.50 dollars.']);
  });
  test('a quiet sentence is raised to a 0.9 peak, near-silence at most x8, silence untouched', () {
    expect(SherpaSupertonicTts.louder(Float32List.fromList([0.2, -0.1])), [closeTo(0.9, 1e-6), closeTo(-0.45, 1e-6)]);
    expect(SherpaSupertonicTts.louder(Float32List.fromList([0.01])), [closeTo(0.08, 1e-6)]);
    expect(SherpaSupertonicTts.louder(Float32List(3)), [0, 0, 0]);
  });
}
