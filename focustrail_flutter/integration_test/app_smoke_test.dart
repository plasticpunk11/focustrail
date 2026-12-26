import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/repositories/settings_repository.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/features/archive/controller/archive_mock_controller.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/features/home/ui/home_view.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:focustrail_flutter/features/schedule/controller/schedule_view_controller.dart';
import 'package:focustrail_flutter/shared/notifications/notification_providers.dart';
import 'package:focustrail_flutter/shared/notifications/notification_service_base.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import '../test/helpers/catalog_fixture.dart';
import '../test/helpers/sqlite_native.dart';

Future<void> _settle(WidgetTester tester, [int frames = 30]) async {
  for (int i = 0; i < frames; i += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  int maxFrames = 400,
}) async {
  for (int i = 0; i < maxFrames; i += 1) {
    if (done()) return;
    await tester.pump(const Duration(milliseconds: 50));
  }
  if (!done()) {
    final List<String> texts = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .where((t) => t.isNotEmpty)
        .take(30)
        .toList();
    fail('integration smoke 等待条件超时，可见文本：$texts');
  }
}

Future<Directory> _smokeDirectory() async {
  try {
    if (Platform.isAndroid || Platform.isIOS) {
      final Directory docs = await getApplicationDocumentsDirectory();
      return await Directory(
        '${docs.path}/integration_smoke',
      ).create(recursive: true);
    }
  } catch (_) {
    // flutter_tester 或未注册 path_provider 插件的环境回退系统临时目录。
  }
  return Directory(
    '${Directory.systemTemp.path}/focustrail_smoke_${DateTime.now().microsecondsSinceEpoch}',
  ).create(recursive: true);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('首启 seed → 探索 → 专注 → 结算 → 保存旅记 → 重启恢复', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final Directory smokeDir = await _smokeDirectory();
    AppDatabase? activeDb;
    addTearDown(() async {
      try {
        await activeDb?.close();
      } catch (_) {
        // 测试主体已完成关闭时忽略重复关闭。
      }
      try {
        if (await smokeDir.exists()) {
          await smokeDir.delete(recursive: true);
        }
      } on FileSystemException {
        // Windows 下后台 sqlite 句柄释放可能滞后，临时目录交由系统清理。
      }
    });
    final File dbFile = File('${smokeDir.path}/focustrail.sqlite');
    final TrailCatalog catalog = loadCatalogFromDisk();
    DateTime now = DateTime(2026, 11, 21, 10);

    AppDatabase openDb() {
      final AppDatabase database = AppDatabase(
        NativeDatabase.createInBackground(dbFile),
      );
      activeDb = database;
      return database;
    }

    ProviderContainer buildContainer(AppDatabase db) => ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
        notificationServiceProvider.overrideWithValue(
          const NoopNotificationService(),
        ),
        scheduleNowProvider.overrideWith(
          (ref) => const Stream<DateTime>.empty(),
        ),
        archiveDevToolsEnabledProvider.overrideWithValue(false),
      ],
    );

    // 1. 首启铺底：基于真实文件 SQLite，seedIfEmpty 幂等。
    AppDatabase db = openDb();
    final SeedSummary? seeded = await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seedIfEmpty(now: now, hasSeenOnboarding: true);
    expect(seeded, isNotNull);
    final SettingsRepository settingsRepo = SettingsRepository(db);
    final settings = await settingsRepo.get();
    await settingsRepo.save(settings.copyWith(locale: AppLocalePref.zh));
    expect(
      await DemoSeeder(
        db: db,
        catalog: catalog,
      ).seedIfEmpty(now: now, hasSeenOnboarding: true),
      isNull,
      reason: '已有 seededAt 时不得重复铺底',
    );

    ProviderContainer container = buildContainer(db);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(
      tester,
      () =>
          container.read(appStateProvider).valueOrNull != null &&
          find.byType(HomeView).evaluate().isNotEmpty,
    );
    await _settle(tester);

    // 2. 探索选路线 → 路线详情 → 出发配置。
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
    await _pumpUntil(
      tester,
      () =>
          find.byKey(const Key('explore-search-capsule')).evaluate().isNotEmpty,
    );
    await _settle(tester);
    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('explore-search')), '武功山');
    await _settle(tester);
    await tester.tap(find.byKey(const Key('route-row-wugongshan-classic')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('route-bubble-wugongshan-classic')));
    await _pumpUntil(
      tester,
      () => find.byKey(const Key('route-detail-start')).evaluate().isNotEmpty,
    );
    await _settle(tester);
    await tester.tap(find.byKey(const Key('route-detail-start')));
    await _pumpUntil(
      tester,
      () => find.byKey(const Key('departure-close')).evaluate().isNotEmpty,
    );
    await _settle(tester);

    // 3. 60× 正计时短时长专注 → 扎营结算。
    await tester.tap(find.text('正计时'));
    await tester.pump();
    await tester.tap(find.text('下一步'));
    await _settle(tester);
    await tester.tap(find.text('开发者选项'));
    await _settle(tester);
    await tester.tap(find.text('60×'));
    await tester.tap(find.text('出发'));
    await tester.pump();
    for (int i = 0; i < 3; i += 1) {
      await tester.pump(const Duration(milliseconds: 700));
    }
    await _pumpUntil(
      tester,
      () => find.byType(FocusSessionView).evaluate().isNotEmpty,
    );
    for (int i = 0; i < 4; i += 1) {
      now = now.add(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
    }
    await tester.tap(find.text('结束专注'));
    await tester.pump();
    await tester.tap(find.text('确认扎营'));
    await _pumpUntil(tester, () => find.text('本次行进').evaluate().isNotEmpty);
    await _settle(tester);

    final List<FocusSessionRow> beforeRestartSessions = await db
        .select(db.focusSessions)
        .get();
    final FocusSessionRow liveSession = beforeRestartSessions.firstWhere(
      (FocusSessionRow s) =>
          s.id.startsWith('sess-') && !s.id.startsWith('sess-demo-'),
    );
    expect(liveSession.effectiveSeconds, 60);
    expect(liveSession.routeId, 'wugongshan-classic');

    // 4. 用本次行进路线生成手账并在工作室 UI 点击「保存」。
    final route = catalog.routes.firstWhere(
      (r) => r.id == 'wugongshan-classic',
    );
    final JournalStudioController studio = container.read(
      journalStudioControllerProvider.notifier,
    );
    await studio.startWithRoute(route, seed: 7);
    final BuildContext hostContext = tester.element(find.text('本次行进'));
    unawaited(JournalStudioPage.open(hostContext));
    await _pumpUntil(
      tester,
      () => find.byType(JournalStudioPage).evaluate().isNotEmpty,
    );
    await _settle(tester);
    await tester.tap(find.text('保存').last);
    await _pumpUntil(
      tester,
      () => find.byType(JournalStudioPage).evaluate().isEmpty,
    );
    final List<JournalPageRow> pagesBeforeRestart = await db
        .select(db.journalPages)
        .get();
    expect(pagesBeforeRestart, isNotEmpty);
    final String savedPageId = pagesBeforeRestart.first.id;
    final String savedPageTitle = pagesBeforeRestart.first.tripTitle;

    // 关闭结算层，验证重启前手账列表可见。
    container.read(overlayControllerProvider.notifier).closeAll();
    await _settle(tester);

    // 5. 完整销毁 widget 树、ProviderContainer 与数据库连接，再从同一文件重启。
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await db.close();
    await tester.pump(const Duration(milliseconds: 50));

    db = openDb();
    container = buildContainer(db);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(
      tester,
      () =>
          container.read(appStateProvider).valueOrNull != null &&
          find.byType(HomeView).evaluate().isNotEmpty,
    );
    await _settle(tester);

    final List<FocusSessionRow> afterRestartSessions = await db
        .select(db.focusSessions)
        .get();
    expect(
      afterRestartSessions.any(
        (FocusSessionRow s) =>
            s.id == liveSession.id && s.effectiveSeconds == 60,
      ),
      isTrue,
      reason: '重启后专注会话必须仍在文件数据库中',
    );
    final List<JournalPageRow> pagesAfterRestart = await db
        .select(db.journalPages)
        .get();
    expect(
      pagesAfterRestart.any((JournalPageRow p) => p.id == savedPageId),
      isTrue,
      reason: '重启后旅记页面必须仍在文件数据库中',
    );

    // 6. 切到旅记 Tab，确认持久化页面在 UI 中恢复显示。
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-journal')));
    await _settle(tester);
    expect(find.text(savedPageTitle), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await db.close();
    await tester.pump(const Duration(milliseconds: 20));
  });
}
