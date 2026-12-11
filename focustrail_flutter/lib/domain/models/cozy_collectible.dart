/// 收集品条目。
///
/// 领域层只保留稳定 id 与价格/图标等数据（多语言计划 D1/D6）；名称、分类与
/// 描述由 `features/cozyroom/ui/cozy_catalog_l10n.dart` 按 id 查 ARB。
class CozyCollectible {
  const CozyCollectible({
    required this.id,
    required this.price,
    required this.iconType,
  });

  final String id;
  final int price;
  final String iconType;
}
