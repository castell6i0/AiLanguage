import 'package:material_ui/material_ui.dart';

import '../../../../core/result/result.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../l10n/l10n.dart';

class ResendCodeButton extends StatefulWidget {
  const ResendCodeButton({super.key, required this.send});

  final Future<Result<void>> Function() send;

  @override
  State<ResendCodeButton> createState() => _ResendCodeButtonState();
}

class _ResendCodeButtonState extends State<ResendCodeButton> {
  bool _sending = false;

  Future<void> _resend() async {
    if (_sending) return;
    setState(() => _sending = true);
    final result = await widget.send();
    if (!mounted) return;
    setState(() => _sending = false);
    final l = context.l10n;
    final message = switch (result) {
      Ok() => l.codeResent,
      Err(:final failure) => l.failure(failure),
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => AppLinkButton(label: context.l10n.resendCode, onPressed: _resend);
}
