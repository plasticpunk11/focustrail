import '../models/cozy_diary_entry.dart';
import '../models/journal_entry.dart';

/// 日记来源；用于只读合并展示和稳定 Key。
enum CozyDiarySource { cozy, trail }

/// 日记页来源筛选。
enum CozyDiarySourceFilter { all, cozy, trail }

/// CozyRoom 与 FocusTrail 日记的统一只读展示模型。
class CozyDiaryFeedItem {
  const CozyDiaryFeedItem({
    required this.source,
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.createdAt,
    required this.hasValidCreatedAt,
    this.routeId,
    this.weather,
    this.cozyEntry,
    this.journalEntry,
  });

  factory CozyDiaryFeedItem.fromCozy(CozyDiaryEntry entry) => CozyDiaryFeedItem(
    source: CozyDiarySource.cozy,
    id: '${entry.id}',
    title: entry.title,
    content: entry.content,
    mood: entry.mood,
    createdAt: entry.createdAt,
    hasValidCreatedAt: true,
    cozyEntry: entry,
  );

  factory CozyDiaryFeedItem.fromTrail(JournalEntry entry) {
    final DateTime? parsed = DateTime.tryParse(entry.createdAt)?.toLocal();
    return CozyDiaryFeedItem(
      source: CozyDiarySource.trail,
      id: entry.id,
      title: entry.title,
      content: entry.content,
      mood: entry.mood,
      createdAt: parsed ?? DateTime.fromMillisecondsSinceEpoch(0),
      hasValidCreatedAt: parsed != null,
      routeId: entry.routeId,
      weather: entry.weather,
      journalEntry: entry,
    );
  }

  final CozyDiarySource source;
  final String id;
  final String title;
  final String content;
  final String mood;
  final DateTime createdAt;
  final bool hasValidCreatedAt;
  final String? routeId;
  final String? weather;
  final CozyDiaryEntry? cozyEntry;
  final JournalEntry? journalEntry;

  String get key => '${source.name}:$id';
}

/// 合并两类日记并按创建时间倒序；无效日期稳定排在最后。
List<CozyDiaryFeedItem> buildCozyDiaryFeed({
  required List<CozyDiaryEntry> cozyEntries,
  required List<JournalEntry> trailEntries,
}) {
  final List<CozyDiaryFeedItem> items = <CozyDiaryFeedItem>[
    for (final CozyDiaryEntry entry in cozyEntries)
      CozyDiaryFeedItem.fromCozy(entry),
    for (final JournalEntry entry in trailEntries)
      CozyDiaryFeedItem.fromTrail(entry),
  ];
  items.sort((CozyDiaryFeedItem a, CozyDiaryFeedItem b) {
    if (a.hasValidCreatedAt != b.hasValidCreatedAt) {
      return a.hasValidCreatedAt ? -1 : 1;
    }
    final int byDate = b.createdAt.compareTo(a.createdAt);
    if (byDate != 0) return byDate;
    return a.key.compareTo(b.key);
  });
  return List<CozyDiaryFeedItem>.unmodifiable(items);
}

/// 按来源筛选合并后的日记。
List<CozyDiaryFeedItem> filterCozyDiaryFeed({
  required List<CozyDiaryFeedItem> items,
  required CozyDiarySourceFilter source,
}) {
  if (source == CozyDiarySourceFilter.all) return items;
  final CozyDiarySource expected = source == CozyDiarySourceFilter.cozy
      ? CozyDiarySource.cozy
      : CozyDiarySource.trail;
  return items
      .where((CozyDiaryFeedItem item) => item.source == expected)
      .toList();
}

/// 分别统计两类日记，避免把不同数据源混成一个计数。
({int cozy, int trail}) countCozyDiaryFeed(List<CozyDiaryFeedItem> items) => (
  cozy: items
      .where((CozyDiaryFeedItem item) => item.source == CozyDiarySource.cozy)
      .length,
  trail: items
      .where((CozyDiaryFeedItem item) => item.source == CozyDiarySource.trail)
      .length,
);
