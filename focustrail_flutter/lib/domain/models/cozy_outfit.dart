/// 装扮选项。
///
/// 领域层只保留稳定 id 与配色（多语言计划 D1/D6）；展示名由
/// `features/cozyroom/ui/cozy_catalog_l10n.dart` 按 id 查 ARB。
class CozyOutfitOption {
  const CozyOutfitOption({
    required this.id,
    required this.primaryArgb,
    required this.secondaryArgb,
  });

  final String id;
  final int primaryArgb;
  final int secondaryArgb;
}

class CozyOutfit {
  const CozyOutfit({
    this.hatId = 'none',
    this.hairId = 'bob_brown',
    this.topColorId = 'coral',
    this.bottomColorId = 'denim',
  });

  final String hatId;
  final String hairId;
  final String topColorId;
  final String bottomColorId;
}
