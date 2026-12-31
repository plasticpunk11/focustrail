import '../models/catalog.dart';
import '../models/diary.dart';
import '../models/focus_session.dart';
import '../models/milestone.dart';
import '../models/narrative.dart';
import '../models/roam_catalog.dart';
import '../models/roam_encounter.dart';
import '../models/roam_journal.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/route.dart';
import '../support/date_key.dart';
import '../support/format.dart';
import 'diary_postcard_composer.dart';
import 'journal_composer.dart';
import 'narrative_engine.dart';
import 'roam_journal_composer.dart';
import 'roam_journal_copy.dart';

/// 日记最小有效专注（秒）：不足不生成（避免误触 / 秒退产生空日记）。
const int kDiaryMinEffectiveSeconds = 180;

/// 会话 → 只读日记（读时派生，不落库）。
///
/// - 徒步：`FocusSession` + `Route` + 叙事段（`NarrativeEngine` 规则重建拾光）；
/// - 漫游：`RoamSession` + `RoamJournalComposer`（开篇 / 路过句 / 收尾）。
///
/// 纯 Dart、确定性：同输入同输出；所有文案来自 catalog / 领域文案接口，
/// 日期 / 数字格式化交给 UI（领域层不拼中文，i18n 边界）。
class DiaryComposer {
  const DiaryComposer({required this.catalog});

  final TrailCatalog catalog;

  /// 徒步会话 → 日记；有效专注不足阈值返回 null。
  ///
  /// [visitOrdinal] 为同路线日记序号（「第 N 次来」），由调用方按
  /// `endedAt` 更早的同路线日记数 + 1 计算。
  DiaryEntry? composeHike(
    FocusSession session, {
    int visitOrdinal = 1,
    DiaryFocusTag? focusTag,
  }) {
    if (session.effectiveSeconds < kDiaryMinEffectiveSeconds) return null;
    final DateTime startedAt = _parseLocal(session.startedAt);
    final DateTime endedAt = _parseLocal(session.endedAt, fallback: startedAt);
    final String dayKey = dateKey(endedAt);
    final Route? route = catalog.routeById(session.routeId);
    if (route == null) {
      // 未知路线：事实页降级，不崩溃、不编造正文。
      return DiaryEntry(
        id: 'diary-${session.id}',
        kind: DiaryKind.hike,
        sessionId: session.id,
        routeId: session.routeId,
        title: session.routeId,
        routeName: session.routeId,
        region: '',
        coverImage: '',
        startedAt: startedAt,
        endedAt: endedAt,
        dateKey: dayKey,
        effectiveSeconds: session.effectiveSeconds,
        durationMinutes: _minutes(session.effectiveSeconds),
        distanceM: session.metersEarned,
        weather: '',
        visitOrdinal: visitOrdinal,
        focusTag: focusTag,
        isFactOnly: true,
      );
    }

    final List<NarrativeSegment> narratives = _segmentsFor(route.id);
    final List<DiaryMoment> moments = _buildMoments(
      route: route,
      narratives: narratives,
      session: session,
      startedAt: startedAt,
    );
    final bool factOnly = moments.isEmpty;
    return DiaryEntry(
      id: 'diary-${session.id}',
      kind: DiaryKind.hike,
      sessionId: session.id,
      routeId: route.id,
      title: factOnly ? route.name : moments.first.title,
      routeName: route.name,
      region: route.region,
      coverImage: route.coverImage,
      startedAt: startedAt,
      endedAt: endedAt,
      dateKey: dayKey,
      effectiveSeconds: session.effectiveSeconds,
      durationMinutes: _minutes(session.effectiveSeconds),
      distanceM: session.metersEarned,
      weather: factOnly ? '' : moments.first.weather,
      visitOrdinal: visitOrdinal,
      maxElevationM: _maxElevation(route),
      moments: moments,
      focusTag: focusTag,
      isFactOnly: factOnly,
      track: route.coordinates,
      trackTotalMeters: route.totalMeters,
    );
  }

  /// 漫游会话 → 日记；有效专注不足阈值返回 null。
  ///
  /// [copy] 为当前语言的漫游文案接口；[place] 缺失（目录没有该地点）时
  /// 仍按会话事实生成事实页，不崩溃。
  DiaryEntry? composeRoam(
    RoamSession session, {
    required RoamJournalCopy copy,
    RoamPlace? place,
    String? placeName,
    String? placeRegion,
    DiaryFocusTag? focusTag,
  }) {
    if (session.effectiveSeconds < kDiaryMinEffectiveSeconds) return null;
    final DateTime startedAt = _parseLocal(session.startedAt);
    final DateTime endedAt = _parseLocal(session.endedAt, fallback: startedAt);
    final String dayKey = dateKey(endedAt);
    final String name = placeName ?? place?.name ?? session.placeId;
    final String region = placeRegion ?? place?.region ?? '';
    final bool known = place != null;

    final RoamJournalSnapshot snapshot = place != null
        ? RoamJournalSnapshot.fromSession(
            session,
            place: place,
            placeName: name,
            placeRegion: region,
          )
        : RoamJournalSnapshot(
            routeId: session.routeId,
            placeId: session.placeId,
            placeName: name,
            placeRegion: region,
            seed: session.seed,
            startedAt: session.startedAt,
            endedAt: session.endedAt,
            distanceM: session.distanceM,
            durationMinutes: session.durationMinutes,
            timerMode: session.timerMode,
            sessionId: session.id,
            encounters: session.encounters,
            routeSnapshotJson: session.routeSnapshotJson,
          );
    final RoamJournalDraft draft = const RoamJournalComposer()
        .composeFromSnapshot(snapshot: snapshot, copy: copy);

    // 正文路过句只取最多 4 段（RoamJournalComposer.maxEncounters），
    // 按 poiId 对齐到会话内全部已触发路过；未入选正文的用兜底句。
    final Map<String, String> linesByPoi = <String, String>{};
    final int paired = draft.encounters.length < draft.encounterLines.length
        ? draft.encounters.length
        : draft.encounterLines.length;
    for (int i = 0; i < paired; i += 1) {
      linesByPoi.putIfAbsent(
        draft.encounters[i].poiId,
        () => draft.encounterLines[i],
      );
    }
    final List<DiaryEncounter> encounters =
        _dedupeEncounters(session.encounters)
            .map(
              (RoamEncounter e) => DiaryEncounter(
                poiId: e.poiId,
                name: e.name,
                category: e.category,
                atM: e.atM,
                line: linesByPoi[e.poiId] ?? copy.noEncounterLine,
              ),
            )
            .toList(growable: false);

    return DiaryEntry(
      id: 'diary-${session.id}',
      kind: DiaryKind.roam,
      sessionId: session.id,
      routeId: session.routeId,
      title: known ? draft.title : name,
      routeName: name,
      region: region,
      coverImage: place?.coverAsset ?? '',
      startedAt: startedAt,
      endedAt: endedAt,
      dateKey: dayKey,
      effectiveSeconds: session.effectiveSeconds,
      durationMinutes: session.durationMinutes,
      distanceM: session.distanceM,
      weather: '',
      opening: known ? draft.opening : null,
      closing: known ? draft.closing : null,
      encounters: encounters,
      focusTag: focusTag,
      isFactOnly: !known,
      track: draft.routeCoordinates,
    );
  }

  /// 该路线可用叙事段：有专属用专属，否则走通用拾光模板（同引擎 D8）。
  List<NarrativeSegment> _segmentsFor(String routeId) {
    final List<NarrativeSegment> own = catalog.narrativesFor(routeId);
    if (own.isNotEmpty) return own;
    return catalog.genericSegments;
  }

  /// 按 `NarrativeEngine` 规则重建拾光（无途中记录时的确定性近似）。
  ///
  /// - 有效专注 `< 600s` → 0 段（事实页）；
  /// - 否则段数 = `clamp(1 + floor((effective - 600) / 480), 1, 4)`；
  /// - 第 i 段落在 `progressCheckpoints[i]`：里程、时刻、段索引、海拔、
  ///   天气（`weatherPool[i % length]`）、文案与配图去重均对齐引擎。
  List<DiaryMoment> _buildMoments({
    required Route route,
    required List<NarrativeSegment> narratives,
    required FocusSession session,
    required DateTime startedAt,
  }) {
    if (narratives.isEmpty) return const <DiaryMoment>[];
    final double effective = session.effectiveSeconds;
    if (effective < NarrativeEngine.firstMomentSeconds) {
      return const <DiaryMoment>[];
    }
    final int count =
        (1 +
                ((effective - NarrativeEngine.firstMomentSeconds) /
                        NarrativeEngine.momentGapSeconds)
                    .floor())
            .clamp(1, NarrativeEngine.maxMomentsPerSession);
    final NarrativeEngine engine = NarrativeEngine(catalog: catalog);
    final JournalComposer composer = JournalComposer(catalog: catalog);
    final double total = route.totalMeters;
    final List<DiaryMoment> moments = <DiaryMoment>[];
    final Set<String> usedTitles = <String>{};
    final Set<String> usedPhotos = <String>{};

    for (int i = 0; i < count; i += 1) {
      final double checkpoint = NarrativeEngine.progressCheckpoints[i];
      final double triggerMeters = total > 0
          ? (total * checkpoint).clamp(0.0, total)
          : 0.0;
      final DateTime at = startedAt.add(
        Duration(milliseconds: (effective * checkpoint * 1000).round()),
      );
      final int segIdx = engine.segmentIndexForProgress(triggerMeters, total);
      final NarrativeSegment seg = segIdx < narratives.length
          ? narratives[segIdx]
          : narratives.first;
      final double ratio = total > 0
          ? (triggerMeters / total).clamp(0.0, 1.0)
          : 0.0;
      final double eleM = _elevationAt(route, ratio);
      final String weather = seg.weatherPool.isEmpty
          ? engine.weatherForRouteElevation(route.id, eleM, segIdx)
          : seg.weatherPool[i % seg.weatherPool.length];
      final String place = seg.placeLabel.isNotEmpty
          ? seg.placeLabel
          : _nearestMilestoneName(route, triggerMeters);
      final String daypartLabel =
          catalog.dayparts.labelForHour(at.hour)?.label ?? '';

      String title = composer.composeTitle(seg, i, daypartLabel);
      if (usedTitles.contains(title)) {
        // 兜底标题模板来自内容层（可随覆盖层翻译）。
        title = composer.composeTitle(
          seg,
          i,
          daypartLabel,
          forceFallback: true,
        );
      }
      usedTitles.add(title);

      final String photoUrl = _pickPhotoUrl(
        route: route,
        narratives: narratives,
        segment: seg,
        usedPhotoUrls: usedPhotos,
      );
      usedPhotos.add(photoUrl);

      moments.add(
        DiaryMoment(
          timeLabel: '${pad2(at.hour)}:${pad2(at.minute)}',
          placeLabel: place,
          title: title,
          content: composer.composeContent(seg, i).trim(),
          photoUrl: photoUrl,
          elevationM: eleM,
          weather: weather,
          segmentIndex: segIdx,
        ),
      );
    }
    return List<DiaryMoment>.unmodifiable(moments);
  }

  /// 与 `NarrativeEngine._pickPhotoUrl` 同规则：空则回退路线封面；
  /// 与已选图片重复时按 narratives 顺序回退到第一个未用过的可用图片。
  String _pickPhotoUrl({
    required Route route,
    required List<NarrativeSegment> narratives,
    required NarrativeSegment segment,
    required Set<String> usedPhotoUrls,
  }) {
    String usablePhoto(NarrativeSegment value) =>
        value.photoUrl.isEmpty ? route.coverImage : value.photoUrl;

    final String selected = usablePhoto(segment);
    if (!usedPhotoUrls.contains(selected)) return selected;
    for (final NarrativeSegment alt in narratives) {
      final String candidate = usablePhoto(alt);
      if (!usedPhotoUrls.contains(candidate)) return candidate;
    }
    return selected;
  }

  /// 按进度比例在轨迹点上线性插值海拔（取整）；无坐标时 1000m 兜底。
  double _elevationAt(Route route, double ratio) {
    final List<LatLngPoint> coords = route.coordinates;
    if (coords.isEmpty) return 1000;
    if (coords.length == 1) return coords.first.ele.roundToDouble();
    final double pos = ratio.clamp(0.0, 1.0) * (coords.length - 1);
    final int lower = pos.floor();
    final int upper = lower + 1 < coords.length ? lower + 1 : coords.length - 1;
    final double t = pos - lower;
    final double ele =
        coords[lower].ele + (coords[upper].ele - coords[lower].ele) * t;
    return ele.roundToDouble();
  }

  String _nearestMilestoneName(Route route, double triggerMeters) {
    if (route.milestones.isEmpty) return '';
    Milestone nearest = route.milestones.first;
    double bestDistance = (nearest.km * 1000 - triggerMeters).abs();
    for (final Milestone milestone in route.milestones) {
      final double distance = (milestone.km * 1000 - triggerMeters).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        nearest = milestone;
      }
    }
    return nearest.name;
  }

  double? _maxElevation(Route route) {
    if (route.coordinates.isEmpty) return null;
    double maxEle = route.coordinates.first.ele;
    for (final LatLngPoint point in route.coordinates) {
      if (point.ele > maxEle) maxEle = point.ele;
    }
    return maxEle.roundToDouble();
  }

  /// 会话内已触发路过：按里程正序，同一 `poiId` 只保留首次（不截断）。
  List<RoamEncounter> _dedupeEncounters(List<RoamEncounter> encounters) {
    if (encounters.isEmpty) return const <RoamEncounter>[];
    final List<RoamEncounter> sorted = List<RoamEncounter>.of(encounters)
      ..sort((RoamEncounter a, RoamEncounter b) {
        final int byM = a.atM.compareTo(b.atM);
        return byM != 0 ? byM : a.poiId.compareTo(b.poiId);
      });
    final Set<String> seen = <String>{};
    final List<RoamEncounter> out = <RoamEncounter>[];
    for (final RoamEncounter encounter in sorted) {
      if (seen.add(encounter.poiId)) out.add(encounter);
    }
    return out;
  }

  DateTime _parseLocal(String iso, {DateTime? fallback}) {
    final DateTime? parsed = DateTime.tryParse(iso);
    if (parsed != null) return parsed.toLocal();
    return fallback ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  int _minutes(double seconds) => (seconds / 60).round();
}

/// 聚合输入：全部会话 + 目录 + 当前语言文案接口 → `DiaryBook`。
///
/// - 徒步会话排除漫游的 `FocusSession`（`routeId` 以 `roam:` 开头，或
///   `id ∈ roamSessions.sessionId`）；
/// - 有效专注不足 [kDiaryMinEffectiveSeconds] 的会话不生成日记；
/// - 归属日按 `endedAt` 本地日历日（跨午夜归结束日），日记按 `endedAt` 倒序；
/// - 同路线「第 N 次来」= 同 `routeId` 中 `endedAt` 更早的日记数 + 1；
/// - 明信片由日记派生（`composeDiaryPostcards`）。
DiaryBook buildDiaryBook({
  required List<FocusSession> sessions,
  required List<RoamSession> roamSessions,
  required TrailCatalog catalog,
  required RoamJournalCopy roamCopy,
  RoamCatalog? roamCatalog,
  DiaryPlaceLabel Function(RoamSession session)? roamLabel,
  DiaryFocusTag? Function(String? tagId)? focusTagFor,
}) {
  final DiaryComposer composer = DiaryComposer(catalog: catalog);
  final Map<String, FocusSession> sessionsById = <String, FocusSession>{
    for (final FocusSession session in sessions) session.id: session,
  };

  final Set<String> roamLinkedSessionIds = <String>{
    for (final RoamSession session in roamSessions)
      if (session.sessionId != null && session.sessionId!.isNotEmpty)
        session.sessionId!,
  };
  final List<FocusSession> hikeSessions = sessions
      .where(
        (FocusSession s) =>
            !s.routeId.startsWith('roam:') &&
            !roamLinkedSessionIds.contains(s.id) &&
            s.effectiveSeconds >= kDiaryMinEffectiveSeconds,
      )
      .toList(growable: false);

  // 同路线按 endedAt 正序编号（同刻按 id 稳定排序）。
  final Map<String, List<FocusSession>> byRoute =
      <String, List<FocusSession>>{};
  for (final FocusSession session in hikeSessions) {
    byRoute.putIfAbsent(session.routeId, () => <FocusSession>[]).add(session);
  }
  final Map<String, int> ordinalBySession = <String, int>{};
  for (final List<FocusSession> group in byRoute.values) {
    group.sort((FocusSession a, FocusSession b) {
      final int byEnd = _sessionEnd(a).compareTo(_sessionEnd(b));
      return byEnd != 0 ? byEnd : a.id.compareTo(b.id);
    });
    for (int i = 0; i < group.length; i += 1) {
      ordinalBySession[group[i].id] = i + 1;
    }
  }

  final List<DiaryEntry> entries = <DiaryEntry>[];
  for (final FocusSession session in hikeSessions) {
    final DiaryEntry? entry = composer.composeHike(
      session,
      visitOrdinal: ordinalBySession[session.id] ?? 1,
      focusTag: focusTagFor?.call(session.tagId),
    );
    if (entry != null) entries.add(entry);
  }
  for (final RoamSession session in roamSessions) {
    final RoamPlace? place = roamCatalog?.placeById(session.placeId);
    final DiaryPlaceLabel? label = roamLabel?.call(session);
    final String? linkedSessionId = session.sessionId;
    final FocusSession? linkedSession = linkedSessionId == null
        ? null
        : sessionsById[linkedSessionId];
    final DiaryEntry? entry = composer.composeRoam(
      session,
      copy: roamCopy,
      place: place,
      placeName: label?.name,
      placeRegion: label?.region,
      focusTag: focusTagFor?.call(linkedSession?.tagId),
    );
    if (entry != null) entries.add(entry);
  }

  entries.sort((DiaryEntry a, DiaryEntry b) {
    final int byEnd = b.endedAt.compareTo(a.endedAt);
    return byEnd != 0 ? byEnd : a.id.compareTo(b.id);
  });

  final Map<String, List<DiaryEntry>> byDate = <String, List<DiaryEntry>>{};
  for (final DiaryEntry entry in entries) {
    byDate.putIfAbsent(entry.dateKey, () => <DiaryEntry>[]).add(entry);
  }

  return DiaryBook(
    entries: List<DiaryEntry>.unmodifiable(entries),
    byDate: <String, List<DiaryEntry>>{
      for (final MapEntry<String, List<DiaryEntry>> group in byDate.entries)
        group.key: List<DiaryEntry>.unmodifiable(group.value),
    },
    postcards: composeDiaryPostcards(entries),
  );
}

DateTime _sessionEnd(FocusSession session) {
  final DateTime? parsed = DateTime.tryParse(session.endedAt);
  if (parsed != null) return parsed.toLocal();
  final DateTime? started = DateTime.tryParse(session.startedAt);
  return started?.toLocal() ?? DateTime.fromMillisecondsSinceEpoch(0);
}
