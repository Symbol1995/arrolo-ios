# Arrolo

Arrow Escape Puzzle for iPhone. Tap an arrow and it slides off the board in the direction it points, when the path is clear. A blocked tap costs a life. Clear the board.

Offline. No account. English, German, and Arabic.

## Play

One hundred and sixty levels. The first four are laid out by hand. The rest are generated so that removing the arrows in one recorded order always clears the board, and the tests play that order back. Difficulty steps up by at most one arrow at a time, and the board only grows when the arrows need the room.

Stars, undo, and hints. A few hints are free, one more arrives at the end of each chapter, and a rewarded ad can earn another. **Arrolo Pro** (`arrolo_remove_ads_pro`) removes ads and includes unlimited hints.

Banners only on the home screen, the level map, and settings. An interstitial, when pacing allows, runs after a level is finished (every third clear, and not twice in twenty seconds). Never mid-level.

## Build

Flutter 3.50, Dart 3.14. iOS plugins use Swift Package Manager.

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

`flutter test` includes a solvability check for every level.

Ad units in git are Google's official test ids. See `lib/config/ads_config.dart` and `docs/IOS_RELEASE.md`.

Bundle id: `app.arrolo.puzzle`.

## CI

`.github/workflows/ios.yml`

- Every push and pull request: analyze, test, privacy-manifest check, unsigned debug iOS build (`flutter build ios --debug --no-codesign`). No secrets.
- Manual run: signed App Store IPA and optional TestFlight upload. That job needs the signing and AdMob secrets listed in `docs/IOS_RELEASE.md`. They are not in this repo yet. The names match the Kinova iOS workflow.

`ios/Runner/PrivacyInfo.xcprivacy` sets `NSPrivacyTracking` to false and does not include `NSPrivacyTrackingDomains`. Tracking set to true with an empty domain list was rejected as ITMS-91064.

## Store

Listing copy in English, German, and Arabic: `docs/APP_STORE_TEXTS.md`.

Screenshots, rendered from the UI:

- 6.7-inch, 1290 × 2796: `docs/store/screenshots/iphone_6_7/`
- 6.5-inch, 1242 × 2688: `docs/store/screenshots/iphone_6_5/`

App icon: `assets/brand/icon.png` (1024) and the iOS icon set.

`tool/shots/shot_app.dart` re-renders those screenshots on the Linux desktop embedder (`flutter create --platforms=linux`, then `flutter run -d linux --target tool/shots/shot_app.dart`).

Outfit is used under the SIL Open Font License. Roboto is included as a fallback under the Apache License 2.0.
