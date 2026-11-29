import 'app_user.dart';

sealed class SignUpOutcome {
  const SignUpOutcome();
}

final class SignedUp extends SignUpOutcome {
  const SignedUp(this.user);

  final AppUser user;
}

final class NeedsEmailCode extends SignUpOutcome {
  const NeedsEmailCode(this.email);

  final String email;
}
