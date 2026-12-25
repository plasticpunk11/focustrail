import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';
import 'package:focustrail_flutter/shared/map/focus_extras.dart';
import 'package:focustrail_flutter/shared/map/style_registry.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final TrailCatalog catalog = loadCatalogFromDisk();
  final Route route = catalog.requireRoute('wugongshan-classic');
  final CumulativeTrack track = buildCumulativeTrack(
    route.coordinates,
    route.distanceKm,
  );

  group('专注相机', () {
    test('前进方向方位角在 0..360 且随进度变化', () {
      final double start = computeForwardBearing(track, 0);
      final double middle = computeForwardBearing(track, route.totalMeters / 2);
      final double end = computeForwardBearing(track, route.totalMeters);
      for (final double bearing in <double>[start, middle, end]) {
        expect(bearing, inInclusiveRange(0, 360));
      }
      expect(start == middle && middle == end, isFalse);
    });

    test('路线过短时回退到 -18°（等价 342°）', () {
      final CumulativeTrack single = buildCumulativeTrack(<LatLngPoint>[
        route.coordinates.first,
      ], route.distanceKm);
      expect(computeForwardBearing(single, 0), 342);
    });

    test('相机位姿使用 tilt 50 / 当前位置 / 前进方向', () {
      const double zoom = 13.6;
      const double walked = 5000;
      final CameraPosition camera = FocusCamera.positionFor(
        track: track,
        walkedMeters: walked,
        zoom: zoom,
      );
      final TrackPosition position = getPositionAtMeters(track, walked);
      expect(camera.tilt, 50);
      expect(
        camera.bearing,
        closeTo(computeForwardBearing(track, walked), 1e-9),
      );
      expect(camera.zoom, zoom);
      expect(camera.target.latitude, closeTo(position.lat, 1e-9));
      expect(camera.target.longitude, closeTo(position.lng, 1e-9));
    });

    test('俯视模式关闭 tilt 与 bearing', () {
      final CameraPosition camera = FocusCamera.positionFor(
        track: track,
        walkedMeters: 3000,
        zoom: 13,
        tilted: false,
      );
      expect(camera.tilt, 0);
      expect(camera.bearing, 0);
    });

    test('缩放按路线长度分档并落在 12.4–14.0', () {
      for (final Route item in catalog.routes) {
        final double zoom = FocusCamera.zoomForRoute(item);
        expect(zoom, inInclusiveRange(12.4, 14.0), reason: item.id);
      }
      // 武功山经典线 24.6km 落在 18–30km 档。
      expect(FocusCamera.zoomForRoute(route), 13);
    });
  });

  group('专注画质与配色', () {
    test('low 画质仅保留 tilt + hillshade，high 启用完整 3D 图层', () {
      expect(focusUsesFlatBasemap(AnimationQuality.high), isFalse);
      expect(focusUsesFlatBasemap(AnimationQuality.low), isTrue);
      expect(focusHaloEnabled(AnimationQuality.high), isTrue);
      expect(focusHaloEnabled(AnimationQuality.low), isFalse);
    });

    test('专注配色为 Storybook 暖橙轨迹 + 暖金光晕（gomap 回退保留浅线）', () {
      final TrailPalette dark = TrailPalette.forFocus(dark: true);
      expect(dark.strokePrimary, const Color(0xFFF5F5F3));
      expect(dark.isDarkSurface, isTrue);
      expect(focusHaloColor(dark).a, closeTo(0.28, 1e-6));
      expect(focusRemainingColor(dark), dark.strokeMuted);
      final TrailPalette light = TrailPalette.forFocus(dark: false);
      expect(light.strokePrimary, StorybookMapPalette.routePrimary);
      expect(light.strokeMuted, StorybookMapPalette.routeInactive);
      expect(light.isDarkSurface, isFalse);
      expect(focusHaloColor(light), isNot(equals(light.strokePrimary)));
      expect(focusHaloColor(light).a, closeTo(0.55, 1e-6));
      // 亮面底线仍是羊皮纸色（离线示意/占位不闪深色）。
      expect(light.basemap, StorybookMapPalette.land);
    });

    test('专注模式保留所选底图，仅叠加专注配色与 3D 图层', () {
      for (final AppThemeMode theme in AppThemeMode.values) {
        final MapStyleSpec base = MapStyleRegistry.resolve(theme: theme);
        final MapStyleSpec focus = MapStyleRegistry.resolve(
          theme: theme,
          focusMode: true,
        );
        expect(focus.variant, base.variant, reason: theme.name);
        expect(focus.styleString, base.styleString, reason: theme.name);
        expect(focus.isDarkSurface, base.isDarkSurface, reason: theme.name);
      }
    });
  });

  testWidgets('专注页挂载 TrailMap 且离线环境仍有轨迹示意', (WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DesignTokensScope(
          tokens: DesignTokens.dark,
          child: ColoredBox(
            color: DesignTokens.dark.bgCanvas,
            child: SizedBox(
              width: 390,
              height: 420,
              child: TrailMap(
                mode: TrailMapMode.focus,
                theme: AppThemeMode.dark,
                route: route,
                landmarks: catalog.landmarks,
                walkedMeters: 4200,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.mode, TrailMapMode.focus);
    expect(map.animationQuality, AnimationQuality.high);
    expect(find.text('地图离线示意 · 轨迹与计时正常运行'), findsOneWidget);
  });
}
