import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_conversation_repository.dart';
import '../data/stt/unsupported_stt.dart' if (dart.library.js_interop) '../data/stt/moonshine_web_stt.dart';
import '../data/tts/silent_tts.dart' if (dart.library.js_interop) '../data/tts/web_speech_tts.dart';
import '../domain/repositories/conversation_repository.dart';
import '../domain/services/speech_to_text_service.dart';
import '../domain/services/text_to_speech_service.dart';
import '../domain/usecases/send_user_turn.dart';

final conversationRepositoryProvider = Provider<ConversationRepository>((ref) => const FakeConversationRepository());

final sendUserTurnProvider = Provider((ref) => SendUserTurn(ref.watch(conversationRepositoryProvider)));

final speechToTextProvider = Provider<SpeechToTextService>((ref) => createPlatformStt());

final textToSpeechProvider = Provider<TextToSpeechService>((ref) => createPlatformTts());
