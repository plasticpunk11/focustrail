import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/core/services/notification_providers.dart';
import 'package:focustrail_flutter/core/services/notification_service_base.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/repositories/settings_repository.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/party.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/features/party/ui/party_settle_view.dart';
import 'package:focustrail_flutter/features/schedule/controller/schedule_view_controller.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:focustrail_flutter/shared/party/party_controller.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待条件超时');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('组队全链路：建房 → 出发 → 结伴专注（队伍条/队友上图）→ 结束 → 结伴合影', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    DateTime now = DateTime(2026, 12, 3, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);
    // 断言走 zh 文案：覆盖 seed 写入的语言偏好（与 app_harness 同法）。
    final SettingsRepository settingsRepository = SettingsRepository(db);
    await settingsRepository.save(
      (await settingsRepository.get()).copyWith(locale: AppLocalePref.zh),
    );

    final ProviderContainer container = ProviderContainer(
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
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 创建房间 → 等待厅。
    container
        .read(overlayControllerProvider.notifier)
        .open(const PartyCreateOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('party-create-submit')));
    await tester.pumpAndSettle();
    expect(find.text('WUGONG'), findsOneWidget);

    // 一起出发 → 3-2-1 → 进入结伴专注。
    await tester.tap(find.byKey(const Key('party-waiting-start')));
    await tester.pump();
    for (int i = 0; i < 3; i += 1) {
      await tester.pump(const Duration(milliseconds: 750));
    }
    await _pumpUntil(
      tester,
      () => find.byType(FocusSessionView).evaluate().isNotEmpty,
    );

    // 结伴专注页：队伍条可见、队友头像已交给地图。
    expect(find.byType(FocusSessionView), findsOneWidget);
    expect(find.textContaining('人在线'), findsOneWidget);
    final PartyState running = container.read(partyControllerProvider)!;
    expect(running.room.status, PartyStatus.running);
    final TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.mode, TrailMapMode.focus);
    expect(map.teammates.length, running.members.length);

    // 推进本场时间，让本机里程增长（队伍条随之更新）。
    for (int i = 0; i < 4; i += 1) {
      now = now.add(const Duration(seconds: 10));
      await tester.pump(const Duration(milliseconds: 250));
    }

    // 结束专注 → 确认。
    await tester.tap(find.byKey(const Key('focus-end')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('focus-settle-confirm')));

    // 进入结伴合影（多人结算）。
    await _pumpUntil(
      tester,
      () => find.text('生成结伴合影').evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();

    expect(find.byType(PartySettleView), findsOneWidget);
    expect(find.text('生成结伴合影'), findsOneWidget);
    expect(find.textContaining('队伍总里程'), findsOneWidget);
    expect(
      container.read(partyControllerProvider)!.room.status,
      PartyStatus.finished,
    );

    container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}