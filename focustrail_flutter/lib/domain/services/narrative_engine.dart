import '../models/catalog.dart';
import '../models/enums.dart';
import '../models/focus_tag.dart';
import '../models/journal_entry.dart';
import '../models/milestone.dart';
import '../models/narrative.dart';
import '../models/pending_moment.dart';
import '../models/route.dart';
import '../models/trail_moment.dart';
import '../models/trip_photo.dart';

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

  /// 优先叙事段 weatherPool[0]；无叙事时按海拔分档。
  String weatherForRouteElevation(String routeId, double eleM, int segIdx) {
    final List<NarrativeSegment>? list = catalog.narratives[routeId];
    if (list != null && segIdx < list.length) {
      final List<String> pool = list[segIdx].weatherPool;
      if (pool.isNotEmpty) return pool[0];
    }
    if (eleM >= 4500) return '高寒清冽云线';
    if (eleM >= 2500) return '山脊薄雾微风';
    if (eleM >= 900) return '林间爽朗微风';
    return '晴朗谷地微风';
  }

  /// FocusSessionView 内的第二套海拔天气（与上者文案不同，均需保留）。
  String weatherForAltitude(double ele) {
    if (ele >= 4500) return '极地稀薄罡风';
    if (ele >= 3200) return '高寒清冽云线';
    if (ele >= 1800) return '山脊薄雾微风';
    if (ele >= 800) return '苍翠林间微凉';
    return '晴朗谷地微风';
  }

  /// 时段与情绪词。
  TimeOfDayLabel timeOfDayLabel(DateTime now) {
    final int hour = now.hour;
    if (hour >= 5 && hour < 10) {
      return const TimeOfDayLabel(label: '清晨', moodAdj: '清朗从容');
    }
    if (hour >= 10 && hour < 14) {
      return const TimeOfDayLabel(label: '午间', moodAdj: '饱满笃定');
    }
    if (hour >= 14 && hour < 18) {
      return const TimeOfDayLabel(label: '午后', moodAdj: '沉静松弛');
    }
    if (hour >= 18 && hour < 22) {
      return const TimeOfDayLabel(label: '暮色时分', moodAdj: '温和沉浸');
    }
    return const TimeOfDayLabel(label: '深夜灯下', moodAdj: '专注清寂');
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

    final int segIdx = segmentIndexForProgress(
      currentWalkedMeters,
      route.totalMeters,
    );
    final List<NarrativeSegment> narratives = catalog.narrativesFor(route.id);
    final NarrativeSegment seg = segIdx < narratives.length
        ? narratives[segIdx]
        : narratives.first;

    final String weather = seg.weatherPool[count % seg.weatherPool.length];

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
      briefHint: '在$placeHint停了一会儿 · 拍下一张，记了几行（结束后可看）',
      segmentIndex: segIdx,
      triggeredAtIso: now.toUtc().toIso8601String(),
      momentIndex: count,
      triggerEffectiveSeconds: effectiveSeconds,
    );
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

    final List<NarrativeSegment> narratives = catalog.narrativesFor(route.id);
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

      String title =
          seg.journalTitles[variant % seg.journalTitles.length];
      if (usedTitles.contains(title)) {
        title = '${seg.placeLabel} · ${tod.label}手记';
      }
      usedTitles.add(title);

      final String sensory =
          seg.sensoryDetails[variant % seg.sensoryDetails.length];
      final String closing =
          seg.reflectionHooks[variant % seg.reflectionHooks.length];
      final String content = '$sensory\n\n$closing';

      final JournalEntry journal = JournalEntry(
        id: 'journal-auto-${now.millisecondsSinceEpoch}-$idx',
        routeId: route.id,
        title: title,
        content: content,
        mood: tod.moodAdj,
        weather: moment.weather,
        createdAt: moment.triggeredAtIso,
        locationLabel: '${route.name} · ${seg.placeLabel}',
        elevationM: moment.elevationM,
        sessionId: sessionId,
        isAutoGenerated: true,
      );

      final String photoUrl = _pickPhotoUrl(
        narratives: narratives,
        segment: seg,
        usedPhotoUrls: usedPhotoUrls,
      );
      usedPhotoUrls.add(photoUrl);

      final String caption =
          seg.photoCaptions[variant % seg.photoCaptions.length];
      final TripPhoto photo = TripPhoto(
        id: 'photo-auto-${now.millisecondsSinceEpoch}-$idx',
        routeId: route.id,
        imageUrl: photoUrl,
        caption: caption,
        locationLabel: '${route.country} · ${seg.placeLabel}',
        elevationM: moment.elevationM,
        takenAt: moment.triggeredAtIso,
        sessionId: sessionId,
        isAutoGenerated: true,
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
    required List<NarrativeSegment> narratives,
    required NarrativeSegment segment,
    required Set<String> usedPhotoUrls,
  }) {
    if (!usedPhotoUrls.contains(segment.photoUrl)) return segment.photoUrl;
    for (final NarrativeSegment alt in narratives) {
      if (!usedPhotoUrls.contains(alt.photoUrl)) return alt.photoUrl;
    }
    return segment.photoUrl;
  }

  DateTime _parseLocalTime(String iso, DateTime fallback) {
    try {
      return DateTime.parse(iso).toLocal();
    } on FormatException {
      return fallback;
    }
  }
}