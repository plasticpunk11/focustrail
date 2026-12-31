import '../support/date_key.dart';
import '../support/format.dart';
import 'enums.dart';
import 'roam_graph.dart';
import 'route.dart';

/// 日记类型：一次结算会话 = 一篇日记。
enum DiaryKind {
  /// 徒步（`FocusSession`，非 roam）。
  hike,

  /// 漫游（`RoamSession`）。
  roam,
}

/// 日记里的专注事项（由会话的专注标签解析，领域层不依赖 l10n）。
class DiaryFocusTag {
  const DiaryFocusTag({
    required this.id,
    required this.name,
    required this.colorKey,
  });

  final String id;
  final String name;
  final TagColorKey colorKey;

  @override
  bool operator ==(Object other) =>
      other is DiaryFocusTag &&
      other.id == id &&
      other.name == name &&
      other.colorKey == colorKey;

  @override
  int get hashCode => Object.hash(id, name, colorKey);
}

/// 漫游地点的本地化名称与地区（由 UI 边界注入，领域层不依赖 l10n）。
class DiaryPlaceLabel {
  const DiaryPlaceLabel({required this.name, required this.region});

  final String name;
  final String region;
}

/// 徒步日记中的一段「拾光」（读时按 `NarrativeEngine` 规则重建）。
class DiaryMoment {
  const DiaryMoment({
    required this.timeLabel,
    required this.placeLabel,
    required this.title,
    required this.content,
    required this.photoUrl,
    required this.elevationM,
    required this.weather,
    required this.segmentIndex,
  });

  /// 本地时刻标签 `HH:mm`。
  final String timeLabel;
  final String placeLabel;
  final String title;
  final String content;

  /// 该段配图（`NarrativeSegment.photoUrl`，空则回退路线封面）。
  final String photoUrl;
  final double elevationM;
  final String weather;
  final int segmentIndex;
}

/// 漫游日记中的一处「路过」（来自 `RoamSession.encounters`，不截断）。
class DiaryEncounter {
  const DiaryEncounter({
    required this.poiId,
    required this.name,
    required this.category,
    required this.atM,
    required this.line,
  });

  final String poiId;
  final String name;
  final RoamPoiCategory category;
  final double atM;

  /// 该路过的正文句（来自 `RoamJournalDraft.encounterLines`，缺失回退兜底句）。
  final String line;
}

/// 一篇只读日记（由会话 + 目录读时派生，不落库）。
class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.kind,
    required this.sessionId,
    required this.routeId,
    required this.title,
    required this.routeName,
    required this.region,
    required this.coverImage,
    required this.startedAt,
    required this.endedAt,
    required this.dateKey,
    required this.effectiveSeconds,
    required this.durationMinutes,
    required this.distanceM,
    required this.weather,
    this.visitOrdinal,
    this.maxElevationM,
    this.opening,
    this.closing,
    this.moments = const <DiaryMoment>[],
    this.encounters = const <DiaryEncounter>[],
    this.focusTag,
    this.isFactOnly = false,
    this.track = const <LatLngPoint>[],
    this.trackTotalMeters,
  });

  /// 稳定 ID：`diary-<sessionId>` / `diary-<roamSessionId>`。
  final String id;
  final DiaryKind kind;
  final String sessionId;
  final String routeId;
  final String title;

  /// 路线名（徒步）或地点名（漫游）；目录缺失时为 routeId / placeId。
  final String routeName;

  /// 地区（`Route.region` / 漫游地点 region）；缺失为空串。
  final String region;

  /// 封面图资产路径（缺失为空串）。
  final String coverImage;
  final DateTime startedAt;
  final DateTime endedAt;

  /// 归属日（`endedAt` 本地日历日，`YYYY-MM-DD`）。
  final String dateKey;
  final double effectiveSeconds;
  final int durationMinutes;
  final double distanceM;

  /// 页面天气（徒步取首段拾光天气；漫游为空串）。
  final String weather;

  /// 徒步「第 N 次来」（同 routeId 中 `endedAt` 更早的会话数 + 1）；漫游为 null。
  final int? visitOrdinal;

  /// 徒步路线最高海拔（`Route.coordinates` 最大 `ele`）；无坐标为 null。
  final double? maxElevationM;

  /// 漫游开篇 / 收尾（徒步为 null）。
  final String? opening;
  final String? closing;

  /// 徒步拾光（按时间正序；事实页为空）。
  final List<DiaryMoment> moments;

  /// 漫游路过（按里程正序、按 poiId 去重；不截断）。
  final List<DiaryEncounter> encounters;

  /// 专注事项（出发时选的专注标签；缺失为 null）。
  final DiaryFocusTag? focusTag;

  /// 事实页（短会话 / 无叙事段 / 未知路线或地点）：只有事实行，不伪造正文。
  final bool isFactOnly;

  /// 真实轨迹坐标（徒步取路线坐标，漫游取会话路线快照；缺失为空）。
  final List<LatLngPoint> track;

  /// 轨迹总里程（米）：仅徒步路线给出，用于计算行程进度。
  final double? trackTotalMeters;

  /// 图片列表（非空去重）：徒步取各拾光配图，空则回退路线封面；漫游取地点封面。
  List<String> get imageUrls {
    final List<String> urls = <String>[];
    if (kind == DiaryKind.hike) {
      for (final DiaryMoment moment in moments) {
        final String url = moment.photoUrl.trim();
        if (url.isNotEmpty && !urls.contains(url)) urls.add(url);
      }
    }
    if (urls.isEmpty) {
      final String cover = coverImage.trim();
      if (cover.isNotEmpty) urls.add(cover);
    }
    return List<String>.unmodifiable(urls);
  }

  /// 开始时刻 `HH:mm`（本地）。
  String get startHm => '${pad2(startedAt.hour)}:${pad2(startedAt.minute)}';

  /// 结束时刻 `HH:mm`（本地）。
  String get endHm => '${pad2(endedAt.hour)}:${pad2(endedAt.minute)}';

  /// 卡片摘录：漫游取开篇，徒步取首段正文，事实页为空串。
  String get excerpt {
    if (kind == DiaryKind.roam) return opening ?? '';
    if (moments.isNotEmpty) return moments.first.content;
    return '';
  }
}

/// 明信片类型。
enum DiaryPostcardType {
  /// 行程明信片（徒步 1 张；漫游无路过时兜底 1 张）。
  trip,

  /// 路过明信片（漫游每个 `RoamEncounter` 1 张）。
  encounter,
}

/// 一张只读明信片（由日记派生）。
///
/// 文案字段（印章、事实行、`To 未来的自己`）由 UI 用 ARB 占位符从类型化字段
/// 渲染，领域层不拼中文（i18n 边界）。
class DiaryPostcard {
  const DiaryPostcard({
    required this.id,
    required this.type,
    required this.diaryId,
    required this.diaryKind,
    required this.date,
    required this.title,
    required this.routeName,
    required this.region,
    required this.image,
    required this.message,
    required this.startedAt,
    required this.endedAt,
    required this.durationMinutes,
    required this.distanceM,
    this.visitOrdinal,
    this.category,
    this.atM,
    this.track = const <LatLngPoint>[],
    this.trackProgress = 1.0,
  });

  /// 稳定 ID：`postcard-<diaryId>-trip` / `postcard-<diaryId>-enc-<poiId>`。
  final String id;
  final DiaryPostcardType type;
  final String diaryId;
  final DiaryKind diaryKind;

  /// 归属日（本地 `endedAt` 的日期，邮戳日期同源）。
  final DateTime date;
  final String title;
  final String routeName;
  final String region;

  /// 卡片正面图片（缺失为空串）。
  final String image;

  /// 卡片背面正文（徒步取首段正文；漫游取路过句；兜底卡取开篇）。
  final String message;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationMinutes;
  final double distanceM;

  /// 徒步次数（行程卡且 `> 1` 时印章显示「第 N 次来」）。
  final int? visitOrdinal;

  /// 路过类别（仅路过卡）。
  final RoamPoiCategory? category;

  /// 路过的里程位置（仅路过卡）。
  final double? atM;

  /// 真实轨迹坐标（来自日记；缺失为空）。
  final List<LatLngPoint> track;

  /// 轨迹已完成进度（0..1）：行程卡按本次里程 / 路线总里程，
  /// 路过卡按 `atM / 本次总里程`。
  final double trackProgress;

  /// 邮戳日期（与 [date] 同源，单独暴露便于 UI 直接格式化）。
  DateTime get postmarkDate => date;
}

/// 按月的日期分组（时间流视图）。
class DiaryDateGroup {
  const DiaryDateGroup({
    required this.dateKey,
    required this.date,
    required this.entries,
  });

  final String dateKey;
  final DateTime date;
  final List<DiaryEntry> entries;
}

/// 按月的日记分组（时间流视图）。
class DiaryMonthGroup {
  const DiaryMonthGroup({
    required this.year,
    required this.month,
    required this.dates,
  });

  final int year;
  final int month;
  final List<DiaryDateGroup> dates;

  int get entryCount =>
      dates.fold(0, (int sum, DiaryDateGroup d) => sum + d.entries.length);
}

/// 月历格子（7 列，周一为首列；前后补位为 null）。
class DiaryCalendarCell {
  const DiaryCalendarCell({
    required this.day,
    required this.dateKey,
    required this.entries,
  });

  final int day;
  final String dateKey;
  final List<DiaryEntry> entries;

  /// 当天专注分钟合计（月历竖条与无障碍文案共用）。
  int get focusMinutes => entries.fold(
    0,
    (int sum, DiaryEntry entry) => sum + entry.durationMinutes,
  );
}

/// 一个月历月（四态：今天 / 有日记 / 多篇 / 选中由 UI 叠加）。
class DiaryCalendarMonth {
  const DiaryCalendarMonth({
    required this.year,
    required this.month,
    required this.cells,
    required this.entryCount,
  });

  final int year;
  final int month;

  /// 长度恒为 7 的倍数；补位为 null。
  final List<DiaryCalendarCell?> cells;
  final int entryCount;

  bool get isEmpty => entryCount == 0;
}

/// 全部日记与明信片的只读派生结果。
///
/// 预留统计输出（`diaryCount / postcardCount / encounterCount / photoCount`），
/// 供后续成就页独立改版接入（本计划不改成就判据，见执行计划 §10 #1）。
class DiaryBook {
  const DiaryBook({
    required this.entries,
    required this.byDate,
    required this.postcards,
  });

  static const DiaryBook empty = DiaryBook(
    entries: <DiaryEntry>[],
    byDate: <String, List<DiaryEntry>>{},
    postcards: <DiaryPostcard>[],
  );

  /// 全部日记（`endedAt` 倒序）。
  final List<DiaryEntry> entries;

  /// `dateKey → 当天日记（endedAt 倒序）`。
  final Map<String, List<DiaryEntry>> byDate;

  /// 全部明信片（日期倒序，同会话内路过在前）。
  final List<DiaryPostcard> postcards;

  bool get isEmpty => entries.isEmpty && postcards.isEmpty;

  DiaryEntry? entryById(String id) {
    for (final DiaryEntry entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  DiaryPostcard? postcardById(String id) {
    for (final DiaryPostcard postcard in postcards) {
      if (postcard.id == id) return postcard;
    }
    return null;
  }

  int get diaryCount => entries.length;

  int get postcardCount => postcards.length;

  int get tripPostcardCount => postcards
      .where((DiaryPostcard p) => p.type == DiaryPostcardType.trip)
      .length;

  int get encounterPostcardCount => postcards
      .where((DiaryPostcard p) => p.type == DiaryPostcardType.encounter)
      .length;

  /// 漫游路过总数（去重后的 `RoamEncounter` 数）。
  int get encounterCount => entries.fold(
    0,
    (int sum, DiaryEntry e) =>
        sum + (e.kind == DiaryKind.roam ? e.encounters.length : 0),
  );

  /// 全部日记的专注分钟合计。
  int get totalFocusMinutes => entries.fold(
    0,
    (int sum, DiaryEntry entry) => sum + entry.durationMinutes,
  );

  /// 去重后的图片张数（封面 + 拾光配图 + 明信片图片）。
  int get photoCount {
    final Set<String> images = <String>{};
    for (final DiaryEntry entry in entries) {
      if (entry.coverImage.isNotEmpty) images.add(entry.coverImage);
      for (final DiaryMoment moment in entry.moments) {
        if (moment.photoUrl.isNotEmpty) images.add(moment.photoUrl);
      }
    }
    for (final DiaryPostcard postcard in postcards) {
      if (postcard.image.isNotEmpty) images.add(postcard.image);
    }
    return images.length;
  }
}

/// 时间流分组：按 `dateKey` 前缀（`YYYY-MM`）分月，再按日分组。
///
/// 输入需已按 `endedAt` 倒序；保持输入顺序，不重新排序。
List<DiaryMonthGroup> groupDiariesByMonth(List<DiaryEntry> entries) {
  final List<DiaryMonthGroup> months = <DiaryMonthGroup>[];
  for (final DiaryEntry entry in entries) {
    final String key = entry.dateKey;
    final int year = int.tryParse(key.substring(0, 4)) ?? entry.endedAt.year;
    final int month = int.tryParse(key.substring(5, 7)) ?? entry.endedAt.month;
    DiaryMonthGroup? current;
    if (months.isNotEmpty) {
      final DiaryMonthGroup last = months.last;
      if (last.year == year && last.month == month) current = last;
    }
    if (current == null) {
      current = DiaryMonthGroup(
        year: year,
        month: month,
        dates: <DiaryDateGroup>[],
      );
      months.add(current);
    }
    final List<DiaryDateGroup> dates = current.dates;
    if (dates.isNotEmpty && dates.last.dateKey == key) {
      dates.last.entries.add(entry);
    } else {
      dates.add(
        DiaryDateGroup(
          dateKey: key,
          date: entry.endedAt,
          entries: <DiaryEntry>[entry],
        ),
      );
    }
  }
  return months;
}

/// 单月汇总（专注出勤月历顶部：篇数 / 专注分钟 / 里程）。
class DiaryMonthSummary {
  const DiaryMonthSummary({
    required this.year,
    required this.month,
    required this.entryCount,
    required this.focusMinutes,
    required this.distanceM,
  });

  final int year;
  final int month;
  final int entryCount;
  final int focusMinutes;
  final double distanceM;
}

/// 按归属日所在年月汇总日记；无日记时返回全 0。
DiaryMonthSummary summarizeDiaryMonth(
  Iterable<DiaryEntry> entries,
  int year,
  int month,
) {
  int count = 0;
  int minutes = 0;
  double distance = 0;
  for (final DiaryEntry entry in entries) {
    if (entry.endedAt.year != year || entry.endedAt.month != month) continue;
    count += 1;
    minutes += entry.durationMinutes;
    distance += entry.distanceM;
  }
  return DiaryMonthSummary(
    year: year,
    month: month,
    entryCount: count,
    focusMinutes: minutes,
    distanceM: distance,
  );
}

/// 月历索引：周一首列，补位为 null。
DiaryCalendarMonth buildDiaryCalendarMonth({
  required int year,
  required int month,
  required Map<String, List<DiaryEntry>> byDate,
}) {
  final DateTime first = DateTime(year, month, 1);
  final int offset = first.weekday - 1;
  final int daysInMonth = DateTime(year, month + 1, 0).day;
  final List<DiaryCalendarCell?> cells = <DiaryCalendarCell?>[];
  for (int i = 0; i < offset; i += 1) {
    cells.add(null);
  }
  int entryCount = 0;
  for (int day = 1; day <= daysInMonth; day += 1) {
    final String key = dateKey(DateTime(year, month, day));
    final List<DiaryEntry> items = byDate[key] ?? const <DiaryEntry>[];
    entryCount += items.length;
    cells.add(DiaryCalendarCell(day: day, dateKey: key, entries: items));
  }
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return DiaryCalendarMonth(
    year: year,
    month: month,
    cells: List<DiaryCalendarCell?>.unmodifiable(cells),
    entryCount: entryCount,
  );
}
