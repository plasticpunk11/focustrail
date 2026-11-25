# data — 数据层（drift / repository / seed）

- `database/tables/`：每表一文件，10 张表（treks / focus_sessions / journal_entries / trip_photos /
  unlocked_encounters / focus_tags / unlocked_routes / souvenirs / app_settings / app_state）。
- `database/app_database.dart`：`schemaVersion = 2`，v1→v2 迁移补 `app_settings.screen_always_on`
  与 `focus_tags.sort_order`；单行表由 `ensureSingletonRows()` 保证存在。
- `repositories/`：每个仓库只做 row ↔ domain model 映射与流查询，禁止在 UI 直接访问 drift。
  - `CatalogRepository` 读取 `assets/data/*.json`，启动期 `validateOrThrow()` fail-fast。
- `seed/demo_seeder.dart`：`createInitialState()` 的 Dart 等价物（相对今天生成日期）；
  `resetDemoData()` 重建 seed 并保持 `hasSeenOnboarding = true`。
- `dailyMinutesByDate` 不建表，由 `TrekProgressEngine.deriveDailyMinutes` 从会话按本地 `endedAt` 派生。
- 测试：`test/data/`（schema/迁移、目录校验、seed 断言）；SQLite 测试库定位见
  `test/helpers/sqlite_native.dart`。