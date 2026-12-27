import '../../../domain/models/roam_graph.dart';
import '../../../domain/services/roam_journal_copy.dart';
import '../../../l10n/generated/app_localizations.dart';

List<String> _variants(String raw) => raw
    .split('|')
    .map((String s) => s.trim())
    .where((String s) => s.isNotEmpty)
    .toList(growable: false);

/// ARB → 漫游手账领域文案。仅在生成/重建漫游手账时使用。
RoamJournalCopy roamJournalCopy(AppLocalizations l10n) => RoamJournalCopy(
  titleTemplate: l10n.roamJournalTitle('{place}'),
  openingTemplate: l10n.roamJournalOpening('{timeOfDay}', '{place}'),
  closingTemplates: <String>[
    l10n.roamJournalClosing1('{place}'),
    l10n.roamJournalClosing2('{timeOfDay}'),
    l10n.roamJournalClosing3('{weather}'),
    l10n.roamJournalClosing4,
  ],
  noEncounterLine: l10n.roamJournalNoEncounters,
  encounterTemplates: <RoamPoiCategory, List<String>>{
    RoamPoiCategory.cafe: _variants(l10n.roamJournalEncounterCafe('{name}')),
    RoamPoiCategory.bakery: _variants(
      l10n.roamJournalEncounterBakery('{name}'),
    ),
    RoamPoiCategory.bookshop: _variants(
      l10n.roamJournalEncounterBookshop('{name}'),
    ),
    RoamPoiCategory.sight: _variants(l10n.roamJournalEncounterSight('{name}')),
    RoamPoiCategory.heritage: _variants(
      l10n.roamJournalEncounterHeritage('{name}'),
    ),
    RoamPoiCategory.museum: _variants(
      l10n.roamJournalEncounterMuseum('{name}'),
    ),
    RoamPoiCategory.park: _variants(l10n.roamJournalEncounterPark('{name}')),
    RoamPoiCategory.food: _variants(l10n.roamJournalEncounterFood('{name}')),
    RoamPoiCategory.bar: _variants(l10n.roamJournalEncounterBar('{name}')),
    RoamPoiCategory.sweets: _variants(
      l10n.roamJournalEncounterSweets('{name}'),
    ),
    RoamPoiCategory.shop: _variants(l10n.roamJournalEncounterShop('{name}')),
    RoamPoiCategory.culture: _variants(
      l10n.roamJournalEncounterCulture('{name}'),
    ),
  },
  timeOfDayLabels: <RoamTimeOfDay, String>{
    RoamTimeOfDay.morning: l10n.roamJournalTimeMorning,
    RoamTimeOfDay.afternoon: l10n.roamJournalTimeAfternoon,
    RoamTimeOfDay.evening: l10n.roamJournalTimeEvening,
    RoamTimeOfDay.night: l10n.roamJournalTimeNight,
  },
  weatherDefault: l10n.roamJournalWeatherDefault,
  highlightsTitle: l10n.roamJournalHighlightsTitle,
  routeDistanceLabel: l10n.roamJournalRouteDistance,
  totalDistanceLabel: l10n.roamJournalTotalDistance,
  ticketTitleTemplate: l10n.roamJournalTicketTitle('{region}'),
  categoryLabels: <RoamPoiCategory, String>{
    RoamPoiCategory.cafe: l10n.roamPoiCategoryCafe,
    RoamPoiCategory.bakery: l10n.roamPoiCategoryBakery,
    RoamPoiCategory.bookshop: l10n.roamPoiCategoryBookshop,
    RoamPoiCategory.sight: l10n.roamPoiCategorySight,
    RoamPoiCategory.heritage: l10n.roamPoiCategoryHeritage,
    RoamPoiCategory.museum: l10n.roamPoiCategoryMuseum,
    RoamPoiCategory.park: l10n.roamPoiCategoryPark,
    RoamPoiCategory.food: l10n.roamPoiCategoryFood,
    RoamPoiCategory.bar: l10n.roamPoiCategoryBar,
    RoamPoiCategory.sweets: l10n.roamPoiCategorySweets,
    RoamPoiCategory.shop: l10n.roamPoiCategoryShop,
    RoamPoiCategory.culture: l10n.roamPoiCategoryCulture,
  },
);
