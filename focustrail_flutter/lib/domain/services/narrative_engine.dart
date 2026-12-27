import '../models/catalog.dart';
import '../models/dayparts.dart';
import '../models/enums.dart';
import '../models/focus_tag.dart';
import '../models/journal_entry.dart';
import '../models/journal_render_ref.dart';
import '../models/milestone.dart';
import '../models/narrative.dart';
import '../models/pending_moment.dart';
import '../models/route.dart';
import '../models/trail_moment.dart';
import '../models/trip_photo.dart';
import 'journal_composer.dart';

/// 叙事时刻的产出（结算后写入日记/照片）。
class MomentOutputs {
  const MomentOutputs({
    required this.journals,
    required this.photos,
    this.moments = const <TrailMoment>[],
  });

  final List<JournalEntry> journals;
  final List<TripPhoto> photos;

  /// 照片与手记配对后的「拾光」视图，供结算页直接使用。
  final List<TrailMoment> moments;

  bool get isEmpty => moments.isEmpty && journals.isEmpty && photos.isEmpty;
}

/// 时段文案。
class TimeOfDayLabel {
  const TimeOfDayLabel({required this.label, required this.moodAdj});

  final String label;
  final String moodAdj;
}

/// 叙事引擎（Flutter 唯一事实源）：
///
/// - 确定性、无随机、可复现；
/// - 一次「拾光」恒定包含 1 张照片 + 1 段手记；
/// - 首篇门槛 10 分钟，之后每段至少间隔 8 分钟，单次最多 4 段。
class NarrativeEngine {
  const NarrativeEngine({required this.catalog});

  final TrailCatalog catalog;

  /// 首篇拾光的有效专注门槛（秒）。
  static const int firstMomentSeconds = 600;

  /// 两段拾光之间的最小有效专注间隔（秒）。
  static const int momentGapSeconds = 480;

  /// 单次专注最多生成的拾光数量。
  static const int maxMomentsPerSession = 4;

  /// 行进进度检查点，用于把拾光落在真实路段上。
  static const List<double> progressCheckpoints = <double>[
    0.25,
    0.55,
    0.85,
    1.0,
  ];

  /// `<0.25→0`、`<0.55→1`、`<0.85→2`、否则 `3`。
  int segmentIndexForProgress(double walkedMeters, double totalMeters) {
    final double ratio = totalMeters > 0 ? walkedMeters / totalMeters : 0;
    if (ratio < 0.25) return 0;
    if (ratio < 0.55) return 1;
    if (ratio < 0.85) return 2;
    return 3;
  }

  /// 优先叙事段 weatherPool[0]；无叙事时按海拔分档（词池来自内容层）。
  String weatherForRouteElevation(String routeId, double eleM, int segIdx) {
    final List<NarrativeSegment>? list = catalog.narratives[routeId];
    if (list != null && segIdx < list.length) {
      final List<String> pool = list[segIdx].weatherPool;
      if (pool.isNotEmpty) return pool[0];
    }
    return catalog.dayparts.routeWeatherFor(eleM) ?? '';
  }

  /// FocusSessionView 内的第二套海拔天气（与上者档位/文案均不同，均需保留）。
  String weatherForAltitude(double ele) =>
      catalog.dayparts.focusWeatherFor(ele) ?? '';

  /// 时段与情绪词（词池来自内容层，随 catalog 语言而变）。
  TimeOfDayLabel timeOfDayLabel(DateTime now) {
    final DaypartLabel? daypart = catalog.dayparts.labelForHour(now.hour);
    return TimeOfDayLabel(
      label: daypart?.label ?? '',
      moodAdj: daypart?.moodAdj ?? '',
    );
  }

  /// 到达检查点时是否触发一段拾光。
  ///
  /// 触发条件（全部满足）：
  /// 1. 有效专注 >= 600 秒；
  /// 2. 距上一段 >= 480 秒；
  /// 3. 行进进度到达对应检查点，或时间到达兜底点（长路线也能有内容）。
  PendingMoment? pickPendingMomentIfDue({
    required Route route,
    required double effectiveSeconds,
    required double currentWalkedMeters,
    required double currentElevationM,
    required List<PendingMoment> existingMoments,
    required DateTime now,
  }) {
    final int count = existingMoments.length;
    if (count >= maxMomentsPerSession) return null;
    if (effectiveSeconds < firstMomentSeconds) return null;

    if (existingMoments.isNotEmpty) {
      final double lastTrigger = existingMoments.last.triggerEffectiveSeconds;
      // 旧快照缺少记录时（-1）跳过间隔判断，避免恢复后永久不触发。
      if (lastTrigger >= 0 &&
          effectiveSeconds - lastTrigger < momentGapSeconds) {
        return null;
      }
    }

    final double ratio = route.totalMeters > 0
        ? (currentWalkedMeters / route.totalMeters).clamp(0.0, 1.0)
        : 0.0;
    final bool progressReached = ratio >= progressCheckpoints[count];
    final bool timeFallback =
        effectiveSeconds >= firstMomentSeconds + count * momentGapSeconds;
    if (!progressReached && !timeFallback) return null;

    final List<NarrativeSegment> narratives = _segmentsFor(route.id);
    if (narratives.isEmpty) return null;
    final int segIdx = segmentIndexForProgress(
      currentWalkedMeters,
      route.totalMeters,
    );
    final NarrativeSegment seg = segIdx < narratives.length
        ? narratives[segIdx]
        : narratives.first;

    final String weather = seg.weatherPool.isEmpty
        ? weatherForRouteElevation(route.id, currentElevationM, segIdx)
        : seg.weatherPool[count % seg.weatherPool.length];

    Milestone nearest = route.milestones.first;
    double bestDistance = (nearest.km * 1000 - currentWalkedMeters).abs();
    for (final Milestone milestone in route.milestones) {
      final double distance = (milestone.km * 1000 - currentWalkedMeters).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        nearest = milestone;
      }
    }
    final String placeHint = seg.placeLabel.isNotEmpty
        ? seg.placeLabel
        : nearest.name;

    return PendingMoment(
      id: 'moment-${now.millisecondsSinceEpoch}-$count',
      // 拾光恒定成对：照片与手记一起产出；kind 仅为兼容旧快照保留。
      kind: MomentKind.photo,
      triggerMeters: currentWalkedMeters,
      milestoneName: placeHint,
      elevationM: currentElevationM.roundToDouble(),
      weather: weather,
      // 引擎不产出展示文案（D7）：whisper 由 UI 用 ARB 拼（focusMomentWhisper）。
      briefHint: '',
      segmentIndex: segIdx,
      triggeredAtIso: now.toUtc().toIso8601String(),
      momentIndex: count,
      triggerEffectiveSeconds: effectiveSeconds,
    );
  }

  /// 该路线可用的叙事段：有专属叙事用专属，否则走通用拾光模板（D8）。
  List<NarrativeSegment> _segmentsFor(String routeId) {
    final List<NarrativeSegment> own = catalog.narrativesFor(routeId);
    if (own.isNotEmpty) return own;
    return catalog.genericSegments;
  }

  /// 结算时拼装「拾光」：每段同时产出照片与手记。
  ///
  /// 有效专注不足 10 分钟且没有途中记录时返回空；放弃且不足 3 分钟同样返回空。
  MomentOutputs assembleMomentOutputs({
    required Route route,
    required List<PendingMoment> pendingMoments,
    required FocusTag? focusTag,
    required double effectiveSeconds,
    required String sessionId,
    required bool abandoned,
    required DateTime now,
    String? whisper,
  }) {
    if (abandoned && effectiveSeconds < 180) {
      return const MomentOutputs(
        journals: <JournalEntry>[],
        photos: <TripPhoto>[],
      );
    }
    if (effectiveSeconds < firstMomentSeconds && pendingMoments.isEmpty) {
      return const MomentOutputs(
        journals: <JournalEntry>[],
        photos: <TripPhoto>[],
      );
    }

    final List<NarrativeSegment> narratives = _segmentsFor(route.id);
    if (narratives.isEmpty) {
      return const MomentOutputs(
        journals: <JournalEntry>[],
        photos: <TripPhoto>[],
      );
    }
    final NarrativeSegment firstSeg = narratives.first;
    final String nowIso = now.toUtc().toIso8601String();

    final List<PendingMoment> effectiveMoments;
    if (pendingMoments.isNotEmpty) {
      effectiveMoments = pendingMoments;
    } else {
      // 直接结束也有记录：补一段完整的拾光，而不是只补文字。
      effectiveMoments = <PendingMoment>[
        PendingMoment(
          id: 'moment-auto-${now.millisecondsSinceEpoch}',
          kind: MomentKind.photo,
          triggerMeters: 0,
          milestoneName: firstSeg.placeLabel,
          elevationM: route.coordinates.isEmpty
              ? 1000
              : route.coordinates.first.ele,
          weather: firstSeg.weatherPool.isEmpty
              ? weatherForRouteElevation(route.id, 1000, 0)
              : firstSeg.weatherPool.first,
          briefHint: '',
          segmentIndex: 0,
          triggeredAtIso: nowIso,
          momentIndex: 0,
          triggerEffectiveSeconds: effectiveSeconds,
        ),
      ];
    }

    final List<JournalEntry> journals = <JournalEntry>[];
    final List<TripPhoto> photos = <TripPhoto>[];
    final List<TrailMoment> moments = <TrailMoment>[];
    final Set<String> usedTitles = <String>{};
    final Set<String> usedPhotoUrls = <String>{};

    for (int idx = 0; idx < effectiveMoments.length; idx += 1) {
      final PendingMoment moment = effectiveMoments[idx];
      final NarrativeSegment seg = moment.segmentIndex < narratives.length
          ? narratives[moment.segmentIndex]
          : firstSeg;
      final DateTime momentTime = _parseLocalTime(moment.triggeredAtIso, now);
      final TimeOfDayLabel tod = timeOfDayLabel(momentTime);
      final int variant = moment.momentIndex >= 0 ? moment.momentIndex : idx;

      final JournalComposer composer = JournalComposer(catalog: catalog);
      MomentText text = composer.composeMoment(
        route: route,
        segment: seg,
        variantIndex: variant,
        daypartLabel: tod.label,
      );
      if (usedTitles.contains(text.title)) {
        // 兜底标题模板来自内容层（可随覆盖层翻译）。
        text = composer.composeMoment(
          route: route,
          segment: seg,
          variantIndex: variant,
          daypartLabel: tod.label,
          forceFallbackTitle: true,
        );
      }
      usedTitles.add(text.title);
      final bool isGeneric = catalog.narrativesFor(route.id).isEmpty;
      final JournalRenderRef renderRef = composer.refFor(
        routeId: route.id,
        isGeneric: isGeneric,
        segmentIndex: moment.segmentIndex,
        momentIndex: variant,
      );

      final String whisperText = whisper?.trim() ?? '';
      final String content = idx == 0 && whisperText.isNotEmpty
          ? '${text.content}\n\n$whisperText'
          : text.content;
      final JournalEntry journal = JournalEntry(
        id: 'journal-auto-${now.millisecondsSinceEpoch}-$idx',
        routeId: route.id,
        title: text.title,
        content: content,
        mood: tod.moodAdj,
        weather: moment.weather,
        createdAt: moment.triggeredAtIso,
        locationLabel: text.locationLabel,
        elevationM: moment.elevationM,
        sessionId: sessionId,
        isAutoGenerated: true,
        renderRef: renderRef.encode(),
      );

      final String photoUrl = _pickPhotoUrl(
        route: route,
        narratives: narratives,
        segment: seg,
        usedPhotoUrls: usedPhotoUrls,
      );
      usedPhotoUrls.add(photoUrl);

      final MomentText photoText = composer.composeMoment(
        route: route,
        segment: seg,
        variantIndex: variant,
        daypartLabel: tod.label,
        forPhoto: true,
        forceFallbackTitle: true,
      );
      final TripPhoto photo = TripPhoto(
        id: 'photo-auto-${now.millisecondsSinceEpoch}-$idx',
        routeId: route.id,
        imageUrl: photoUrl,
        caption: photoText.caption,
        locationLabel: photoText.locationLabel,
        elevationM: moment.elevationM,
        takenAt: moment.triggeredAtIso,
        sessionId: sessionId,
        isAutoGenerated: true,
        renderRef: renderRef.encode(),
      );

      journals.add(journal);
      photos.add(photo);
      moments.add(
        TrailMoment(
          momentIndex: variant,
          routeId: route.id,
          sessionId: sessionId,
          placeLabel: seg.placeLabel,
          elevationM: moment.elevationM,
          timeLabel: tod.label,
          photo: photo,
          journal: journal,
          isFirst: idx == 0,
        ),
      );
    }

    return MomentOutputs(
      journals: List<JournalEntry>.unmodifiable(journals),
      photos: List<TripPhoto>.unmodifiable(photos),
      moments: List<TrailMoment>.unmodifiable(moments),
    );
  }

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

  DateTime _parseLocalTime(String iso, DateTime fallback) {
    try {
      return DateTime.parse(iso).toLocal();
    } on FormatException {
      return fallback;
    }
  }
}
