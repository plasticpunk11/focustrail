import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/services/notification_providers.dart';
import 'package:focustrail_flutter/core/services/notification_service_base.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/features/schedule/controller/schedule_controller.dart';

import 'catalog_fixture.dart';

/// 带 demo seed 的应用 Harness（Phase 7 外围界面测试共用）。
class AppHarness {
  AppHarness({
    required this.db,
    required this.catalog,
    required this.container,
    required this.now,
  });

  final AppDatabase db;
  final TrailCatalog catalog;
  final ProviderContainer container;
  final DateTime now;
}

/// 以 390dp 宽、指定时钟注入的 demo 数据启动整个 App。
Future<AppHarness> pumpSeededApp(
  WidgetTester tester, {
  Size size = const Size(390, 1000),
  DateTime? now,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final DateTime clockNow = now ?? DateTime(2026, 11, 22, 10);
  final AppDatabase db = AppDatabase.memory();
  addTearDown(db.close);
  final TrailCatalog catalog = loadCatalogFromDisk();
  await DemoSeeder(
    db: db,
    catalog: catalog,
  ).seed(now: clockNow, hasSeenOnboarding: true);

  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      databaseProvider.overrideWithValue(db),
      catalogProvider.overrideWith((ref) async => catalog),
      clockProvider.overrideWithValue(() => clockNow),
      // 测试环境不接真实系统通知插件。
      notificationServiceProvider.overrideWithValue(
        const NoopNotificationService(),
      ),
      // 课表时刻线自动刷新的常驻定时器在测试中禁用，避免 pumpAndSettle 卡住。
      scheduleTickProvider.overrideWith(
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

  return AppHarness(
    db: db,
    catalog: catalog,
    container: container,
    now: clockNow,
  );
}
