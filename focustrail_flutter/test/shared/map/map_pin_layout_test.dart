import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/shared/map/map_pin_layout.dart';

void main() {
  const Size viewport = Size(400, 800);

  group('可见性', () {
    test('地平线淡出：0.16 以下不可见，0.36 以上全可见', () {
      expect(mapPinHorizonOpacity(0.10), 0);
      expect(mapPinHorizonOpacity(0.16), 0);
      expect(mapPinHorizonOpacity(0.26), closeTo(0.5, 0.01));
      expect(mapPinHorizonOpacity(0.36), 1);
      expect(mapPinHorizonOpacity(0.9), 1);
    });

    test('被地球遮挡恒为 0', () {
      expect(mapPinHorizonOpacity(0.9, occluded: true), 0);
    });

    test('有选中项时未选中卡片降透明度（2D 0.34 / 3D 0.26）', () {
      expect(
        mapPinDimOpacity(selected: false, hasSelection: false, threeD: false),
        1,
      );
      expect(
        mapPinDimOpacity(selected: false, hasSelection: true, threeD: false),
        closeTo(0.34, 1e-9),
      );
      expect(
        mapPinDimOpacity(selected: false, hasSelection: true, threeD: true),
        closeTo(0.26, 1e-9),
      );
      expect(
        mapPinDimOpacity(selected: true, hasSelection: true, threeD: true),
        1,
      );
    });
  });

  group('屏幕空间聚类', () {
    test('68px 内合并为簇，簇位置取成员中心', () {
      final List<MapPinCluster> clusters = clusterMapPins(<MapPinItem>[
        const MapPinItem(routeId: 'a', position: Offset(100, 100)),
        const MapPinItem(routeId: 'b', position: Offset(130, 100)),
        const MapPinItem(routeId: 'c', position: Offset(300, 400)),
      ], viewport: viewport);
      expect(clusters.length, 2);
      final MapPinCluster merged = clusters.firstWhere(
        (MapPinCluster c) => c.count == 2,
      );
      expect(merged.position.dx, closeTo(115, 0.01));
      expect(merged.routeCount, 2);
    });

    test('选中项成为簇代表（叠卡显示选中路线）', () {
      final List<MapPinCluster> clusters = clusterMapPins(<MapPinItem>[
        const MapPinItem(
          routeId: 'a',
          position: Offset(100, 100),
          hasCover: false,
        ),
        const MapPinItem(
          routeId: 'b',
          position: Offset(140, 100),
          selected: true,
        ),
      ], viewport: viewport);
      expect(clusters.length, 1);
      expect(clusters.single.leadId, 'b');
      expect(clusters.single.hasSelected, isTrue);
      expect(clusters.single.position, const Offset(140, 100));
    });

    test('超出上限并入最近簇，路线不丢', () {
      final List<MapPinItem> items = <MapPinItem>[
        for (int i = 0; i < 6; i += 1)
          MapPinItem(routeId: 'r$i', position: Offset(40.0 + i * 120, 200)),
      ];
      final List<MapPinCluster> clusters = clusterMapPins(
        items,
        viewport: const Size(1000, 800),
        maxVisible: 3,
      );
      expect(clusters.length, 3);
      final int total = clusters.fold(
        0,
        (int acc, MapPinCluster c) => acc + c.count,
      );
      expect(total, 6);
    });

    test('视口外与背向的 Pin 被剔除', () {
      final List<MapPinCluster> clusters = clusterMapPins(<MapPinItem>[
        const MapPinItem(routeId: 'far', position: Offset(2000, 2000)),
        const MapPinItem(
          routeId: 'back',
          position: Offset(100, 100),
          facing: 0.1,
        ),
        const MapPinItem(routeId: 'ok', position: Offset(200, 400)),
      ], viewport: viewport);
      expect(clusters.length, 1);
      expect(clusters.single.leadId, 'ok');
    });

    test('输出按优先级排序：选中簇在最前（最后绘制）', () {
      final List<MapPinCluster> clusters = clusterMapPins(<MapPinItem>[
        const MapPinItem(routeId: 'a', position: Offset(50, 50)),
        const MapPinItem(
          routeId: 'b',
          position: Offset(350, 750),
          selected: true,
        ),
      ], viewport: viewport);
      expect(clusters.first.leadId, 'b');
    });

    test('空输入返回空', () {
      expect(clusterMapPins(const <MapPinItem>[], viewport: viewport), isEmpty);
    });
  });

  group('短名与里程', () {
    test('短名取内容层短地名第一段，缺失回退前 4 字', () {
      expect(
        pinLabelFor(placeLabel: '武功山 · 江西萍乡', routeName: '武功山经典穿越'),
        '武功山',
      );
      expect(pinLabelFor(placeLabel: null, routeName: '乞力马扎罗马查梅线'), '乞力马扎');
      expect(pinLabelFor(placeLabel: '', routeName: '黄山'), '黄山');
    });

    test('里程格式：<10 保留 1 位，否则取整', () {
      expect(formatPinKm(8.26), '8.3');
      expect(formatPinKm(12.4), '12');
      expect(formatPinKm(0.6), '0.6');
    });
  });
}
