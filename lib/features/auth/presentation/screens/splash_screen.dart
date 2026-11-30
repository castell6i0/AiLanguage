import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../core/widgets/page_shell.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageShell(
      dreamy: true,
      scrollable: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SkyCenter(child: Uni(size: 184, semanticLabel: 'Uni')),
            SizedBox(height: Space.xl),
            Wordmark(),
          ],
        ),
      ),
    );
  }
}
