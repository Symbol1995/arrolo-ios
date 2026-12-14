/// App-wide constants for the iOS build of Arrolo.
class AppConfig {
  AppConfig._();

  /// Reverse-DNS id. Kinova ships as `app.kinova.fitness`; Arrolo keeps that
  /// shape, with the product in the last label.
  static const bundleId = 'app.arrolo.puzzle';

  /// Non-consumable created in App Store Connect. Removes ads and unlocks unlimited hints.
  static const proProductId = 'arrolo_remove_ads_pro';

  /// Hosted privacy policy. The in-app page is the offline copy of the same text.
  static const privacyPolicyUrl = 'https://symbol1995.github.io/meme-creator-privacy-policy/arrolo/';

  /// Shown in Settings › About. Keep in sync with `version:` in pubspec.yaml.
  static const versionName = '1.0.0';
}
