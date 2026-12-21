import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../data/fake_conversation_repository.dart';
import '../data/local_conversation_history_repository.dart';
import '../data/stt/sherpa_moonshine_stt.dart' if (dart.library.js_interop) '../data/stt/moonshine_web_stt.dart';
import '../data/supabase_conversation_history_repository.dart';
import '../data/tts/sherpa_supertonic_tts.dart' if (dart.library.js_interop) '../data/tts/web_speech_tts.dart';
import '../data/worker_conversation_repository.dart';
import '../domain/entities/talk.dart';
import '../domain/repositories/conversation_history_repository.dart';
import '../domain/repositories/conversation_repository.dart';
import '../domain/services/speech_to_text_service.dart';
import '../domain/services/text_to_speech_service.dart';
import '../domain/usecases/review_talk.dart';
import '../domain/usecases/send_user_turn.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../settings/presentation/settings_controller.dart';

/// From `--dart-define-from-file=env/supabase.json`. Empty: no real AI, Uni uses fixed rules.
const aiWorkerUrl = String.fromEnvironment('AI_WORKER_URL');

final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  if (aiWorkerUrl.isEmpty) return const FakeConversationRepository();
  LearnerLevel level() => ref.read(currentProfileProvider).value?.level ?? UserProfile.defaultLevel;
  return switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => WorkerConversationRepository(
      baseUrl: aiWorkerUrl,
      token: () => ref.read(supabaseClientProvider).auth.currentSession?.accessToken,
      level: level,
    ),
    // Local mode has no sign-in token: only works with a local Worker run with DEV_SKIP_AUTH=1.
    BackendMode.local => WorkerConversationRepository(baseUrl: aiWorkerUrl, token: () => null, level: level),
  };
});

final sendUserTurnProvider = Provider((ref) => SendUserTurn(ref.watch(conversationRepositoryProvider)));

final conversationHistoryRepositoryProvider = Provider<ConversationHistoryRepository>(
  (ref) => switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => SupabaseConversationHistoryRepository(ref.watch(supabaseClientProvider)),
    BackendMode.local => LocalConversationHistoryRepository(
      ref.watch(sharedPreferencesProvider),
      ref.watch(authStateProvider).value?.uid ?? '',
    ),
  },
);

final reviewTalkProvider = Provider(
  (ref) => ReviewTalk(ref.watch(conversationRepositoryProvider), ref.watch(conversationHistoryRepositoryProvider)),
);

/// The talk the review shows. Not the route's `extra`: the router drops that each time it refreshes.
final finishedTalkProvider = NotifierProvider<FinishedTalk, Talk?>(FinishedTalk.new);

class FinishedTalk extends Notifier<Talk?> {
  @override
  Talk? build() {
    ref.watch(authStateProvider.select((user) => user.value?.uid));
    return null;
  }

  void set(Talk talk) => state = talk;
}

final speechToTextProvider = Provider<SpeechToTextService>((ref) => createPlatformStt());

final textToSpeechProvider = Provider<TextToSpeechService>(
  (ref) => createPlatformTts(() => ref.read(settingsControllerProvider).voice),
);
