# FocusTrail 架构说明（现行）

> 这是仓库**唯一现行的架构文档**。改模块边界、依赖方向、公共接口或数据契约前先读本文；改完同步更新本文与对应模块 README。
> 最后更新：2026-12-27（基线 `1a341fa` + 漫游 M1/M2）。详细审计数据、问题清单与重构计划见 [architecture-audit-2026-12.md](architecture-audit-2026-12.md)；文档地图见 [README.md](README.md)。
> 配套文档：契约 [contracts/](contracts/README.md)、决策 [decisions/](decisions/README.md)、测试 [testing.md](testing.md)、Agent 规范 [agent-workflow.md](agent-workflow.md)、阶段三批次 [execution-plan-phase3.md](execution-plan-phase3.md)。

## 1. 仓库地图

| 目录 | 角色 | 说明 |
|---|---|---|
| `focustrail_flutter/` | Flutter 移动端，**产品功能真源** | 381 个手写 Dart 文件 / 80,892 行；测试 745 非 Golden + 18 Golden |
| `web/` | Next.js 16 静态导出（Cloudflare Pages），上线网页版 | Flutter v1 前冻结：只跟随数据、保持可构建，不新增功能 |
| `server/route_proxy/` | Cloudflare Worker，ORS/Pelias 路线与地理编码代理 | 已部署但未接线；自定义路线排期前先关开关/下线 |
| `tools/` | 数据导出、样式生成、地球资产烘焙、截图/度量脚本 | 41 个脚本；索引见 `tools/README.md`（待补） |
| `design-demo/` | 静态 HTML 设计原型 | 参考物，不参与构建 |
| `docs/` | 架构、契约、ADR、计划、评审、基线 | 索引见 [README.md](README.md)；契约 [contracts/](contracts/README.md)；ADR [decisions/](decisions/README.md) |

## 2. Flutter 分层与依赖规则

```
lib/
├── main.dart      入口：ProviderContainer + FocusTrailApp（只 import app/，规则 13）
├── app/           组合根：router、app_shell、overlay_host/stage、theme(shad)、bootstrap、启动协调
├── core/          叶子基础设施：theme、widgets、feedback、navigation、clock、l10n 适配
├── domain/        纯 Dart：models + services + support（零 Flutter 依赖）
├── data/          drift(schema v13, 13 表) + repositories + store(io/web) + seed + content + providers
├── shared/        跨 feature 业务共享：map、painting、party、overlay、notifications、l10n 适配
├── features/      11 个功能模块（只允许 ui/ + controller/）
├── dev/           开发/冒烟入口（不打包进生产）
└── l10n/          5 份 ARB（各 1,350 key）+ 生成文件（勿手改）
```

依赖方向（由 `dart run tool/check_layers.dart` 强制）：

| 层 | 允许依赖 | 禁止 |
|---|---|---|
| `domain` | 纯 Dart（仅 `AppLocalePref` 向下依赖 `core`） | Flutter、`dart:ui`、`l10n`、`data`、`features` |
| `core` | `l10n/generated`、纯 Dart | `domain`（规则 11；无豁免）、`app`、`features`、`data` |
| `data` | `domain`、`core` | `app`、`features`、`l10n` |
| `shared` | `core`、`domain`、`shared`、`l10n/generated` | `app`、`data`、`features` |
| `features/<a>` | `core`、`domain`、`shared`、`l10n/generated`、`data/providers.dart` | 其他 `features/<b>`、`app`、`data` 其他文件、`dev` |
| `app` | 全部 | —（组合根） |

- feature 之间**禁止交叉 import**；跨 feature 复用下沉到 `shared/` 或 `core/`。
- feature 只允许 `ui/` 与 `controller/`，禁止 `data/`、`domain/` 子目录。
- 禁止 feature 直接使用 `Scaffold` / `ScaffoldMessenger` / `SnackBar` / `showDialog` / `showModalBottomSheet` / `showShadDialog` / `showShadSheet`；统一走 `OverlayController` + `core/feedback/toast.dart`。
- 非 dev 文件禁止 import `lib/dev/**`。

## 3. 模块清单

### 3.1 features（11 个）

| 模块 | 目录 | 职责 | 入口 | README |
|---|---|---|---|---|
| 旅程 | `features/home/` | 今日条、旅程入口、推荐路线、成就 | `ui/home_view.dart` | ✅ |
| 探索 | `features/explore/` | 3D 地球 + 2D 地图交接、搜索/筛选、路线详情、漫游地点高亮与地点卡（M2） | `ui/explore_view.dart`、`globe/explore_map_shell.dart` | ✅ |
| 日程 | `features/schedule/` | 日/三日/周网格、拖拽、重复系列、提醒、撤销 | `ui/schedule_view.dart`、`controller/schedule_actions.dart` | ✅ |
| 旅记 | `features/journal/` | 日记本（山径手记：路标尺 + 记录卡 + 专注出勤月历弹窗、只读详情与图片预览）、成就贴纸拼贴墙与全屏轮播详情、明信片画廊与翻面 | `ui/journal_page.dart`、`controller/diary_providers.dart` | ✅ |
| 足迹 | `features/archive/` | 足迹回顾：日/周/月/自定义区间、同期对比、趋势/时段/标签/坚持日历、记录 Sheet | `ui/archive_view.dart` | ✅ |
| 专注会话 | `features/focus_session/` | 计时引擎、地图、音频、里程碑、组队、漫游出发配置与会话占位入口（M2） | `ui/focus_session_view.dart`、`controller/focus_session_controller.dart` | ✅ |
| 结算 | `features/settlement/` | 统计、明信片、海报、分享 | `ui/settlement_view.dart` | ✅ |
| 结伴 | `features/party/` | 创建、等待厅、合影结算 | `ui/party_create_sheet.dart`、`ui/party_waiting_view.dart` | ✅ |
| 引导 | `features/onboarding/` | 7 屏手记式引导 | `ui/onboarding_flow.dart` | ✅ |
| 设置 | `features/settings/` | 外观、语言、专注、日程、数据、危险操作 | `ui/settings_view.dart`、`controller/settings_controller.dart` | ✅ |
| 商店 | `features/store/` | 路线解锁、恢复购买 | `ui/store_view.dart`、`controller/store_controller.dart` | ✅ |

### 3.2 共享与基础设施

- `app/`：组合根（router、app_shell、overlay_host/stage、theme、启动协调）；说明见 [lib/app/README.md](../focustrail_flutter/lib/app/README.md)。
- `dev/`：开发/冒烟入口（不打包进生产）；说明见 [lib/dev/README.md](../focustrail_flutter/lib/dev/README.md)。
- `features/`：11 个功能模块的边界与测试映射见 [lib/features/README.md](../focustrail_flutter/lib/features/README.md)；探索页 3D 地球见 [lib/features/explore/globe/README.md](../focustrail_flutter/lib/features/explore/globe/README.md)（Flutter Web debug 预览时用 iframe 嵌入参考地球，见 [ADR-0014](decisions/0014-dev-web-preview-globe-webview.md)）。
- `core/theme/`：`design_tokens.dart`（9 个 legacy token + success/warning/danger，与 web CSS 1:1）、`semantic_tokens.dart`（`AppSemanticTokens` 语义色与 `tokens.textMuted` 等扩展 getter，见 [ADR-0015](decisions/0015-design-tokens-semantic-layer.md)）、`text_styles.dart`（Allo / CJK 字体与七级语义字阶）、`motion_tokens.dart`、`layout.dart`（`AppSpacing` / `AppRadii` / `AppShadows` / `AppBorders`）、`glass_tokens.dart`（`GlassTokens` / `GlassQualityScope`）。
- `core/widgets/`：跨 feature 组件；可交互表面统一走 `AppPressable`；Sheet 统一走 `app_sheet.dart`；图标统一走 `app_icon.dart`（`AppIcon` 作为 Line/Two-tone 参数规范中心，公共组件图标参数为 `Widget`，见 [ADR-0013](decisions/0013-kubai-icons-migration.md)）。
- `core/overlay/`：`app_confirm.dart`（确认框）；覆盖层状态机已迁 `shared/overlay/`（`overlay_controller.dart`、`overlay_motion.dart`、`overlay_presentation.dart`，见 [ADR-0005](decisions/0005-core-domain-layer-migration.md)）。
- `core/services/`：通知权限、屏幕常亮、日程出发预填（通知服务已迁 `shared/notifications/`）。
- `shared/map/`：`TrailMap`（探索/专注/预览/足迹/回放 5 种 mode）+ 6 个 part（layers/camera/labels/markers/overlays/offline）+ `map_pin_card` / `style_registry` / `map_runtime`；探索模式含漫游地点标记（`roamPlace` / `roamCluster`），专注模式含漫游追尾相机（`roamMode` / `roamZoom`）；说明见 [lib/shared/map/README.md](../focustrail_flutter/lib/shared/map/README.md)，参数契约见 [contracts/trail-map.md](contracts/trail-map.md)。
- `shared/painting/`：海拔剖面、奇遇明信片、结算海报、导出。
- `shared/party/`：组队数据源与 `PartyController`。
- `shared/overlay/`：`overlay_controller.dart`（`AppOverlay` 栈，含 `DiaryDetailOverlay` / `PostcardDetailOverlay` / `AchievementDetailOverlay`）、`overlay_motion.dart`（运动语法）、`overlay_presentation.dart`（呈现态 scope）；契约见 [contracts/overlay.md](contracts/overlay.md)。
- `shared/notifications/`：`notification_service*.dart`（IO/Web 条件导出）与 `notification_providers.dart`。
- `shared/l10n/`：`focus_tag_label.dart`（内置标签文案适配）、`roam_place_copy.dart`（漫游地点策展文案按 id 查 ARB，未知回退 JSON 字段）、`roam_encounter_copy.dart`（漫游 encounter 类别 → 短句 ARB）、`roam_journal_copy_l10n.dart`（ARB 漫游手账模板 → 领域 `RoamJournalCopy`，每类 3 句）。
- `data/`：`providers.dart`（唯一入口，re-export `providers_platform.dart` + `derived_providers.dart` + `roam_journal_request.dart`）、`providers_platform.dart`（条件导出 io/web）、`roam_journal_request.dart`（跨 feature 的「查看漫游日记」请求 `roamJournalRequestProvider`）、`database/`（drift）、`repositories/`（含 `roam_repository.dart`：只读加载 `assets/data/roam/places.json` + 紧凑图，缓存 + fail-fast；`roam_session_repository.dart`：`roam_sessions` 读写/幂等 upsert；`journal_repository.dart` 保留供成就数据源）、`store/`、`seed/`、`content/`（覆盖层合并/校验/搜索索引）；契约见 [contracts/providers.md](contracts/providers.md) / [contracts/data-schema.md](contracts/data-schema.md)。
- `domain/`：`models/`（含 `diary.dart`、漫游 `roam_place` / `roam_graph` / `roam_encounter` / `roam_session` / `roam_catalog` / `roam_session_spec` / `roam_journal`；`journal_models.dart` 保留供旧 `JournalStore` 与成就数据源）、`services/`（结算、计时、进度、叙事、统计、成就、日程展开、提醒、日记派生 `diary_composer` / `diary_postcard_composer`，以及漫游 `roam_walk_generator` / `roam_route_resolver` / `roam_encounter_engine` / `roam_session_planner` / `roam_route_extender` / `roam_session_restorer` / `roam_journal_composer` / `roam_journal_copy` 等）、`support/`（`date_key.dart`、`format.dart`、`roam_policy.dart` 纯工具与漫游口径/开关）。

## 4. 依赖图（当前实测）

```mermaid
graph TD
  main[main.dart] --> app[app]
  app --> core[core]
  app --> domain[domain]
  app --> data[data]
  app --> features[features/*]
  features --> core
  features --> domain
  features --> l10n[l10n/generated]
  features --> shared[shared]
  features -->|仅 providers.dart| data
  data --> domain
  data --> core
  shared --> domain
  shared --> core
  shared --> l10n
  domain --> core
  core --> l10n
```

已知债务（详见审计报告 §3.2 / §6；排期见 [execution-plan-phase3.md](execution-plan-phase3.md)）：
- 已收口（B4）：`core→domain = 0`，`domain→core = 1`（`AppLocalePref`）；`tool/core_domain_allowlist.txt` 已删除（见 [ADR-0005](decisions/0005-core-domain-layer-migration.md)）。
- 已收口（B3）：`data/providers.dart ↔ derived_providers.dart` 循环已通过 `providers_platform.dart` 拆分消除；`main.dart` 只 import `app/`（globe POC 入口在 `lib/dev/globe_scene_poc_main.dart`，音频预热移至 `app/bootstrap.dart`）。

## 5. 启动、主链路与数据流

- **启动**：`main.dart` → `ProviderContainer` → `runGuardedApp`（`app/error_boundary.dart` 安装 `FlutterError.onError` / `PlatformDispatcher.onError` 与 Zone 兜底 + `warmUpApp(container)` 非 Web 预热 `ambientAudioProvider`）→ `FocusTrailApp`（`ShadApp.router`，读 `settingsProvider` 决定主题/语言）→ `routerProvider`（`StatefulShellRoute`，5 Tab）→ `AppShell`（`BottomNav` + 常驻 `OverlayHost/OverlayStage`）。
- **主链路**：引导 → `seedIfEmpty` → 首页 → 探索（3D 地球 → 2D `TrailMap` 交接）→ 路线详情 → 出发配置 → 专注会话 → 结算 → 旅记（日记 / 成就 / 明信片）；日程可到点/预填进入出发配置；足迹读取会话与标签做分析。漫游（M2–M4）：探索页 2D 漫游地点高亮 / 搜索面板「漫游地点」分区 → `RoamPlaceSheet` → `RoamDepartureConfigOverlay` → `RoamSessionPlanner` 生成 `RoamSessionSpec` → `RoamSessionOverlay` → 漫游专注页（`FocusSessionView` roam 分支：3D 追尾相机、只画已走轨迹、HUD 已漫游里程、路过 encounter toast、走超路线延伸、5s 快照 + 首页恢复）→ 结束落库 `roam_sessions` → `RoamSettleOverlay` → `RoamSettlementView`（时长/里程/路过列表/手账预览/海报/再漫游/查看日记/返回首页）→ 查看日记写 `roamJournalRequestProvider` 并跳旅记页 → `JournalPage` 消费后切日记分区并打开 `DiaryDetailOverlay(diaryId: 'diary-<roamSession.id>')`；日记与明信片由 `diaryBookProvider` 读时派生（不写库、不改 schema）；归档 `TrekReportView` 通过 `RoamRouteResolver` + `roamSessionsProvider` 解析 `roam:` 报告。
- **漫游统计口径**：`RouteAccess.completedRouteIds`、`HomeView.finishedCount`、`JournalStatsAggregator`（`finishedPerRoute`/`singleRunRouteDone`/`maxRouteRepeat`）、`TrekProgressEngine.completedTreks` 过滤 `roam:`；`walkedKm` / `focusSessions` / 连续天数仍计入漫游。
- **数据流**：UI/controller → `data/providers.dart` → `providers_platform.dart` → `providers_io`（drift + repositories + `IoFocusStore`）或 `providers_web`（内存 store）→ `domain` 纯计算；内容来自 `assets/data/*.json` + `assets/data/l10n/<locale>/` 覆盖层，由 `CatalogRepository` 校验/合并；`web/lib/data/*.json` 由 `web/scripts/sync-data.mjs` 从 Flutter 资产复制。
- **覆盖层**：不注册路由；`OverlayController` 持有 `AppOverlay` sealed 栈（含 `DiaryDetailOverlay` / `PostcardDetailOverlay` / `AchievementDetailOverlay`），`OverlayStage` 管理 entering/active/exiting/covered 四相位；Android 返回键按栈关闭；日记内页翻页通过同类型载荷原位替换。

## 6. 关键契约

| 契约 | 位置 | 规则 |
|---|---|---|
| 数据入口 | `lib/data/providers.dart` | feature 只能 import 此文件；`providers_platform.dart` 条件导出 io/web；新增 provider 先加平台实现再导出；详见 [contracts/providers.md](contracts/providers.md) |
| 覆盖层 | `lib/shared/overlay/overlay_controller.dart` | 新覆盖层加 `AppOverlay` 子类 + `OverlayHost` 分支 + `overlay_motion.dart` 映射；不进路由；详见 [contracts/overlay.md](contracts/overlay.md) |
| 地图 | `lib/shared/map/trail_map.dart` | 统一 `TrailMap`；不直接使用 `maplibre_gl`；样式来自 `assets/mapstyles/`；详见 [contracts/trail-map.md](contracts/trail-map.md) |
| 内容数据 | `assets/data/*.json` + `lib/data/content/content_schema.dart` | 基线为中文；其他语言走 `assets/data/l10n/<locale>/` 覆盖层；结构字段不进覆盖层；`CatalogRepository.validateOrThrow()` fail-fast；详见 [contracts/data-schema.md](contracts/data-schema.md) |
| 漫游数据 | `assets/data/roam/places.json` + `assets/data/roam/graphs/<placeId>.json` | 策展地点 + 紧凑步行图；`RoamRepository` 只读加载并缓存，`RoamCatalog.validateOrThrow()` fail-fast（id 唯一、bbox、锚点、图连通性、POI 吸附 ≤35 m、精选路线 `atM`）；首批巴黎/京都/鼓浪屿；开关 `ROAM_MODE_ENABLED`（默认 true）；详见 [roam-mode-execution-plan.md](roam-mode-execution-plan.md) |
| 文案 | `lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb` | 4 份人工维护；`app_zh_XA.arb` 与 `lib/l10n/generated/**` 由工具生成，勿手改；改完跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`；见 [ADR-0002](decisions/0002-i18n-generated-committed.md) |
| 数据库 | `lib/data/database/app_database.dart` | 当前 schema v13（13 表，9 索引）；升级前自动备份 `focustrail.v{from}.bak`；打开时 `PRAGMA quick_check`；`contentTableNames` 白名单保护权益/设置；新增表默认不被清空；详见 [contracts/data-schema.md](contracts/data-schema.md) |
| 平台适配 | `*_io.dart` / `*_web.dart` / `*_stub.dart` | 条件导出；业务代码不感知平台；Web 预览为内存态、不持久化 |
| 跨端数据 | `assets/data/**` ↔ `web/lib/data/**` | Flutter 为唯一真源；`web/scripts/sync-data.mjs` 复制；详见 [contracts/web-data-sync.md](contracts/web-data-sync.md) |
| route_proxy | `server/route_proxy/src/index.ts` | 4 端点 / 12 错误码；先止损，接线前加固；详见 [contracts/route-proxy-api.md](contracts/route-proxy-api.md) |

## 7. 测试与门禁

在 `focustrail_flutter/` 下：

```bash
node tool/run_gates.mjs --smoke        # 日常快速验证（3 个文件）
node tool/run_gates.mjs --skip-builds  # 提交前全量（测试 + golden，不构建）
node tool/run_gates.mjs                # 发布前全量（含 Web/APK 构建）
dart run tool/check_layers.dart        # 分层边界
dart run tool/fn_scan.dart --max-lines=150 --top=20   # 大函数告警
```

- 测试分层：`test/domain`（纯逻辑）、`test/data`（DB/repository/内容契约）、`test/core`、`test/shared`、`test/features/<name>`（widget/流程）、`test/golden`（视觉基准，Windows 参考环境）；完整分层、测试选择映射、覆盖率基线/ratchet、manual tag、golden 政策与失败产物路径见 [testing.md](testing.md)。
- Golden：CI 跑 5 个 `@Tags('golden')` 文件（20 张基准）；3 个 `JOURNAL_*` 预览/证据测试是手动截图工具（默认空跑，已打 `manual` tag 并由 CI 排除，见 [ADR-0010](decisions/0010-test-layering-manual-tag.md)）；只有确认视觉变更是预期时才 `--update-goldens`；失败产物路径 `test/**/failures/`。
- 非 Windows 环境：用 `FOCUSTRAIL_FLUTTER_SDK` 指定 3.47.9 SDK，直接执行 `flutter analyze` / `flutter test`；`run_gates.mjs` 当前 Windows-only（待跨平台化）。
- CI：`.github/workflows/flutter-ci.yml`（analyze/test、Windows golden、web 构建、Android debug APK、iOS no-codesign）；`web-ci.yml`（数据契约 + sync diff + typecheck + build）、`server-ci.yml`（route_proxy typecheck）、`tools-ci.yml`（脚本语法）已补（B2）。

## 8. 改动指南（先读后改）

| 改动类型 | 先读 | 改完验证 | 改完更新 |
|---|---|---|---|
| 新 feature / 模块边界 | 本文 §2–§3、`tool/check_layers.dart`、[agent-workflow.md](agent-workflow.md) | `check_layers` + `analyze` + 相关测试 | 本文 §3、新 feature README |
| 改 feature UI | 对应 feature README + 本文 §3 + [agent-workflow.md](agent-workflow.md) §3 | 该 feature 测试 + 相关 golden | feature README（如行为变化） |
| 改数据/迁移 | `lib/data/README.md`、`app_database.dart`、[contracts/data-schema.md](contracts/data-schema.md) | `test/data/` + 真机/集成验证（Web 预览不持久化） | `lib/data/README.md`、本文 §6、契约 |
| 改文案 | `AGENTS.md` i18n 流程、`docs/i18n-key-audit.md`、[ADR-0002](decisions/0002-i18n-generated-committed.md) | `i18n.dart` + `gen-l10n` + 相关测试 | ARB 与生成物（同一提交） |
| 改地图/地球 | `lib/features/explore/README.md`、`lib/features/explore/globe/README.md`、`lib/shared/map/README.md`、[contracts/trail-map.md](contracts/trail-map.md) | 地图/地球测试 + golden | 对应 README/契约 |
| 改公共接口/契约 | 本文 §6、[contracts/](contracts/README.md) | 全量非 Golden + Golden | 本文 §6 + 契约 + 调用点 |
| 改测试/门禁 | [testing.md](testing.md)、[agent-workflow.md](agent-workflow.md) §3 | 相关测试 + 全量非 Golden（+ Golden） | `testing.md` / 对应 README |
| 架构决策 | 本文 + 审计报告 + [decisions/](decisions/README.md) | — | 新增 `docs/decisions/NNNN-*.md`（ADR） |

## 9. 已知债务与目标（摘要）

| 项 | 现状 | 目标 | 详见 |
|---|---|---|---|
| core↔domain 循环 | 已收口（B4）：`core→domain = 0`，`domain→core = 1`（`AppLocalePref`） | 保持规则 11 无豁免 | 审计 §6 P1-1；[ADR-0005](decisions/0005-core-domain-layer-migration.md)；B4 |
| data providers 循环 | 已收口（B3）：`providers_platform.dart` 拆出条件导出，`providers.dart` 只 re-export | 保持 feature 只 import `providers.dart` | 审计 §6 P1-2；[ADR-0006](decisions/0006-providers-platform-split.md)；B3 |
| 巨型函数/文件 | 30 个 >500 行；76 个 >100 行函数（26 个 >150 行）；`generateJournalLayoutElements` ~1,140 行 | 按 churn×体量拆热点；先拆 1,140 行函数 | 审计 §6 P1-3 / §25；B8 |
| 测试/CI 覆盖 | 已收口（B2）：web/server/tools CI + `tools/check_web_data.mjs` + 数据同步 | 保持门禁；route_proxy 单测在 B10b | 审计 §6 P0-2 / P1-5 / §18.5；B2 |
| 覆盖率 | domain 88.6% / 手写 75.5% / 整体 63.2%（2026-12-25 实测） | 已落地（B5b）：domain floor 88.0% + diff coverage 告警 | 审计 §5.1 / §25；[ADR-0009](decisions/0009-coverage-strategy.md)；B5b |
| 数据一致性 | 快照保存吞错；`updateSettings` 读改写无事务；`deleteFocusTag` 多步无事务 | 事务化 + 失败可见 | 审计 §19 / §26；B6 |
| 性能热点 | home 3.6s 整页重建；无 Isolate、无性能基准 | 缩小重建范围 + 补基准 | 审计 §20；B7 |
| 文档 | 阶段二已补索引/ADR/契约/模块 README；剩余过期引用与链接检查待收口 | 本文 + `docs/README.md` + 修正过期引用 + 链接检查 | 审计 §6 P0-1；B1 |
| 发布就绪度与合规 | 默认图标、debug 签名、无隐私清单、无崩溃上报；IAP 本地 demo；许可声明仅 2 包；journal 字体无 OFL；Android label 不一致 | 上架前清零 | 审计 §6 P1-9 / §15 / §23；[ADR-0008](decisions/0008-release-readiness-compliance.md)；B9 |

## 10. 文档维护规则

1. **改前先读**：涉及模块边界、依赖方向、公共接口、数据契约的改动，先读本文、对应模块 README 与 [contracts/](contracts/README.md)；并行/共享文件规则见 [agent-workflow.md](agent-workflow.md)。
2. **改后更新**：边界/依赖/契约变化必须同步更新本文；模块行为变化更新对应 feature README；关键决策新增 ADR（`docs/decisions/`）；契约变更先改 `docs/contracts/*.md`。
3. **不写死可派生数字**：表数量、schema 版本、路线条数、测试数量等以代码/命令输出为准，本文只写当前基线并注明日期。
4. **历史文档不删**：计划/评审/执行报告移入 `docs/archive/` 或标注「历史快照」，不覆盖现行文档。
5. **阶段二/三文档与阶段一文档同处 `docs/`**：ADR 在 `docs/decisions/`、契约在 `docs/contracts/`；模块 README 放在对应 `lib/**/README.md`。
