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

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, this.email});

  final String? email;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> with SubmitState {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();

  bool get _knowsEmail => widget.email?.isNotEmpty ?? false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_form.currentState!.validate()) return;
    await submit(() => ref.read(verifyEmailProvider)(EmailCodeParams(email: _email.text, code: _code.text)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PageShell(
      leading: const AppBackButton(fallback: AppRoutes.signIn),
      actions: const [ThemeToggleButton()],
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeader(
              title: l.verifyTitle,
              subtitle: _knowsEmail ? l.verifyBody(widget.email!) : l.verifyBodyNoEmail,
              mood: UniMood.wink,
            ),
            const SizedBox(height: Space.xxl),
            if (!_knowsEmail) ...[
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
            ],
            AppTextField(
              label: l.fieldCode,
              controller: _code,
              icon: CuteIcons.password,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              validator: (v) => Validators.isCode(v ?? '') ? null : l.codeInvalid,
              onSubmitted: (_) => _verify(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ResendCodeButton(send: () => ref.read(resendEmailCodeProvider)(_email.text)),
            ),
            ErrorBanner(message: failure == null ? null : l.failure(failure!)),
            const SizedBox(height: Space.lg),
            AppButton(label: l.verifyButton, icon: CuteIcons.shieldCheck, busy: busy, onPressed: _verify),
          ],
        ),
      ),
    );
  }
}
