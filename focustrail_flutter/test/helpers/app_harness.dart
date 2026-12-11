import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/services/notification_providers.dart';
import 'package:focustrail_flutter/core/services/notification_service_base.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/repositories/settings_repository.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/schedule/controller/schedule_view_controller.dart';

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
///
/// [locale] 写入设置表（`system` 时走系统解析），用于多语言 golden 与
/// 各 feature 的本地化断言，无需改动生产代码。
Future<AppHarness> pumpSeededApp(
  WidgetTester tester, {
  Size size = const Size(390, 1000),
  DateTime? now,
  AppLocalePref locale = AppLocalePref.system,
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
  if (locale != AppLocalePref.system) {
    // 只覆盖语言，保留 seed 写入的其余设置（主题等）。
    final SettingsRepository settingsRepository = SettingsRepository(db);
    final UserSettings seeded = await settingsRepository.get();
    await settingsRepository.save(seeded.copyWith(locale: locale));
  }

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

  return AppHarness(
    db: db,
    catalog: catalog,
    container: container,
    now: clockNow,
  );
}
