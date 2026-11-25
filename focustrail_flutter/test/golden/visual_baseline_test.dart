@Tags(<String>['golden'])
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/encounter.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/cabin/controller/cabin_controller.dart';
import 'package:focustrail_flutter/features/cabin/ui/painters/cabin_scene_painter.dart';
import 'package:focustrail_flutter/features/cabin/ui/scene/cabin_palette.dart';
import 'package:focustrail_flutter/features/cabin/ui/scene/cabin_scene_motion.dart';
import 'package:focustrail_flutter/shared/painting/elevation_profile_painter.dart';
import 'package:focustrail_flutter/shared/painting/postcard_painter.dart';
import 'package:focustrail_flutter/shared/painting/share_poster_painter.dart';

import '../helpers/catalog_fixture.dart';

/// Phase 9 视觉基准：CustomPainter 级 Golden（不依赖平台视图与网络瓦片）。
///
/// 基准在 Windows / 单一 Skia 版本生成；CI 以独立 Windows job 跑
/// `flutter test --tags golden`，主测试 job 使用 `--exclude-tags golden`。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final TrailCatalog catalog = loadCatalogFromDisk();

  setUpAll(() async {
    await _loadAppFonts();
  });

  testWidgets('海拔剖面 · 深色', (WidgetTester tester) async {
    await _setSurface(tester, const Size(320, 104));
    final ElevationProfileGeometry geometry = ElevationProfileGeometry.compute(
      route: catalog.requireRoute('wugongshan-classic'),
      walkedMeters: 8000,
    );
    await tester.pumpWidget(
      _frame(
        const Size(320, 104),
        RepaintBoundary(
          key: const ValueKey<String>('elevation-dark'),
          child: CustomPaint(
            size: const Size(320, 104),
            painter: ElevationProfilePainter(
              geometry: geometry,
              lineColor: DesignTokens.dark.inkPrimary,
              surfaceColor: DesignTokens.dark.bgSurface,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(const ValueKey<String>('elevation-dark')),
      matchesGoldenFile('goldens/elevation_profile_dark.png'),
    );
  });

  testWidgets('海拔剖面 · 浅色', (WidgetTester tester) async {
    await _setSurface(tester, const Size(320, 104));
    final ElevationProfileGeometry geometry = ElevationProfileGeometry.compute(
      route: catalog.requireRoute('yubeng-trek'),
      walkedMeters: 4200,
    );
    await tester.pumpWidget(
      _frame(
        const Size(320, 104),
        RepaintBoundary(
          key: const ValueKey<String>('elevation-light'),
          child: CustomPaint(
            size: const Size(320, 104),
            painter: ElevationProfilePainter(
              geometry: geometry,
              lineColor: DesignTokens.light.inkPrimary,
              surfaceColor: DesignTokens.light.bgSurface,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(const ValueKey<String>('elevation-light')),
      matchesGoldenFile('goldens/elevation_profile_light.png'),
    );
  });

  testWidgets('奇遇明信片 720×900', (WidgetTester tester) async {
    final TrailEncounter encounter = catalog.encounters.first;
    final Uint8List bytes = (await tester.runAsync(
      () => renderEncounterPostcardPng(
        encounter: encounter,
        routeName: '武功山经典穿越',
        nickname: '山行者',
        date: DateTime(2026, 11, 22),
      ),
    ))!;
    final ui.Image image = await _decode(tester, bytes);
    await _setSurface(tester, const Size(720, 900));
    await tester.pumpWidget(
      _frame(
        const Size(720, 900),
        RepaintBoundary(
          key: const ValueKey<String>('postcard'),
          child: RawImage(
            image: image,
            width: 720,
            height: 900,
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(const ValueKey<String>('postcard')),
      matchesGoldenFile('goldens/postcard_720x900.png'),
    );
    image.dispose();
  });

  testWidgets('分享海报 720×960', (WidgetTester tester) async {
    final FocusSession session = FocusSession(
      id: 'sess-golden',
      trekId: 'trek-golden',
      routeId: 'wugongshan-classic',
      startedAt: DateTime(2026, 11, 22, 9).toUtc().toIso8601String(),
      endedAt: DateTime(2026, 11, 22, 9, 45).toUtc().toIso8601String(),
      effectiveSeconds: 45 * 60,
      metersEarned: 4500,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      convertRate: ConvertRate.rate100,
      tagId: 'tag-work',
      timerMode: TimerMode.countdown,
      plannedSeconds: 45 * 60,
    );
    final Uint8List bytes = (await tester.runAsync(
      () => renderSharePosterPng(
        route: catalog.requireRoute('wugongshan-classic'),
        session: session,
        tagName: '深度工作',
        nickname: '山行者',
        progressPct: 72,
        date: DateTime(2026, 11, 22),
      ),
    ))!;
    final ui.Image image = await _decode(tester, bytes);
    await _setSurface(tester, const Size(720, 960));
    await tester.pumpWidget(
      _frame(
        const Size(720, 960),
        RepaintBoundary(
          key: const ValueKey<String>('poster'),
          child: RawImage(
            image: image,
            width: 720,
            height: 960,
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(const ValueKey<String>('poster')),
      matchesGoldenFile('goldens/share_poster_720x960.png'),
    );
    image.dispose();
  });

  for (final bool night in <bool>[false, true]) {
    testWidgets('基地场景 · ${night ? '夜间' : '白天'}', (WidgetTester tester) async {
      await _setSurface(tester, const Size(430, 760));
      const CabinStats stats = CabinStats(
        journalCount: 3,
        photoCount: 4,
        souvenirCount: 4,
        encounterCount: 8,
        completedCount: 3,
        totalFocusSeconds: 45 * 3600,
        unlockedPropKeys: <CabinPropKey>{
          CabinPropKey.marmotFigurine,
          CabinPropKey.craneTotem,
          CabinPropKey.alpineCairn,
          CabinPropKey.starLantern,
        },
      );
      await tester.pumpWidget(
        _frame(
          const Size(430, 760),
          _CabinGolden(
            boundaryKey: ValueKey<String>('cabin-${night ? 'night' : 'day'}'),
            palette: night ? CabinPalette.night : CabinPalette.day,
            stats: stats,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
      await expectLater(
        find.byKey(ValueKey<String>('cabin-${night ? 'night' : 'day'}')),
        matchesGoldenFile('goldens/cabin_${night ? 'night' : 'day'}.png'),
      );
    });
  }
}

Future<void> _setSurface(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _frame(Size size, Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: ColoredBox(
    color: const Color(0xFF0A0A0B),
    child: Center(
      child: SizedBox(width: size.width, height: size.height, child: child),
    ),
  ),
);

Future<ui.Image> _decode(WidgetTester tester, Uint8List bytes) async {
  late ui.Image image;
  await tester.runAsync(() async {
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frame = await codec.getNextFrame();
    image = frame.image;
    codec.dispose();
  });
  return image;
}

Future<void> _loadAppFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('PlusJakartaSans', <String>[
    'assets/fonts/PlusJakartaSans-Variable.ttf',
  ]);
  await load('NotoSansSC', <String>['assets/fonts/NotoSansSC-Variable.ttf']);
  await load('PlayfairDisplay', <String>[
    'assets/fonts/PlayfairDisplay-Variable.ttf',
  ]);
  await load('NotoSerifSC', <String>['assets/fonts/NotoSerifSC-Variable.ttf']);
  await load('JetBrainsMono', <String>[
    'assets/fonts/JetBrainsMono-Variable.ttf',
  ]);
}

class _CabinGolden extends StatefulWidget {
  const _CabinGolden({
    required this.boundaryKey,
    required this.palette,
    required this.stats,
  });

  final Key boundaryKey;
  final CabinPalette palette;
  final CabinStats stats;

  @override
  State<_CabinGolden> createState() => _CabinGoldenState();
}

class _CabinGoldenState extends State<_CabinGolden>
    with SingleTickerProviderStateMixin {
  late final CabinSceneMotion _motion = CabinSceneMotion(
    vsync: this,
    animate: false,
  );

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: widget.boundaryKey,
      child: CustomPaint(
        size: const Size(430, 760),
        painter: CabinScenePainter(
          palette: widget.palette,
          stats: widget.stats,
          motion: _motion,
        ),
      ),
    );
  }
}
