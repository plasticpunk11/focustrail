import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/cozy_diary_entry.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/services/cozy_diary_feed.dart';

void main() {
  test('合并日记按创建时间倒序并使用来源前缀避免 ID 碰撞', () {
    final List<CozyDiaryFeedItem> feed = buildCozyDiaryFeed(
      cozyEntries: <CozyDiaryEntry>[
        CozyDiaryEntry(
          id: 1,
          title: '生活',
          content: '生活正文',
          mood: '开心',
          createdAt: DateTime(2026, 11, 28, 8),
          updatedAt: DateTime(2026, 11, 28, 8),
        ),
      ],
      trailEntries: <JournalEntry>[
        JournalEntry(
          id: '1',
          routeId: 'route-1',
          title: '山行',
          content: '山行正文',
          mood: '沉静心流',
          weather: '晴朗微风',
          createdAt: DateTime(2026, 11, 28, 9).toIso8601String(),
        ),
      ],
    );

    expect(feed.map((CozyDiaryFeedItem item) => item.key), <String>[
      'trail:1',
      'cozy:1',
    ]);
    expect(feed.first.source, CozyDiarySource.trail);
    expect(feed.first.routeId, 'route-1');
  });

  test('来源筛选和分别计数正确', () {
    final List<CozyDiaryFeedItem> feed = buildCozyDiaryFeed(
      cozyEntries: <CozyDiaryEntry>[
        CozyDiaryEntry(
          id: 2,
          title: '生活',
          content: '生活正文',
          mood: '平静',
          createdAt: DateTime(2026, 11, 28, 8),
          updatedAt: DateTime(2026, 11, 28, 8),
        ),
      ],
      trailEntries: <JournalEntry>[
        JournalEntry(
          id: 'trail-1',
          routeId: 'route-1',
          title: '山行',
          content: '山行正文',
          mood: '充实舒展',
          weather: '云海初开',
          createdAt: DateTime(2026, 11, 28, 9).toIso8601String(),
        ),
      ],
    );

    expect(countCozyDiaryFeed(feed), (cozy: 1, trail: 1));
    expect(
      filterCozyDiaryFeed(items: feed, source: CozyDiarySourceFilter.cozy),
      hasLength(1),
    );
    expect(
      filterCozyDiaryFeed(items: feed, source: CozyDiarySourceFilter.trail),
      hasLength(1),
    );
    expect(
      filterCozyDiaryFeed(items: feed, source: CozyDiarySourceFilter.all),
      hasLength(2),
    );
  });

  test('无效山行日期稳定排在最后且不抛异常', () {
    final List<CozyDiaryFeedItem> feed = buildCozyDiaryFeed(
      cozyEntries: <CozyDiaryEntry>[],
      trailEntries: <JournalEntry>[
        const JournalEntry(
          id: 'bad-date',
          routeId: 'route-1',
          title: '日期未知',
          content: '正文',
          mood: '平静',
          weather: '晴朗微风',
          createdAt: 'not-a-date',
        ),
        JournalEntry(
          id: 'good-date',
          routeId: 'route-1',
          title: '有效日期',
          content: '正文',
          mood: '平静',
          weather: '晴朗微风',
          createdAt: DateTime(2026, 11, 28, 9).toIso8601String(),
        ),
      ],
    );

    expect(feed.first.id, 'good-date');
    expect(feed.last.id, 'bad-date');
    expect(feed.last.hasValidCreatedAt, isFalse);
  });
}
