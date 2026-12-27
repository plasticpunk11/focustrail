import 'json_utils.dart';

/// 一段时段词（P3-6：叙事引擎的时段/情绪常量迁入内容层，可随覆盖层翻译）。
class DaypartLabel {
  const DaypartLabel({
    required this.id,
    required this.startHour,
    required this.endHour,
    required this.label,
    required this.moodAdj,
  });

  factory DaypartLabel.fromJson(Map<String, dynamic> json) => DaypartLabel(
    id: jsonString(json['id'], 'daypart.id'),
    startHour: jsonInt(json['startHour'], 'daypart.startHour'),
    endHour: jsonInt(json['endHour'], 'daypart.endHour'),
    label: jsonString(json['label'], 'daypart.label'),
    moodAdj: jsonString(json['moodAdj'], 'daypart.moodAdj'),
  );

  final String id;
  final int startHour;

  /// 排他上界；`endHour <= startHour` 表示跨午夜段。
  final int endHour;
  final String label;
  final String moodAdj;

  bool containsHour(int hour) {
    if (startHour <= endHour) {
      return hour >= startHour && hour < endHour;
    }
    // 跨午夜（如 22–5）。
    return hour >= startHour || hour < endHour;
  }
}

/// 一档海拔天气词。
class WeatherTier {
  const WeatherTier({required this.minElevationM, required this.label});

  factory WeatherTier.fromJson(Map<String, dynamic> json) => WeatherTier(
    minElevationM: jsonInt(json['minElevationM'], 'tier.minElevationM'),
    label: jsonString(json['label'], 'tier.label'),
  );

  final int minElevationM;
  final String label;
}

/// 通用第一人称路途感受池（`dayparts.json` 的 `firstPersonPools[]`）。
class FirstPersonPool {
  const FirstPersonPool({
    required this.id,
    required this.kind,
    required this.lines,
  });

  factory FirstPersonPool.fromJson(Map<String, dynamic> json) =>
      FirstPersonPool(
        id: jsonString(json['id'], 'firstPersonPool.id'),
        kind: jsonString(json['kind'], 'firstPersonPool.kind'),
        lines: jsonList(json['lines'], 'firstPersonPool.lines')
            .map((Object? e) => jsonString(e, 'firstPersonPool.lines[]'))
            .toList(growable: false),
      );

  final String id;
  final String kind;
  final List<String> lines;
}

/// 时段 + 天气词池目录（`assets/data/dayparts.json`）。
///
/// 领域层（NarrativeEngine）只消费本类型化目录，产出随 catalog 语言而变，
/// 自身零中文常量（D1 / L3）。
class DaypartsCatalog {
  const DaypartsCatalog({
    required this.dayparts,
    required this.routeWeatherTiers,
    required this.focusWeatherTiers,
    required this.fallbackJournalTitleTemplate,
    this.firstPersonPools = const <FirstPersonPool>[],
  });

  factory DaypartsCatalog.fromJson(Map<String, dynamic> json) =>
      DaypartsCatalog(
        dayparts: jsonList(json['dayparts'], 'dayparts[]')
            .map((Object? e) => DaypartLabel.fromJson(jsonMap(e, 'dayparts[]')))
            .toList(growable: false),
        routeWeatherTiers: jsonList(json['routeWeatherTiers'], 'tiers[]')
            .map((Object? e) => WeatherTier.fromJson(jsonMap(e, 'tiers[]')))
            .toList(growable: false),
        focusWeatherTiers: jsonList(json['focusWeatherTiers'], 'tiers[]')
            .map((Object? e) => WeatherTier.fromJson(jsonMap(e, 'tiers[]')))
            .toList(growable: false),
        fallbackJournalTitleTemplate: jsonString(
          json['fallbackJournalTitleTemplate'],
          'dayparts.fallbackJournalTitleTemplate',
        ),
        firstPersonPools:
            jsonListOrNull(
                  json['firstPersonPools'],
                  'dayparts.firstPersonPools',
                )
                ?.map(
                  (Object? e) => FirstPersonPool.fromJson(
                    jsonMap(e, 'dayparts.firstPersonPools[]'),
                  ),
                )
                .toList(growable: false) ??
            const <FirstPersonPool>[],
      );

  static const DaypartsCatalog empty = DaypartsCatalog(
    dayparts: <DaypartLabel>[],
    routeWeatherTiers: <WeatherTier>[],
    focusWeatherTiers: <WeatherTier>[],
    fallbackJournalTitleTemplate: '',
    firstPersonPools: <FirstPersonPool>[],
  );

  final List<DaypartLabel> dayparts;
  final List<WeatherTier> routeWeatherTiers;
  final List<WeatherTier> focusWeatherTiers;
  final String fallbackJournalTitleTemplate;

  /// 通用第一人称路途感受池（路线专属不足时兜底）。
  final List<FirstPersonPool> firstPersonPools;

  bool get isEmpty => dayparts.isEmpty && routeWeatherTiers.isEmpty;

  /// 按小时取时段词；未命中回落最后一段（夜里 22 后→night）。
  DaypartLabel? labelForHour(int hour) {
    for (final DaypartLabel daypart in dayparts) {
      if (daypart.containsHour(hour)) return daypart;
    }
    return dayparts.isEmpty ? null : dayparts.last;
  }

  /// 按海拔取 routeElevation 版天气词（降档命中，低于全部阈值取最后一档）。
  String? routeWeatherFor(double elevationM) =>
      _weatherFor(routeWeatherTiers, elevationM);

  /// 按海拔取 FocusSessionView 第二套天气词（档位与文案均不同，均需保留）。
  String? focusWeatherFor(double elevationM) =>
      _weatherFor(focusWeatherTiers, elevationM);

  String? _weatherFor(List<WeatherTier> tiers, double elevationM) {
    for (final WeatherTier tier in tiers) {
      if (elevationM >= tier.minElevationM) return tier.label;
    }
    return tiers.isEmpty ? null : tiers.last.label;
  }

  /// 无叙事路线的手记兜底标题（模板来自内容层，可随覆盖层翻译）。
  String fallbackJournalTitle(String place, String daypartLabel) {
    final String template = fallbackJournalTitleTemplate.isEmpty
        ? '{place} · {daypart}'
        : fallbackJournalTitleTemplate;
    return template
        .replaceFirst('{place}', place)
        .replaceFirst('{daypart}', daypartLabel);
  }
}
