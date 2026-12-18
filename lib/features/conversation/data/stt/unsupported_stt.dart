import '../../../../core/error/failure.dart';
import '../../domain/services/speech_to_text_service.dart';

/// Platforms without speech input yet (Android comes later): the chat
/// switches to typing.
class UnsupportedStt implements SpeechToTextService {
  const UnsupportedStt();

  static const _failure = SpeechFailure(SpeechError.unsupported);

  @override
  Future<void> warmUp() async => throw _failure;

  @override
  Future<void> start() async => throw _failure;

  @override
  Future<String> stop() async => '';

  @override
  Stream<double> get level => const Stream.empty();

  @override
  Stream<void> get silence => const Stream.empty();
}

SpeechToTextService createPlatformStt() => const UnsupportedStt();
