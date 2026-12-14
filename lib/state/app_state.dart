import 'package:flutter/widgets.dart';

import '../core/language.dart';
import '../core/levels.dart';
import '../services/feedback.dart';
import 'progress.dart';

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.state, required super.child});

  final AppState state;

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.state;

  @override
  bool updateShouldNotify(AppScope oldWidget) => oldWidget.state != state;
}

class AppState extends ChangeNotifier {
  AppState({required this.store, Progress? initial}) : progress = initial ?? const Progress();

  final ProgressStore store;
  Progress progress;

  String get languageCode => AppLanguage.contentLanguage(progress.language, systemLanguageTag());

  int get continueLevel {
    final frontier = progress.unlocked.clamp(1, levelCount);
    return frontier;
  }

  Future<void> load() async {
    final saved = await store.load();
    if (saved != null) progress = saved;
    syncFeedback();
    notifyListeners();
  }

  void syncFeedback() {
    AudioService.instance.enabled = progress.sound;
    Haptics.enabled = progress.haptics;
  }

  Future<void> _update(Progress next) async {
    progress = next;
    syncFeedback();
    notifyListeners();
    await store.save(next);
  }

  Future<void> chooseLanguage(String tag) => _update(progress.copyWith(languageChosen: true, language: tag));

  Future<void> setTheme(String theme) => _update(progress.copyWith(theme: theme));

  Future<void> setSound(bool on) => _update(progress.copyWith(sound: on));

  Future<void> setHaptics(bool on) => _update(progress.copyWith(haptics: on));

  Future<void> markHowToSeen() => _update(progress.copyWith(howToSeen: true));

  Future<void> useHint() async {
    if (progress.freeHints <= 0) return;
    await _update(progress.copyWith(freeHints: progress.freeHints - 1));
  }

  /// Keeps the best star count. Clearing the frontier unlocks the next level.
  /// The first clear of a chapter's last level grants one free hint, up to 5.
  Future<void> recordWin(int id, int stars) async {
    final earned = stars.clamp(1, 3);
    final previous = progress.starsFor(id);
    final nextStars = Map<int, int>.of(progress.stars);
    nextStars[id] = previous > earned ? previous : earned;
    final unlocked = (id == progress.unlocked && id < levelCount) ? id + 1 : progress.unlocked;
    var hints = progress.freeHints;
    if (previous == 0 && id % 16 == 0 && hints < 5) hints += 1;
    await _update(progress.copyWith(stars: nextStars, unlocked: unlocked, freeHints: hints));
  }
}
