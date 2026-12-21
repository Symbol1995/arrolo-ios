import 'package:arrolo/core/levels.dart';
import 'package:arrolo/main.dart';
import 'package:arrolo/state/app_state.dart';
import 'package:arrolo/state/progress.dart';
import 'package:arrolo/ui/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> pumpFresh(WidgetTester tester) async {
    final state = AppState(store: MemoryProgressStore());
    await tester.pumpWidget(ArroloApp(state: state));
    await tester.pump();
    return state;
  }

  testWidgets('a fresh install clears level 1', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = await pumpFresh(tester);
    expect(find.byKey(const Key('lang-continue')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lang-en')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lang-continue')));
    await tester.pumpAndSettle();

    expect(state.progress.languageChosen, isTrue);
    expect(find.byKey(const Key('continue-play')), findsOneWidget);
    expect(find.text('Remove ads'), findsOneWidget);
    await tester.tap(find.byKey(const Key('continue-play')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('howto-got-it')), findsOneWidget);
    await tester.tap(find.byKey(const Key('howto-got-it')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint')), findsOneWidget);

    await tester.tap(find.byKey(const Key('arrow-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('win-panel')), findsOneWidget);
    expect(state.progress.starsFor(1), 3);
    expect(state.progress.unlocked, 2);

    await tester.tap(find.byKey(const Key('win-next')));
    await tester.pumpAndSettle();
    expect(find.text('Level 2'), findsWidgets);
  });

  testWidgets('remove ads and rewarded hints are available on a fresh install', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(
      store: MemoryProgressStore(),
      initial: const Progress(languageChosen: true, language: 'en', howToSeen: true, freeHints: 0),
    );
    await tester.pumpWidget(ArroloApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Remove ads'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buy-pro')), findsOneWidget);
    expect(find.text('Remove ads'), findsWidgets);

    await tester.tap(find.byKey(const Key('settings-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('continue-play')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint')), findsOneWidget);

    await tester.tap(find.byKey(const Key('hint')));
    await tester.pumpAndSettle();
    expect(find.text('Unlock a hint'), findsOneWidget);
    expect(find.byKey(const Key('hint-watch')), findsOneWidget);
  });

  testWidgets('blocked tap shakes and undo restores the life', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(
      store: MemoryProgressStore(),
      initial: const Progress(languageChosen: true, language: 'en', howToSeen: true, unlocked: 2),
    );
    await tester.pumpWidget(ArroloApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-map')));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsWidgets);
    await tester.tap(find.byKey(const Key('level-node-2')));
    await tester.pumpAndSettle();

    final livesBefore = livesFor(2);
    expect(find.text('$livesBefore'), findsOneWidget);
    await tester.tap(find.byKey(const Key('arrow-0')));
    await tester.pump();
    expect(find.text('${livesBefore - 1}'), findsOneWidget);
    expect(find.text('Blocked'), findsOneWidget);

    await tester.tap(find.byKey(const Key('undo')));
    await tester.pump();
    expect(find.text('$livesBefore'), findsOneWidget);
  });

  testWidgets('Arabic lays out right to left and settings persist', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(
      store: MemoryProgressStore(),
      initial: const Progress(languageChosen: true, language: 'ar', howToSeen: true, unlocked: 4, stars: {1: 3, 2: 2, 3: 1}),
    );
    await tester.pumpWidget(ArroloApp(state: state));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(HomePage))), TextDirection.rtl);

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('toggle-sound')));
    await tester.pumpAndSettle();
    expect(state.progress.sound, isFalse);

    await tester.tap(find.byKey(const Key('settings-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-map')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('level-node-4')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
