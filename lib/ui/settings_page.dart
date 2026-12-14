import 'package:material_ui/material_ui.dart';

import '../config/ads_config.dart';
import '../config/app_config.dart';
import '../core/language.dart';
import '../l10n/strings.dart';
import '../services/ads_service.dart';
import '../services/purchase_service.dart';
import '../state/app_state.dart';
import 'ad_banner.dart';
import 'privacy_page.dart';
import 'theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    AdsService.instance.addListener(_rebuild);
    PurchaseService.instance.addListener(_rebuild);
  }

  @override
  void dispose() {
    AdsService.instance.removeListener(_rebuild);
    PurchaseService.instance.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final strings = S.of(context);
    final colors = GameColors.of(context);
    final ads = AdsService.instance;
    final purchases = PurchaseService.instance;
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
                    key: const Key('settings-back'),
                    tooltip: strings.close,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: colors.ink),
                  ),
                  Text(strings.settings, style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: state,
                builder: (context, _) {
                  final progress = state.progress;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    children: [
                      _Label(strings.settingsGeneral),
                      SoftCard(
                        child: Column(
                          children: [
                            _SwitchRow(
                              label: strings.sound,
                              value: progress.sound,
                              switchKey: const Key('toggle-sound'),
                              onChanged: state.setSound,
                            ),
                            Divider(height: 1, color: colors.cardEdge),
                            _SwitchRow(
                              label: strings.haptics,
                              value: progress.haptics,
                              switchKey: const Key('toggle-haptics'),
                              onChanged: state.setHaptics,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(strings.theme, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: [
                          ButtonSegment(value: 'system', label: Text(strings.themeSystem)),
                          ButtonSegment(value: 'light', label: Text(strings.themeLight)),
                          ButtonSegment(value: 'dark', label: Text(strings.themeDark)),
                        ],
                        selected: {progress.theme},
                        onSelectionChanged: (value) => state.setTheme(value.first),
                      ),
                      const SizedBox(height: 18),
                      Text(strings.language, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SoftCard(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            for (final language in AppLanguage.choices)
                              ListTile(
                                key: Key('settings-lang-${language.tag}'),
                                title: Text(language.nativeName),
                                trailing: progress.language == language.tag ? Icon(Icons.check_rounded, color: colors.accent) : null,
                                onTap: () => state.chooseLanguage(language.tag),
                              ),
                            ListTile(
                              title: Text(strings.usePhone),
                              trailing: progress.language.isEmpty ? Icon(Icons.check_rounded, color: colors.accent) : null,
                              onTap: () => state.chooseLanguage(''),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Label(strings.settingsPro),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(ads.isPro ? strings.proOwned : strings.removeAdsBody),
                            const SizedBox(height: 12),
                            if (!ads.isPro)
                              FilledButton(
                                key: const Key('buy-pro'),
                                onPressed: purchases.pending ? null : () => _buy(context),
                                child: Text(purchases.price == null ? strings.removeAds : strings.proPrice(purchases.price!)),
                              ),
                            TextButton(onPressed: () => _restore(context), child: Text(strings.restore)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Label(strings.settingsPrivacy),
                      SoftCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(strings.privacyPolicy),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyPage())),
                            ),
                            Divider(height: 1, color: colors.cardEdge),
                            ListTile(
                              key: const Key('ad-privacy'),
                              title: Text(strings.adPrivacy),
                              subtitle: Text(strings.privacy, style: TextStyle(color: colors.muted)),
                              onTap: () => AdsService.instance.showPrivacyOptions(),
                            ),
                            Divider(height: 1, color: colors.cardEdge),
                            ListTile(
                              title: Text(strings.howTo),
                              onTap: () => _howTo(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Label(strings.settingsAbout),
                      SoftCard(
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset('assets/brand/icon.png', width: 72, height: 72),
                            ),
                            const SizedBox(height: 10),
                            Text('Arrolo', style: Theme.of(context).textTheme.titleLarge),
                            Text(strings.versionLabel(AppConfig.versionName), style: TextStyle(color: colors.muted)),
                            const SizedBox(height: 6),
                            Text(strings.offlineNote, textAlign: TextAlign.center, style: TextStyle(color: colors.muted)),
                            if (AdsConfig.usesTestIds) ...[
                              const SizedBox(height: 8),
                              Text(strings.testAdsNote, style: TextStyle(color: colors.muted, fontSize: 12)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const MenuBanner(),
          ],
        ),
      ),
    );
  }

  Future<void> _buy(BuildContext context) async {
    final strings = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await PurchaseService.instance.buy();
    if (!ok && context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(strings.restoreUnavailable)));
    }
  }

  Future<void> _restore(BuildContext context) async {
    final strings = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await PurchaseService.instance.restore();
    if (!context.mounted) return;
    final message = switch (result) {
      RestoreResult.restored => strings.restored,
      RestoreResult.none => strings.restoreNone,
      RestoreResult.unavailable => strings.restoreUnavailable,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _howTo(BuildContext context) async {
    final strings = S.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: GameColors.of(context).card,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.howToTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(strings.howToBody),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(strings.gotIt)),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.value, required this.onChanged, required this.switchKey});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key switchKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
        Switch(key: switchKey, value: value, onChanged: onChanged),
      ],
    );
  }
}

