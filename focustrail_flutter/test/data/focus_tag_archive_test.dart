import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/data/repositories/focus_tag_repository.dart';
import 'package:focustrail_flutter/data/repositories/plan_item_repository.dart';
import 'package:focustrail_flutter/data/repositories/session_repository.dart';
import 'package:focustrail_flutter/data/store/io_focus_store.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';

import '../helpers/catalog_fixture.dart';
import '../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  late AppDatabase db;
  late TrailCatalog catalog;
  late IoFocusStore store;
  late FocusTagRepository tags;
  late PlanItemRepository items;

  setUp(() async {
    db = AppDatabase.memory();
    catalog = loadCatalogFromDisk();
    store = IoFocusStore(db: db, catalog: () async => catalog);
    tags = FocusTagRepository(db);
    items = PlanItemRepository(db);
    await db.ensureSingletonRows();
    await tags.insert(catalog.focusTags[0]);
    await tags.insert(catalog.focusTags[1]);
  });

  tearDown(() => db.close());

  test('被历史引用 → 归档并让条目回退到剩余第一个标签', () async {
    await items.upsert(
      PlanItem(
        id: 'item-1',
        startDate: '2026-12-08',
        startMinute: 600,
        durationMinutes: 30,
        tagId: catalog.focusTags[0].id,
        createdAt: '2026-12-01T00:00:00Z',
      ),
    );
    await SessionRepository(db).insert(
      FocusSession(
        id: 'session-1',
        trekId: 'trek-1',
        routeId: 'route-1',
        startedAt: '2026-12-08T01:00:00Z',
        endedAt: '2026-12-08T01:25:00Z',
        effectiveSeconds: 1500,
        metersEarned: 1500,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        convertRate: ConvertRate.rate100,
        tagId: catalog.focusTags[0].id,
      ),
    );

    await store.deleteFocusTag(catalog.focusTags[0].id);

    final FocusTag archived = (await tags.getAll()).first;
    expect(archived.id, catalog.focusTags[0].id);
    expect(archived.isArchived, isTrue, reason: '历史会话仍需要解析名称与颜色');

    final List<PlanItem> remainingItems = await items.getAll();
    expect(remainingItems.single.tagId, catalog.focusTags[1].id);

    final FocusSession session = (await SessionRepository(db).getAll()).single;
    expect(session.tagId, catalog.focusTags[0].id, reason: '会话历史不被改写');
  });

  test('从未被引用 → 直接硬删除', () async {
    await store.deleteFocusTag(catalog.focusTags[0].id);

    final List<FocusTag> all = await tags.getAll();
    expect(all, hasLength(1));
    expect(all.single.id, catalog.focusTags[1].id);
  });

  test('新建自定义标签自动轮转颜色', () async {
    final FocusTag created = await store.addFocusTag('健身恢复', colorKey: null);
    expect(created.colorKey, isNot(catalog.focusTags[0].colorKey));
    expect(created.colorKey, isNot(catalog.focusTags[1].colorKey));
  });

  test('删除 lastTagId 指向的标签 → 回退到剩余标签', () async {
    final AppStateRepository state = AppStateRepository(db);
    await state.setLastDeparturePrefs(
      catalog.focusTags[0].id,
      TimerMode.countdown,
    );

    await store.deleteFocusTag(catalog.focusTags[0].id);

    final AppStateData data = await state.get();
    expect(data.lastTagId, catalog.focusTags[1].id);
  });
}
