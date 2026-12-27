import 'dart:math' as math;

import '../models/catalog.dart';
import '../models/route.dart';
import '../models/world_now.dart';
import '../models/world_postcard_record.dart';

/// 「此刻的远方」纯函数引擎（零 Flutter、确定性、离线可用）。
class WorldNowEngine {
  const WorldNowEngine({required this.catalog});

  final TrailCatalog catalog;

  /// 轮换槽位长度（秒）：探索页约 6–8 秒轮换一条。
  static const int rotationSlotSeconds = 7;

  /// 探索页最多展示的条数（3–5 条）。
  static const int maxExploreMoments = 5;

  /// 当地墙钟时间（以 UTC 容器承载，读取 hour/minute 即可）。
  DateTime localTimeAt(WorldPlace place, DateTime utcNow) {
    final int dst = place.dstRule?.offsetMinutesAt(utcNow) ?? 0;
    return utcNow.toUtc().add(Duration(minutes: place.utcOffsetMinutes + dst));
  }

  /// 当地小时 → 时段（dawn / day / dusk / night）。
  String daypartForHour(int hour) {
    if (hour >= 5 && hour < 8) return 'dawn';
    if (hour >= 8 && hour < 17) return 'day';
    if (hour >= 17 && hour < 20) return 'dusk';
    return 'night';
  }

  /// 按月份 + 当地时段选当季事件；无事件返回 null。
  WorldAlmanacEvent? eventFor(WorldPlace place, int month, String daypart) {
    final List<WorldAlmanacEvent> events = catalog.worldNow.eventsForPlace(
      place,
      month: month,
      daypart: daypart,
    );
    return events.isEmpty ? null : events.first;
  }

  /// 确定性轮换索引：所有界面共用同一索引。
  int rotationIndex(DateTime now, int count) {
    if (count <= 0) return 0;
    final int slot =
        now.millisecondsSinceEpoch.abs() ~/ (rotationSlotSeconds * 1000);
    return slot % count;
  }

  /// 单条环境行（地点 + 当地时刻 + 当季事件 + 文案）；无事件返回 null。
  WorldMoment? ambientLine(DateTime now, int slot) {
    final List<WorldPlace> places = catalog.worldNow.worldPlaces;
    if (places.isEmpty) return null;
    final WorldPlace place = places[slot.abs() % places.length];
    return _momentFor(place, now);
  }

  /// 探索页用：返回世界地点 3–5 条（不随选中路线切换）。
  List<WorldMoment> exploreMoments(DateTime now) {
    final List<WorldPlace> places = catalog.worldNow.worldPlaces;
    if (places.isEmpty) return const <WorldMoment>[];
    final List<WorldMoment> moments = <WorldMoment>[];
    for (final WorldPlace place in places) {
      if (moments.length >= maxExploreMoments) break;
      final WorldMoment? moment = _momentFor(place, now);
      if (moment != null) moments.add(moment);
    }
    return moments;
  }

  WorldMoment? _momentFor(WorldPlace place, DateTime now) {
    final DateTime local = localTimeAt(place, now);
    final String daypart = daypartForHour(local.hour);
    final WorldAlmanacEvent? event = eventFor(place, local.month, daypart);
    if (event == null) return null;
    final String text =
        _fill(catalog.worldNow.template('ambient'), <String, String>{
          'place': place.shortLabel,
          'time': formatLocalTime(local),
          'event': event.line,
        });
    return WorldMoment(
      place: place,
      localTime: local,
      daypart: daypart,
      event: event,
      text: text,
    );
  }

  /// 按路线长度返回明信片生成间隔（1 / 2 / 3 次完成）。
  int postcardIntervalFor(Route route) {
    if (route.daysSuggested <= 2 || route.distanceKm <= 30) return 1;
    if (route.daysSuggested <= 5 || route.distanceKm <= 100) return 2;
    return 3;
  }

  /// `finishedCount` 含本次完成；`finishedCount % interval == 0` 时生成。
  bool shouldGeneratePostcard({
    required Route route,
    required int finishedCount,
  }) {
    if (finishedCount <= 0) return false;
    return finishedCount % postcardIntervalFor(route) == 0;
  }

  /// 生成一张世界明信片数据；目录为空或无可用事件时返回 null。
  WorldPostcardData? postcardFor({
    required DateTime completedAt,
    required double effectiveSeconds,
    required Route route,
    required int completionCount,
  }) {
    final WorldNowCatalog worldNow = catalog.worldNow;
    if (worldNow.isEmpty) return null;
    final List<WorldPlace> routePlaces = worldNow.routePlacesFor(route.id);
    final List<WorldPlace> worldPlaces = worldNow.worldPlaces;
    final List<WorldPlace> combined = <WorldPlace>[
      ...routePlaces,
      ...worldPlaces,
    ];
    if (combined.isEmpty) return null;

    WorldPlace place;
    if (routePlaces.isNotEmpty &&
        completionCount > 0 &&
        completionCount <= routePlaces.length) {
      place = routePlaces[completionCount - 1];
    } else if (worldPlaces.isNotEmpty) {
      place = worldPlaces[rotationIndex(completedAt, worldPlaces.length)];
    } else {
      place = combined[rotationIndex(completedAt, combined.length)];
    }

    final DateTime local = localTimeAt(place, completedAt);
    final String daypart = daypartForHour(local.hour);
    final WorldAlmanacEvent? event = eventFor(place, local.month, daypart);
    if (event == null) return null;

    final double minutesExact = effectiveSeconds / 60;
    final int minutes = math.max(1, minutesExact.round());
    final double earthDegrees = minutesExact * 0.25;
    final String frontText =
        _fill(worldNow.template('postcardFront'), <String, String>{
          'minutes': '$minutes',
          'degrees': formatDegrees(earthDegrees),
          'place': place.shortLabel,
          'time': formatLocalTime(local),
          'event': event.line,
          'route': route.name,
          'km': route.distanceKm.toStringAsFixed(1),
        });
    return WorldPostcardData(
      place: place,
      localTime: local,
      daypart: daypart,
      event: event,
      frontText: frontText,
      earthDegrees: earthDegrees,
      minutes: minutes,
      routeId: route.id,
      routeName: route.name,
      distanceKm: route.distanceKm,
      completedAt: completedAt,
      completionCount: completionCount,
    );
  }

  /// 从已持久化的明信片记录还原展示数据（世界信箱详情 / 重新渲染用）。
  WorldPostcardData? postcardFromRecord(
    WorldPostcardRecord record, {
    Route? route,
  }) {
    final WorldNowCatalog worldNow = catalog.worldNow;
    final WorldPlace? place = worldNow.placeById(record.placeId);
    if (place == null) return null;
    final DateTime completedAt =
        DateTime.tryParse(record.createdAt)?.toLocal() ?? DateTime.now();
    final DateTime local = localTimeAt(place, completedAt);
    final String daypart = daypartForHour(local.hour);
    WorldAlmanacEvent? event;
    if (record.eventId != null) {
      for (final WorldAlmanacEvent item in worldNow.almanac) {
        if (item.id == record.eventId) {
          event = item;
          break;
        }
      }
    }
    event ??= eventFor(place, local.month, daypart);
    if (event == null) return null;
    final double minutesExact = record.effectiveSeconds / 60;
    final int minutes = math.max(1, minutesExact.round());
    final double earthDegrees = minutesExact * 0.25;
    final String routeName = route?.name ?? record.routeId;
    final double distanceKm = route?.distanceKm ?? 0;
    final String frontText =
        record.frontText ??
        _fill(worldNow.template('postcardFront'), <String, String>{
          'minutes': '$minutes',
          'degrees': formatDegrees(earthDegrees),
          'place': place.shortLabel,
          'time': formatLocalTime(local),
          'event': event.line,
          'route': routeName,
          'km': distanceKm.toStringAsFixed(1),
        });
    return WorldPostcardData(
      place: place,
      localTime: local,
      daypart: daypart,
      event: event,
      frontText: frontText,
      earthDegrees: earthDegrees,
      minutes: minutes,
      routeId: record.routeId,
      routeName: routeName,
      distanceKm: distanceKm,
      completedAt: completedAt,
      completionCount: record.completionCount,
    );
  }

  static String formatLocalTime(DateTime local) =>
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';

  static String formatDegrees(double degrees) {
    final String fixed = degrees.toStringAsFixed(2);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _fill(String template, Map<String, String> values) {
    String result = template;
    for (final MapEntry<String, String> entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value);
    }
    return result;
  }
}
