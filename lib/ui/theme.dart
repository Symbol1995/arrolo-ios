import 'package:material_ui/material_ui.dart';

@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.bgTop,
    required this.bgBottom,
    required this.board,
    required this.boardLine,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.up,
    required this.right,
    required this.down,
    required this.left,
    required this.star,
    required this.card,
    required this.cardEdge,
    required this.danger,
  });

  final Color bgTop;
  final Color bgBottom;
  final Color board;
  final Color boardLine;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color up;
  final Color right;
  final Color down;
  final Color left;
  final Color star;
  final Color card;
  final Color cardEdge;
  final Color danger;

  static const light = GameColors(
    bgTop: Color(0xFFF4EFE6),
    bgBottom: Color(0xFFE3EEEA),
    board: Color(0xFFFFFCF8),
    boardLine: Color(0x140F1C1A),
    ink: Color(0xFF1C2422),
    muted: Color(0xFF6B7672),
    accent: Color(0xFF1B6B64),
    onAccent: Color(0xFFF7F3EC),
    up: Color(0xFF0E6A64),
    right: Color(0xFFC4842F),
    down: Color(0xFFC45C52),
    left: Color(0xFF3C4E96),
    star: Color(0xFFE0A23A),
    card: Color(0xFFFFFCF8),
    cardEdge: Color(0xFFE4D9CC),
    danger: Color(0xFFB5463E),
  );

  static const dark = GameColors(
    bgTop: Color(0xFF10161C),
    bgBottom: Color(0xFF15242A),
    board: Color(0xFF1B242E),
    boardLine: Color(0x14F4EFE6),
    ink: Color(0xFFF4EFE6),
    muted: Color(0xFFA7B2AE),
    accent: Color(0xFF8ED9CF),
    onAccent: Color(0xFF10211F),
    up: Color(0xFF8FE0D6),
    right: Color(0xFFF0C27A),
    down: Color(0xFFF0A8A0),
    left: Color(0xFFB7C4F5),
    star: Color(0xFFF0C27A),
    card: Color(0xFF1B242E),
    cardEdge: Color(0xFF2E3B46),
    danger: Color(0xFFF0A8A0),
  );

  Color arrow(String direction) => switch (direction) {
    'up' => up,
    'right' => right,
    'down' => down,
    _ => left,
  };

  static GameColors of(BuildContext context) => Theme.of(context).extension<GameColors>() ?? light;

  @override
  GameColors copyWith() => this;

  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) => other is GameColors && t >= 0.5 ? other : this;
}

class ArroloTheme {
  ArroloTheme._();

  static ThemeData light() => _build(Brightness.light, GameColors.light, const Color(0xFF1B6B64));
  static ThemeData dark() => _build(Brightness.dark, GameColors.dark, const Color(0xFF8ED9CF));

  static ThemeData _build(Brightness brightness, GameColors game, Color seed) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      surface: game.bgTop,
    ).copyWith(primary: game.accent, onPrimary: game.onAccent, surface: game.bgTop, onSurface: game.ink);
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Outfit',
      fontFamilyFallback: const ['Roboto'],
    );
    final text = base.textTheme;
    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [game],
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 4, color: game.ink),
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.4, color: game.ink),
        headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600, color: game.ink),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: game.ink),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: game.ink),
        bodyLarge: text.bodyLarge?.copyWith(color: game.ink, height: 1.35),
        bodyMedium: text.bodyMedium?.copyWith(color: game.ink, height: 1.4),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          backgroundColor: game.accent,
          foregroundColor: game.onAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          foregroundColor: game.ink,
          side: BorderSide(color: game.cardEdge),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: game.accent)),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: game.ink,
        contentTextStyle: TextStyle(color: game.bgTop),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: game.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? game.onAccent : game.muted),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? game.accent : game.cardEdge),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.comfortable,
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? game.onAccent : game.ink),
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? game.accent : Colors.transparent),
        ),
      ),
    );
  }
}

class GameBackdrop extends StatelessWidget {
  const GameBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.bgTop, colors.bgBottom],
        ),
      ),
      child: child,
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return Material(
      color: colors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.cardEdge),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
