// Checks how Uni's Android voice splits a reply into sentences.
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
}
