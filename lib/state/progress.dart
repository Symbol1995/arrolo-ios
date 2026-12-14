import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/levels.dart';

class Progress {
  const Progress({
    this.languageChosen = false,
    this.language = '',
    this.theme = 'system',
    this.sound = true,
    this.haptics = true,
    this.unlocked = 1,
    this.stars = const {},
    this.freeHints = 3,
    this.howToSeen = false,
  });

  final bool languageChosen;
  final String language;
  final String theme;
  final bool sound;
  final bool haptics;

  /// Highest level id the player may open.
  final int unlocked;
  final Map<int, int> stars;
  final int freeHints;
  final bool howToSeen;

  int starsFor(int id) => stars[id] ?? 0;

  int get totalStars => stars.values.fold(0, (sum, value) => sum + value);

  int get clearedCount => stars.length;

  Progress copyWith({
    bool? languageChosen,
    String? language,
    String? theme,
    bool? sound,
    bool? haptics,
    int? unlocked,
    Map<int, int>? stars,
    int? freeHints,
    bool? howToSeen,
  }) {
    return Progress(
      languageChosen: languageChosen ?? this.languageChosen,
      language: language ?? this.language,
      theme: theme ?? this.theme,
      sound: sound ?? this.sound,
      haptics: haptics ?? this.haptics,
      unlocked: unlocked ?? this.unlocked,
      stars: stars ?? this.stars,
      freeHints: freeHints ?? this.freeHints,
      howToSeen: howToSeen ?? this.howToSeen,
    );
  }

  Map<String, Object?> toJson() => {
    'languageChosen': languageChosen,
    'language': language,
    'theme': theme,
    'sound': sound,
    'haptics': haptics,
    'unlocked': unlocked,
    'stars': stars.map((id, value) => MapEntry('$id', value)),
    'freeHints': freeHints,
    'howToSeen': howToSeen,
  };

  factory Progress.fromJson(Map<String, dynamic> json) {
    final stars = <int, int>{};
    final raw = json['stars'];
    if (raw is Map) {
      raw.forEach((key, value) {
        final id = int.tryParse('$key');
        if (id != null && value is num) stars[id] = value.toInt();
      });
    }
    final unlocked = (json['unlocked'] as num?)?.toInt() ?? 1;
    final hints = (json['freeHints'] as num?)?.toInt() ?? 3;
    return Progress(
      languageChosen: json['languageChosen'] == true,
      language: json['language'] as String? ?? '',
      theme: json['theme'] as String? ?? 'system',
      sound: json['sound'] as bool? ?? true,
      haptics: json['haptics'] as bool? ?? true,
      unlocked: unlocked.clamp(1, levelCount),
      stars: stars,
      freeHints: hints.clamp(0, 99),
      howToSeen: json['howToSeen'] == true,
    );
  }
}

abstract class ProgressStore {
  Future<Progress?> load();
  Future<void> save(Progress progress);
}

class MemoryProgressStore implements ProgressStore {
  Progress? saved;
  @override
  Future<Progress?> load() async => saved;
  @override
  Future<void> save(Progress progress) async => saved = progress;
}

class PrefsProgressStore implements ProgressStore {
  static const key = 'arrolo_progress_v1';

  @override
  Future<Progress?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      return Progress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Progress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(progress.toJson()));
  }
}
