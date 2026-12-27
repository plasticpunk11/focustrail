import '../models/roam_graph.dart';

/// 漫游手账的时段槽位（由会话开始时刻推导）。
enum RoamTimeOfDay { morning, afternoon, evening, night }

/// 漫游手账的领域文案接口（不依赖 Flutter / ARB）。
///
/// UI 边界按当前语言构造本对象；领域层只做模板选择与槽位替换。
/// 模板槽位：`{name}`（POI 名）、`{place}`（地点名）、`{timeOfDay}`（时段）、
/// `{weather}`（天气兜底）。
class RoamJournalCopy {
  const RoamJournalCopy({
    required this.titleTemplate,
    required this.openingTemplate,
    required this.closingTemplates,
    required this.noEncounterLine,
    required this.encounterTemplates,
    required this.timeOfDayLabels,
    required this.weatherDefault,
    required this.highlightsTitle,
    required this.routeDistanceLabel,
    required this.totalDistanceLabel,
    required this.ticketTitleTemplate,
    required this.categoryLabels,
  });

  /// 例：`{place} · 漫无目的地走了一会儿`。
  final String titleTemplate;

  /// 例：`没有目的地，也没有要赶的路。{timeOfDay}从{place}出发，沿着小巷慢慢走。`
  final String openingTemplate;

  /// 收尾轻反思模板池（3–5 条）。
  final List<String> closingTemplates;

  /// 本次没有任何路过记录时的兜底句。
  final String noEncounterLine;

  /// 类别 → 3–5 条路过句式（含 `{name}` 槽位）。
  final Map<RoamPoiCategory, List<String>> encounterTemplates;

  final Map<RoamTimeOfDay, String> timeOfDayLabels;
  final String weatherDefault;

  final String highlightsTitle;

  /// 例：`已漫游 {km} 公里`。
  final String Function(String km) routeDistanceLabel;

  /// 例：`已漫游 {km} 公里 · 路过 {count} 处`。
  final String Function(String km, int count) totalDistanceLabel;

  /// 例：`{region} · 漫游`。
  final String ticketTitleTemplate;

  /// 类别展示名（复用 `roamPoiCategory*`）。
  final Map<RoamPoiCategory, String> categoryLabels;

  List<String> templatesFor(RoamPoiCategory category) =>
      encounterTemplates[category] ?? const <String>[];
}
