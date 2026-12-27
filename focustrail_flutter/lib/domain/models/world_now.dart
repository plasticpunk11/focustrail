import 'equality.dart';
import 'json_utils.dart';

/// 「此刻的远方」内容校验失败（fail-fast）。
class WorldNowValidationException implements Exception {
  const WorldNowValidationException(this.errors);

  final List<String> errors;

  @override
  String toString() =>
      // i18n-ignore: 内部异常消息
      '世界此刻数据校验失败:\n${errors.map((String e) => ' - $e').join('\n')}';
}

/// 夏令时规则：某月第 N 个星期几切换，偏移 [offsetMinutes] 分钟。
///
/// `week` 取 1–4 表示第 N 个；5 表示当月最后一个。
class DstRule {
  const DstRule({
    required this.startMonth,
    required this.startWeek,
    required this.startWeekday,
    this.startHourUtc = 1,
    required this.endMonth,
    required this.endWeek,
    required this.endWeekday,
    this.endHourUtc = 1,
    required this.offsetMinutes,
  });

  factory DstRule.fromJson(Map<String, dynamic> json) => DstRule(
    startMonth: jsonInt(json['startMonth'], 'dstRule.startMonth'),
    startWeek: jsonInt(json['startWeek'], 'dstRule.startWeek'),
    startWeekday: jsonInt(json['startWeekday'], 'dstRule.startWeekday'),
    startHourUtc:
        jsonIntOrNull(json['startHourUtc'], 'dstRule.startHourUtc') ?? 1,
    endMonth: jsonInt(json['endMonth'], 'dstRule.endMonth'),
    endWeek: jsonInt(json['endWeek'], 'dstRule.endWeek'),
    endWeekday: jsonInt(json['endWeekday'], 'dstRule.endWeekday'),
    endHourUtc: jsonIntOrNull(json['endHourUtc'], 'dstRule.endHourUtc') ?? 1,
    offsetMinutes: jsonInt(json['offsetMinutes'], 'dstRule.offsetMinutes'),
  );

  final int startMonth;
  final int startWeek;
  final int startWeekday;
  final int startHourUtc;
  final int endMonth;
  final int endWeek;
  final int endWeekday;
  final int endHourUtc;
  final int offsetMinutes;

  /// 给定 UTC 时刻是否处于夏令时；返回额外偏移分钟（0 或 [offsetMinutes]）。
  int offsetMinutesAt(DateTime utcNow) {
    final DateTime utc = utcNow.toUtc();
    final DateTime start = _nthWeekdayUtc(
      utc.year,
      startMonth,
      startWeek,
      startWeekday,
      startHourUtc,
    );
    final DateTime end = _nthWeekdayUtc(
      utc.year,
      endMonth,
      endWeek,
      endWeekday,
      endHourUtc,
    );
    if (startMonth < endMonth) {
      return utc.isBefore(start) || !utc.isBefore(end) ? 0 : offsetMinutes;
    }
    if (startMonth > endMonth) {
      // 南半球：跨年（如 9 月开始、次年 4 月结束）。
      return !utc.isBefore(start) || utc.isBefore(end) ? offsetMinutes : 0;
    }
    return !utc.isBefore(start) && utc.isBefore(end) ? offsetMinutes : 0;
  }

  static DateTime _nthWeekdayUtc(
    int year,
    int month,
    int week,
    int weekday,
    int hour,
  ) {
    if (week >= 5) {
      final DateTime lastDay = DateTime.utc(year, month + 1, 0);
      final int diff = (lastDay.weekday - weekday) % 7;
      return DateTime.utc(year, month, lastDay.day - diff, hour);
    }
    final DateTime first = DateTime.utc(year, month, 1);
    final int diff = (weekday - first.weekday) % 7;
    final int day = 1 + diff + (week - 1) * 7;
    return DateTime.utc(year, month, day, hour);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'startMonth': startMonth,
    'startWeek': startWeek,
    'startWeekday': startWeekday,
    'startHourUtc': startHourUtc,
    'endMonth': endMonth,
    'endWeek': endWeek,
    'endWeekday': endWeekday,
    'endHourUtc': endHourUtc,
    'offsetMinutes': offsetMinutes,
  };

  @override
  bool operator ==(Object other) =>
      other is DstRule &&
      other.startMonth == startMonth &&
      other.startWeek == startWeek &&
      other.startWeekday == startWeekday &&
      other.startHourUtc == startHourUtc &&
      other.endMonth == endMonth &&
      other.endWeek == endWeek &&
      other.endWeekday == endWeekday &&
      other.endHourUtc == endHourUtc &&
      other.offsetMinutes == offsetMinutes;

  @override
  int get hashCode => deepHash(<Object?>[
    startMonth,
    startWeek,
    startWeekday,
    startHourUtc,
    endMonth,
    endWeek,
    endWeekday,
    endHourUtc,
    offsetMinutes,
  ]);
}

/// 一套时段色板（十六进制字符串，painter 解析；domain 零 Flutter）。
class WorldPalette {
  const WorldPalette({
    required this.skyTop,
    required this.skyBottom,
    required this.ink,
    required this.accent,
  });

  factory WorldPalette.fromJson(Map<String, dynamic> json) => WorldPalette(
    skyTop: jsonString(json['skyTop'], 'palette.skyTop'),
    skyBottom: jsonString(json['skyBottom'], 'palette.skyBottom'),
    ink: jsonString(json['ink'], 'palette.ink'),
    accent: jsonString(json['accent'], 'palette.accent'),
  );

  final String skyTop;
  final String skyBottom;
  final String ink;
  final String accent;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'skyTop': skyTop,
    'skyBottom': skyBottom,
    'ink': ink,
    'accent': accent,
  };

  @override
  bool operator ==(Object other) =>
      other is WorldPalette &&
      other.skyTop == skyTop &&
      other.skyBottom == skyBottom &&
      other.ink == ink &&
      other.accent == accent;

  @override
  int get hashCode => deepHash(<Object?>[skyTop, skyBottom, ink, accent]);
}

/// 世界地点（世界地点或路线沿途地点）。
class WorldPlace {
  const WorldPlace({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.countryCode,
    required this.lat,
    required this.lng,
    required this.utcOffsetMinutes,
    this.dstRule,
    required this.region,
    required this.scope,
    this.routeIds = const <String>[],
    this.milestoneIndex,
    this.landmarkId,
    required this.motifKey,
    required this.palette,
  });

  factory WorldPlace.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawPalette = jsonMap(
      json['palette'],
      'worldPlace.palette',
    );
    final Map<String, WorldPalette> palette = <String, WorldPalette>{
      for (final String key in const <String>['dawn', 'day', 'dusk', 'night'])
        if (rawPalette[key] != null)
          key: WorldPalette.fromJson(
            jsonMap(rawPalette[key], 'worldPlace.palette.$key'),
          ),
    };
    return WorldPlace(
      id: jsonString(json['id'], 'worldPlace.id'),
      name: jsonString(json['name'], 'worldPlace.name'),
      shortLabel: jsonString(json['shortLabel'], 'worldPlace.shortLabel'),
      countryCode: jsonString(json['countryCode'], 'worldPlace.countryCode'),
      lat: jsonDouble(json['lat'], 'worldPlace.lat'),
      lng: jsonDouble(json['lng'], 'worldPlace.lng'),
      utcOffsetMinutes: jsonInt(
        json['utcOffsetMinutes'],
        'worldPlace.utcOffsetMinutes',
      ),
      dstRule: json['dstRule'] == null
          ? null
          : DstRule.fromJson(jsonMap(json['dstRule'], 'worldPlace.dstRule')),
      region: jsonString(json['region'], 'worldPlace.region'),
      scope: jsonString(json['scope'], 'worldPlace.scope'),
      routeIds:
          jsonListOrNull(json['routeIds'], 'worldPlace.routeIds')
              ?.map((Object? e) => jsonString(e, 'worldPlace.routeIds[]'))
              .toList(growable: false) ??
          const <String>[],
      milestoneIndex: jsonIntOrNull(
        json['milestoneIndex'],
        'worldPlace.milestoneIndex',
      ),
      landmarkId: jsonStringOrNull(json['landmarkId'], 'worldPlace.landmarkId'),
      motifKey: jsonString(json['motifKey'], 'worldPlace.motifKey'),
      palette: palette,
    );
  }

  final String id;
  final String name;
  final String shortLabel;
  final String countryCode;
  final double lat;
  final double lng;
  final int utcOffsetMinutes;
  final DstRule? dstRule;
  final String region;

  /// `world`（探索页 / 世界地点）或 `route`（路线沿途地点，仅明信片）。
  final String scope;
  final List<String> routeIds;
  final int? milestoneIndex;
  final String? landmarkId;
  final String motifKey;
  final Map<String, WorldPalette> palette;

  bool get isWorld => scope == 'world';

  bool get isRoute => scope == 'route';

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'shortLabel': shortLabel,
    'countryCode': countryCode,
    'lat': lat,
    'lng': lng,
    'utcOffsetMinutes': utcOffsetMinutes,
    if (dstRule != null) 'dstRule': dstRule!.toJson(),
    'region': region,
    'scope': scope,
    if (routeIds.isNotEmpty) 'routeIds': routeIds,
    if (milestoneIndex != null) 'milestoneIndex': milestoneIndex,
    if (landmarkId != null) 'landmarkId': landmarkId,
    'motifKey': motifKey,
    'palette': <String, dynamic>{
      for (final MapEntry<String, WorldPalette> e in palette.entries)
        e.key: e.value.toJson(),
    },
  };

  @override
  bool operator ==(Object other) =>
      other is WorldPlace &&
      other.id == id &&
      other.name == name &&
      other.shortLabel == shortLabel &&
      other.countryCode == countryCode &&
      other.lat == lat &&
      other.lng == lng &&
      other.utcOffsetMinutes == utcOffsetMinutes &&
      other.dstRule == dstRule &&
      other.region == region &&
      other.scope == scope &&
      deepListEquals<String>(other.routeIds, routeIds) &&
      other.milestoneIndex == milestoneIndex &&
      other.landmarkId == landmarkId &&
      other.motifKey == motifKey &&
      _paletteEquals(other.palette, palette);

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    name,
    shortLabel,
    countryCode,
    lat,
    lng,
    utcOffsetMinutes,
    dstRule,
    region,
    scope,
    routeIds,
    milestoneIndex,
    landmarkId,
    motifKey,
    palette.keys.toList()..sort(),
    for (final String key in palette.keys.toList()..sort()) palette[key],
  ]);

  static bool _paletteEquals(
    Map<String, WorldPalette> a,
    Map<String, WorldPalette> b,
  ) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, WorldPalette> e in a.entries) {
      if (b[e.key] != e.value) return false;
    }
    return true;
  }
}

/// 一条时令事件（明确标「时令」而非「实时」）。
class WorldAlmanacEvent {
  const WorldAlmanacEvent({
    required this.id,
    required this.placeId,
    required this.months,
    required this.dayparts,
    required this.title,
    required this.line,
    required this.kind,
    required this.sourceNote,
    this.routeIds = const <String>[],
  });

  factory WorldAlmanacEvent.fromJson(Map<String, dynamic> json) =>
      WorldAlmanacEvent(
        id: jsonString(json['id'], 'almanac.id'),
        placeId: jsonString(json['placeId'], 'almanac.placeId'),
        months: jsonList(json['months'], 'almanac.months')
            .map((Object? e) => jsonInt(e, 'almanac.months[]'))
            .toList(growable: false),
        dayparts: jsonList(json['dayparts'], 'almanac.dayparts')
            .map((Object? e) => jsonString(e, 'almanac.dayparts[]'))
            .toList(growable: false),
        title: jsonString(json['title'], 'almanac.title'),
        line: jsonString(json['line'], 'almanac.line'),
        kind: jsonString(json['kind'], 'almanac.kind'),
        sourceNote: jsonString(json['sourceNote'], 'almanac.sourceNote'),
        routeIds:
            jsonListOrNull(json['routeIds'], 'almanac.routeIds')
                ?.map((Object? e) => jsonString(e, 'almanac.routeIds[]'))
                .toList(growable: false) ??
            const <String>[],
      );

  final String id;
  final String placeId;
  final List<int> months;
  final List<String> dayparts;
  final String title;
  final String line;
  final String kind;
  final String sourceNote;
  final List<String> routeIds;

  bool matches({required int month, required String daypart}) =>
      months.contains(month) && dayparts.contains(daypart);

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'placeId': placeId,
    'months': months,
    'dayparts': dayparts,
    'title': title,
    'line': line,
    'kind': kind,
    'sourceNote': sourceNote,
    if (routeIds.isNotEmpty) 'routeIds': routeIds,
  };

  @override
  bool operator ==(Object other) =>
      other is WorldAlmanacEvent &&
      other.id == id &&
      other.placeId == placeId &&
      deepListEquals<int>(other.months, months) &&
      deepListEquals<String>(other.dayparts, dayparts) &&
      other.title == title &&
      other.line == line &&
      other.kind == kind &&
      other.sourceNote == sourceNote &&
      deepListEquals<String>(other.routeIds, routeIds);

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    placeId,
    months,
    dayparts,
    title,
    line,
    kind,
    sourceNote,
    routeIds,
  ]);
}

/// 一条「远方此刻」展示数据。
class WorldMoment {
  const WorldMoment({
    required this.place,
    required this.localTime,
    required this.daypart,
    required this.event,
    required this.text,
  });

  final WorldPlace place;

  /// 当地墙钟时间（以 UTC 容器承载，读取 hour/minute 即可）。
  final DateTime localTime;
  final String daypart;
  final WorldAlmanacEvent? event;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is WorldMoment &&
      other.place == place &&
      other.localTime == localTime &&
      other.daypart == daypart &&
      other.event == event &&
      other.text == text;

  @override
  int get hashCode =>
      deepHash(<Object?>[place, localTime, daypart, event, text]);
}

/// 一张世界明信片的确定性数据。
class WorldPostcardData {
  const WorldPostcardData({
    required this.place,
    required this.localTime,
    required this.daypart,
    required this.event,
    required this.frontText,
    required this.earthDegrees,
    required this.minutes,
    required this.routeId,
    required this.routeName,
    required this.distanceKm,
    required this.completedAt,
    required this.completionCount,
  });

  final WorldPlace place;
  final DateTime localTime;
  final String daypart;
  final WorldAlmanacEvent? event;
  final String frontText;
  final double earthDegrees;
  final int minutes;
  final String routeId;
  final String routeName;
  final double distanceKm;
  final DateTime completedAt;
  final int completionCount;

  @override
  bool operator ==(Object other) =>
      other is WorldPostcardData &&
      other.place == place &&
      other.localTime == localTime &&
      other.daypart == daypart &&
      other.event == event &&
      other.frontText == frontText &&
      other.earthDegrees == earthDegrees &&
      other.minutes == minutes &&
      other.routeId == routeId &&
      other.routeName == routeName &&
      other.distanceKm == distanceKm &&
      other.completedAt == completedAt &&
      other.completionCount == completionCount;

  @override
  int get hashCode => deepHash(<Object?>[
    place,
    localTime,
    daypart,
    event,
    frontText,
    earthDegrees,
    minutes,
    routeId,
    routeName,
    distanceKm,
    completedAt,
    completionCount,
  ]);
}

/// 明信片背面预设寄语。
class WorldEncouragement {
  const WorldEncouragement({
    required this.id,
    required this.text,
    required this.tone,
  });

  factory WorldEncouragement.fromJson(Map<String, dynamic> json) =>
      WorldEncouragement(
        id: jsonString(json['id'], 'encouragement.id'),
        text: jsonString(json['text'], 'encouragement.text'),
        tone: jsonString(json['tone'], 'encouragement.tone'),
      );

  final String id;
  final String text;
  final String tone;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'text': text,
    'tone': tone,
  };

  @override
  bool operator ==(Object other) =>
      other is WorldEncouragement &&
      other.id == id &&
      other.text == text &&
      other.tone == tone;

  @override
  int get hashCode => deepHash(<Object?>[id, text, tone]);
}

/// 「此刻的远方」只读目录（`assets/data/world_now.json`）。
class WorldNowCatalog {
  const WorldNowCatalog({
    required this.places,
    required this.almanac,
    required this.templates,
    required this.encouragements,
  });

  factory WorldNowCatalog.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawTemplates = jsonMap(
      json['templates'],
      'worldNow.templates',
    );
    final WorldNowCatalog catalog = WorldNowCatalog(
      places: jsonList(json['places'], 'worldNow.places')
          .map(
            (Object? e) => WorldPlace.fromJson(jsonMap(e, 'worldNow.places[]')),
          )
          .toList(growable: false),
      almanac: jsonList(json['almanac'], 'worldNow.almanac')
          .map(
            (Object? e) =>
                WorldAlmanacEvent.fromJson(jsonMap(e, 'worldNow.almanac[]')),
          )
          .toList(growable: false),
      templates: <String, String>{
        for (final MapEntry<String, dynamic> e in rawTemplates.entries)
          e.key: jsonString(e.value, 'worldNow.templates.${e.key}'),
      },
      encouragements:
          jsonList(json['encouragements'], 'worldNow.encouragements')
              .map(
                (Object? e) => WorldEncouragement.fromJson(
                  jsonMap(e, 'worldNow.encouragements[]'),
                ),
              )
              .toList(growable: false),
    );
    catalog.validateOrThrow();
    return catalog;
  }

  static const WorldNowCatalog empty = WorldNowCatalog(
    places: <WorldPlace>[],
    almanac: <WorldAlmanacEvent>[],
    templates: <String, String>{},
    encouragements: <WorldEncouragement>[],
  );

  final List<WorldPlace> places;
  final List<WorldAlmanacEvent> almanac;
  final Map<String, String> templates;
  final List<WorldEncouragement> encouragements;

  bool get isEmpty => places.isEmpty;

  List<WorldPlace> get worldPlaces =>
      places.where((WorldPlace p) => p.isWorld).toList(growable: false);

  List<WorldPlace> routePlacesFor(String routeId) => places
      .where((WorldPlace p) => p.isRoute && p.routeIds.contains(routeId))
      .toList(growable: false);

  WorldPlace? placeById(String id) {
    for (final WorldPlace place in places) {
      if (place.id == id) return place;
    }
    return null;
  }

  String template(String key) => templates[key] ?? '';

  List<WorldAlmanacEvent> eventsForPlace(
    WorldPlace place, {
    required int month,
    required String daypart,
  }) {
    final List<WorldAlmanacEvent> own = almanac
        .where(
          (WorldAlmanacEvent e) =>
              e.placeId == place.id &&
              e.matches(month: month, daypart: daypart),
        )
        .toList(growable: false);
    if (own.isNotEmpty || !place.isRoute) return own;
    return almanac
        .where(
          (WorldAlmanacEvent e) =>
              e.routeIds.any(place.routeIds.contains) &&
              e.matches(month: month, daypart: daypart),
        )
        .toList(growable: false);
  }

  /// 结构性校验；返回全部错误（空表示通过）。
  List<String> validate() {
    final List<String> errors = <String>[];
    if (places.isEmpty) {
      errors.add('places 为空'); // i18n-ignore: 内部异常消息
    }
    final Set<String> placeIds = <String>{};
    for (final WorldPlace place in places) {
      if (!placeIds.add(place.id)) {
        errors.add('地点 id 重复: ${place.id}'); // i18n-ignore: 内部异常消息
      }
      if (place.name.isEmpty || place.shortLabel.isEmpty) {
        errors.add('${place.id} 缺少名称'); // i18n-ignore: 内部异常消息
      }
      if (place.lat < -90 || place.lat > 90) {
        errors.add('${place.id} lat 越界: ${place.lat}'); // i18n-ignore: 内部异常消息
      }
      if (place.lng < -180 || place.lng > 180) {
        errors.add('${place.id} lng 越界: ${place.lng}'); // i18n-ignore: 内部异常消息
      }
      if (place.utcOffsetMinutes < -720 || place.utcOffsetMinutes > 840) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} utcOffsetMinutes 越界: ${place.utcOffsetMinutes}',
        );
      }
      if (place.scope != 'world' && place.scope != 'route') {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} scope 非法: ${place.scope}',
        );
      }
      if (place.isRoute && place.routeIds.isEmpty) {
        errors.add('${place.id} 路线地点缺少 routeIds'); // i18n-ignore: 内部异常消息
      }
      for (final String key in const <String>['dawn', 'day', 'dusk', 'night']) {
        if (!place.palette.containsKey(key)) {
          errors.add(
            // i18n-ignore: 内部异常消息
            '${place.id} palette 缺少 $key',
          );
        }
      }
      final DstRule? rule = place.dstRule;
      if (rule != null) {
        if (rule.startMonth < 1 ||
            rule.startMonth > 12 ||
            rule.endMonth < 1 ||
            rule.endMonth > 12 ||
            rule.startWeek < 1 ||
            rule.startWeek > 5 ||
            rule.endWeek < 1 ||
            rule.endWeek > 5 ||
            rule.startWeekday < 1 ||
            rule.startWeekday > 7 ||
            rule.endWeekday < 1 ||
            rule.endWeekday > 7 ||
            rule.offsetMinutes < 0 ||
            rule.offsetMinutes > 120) {
          errors.add('${place.id} dstRule 非法'); // i18n-ignore: 内部异常消息
        }
      }
    }
    final Set<String> eventIds = <String>{};
    for (final WorldAlmanacEvent event in almanac) {
      if (!eventIds.add(event.id)) {
        errors.add('事件 id 重复: ${event.id}'); // i18n-ignore: 内部异常消息
      }
      if (!placeIds.contains(event.placeId)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${event.id} 指向未知地点: ${event.placeId}',
        );
      }
      if (event.months.isEmpty ||
          event.months.any((int m) => m < 1 || m > 12)) {
        errors.add('${event.id} months 非法'); // i18n-ignore: 内部异常消息
      }
      if (event.dayparts.isEmpty ||
          event.dayparts.any(
            (String d) =>
                !const <String>['dawn', 'day', 'dusk', 'night'].contains(d),
          )) {
        errors.add('${event.id} dayparts 非法'); // i18n-ignore: 内部异常消息
      }
      if (event.title.isEmpty ||
          event.line.isEmpty ||
          event.sourceNote.isEmpty) {
        errors.add('${event.id} 缺少文案'); // i18n-ignore: 内部异常消息
      }
      if (!const <String>[
        'wildlife',
        'vista',
        'phenomenon',
      ].contains(event.kind)) {
        errors.add('${event.id} kind 非法: ${event.kind}'); // i18n-ignore: 内部异常消息
      }
    }
    for (final String key in _requiredTemplates) {
      if ((templates[key] ?? '').isEmpty) {
        errors.add('templates 缺少 $key'); // i18n-ignore: 内部异常消息
      }
    }
    final Set<String> encouragementIds = <String>{};
    for (final WorldEncouragement encouragement in encouragements) {
      if (!encouragementIds.add(encouragement.id)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '寄语 id 重复: ${encouragement.id}',
        );
      }
      if (encouragement.text.isEmpty) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${encouragement.id} 缺少寄语文本',
        );
      }
    }
    return errors;
  }

  void validateOrThrow() {
    final List<String> errors = validate();
    if (errors.isNotEmpty) throw WorldNowValidationException(errors);
  }

  static const List<String> _requiredTemplates = <String>[
    'ambient',
    'postcardFront',
    'postcardFrontShort',
    'postcardBackDefault',
    'postcardStampValue',
    'postcardStampAlt',
    'postcardPostmark',
    'postcardRouteLine',
    'postcardSeasonNote',
    'postcardBackTitle',
    'postcardBackHint',
    'postcardBackPlaceholder',
    'postcardBackEmpty',
    'postcardBackShuffle',
    'postcardSave',
    'postcardShare',
    'postcardClose',
    'postcardEntry',
    'postcardNotYet',
    'postcardAlready',
    'exploreWorldNowTitle',
    'exploreWorldNowExpand',
    'exploreWorldNowCollapse',
    'exploreWorldNowEmpty',
    'journeyWhisperTitle',
    'journeyWhisperEmpty',
    'journeyWhisperSummaryTitle',
    'journeyWhisperSummaryEmpty',
    'worldNowSeasonTag',
    'worldNowLocalTime',
    'worldNowSourcePrefix',
  ];
}
