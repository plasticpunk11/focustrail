import '../models/catalog.dart';
import '../models/dayparts.dart';
import '../models/journal_entry.dart';
import '../models/journal_render_ref.dart';
import '../models/narrative.dart';
import '../models/route.dart';
import '../models/trip_photo.dart';
import 'roam_journal_composer.dart';
import 'roam_journal_copy.dart';

/// 一段拾光的文本（写入与重建共用同一套拼装规则，D5）。
class MomentText {
  const MomentText({
    required this.title,
    required this.content,
    required this.caption,
    required this.locationLabel,
  });

  final String title;
  final String content;
  final String caption;
  final String locationLabel;
}

/// 按当前语言重算的拾光文本（P4-3 第二级渲染）。
class RebuiltMomentText {
  const RebuiltMomentText({
    required this.title,
    required this.content,
    required this.caption,
    required this.locationLabel,
  });

  final String title;
  final String content;
  final String caption;
  final String locationLabel;
}

/// 拾光单一 composer（D5）。
///
/// 「结算写入」与「切语言重建」共用本类的拼装规则与词池来源（catalog），
/// 避免两套实现漂移。文本随 catalog 语言而变；`contentVersion` 写入
/// renderRef 供三级渲染判定。
class JournalComposer {
  const JournalComposer({required this.catalog});

  final TrailCatalog catalog;

  /// 结算写入时构造 renderRef（kind/seg/moment/contentVersion）。
  JournalRenderRef refFor({
    required String routeId,
    required bool isGeneric,
    required int segmentIndex,
    required int momentIndex,
  }) => JournalRenderRef(
    kind: isGeneric ? 'generic' : 'narrative',
    routeId: routeId,
    seg: segmentIndex,
    moment: momentIndex,
    contentVersion: catalog.contentVersion,
  );

  /// 从一段叙事素材拼手记正文（sensory + reflection hook）。
  String composeContent(NarrativeSegment segment, int variantIndex) {
    final String sensory = segment.sensoryDetails.isEmpty
        ? ''
        : segment.sensoryDetails[variantIndex % segment.sensoryDetails.length];
    final String closing = segment.reflectionHooks.isEmpty
        ? ''
        : segment.reflectionHooks[variantIndex %
              segment.reflectionHooks.length];
    return '$sensory\n\n$closing';
  }

  /// 标题：优先叙事段自带标题，为空或与本次已用标题重复时走内容层兜底模板。
  ///
  /// `forceFallback` 仅用于写入时去重；重建时不传（重复标题属于极小概率，
  /// 重建取规范化标题），该差异不影响正文。
  String composeTitle(
    NarrativeSegment segment,
    int variantIndex,
    String daypartLabel, {
    bool forceFallback = false,
  }) {
    if (!forceFallback && segment.journalTitles.isNotEmpty) {
      return segment.journalTitles[variantIndex % segment.journalTitles.length];
    }
    return catalog.dayparts.fallbackJournalTitle(
      segment.placeLabel,
      daypartLabel,
    );
  }

  String composeCaption(NarrativeSegment segment, int variantIndex) =>
      segment.photoCaptions.isEmpty
      ? ''
      : segment.photoCaptions[variantIndex % segment.photoCaptions.length];

  /// 位置标签：手记用路线名，照片用国家名（沿用既有视觉）。
  String composeLocationLabel(
    Route route,
    NarrativeSegment segment, {
    bool forPhoto = false,
  }) {
    final String prefix = forPhoto ? route.country : route.name;
    return '$prefix · ${segment.placeLabel}';
  }

  /// 写入与重建共用的整段拼装。
  MomentText composeMoment({
    required Route route,
    required NarrativeSegment segment,
    required int variantIndex,
    required String daypartLabel,
    bool forPhoto = false,
    bool forceFallbackTitle = false,
  }) => MomentText(
    title: composeTitle(
      segment,
      variantIndex,
      daypartLabel,
      forceFallback: forceFallbackTitle,
    ),
    content: composeContent(segment, variantIndex),
    caption: composeCaption(segment, variantIndex),
    locationLabel: composeLocationLabel(route, segment, forPhoto: forPhoto),
  );

  /// 按当前目录重建一段拾光的文本（P4-3）。
  ///
  /// `contentVersion` 与当前目录不一致 / 路线或段缺失 → 返回 null
  ///（调用方回退快照文本）。天气/心情等元数据不重建（保留当时值）。
  RebuiltMomentText? rebuildText(
    JournalRenderRef ref, {
    required String triggeredAtIso,
    bool forPhoto = false,
    RoamJournalCopy? roamCopy,
  }) {
    if (ref.kind == 'roam') {
      return _rebuildRoamText(ref, forPhoto: forPhoto, roamCopy: roamCopy);
    }
    if (ref.contentVersion != catalog.contentVersion) return null;
    final Route? route = catalog.routeById(ref.routeId);
    if (route == null) return null;
    final List<NarrativeSegment> segments = ref.kind == 'generic'
        ? catalog.genericSegments
        : catalog.narrativesFor(ref.routeId);
    if (segments.isEmpty) return null;
    final NarrativeSegment segment = ref.seg < segments.length
        ? segments[ref.seg]
        : segments.first;

    final DateTime? time = DateTime.tryParse(triggeredAtIso)?.toLocal();
    final DaypartLabel? daypart = time == null
        ? null
        : catalog.dayparts.labelForHour(time.hour);
    final String daypartLabel = daypart?.label ?? '';

    final MomentText text = composeMoment(
      route: route,
      segment: segment,
      variantIndex: ref.moment,
      daypartLabel: daypartLabel,
      forPhoto: forPhoto,
    );
    return RebuiltMomentText(
      title: text.title,
      content: text.content,
      caption: text.caption,
      locationLabel: text.locationLabel,
    );
  }

  RebuiltMomentText? _rebuildRoamText(
    JournalRenderRef ref, {
    required bool forPhoto,
    required RoamJournalCopy? roamCopy,
  }) {
    final snapshot = ref.roam;
    if (snapshot == null || roamCopy == null) return null;
    final RoamJournalDraft draft = const RoamJournalComposer()
        .composeFromSnapshot(snapshot: snapshot, copy: roamCopy);
    return RebuiltMomentText(
      title: draft.title,
      content: draft.fullText,
      caption: draft.encounterLines.isNotEmpty
          ? draft.encounterLines.first
          : draft.opening,
      locationLabel: forPhoto
          ? snapshot.placeName
          : '${snapshot.placeName} · ${snapshot.placeRegion}',
    );
  }

  /// 读取层：自动生成且版本一致的手记按当前语言重建，其余原样返回。
  JournalEntry localizeEntry(JournalEntry entry, {RoamJournalCopy? roamCopy}) {
    final String? raw = entry.renderRef;
    if (raw == null || raw.isEmpty) return entry;
    final JournalRenderRef? ref = JournalRenderRef.decode(raw);
    if (ref == null) return entry;
    final RebuiltMomentText? text = rebuildText(
      ref,
      triggeredAtIso: entry.createdAt,
      roamCopy: roamCopy,
    );
    if (text == null) return entry;
    return entry.copyWith(
      title: text.title,
      content: text.content,
      locationLabel: text.locationLabel,
    );
  }

  /// 读取层：照片说明与位置标签同理（P4-3）。
  TripPhoto localizePhoto(TripPhoto photo, {RoamJournalCopy? roamCopy}) {
    final String? raw = photo.renderRef;
    if (raw == null || raw.isEmpty) return photo;
    final JournalRenderRef? ref = JournalRenderRef.decode(raw);
    if (ref == null) return photo;
    final RebuiltMomentText? text = rebuildText(
      ref,
      triggeredAtIso: photo.takenAt,
      forPhoto: true,
      roamCopy: roamCopy,
    );
    if (text == null) return photo;
    if (ref.kind == 'roam') {
      return photo.copyWith(
        caption: text.caption,
        locationLabel: text.locationLabel,
      );
    }
    final Route? route = catalog.routeById(ref.routeId);
    if (route == null) return photo;
    return photo.copyWith(
      caption: text.caption,
      locationLabel: text.locationLabel,
    );
  }
}
