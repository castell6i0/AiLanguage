import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../data/fake_conversation_repository.dart';
import '../data/stt/sherpa_moonshine_stt.dart' if (dart.library.js_interop) '../data/stt/moonshine_web_stt.dart';
import '../data/tts/sherpa_supertonic_tts.dart' if (dart.library.js_interop) '../data/tts/web_speech_tts.dart';
import '../data/worker_conversation_repository.dart';
import '../domain/repositories/conversation_repository.dart';
import '../domain/services/speech_to_text_service.dart';
import '../domain/services/text_to_speech_service.dart';
import '../domain/usecases/send_user_turn.dart';
import '../../settings/presentation/settings_controller.dart';

/// From `--dart-define-from-file=env/supabase.json`. Empty: no real AI, Uni uses fixed rules.
const aiWorkerUrl = String.fromEnvironment('AI_WORKER_URL');

final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  if (aiWorkerUrl.isEmpty) return const FakeConversationRepository();
  return switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => WorkerConversationRepository(
      baseUrl: aiWorkerUrl,
      token: () => ref.read(supabaseClientProvider).auth.currentSession?.accessToken,
    ),
    // Local mode has no sign-in token: only works with a local Worker run with DEV_SKIP_AUTH=1.
    BackendMode.local => WorkerConversationRepository(baseUrl: aiWorkerUrl, token: () => null),
  };
});

final sendUserTurnProvider = Provider((ref) => SendUserTurn(ref.watch(conversationRepositoryProvider)));

final speechToTextProvider = Provider<SpeechToTextService>((ref) => createPlatformStt());

final textToSpeechProvider = Provider<TextToSpeechService>(
  (ref) => createPlatformTts(() => ref.read(settingsControllerProvider).voice),
);
