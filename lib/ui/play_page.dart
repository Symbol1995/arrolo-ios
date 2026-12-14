import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/levels.dart';
import '../core/session.dart';
import '../l10n/strings.dart';
import '../services/ads_service.dart';
import '../services/feedback.dart';
import '../state/app_state.dart';
import 'board_view.dart';
import 'theme.dart';

class PlayPage extends StatefulWidget {
  const PlayPage({super.key, required this.level, this.startCleared = false});

  final Level level;

  /// Store-screenshot hook. Production always leaves this false.
  final bool startCleared;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  late final Session _session = Session(widget.level);
  int? _leavingId;
  int? _shakeId;
  int _shakeNonce = 0;
  int? _highlightId;
  String? _note;
  int _noteToken = 0;
  Timer? _noteTimer;
  var _recorded = false;
  var _howToOpen = false;

  bool get _busy => _leavingId != null;

  @override
  void initState() {
    super.initState();
    if (widget.startCleared) {
      for (final id in widget.level.solution) {
        _session.commitRemove(id);
      }
      _recorded = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeHowTo());
  }

  void _maybeHowTo() {
    if (!mounted || _howToOpen) return;
    final state = AppScope.of(context);
    if (widget.level.id == 1 && !state.progress.howToSeen) {
      _howToOpen = true;
      _showHowTo();
    }
  }

  Future<void> _showHowTo() async {
    final strings = S.of(context);
    final state = AppScope.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: GameColors.of(context).card,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(strings.howToTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(strings.howToShort, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),
              FilledButton(
                key: const Key('howto-got-it'),
                onPressed: () => Navigator.pop(context),
                child: Text(strings.gotIt),
              ),
            ],
          ),
        );
      },
    );
    if (mounted) await state.markHowToSeen();
  }

  void _onTap(int id) {
    if (_busy || _session.won || _session.failed) return;
    final strings = S.of(context);
    final result = _session.tap(id);
    switch (result.kind) {
      case TapKind.clear:
        setState(() {
          _leavingId = id;
          _highlightId = null;
          _note = null;
        });
        AudioService.instance.slide();
        Haptics.tap();
      case TapKind.blocked:
      case TapKind.failed:
        setState(() {
          _shakeId = id;
          _shakeNonce++;
          _highlightId = null;
          _note = strings.blocked;
        });
        _flashNote();
        AudioService.instance.block();
        Haptics.blocked();
      case TapKind.ignored:
        break;
    }
  }

  void _flashNote() {
    _noteTimer?.cancel();
    final token = ++_noteToken;
    _noteTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted && _noteToken == token) setState(() => _note = null);
    });
  }

  @override
  void dispose() {
    _noteTimer?.cancel();
    super.dispose();
  }

  void _onLeaveDone() {
    final id = _leavingId;
    if (id == null) return;
    _session.commitRemove(id);
    setState(() => _leavingId = null);
    if (_session.won && !_recorded) {
      _recorded = true;
      AppScope.of(context).recordWin(widget.level.id, _session.stars);
      AudioService.instance.win();
      Haptics.win();
    }
  }

  void _undo() {
    if (_busy || !_session.canUndo) return;
    _session.undo();
    setState(() {
      _highlightId = null;
      _note = null;
      _recorded = false;
    });
    Haptics.tap();
  }

  void _restart() {
    _session.restart();
    setState(() {
      _leavingId = null;
      _highlightId = null;
      _note = null;
      _recorded = false;
    });
    Haptics.tap();
  }

  Future<void> _hint() async {
    if (_busy || _session.won || _session.failed) return;
    final id = _session.hint();
    if (id == null) return;
    final state = AppScope.of(context);
    final strings = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (AdsService.instance.isPro || state.progress.freeHints > 0) {
      if (!AdsService.instance.isPro) await state.useHint();
      if (!mounted) return;
      setState(() => _highlightId = id);
      Haptics.tap();
      return;
    }
    final watch = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.watchTitle),
        content: Text(strings.watchBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(strings.notNow)),
          FilledButton(
            key: const Key('hint-watch'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.watchForHint),
          ),
        ],
      ),
    );
    if (watch != true || !mounted) return;
    AdsService.instance.showRewarded(
      onReward: () {
        if (mounted) setState(() => _highlightId = id);
      },
      onUnavailable: () => messenger.showSnackBar(SnackBar(content: Text(strings.adUnavailable))),
    );
  }

  void _leave(String? result) {
    if (!_session.won) {
      Navigator.pop(context, result);
      return;
    }
    AdsService.instance.afterLevel(() {
      if (mounted) Navigator.pop(context, result);
    });
  }

  void _next() {
    final nextId = widget.level.id + 1;
    AdsService.instance.afterLevel(() {
      if (!mounted) return;
      if (nextId > levelCount) {
        Navigator.pop(context);
        return;
      }
      Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => PlayPage(level: LevelCatalog.byId(nextId))));
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final colors = GameColors.of(context);
    final state = AppScope.of(context);
    final pro = AdsService.instance.isPro;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        key: const Key('play-close'),
                        tooltip: strings.close,
                        onPressed: () => _leave(null),
                        icon: Icon(Icons.close_rounded, color: colors.ink),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(strings.level(widget.level.id), style: Theme.of(context).textTheme.titleLarge),
                            Text(
                              strings.chapterName(widget.level.chapter),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted),
                            ),
                          ],
                        ),
                      ),
                      _Lives(lives: _session.lives, label: strings.livesLeft(_session.lives)),
                    ],
                  ),
                ),
                SizedBox(
                  height: 28,
                  child: Center(
                    child: Text(
                      _note ?? strings.arrowsLeft(_session.board.arrows.length),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: _note == null ? colors.muted : colors.danger),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: BoardView(
                          board: _session.board,
                          leavingId: _leavingId,
                          shakeId: _shakeId,
                          shakeNonce: _shakeNonce,
                          highlightId: _highlightId,
                          onTap: _onTap,
                          onLeaveDone: _onLeaveDone,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Row(
                    children: [
                      _Tool(
                        key: const Key('undo'),
                        icon: Icons.undo_rounded,
                        label: strings.undo,
                        enabled: _session.canUndo && !_busy,
                        onPressed: _undo,
                      ),
                      _Tool(
                        key: const Key('hint'),
                        icon: Icons.lightbulb_outline_rounded,
                        label: strings.hint,
                        badge: pro ? '∞' : '${state.progress.freeHints}',
                        enabled: !_busy && !_session.won && !_session.failed,
                        onPressed: _hint,
                      ),
                      _Tool(
                        key: const Key('restart'),
                        icon: Icons.refresh_rounded,
                        label: strings.restart,
                        enabled: !_busy,
                        onPressed: _restart,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_session.won)
              _ResultCard(
                key: const Key('win-panel'),
                title: strings.winTitle,
                subtitle: _session.stars == 3 ? strings.winPerfect : strings.winBody,
                stars: _session.stars,
                primary: strings.next,
                primaryKey: const Key('win-next'),
                onPrimary: _next,
                secondary: strings.map,
                onSecondary: () => _leave('map'),
              ),
            if (_session.failed)
              _ResultCard(
                key: const Key('fail-panel'),
                title: strings.failTitle,
                subtitle: strings.failBody,
                stars: 0,
                primary: strings.undo,
                primaryKey: const Key('fail-undo'),
                onPrimary: _undo,
                secondary: strings.retry,
                onSecondary: _restart,
              ),
          ],
        ),
      ),
    );
  }
}

class _Lives extends StatelessWidget {
  const _Lives({required this.lives, required this.label});

  final int lives;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return Semantics(
      label: label,
      child: Container(
        key: const Key('lives'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.cardEdge),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_rounded, size: 16, color: colors.danger),
            const SizedBox(width: 6),
            Text('$lives', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    final tone = enabled ? colors.ink : colors.muted.withValues(alpha: 0.45);
    return Expanded(
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: TextButton(
          onPressed: enabled ? onPressed : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge != null,
                label: Text(badge ?? ''),
                backgroundColor: colors.accent,
                textColor: colors.onAccent,
                child: Icon(icon, color: tone),
              ),
              const SizedBox(height: 2),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: tone, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatefulWidget {
  const _ResultCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.stars,
    required this.primary,
    required this.primaryKey,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
  });

  final String title;
  final String subtitle;
  final int stars;
  final String primary;
  final Key primaryKey;
  final VoidCallback onPrimary;
  final String secondary;
  final VoidCallback onSecondary;

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 720))..forward();

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x6610161C),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: SoftCard(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(widget.subtitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.muted)),
                  const SizedBox(height: 16),
                  AnimatedBuilder(
                    animation: _pop,
                    builder: (context, _) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Transform.scale(
                              scale: _scale(i),
                              child: Icon(
                                Icons.star_rounded,
                                size: 36,
                                color: i < widget.stars ? colors.star : colors.cardEdge,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(key: widget.primaryKey, onPressed: widget.onPrimary, child: Text(widget.primary)),
                  ),
                  TextButton(onPressed: widget.onSecondary, child: Text(widget.secondary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _scale(int index) {
    final t = ((_pop.value * 3) - index).clamp(0.0, 1.0);
    return 0.4 + Curves.easeOutBack.transform(t) * 0.6;
  }
}
