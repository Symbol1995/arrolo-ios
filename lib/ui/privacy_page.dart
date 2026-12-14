import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../l10n/strings.dart';
import 'theme.dart';

/// Opens the hosted policy when a browser is available. The in-app page is the copy of record.
Future<void> openHostedPolicy() async {
  final uri = Uri.parse(AppConfig.privacyPolicyUrl);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final colors = GameColors.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: strings.close,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: colors.ink),
                  ),
                  Expanded(child: Text(strings.privacyPolicy, style: Theme.of(context).textTheme.titleLarge)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  Text(strings.privacyBody, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  OutlinedButton(onPressed: openHostedPolicy, child: Text(strings.privacyPolicy)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
