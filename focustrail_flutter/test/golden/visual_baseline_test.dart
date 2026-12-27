@Tags(<String>['golden'])
library;

import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/painting/elevation_profile_painter.dart';
import 'package:focustrail_flutter/shared/painting/share_poster_painter.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('漫游分享海报 720×960', (WidgetTester tester) async {
    final FocusSession session = FocusSession(
      id: 'sess-roam-golden',
      trekId: 'trek-roam-golden',
      routeId: 'roam:paris:seed-golden',
      startedAt: DateTime(2026, 11, 22, 9).toUtc().toIso8601String(),
      endedAt: DateTime(2026, 11, 22, 9, 30).toUtc().toIso8601String(),
      effectiveSeconds: 30 * 60,
      metersEarned: 3600,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      convertRate: ConvertRate.rate100,
      tagId: 'tag-work',
      timerMode: TimerMode.countdown,
      plannedSeconds: 30 * 60,
    );
    final Uint8List bytes = (await tester.runAsync(
      () => renderSharePosterPng(
        route: catalog.requireRoute('wugongshan-classic'),
        session: session,
        tagName: '漫游',
        nickname: '漫游者',
        progressPct: 0,
        date: DateTime(2026, 11, 22),
        roam: const RoamPosterData(
          placeName: '巴黎',
          placeRegion: '玛黑区 · 塞纳河左岸',
          walkedMeters: 3600,
          effectiveSeconds: 1800,
          encounterCount: 2,
          encounterLines: <String>[
            '路过「Café de Flore」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。',
            '路过「Shakespeare and Company」，在门口翻了几页书。',
          ],
          routeCoordinates: <LatLngPoint>[
            LatLngPoint(lat: 48.8566, lng: 2.3522, ele: 0),
            LatLngPoint(lat: 48.857, lng: 2.353, ele: 0),
            LatLngPoint(lat: 48.8575, lng: 2.354, ele: 0),
          ],
        ),
      ),
    ))!;
    final ui.Image image = await _decode(tester, bytes);
    await _setSurface(tester, const Size(720, 960));
    await tester.pumpWidget(
      _frame(
        const Size(720, 960),
        RepaintBoundary(
          key: const ValueKey<String>('roam-poster'),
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
      find.byKey(const ValueKey<String>('roam-poster')),
      matchesGoldenFile('goldens/share_poster_roam_720x960.png'),
    );
    image.dispose();
  });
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
  await load('NotoSansSC', <String>['assets/fonts/NotoSansSC-Subset.ttf']);
  await load('PlayfairDisplay', <String>[
    'assets/fonts/PlayfairDisplay-Variable.ttf',
  ]);
  // P1-1：NotoSerifSC 只用全量版（子集码位被其完全包含）。
  await load('NotoSerifSC', <String>['assets/journal/fonts/NotoSerifSC.ttf']);
  await load('JetBrainsMono', <String>[
    'assets/fonts/JetBrainsMono-Variable.ttf',
  ]);
}
