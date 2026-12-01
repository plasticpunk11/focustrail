/// CozyRoom 家具类型；wire 值与数据库一致。
enum CozyFurnitureType {
  wardrobe('wardrobe', '木质衣柜'),
  drawer('drawer', '三层抽屉柜'),
  deskDiary('desk_diary', '书桌与日记本'),
  bed('bed', '舒适单人床'),
  lamp('lamp', '暖光台灯'),
  plant('plant', '龟背竹盆栽'),
  rug('rug', '几何编织地毯');

  const CozyFurnitureType(this.wire, this.displayName);

  final String wire;
  final String displayName;

  bool get isGroundLayer => this == rug;

  String get assetName =>
      'sprite_${wire.replaceAll('desk_diary', 'desk_diary')}.png';

  static CozyFurnitureType fromWire(String value) {
    for (final CozyFurnitureType type in values) {
      if (type.wire == value) return type;
    }
    throw FormatException('未知 CozyRoom 家具类型：$value');
  }
}

/// 用户家具状态。orientation 仅为源项目的水平镜像 0/1。
class CozyFurnitureItem {
  const CozyFurnitureItem({
    required this.id,
    required this.type,
    required this.gx,
    required this.gy,
    required this.orientation,
    this.isActive = true,
  });

  final String id;
  final CozyFurnitureType type;
  final int gx;
  final int gy;
  final int orientation;
  final bool isActive;

  double get depth => gx + gy + 1;

  CozyFurnitureItem copyWith({
    int? gx,
    int? gy,
    int? orientation,
    bool? isActive,
  }) => CozyFurnitureItem(
    id: id,
    type: type,
    gx: gx ?? this.gx,
    gy: gy ?? this.gy,
    orientation: orientation ?? this.orientation,
    isActive: isActive ?? this.isActive,
  );
}
