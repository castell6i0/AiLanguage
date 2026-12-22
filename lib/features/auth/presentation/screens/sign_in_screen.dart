import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/submit_state.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/widgets/appearance_buttons.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../auth_providers.dart';
import '../widgets/auth_header.dart';
import '../widgets/reactive_uni.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> with SubmitState {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  final _uni = UniReactions();

  @override
  void initState() {
    super.initState();
    _uni
      ..watch(_email)
      ..watch(_password)
      ..watchSecret(_passwordFocus);
  }

  @override
  void dispose() {
    _uni.dispose();
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) {
      _uni.wrong();
      return;
    }
    await submit(() => ref.read(signInProvider)(
          SignInParams(email: _email.text, password: _password.text),
        ));
    if (!mounted) return;
    switch (failure) {
      case AuthFailure(code: AuthErrorCode.emailNotConfirmed):
        context.go(AppRoutes.verifyEmail, extra: _email.text.trim());
      case _?:
        _uni.wrong();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PageShell(
      leading: const AppBackButton(fallback: AppRoutes.welcome),
      actions: const [ThemeToggleButton()],
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(title: l.signInTitle, subtitle: l.signInSubtitle, reactions: _uni),
              const SizedBox(height: Space.xxl),
              AppTextField(
                label: l.fieldEmail,
                controller: _email,
                icon: CuteIcons.envelopeSimple,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (v) => Validators.isEmail(v ?? '') ? null : l.emailInvalid,
              ),
              const SizedBox(height: Space.lg),
              AppTextField(
                label: l.fieldPassword,
                controller: _password,
                icon: CuteIcons.lockSimple,
                obscure: true,
                focusNode: _passwordFocus,
                onRevealChanged: _uni.revealed,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                // Passwords from before the 8-character rule must still get in.
                validator: (v) => (v ?? '').isEmpty ? l.passwordEmpty : null,
                onSubmitted: (_) => _signIn(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: AppLinkButton(
                  label: l.forgotLink,
                  onPressed: () => context.go(AppRoutes.forgotPassword),
                ),
              ),
              ErrorBanner(message: failure == null ? null : l.failure(failure!)),
              const SizedBox(height: Space.lg),
              AppButton(
                label: l.signInButton,
                icon: CuteIcons.signIn,
                busy: busy,
                onPressed: _signIn,
              ),
              const SizedBox(height: Space.xl),
              AuthSwitchLine(
                prompt: l.noAccount,
                action: l.goSignUp,
                onPressed: () => context.go(AppRoutes.signUp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
