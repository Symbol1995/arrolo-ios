import 'dart:ui';

/// In-app language. An empty [tag] follows the iPhone language.
enum AppLanguage {
  system('', ''),
  en('en', 'English'),
  de('de', 'Deutsch'),
  ar('ar', 'العربية', rtl: true);

  const AppLanguage(this.tag, this.nativeName, {this.rtl = false});

  final String tag;
  final String nativeName;
  final bool rtl;

  static const choices = [AppLanguage.en, AppLanguage.de, AppLanguage.ar];

  static AppLanguage fromTags(String? tags) {
    final first = (tags ?? '').split(',').first.trim();
    if (first.isEmpty) return AppLanguage.system;
    final lang = first.split('-').first.split('_').first.toLowerCase();
    for (final value in AppLanguage.values) {
      if (value != AppLanguage.system && value.tag == lang) return value;
    }
    return AppLanguage.system;
  }

  /// Explicit choice, otherwise the phone language when we ship it, otherwise English.
  static String contentLanguage(String storedTag, String systemTag) {
    final chosen = fromTags(storedTag);
    if (chosen != AppLanguage.system) return chosen.tag;
    final system = fromTags(systemTag);
    return system != AppLanguage.system ? system.tag : 'en';
  }

  static AppLanguage preselect(String? systemTag) {
    final parsed = fromTags(systemTag);
    return parsed != AppLanguage.system ? parsed : AppLanguage.en;
  }
}

String systemLanguageTag() => PlatformDispatcher.instance.locale.toLanguageTag();
