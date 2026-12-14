import 'dart:io';
import 'dart:ui' as ui;

import 'package:arrolo/core/levels.dart';
import 'package:arrolo/l10n/strings.dart';
import 'package:arrolo/services/ads_service.dart';
import 'package:arrolo/services/feedback.dart';
import 'package:arrolo/state/app_state.dart';
import 'package:arrolo/state/progress.dart';
import 'package:arrolo/ui/home_page.dart';
import 'package:arrolo/ui/map_page.dart';
import 'package:arrolo/ui/play_page.dart';
import 'package:arrolo/ui/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

/// Renders store screenshots with the real Linux embedder (the widget-test
/// renderer on this machine draws text as boxes). Not part of the iOS app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Motion.ambient = false;
  AudioService.instance.platformEnabled = false;
  Haptics.platformEnabled = false;
  AdsService.instance.forceHidden = true;
  runApp(const ShotApp());
}

class _Scene {
  const _Scene({
    required this.folder,
    required this.width,
    required this.height,
    required this.name,
    required this.dark,
    required this.page,
  });

  final String folder;
  final double width;
  final double height;
  final String name;
  final bool dark;
  final Widget page;
}

class ShotApp extends StatefulWidget {
  const ShotApp({super.key});

  @override
  State<ShotApp> createState() => _ShotAppState();
}

class _ShotAppState extends State<ShotApp> {
  final _key = GlobalKey();
  late final AppState _state = AppState(store: MemoryProgressStore(), initial: _campaign());
  late final List<_Scene> _scenes = _buildScenes();
  var _index = 0;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _capture());
  }

  List<_Scene> _buildScenes() {
    final shots = <(String, double, double)>[
      ('iphone_6_7', 430, 932),
      ('iphone_6_5', 414, 896),
    ];
    final scenes = <_Scene>[];
    for (final (folder, width, height) in shots) {
      scenes.add(_Scene(folder: folder, width: width, height: height, name: '01_home', dark: false, page: const HomePage()));
      scenes.add(
        _Scene(
          folder: folder,
          width: width,
          height: height,
          name: '02_play',
          dark: false,
          page: PlayPage(key: const ValueKey('play-light'), level: LevelCatalog.byId(28)),
        ),
      );
      scenes.add(
        _Scene(
          folder: folder,
          width: width,
          height: height,
          name: '03_map',
          dark: false,
          page: const MapPage(jumpToFrontier: false),
        ),
      );
      scenes.add(
        _Scene(
          folder: folder,
          width: width,
          height: height,
          name: '04_cleared',
          dark: false,
          page: PlayPage(key: const ValueKey('cleared'), level: LevelCatalog.byId(4), startCleared: true),
        ),
      );
      scenes.add(
        _Scene(
          folder: folder,
          width: width,
          height: height,
          name: '05_play_dark',
          dark: true,
          page: PlayPage(key: const ValueKey('play-dark'), level: LevelCatalog.byId(28)),
        ),
      );
    }
    return scenes;
  }

  Future<void> _capture() async {
    if (_busy || _index >= _scenes.length) return;
    _busy = true;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final scene = _scenes[_index];
    try {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('docs/store/screenshots/${scene.folder}/${scene.name}.png');
      file.parent.createSync(recursive: true);
      await file.writeAsBytes(data!.buffer.asUint8List());
      // ignore: avoid_print
      print('wrote ${file.path} ${file.lengthSync()} bytes');
    } catch (error, stack) {
      // ignore: avoid_print
      print('shot failed: $error\n$stack');
      exit(1);
    }
    _index++;
    _busy = false;
    if (_index >= _scenes.length) exit(0);
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _capture());
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scenes[_index];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'),
      supportedLocales: S.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: ArroloTheme.light(),
      darkTheme: ArroloTheme.dark(),
      themeMode: scene.dark ? ThemeMode.dark : ThemeMode.light,
      home: AppScope(
        state: _state,
        child: ColoredBox(
          color: const Color(0xFF10161C),
          child: Center(
            child: FittedBox(
              child: SizedBox(
                width: scene.width,
                height: scene.height,
                child: RepaintBoundary(
                  key: _key,
                  child: MediaQuery(
                    data: MediaQueryData(
                      size: Size(scene.width, scene.height),
                      padding: const EdgeInsets.only(top: 59, bottom: 34),
                      viewPadding: const EdgeInsets.only(top: 59, bottom: 34),
                      devicePixelRatio: 3,
                    ),
                    child: Stack(
                      children: [
                        GameBackdrop(child: scene.page),
                        const _Chrome(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chrome extends StatelessWidget {
  const _Chrome();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF4EFE6) : const Color(0xFF1C2422);
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 59,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 16, 22, 0),
              child: Row(
                children: [
                  Text('9:41', style: TextStyle(color: ink, fontWeight: FontWeight.w600, fontSize: 16)),
                  const Spacer(),
                  Icon(Icons.signal_cellular_alt, size: 16, color: ink),
                  const SizedBox(width: 5),
                  Icon(Icons.wifi, size: 16, color: ink),
                  const SizedBox(width: 5),
                  Icon(Icons.battery_full_rounded, size: 18, color: ink),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(
              child: Container(
                width: 134,
                height: 5,
                decoration: BoxDecoration(color: ink.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Progress _campaign() {
  final stars = <int, int>{};
  for (var id = 1; id <= 17; id++) {
    stars[id] = id % 5 == 0 ? 2 : (id % 7 == 0 ? 1 : 3);
  }
  return Progress(languageChosen: true, language: 'en', howToSeen: true, unlocked: 18, stars: stars, freeHints: 2);
}
