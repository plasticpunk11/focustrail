import '../../../domain/models/cozy_furniture.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 家具类型展示名。
///
/// 领域层不持有展示名（见多语言计划 D1），由本函数在 feature 层解析；
/// 中文值与迁移前逐字一致。
String cozyFurnitureTypeName(AppLocalizations l10n, CozyFurnitureType type) =>
    switch (type) {
      CozyFurnitureType.wardrobe => l10n.cozyFurnitureTypeWardrobe,
      CozyFurnitureType.drawer => l10n.cozyFurnitureTypeDrawer,
      CozyFurnitureType.deskDiary => l10n.cozyFurnitureTypeDeskDiary,
      CozyFurnitureType.bed => l10n.cozyFurnitureTypeBed,
      CozyFurnitureType.lamp => l10n.cozyFurnitureTypeLamp,
      CozyFurnitureType.plant => l10n.cozyFurnitureTypePlant,
      CozyFurnitureType.rug => l10n.cozyFurnitureTypeRug,
    };
