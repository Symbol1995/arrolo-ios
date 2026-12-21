import 'dart:io';

import 'package:arrolo/config/ads_config.dart';
import 'package:arrolo/config/app_config.dart';
import 'package:arrolo/core/ad_logic.dart';
import 'package:arrolo/l10n/strings.dart';
import 'package:arrolo/state/app_state.dart';
import 'package:arrolo/state/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('progress keeps the best stars and unlocks the frontier', () async {
    final state = AppState(store: MemoryProgressStore());
    await state.recordWin(1, 2);
    expect(state.progress.unlocked, 2);
    expect(state.progress.starsFor(1), 2);
    await state.recordWin(1, 3);
    expect(state.progress.starsFor(1), 3);
    await state.recordWin(1, 1);
    expect(state.progress.starsFor(1), 3);
    expect(state.progress.unlocked, 2);
  });

  test('the last level of a chapter grants one hint on the first clear', () async {
    final state = AppState(store: MemoryProgressStore(), initial: const Progress(unlocked: 16, freeHints: 1));
    await state.recordWin(16, 3);
    expect(state.progress.freeHints, 2);
    expect(state.progress.unlocked, 17);
    await state.recordWin(16, 3);
    expect(state.progress.freeHints, 2);
  });

  test('progress json round-trips', () {
    const original = Progress(languageChosen: true, language: 'de', theme: 'dark', unlocked: 12, stars: {1: 3, 2: 1}, freeHints: 2, howToSeen: true);
    final restored = Progress.fromJson(original.toJson());
    expect(restored.language, 'de');
    expect(restored.theme, 'dark');
    expect(restored.unlocked, 12);
    expect(restored.starsFor(1), 3);
    expect(restored.starsFor(2), 1);
    expect(restored.freeHints, 2);
    expect(restored.howToSeen, isTrue);
  });

  test('interstitials can show after the first finished level', () {
    var pacing = const AdPacing();
    final now = DateTime.now().millisecondsSinceEpoch;
    expect(pacing.everyNth, 1);
    expect(pacing.shouldShow(now), isFalse);
    pacing = pacing.onLevelFinished();
    expect(pacing.shouldShow(now), isTrue);
    pacing = pacing.onShown(now);
    expect(pacing.shouldShow(now), isFalse);
    pacing = pacing.onLevelFinished();
    expect(pacing.shouldShow(now), isFalse, reason: 'the minimum gap still applies');
    expect(pacing.shouldShow(now + 20000), isTrue);
  });

  test('ads stay hidden for pro and before the sdk is ready', () {
    expect(AdGate.showAds(isPro: true, mayRequestAds: true, sdkReady: true), isFalse);
    expect(AdGate.showAds(isPro: false, mayRequestAds: true, sdkReady: false), isFalse);
    expect(AdGate.showAds(isPro: false, mayRequestAds: true, sdkReady: true), isTrue);
    expect(AdGate.shouldInitSdk(canRequestAds: false, consentError: true), isTrue);
    expect(AdGate.shouldInitSdk(canRequestAds: false, consentError: false), isFalse);
  });

  test('the ads layer has no hide or screenshot switches', () {
    final sources = [
      File('lib/core/ad_logic.dart').readAsStringSync(),
      File('lib/services/ads_service.dart').readAsStringSync(),
      File('lib/ui/play_page.dart').readAsStringSync(),
      File('lib/ui/map_page.dart').readAsStringSync(),
      File('tool/shots/shot_app.dart').readAsStringSync(),
    ].join('\n');
    expect(sources.contains('forceHidden'), isFalse);
    expect(sources.contains('startCleared'), isFalse);
    expect(sources.contains('jumpToFrontier'), isFalse);
  });

  test('release ids are Google test ids until secrets replace them', () {
    expect(AdsConfig.iosReleaseUsesTestIds, isTrue);
    expect(AppConfig.proProductId, 'arrolo_remove_ads_pro');
    expect(AppConfig.bundleId, 'app.arrolo.puzzle');
  });

  test('privacy manifest does not declare tracking domains', () {
    final text = File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();
    expect(text.contains('<key>NSPrivacyTracking</key>'), isTrue);
    expect(text.contains('<false/>'), isTrue);
    expect(text.contains('NSPrivacyTrackingDomains'), isFalse);
  });

  test('the play screen does not request an interstitial from a tap', () {
    final source = File('lib/ui/play_page.dart').readAsStringSync();
    final tap = source.split('void _onTap')[1].split('void _flashNote')[0];
    expect(tap.contains('afterLevel'), isFalse);
    expect(tap.contains('Interstitial'), isFalse);
    expect(source.contains('afterLevel'), isTrue);
  });

  test('every string exists in German and Arabic with the same placeholders', () {
    final placeholder = RegExp(r'\{\d+\}');
    final english = stringTable['en']!;
    for (final lang in ['de', 'ar']) {
      expect(stringTable[lang]!.keys.toSet(), english.keys.toSet(), reason: lang);
      for (final key in english.keys) {
        final value = stringTable[lang]![key]!;
        expect(value.trim(), isNotEmpty, reason: '$lang.$key');
        expect(
          placeholder.allMatches(value).map((m) => m.group(0)).toList(),
          placeholder.allMatches(english[key]!).map((m) => m.group(0)).toList(),
          reason: '$lang.$key',
        );
      }
    }
    expect(S('ar').isRtl, isTrue);
    expect(S('de').level(4), 'Level 4');
    expect(S('ar').level(4), 'المستوى 4');
  });

  test('workflow names the same secrets and bundle id', () {
    final workflow = File('.github/workflows/ios.yml').readAsStringSync();
    expect(workflow.contains('BUNDLE_ID: app.arrolo.puzzle'), isTrue);
    expect(workflow.contains('flutter build ios --debug --no-codesign'), isTrue);
    for (final secret in [
      'IOS_DIST_CERT_P12_BASE64',
      'IOS_DIST_CERT_PASSWORD',
      'IOS_PROVISION_PROFILE_BASE64',
      'IOS_TEAM_ID',
      'KEYCHAIN_PASSWORD',
      'ASC_KEY_ID',
      'ASC_ISSUER_ID',
      'ASC_API_KEY_P8_BASE64',
      'ADMOB_IOS_APP_ID',
      'ADMOB_IOS_BANNER_ID',
      'ADMOB_IOS_INTERSTITIAL_ID',
      'ADMOB_IOS_REWARDED_ID',
    ]) {
      expect(workflow.contains(secret), isTrue, reason: secret);
    }
  });
}
