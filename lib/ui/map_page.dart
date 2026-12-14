import 'package:material_ui/material_ui.dart';

import '../core/levels.dart';
import '../l10n/strings.dart';
import '../services/feedback.dart';
import '../state/app_state.dart';
import 'ad_banner.dart';
import 'play_page.dart';
import 'theme.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.jumpToFrontier = true});

  /// Store screenshots leave this false so the first chapter stays in frame.
  final bool jumpToFrontier;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!widget.jumpToFrontier || !mounted || !_scroll.hasClients) return;
      final id = AppScope.of(context).continueLevel;
      final chapterIndex = chapterFor(id) - 1;
      final indexInChapter = (id - 1) % 16;
      final offset = chapterIndex * (64 + 16 * 84.0) + indexInChapter * 84.0;
      final max = _scroll.position.maxScrollExtent;
      _scroll.animateTo(offset.clamp(0, max), duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final strings = S.of(context);
    final colors = GameColors.of(context);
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
                    key: const Key('map-back'),
                    tooltip: strings.close,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: colors.ink),
                  ),
                  Expanded(
                    child: Text(strings.levelMap, style: Theme.of(context).textTheme.titleLarge),
                  ),
                  Icon(Icons.star_rounded, color: colors.star, size: 20),
                  const SizedBox(width: 4),
                  Text('${state.progress.totalStars}', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: state,
                builder: (context, _) {
                  return ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 28),
                    children: [
                      for (var chapter = 1; chapter <= 10; chapter++)
                        _Chapter(chapter: chapter, onOpen: (id) => _open(context, id)),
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

  Future<void> _open(BuildContext context, int id) async {
    final state = AppScope.of(context);
    final strings = S.of(context);
    if (id > state.progress.unlocked) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings.clearPrevious)));
      return;
    }
    AudioService.instance.tap();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PlayPage(level: LevelCatalog.byId(id))));
  }
}

class _Chapter extends StatelessWidget {
  const _Chapter({required this.chapter, required this.onOpen});

  final int chapter;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final colors = GameColors.of(context);
    final start = (chapter - 1) * 16 + 1;
    final levels = [for (var id = start; id < start + 16 && id <= levelCount; id++) LevelCatalog.byId(id)];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              strings.chapterName(chapter),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.accent),
            ),
          ),
          SizedBox(
            height: levels.length * 84,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final rtl = Directionality.of(context) == TextDirection.rtl;
                final width = constraints.maxWidth;
                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(width, levels.length * 84),
                      painter: _PathPainter(count: levels.length, rtl: rtl, color: colors.cardEdge),
                    ),
                    for (var i = 0; i < levels.length; i++)
                      Positioned(
                        left: _x(width, i, rtl) - 30,
                        top: i * 84 + 6,
                        child: _Node(
                          key: Key('level-node-${levels[i].id}'),
                          level: levels[i],
                          onOpen: onOpen,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  double _x(double width, int index, bool rtl) {
    final frac = index.isEven ? (rtl ? 0.72 : 0.30) : (rtl ? 0.28 : 0.70);
    return width * frac;
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter({required this.count, required this.rtl, required this.color});

  final int count;
  final bool rtl;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final path = Path();
    for (var i = 0; i < count; i++) {
      final frac = i.isEven ? (rtl ? 0.72 : 0.30) : (rtl ? 0.28 : 0.70);
      final point = Offset(size.width * frac, i * 84 + 36);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        final prevFrac = (i - 1).isEven ? (rtl ? 0.72 : 0.30) : (rtl ? 0.28 : 0.70);
        final previous = Offset(size.width * prevFrac, (i - 1) * 84 + 36);
        final midY = (previous.dy + point.dy) / 2;
        path.cubicTo(previous.dx, midY, point.dx, midY, point.dx, point.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PathPainter oldDelegate) => oldDelegate.rtl != rtl || oldDelegate.color != color;
}

class _Node extends StatelessWidget {
  const _Node({super.key, required this.level, required this.onOpen});

  final Level level;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final strings = S.of(context);
    final colors = GameColors.of(context);
    final stars = state.progress.starsFor(level.id);
    final locked = level.id > state.progress.unlocked;
    final current = level.id == state.continueLevel && stars == 0;
    final fill = locked ? colors.card : (stars > 0 ? colors.accent : colors.card);
    final fg = stars > 0 ? colors.onAccent : colors.ink;
    return Semantics(
      button: true,
      label: locked ? '${strings.level(level.id)}, ${strings.locked}' : strings.level(level.id),
      child: GestureDetector(
        onTap: () => onOpen(level.id),
        child: SizedBox(
          width: 60,
          child: Column(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: current ? colors.accent : colors.cardEdge, width: current ? 3 : 1),
                ),
                child: locked
                    ? Icon(Icons.lock_rounded, size: 18, color: colors.muted)
                    : Text('${level.id}', style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(
                      Icons.star_rounded,
                      size: 12,
                      color: i < stars ? colors.star : colors.cardEdge,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
