import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/submit_state.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/widgets/appearance_buttons.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../auth_providers.dart';
import '../widgets/auth_header.dart';
import '../widgets/resend_code_button.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> with SubmitState {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_emailForm.currentState!.validate()) return;
    final email = _email.text.trim();
    final ok = await submit(() => ref.read(sendPasswordResetProvider)(email));
    if (ok && mounted) setState(() => _sentTo = email);
  }

  Future<void> _reset() async {
    if (!_resetForm.currentState!.validate()) return;
    await submit(() => ref.read(resetPasswordProvider)(
          ResetPasswordParams(email: _sentTo!, code: _code.text, newPassword: _password.text),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PageShell(
      leading: const AppBackButton(fallback: AppRoutes.signIn),
      actions: const [ThemeToggleButton()],
      child: AnimatedSwitcher(
        duration: Motion.medium,
        child: _sentTo == null ? _buildEmailStep(l) : _buildResetStep(l, _sentTo!),
      ),
    );
  }

  Widget _buildEmailStep(AppLocalizations l) {
    return Form(
      key: _emailForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(title: l.forgotTitle, subtitle: l.forgotSubtitle, mood: UniMood.sleepy),
          const SizedBox(height: Space.xxl),
          AppTextField(
            label: l.fieldEmail,
            controller: _email,
            icon: CuteIcons.envelopeSimple,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            validator: (v) => Validators.isEmail(v ?? '') ? null : l.emailInvalid,
            onSubmitted: (_) => _send(),
          ),
          ErrorBanner(message: failure == null ? null : l.failure(failure!)),
          const SizedBox(height: Space.xl),
          AppButton(label: l.sendResetButton, icon: CuteIcons.paperPlaneTilt, busy: busy, onPressed: _send),
        ],
      ),
    );
  }

  Widget _buildResetStep(AppLocalizations l, String email) {
    return Form(
      key: _resetForm,
      child: AutofillGroup(
        child: Column(
          key: const ValueKey('reset'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeader(title: l.forgotSentTitle, subtitle: l.forgotSentBody(email), mood: UniMood.wink),
            const SizedBox(height: Space.xxl),
            AppTextField(
              label: l.fieldCode,
              controller: _code,
              icon: CuteIcons.password,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.oneTimeCode],
              validator: (v) => Validators.isCode(v ?? '') ? null : l.codeInvalid,
            ),
            const SizedBox(height: Space.lg),
            AppTextField(
              label: l.fieldNewPassword,
              controller: _password,
              icon: CuteIcons.lockSimple,
              obscure: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              validator: (v) => Validators.isPassword(v ?? '') ? null : l.passwordShort,
              onSubmitted: (_) => _reset(),
            ),
            Align(alignment: Alignment.centerRight, child: ResendCodeButton(send: () => ref.read(sendPasswordResetProvider)(email))),
            ErrorBanner(message: failure == null ? null : l.failure(failure!)),
            const SizedBox(height: Space.lg),
            AppButton(label: l.resetButton, icon: CuteIcons.shieldCheck, busy: busy, onPressed: _reset),
          ],
        ),
      ),
    );
  }
}
