import '../../domain/models/roam_graph.dart';
import '../../l10n/generated/app_localizations.dart';

/// 漫游路过提示的类别级短句（ARB `roamShort*`，不依赖在线生成）。
String roamEncounterLine(AppLocalizations l10n, RoamPoiCategory category) =>
    switch (category) {
      RoamPoiCategory.cafe => l10n.roamShortCafe,
      RoamPoiCategory.bakery => l10n.roamShortBakery,
      RoamPoiCategory.bookshop => l10n.roamShortBookshop,
      RoamPoiCategory.sight => l10n.roamShortSight,
      RoamPoiCategory.heritage => l10n.roamShortHeritage,
      RoamPoiCategory.museum => l10n.roamShortMuseum,
      RoamPoiCategory.park => l10n.roamShortPark,
      RoamPoiCategory.food => l10n.roamShortFood,
      RoamPoiCategory.bar => l10n.roamShortBar,
      RoamPoiCategory.sweets => l10n.roamShortSweets,
      RoamPoiCategory.shop => l10n.roamShortShop,
      RoamPoiCategory.culture => l10n.roamShortCulture,
    };
