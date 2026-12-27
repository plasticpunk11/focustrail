# data — 数据层（drift / repository / seed）

> 可派生的事实（表数量、schema 版本、路线条数）不要写死在文档里：以 `app_database.dart`
> 的 `schemaVersion`、`@DriftDatabase(tables:)` 与 `assets/data/*.json` 为准。

- `database/tables/`：每表一文件；单行表（`app_settings` / `app_state`）由
  `AppDatabase.ensureSingletonRows()` 保证存在（显式 id=1，幂等）。
- `database/app_database.dart`：
  - 迁移全部走 `_addColumnIfMissing` / `_tableExists` 守卫，可重复执行；
  - `v10` 起 `app_state.seeded_at` 是**安装级首启标记**（NULL = 从未铺底）；老库升级会补写该标记，
    避免被当成新安装再次铺底；
  - `v7` 丢弃旧课表前会把 `plan_blocks` / `plan_occurrence_overrides` 整表留档到
    `*_pre_v7_backup`（可人工回捞）；
  - `contentTableNames` 是「可被清空/重建」的**白名单**：权益（`isPro`、`unlocked_routes`）与
    用户设置（`app_settings`）不在其中；新增表默认「不被删除」。
  - `clearAllData()` 只清内容表；调用方（`IoFocusStore.clearAllData`）负责重置用户状态字段并写
    `seeded_at`（显式清空 ≠ 首启）。
- `repositories/`：每个仓库只做 row ↔ domain model 映射与流查询，禁止在 UI 直接访问 drift。
  - 读取路径对枚举使用 `fromWireOrNull` + 明确回落（未知值不让整张列表变 `AsyncError`）；
    严格 `fromWire` 只留给内容资产校验与写入断言。
  - `AppStateRepository` 写路径是**字段级 UPDATE**（意图化 setter），只有 streak 这类
    「读多列→算→写多列」才用事务包住 `update()`。
  - `CatalogRepository` 读取 `assets/data/*.json`，启动期 `validateOrThrow()` fail-fast。
  - `RoamRepository` 只读加载 `assets/data/roam/places.json` 与各 `graphAsset`（`assets/data/roam/graphs/<placeId>.json`），首次加载后内存缓存；`parse` 静态入口供单测直接喂字符串；`RoamCatalog.validateOrThrow()` fail-fast（id 唯一、bbox、锚点、图连通性、POI 吸附 ≤35 m、精选路线 `atM`）。对应 provider：`roamRepositoryProvider` / `roamCatalogProvider`（io/web 同名同类型，Web 不持久化）与派生 `roamPlacesProvider` / `roamPlaceByIdProvider` / `roamGraphProvider`。
  - `RoamSessionRepository`：`roam_sessions`（schema v13）读写，`watchAll` 按 `endedAt` 倒序，`upsert` 幂等；结算事务内由 `SettlementRepository` 写入；对应派生 `roamSessionsProvider`（经 `FocusStore.watchRoamSessions()`，IO 落 drift，Web 内存态）。
  - `AspirationRepository` / `FutureLetterRepository` / `WorldPostcardRepository`：`aspirations` / `future_letters` / `world_postcards`（schema v14）读写，`watchAll` 按 `createdAt` 倒序，`upsert` 幂等；IO 落 drift，Web 走 `WebMemory*Store` 内存态；对应 `aspirationStoreProvider` / `futureLetterStoreProvider` / `worldPostcardStoreProvider` 与派生 `aspirationsProvider` / `futureLettersProvider` / `worldPostcardsProvider`。
- `seed/demo_seeder.dart`：
  - `seed(now:)` 只清内容表、重建演示内容；**不动权益与 `app_settings`**；
  - `seedIfEmpty(now:)` 只在 `seeded_at == null` 时铺底（重播引导不会清空真实数据）；
  - `resetDemoData()` = 「重建演示内容」：保留 Pro / 已购路线 / 用户设置。
  - seed 写库前用 `TrekAggregateRebuilder` 统一口径：session 里程受路线总里程约束，
    trek 聚合列由 sessions 派生（不再手写两套数字）。
- `dailyMinutesByDate` 不建表，由 `TrekProgressEngine.deriveDailyMinutes` 从会话按本地 `endedAt` 派生；
  单次会话分钟数统一走 `TrekProgressEngine.sessionMinutes`（`<1 min` 记 1）。
- 测试：`test/data/`（schema/迁移、目录校验、seed 断言）；SQLite 测试库定位见
  `test/helpers/sqlite_native.dart`。
