import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../data/local_auth_repository.dart';
import '../data/supabase_auth_repository.dart';
import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/auth_usecases.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
    BackendMode.local => LocalAuthRepository(ref.watch(sharedPreferencesProvider)),
  },
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges().distinct(),
);

final signInProvider = Provider(
  (ref) => SignInWithEmail(ref.watch(authRepositoryProvider), ref.watch(profileRepositoryProvider)),
);

final signUpProvider = Provider(
  (ref) => SignUpWithEmail(ref.watch(authRepositoryProvider), ref.watch(profileRepositoryProvider)),
);

final verifyEmailProvider = Provider(
  (ref) => VerifyEmail(ref.watch(authRepositoryProvider), ref.watch(profileRepositoryProvider)),
);

final resendEmailCodeProvider = Provider((ref) => ResendEmailCode(ref.watch(authRepositoryProvider)));

final sendPasswordResetProvider = Provider((ref) => SendPasswordReset(ref.watch(authRepositoryProvider)));

final resetPasswordProvider = Provider((ref) => ResetPassword(ref.watch(authRepositoryProvider)));

final signOutProvider = Provider((ref) => SignOut(ref.watch(authRepositoryProvider)));
