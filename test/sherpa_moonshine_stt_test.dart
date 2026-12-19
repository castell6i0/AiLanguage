// Checks the Android mic's PCM conversion and loudness meter.
import 'dart:typed_data';

import 'package:ai_language/features/conversation/data/stt/sherpa_moonshine_stt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pcm16 becomes samples in -1..1', () {
    final s = SherpaMoonshineStt.samplesOf(Uint8List.fromList([0x00, 0x80, 0xff, 0x7f, 0x00, 0x00]));
    expect(s, [-1.0, closeTo(1.0, 0.001), 0.0]);
  });

  test('level is 0 for silence, capped at 1 when loud', () {
    expect(SherpaMoonshineStt.levelOf(Float32List(1600)), 0);
    expect(SherpaMoonshineStt.levelOf(Float32List(0)), 0);
    expect(SherpaMoonshineStt.levelOf(Float32List(1600)..fillRange(0, 1600, 0.5)), 1);
    expect(SherpaMoonshineStt.levelOf(Float32List(1600)..fillRange(0, 1600, 0.01)), closeTo(0.08, 0.001));
  });
}
