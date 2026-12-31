import '../models/diary.dart';

/// 日记 → 明信片（纯函数，只读派生）。
///
/// - 徒步日记 → 1 张「行程」明信片；
/// - 漫游日记 → 每个已触发路过（`RoamEncounter`，按 poiId 去重、不截断）
///   1 张「路过」明信片；无路过时 1 张「行程」明信片兜底；
/// - 排序：`endedAt` 倒序；同会话内路过在前（按 `atM` 正序），行程卡在后。
List<DiaryPostcard> composeDiaryPostcards(List<DiaryEntry> entries) {
  final List<DiaryPostcard> postcards = <DiaryPostcard>[];
  for (final DiaryEntry entry in entries) {
    if (entry.kind == DiaryKind.roam) {
      if (entry.encounters.isEmpty) {
        postcards.add(_tripPostcard(entry));
      } else {
        for (final DiaryEncounter encounter in entry.encounters) {
          postcards.add(
            DiaryPostcard(
              id: 'postcard-${entry.id}-enc-${encounter.poiId}',
              type: DiaryPostcardType.encounter,
              diaryId: entry.id,
              diaryKind: entry.kind,
              date: entry.endedAt,
              title: encounter.name,
              routeName: entry.routeName,
              region: entry.region,
              image: entry.coverImage,
              message: encounter.line,
              startedAt: entry.startedAt,
              endedAt: entry.endedAt,
              durationMinutes: entry.durationMinutes,
              distanceM: entry.distanceM,
              category: encounter.category,
              atM: encounter.atM,
              track: entry.track,
              trackProgress: _encounterProgress(entry.distanceM, encounter.atM),
            ),
          );
        }
      }
    } else {
      postcards.add(_tripPostcard(entry));
    }
  }
  postcards.sort((DiaryPostcard a, DiaryPostcard b) {
    final int byEnd = b.endedAt.compareTo(a.endedAt);
    if (byEnd != 0) return byEnd;
    final int byDiary = a.diaryId.compareTo(b.diaryId);
    if (byDiary != 0) return byDiary;
    final int byType = _typeOrder(a.type).compareTo(_typeOrder(b.type));
    if (byType != 0) return byType;
    final double am = a.atM ?? 0;
    final double bm = b.atM ?? 0;
    if (am != bm) return am.compareTo(bm);
    return a.id.compareTo(b.id);
  });
  return List<DiaryPostcard>.unmodifiable(postcards);
}

DiaryPostcard _tripPostcard(DiaryEntry entry) => DiaryPostcard(
  id: 'postcard-${entry.id}-trip',
  type: DiaryPostcardType.trip,
  diaryId: entry.id,
  diaryKind: entry.kind,
  date: entry.endedAt,
  title: entry.title,
  routeName: entry.routeName,
  region: entry.region,
  image: entry.coverImage,
  message: entry.kind == DiaryKind.roam ? (entry.opening ?? '') : entry.excerpt,
  startedAt: entry.startedAt,
  endedAt: entry.endedAt,
  durationMinutes: entry.durationMinutes,
  distanceM: entry.distanceM,
  visitOrdinal: entry.visitOrdinal,
  track: entry.track,
  trackProgress: _tripProgress(entry),
);

double _tripProgress(DiaryEntry entry) {
  if (entry.kind != DiaryKind.hike) return 1.0;
  final double? total = entry.trackTotalMeters;
  if (total == null || total <= 0 || entry.distanceM <= 0) return 1.0;
  return (entry.distanceM / total).clamp(0.0, 1.0).toDouble();
}

double _encounterProgress(double totalMeters, double atM) {
  if (totalMeters <= 0) return 1.0;
  return (atM / totalMeters).clamp(0.0, 1.0).toDouble();
}

int _typeOrder(DiaryPostcardType type) =>
    type == DiaryPostcardType.encounter ? 0 : 1;
