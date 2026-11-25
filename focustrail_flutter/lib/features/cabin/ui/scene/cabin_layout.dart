import 'dart:math' as math;
import 'dart:ui';

import '../../../../domain/models/enums.dart';
import '../../controller/cabin_controller.dart';

/// 基地 7 个交互对象（与 Web `BaseObjectId` 一一对应）。
enum CabinObjectId {
  desk,
  cabinet,
  photos,
  sofa,
  fireplace,
  maptable,
  postcardrack,
}

extension CabinObjectMeta on CabinObjectId {
  /// 场景内跟随标签文案（对齐 Web `OBJECT_LABELS.title`）。
  String get label => switch (this) {
    CabinObjectId.desk => '书桌 · 日记本',
    CabinObjectId.cabinet => '陈列柜 · 收集品',
    CabinObjectId.photos => '照片墙 · 影集',
    CabinObjectId.sofa => '沙发 · 基地手账',
    CabinObjectId.fireplace => '壁炉 · 成就',
    CabinObjectId.maptable => '地图桌 · 足迹',
    CabinObjectId.postcardrack => '明信片架 · 奇遇',
  };

  /// 底部 Dock 文案（对齐 Web `DOCK_ITEMS.label`）。
  String get dockLabel => switch (this) {
    CabinObjectId.desk => '书桌·日记',
    CabinObjectId.cabinet => '陈列柜·收集品',
    CabinObjectId.photos => '照片墙·影集',
    CabinObjectId.sofa => '沙发·手账',
    CabinObjectId.fireplace => '壁炉·成就',
    CabinObjectId.maptable => '地图桌·足迹',
    CabinObjectId.postcardrack => '明信片架·奇遇',
  };

  /// 徽标类型（沙发 / 壁炉无徽标）。
  CabinBadge get badge => switch (this) {
    CabinObjectId.desk => CabinBadge.journal,
    CabinObjectId.cabinet => CabinBadge.souvenir,
    CabinObjectId.photos => CabinBadge.photo,
    CabinObjectId.sofa => CabinBadge.none,
    CabinObjectId.fireplace => CabinBadge.none,
    CabinObjectId.maptable => CabinBadge.footprint,
    CabinObjectId.postcardrack => CabinBadge.encounter,
  };
}

/// 一个交互对象的场景布局（命中多边形 + 标签锚点）。
class CabinObjectSpec {
  const CabinObjectSpec({
    required this.id,
    required this.hitPolygon,
    required this.labelAnchor,
  });

  final CabinObjectId id;

  /// 逻辑画布坐标下的命中区域（点击 / 长按判定）。
  final List<Offset> hitPolygon;

  /// 跟随标签锚点（逻辑画布坐标，标签中心）。
  final Offset labelAnchor;

  bool hitTest(Offset point) => CabinGeometry.pointInPolygon(point, hitPolygon);
}

/// 基地固定逻辑画布与几何常量（等距角房间）。
///
/// 这是纯数据 / 几何层：Painter、命中测试与单测共用同一来源，
/// 避免「画的位置」和「点的位置」不一致。
abstract final class CabinLayout {
  /// 固定逻辑画布尺寸（等比适配到任意屏幕）。
  static const Size canvasSize = Size(430, 760);

  /// 地板菱形四角。
  static const Offset backCorner = Offset(215, 352);
  static const Offset rightCorner = Offset(408, 470);
  static const Offset frontCorner = Offset(215, 592);
  static const Offset leftCorner = Offset(22, 470);

  /// 两面墙的可见高度（逻辑像素）。
  static const double wallHeight = 196;

  /// 全景窗在右墙上的 u/v 区间。
  static const double windowU0 = 0.14;
  static const double windowU1 = 0.74;
  static const double windowV0 = 0.30;
  static const double windowV1 = 0.88;

  /// 窗台（v = [windowV0]）可用于摆放摆件。
  static const double sillV = windowV0;

  /// 等比适配：返回逻辑画布到可用区间的缩放与原点偏移。
  ///
  /// 纵向多余空间按 32% 偏上对齐，让 HUD 与底部 Dock 之间的构图更稳。
  static ({double scale, Offset origin}) fit(Size available) {
    final double widthScale = available.width / canvasSize.width;
    final double heightScale = available.height / canvasSize.height;
    final double scale = math.max(0.1, math.min(widthScale, heightScale));
    final Offset origin = Offset(
      (available.width - canvasSize.width * scale) / 2,
      (available.height - canvasSize.height * scale) * 0.32,
    );
    return (scale: scale, origin: origin);
  }

  static Offset _lerp(Offset a, Offset b, double t) =>
      Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t);

  /// 左墙（后角 → 左角）基线上的点。
  static Offset leftBase(double u) => _lerp(backCorner, leftCorner, u);

  /// 右墙（后角 → 右角）基线上的点。
  static Offset rightBase(double u) => _lerp(backCorner, rightCorner, u);

  /// 墙面坐标（u 沿墙 0..1，v 由下往上 0..1，垂直高度）。
  static Offset wallPoint({
    required bool right,
    required double u,
    double v = 0,
  }) {
    final Offset base = right ? rightBase(u) : leftBase(u);
    return base - Offset(0, wallHeight * v);
  }

  /// 墙上矩形的四角（逆时针：左下 → 右下 → 右上 → 左上）。
  static List<Offset> wallQuad({
    required bool right,
    required double u0,
    required double u1,
    double vBottom = 0,
    double vTop = 1,
  }) => <Offset>[
    wallPoint(right: right, u: u0, v: vBottom),
    wallPoint(right: right, u: u1, v: vBottom),
    wallPoint(right: right, u: u1, v: vTop),
    wallPoint(right: right, u: u0, v: vTop),
  ];

  /// 窗洞四角。
  static List<Offset> get windowQuad => wallQuad(
    right: true,
    u0: windowU0,
    u1: windowU1,
    vBottom: windowV0,
    vTop: windowV1,
  );

  /// 7 个交互对象（顺序与 Web Dock 一致）。
  static final List<CabinObjectSpec> objects =
      List<CabinObjectSpec>.unmodifiable(<CabinObjectSpec>[
        CabinObjectSpec(
          id: CabinObjectId.cabinet,
          hitPolygon: wallQuad(
            right: false,
            u0: 0.06,
            u1: 0.30,
            vBottom: 0,
            vTop: 0.97,
          ),
          labelAnchor: const Offset(180, 150),
        ),
        CabinObjectSpec(
          id: CabinObjectId.photos,
          hitPolygon: wallQuad(
            right: false,
            u0: 0.36,
            u1: 0.66,
            vBottom: 0.58,
            vTop: 0.92,
          ),
          labelAnchor: const Offset(116, 198),
        ),
        const CabinObjectSpec(
          id: CabinObjectId.desk,
          hitPolygon: <Offset>[
            Offset(46, 408),
            Offset(146, 408),
            Offset(146, 498),
            Offset(46, 498),
          ],
          labelAnchor: Offset(96, 386),
        ),
        const CabinObjectSpec(
          id: CabinObjectId.sofa,
          hitPolygon: <Offset>[
            Offset(252, 436),
            Offset(344, 436),
            Offset(344, 500),
            Offset(252, 500),
          ],
          labelAnchor: Offset(298, 414),
        ),
        CabinObjectSpec(
          id: CabinObjectId.fireplace,
          hitPolygon: wallQuad(
            right: true,
            u0: 0.78,
            u1: 1,
            vBottom: 0,
            vTop: 0.88,
          ),
          labelAnchor: const Offset(382, 236),
        ),
        const CabinObjectSpec(
          id: CabinObjectId.maptable,
          hitPolygon: <Offset>[
            Offset(158, 486),
            Offset(264, 486),
            Offset(264, 558),
            Offset(158, 558),
          ],
          labelAnchor: Offset(211, 466),
        ),
        const CabinObjectSpec(
          id: CabinObjectId.postcardrack,
          hitPolygon: <Offset>[
            Offset(320, 486),
            Offset(382, 486),
            Offset(382, 590),
            Offset(320, 590),
          ],
          labelAnchor: Offset(351, 466),
        ),
      ]);

  static CabinObjectSpec specFor(CabinObjectId id) =>
      objects.firstWhere((CabinObjectSpec spec) => spec.id == id);

  /// 命中测试：返回命中的对象（后绘制的优先），无命中返回 null。
  static CabinObjectId? hitTest(Offset canvasPoint) {
    for (final CabinObjectSpec spec in objects.reversed) {
      if (spec.hitTest(canvasPoint)) return spec.id;
    }
    return null;
  }

  /// 5 类摆件在场景中的落点（逻辑画布坐标，锚点为物件底部中心）。
  static Offset propAnchor(CabinPropKey key) => switch (key) {
    CabinPropKey.marmotFigurine => const Offset(268, 332),
    CabinPropKey.craneTotem => const Offset(312, 357),
    CabinPropKey.starLantern => const Offset(352, 380),
    CabinPropKey.ibexCarving => const Offset(388, 352),
    CabinPropKey.alpineCairn => const Offset(366, 512),
  };

  /// 摆件确定性的场景顺序（按枚举声明顺序渲染，避免集合顺序抖动）。
  static const List<CabinPropKey> propOrder = <CabinPropKey>[
    CabinPropKey.marmotFigurine,
    CabinPropKey.craneTotem,
    CabinPropKey.ibexCarving,
    CabinPropKey.alpineCairn,
    CabinPropKey.starLantern,
  ];
}

/// 通用几何工具（命中测试与摆放计算共用）。
abstract final class CabinGeometry {
  /// 射线法判断点是否在多边形内。
  static bool pointInPolygon(Offset point, List<Offset> polygon) {
    if (polygon.length < 3) return false;
    bool inside = false;
    for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final Offset a = polygon[i];
      final Offset b = polygon[j];
      final bool crosses =
          (a.dy > point.dy) != (b.dy > point.dy) &&
          point.dx < (b.dx - a.dx) * (point.dy - a.dy) / (b.dy - a.dy) + a.dx;
      if (crosses) inside = !inside;
    }
    return inside;
  }
}
