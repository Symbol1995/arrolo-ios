import 'package:material_ui/material_ui.dart';

import '../core/language.dart';
import '../l10n/strings.dart';
import '../services/feedback.dart';
import '../state/app_state.dart';
import 'theme.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  late AppLanguage _selected = AppLanguage.preselect(systemLanguageTag());

  @override
  Widget build(BuildContext context) {
    final strings = S(_selected.tag);
    final colors = GameColors.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ARROLO', textAlign: TextAlign.center, style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 12),
              Text(strings.languageTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                strings.languageBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.muted),
              ),
              const SizedBox(height: 28),
              for (final language in AppLanguage.choices) ...[
                _LanguageCard(
                  key: Key('lang-${language.tag}'),
                  label: language.nativeName,
                  selected: _selected == language,
                  onTap: () => setState(() => _selected = language),
                ),
                const SizedBox(height: 10),
              ],
              const Spacer(),
              FilledButton(
                key: const Key('lang-continue'),
                onPressed: () {
                  Haptics.tap();
                  AppScope.of(context).chooseLanguage(_selected.tag);
                },
                child: Text(strings.gotIt),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: selected ? colors.accent : colors.cardEdge, width: selected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            children: [
              Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
              if (selected) Icon(Icons.check_rounded, color: colors.accent),
            ],
          ),
        ),
      ),
    );
  }
}
