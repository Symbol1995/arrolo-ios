import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/board.dart';
import '../core/levels.dart';
import '../l10n/strings.dart';
import '../services/ads_service.dart';
import '../services/feedback.dart';
import '../state/app_state.dart';
import 'ad_banner.dart';
import 'board_view.dart';
import 'map_page.dart';
import 'play_page.dart';
import 'settings_page.dart';
import 'theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final strings = S.of(context);
        final colors = GameColors.of(context);
        final stars = state.progress.totalStars;
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      Row(
                        children: [
                          const Spacer(),
                          IconButton(
                            key: const Key('open-settings'),
                            tooltip: strings.settings,
                            onPressed: () {
                              AudioService.instance.tap();
                              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
                            },
                            icon: Icon(Icons.settings_rounded, color: colors.ink),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('ARROLO', textAlign: TextAlign.center, style: Theme.of(context).textTheme.displaySmall),
                      const SizedBox(height: 8),
                      Text(
                        strings.tagline,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.muted),
                      ),
                      const SizedBox(height: 28),
                      const Center(child: SizedBox(width: 240, child: _Jewel())),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star_rounded, color: colors.star, size: 22),
                          const SizedBox(width: 6),
                          Text('$stars', style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 22),
                      FilledButton(
                        key: const Key('continue-play'),
                        onPressed: () => _openLevel(context, state.continueLevel),
                        child: Text(strings.level(state.continueLevel)),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        key: const Key('open-map'),
                        onPressed: () {
                          AudioService.instance.tap();
                          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MapPage()));
                        },
                        child: Text(strings.levelMap),
                      ),
                      if (!AdsService.instance.isPro) ...[
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
                          },
                          child: Text(strings.removeAds),
                        ),
                      ],
                    ],
                  ),
                ),
                const MenuBanner(),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openLevel(BuildContext context, int id) async {
    AudioService.instance.tap();
    Haptics.tap();
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => PlayPage(level: LevelCatalog.byId(id))),
    );
    if (result == 'map' && context.mounted) {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MapPage()));
    }
  }
}

class _Jewel extends StatefulWidget {
  const _Jewel();

  @override
  State<_Jewel> createState() => _JewelState();
}

class _JewelState extends State<_Jewel> {
  final Level _level = LevelCatalog.byId(3);
  late Board _board = _level.board;
  int _step = 0;
  int? _leaving;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (Motion.ambient) {
      _timer = Timer.periodic(const Duration(milliseconds: 1200), (_) => _advance());
    }
  }

  void _advance() {
    if (!mounted || _leaving != null) return;
    if (_step >= _level.solution.length) {
      setState(() {
        _board = _level.board;
        _step = 0;
      });
      return;
    }
    setState(() => _leaving = _level.solution[_step]);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BoardView(
      board: _board,
      interactive: false,
      leavingId: _leaving,
      onTap: (_) {},
      onLeaveDone: () {
        final id = _leaving;
        if (id == null) return;
        setState(() {
          _board = _board.without(id);
          _leaving = null;
          _step++;
        });
      },
    );
  }
}
