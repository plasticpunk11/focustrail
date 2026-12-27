import 'dart:convert';

import '../models/roam_encounter.dart';
import '../models/roam_graph.dart';
import '../models/roam_journal.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/route.dart';
import 'roam_journal_copy.dart';
import 'roam_random.dart';

/// 漫游手账拼装结果（纯数据，供 `TripData` 工厂 / 结算页 / 测试消费）。
class RoamJournalDraft {
  const RoamJournalDraft({
    required this.title,
    required this.opening,
    required this.encounterLines,
    required this.closing,
    required this.routeCoordinates,
    required this.encounters,
    required this.distanceM,
    required this.durationMinutes,
    required this.timeOfDay,
  });

  final String title;
  final String opening;

  /// 已渲染的路过句（无路过时为 `noEncounterLine` 兜底句）。
  final List<String> encounterLines;
  final String closing;

  /// 已走轨迹坐标（来自 `routeSnapshotJson`；缺失时为空）。
  final List<LatLngPoint> routeCoordinates;

  /// 实际入选的 encounter（按里程顺序；无路过时为空）。
  final List<RoamEncounter> encounters;
  final double distanceM;
  final int durationMinutes;
  final RoamTimeOfDay timeOfDay;

  /// 手账正文：开篇 + 路过段落 + 收尾。
  String get fullText =>
      <String>[opening, ...encounterLines, closing].join('\n');
}

/// 漫游手账 composer（纯 Dart，确定性：同 seed 同文案）。
///
/// 沉浸式虚构：允许第一人称体验句，不标注想象；只使用真实 POI 名称/类别，
/// 不编造价格、具体人物身份、营业状态/交易事实。用户可在手账工作室继续编辑。
class RoamJournalComposer {
  const RoamJournalComposer({this.maxEncounters = 4});

  final int maxEncounters;

  static const List<RoamPoiCategory> _priorityCategories = <RoamPoiCategory>[
    RoamPoiCategory.cafe,
    RoamPoiCategory.bakery,
    RoamPoiCategory.bookshop,
    RoamPoiCategory.sight,
    RoamPoiCategory.heritage,
  ];

  RoamJournalDraft compose({
    required RoamPlace place,
    required RoamSession session,
    required RoamJournalCopy copy,
    String? placeName,
    List<RoamEncounter>? encounters,
    List<LatLngPoint>? routeCoordinates,
  }) => _compose(
    placeName: placeName ?? place.name,
    placeRegion: place.region,
    seed: session.seed,
    startedAt: session.startedAt,
    endedAt: session.endedAt,
    distanceM: session.distanceM,
    durationMinutes: session.durationMinutes,
    encounters: encounters ?? session.encounters,
    routeSnapshotJson: session.routeSnapshotJson,
    copy: copy,
    routeCoordinates: routeCoordinates,
  );

  RoamJournalDraft composeFromSnapshot({
    required RoamJournalSnapshot snapshot,
    required RoamJournalCopy copy,
  }) => _compose(
    placeName: snapshot.placeName,
    placeRegion: snapshot.placeRegion,
    seed: snapshot.seed,
    startedAt: snapshot.startedAt,
    endedAt: snapshot.endedAt,
    distanceM: snapshot.distanceM,
    durationMinutes: snapshot.durationMinutes,
    encounters: snapshot.encounters,
    routeSnapshotJson: snapshot.routeSnapshotJson,
    copy: copy,
  );

  RoamJournalDraft _compose({
    required String placeName,
    required String placeRegion,
    required String seed,
    required String startedAt,
    required String endedAt,
    required double distanceM,
    required int durationMinutes,
    required List<RoamEncounter> encounters,
    required String? routeSnapshotJson,
    required RoamJournalCopy copy,
    List<LatLngPoint>? routeCoordinates,
  }) {
    final RoamRandom rng = RoamRandom(roamSeedFromString(seed));
    final RoamTimeOfDay timeOfDay = _timeOfDay(startedAt, endedAt);
    final String timeLabel = copy.timeOfDayLabels[timeOfDay] ?? '';
    final String weather = copy.weatherDefault;

    String fill(String template, {String? name}) => template
        .replaceAll('{name}', name ?? '')
        .replaceAll('{place}', placeName)
        .replaceAll('{timeOfDay}', timeLabel)
        .replaceAll('{weather}', weather);

    final String title = fill(copy.titleTemplate);
    final String opening = fill(copy.openingTemplate);

    final List<RoamEncounter> selected = _selectEncounters(encounters);
    final Map<RoamPoiCategory, Set<int>> usedTemplates =
        <RoamPoiCategory, Set<int>>{};
    final List<String> encounterLines = <String>[];
    for (final RoamEncounter encounter in selected) {
      final List<String> templates = copy.templatesFor(encounter.category);
      if (templates.isEmpty) {
        encounterLines.add(fill(copy.noEncounterLine));
        continue;
      }
      final Set<int> used = usedTemplates.putIfAbsent(
        encounter.category,
        () => <int>{},
      );
      final int index = _pickTemplateIndex(templates.length, used, rng);
      used.add(index);
      encounterLines.add(fill(templates[index], name: encounter.name));
    }
    if (encounterLines.isEmpty) {
      encounterLines.add(fill(copy.noEncounterLine));
    }

    final String closing = copy.closingTemplates.isEmpty
        ? ''
        : fill(
            copy.closingTemplates[rng.nextInt(copy.closingTemplates.length)],
          );

    final List<LatLngPoint> coordinates =
        routeCoordinates ?? _coordinatesFromSnapshot(routeSnapshotJson);

    return RoamJournalDraft(
      title: title,
      opening: opening,
      encounterLines: List<String>.unmodifiable(encounterLines),
      closing: closing,
      routeCoordinates: List<LatLngPoint>.unmodifiable(coordinates),
      encounters: List<RoamEncounter>.unmodifiable(selected),
      distanceM: distanceM,
      durationMinutes: durationMinutes,
      timeOfDay: timeOfDay,
    );
  }

  List<RoamEncounter> _selectEncounters(List<RoamEncounter> encounters) {
    if (encounters.isEmpty) return const <RoamEncounter>[];
    final List<RoamEncounter> chronological = List<RoamEncounter>.of(encounters)
      ..sort((RoamEncounter a, RoamEncounter b) => a.atM.compareTo(b.atM));
    if (chronological.length <= maxEncounters) return chronological;

    final List<RoamEncounter> prioritized =
        List<RoamEncounter>.of(chronological)
          ..sort((RoamEncounter a, RoamEncounter b) {
            final int pa = _priorityOf(a.category);
            final int pb = _priorityOf(b.category);
            if (pa != pb) return pa.compareTo(pb);
            return a.atM.compareTo(b.atM);
          });
    final List<RoamEncounter> picked =
        prioritized.take(maxEncounters).toList(growable: false)
          ..sort((RoamEncounter a, RoamEncounter b) => a.atM.compareTo(b.atM));
    return picked;
  }

  int _priorityOf(RoamPoiCategory category) {
    final int index = _priorityCategories.indexOf(category);
    return index < 0 ? _priorityCategories.length : index;
  }

  int _pickTemplateIndex(int length, Set<int> used, RoamRandom rng) {
    if (used.length >= length) return rng.nextInt(length);
    for (int attempt = 0; attempt < length; attempt += 1) {
      final int candidate = rng.nextInt(length);
      if (!used.contains(candidate)) return candidate;
    }
    return rng.nextInt(length);
  }

  RoamTimeOfDay _timeOfDay(String startedAt, String endedAt) {
    final DateTime? time =
        DateTime.tryParse(startedAt)?.toLocal() ??
        DateTime.tryParse(endedAt)?.toLocal();
    if (time == null) return RoamTimeOfDay.afternoon;
    final int hour = time.hour;
    if (hour >= 5 && hour < 12) return RoamTimeOfDay.morning;
    if (hour >= 12 && hour < 18) return RoamTimeOfDay.afternoon;
    if (hour >= 18 && hour < 22) return RoamTimeOfDay.evening;
    return RoamTimeOfDay.night;
  }

  List<LatLngPoint> _coordinatesFromSnapshot(String? raw) {
    if (raw == null || raw.isEmpty) return const <LatLngPoint>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return RoamRoute.fromJson(decoded).coordinates;
      }
      if (decoded is Map) {
        return RoamRoute.fromJson(
          Map<String, dynamic>.from(decoded),
        ).coordinates;
      }
    } on Object {
      // 快照损坏时手账仍可生成，只是没有路线缩略图。
    }
    return const <LatLngPoint>[];
  }
}
