/// CozyRoom 家具类型；wire 值与数据库一致。
///
/// 展示名不进领域层（多语言计划 D1）：由 `features/cozyroom/ui` 的
/// `cozyFurnitureTypeName` 按类型查 ARB。
enum CozyFurnitureType {
  wardrobe('wardrobe'),
  drawer('drawer'),
  deskDiary('desk_diary'),
  bed('bed'),
  lamp('lamp'),
  plant('plant'),
  rug('rug');

  const CozyFurnitureType(this.wire);

  final String wire;

  bool get isGroundLayer => this == rug;

  String get assetName =>
      'sprite_${wire.replaceAll('desk_diary', 'desk_diary')}.png';

  static CozyFurnitureType fromWire(String value) {
    for (final CozyFurnitureType type in values) {
      if (type.wire == value) return type;
    }
    throw FormatException('未知 CozyRoom 家具类型：$value'); // i18n-ignore: 内部异常消息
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
