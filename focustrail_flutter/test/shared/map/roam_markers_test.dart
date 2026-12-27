import 'package:flutter/material.dart' hide Route;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/landmark.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/features/explore/globe/explore_map_shell.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/map/trail_layers.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';

import '../../support/roam_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('buildRoamPlaceMarkers', () {
    final RoamPlace place = testRoamPlace();

    test('放大：roamPlace 标记带地点名与 bbox', () {
      final List<TrailMarkerSpec> markers = buildRoamPlaceMarkers(
        places: <RoamPlace>[place],
        labels: const <String, String>{'test': '测试地点'},
        clustered: false,
      );
      expect(markers, hasLength(1));
      final TrailMarkerSpec spec = markers.single;
      expect(spec.kind, TrailMarkerKind.roamPlace);
      expect(spec.roamPlaceId, 'test');
      expect(spec.label, '测试地点');
      expect(spec.point.lat, place.centerLat);
      expect(spec.point.lng, place.centerLng);
      expect(spec.boundsMinLat, place.south);
      expect(spec.boundsMaxLat, place.north);
      expect(spec.highlighted, isFalse);
    });

    test('远缩放：roamCluster 胶囊规格；缺省标签回退地点名；选中高亮', () {
      final List<TrailMarkerSpec> markers = buildRoamPlaceMarkers(
        places: <RoamPlace>[place],
        labels: const <String, String>{},
        selectedRoamPlaceId: 'test',
        clustered: true,
      );
      expect(markers, hasLength(1));
      final TrailMarkerSpec spec = markers.single;
      expect(spec.kind, TrailMarkerKind.roamCluster);
      expect(spec.label, place.name);
      expect(spec.clusterCount, 1);
      expect(spec.highlighted, isTrue);
      expect(spec.zIndex, greaterThan(350));
    });
  });

  group('TrailMap 离线示意漫游高亮', () {
    Widget wrap(Widget child) => Directionality(
      textDirection: TextDirection.ltr,
      child: DesignTokensScope(
        tokens: DesignTokens.light,
        child: ColoredBox(
          color: DesignTokens.light.bgCanvas,
          child: SizedBox(width: 390, height: 700, child: child),
        ),
      ),
    );

    testWidgets('渲染琥珀地点标记并可点击回调', (WidgetTester tester) async {
      final RoamPlace place = testRoamPlace();
      String? selected;
      await tester.pumpWidget(
        wrap(
          TrailMap(
            mode: TrailMapMode.explore,
            theme: AppThemeMode.light,
            roamPlaces: <RoamPlace>[place],
            roamPlaceLabels: const <String, String>{'test': '测试地点'},
            onSelectRoamPlace: (String id) => selected = id,
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('roam-marker-test')), findsOneWidget);
      expect(find.text('测试地点'), findsOneWidget);

      await tester.tap(find.byKey(const Key('roam-marker-test')));
      await tester.pump();
      expect(selected, 'test');
    });

    testWidgets('无漫游地点时不渲染标记（现有 golden 不受影响）', (WidgetTester tester) async {
      await tester.pumpWidget(
        wrap(
          const TrailMap(mode: TrailMapMode.explore, theme: AppThemeMode.light),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('roam-marker-test')), findsNothing);
      expect(find.text('测试地点'), findsNothing);
    });

    testWidgets('ExploreMapShell 平面态把漫游地点传给 2D TrailMap 并可点击', (
      WidgetTester tester,
    ) async {
      final RoamPlace place = testRoamPlace();
      String? selected;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DesignTokensScope(
            tokens: DesignTokens.light,
            child: SizedBox(
              width: 390,
              height: 700,
              child: ExploreMapShell(
                theme: AppThemeMode.light,
                routes: const <Route>[],
                landmarks: const <TrailLandmark>[],
                shortPlaceLabels: const <String, String>{},
                completedRouteIds: const <String>{},
                selectedRouteId: null,
                focusTarget: null,
                focusBounds: null,
                onSelectRoute: (_) {},
                onSelectPin: (_) {},
                onVisibleRoutesChange: (_) {},
                onSelectedRouteAnchor: (_) {},
                onMapBackgroundTap: () {},
                controlsHidden: false,
                onResetGlobal: () {},
                controlsInsets: EdgeInsets.zero,
                attributionBottomInset: 0,
                active: true,
                debugStartFlat: true,
                roamPlaces: <RoamPlace>[place],
                roamPlaceLabels: const <String, String>{'test': '测试地点'},
                onSelectRoamPlace: (String id) => selected = id,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
      expect(map.roamPlaces, hasLength(1));
      expect(map.roamPlaceLabels['test'], '测试地点');
      expect(find.byKey(const Key('roam-marker-test')), findsOneWidget);

      await tester.tap(find.byKey(const Key('roam-marker-test')));
      await tester.pump();
      expect(selected, 'test');
    });
  });
}
