import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/submit_state.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/widgets/appearance_buttons.dart';
import '../../domain/entities/sign_up_outcome.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../auth_providers.dart';
import '../widgets/auth_header.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> with SubmitState {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_form.currentState!.validate()) return;
    SignUpOutcome? outcome;
    await submit(() async {
      final result = await ref.read(signUpProvider)(
        SignUpParams(name: _name.text, email: _email.text, password: _password.text),
      );
      if (result case Ok(:final value)) outcome = value;
      return result;
    });
    if (outcome case NeedsEmailCode(:final email) when mounted) {
      context.go(AppRoutes.verifyEmail, extra: email);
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
              AuthHeader(title: l.signUpTitle, subtitle: l.signUpSubtitle, mood: UniMood.wink),
              const SizedBox(height: Space.xxl),
              AppTextField(
                label: l.fieldName,
                controller: _name,
                icon: CuteIcons.smiley,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.nickname],
                validator: (v) {
                  if (!Validators.isName(v ?? '')) return l.nameRequired;
                  if (!Validators.isShortName(v!)) return l.nameTooLong;
                  return null;
                },
              ),
              const SizedBox(height: Space.lg),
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
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                validator: (v) => Validators.isPassword(v ?? '') ? null : l.passwordShort,
                onSubmitted: (_) => _signUp(),
              ),
              ErrorBanner(message: failure == null ? null : l.failure(failure!)),
              const SizedBox(height: Space.xl),
              AppButton(
                label: l.signUpButton,
                icon: CuteIcons.userPlus,
                busy: busy,
                onPressed: _signUp,
              ),
              const SizedBox(height: Space.xl),
              AuthSwitchLine(
                prompt: l.haveAccount,
                action: l.goSignIn,
                onPressed: () => context.go(AppRoutes.signIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
