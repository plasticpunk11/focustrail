# FocusTrail 架构审计报告（阶段一 · 2026-12-25 · v1.2 完整版）

> 审计对象：`<owner>/focustrail` @ `1a341fa`（工作树干净；本次审计只读，未改业务代码/测试/CI/数据）
> 审计范围：`focustrail_flutter/`（产品真源）、`web/`（Next.js 上线网页版，冻结中）、`server/route_proxy/`、`tools/`、`docs/`、`design-demo/`、CI、依赖与许可、配置/env、数据模型、API/契约、并发/一致性、性能/缓存、日志/监控、部署/回滚、安全/隐私/权限/IAP、各 feature 业务流程、量化指标
> 审计方式：静态 import 图（脚本解析 381 个手写 Dart 文件）、文件/函数规模统计、churn 统计、重复率启发式、`check_layers`、`fn_scan`、真实执行测试 / analyze / format / golden / `flutter test --coverage`、文档与 CI 核对、依赖与平台配置逐项核对
> 环境：Windows，Flutter 3.47.9 / Dart 3.13.7，全新 worktree（冷编译）
> 结论先行：**骨架健康，不需要推倒重来。** 11 月评审指出的反向依赖已清零（features→app 102→0、core→app 17→0、shared→app 4→0），feature 零交叉、domain 零 Flutter 依赖、数据层单一入口都成立；763 个测试全绿、analyze 0 issue、format 干净。当前主要矛盾从「层边界失守」转为五件事：① 新增长出来的巨型文件/巨型函数（journal / schedule / globe / party）；② `core ↔ domain` 与 `data` 内部的两个循环依赖；③ 测试与 CI 只覆盖 Flutter，web / server / tools 与跨端数据契约无门禁；④ 文档与 AI Agent 导航面过期、分散、缺索引；⑤ 发布就绪度与合规缺口（默认 Flutter 图标、debug 签名、无崩溃上报、IAP 为本地 demo、第三方许可声明不全、无生产回滚 runbook）。v1.2 已补齐 11 个领域（见 §0.4 与 §15–§27）。

---

## 〇、v1.0 → v1.1 复核修订（2026-12-25）

> 复核方法：逐条回查源码/CI/文档，按「churn × 体量」「第一性原理（收益/风险/成本）」重排建议；不保留沉没成本。

### 0.1 修正（原报告不准确或非最优）

| # | 原判断 | 复核结果 | 修订 |
|---|---|---|---|
| 1 | 把 `journal_models.dart`（1,917 行）列为待拆巨型文件 | 它是 40+ 个模型类的集合，天然聚合；DX 计划已结论「不拆」 | **不拆**；只拆 `journal_layout_engine.dart` 的 1,140 行函数与 1,491 行 `JournalExtractedContentBag` |
| 2 | 拆分顺序按「体量/常改」主观排序，把 journal/schedule/globe 放最前 | 实测 churn（2026-11-01 起）：`trail_map` 13、`trail_layers` 9、`focus_session_controller` 8、`bottom_nav` 8、`departure_config_sheet` 7、`explore_view` 7、`party_settle_view` 6、`store_view` 5、`party_waiting_view` 5、`trail_map_overlays` 4；journal/schedule/globe 新文件 churn 仅 1–3 | 改为 **churn × 体量** 排序：先 map 簇 / focus / explore / party / store / bottom_nav；`journal_layout_engine` 的 1,140 行函数因「单函数复杂度」单列 P1；schedule/journal UI/globe 降为 P2，按后续 churn 观察 |
| 3 | `web/lib/data` 的 `achievements.json`、`encounters.json`、`planet-tiles.json` 都建议删除/归档 | `planet-tiles.json` 仍被 `web/lib/map-style.ts` 与 `gen-assets.mjs` / `gen-explore-prototype.mjs` 引用；只有 `achievements.json`、`encounters.json` 无代码引用 | 只清理后两个；`planet-tiles.json` 保留并纳入同步契约 |
| 4 | 「无契约测试」 | Flutter 侧已有 `test/data/catalog_test.dart`（4 locale 全量加载 + `validateOrThrow`）与 `content_overlay_test.dart`（覆盖层合并） | 改为：**Flutter 内容契约已有**；缺的是 Flutter↔web 数据同步契约、route_proxy API 契约、跨端字段一致性 |
| 5 | 「feature 测试多为整 App 流程」 | 49 个 feature 测试文件中 14 个用 `pumpSeededApp`，25 个用局部 `pumpWidget`；整 App 流程测试是主要耗时来源，但不是多数 | 改为：14/49 起整 App；问题是缺「模块级单测 ↔ 整 App 流程」中间层与耗时分布数据 |
| 6 | `core ↔ domain` 修复建议含「overlay 载荷纯值化」大改 | 从第一性原理看，最小且无行为变更的修法是**按层搬迁**：`overlay_controller` + `overlay_motion` → `shared/overlay/`；`notification_service*` + `notification_providers` → `shared/notifications/`；`focus_tag_label` → `shared/l10n/`；`date_key`/`format` → `domain/support/`；`AppLocalePref` → `core/l10n/app_locale_pref.dart` | 采用搬迁方案；不改变 `AppOverlay` 载荷结构，风险最低 |
| 7 | `route_proxy` 按「未上线服务」做 P1 安全加固 | 它**已部署**（`route_proxy.example.workers.dev`，secret 已配置），但 `lib/`、`web/`、`tools/` 均无客户端调用；`workers.dev` 大陆不可直连（`docs/review/route-spike-report.md`） | 先做**零成本风险消除**：把 `FEATURE_ENABLED=false` 或暂时下线，等自定义路线排期时再「加固 + 接线 + 自定义域名」；若保留在线则按 P1 加固 |
| 8 | CI golden 失败产物路径「可能错误」 | `test/golden/failures/` 对 `test/golden/` 下 4 个文件是正确的；但 `passport_golden_test.dart` 在 `test/features/journal/`，失败图落在 `test/features/journal/failures/` | 改为：上传 `focustrail_flutter/test/**/failures/`，覆盖全部 golden 测试 |
| 9 | 覆盖率建议「设阈值」 | 全局阈值容易诱导刷数字；对当前规模，domain ratchet + 变更行覆盖更务实 | 改为：先测当前 domain 覆盖率，设「不低于当前」的 ratchet；优先 diff coverage；不设拍脑袋的 90% |
| 10 | `docs/globe-baseline` 77 MB 建议迁 LFS | 75 MB 对私有仓库可接受；LFS 增加克隆/CI 复杂度，收益低 | **暂不迁**；只约定后续基线图压缩/归档，不为此单独立项 |
| 11 | `shared/map` 的 `part` 结构列为 P2 问题 | `part` 是 Dart 惯用法，6 个 part 按图层职责拆分合理；问题只是文档未列清单 | 降为 P3：在 `shared/map/README.md` 列出 part 清单即可，不改结构 |
| 12 | `onboarding_pages.dart` 2,204 行列为 P1 拆分 | churn 仅 2，7 屏一次性视觉；拆分收益低于 map/focus 等热点 | 降为 P2（低风险纯移动，有空再做） |

### 0.2 新增漏判

| # | 漏判 | 证据 | 优先级 |
|---|---|---|---|
| 1 | **发布就绪度缺口**：Android/iOS 应用图标仍是默认 Flutter logo；Android release 用 debug 签名（`build.gradle.kts` 有 TODO）；无 `ios/Runner/PrivacyInfo.xcprivacy`；无崩溃上报/全局错误边界；CI 只构建 debug APK / no-codesign iOS，无发布流水线 | 已查看 `mipmap-xxxhdpi/ic_launcher.png` 与 `Icon-App-1024x1024@1x.png`（均为 Flutter 默认图标）；`build.gradle.kts:50-54`；`grep FlutterError.onError/runZonedGuarded/Sentry` 无结果 | P1（上架前必须） |
| 2 | **`run_gates.mjs` 是 Windows-only**：硬编码 `cmd.exe`、`taskkill`、默认 SDK `D:/flutter-3.47.9`；macOS/Linux 的 Agent 无法直接使用 | `tool/run_gates.mjs` 的 `spawn('cmd.exe', ...)` / `spawn('taskkill', ...)` | P2（Agent 跨平台体验） |
| 3 | **`.vscode/settings.json` 搜索排除未含生成物**：未排除 `lib/l10n/generated`、`*.g.dart`、journal 的 3 个 golden 目录 | `.vscode/settings.json` 的 `search.exclude` | P2（Agent 上下文噪音） |
| 4 | **`web/functions/api/track.js` 无字段/大小校验**：任意 JSON + UA 直接写日志，CORS `*`；有日志注入/PII 风险 | `web/functions/api/track.js` | P2 |
| 5 | **CI 效率**：无 `concurrency` 取消旧运行；build-web/android/ios 在每个 PR 都跑；无 dependabot | `.github/workflows/flutter-ci.yml` | P3 |
| 6 | **`route_proxy` 无客户端 + 大陆不可直连**：已部署但未接线；正式上线需自定义域名 | `docs/review/route-spike-report.md`；全仓 grep 无调用 | P1（产品决策） |
| 7 | **`main.dart` 的 `?globePoc=1` 入口用 `MaterialApp`**，与主 App 的 shadcn 主题不同；移到 `lib/dev/` 后不影响主 App | `lib/main.dart` | 随 P1-4 处理 |
| 8 | **`core/l10n/app_locale.dart` 依赖 `AppLocalePref`（domain）**：搬迁时需把枚举放到纯 Dart 的 core 文件，避免 domain 通过 export 传递依赖 Flutter | `lib/core/l10n/app_locale.dart` | 随 P1-1 处理 |
| 9 | **`notification_service*` 被 features 直接引用**：若迁到 `data/` 会违反规则 9（features 只能 import `data/providers.dart`），因此应迁到 `shared/notifications/` | `features/focus_session/controller/focus_session_controller.dart` 等 | 随 P1-1 处理 |
| 10 | **`test/features` 的 3 个 `JOURNAL_*` 预览测试是截图工具而非测试**：默认空跑，CI 中显示为通过 | 3 个文件均 `bool.fromEnvironment(... defaultValue: false)` 后直接 return | P1（测试诚实性） |

### 0.3 复核后仍成立的核心结论

- 骨架健康、无需重写；feature 零交叉、domain 零 Flutter、数据单一入口、i18n 对齐、测试全绿均成立。
- `core ↔ domain` 与 `data/providers ↔ derived_providers` 两个循环依赖真实存在，且修复成本低。
- 巨型函数 `generateJournalLayoutElements`（约 1,140 行）是最高优先级的「单点理解成本」。
- 文档过期/无索引、web/server/tools 无 CI、数据同步漂移是真实的 Agent 障碍。
- 发布就绪度是原报告最大的漏判，需单列。

### 0.4 v1.1 → v1.2 补齐说明（2026-12-25）

v1.1 是「架构骨架 + 问题清单」报告；v1.2 按阶段一要求补齐 11 个缺失/部分覆盖领域，形成完整阶段一报告。所有补充均为只读审计。

| # | 领域 | v1.1 状态 | v1.2 新增内容 | 位置 |
|---|---|---|---|---|
| 1 | 依赖与许可 | 未覆盖 | 25 个直接依赖 / 175 个锁定包 / 57 个可更新；第三方声明仅 2 包；journal 字体无许可证；web/server/tools 依赖与占位测试 | §15 |
| 2 | 配置与环境变量 | 未覆盖 | 8 组 `--dart-define`、env 变量清单、无 `.env`、`FEATURE_ENABLED` 默认开、web 静态导出无 headers/CSP | §16 |
| 3 | 数据模型与持久化 | 仅一句「schema v11, 12 表」 | 12 表逐表字段/用途、3 个索引、迁移链 v1→v11、备份策略、内容 JSON 清单、web localStorage 7 key | §17 |
| 4 | API 与跨端契约 | 只提「缺契约」 | 51 个 provider 定义、10 个 overlay 类型、route_proxy 4 端点 + 12 错误码、4 处条件导出、TrailMap ~30 参数、Flutter↔web 数据漂移实测 | §18 |
| 5 | 并发、异步与一致性 | 未覆盖 | Timer/Stream/transaction/Isolate 统计、快照保存吞错、`updateSettings` 读改写无事务、`deleteFocusTag` 多步无事务、提醒串行链 | §19 |
| 6 | 性能与缓存 | 只提资产 96MB | globe 纹理分档内存、home 3.6s 整页重建、trek_report 60ms 重放、setState 130 处、`.select` 46、无 ImageCache 配置 | §20 |
| 7 | 日志、异常与监控 | 只提「无崩溃上报」 | 43 处 print/debugPrint 分布、71 try/38 catch、无全局错误边界、route_proxy 结构化日志、track.js 无校验、无 metrics/tracing | §21 |
| 8 | 部署、发布与回滚 | 只提「无发布流水线」 | CI 5 job 明细、web/server 手动部署、Android debug 签名、iOS no-codesign、DB 升级前备份、无生产回滚 runbook | §22 |
| 9 | 安全、隐私、权限与内购 | 只提「无隐私清单」 | 权限清单、iOS 用途文案过期、Android label 不一致、无 deep link、隐私/条款文案、IAP 为本地 demo、DB 未加密、CORS/限流 | §23 |
| 10 | 业务流程细化 | 只有主链路图 | 11 个 feature 的入口/主流程/状态与数据/边界 | §24 |
| 11 | 量化指标补充 | 部分 | 重复率 ~4.0%、>100 行函数 76 个、churn 中位数 7、真实覆盖率（domain 88.6% / 手写 75.5% / 整体 63.2%）、未测项清单 | §25 |

---

## 1. 当前架构总览

### 1.1 仓库形态（Monorepo，4 个可交付物 + 2 个辅助目录）

| 目录 | 角色 | 规模 | 状态 |
|---|---|---|---|
| `focustrail_flutter/` | Flutter 移动端，产品功能真源 | 381 个手写 Dart 文件 / 80,892 行；4 个生成 l10n 文件 28,410 行；1 个 drift 生成文件 11,431 行；128 个测试文件 / 23,048 行 | 活跃开发 |
| `web/` | Next.js 16 静态导出（Cloudflare Pages），上线网页版 | 10 个页面路由、12 个组件、约 7,000 行 TS/TSX/JS | Flutter v1 前冻结，只跟随数据 |
| `server/route_proxy/` | Cloudflare Worker，ORS/Pelias 路线与地理编码代理 | 3 个 TS 文件 / 547 行 | 已部署、未接线（Phase 0） |
| `tools/` | 数据导出、地球资产烘焙、样式生成、截图/度量脚本 | 41 个脚本（Node/Python/PowerShell） | 一次性脚本与管线混放 |
| `design-demo/` | 静态 HTML 设计原型 | 3.0 MB | 参考物，不参与构建 |
| `docs/` | 计划、评审、设计、基线 | 38 个 md + `globe-baseline/`（75 MB），共 77 MB | 历史文档多，无索引 |

### 1.2 Flutter 分层（模块化单体）

```
lib/
├── main.dart            74 行   入口：ProviderContainer + FocusTrailApp（含 ?globePoc=1 对拍入口）
├── app/                 13 文件 / 1,896 行   组合根：router、app_shell、overlay_host/stage、theme(shad)、notification_bootstrap、onboarding_host、plan_reminder_coordinator、tab_branch_container、app_frame、scaffolding
├── core/                49 文件 / 4,691 行   叶子基础设施：theme(tokens/text_styles/motion/layout)、widgets(22)、overlay(app_confirm)、feedback(toast)、navigation(app_tab/scope/overlay_motion/presentation)、services(notification/screen_awake/pending_schedule_departure)、l10n(app_locale/focus_tag_label)、utils(date_key/format)、clock
├── domain/              68 文件 / 14,336 行  纯 Dart：models(34 文件 6,453 行) + services(34 文件 7,883 行)；零 Flutter import
├── data/                37 文件 / 4,591 行   drift(schema v11, 12 表) + repositories(11) + store(io/web) + seed + content(overlay/schema/search index) + providers(io/web/derived)
├── shared/              27 文件 / 7,399 行   跨 feature 业务共享：map(18 文件 5,608 行，TrailMap + 6 个 part)、painting(5 文件 1,022 行)、party(4 文件 769 行)
├── features/            184 文件 / 47,566 行 11 个功能模块（见 §2）
├── dev/                 2 文件 / 340 行      地图样式冒烟页 + Web 独立入口
└── l10n/                5 份 ARB（各 1,203 key）+ 4 个生成文件 28,410 行
```

### 1.3 做得好的地方（应保持）

- **feature 自治**：11 个 feature 之间交叉 import 为 0，由 `tool/check_layers.dart` 规则 2 强制。
- **domain 纯净**：`lib/domain` 对 `package:flutter/` 与 `dart:ui` 依赖为 0，可独立单测。
- **数据层单一入口**：features → data 的 34 处 import 全部指向 `data/providers.dart`（规则 9），没有 UI 直连 drift/repository。
- **平台隔离**：`providers.dart` 条件导出 `providers_io` / `providers_web`；通知、屏幕常亮、地图运行时同样用 io/web/stub 条件导出。
- **分层 ratchet 机制**：`check_layers.dart` 12 条规则 + allowlist 只减不增；11 月评审的 133 处 →app 反向依赖已清零，`layer_allowlist.txt` 已删除。
- **数据安全**：schema v11 升级前自动备份 `focustrail.v{from}.bak`（保留 2 份）；v7 丢弃旧表前整表留档；`contentTableNames` 白名单保护权益与设置；`seeded_at` 安装级首启标记。
- **i18n 纪律**：1,203 key × 5 语言完全对齐（0 缺失）；生成物入库 + CI 新鲜度校验；domain/data 禁止 import l10n。
- **测试基线真实**：745 个非 Golden 用例 + 18 个 Golden 用例全部通过；`flutter analyze` 0 issue；`dart format` 518 文件 0 变更。
- **CI 基本盘**：5 个 job（analyze/test、Windows golden、web 构建、Android debug APK、iOS no-codesign），固定 Flutter 3.47.9。

### 1.4 与 11 月评审相比的变化

| 指标 | 2026-11-26 | 2026-12-25 | 说明 |
|---|---|---|---|
| 手写 Dart 文件 | 185 | 381 | 两个月翻倍（journal/schedule/globe/party 新增） |
| 测试用例 | 207 | 763 | 745 非 Golden + 18 Golden |
| features→app | 102 | 0 | 已清零 |
| core→app / shared→app | 17 / 4 | 0 / 0 | 已清零 |
| core→domain / domain→core | 1 / 3 | 8 / 6 | **反向增长，形成循环** |
| >500 行手写文件 | 18 | 30 | 旧热点已拆，新热点出现 |
| `trail_map.dart` | 2,166 | 740 | 已拆为 6 个 part |
| 最大文件 | trail_map 2,166 | journal_layout_engine 2,258 | 新王 |

---

## 2. 项目模块清单

### 2.1 Flutter features

| feature | 文件 | 行数 | 职责 | 关键入口 | 测试文件 | 备注 |
|---|---|---|---|---|---|---|
| explore | 46 | 10,598 | 探索页：3D 地球 + 2D 地图交接、搜索/筛选、路线详情、路线气泡 | `ui/explore_view.dart`、`globe/explore_map_shell.dart` | 10 | globe 子目录 23 文件 6,471 行；ui 22 文件 3,822 行 |
| journal | 33 | 10,276 | 旅记：手账画布/工作室、护照墙、贴纸、导出 | `ui/journal_page.dart`、`controller/journal_studio_controller.dart` | 16 | ui 29 文件 9,231 行；无 README |
| schedule | 18 | 7,829 | 日程：日/三日/周网格、拖拽、重复系列、提醒、撤销 | `ui/schedule_view.dart`、`controller/schedule_actions.dart` | 4 | ui 15 文件 6,734 行；editor 1,733 / grid 1,698 |
| focus_session | 19 | 4,520 | 专注会话：计时引擎、地图、音频、里程碑、组队 | `ui/focus_session_view.dart`、`controller/focus_session_controller.dart` | 3 | 含 audio 平台适配 |
| onboarding | 10 | 3,646 | 7 屏手记式引导 | `ui/onboarding_flow.dart`、`ui/onboarding_pages.dart` | 1（根目录） | pages 2,204 行 |
| archive | 18 | 3,325 | 足迹：专注分析、热力图、趋势、标签、报告 | `ui/archive_view.dart` | 3 | 含 `dev/archive_mock_data.dart` |
| party | 4 | 2,396 | 结伴：创建、等待厅、合影结算 | `ui/party_create_sheet.dart`、`ui/party_waiting_view.dart` | 4 | 无 controller 目录（用 shared/party）；无 README |
| settings | 14 | 1,885 | 设置：外观、语言、专注、日程、数据、危险操作 | `ui/settings_view.dart`、`controller/settings_controller.dart` | 1 | 已拆 section widgets |
| home | 14 | 1,801 | 首页：今日条、旅程入口、推荐路线、成就 | `ui/home_view.dart` | 2 | 已拆 widgets |
| settlement | 6 | 695 | 结算：统计、明信片、海报、分享 | `ui/settlement_view.dart` | 1 | 已收敛 |
| store | 2 | 605 | 商店：路线解锁、恢复购买 | `ui/store_view.dart`、`controller/store_controller.dart` | 1 | view 576 行 |

### 2.2 其他子项目

- **web/**：10 个路由（`/`、`/routes/[id]`、`/explore`、`/experience`、`/app/explore`、`/app/routes/[id]`、`/app/focus/[id]`、`/app/settlement`、`/privacy`、`/terms`）；组件 12 个（`FocusFlow.tsx` 785、`ExploreShell.tsx` 747、`FocusMap.tsx` 372、`Focus3DMap.tsx` 335 等）；`lib/` 16 个模块；`functions/api/track.js` 埋点；`scripts/` 18 个构建/截图脚本；数据由 `scripts/sync-data.mjs` 从 Flutter `assets/data` 复制。
- **server/route_proxy/**：`index.ts` 265（路由/校验/错误归一化/日志）、`providers.ts` 239（ORS/Pelias 调用）、`geo.ts` 43（距离/点校验）；`/health`、`/v1/plan`、`/v1/geocode`、`/v1/reverse-geocode`；密钥走 Worker Secret；日志脱敏（requestId/耗时/距离分桶/错误码）；**已部署到 `workers.dev`，但 Flutter/Web/Tools 均无调用**；`workers.dev` 大陆不可直连（`docs/review/route-spike-report.md`）。
- **tools/**：41 个脚本，覆盖数据导出（`export_web_data.mjs`、`golden_expectations.mjs`）、样式（`stylegen.mjs`、`bake_gomap_styles.js`）、地球资产（`bake_globe_*`、`export_cinematic_globe.mjs`）、路线管线（`new-route-pipeline.mjs`、`route-check.mjs`、`verify_routes.mjs`）、截图/度量（`capture-globe-*`、`a7-web-metrics.py`、`shot.mjs`）。仅 `geo.test.mjs` 一个测试。
- **docs/**：38 个 md；核心现行文档：`AGENTS.md`、`focustrail_flutter/README.md`、`docs/dev-iteration-speed-plan.md`（90 KB）、`docs/flutter-migration-plan.md`（103 KB）、`docs/architecture-review-2026-11.md`、`docs/review/code-review.md`（145 条发现）、`docs/dx-baseline.md`、`docs/i18n-*`、`docs/explore-*`、`docs/schedule-*`、`docs/travel-journal-design.md` 等。

---

## 3. 模块依赖关系图

### 3.1 层间依赖（import 语句数，不含生成代码）

```mermaid
graph TD
  main[main.dart] --> app[app 组合根]
  main --> explore[features/explore]
  main --> focus[features/focus_session]
  app --> core[core]
  app --> domain[domain]
  app --> data[data]
  app --> features[features/*]
  app --> l10n[l10n/generated]
  features --> core
  features --> domain
  features --> l10n
  features --> shared[shared]
  features -->|仅 providers.dart| data
  data --> domain
  data --> core
  shared --> domain
  shared --> core
  shared --> l10n
  domain --> core
  core --> domain
  core --> l10n
  dev[dev] --> core
```

| 源 → 目标 | import 数 | 评价 |
|---|---|---|
| app → core / domain / data / features / l10n | 32 / 20 / 5 / 20 / 3 | 组合根装配，符合预期 |
| features → core / domain / l10n / data / shared | 365 / 299 / 105 / 34 / 32 | 方向正确；data 全部经 `providers.dart` |
| data → domain / core | 73 / 9 | 方向正确 |
| shared → domain / core / l10n | 31 / 11 / 5 | 规则 12 显式允许 |
| domain → core | 6 | 仅 `date_key` / `format` 纯工具 |
| core → domain | 8 | **反向**：5 个文件在 allowlist |
| dev → core | 4 | 开发页，不打包 |
| main → features | 5 | **组合根泄漏**：globe POC 4 + audio warm-up 1 |

### 3.2 循环依赖（文件级 SCC）

1. **`core ↔ domain`（真实循环）**
   - `core → domain` 8 处：`core/l10n/app_locale.dart`（enums）、`core/l10n/focus_tag_label.dart`（focus_tag）、`core/overlay/overlay_controller.dart`（3 个模型）、`core/services/notification_service_base.dart` / `notification_service_io.dart`（plan_reminder_request、reminder_payload）。
   - `domain → core` 6 处：`domain/models/schedule_date.dart`（date_key）、`domain/services/archive_analytics.dart`（date_key、format）、`domain/services/focus_settlement.dart`（date_key）、`domain/services/trek_progress_engine.dart`（date_key）。
   - 影响：`core` 名义上是叶子层，实际依赖 domain 模型；`domain` 又依赖 core 工具。两者无法独立抽包/独立测试边界；`check_layers` 规则 11 的 allowlist 永久保留 5 个文件。
2. **`data/providers.dart ↔ data/derived_providers.dart`（导出/导入循环）**
   - `providers.dart` 导出 `derived_providers.dart`；`derived_providers.dart` 又 import `providers.dart` 取 `treksProvider` 等。
   - 影响：Dart 允许库循环，但依赖图不干净；拆分/替换平台实现时容易踩坑。
3. `l10n/generated` 内部循环（生成物，忽略）。

### 3.3 扇入/扇出热点

- 扇入 Top：`l10n/generated/app_localizations.dart` 126、`core/theme/design_tokens.dart` 121、`core/theme/text_styles.dart` 97、`domain/models/enums.dart` 76、`domain/models/route.dart` 66、`data/providers.dart` 40、`domain/models/focus_tag.dart` 31、`domain/models/journal_models.dart` 28。
- 扇出 Top：`data/providers_io.dart` 30、`data/providers_web.dart` 27、`shared/map/trail_map.dart` 27、`features/archive/ui/archive_view.dart` 26、`features/explore/ui/route_detail_sheet.dart` 25、`features/focus_session/ui/departure_config_sheet.dart` 24、`features/settings/ui/settings_view.dart` 23。
- 解读：`design_tokens` / `text_styles` 是全仓视觉词汇，稳定且合理；`providers_io/web` 是装配中心，扇出高属正常；`archive_view` / `route_detail_sheet` / `departure_config_sheet` / `settings_view` 扇出高说明页面编排重，是拆分候选。

---

## 4. 核心业务流程图

### 4.1 启动与装配

```mermaid
sequenceDiagram
  participant M as main.dart
  participant P as ProviderContainer
  participant A as FocusTrailApp
  participant R as routerProvider
  participant S as AppShell
  participant O as OverlayHost/OverlayStage
  M->>P: 创建容器；非 Web 预热 ambientAudio
  M->>A: runApp(UncontrolledProviderScope)
  A->>A: 读取 settingsProvider → theme/locale
  A->>R: watch(routerProvider)
  R->>S: StatefulShellRoute（5 Tab）
  S->>O: 常驻 OverlayStage（逻辑栈为空也挂载）
  A->>A: NotificationBootstrap / JournalFeedbackHost / AppFrame
```

### 4.2 主用户链路

```mermaid
flowchart LR
  ON[引导 onboarding] -->|完成| SEED[seedIfEmpty 铺底]
  SEED --> HOME[首页 home]
  HOME -->|继续/换路线| EXPLORE[探索 explore]
  EXPLORE -->|3D 地球缩放越过 handoffZoom| MAP2D[2D TrailMap]
  EXPLORE -->|选中路线| DETAIL[路线详情覆盖层]
  DETAIL -->|出发| DEPART[出发配置覆盖层]
  DEPART -->|开始| FOCUS[专注会话]
  FOCUS -->|计时/地图/音频/里程碑/组队| SETTLE[结算覆盖层]
  SETTLE -->|保存| JOURNAL[旅记 journal]
  SETTLE -->|再来一次| DEPART
  HOME --> SCHEDULE[日程 schedule]
  SCHEDULE -->|到点/预填| DEPART
  JOURNAL -->|导出/分享| EXPORT[PNG/相册/系统分享]
  HOME --> ARCHIVE[足迹 archive]
  ARCHIVE -->|报告| REPORT[旅程报告覆盖层]
```

### 4.3 数据流

```mermaid
flowchart TD
  UI[features UI / controller] -->|watch/read| PROV[data/providers.dart]
  PROV -->|io| IO[providers_io: drift + repositories + IoFocusStore]
  PROV -->|web| WEB[providers_web: 内存 store]
  IO --> DB[(drift schema v11, 12 表)]
  IO --> REPO[repositories row ↔ domain]
  REPO --> DB
  UI -->|纯计算| DS[domain/services]
  DS --> MODELS[domain/models]
  ASSETS[assets/data/*.json + l10n 覆盖层] --> CAT[CatalogRepository 校验/合并]
  CAT --> PROV
  WEB -->|sync-data.mjs| WEBDATA[web/lib/data/*.json]
```

### 4.4 覆盖层状态机

- `OverlayController`（`core/overlay`）持有 `AppOverlay` sealed 栈；`OverlayHost`（app）把栈投影到常驻 `OverlayStage`；`OverlayStage` 管理 entering/active/exiting/covered 四相位与转场帧；Android 返回键按栈关闭；覆盖层不注册路由。

---

## 5. 当前测试体系

### 5.1 规模与分布（实测）

| 目录 | 测试文件 | 说明 |
|---|---|---|
| `test/domain/` | 32 | 纯逻辑单测：结算、计时、进度、叙事、日程展开、统计、成就、布局引擎、golden parity |
| `test/features/` | 49（+1 harness） | 14 个文件用 `pumpSeededApp` 起整 App；25 个用局部 `pumpWidget`；journal 16、explore 10、party 4、schedule 4、focus_session 3、archive 3、home 2、settings/settlement/store 各 1、根目录 4 |
| `test/data/` | 10 | 数据库、repository、store parity、seed、catalog（4 locale 全量校验）、content overlay、assets、map styles |
| `test/shared/` | 10 | 地图、pin 卡、party、poster、focus extras |
| `test/app/` | 5 | 路由、shell、overlay stage、locale、notification bootstrap |
| `test/core/` | 6 | overlay controller、widgets、字体 |
| `test/golden/` | 4 | 视觉基线（Windows 基准） |
| `test/theme/` | 1 | 9 token 断言 |
| `test/widget_test.dart` | 1 | 主题 Demo |
| 合计 | 128 个 dart 文件（含 helpers/support/fixtures） | 23,048 行 |

- **用例数（实测）**：非 Golden **745 passed**（6m20s，冷编译，Windows）；Golden **18 passed**（2m51s，冷编译，Windows）。
- **Golden 资产**：63 张 PNG。CI golden job 跑 5 个 `@Tags('golden')` 文件（`test/golden/` 4 个 + `passport_golden_test.dart`），覆盖 20 张；其余 43 张来自 3 个手动预览/证据测试（`journal_visual_preview_test` / `journal_screen_preview_test` / `journal_evidence_capture_test`），由 `--dart-define=JOURNAL_*` 门控，默认直接 return（CI 中为空跑）。
- **静态门禁（实测）**：`flutter analyze` 0 issue（冷 152.8s）；`dart format --set-exit-if-changed` 518 文件 0 变更（7.0s）；`dart run tool/check_layers.dart` ok；`fn_scan` 26 个函数 >150 行（告警不阻断）。
- **DX 基线（2026-12-15，暖机）**：analyze 51.0s（目标 ≤25s）、单文件测试 21.6s（目标 ≤20s）、`--smoke` 111.6s（目标 <60s）——三项均未达标（`docs/dx-baseline.md`）。
- **CI**：`.github/workflows/flutter-ci.yml` 5 个 job：`analyze-and-test`（ubuntu：format/analyze/i18n baseline/content overlays/gen-l10n 新鲜度/pseudo 新鲜度/check_layers/`flutter test --coverage --exclude-tags golden`）、`golden-regression`（windows）、`build-web`、`build-android`（debug APK）、`build-ios`（no codesign）。触发路径仅 `focustrail_flutter/**`、`tools/**`、workflow 自身。
- **覆盖率（2026-12-25 实测，`flutter test --coverage --exclude-tags golden`，745 用例全绿，6m21.6s）**：lcov 记录 363 个文件、44,606 行可执行行、28,193 行命中，**整体 63.2%**；剔除生成物（`l10n/generated`、`*.g.dart`）后手写代码 **75.5%**（24,302/32,173，358 文件）；**domain 88.6%**（4,883/5,514，65 文件），未复现 README 的历史值 94.5%；分层：app 92.1%、core 83.2%、features 75.7%、data 66.9%（不含 `.g.dart`；含生成物 41.3%）、shared 49.4%、l10n 生成物 31.1%。注意 lcov 只统计被测试 import 到的文件（363/381 手写文件），未 import 的文件不计入，真实整体覆盖率略低于上述值。CI 生成 coverage 但**无阈值门禁**。

### 5.2 测试分层现状与问题

| 层 | 现状 | 问题 |
|---|---|---|
| Unit（domain） | 32 文件，覆盖主要引擎 | 好；但 `journal_layout_engine` 2,258 行只有少量布局测试，模板分支覆盖不均 |
| Unit（data/core/shared） | 26 文件 | 基本齐全；`providers_web` 内存态与 `providers_io` 行为差异靠 parity 测试部分覆盖 |
| Widget/流程（features） | 49 文件；14 个起整 App，25 个局部 widget | 整 App 流程测试是主要耗时来源；缺「模块级单测 ↔ 整 App 流程」中间层与单文件耗时数据 |
| Contract | Flutter 内容契约已有（`catalog_test` 4 locale + `content_overlay_test`） | 缺 Flutter↔web 数据同步契约、route_proxy API 契约 |
| Integration/E2E | 无 `integration_test/` 目录（pubspec 有依赖） | 持久化/迁移/真机行为无自动化；Web 预览内存态不持久化 |
| Golden | 18 个 CI 用例 / 20 张基准；43 张手动预览 | 手动预览测试在 CI 空跑，容易腐烂；无「何时更新基准」的清单 |
| Regression | 全量 745 用例 | 无变更影响选择（`--changed` 在 DX 计划中评估后明确不启用）；全量 6m20s |

---

## 6. 架构问题清单

> 分级：P0 = 影响稳定性/数据安全/正确性；P1 = 影响模块化、可维护性、开发效率；P2 = 影响代码质量与扩展；P3 = 体验/长期改进。

### P0（后续重构的前置）

**P0-1 文档/架构地图与代码现状脱节，AI Agent 无法信任现有文档**
- 证据：`focustrail_flutter/README.md` 仍写「3D 地形走 `assets/webview/focus_map.html`（W-3 单一真源）」，而该栈已于 2026-12-21 下线（AGENTS.md 已更新，README 未更新）；`lib/features/explore/README.md` 仍引用已删除的 `src/components/*.tsx` 与 `app/providers.dart`；`docs/review/code-review.md` 跟踪表 144 项仍标「待修复」，但 seed 语义、升级备份等 P0 已落地；`docs/启动指令.md` 硬编码 `<repo>`；`docs/` 无索引，38 个文档 77 MB，历史计划与现行规范混放。
- 影响：Agent 每次任务都要先辨别文档新旧，容易按过期文档改错位置；人类新成员同样。
- 建议：建立 `docs/README.md`（文档地图：现行/历史/归档）+ `docs/architecture.md`（单一现行架构图与模块清单，链接到本报告）+ 把历史计划移入 `docs/archive/`；修正上述 4 处过期引用；给 `code-review.md` 跟踪表补状态或标注「历史快照」。
- 成本：0.5–1 天；风险：无（纯文档）。

**P0-2 测试/CI 只覆盖 Flutter，web/server/tools 与跨端数据契约无门禁**
- 证据：`.github/workflows/flutter-ci.yml` 只触发 `focustrail_flutter/**` 与 `tools/**`；`web/` 无 test 脚本、无 typecheck CI；`server/route_proxy` 无 test 脚本、无 CI；`tools/geo.test.mjs` 存在但不在 CI；`web/lib/data/routes.json`、`trail_landmarks.json` 与 Flutter `assets/data` 当前不一致（milestones 等字段有差异）。
- 影响：改数据/改 web/server 没有自动验证；数据契约漂移只能靠人工发现。
- 建议：新增 `web-ci.yml`（`npm ci` + `tsc --noEmit` + `next build` + `sync-data` 后 `git diff --exit-code` 校验数据同步）、`server-ci.yml`（`tsc --noEmit` + 最小单测）、`tools-ci.yml`（`node --test tools/geo.test.mjs` + 脚本语法检查）；把 `sync-data` 纳入 CI 契约校验。
- 成本：0.5–1 天；风险：低（只加门禁，不改业务）。

### P1（模块化/可维护性/开发效率）

**P1-1 `core ↔ domain` 循环依赖（8 + 6 处 import）——按层搬迁，不改载荷结构**
- 现状：见 §3.2。`core` 的 5 个文件在 `tool/core_domain_allowlist.txt` 中永久豁免；`domain` 的 4 个文件依赖 `core/utils`。
- 搬迁方案（每步纯移动 + 改 import，无业务逻辑变更）：

| 动作 | 文件 | 目标 | 理由 |
|---|---|---|---|
| 纯工具归 domain | `core/utils/date_key.dart`、`core/utils/format.dart` | `domain/support/` | 无 core 文件 import 它们；data/features/shared 都可 import domain；`core/utils/` 清空后删除 |
| 枚举归 core 纯文件 | `domain/models/enums.dart` 中的 `AppLocalePref` | `core/l10n/app_locale_pref.dart`（纯 Dart，无 Flutter） | `app_locale.dart` 不再 import domain；`UserSettings` 等 9 个调用点改 import；domain→core 仅剩这 1 条向下依赖，可接受 |
| 文案适配归 shared | `core/l10n/focus_tag_label.dart` | `shared/l10n/` | 依赖 domain + l10n；app/features 均可 import shared |
| 覆盖层状态归 shared | `core/overlay/overlay_controller.dart`、`core/navigation/overlay_motion.dart`（可选 `overlay_presentation.dart`） | `shared/overlay/` | 跨 feature UI 状态；features 可 import shared；不改 `AppOverlay` 载荷 |
| 通知适配归 shared | `core/services/notification_service*.dart`、`notification_providers.dart` | `shared/notifications/` | 依赖 domain；若迁 `data/` 会违反规则 9（features 只能 import `data/providers.dart`）；`notification_permission.dart`、`pending_schedule_departure.dart` 无 domain 依赖，留 core |
| 清理 | `tool/core_domain_allowlist.txt` | 删除 | `core→domain = 0` 后规则 11 无豁免 |

- 验收：`core→domain = 0`；`domain→core` ≤ 1（`AppLocalePref`，向下依赖）；`check_layers` 规则 11 allowlist 清空并删除；`flutter analyze` 0、745+18 测试全绿、golden 无 diff。
- 成本：1–2 天；风险：中（纯 import/文件搬迁，按文件小步提交）。

**P1-2 `data/providers.dart ↔ derived_providers.dart` 循环**
- 建议：拆出 `data/providers_platform.dart`（条件导出 io/web），`providers.dart` 只做 `export 'providers_platform.dart'; export 'derived_providers.dart';`，`derived_providers.dart` 改 import `providers_platform.dart`。feature 仍只 import `providers.dart`，规则 9 不变。
- 验收：文件级 SCC 只剩生成物；测试全绿。
- 成本：0.5 小时；风险：低。

**P1-3 巨型函数与巨型文件——按 churn × 体量排序，不按行数硬切**
- 实测：30 个手写文件 >500 行（9 个 >1,000 行）；26 个函数 >150 行；`generateJournalLayoutElements` 单函数约 1,140 行（`journal_layout_engine.dart:625–1766`，9 个模板分支），`fn_scan` 因深度启发式漏报。
- 热点矩阵（churn 为 2026-11-01 起提交数）：

| 文件 | 行数 | churn | 判断 | 处置 |
|---|---|---|---|---|
| `shared/map/trail_map.dart` + `trail_layers.dart` + `trail_map_overlays.dart` | 740 / 730 / 874 | 13 / 9 / 4 | 地图簇最热；已拆 part，但图层装配仍重 | **P1**：按图层组拆 `_installLayers`（189 行）与 overlays；保持 `part` 结构 |
| `features/focus_session/ui/departure_config_sheet.dart` | 1,333 | 7 | 标签/倒计时/预设/混音/防分心多区块独立变化 | **P1**：按区块拆 section widget |
| `features/focus_session/controller/focus_session_controller.dart` | 558 | 8 | 计时/音频/里程碑/结算耦合 | **P2**：先补不变量测试，再按职责拆 |
| `features/explore/ui/explore_view.dart` | 534 | 7 | 页面编排重 | **P1**：拆搜索/筛选/轮播/详情入口 section |
| `features/party/ui/party_settle_view.dart` / `party_waiting_view.dart` | 927 / 860 | 6 / 5 | 两视图各自独立 | **P1**：拆 section widget |
| `features/store/ui/store_view.dart` | 576 | 5 | 单页 576 行 | **P2**：拆 section widget |
| `core/widgets/bottom_nav.dart` | 589 | 8 | 单组件动画复杂 | **P2**：抽动画数学纯函数 + 测试 |
| `domain/services/journal_layout_engine.dart` | 2,258 | 2 | **单函数 1,140 行**，改任一模板都要读全函数 | **P1**：按 9 个 `JournalTemplateId` 拆 `journal_templates/<template>.dart`；`JournalExtractedContentBag` 1,491 行同步拆 |
| `features/schedule/ui/widgets/schedule_editor_sheet.dart` | 1,733 | 3 | `build()` 378 行，区块独立 | **P1**：先拆 `build()` 为 section widget；文件级拆分后置 |
| `features/schedule/ui/widgets/schedule_grid.dart` | 1,698 | 2 | `build()` 215 行 | **P2**：拆网格层 |
| `features/journal/ui/canvas/journal_element_views.dart` | 1,518 | 1 | 按元素类型天然边界 | **P2**：按元素类型拆 |
| `features/journal/ui/studio/journal_tool_dock.dart` | 1,255 | 1 | `build()` 310 行 | **P2**：按工具组拆 |
| `features/explore/globe/explore_map_shell.dart` / `globe_scene.dart` | 1,142 / 607 | 1 / 1 | 新代码，状态机复杂 | **P2**：拆状态机/图层装配；先补 README |
| `features/onboarding/ui/onboarding_pages.dart` | 2,204 | 2 | 7 屏一次性视觉 | **P2**：7 屏拆 7 文件（纯移动） |
| `domain/models/journal_models.dart` | 1,917 | 2 | 模型集合，天然聚合 | **不拆** |
| `domain/services/archive_analytics.dart` / `journal_achievement_defs.dart` / `doodle_painter.dart` / `overlay_stage.dart` | 653 / 572 / 685 / 688 | 3 / 1 / 1 / 1 | 单一算法/定义/动画 | **不拆**（churn 升高再评估） |

- 原则：按变更原因拆，不按行数硬切；先移职责到 controller/service，再抽有名字的 section widget，最后才拆文件；每次只动一个文件/一个 feature，跑该 feature 测试 + golden。
- 成本：P1 项每个 0.5–2 天；风险：中（UI 拆分需 golden 保护；domain 拆分需布局测试保护）。

**P1-4 `main.dart` 组合根泄漏**
- 现状：`main.dart` 直接 import `features/explore/globe/*`（4 处）与 `features/focus_session/audio/ambient_audio_service.dart`（1 处）；`?globePoc=1` 对拍入口在生产入口里（且用 `MaterialApp`，与主 App 的 shadcn 主题不同）。
- 建议：把 globe POC 入口移到 `lib/dev/globe_poc_main.dart`（独立 `flutter run -t lib/dev/globe_poc_main.dart`，或保留 query 分支但只 import `lib/dev/globe_poc_page.dart`）；音频预热改为 `app` 启动 provider（`ambientAudioProvider.warmUp()` 已在容器内，可移到 `FocusTrailApp` 初始化或 `app/bootstrap.dart`）。
- 验收：`main.dart` 只 import `app/`；`check_layers` 增加「main 只允许 import app/」规则（或人工约定）。
- 成本：0.5 天；风险：低。

**P1-5 测试体系分层与去冗余**
- 现状：745 非 Golden 用例 6m20s；14/49 feature 测试起整 App；3 个手动预览测试在 CI 空跑；无覆盖率阈值；缺跨端契约测试；无 integration_test。
- 建议：
  1. **标记手动测试**：给 3 个 `JOURNAL_*` 预览测试加 `@Tags(['manual'])` 并在 `dart_test.yaml` 声明，CI 默认 `--exclude-tags golden,manual`；或移到 `test/manual/`。避免「空跑通过」的假信号。
  2. **覆盖率 ratchet**：先测当前 `lib/domain` 行覆盖率，CI 设「不低于当前」的阈值；优先 diff coverage，不设拍脑袋的 90%。
  3. **跨端契约测试**：新增 `tools/check_web_data.mjs`（对比 Flutter 与 web 数据，CI 跑）；route_proxy 接线前补 API 契约测试；Flutter 内容契约已有 `catalog_test` / `content_overlay_test`，不重复造。
  4. **模块级测试分组**：按 `test/domain`、`test/data`、`test/features/<name>` 提供文档化的「改 X 跑哪些测试」映射（写入各 feature README），不引入启发式 `--changed`。
  5. **integration_test**：至少补 1 条真机/模拟器冒烟（首启 → 专注 → 结算 → 重启恢复），覆盖 Web 预览盲区（持久化/迁移）。
  6. **CI 小修**：golden 失败产物上传 `focustrail_flutter/test/**/failures/`（当前只覆盖 `test/golden/failures/`，漏 `passport_golden_test` 的 `test/features/journal/failures/`）。
- 成本：1–2 天；风险：低（只加测试/门禁）。

**P1-6 `web/` 数据契约与遗留数据**
- 现状：`web/lib/data` 入库且与 Flutter 真源不一致；`achievements.json`、`encounters.json` 无代码引用（仅 `sync-data.mjs` 列表）；`planet-tiles.json` 仍被 `web/lib/map-style.ts`、`gen-assets.mjs`、`gen-explore-prototype.mjs` 引用；`sync-data.mjs` 只在 prebuild 跑。
- 建议：CI 跑 `node web/scripts/sync-data.mjs && git diff --exit-code -- web/lib/data`；删除 `achievements.json`、`encounters.json`（先确认无引用）；`planet-tiles.json` 保留并纳入同步契约；`sync-data.mjs` 增加与 Flutter `CatalogRepository` 同口径的校验（字段/取值域）。
- 成本：0.5 天；风险：低。

**P1-7 `server/route_proxy`：先止损，再决定是否加固**
- 现状：已部署（`route_proxy.example.workers.dev`，secret 已配置），但 Flutter/Web/Tools 均无调用；CORS `*`；无速率限制/缓存/鉴权；无测试/CI；`FEATURE_ENABLED` 默认开启；`workers.dev` 大陆不可直连（正式上线需自定义域名）。
- 建议（按第一性原理，不为未使用的服务付维护费）：
  1. **零成本止损**：把 `FEATURE_ENABLED=false` 或暂时下线 Worker，避免配额被滥用；等自定义路线功能排期时再接线。
  2. **接线前**：CORS 白名单、限流（Cloudflare Rate Limiting 或 Worker 令牌桶）、请求体上限（已有 8192）、`providers.ts`/`geo.ts`/`parsePlanRequest` 单测、`tsc --noEmit` CI、自定义域名（大陆可达性）。
- 成本：止损 0.1 天；完整加固 1 天；风险：低。

**P1-8 `tools/` 与文档卫生**
- 现状：41 个脚本无索引；4 个被 README/文档引用的脚本不存在（`storybook_style.mjs`、`check_storybook_style.mjs`、`port_storybook_style.mjs`、`bake_atlas_styles.js`）；`geo.test.mjs` 不在 CI；`docs/` 77 MB（其中 `globe-baseline` 75 MB）；`design-demo/` 3 MB；根目录有 `.miora` 文件与 `skills-lock.json`。
- 建议：`tools/README.md` 按用途分组（数据/样式/地球/路线/截图/度量）并标注「现行/一次性」；删除或归档一次性脚本；恢复或删除缺失脚本引用；`docs/globe-baseline` **暂不迁 LFS**（75 MB 可接受，LFS 增加克隆/CI 复杂度），只约定后续基线压缩/归档；根目录杂项清理。
- 成本：0.5–1 天；风险：低。

**P1-9 发布就绪度（上架前必须）**
- 现状（实测）：
  - Android `mipmap-*/ic_launcher.png` 与 iOS `Icon-App-1024x1024@1x.png` 均为 **Flutter 默认图标**（已查看图片确认）。
  - Android release 构建使用 debug 签名：`android/app/build.gradle.kts` 的 `release { signingConfig = signingConfigs.getByName("debug") }`，带 TODO。
  - 无 `ios/Runner/PrivacyInfo.xcprivacy`（需核对 App Store 隐私清单要求）。
  - 无全局错误边界/崩溃上报：`grep FlutterError.onError / PlatformDispatcher.instance.onError / runZonedGuarded / Sentry / Crashlytics` 无结果；lib 中 43 处 `print/debugPrint` 为临时日志。
  - CI 只构建 debug APK / no-codesign iOS；无 release AAB/IPA、无商店上传、web 部署手动 `wrangler pages deploy`。
  - Android applicationId `com.focustrail.focustrail_flutter` 与 iOS bundle `com.focustrail.focustrailFlutter` 命名不一致（非阻塞，建议统一）。
- 建议：替换应用图标（`flutter_launcher_icons` 或手工生成）、配置 release keystore（密钥不进仓库，走 CI Secret）、补 `PrivacyInfo.xcprivacy`、加最小错误边界（`FlutterError.onError` + `runZonedGuarded`，可选接 Sentry/Crashlytics）、补 release 构建 job（至少 `flutter build appbundle --release` 与 `flutter build ipa --no-codesign` 冒烟）。
- 成本：1–2 天（不含商店审核）；风险：低。
- 说明：若 1–2 个月内上架，此项升为 P0；否则按 P1 排期。

### P2（代码质量与扩展）

- **P2-1 `features/archive/dev/archive_mock_data.dart` 位于生产 lib**：仅 `kDebugMode` 使用，但 `check_layers` 不禁止 feature 内 `dev/` 子目录；建议移到 `lib/dev/` 或 `test/support/`，并加规则禁止 feature 内 `dev/`。
- **P2-2 `lib/features/explore/globe/` 子模块缺 README 与边界说明**：23 文件 6,471 行，含 shader/纹理/投影/转场；建议加 `globe/README.md`（职责、状态机、纹理分档、A7 探针门控、测试映射），并在 `check_layers` 明确「globe 只被 explore 使用」。
- **P2-3 缺失 README**：`lib/features/journal/`、`lib/features/party/`、`lib/app/`、`lib/dev/`、`lib/features/`、`docs/README.md`；建议补齐（每个 20–40 行：职责/非职责/入口/依赖/测试/常见改动）。
- **P2-4 `run_gates.mjs` 跨平台**：当前硬编码 `cmd.exe`、`taskkill`、默认 SDK `D:/flutter-3.47.9`，macOS/Linux Agent 无法使用；建议按 `process.platform` 选择 shell/kill，SDK 优先 `FOCUSTRAIL_FLUTTER_SDK`/PATH，并在 AGENTS.md 写明非 Windows 用法。
- **P2-5 `.vscode/settings.json` 搜索排除**：补 `focustrail_flutter/lib/l10n/generated`、`**/*.g.dart`、`focustrail_flutter/test/features/journal/journal-evidence`、`journal-preview`、`journal-screen-preview`、`passport-golden`；AGENTS.md 同步约定「搜索/阅读时排除生成物」。
- **P2-6 `web/functions/api/track.js` 校验**：限制请求体大小、字段白名单、不记录原始 UA/自由文本（或哈希），CORS 收敛；避免日志注入/PII。
- **P2-7 资源体积**：assets 96 MB（journal 41 MB，其中 `NotoSerifSC.ttf` 24 MB；images 24 MB；audio 18 MB；globe 5.4 MB）；DX 计划已评估字体/图片优化，建议单独立项、先测首启/包体收益再动。
- **P2-8 `lib/shared/map` 的 `part` 结构**：在 `shared/map/README.md` 列出 6 个 part 的职责与依赖（`trail_map_layers/camera/labels/markers/overlays/offline`）；不改结构。
- **P2-9 `web/` 无测试**：冻结期可接受，但至少加 `tsc --noEmit` + `next build` CI；`FocusFlow.tsx` 785 行、`ExploreShell.tsx` 747 行可后置拆分。
- **P2-10 `server/route_proxy` 无测试**：`geo.ts` 纯函数、`providers.ts` 的 `urbanShare`/`trailLikeShare`/`snapMeters` 可单测；`index.ts` 的 `parsePlanRequest`/`preferInformative` 可抽纯函数测试。
- **P2-11 `lib/core/widgets/bottom_nav.dart` 589 行 / `app/overlay_stage.dart` 688 行**：动画状态机复杂，建议补关键不变量注释与单测（已有 bottom_nav_test 16 例、overlay_stage_test）。

### P3（体验与长期）

- `lib/l10n/generated` 28,410 行（占 lib 手写+生成约 24%）：生成物入库是 CI 新鲜度校验所需，DX 计划已结论「不拆」；通过 `.vscode` 搜索排除 + AGENTS.md 约定处理。
- 根 `package.json` 仅 `puppeteer-core`：可加 workspace 脚本（`gates`、`web:build`、`server:check`、`tools:test`）统一入口。
- `design-demo/`、`.miora`、`skills-lock.json`：标注用途或移出主仓。
- `docs/globe-baseline/` 75 MB：暂不迁 LFS；后续基线图压缩/归档。
- `lib/features/explore/globe/` 的 shader 与纹理资产：已有 `assets/globe/ATTRIBUTION.md`，建议补 `docs/globe-assets.md` 说明生成脚本与许可证。
- CI 效率：加 `concurrency` 取消旧运行；build-web/android/ios 仅在 main 或带 label 的 PR 跑；加 dependabot（或定期 `flutter pub outdated` 评审）。
- Android/iOS bundle id 命名统一（`com.focustrail.focustrail_flutter` vs `com.focustrail.focustrailFlutter`）。

---

## 7. 技术债务清单（汇总）

| # | 债务 | 位置 | 影响 | 优先级 | 建议 |
|---|---|---|---|---|---|
| 1 | core↔domain 循环 | `core/l10n`、`core/overlay`、`core/services`、`domain/*` | 层边界失真、无法独立抽包 | P1 | 按 §6 P1-1 搬迁（不改载荷） |
| 2 | data providers 循环 | `data/providers.dart` ↔ `derived_providers.dart` | 依赖图不干净 | P1 | 拆 `providers_platform.dart` |
| 3 | 巨型函数 `generateJournalLayoutElements` ~1,140 行 | `domain/services/journal_layout_engine.dart:625` | 改模板风险高、Agent 定位难 | P1 | 按 9 模板拆文件 |
| 4 | 热点大文件（map 簇 / departure_config / explore_view / party 两视图 / store_view / bottom_nav） | 见 §6 P1-3 矩阵 | 阅读与修改成本 | P1/P2 | 按 churn×体量逐个拆 |
| 5 | 新大文件（schedule/journal UI/globe/onboarding） | 见 §6 P1-3 矩阵 | 当前 churn 低，后续会变热 | P2 | 先加 README/边界，按 churn 观察 |
| 6 | `main.dart` 泄漏 feature 内部 | `main.dart:8-12` | 组合根不纯、POC 入口进生产 | P1 | 移 `lib/dev/` + app bootstrap |
| 7 | 手动预览测试空跑 | 3 个 `JOURNAL_*` 测试 | 假绿、基准腐烂 | P1 | 打 `manual` tag 并排除 |
| 8 | 无覆盖率 ratchet | CI `--coverage` | 覆盖率回退无感 | P1 | 先测基线再 ratchet |
| 9 | 缺跨端契约测试 | assets/data ↔ web/lib/data | 数据漂移 | P1 | `check_web_data.mjs` + CI diff |
| 10 | web/server/tools 无 CI | `.github/workflows` | 改动无门禁 | P0/P1 | 补 3 个最小 workflow |
| 11 | route_proxy 已部署未接线、CORS 过宽、无限流 | `server/route_proxy/src/index.ts` | 配额滥用/维护成本 | P1 | 先关开关/下线；接线前加固 |
| 12 | 发布就绪度：默认图标、debug 签名、无隐私清单、无崩溃上报、无发布流水线 | Android/iOS/CI | 无法上架/线上问题不可见 | P1 | 按 §6 P1-9 处理 |
| 13 | 文档过期/无索引/77MB | `docs/`、README | Agent 误读 | P0/P1 | 索引 + 归档 + 修正 4 处 |
| 14 | 缺失 README | journal/party/app/dev/features/docs | 导航缺失 | P2 | 补齐 |
| 15 | `archive/dev/` 在生产 lib | `features/archive/dev/` | 边界模糊 | P2 | 移 `lib/dev/` |
| 16 | tools 脚本无索引/4 个缺失引用 | `tools/` | 管线不可发现 | P2 | README + 清理 |
| 17 | 无 integration_test | `focustrail_flutter/` | 持久化/迁移无自动化 | P2 | 补 1 条冒烟 |
| 18 | `run_gates.mjs` Windows-only | `tool/run_gates.mjs` | 非 Windows Agent 不可用 | P2 | 跨平台化 |
| 19 | 搜索排除未含生成物 | `.vscode/settings.json` | Agent 上下文噪音 | P2 | 补 exclude |
| 20 | `track.js` 无校验 | `web/functions/api/track.js` | 日志注入/PII | P2 | 字段/大小白名单 |
| 21 | 资产 96MB（字体 24MB 单文件） | `assets/` | 包体/首启 | P2 | 单独立项优化 |
| 22 | 生成物 28k 行 l10n 入库 | `lib/l10n/generated` | 搜索噪音 | P3 | 文档/IDE 约定排除 |
| 23 | 根目录杂项 | `.miora`、`skills-lock.json`、`design-demo` | 仓库噪音 | P3 | 标注/归档 |
| 24 | 第三方许可声明不全 | `THIRD_PARTY_NOTICES.md`、`assets/journal/fonts/` | 分发/上架合规风险 | P1 | 补全 175 包许可清单与 journal 字体 OFL |
| 25 | IAP 为本地 demo | `store_controller.dart`、`unlock_repository.dart` | 无法真实售卖/恢复购买 | P1（上架前） | 接 `in_app_purchase` 或明确免费策略 |
| 26 | 无全局错误边界/崩溃上报/监控 | `lib/`、CI | 线上问题不可见 | P1 | `FlutterError.onError` + `runZonedGuarded` + Sentry/Crashlytics |
| 27 | 并发一致性：快照保存吞错、`updateSettings` 读改写无事务、`deleteFocusTag` 多步无事务 | `focus_session_controller`、`io_focus_store` | 丢更新/静默失败 | P1 | 事务化 + 失败可见 |
| 28 | home 3.6s 整页重建 | `features/home/ui/home_view.dart` | 耗电/掉帧 | P1 | 缩小重建范围或改 `select` |
| 29 | Flutter↔web 数据漂移 | `web/lib/data/routes.json`、`trail_landmarks.json` | 网页版与真源不一致 | P1 | 纳入 P1-6 同步契约 |
| 30 | `tools/geo.test.mjs` 已失效 | `tools/geo.test.mjs` | 唯一 tools 测试是坏的 | P2 | 修复或删除 |
| 31 | web 无安全头/CSP；`track.js` 无校验 | `web/next.config.mjs`、`web/functions/api/track.js` | 日志注入/PII | P2 | 加 `_headers`/CSP + 字段白名单 |
| 32 | 配置/env 分散无文档；`FEATURE_ENABLED` 默认开 | `wrangler.toml`、`--dart-define`、env | 误配/滥用 | P2 | 建配置清单；默认关开关 |
| 33 | 数据模型索引不足、DB 未加密、无 `quick_check` | `app_database.dart` | 查询性能/数据完整性 | P2 | 按查询补索引；评估加密与自检 |
| 34 | 无生产回滚 runbook | `docs/` | 事故恢复靠临场 | P2 | 补部署/回滚/DB 恢复手册 |
| 35 | 无 metrics/tracing/告警 | 全仓 | 线上质量无量化 | P2 | 最小埋点 + 崩溃/错误看板 |

---

## 8. AI Agent 开发障碍清单

### 8.1 已有优势（应保持）
- `AGENTS.md` 给出工具链、验证节奏、分层约定、i18n 流程、提交卫生。
- `check_layers.dart` 可机器验证分层；`run_gates.mjs` 一键门禁；`fn_scan` 可定位大函数。
- feature 零交叉、domain 纯 Dart、数据单一入口，使「只读一个 feature + domain + providers」成为可能。
- 测试 harness（`pumpSeededApp`）可快速起整 App；golden 保护视觉。

### 8.2 障碍（按影响排序）
1. **巨型文件/函数导致上下文爆炸**：改一个日程编辑面板要读 1,733 行 + 1,698 行网格 + 737 行动作；改旅记模板要读 2,258 行引擎（其中单函数 1,140 行）；改探索地球要读 1,142 行 shell + 607 行 scene + 751 行极光。Agent 很难在有限上下文内定位与验证。
2. **文档不可信/无索引**：README 仍指向已删除的 webview 与 `src/components`；`code-review.md` 144 项「待修复」与现状不符；38 个文档无地图；Agent 需要先做「文档考古」。
3. **缺少模块级契约/接口文档**：feature 之间通过 `data/providers.dart`、`shared/overlay`、`shared/map` 协作，但没有一份「provider 清单 / overlay 载荷契约 / TrailMap 参数契约 / 数据 schema 契约」的集中文档；Agent 只能读源码推断。
4. **测试选择成本高**：全量 745 用例 6m20s；`--smoke` 只覆盖 3 个文件（导航/主题），对大多数 feature 改动没有「最小相关测试集」指引；Agent 要么跑全量，要么靠猜。
5. **生成物噪音**：`lib/l10n/generated` 28k 行 + `app_database.g.dart` 11k 行，搜索/阅读时容易命中；`.vscode` 搜索排除未覆盖它们。
6. **多端/多脚本上下文**：仓库同时有 Flutter、Next.js、Worker、41 个 tools 脚本、38 个 docs；AGENTS.md 只覆盖 Flutter 主链路，web/server/tools 的「改哪里、怎么验证」没有说明。
7. **无任务分解与所有权约定**：没有「模块 owner / 可并行修改边界 / 共享文件修改规则」；`data/providers.dart`、`core/theme/*`、`domain/models/*`、`l10n/arb/*` 是高频共享文件，多个 Agent 并行时容易冲突。
8. **无 ADR**：关键决策（Riverpod 2.x 手写 provider、overlay 不进路由、i18n 生成物入库、web 冻结、地图引擎从 WebView 切回原生 TrailMap）散落在计划文档里，Agent 难以判断「为什么这样」。
9. **验证环境差异**：golden 以 Windows 为基准，CI 非 golden 在 Linux；本机 PATH 可能解析到其他 Flutter 版本（DX 计划已记录）；`run_gates.mjs` 仅 Windows；非 Windows Agent 无法直接复现。
10. **缺少「改完自检」清单**：AGENTS.md 有验证命令，但没有按改动类型（文案/配色/数据/迁移/地图/模板）的检查清单与「哪些 golden 会受影响」的映射。

### 8.3 建议的 Agent 工程闭环（阶段二细化）
- 分层文档：`AGENTS.md`（入口）→ `docs/architecture.md`（总图）→ `docs/modules/<module>.md`（职责/接口/测试/常见改动）→ `docs/contracts/*.md`（provider/overlay/data schema）→ `docs/testing.md`（分层/选择/基准更新）。
- 机器可读清单：`docs/modules.json` 或 `tool/modules.yaml`（模块 → 目录 → 测试 → 依赖），供脚本生成「改 X 跑哪些测试」。
- 变更自检脚本：`tool/check_changed.mjs`（基于 git diff 输出建议测试集 + 是否触发 golden + 是否改 ARB/生成物），**只做建议不阻断**，避免 DX 计划担心的漏检风险。
- 并行开发规则：共享文件（`data/providers.dart`、`core/theme/*`、`domain/models/*`、ARB）修改需单列任务；feature 内文件按目录所有权划分；接口变更先改契约文档再改实现。

---

## 9. 优化评估指标基线（阶段一实测）

| 指标 | 当前基线 | 测量方式 | 备注 |
|---|---|---|---|
| 手写 Dart 文件 / 行数 | 381 / 80,892 | `find` + `wc -l` | 不含生成物 |
| 模块平均规模（feature） | 4,324 行 / 11 个 | 47,566 / 11 | 最大 journal 10,276，最小 store 605 |
| 文件行数中位数 / P90 / 最大 | 130 / 444 / 2,258 | 脚本 | 手写文件 |
| >500 行手写文件 | 30（>1,000 行 9） | 脚本 | 11 月为 18 |
| >150 行函数 | 26 | `fn_scan` | 最大 378 行（另有 ~1,140 行函数漏报） |
| 层间 import 边 | 见 §3.1 | 脚本 | 不含生成物 |
| 循环依赖（文件级 SCC） | 2（core↔domain、data providers） | Tarjan | 另有生成物 l10n 循环 |
| feature 交叉 import | 0 | `check_layers` | 保持 |
| 测试用例 | 745 非 Golden + 18 Golden | 实测 | 全部通过 |
| 非 Golden 测试时间 | 6m20s（冷，Windows） | 实测 | 暖机基线待复测 |
| Golden 测试时间 | 2m51s（冷，Windows） | 实测 | 18 用例 / 20 张基准 |
| Golden 通过率 | 18/18（100%） | 实测 | 手动预览 43 张不在 CI |
| analyze | 0 issue，152.8s（冷） | 实测 | 暖机 51s（12-15 基线） |
| format | 518 文件 0 变更，7.0s | 实测 | — |
| 覆盖率（整体 / 手写 / domain） | 63.2% / 75.5% / 88.6% | `flutter test --coverage` + lcov 解析 | 2026-12-25 实测；历史 domain 94.5% 未复现；无阈值 |
| 重复率（启发式） | ~4.0% | 跨文件 6 行窗口 | 主要是 Flutter 布局样板，不是业务逻辑重复 |
| >100 行函数 | 76（>150 行 26，最大 378） | 脚本 + `fn_scan` | 另有 ~1,140 行函数漏报 |
| 单次提交修改文件数 | 中位数 7（全部）/ 7（仅 lib+test） | 最近 30 次提交 | 最大 141（文档提交）；12-15 基线为 18 |
| 依赖规模 | Flutter 25 直接 / 175 锁定；web 5+6；server 3 dev | `pubspec.yaml`/`pubspec.lock`/`package.json` | 57 个包可更新；无 dependabot |
| 许可声明覆盖 | 2 个 Flutter 包 + 音频/地球素材 | `THIRD_PARTY_NOTICES.md` 等 | journal 4 个字体无许可证文件 |
| 构建耗时 / 包体 / 运行时性能 | 未测 | — | 需在阶段二/四补测 |
| 典型任务阅读面（估算） | 日程 ~4.2k 行 / 旅记模板 ~5.7k 行 / 地球 ~2.5k 行 | 文件行数相加 | 估算，非实测 |
| 发布就绪度 | 图标默认、release debug 签名、无隐私清单、无崩溃上报、无发布流水线 | 人工核对 | 上架前必须清零 |
| AI Agent 任务成功率 / 回归缺陷数 | 无基线 | 需建立任务日志 | 建议阶段二起记录 |

---

## 10. 分阶段建议（已按复核结果排序）

- **阶段二（目标架构设计）**：产出 `docs/architecture.md`、`docs/README.md`、模块边界与契约文档、测试分层方案、Agent 开发规范、ADR 模板；不写业务代码。
- **阶段三（优先级规划）**：把 §6 的 P0/P1/P2 排成可独立验证的小批次（每批 1 个模块/1 个问题，附验收命令）。
- **阶段四（分模块实施）**：建议顺序：
  1. **文档/索引/过期修正**（P0-1，纯文档，零风险）
  2. **CI 补齐 web/server/tools + 数据契约**（P0-2 / P1-6，只加门禁）
  3. **`data` 循环修复 + `main.dart` 收敛**（P1-2 / P1-4，小步）
  4. **`core ↔ domain` 归位**（P1-1，按文件小步，allowlist 清零）
  5. **测试分层**（manual tag、覆盖率 ratchet、跨端契约、integration 冒烟、golden 失败产物路径）（P1-5）
  6. **热点拆分**：map 簇 → departure_config_sheet → explore_view → party 两视图 → store_view → bottom_nav；**同时**拆 `journal_layout_engine` 的 1,140 行函数（P1-3）
  7. **发布就绪度**（P1-9：图标、签名、隐私清单、错误边界、release 构建）
  8. **`route_proxy` 止损/加固 + tools/docs 卫生**（P1-7 / P1-8）
  9. **P2/P3**：schedule/journal UI/globe/onboarding 拆分、README、`run_gates` 跨平台、`.vscode` 排除、资产优化
- **阶段五（验收）**：每批执行 `dart run tool/check_layers.dart`、`flutter analyze`、`dart format --set-exit-if-changed`、相关测试 + 全量非 Golden + Golden；对比 §9 指标。

---

## 11. 决策记录（2026-12-25 确认）

| 问题 | 决策 | 理由 |
|---|---|---|
| 执行顺序 | 先文档/CI 门禁，再代码搬迁 | 低风险、先让 Agent 有可信地图与安全网 |
| `date_key` / `format` 归属 | 迁 `domain/support/` | 纯函数；无 core 文件 import 它们；data/features/shared 都可 import domain |
| `AppLocalePref` 归属 | 迁 `core/l10n/app_locale_pref.dart`（纯 Dart） | 避免 `app_locale.dart` 依赖 domain；避免 data→shared 上行依赖；domain→core 仅 1 条向下依赖 |
| `overlay_controller` 归属 | 迁 `shared/overlay/`（连同 `overlay_motion.dart`） | 跨 feature UI 状态；不改 `AppOverlay` 载荷；features 可 import shared |
| `notification_service*` 归属 | 迁 `shared/notifications/` | 依赖 domain；若迁 data 会违反规则 9；features 可 import shared |
| `web/` 冻结期 CI | 允许加 typecheck/build/数据同步校验，不改功能 | 防数据漂移，成本低 |
| `docs/globe-baseline` 75 MB | 暂不迁 LFS | 75 MB 可接受；LFS 增加克隆/CI 复杂度；后续基线压缩/归档 |
| 阶段二产出 | 先产出目标架构文档 + ADR + 模块/契约文档，再进入代码批次 | 与「先文档」一致 |

### 仍需产品决策（不阻塞阶段二）
1. **上架时间表**：若 1–2 个月内提交商店，P1-9（发布就绪度）升为 P0，优先于大文件拆分。
2. **自定义路线 / route_proxy 排期**：若近期不做，直接关闭 Worker；若要做，先加固 + 自定义域名 + 接线。

---

## 12. 执行前后对比（通俗版）

> 用非技术语言说明：这份文档执行完后，日常开发会变成什么样。

| 场景 | 执行前（现在） | 执行后 |
|---|---|---|
| 新同事/新 Agent 接手 | 先翻 38 个文档，发现 README 还写着已删除的 WebView 方案；不知道哪份是现行规范 | 打开 `docs/README.md` 就知道「现行/历史/归档」；`docs/architecture.md` 一张图讲清模块与依赖；每个模块有 20–40 行说明 |
| 改一个旅记模板 | 在 2,258 行引擎里找 1,140 行的大函数，改完不确定影响哪些模板 | 9 个模板各一个文件，改哪个看哪个；布局测试 + golden 兜底 |
| 改日程编辑面板 | 在 1,733 行文件里改 378 行的 `build()`，还要读 1,698 行网格 | 编辑面板按区块拆成有名字的 section widget；改「提醒」只看提醒区块 |
| 改地图图层 | `trail_map` 是 740 行 + 6 个 part，图层装配 189 行，最常改也最容易碰坏 | 按图层组拆开，`shared/map/README.md` 列清 part 职责；golden 保护视觉 |
| 改数据/改 web | 改完只能人工对比 Flutter 与 web 的数据；CI 不管 web/server | CI 自动跑 `sync-data` 并检查 diff；web 至少过 typecheck/build；数据漂移当场报错 |
| 改完验证 | 全量 745 用例 6m20s；不知道哪些测试相关；3 个手动预览测试还「假装通过」 | 每个模块有「改 X 跑哪些测试」清单；手动测试明确标记不混进 CI；domain 覆盖率只升不降；跨端契约有测试 |
| 分层规则 | `core` 和 `domain` 互相依赖，规则 11 永久豁免 5 个文件 | `core` 真正成为叶子层，豁免清零；依赖图无环，Agent 可以放心只读一个方向 |
| 发布上架 | 图标还是 Flutter 默认 logo；Android release 用 debug 签名；线上崩溃看不到 | 图标/签名/隐私清单/错误边界/发布构建全部就位，上架不被卡 |
| 线上服务 | route_proxy 已部署但没人用，CORS 全开、无限流 | 先关开关止损；等自定义路线排期再加固、接线、绑自定义域名 |
| 文档/脚本找东西 | 41 个 tools 脚本不知道哪个现行；4 个被引用的脚本不存在 | `tools/README.md` 按用途分组并标注现行/一次性；缺失引用清理 |
| 非 Windows 机器开发 | `run_gates.mjs` 只能在 Windows 跑 | 跨平台可跑；Agent 在 Linux/macOS 也能一键验证 |
| 搜索代码 | 搜索经常命中 28k 行生成 l10n 和 11k 行 drift 生成代码 | IDE/Agent 搜索默认排除生成物，命中更准 |

**一句话总结**：执行前，项目「骨架好但地图过期、路标不清、安全网只罩住一半」；执行后，项目变成「一张可信地图 + 每个模块小而清楚 + 改哪都有对应测试和 CI 兜底 + 上架和线上服务没有明显坑」，人和 AI Agent 都能用更少的上下文、更少的改动、更低的风险完成需求。

---

## 13. Golden 清理评估（2026-12-25 补充）

**问题**：做完优化后，能不能清理一部分 golden，降低编译/检查时间？

**实测**：
- CI golden job：5 个 `@Tags('golden')` 文件、18 个用例、20 张基准；冷编译 2m51s（其中测试执行约 49s，其余是编译 App 代码）。
- 非 Golden 全量：745 个用例、6m20s（冷）；3 个 `JOURNAL_*` 手动预览测试也在其中编译，但默认直接 return（空跑）。
- 63 张 PNG 中：20 张是 CI 基准（`test/golden/goldens` 17 + `passport-golden` 3）；43 张是手动预览/证据图（`journal-evidence` 2.2 MB、`journal-preview` 1.5 MB、`journal-screen-preview` 0.7 MB，共约 4.4 MB）。

**结论**：
1. **不建议为了省时间删 CI golden**。20 张基准覆盖不同屏幕/状态/语言（探索、档案、日程 7 态、海拔剖面、海报、护照 3 态、地球交接），删掉省不到编译时间——编译成本在 App 代码，不在 golden 数量；测试执行只占 49s。删了是用视觉回归风险换几十秒，不划算。
2. **可以清理的是手动预览/证据资产**：把 3 个 `JOURNAL_*` 测试打 `@Tags(['manual'])`（或移到 `test/manual/`），CI 默认 `--exclude-tags golden,manual`，消除「空跑通过」的假绿；43 张手动 PNG 若不再需要可删除，或移到 `docs/` 作为验收证据（省约 4.4 MB，不影响编译）。
3. **真正省 CI 时间的手段**（不牺牲覆盖）：
   - golden job 按 UI 路径触发（`lib/features/**/ui/**`、`lib/core/theme/**`、`lib/shared/**`、`test/golden/**`、`test/features/journal/passport_golden_test.dart`），或只在 main / 带 `golden` label 的 PR 跑；
   - 加 `concurrency` 取消旧运行；
   - build-web/android/ios 只在 main 或带 `build` label 的 PR 跑；
   - 非 Golden 全量保留在提交前/CI，不靠删测试降时间。
4. 若未来 golden 数量继续增长，再按 feature 拆 job/分组并行，而不是删除。

## 14. 本次文档落地（2026-12-25）

- 新增 [architecture.md](architecture.md)：唯一现行架构文档（分层规则、模块清单、依赖图、关键契约、改动指南、维护规则）。
- 新增 [README.md](README.md)：文档地图（现行 / 历史 / 快照 / 按任务找文档）。
- 更新 `AGENTS.md`：改边界/依赖/公共接口前先读 `docs/architecture.md`，改完同步更新；补搜索排除生成物、golden 手动测试、非 Windows 验证、web/server/tools 验证命令。
- 修正过期引用：`focustrail_flutter/README.md`（WebView 已下线、schema v11、测试基线）、`lib/features/explore/README.md`（`src/components`、`data/providers.dart`）、`docs/启动指令.md`（去硬编码路径）、`docs/review/code-review.md`（标注历史快照）。

---

## 15. 依赖与许可（v1.2 补充）

### 15.1 依赖规模

| 子项目 | 运行时依赖 | 开发依赖 | 锁定/说明 |
|---|---|---|---|
| `focustrail_flutter/` | 25 个直接依赖（`pubspec.yaml`） | — | `pubspec.lock` 共 175 个包；`flutter pub get` 提示 57 个包有更新；无 dependabot，CI 不跑 `pub outdated` |
| `web/` | 5（`maplibre-gl`、`next`、`react`、`react-dom`、`zustand`） | 6（`@types/*`、`puppeteer-core`、`typescript`、`wrangler`） | 版本多为 `^` 范围；无 lockfile 校验说明 |
| `server/route_proxy/` | 0（Workers 运行时） | 3（`@cloudflare/workers-types`、`typescript`、`wrangler`） | 无测试脚本 |
| 根 `package.json` | `puppeteer-core` | — | 仅截图脚本使用 |
| `tools/scene-renderer/` | — | — | `test` 脚本是占位 `exit 1` |

### 15.2 许可与署名

- `focustrail_flutter/THIRD_PARTY_NOTICES.md` 只列了 **2 个** Flutter 包：`shadcn_ui`（MIT）、`lucide_icons_flutter`（ISC），加上音频素材（Blanket / Moodist，逐条见 `assets/audio/CREDITS.md`）。175 个锁定包的许可证未逐一登记。
- `assets/fonts/` 有 5 份 OFL 文本（JetBrainsMono、NotoSansSC、NotoSerifSC、PlayfairDisplay、PlusJakartaSans），覆盖该目录 9 个字体文件（Noto JP/TC 子集由 Noto OFL 覆盖）。
- `assets/journal/fonts/` 的 4 个字体（`NotoSerifSC.ttf`、`MaShanZheng.ttf`、`ZCOOLKuaiLe.ttf`、`ZCOOLXiaoWei.ttf`）**没有许可证文件**；其中 ZCOOL / MaShanZheng 为 OFL，需补文本与署名。
- `assets/globe/ATTRIBUTION.md` 与 `assets/audio/CREDITS.md` 较完整。
- 风险：应用商店/分发合规；建议阶段二补「依赖许可清单」脚本（扫描 `pubspec.lock` + `package-lock`）并补齐 journal 字体 OFL。

---

## 16. 配置与环境变量（v1.2 补充）

### 16.1 编译期开关（`--dart-define`）

| 变量 | 用途 | 默认 |
|---|---|---|
| `I18N_PSEUDO` | 伪语言（zh_XA）开关 | 关 |
| `A7_PROBE` | 地球 A7 探针 | 关 |
| `EXPLORE_CINEMATIC_V1` | 探索页电影感实验 | 关 |
| `MAP_STYLE_FAMILY` | 地图样式族 | 默认族 |
| `APP_VERSION` | 版本注入 | 未设置 |
| `JOURNAL_PREVIEW` / `JOURNAL_SCREEN_PREVIEW` / `JOURNAL_EVIDENCE` | 3 个手动截图/证据测试门控 | 关 |

### 16.2 运行期环境变量

| 变量 | 位置 | 说明 |
|---|---|---|
| `FOCUSTRAIL_FLUTTER_SDK` / `FLUTTER_BIN` / `DART_BIN` | `tool/use-flutter.*`、`run_gates.mjs` | 固定 Flutter 3.47.9 SDK |
| `ORS_API_KEY` | `server/route_proxy` Worker Secret | 不进仓库 |
| `FEATURE_ENABLED` | `server/route_proxy/wrangler.toml` | **被注释**，代码默认开启；关闭后 `/v1/*` 返回 `feature_disabled` |
| `NEXT_PUBLIC_TRACK_ENDPOINT` / `NEXT_PUBLIC_CF_ANALYTICS_TOKEN` | `web/` | 埋点端点/CF Analytics |
| 截图/度量脚本 env | `tools/` | 一批一次性脚本变量 |

- 仓库无 `.env` 文件；无集中配置文档；变量散落在 `AGENTS.md`、`tool/`、`wrangler.toml`、`web/` 与 `--dart-define` 调用处。
- `web/next.config.mjs` 为 `output: 'export'` 静态导出，无 `headers()`/CSP；`web/public/_headers` 不存在。
- 风险：新环境配置靠口口相传；`FEATURE_ENABLED` 默认开启与「先止损」决策不一致。

---

## 17. 数据模型与持久化（v1.2 补充）

### 17.1 drift schema v11（12 张表）

| 表 | 主键 | 关键列 | 用途 |
|---|---|---|---|
| `app_settings` | `id`（单行=1） | theme、mapStyle、convertRate、dailyGoalMinutes、graceSeconds、lockScreenCountsAsDistraction、focusModeSync、scheduleEnabled、animationQuality、nickname、cloudSyncedEmail、lastSyncedAt、screenAlwaysOn、locale | 用户设置 |
| `app_state` | `id`（单行=1） | hasSeenOnboarding、isPro、streakDays、lastActiveDate、lastTagId、lastTimerMode、activeFocusSnapshot(JSON)、planStartedJson、seededAt | 应用级状态与专注快照 |
| `focus_sessions` | `id` | trekId、routeId、startedAt、endedAt、effectiveSeconds、metersEarned、pauseSeconds、distractSeconds、distractCount、convertRate、tagId、planOccurrenceId、timerMode、plannedSeconds | 专注会话记录 |
| `focus_tags` | `id` | name、iconKey、colorKey、isCustom、sortOrder、archivedAt | 专注标签 |
| `journal_claimed_achievements` | `achievementId` | claimedAtMs | 手账成就领取 |
| `journal_creative_stats` | `id`（单行） | remixCount、usedTemplateIdsJson、strokeCountTotal、stickerAddCount、frameChangeCount、exportCount | 创作统计 |
| `journal_draft` | `id` | editingPageId、isDirty、tripId、tripSnapshotJson、templateId、styleVariant、paperStyle、fontStyle、elementsJson、strokesJson、savedAtMs | 手账草稿 |
| `journal_pages` | `id` | tripId、tripTitle、location、dateLabel、templateId、styleVariant、tripSnapshotJson、paperStyle、fontStyle、elementsJson、strokesJson、savedAtMs、updatedAtMs | 手账成品页 |
| `plan_items` | `id` | title、notes、tagId、startDate、startMinute、durationMinutes、repeatFrequency、repeatWeekdays、endDate、reminderMinutesBefore、enabled、createdAt | 日程项/重复规则 |
| `plan_occurrence_overrides` | `itemId + originalDate` | scheduledDate、startMinute、durationMinutes、title、tagId、reminderMinutesBefore、skippedAt、completionOverride、completionChangedAt、deletedAt、updatedAt | 单次覆盖/跳过/完成 |
| `treks` | `id` | routeId、status、walkedMeters、focusSecondsTotal、distractionCount、abandonCount、startedAt、updatedAt、finishedAt、hitMilestoneIndices | 旅程进度 |
| `unlocked_routes` | `routeId` | — | 已解锁路线（IAP demo 也写这里） |

- **索引**：只有 3 个——`idx_focus_sessions_ended_at`、`idx_plan_items_tag_id`、`idx_plan_overrides_item_id`。`journal_pages(tripId)`、`treks(routeId/status)`、`focus_sessions(routeId/tagId)` 等常见过滤无显式索引（当前数据量小，暂不构成瓶颈，但需在数据增长前评估）。
- **迁移链**：v1→v11；v11 直接 DROP 旧表（注释称开发阶段无旧数据）；升级前自动备份 `focustrail.v{from}.bak`，保留 2 份。
- **数据库文件**：`focustrail.sqlite`；无加密；启动/升级未跑 `PRAGMA quick_check`。
- **内容 JSON（`assets/data/`）**：`routes`（36 条）、`trail_landmarks`（21 条）、`narratives`、`focus_tags`、`dayparts`、`narrative_generic`、`route_search_index`、`content_meta`；覆盖层 locale 为 `en` / `ja` / `zh_Hant`（另有 `zh_XA` 伪语言）。
- **web 本地存储（localStorage）**：`ft.attribution.v1`、`ft.completedRoutes.v1`、`ft.focusDraft.v1`、`ft.focusHistory.v1`、`ft.focusResult.v1`、`ft.routeProgress.v1`、`ft.totalMeters.v1`；`providers_web` 为内存态、不持久化（预览盲区）。

---

## 18. API 与跨端契约（v1.2 补充）

### 18.1 Provider 清单

| 文件 | 定义数 | 说明 |
|---|---|---|
| `lib/data/providers_io.dart` | 26 | drift DB、11 个 repository、`IoFocusStore`、通知/时钟等 io 实现 |
| `lib/data/providers_web.dart` | 21 | 内存 store 与 web 适配 |
| `lib/data/derived_providers.dart` | 4 | 派生状态（treks 等） |
| 合计 | **51** | 入口统一为 `lib/data/providers.dart`（条件导出 io/web） |

### 18.2 覆盖层契约（`AppOverlay`）

10 个具体类型（`lib/core/overlay/overlay_controller.dart`）：`RouteDetailOverlay`、`DepartureConfigOverlay`、`PartyCreateOverlay`、`PartyWaitingOverlay`、`FocusSessionOverlay`、`PartySettleOverlay`、`SettlementOverlay`、`TrekReportOverlay`、`StoreOverlay`、`SettingsOverlay`。覆盖层不注册路由，由 `OverlayController` 栈 + `OverlayStage` 四相位（entering/active/exiting/covered）管理。

### 18.3 route_proxy API

- 端点：`GET /health`、`POST /v1/plan`、`POST /v1/geocode`、`POST /v1/reverse-geocode`。
- 错误码：`feature_disabled`、`invalid_request`、`not_found`、`provider_unavailable`、`route_too_long`、`same_point`、`no_path`、`offline`、`timeout`、`rate_limited`、`quota_exhausted`、`no_walkable_network`。
- 请求体上限 8192；CORS `*`；无限流/鉴权/缓存；无 API 契约测试；**已部署但无客户端调用**（`workers.dev` 大陆不可直连）。

### 18.4 平台条件导出与共享组件契约

- 条件导出 4 处：`screen_awake`、`providers`、`a7_probe`、`map_runtime`（io/web/stub）。
- `TrailMap`（`lib/shared/map/trail_map.dart`）构造参数约 30 个：`mode`、`theme`、`routes`、`route`、`landmarks`、`walkedMeters`、`completedRouteIds`、`selectedRouteId`、`focusTarget`、`focusBounds`、回调、`controls`、`teammates`、`minZoom`、`jumpTarget` 等；探索页与专注页共用同一引擎。

### 18.5 Flutter ↔ web 数据契约（实测漂移）

- `web/lib/data/` 6 个 JSON：`routes.json`、`trail_landmarks.json`、`narrative_segments.json`、`achievements.json`、`encounters.json`、`planet-tiles.json`。
- 与 Flutter `assets/data/` 对比：`routes.json` **DIFF**、`trail_landmarks.json` **DIFF**；`narrative_segments.json` 一致；后 3 个在 Flutter 侧无同名文件（`planet-tiles.json` 仍被 `web/lib/map-style.ts` 等引用；`achievements.json`、`encounters.json` 无代码引用）。
- Flutter 侧已有内容契约：`test/data/catalog_test.dart`（4 locale 全量加载 + `validateOrThrow`）、`test/data/content_overlay_test.dart`（覆盖层合并）；缺 Flutter↔web 同步契约与 route_proxy API 契约。

---

## 19. 并发、异步与一致性（v1.2 补充）

### 19.1 规模统计（`lib/` 手写代码）

| 原语 | 数量 | 备注 |
|---|---|---|
| `Timer` / `Timer.periodic` | 19 / 5 | 含 home 3.6s、trek_report 60ms、undo 5s、toast 等 |
| `StreamSubscription` | 1 | 订阅面很窄 |
| `unawaited` | 43 | 多数为 fire-and-forget 持久化/日志 |
| `Future.wait` | 1 | 并行等待很少 |
| `transaction` | 14 | 集中在 repository/store |
| `Isolate` | 0 | 重计算（布局引擎、统计）都在 UI isolate |
| `Ticker` / `AnimationController` | 32 / 42 | 动画驱动多 |
| `addPostFrameCallback` | 14 | 布局后回调 |
| `ref.onDispose` | 6 | 资源释放点偏少（对照 19 个 Timer） |

### 19.2 一致性与风险点

- `focus_session_controller`：ticker + toast timer；快照保存为 `unawaited(_store.saveSnapshot(snapshot).catchError((Object _) {}))`——**错误被吞**，写失败无感知。
- `journal_studio_controller`：`_draftTimer` + `_draftWrite` 串行化草稿写入，避免并发覆盖（好）。
- `io_focus_store.updateSettings`：get→save 读改写，**无事务**；并发调用可能丢更新。
- `deleteFocusTag`：多步操作无事务，中途失败会留下半完成状态。
- `TrekRepository.replaceAll`、`AppStateRepository.update`：在事务内（好）。
- `PlanReminderCoordinator`：已按 `planStartedSignature` / 快照非空 `select` 收窄监听，串行 `_tail` 并 `catchError`（好，A3-schedule-01/02 已修）。
- `ScheduleUndoController`：5 秒 `Timer` 自动清除，新命令覆盖旧命令。
- 风险：快照静默失败、设置读改写竞态、标签删除半完成；无 Isolate 意味着大数据量下布局/统计可能卡 UI。

---

## 20. 性能与缓存（v1.2 补充）

- **缓存**：`CatalogRepository` 按 locale 内存缓存；无其他显式缓存层。
- **地球纹理分档**：high ≈ 105 MiB / medium ≈ 33 MiB / low ≈ 10 MiB（按设备档位选择）。
- **已知重建热点**：
  - `features/home/ui/home_view.dart`：3.6 秒 `Timer.periodic` 调 `setState` 重建整页（A3-home-01 仍在）。
  - `features/archive/ui/trek_report_view.dart`：60ms `Timer` 重放 60 步。
- **Widget 重建面**：`setState` 130 处、`.select(` 46 处、`AnimatedBuilder` 30 处、`RepaintBoundary` 13 处、`precacheImage` 2 处；无 `ImageCache` 配置。
- **`compute(` 5 处**是业务方法名，不是 Flutter `compute`；全仓无后台 isolate 计算。
- **资产体积**：`assets/` 96 MB——journal 41 MB（`NotoSerifSC.ttf` 24 MB）、images 24 MB、audio 18 MB、fonts 6.6 MB、globe 5.4 MB。
- **未测**：构建耗时、包体大小、运行时帧率/内存、冷启动时间均无实测数据；无 benchmark/性能回归测试。

---

## 21. 日志、异常与监控（v1.2 补充）

- **日志**：`lib/` 43 处 `print/debugPrint`——`journal_models` 11、`focus_extras` 8、`trail_map_layers` 3、`journal_layout_engine` 3、`notification_service_io` 3 等；无日志级别/统一封装。
- **异常处理**：71 个 `try {`、38 个 `catch`；多处 `catch` 静默吞错（如快照保存、通知降级）。
- **全局错误边界**：无 `FlutterError.onError`、无 `runZonedGuarded`、无 `PlatformDispatcher.onError`、无 Sentry/Crashlytics。
- **服务端日志**：`route_proxy` 有结构化日志（requestId、耗时、距离分桶、错误码，已脱敏）；`web/functions/api/track.js` 无字段/大小校验，CORS `*`，记录任意 JSON + UA + country/colo。
- **监控/指标**：无 metrics、无 tracing、无告警；无崩溃/错误看板。
- 风险：线上问题不可见；PII/日志注入风险（track.js）。

---

## 22. 部署、发布与回滚（v1.2 补充）

### 22.1 CI（`.github/workflows/flutter-ci.yml`）

5 个 job：`analyze-and-test`（ubuntu：format/analyze/i18n/content overlay/gen-l10n/pseudo/check_layers/`flutter test --coverage --exclude-tags golden`）、`golden-regression`（Windows）、`build-web`、`build-android`（debug APK）、`build-ios`（no codesign）。触发路径仅 `focustrail_flutter/**`、`tools/**`、workflow 自身；无 `concurrency`；无 dependabot。

### 22.2 部署方式

- **web**：`npm run deploy` = `wrangler pages deploy out --project-name focustrail-web`，**手动**；`prebuild` 依次跑 `sync-data`、`gen-assets`、`gen-fonts`、`gen-og`、`copy-worker`、`copy-audio`。
- **server**：`wrangler deploy`，**手动**；`FEATURE_ENABLED` 被注释（默认开启）；`ORS_API_KEY` 走 Worker Secret。
- **移动端**：Android release 使用 debug 签名（`android/app/build.gradle.kts:50-54`，带 TODO）；iOS 无 codesign；无 release AAB/IPA、无商店上传流水线。

### 22.3 回滚与恢复

- DB 升级前自动备份 `focustrail.v{from}.bak`（保留 2 份），但无恢复步骤文档。
- 无生产回滚 runbook；`docs/incident-2026-12-11-stale-buffer-recovery.md` 记录的是工作树恢复，不是生产回滚。
- 风险：无法上架；线上发布/回滚依赖个人记忆。

---

## 23. 安全、隐私、权限与内购（v1.2 补充）

### 23.1 平台权限与配置

| 平台 | 项 | 现状 |
|---|---|---|
| Android | 权限 | `INTERNET`、`POST_NOTIFICATIONS`、`RECEIVE_BOOT_COMPLETED`；无相机/麦克风/定位 |
| Android | 应用名 | `android:label="focustrail_flutter"`（与产品名不一致） |
| iOS | 权限文案 | `NSPhotoLibraryAddUsageDescription`（文案仍写「奇遇明信片」）、`NSMotionUsageDescription` |
| iOS | 显示名 | `FocusTrail` |
| iOS | 隐私清单 | 无 `PrivacyInfo.xcprivacy` |
| 通用 | Deep link | 无 |

### 23.2 隐私与合规

- web 有 `/privacy`、`/terms` 页面，文案写「网页体验版（当前仅服务海外与港澳台地区）」。
- 本地 DB 与备份未加密；无 `quick_check`。
- `route_proxy` CORS `*`、无限流、已部署但无客户端；`workers.dev` 大陆不可直连（`docs/review/route-spike-report.md`）。
- `track.js` CORS `*`、无字段/大小校验。
- 仓库无 `.env`、无明文密钥（`ORS_API_KEY` 走 Worker Secret）。

### 23.3 内购（IAP）

- 当前是**本地 demo**：`activateProDemo` / `restorePurchases` 只读写本地 `unlocked_routes`；`unlockRoute` 直接解锁；无 `in_app_purchase` 依赖。
- 风险：无法真实售卖/恢复购买；上架前需接真实 IAP 或明确免费策略。

---

## 24. 业务流程细化（v1.2 补充）

| feature | 入口 | 主流程 | 状态/数据 | 边界与异常 |
|---|---|---|---|---|
| home | 底部 Tab 1 | 今日条 → 旅程入口 → 推荐路线 → 成就；启动时恢复专注快照；3.6s quote timer | `app_state`、`treks`、`focus_sessions` | 快照恢复失败/空数据；整页定时重建 |
| explore | 底部 Tab 2 / 首页入口 | 3D 地球缩放越过 `handoffZoom` → 2D `TrailMap`；搜索/筛选 → 路线详情覆盖层 → 出发 | `routes`、`trail_landmarks`、`route_search_index` | 纹理分档内存；地球/2D 交接状态机 |
| schedule | 底部 Tab 3 | 日/三日/周网格 → 拖拽/编辑 → 重复系列 → 提醒重排 → 5s 撤销 | `plan_items`、`plan_occurrence_overrides`、`focus_sessions` | 专注中顺延提醒；已出发不提醒；串行重排 |
| journal | 底部 Tab 4 / 结算入口 | 手账本 → 工作室（模板/贴纸/画笔/文字）→ 护照墙 → 导出 PNG/相册/分享 | `journal_pages`、`journal_draft`、`journal_creative_stats`、`journal_claimed_achievements` | 草稿串行写入；布局引擎 9 模板；导出失败 |
| archive | 底部 Tab 5 | 专注分析、热力图、趋势、标签统计 → 旅程报告覆盖层 | `focus_sessions`、`treks`、`focus_tags` | 空数据；报告 60ms 重放 |
| focus_session | 路线详情/日程/首页 | 出发配置（标签/倒计时/预设/混音/防分心）→ 计时 → 地图/音频/里程碑 → 结算 | `activeFocusSnapshot`、`focus_sessions`、`treks` | 快照保存吞错；音频启动失败降级；后台/锁屏 |
| settlement | 专注结束 | 统计 → 明信片/海报 → 分享 → 保存到旅记 | `treks`、`focus_sessions` | 分享/相册权限；重复保存 |
| party | 出发配置/首页 | 创建 → 等待厅 → 合影结算；本地机器人 | `shared/party` 内存态 | 无真实联机；等待超时 |
| onboarding | 首启 | 7 屏引导 → `seedIfEmpty` 铺底 | `app_state.hasSeenOnboarding`、`seeded_at` | 中途退出；重复 seed |
| settings | 首页/设置覆盖层 | 外观/语言/专注/日程/数据/危险操作 | `app_settings`、`app_state` | 读改写无事务；危险操作确认 |
| store | 路线详情/设置 | 解锁路线 / Pro demo / 恢复购买 | `unlocked_routes`、`app_state.isPro` | 本地 demo，无真实支付 |

---

## 25. 量化指标补充（v1.2 补充）

| 指标 | 实测值 | 口径/说明 |
|---|---|---|
| 重复率（启发式） | ~4.0% | 跨文件 6 行窗口；主要是 Flutter 布局样板，不是业务逻辑重复 |
| 函数 >100 行 | 76 个 | 其中 >150 行 26 个，最大 378 行；另有 ~1,140 行函数被启发式漏报 |
| 最近 30 次提交修改文件数 | 中位数 7（全部）/ 7（仅 lib+test） | 最大 141（文档提交） |
| 覆盖率（2026-12-25） | 整体 63.2% / 手写 75.5% / domain 88.6% | 745 用例全绿，6m21.6s；lcov 363 文件；domain 历史 94.5% 未复现 |
| domain 低覆盖文件 | `settlement_result` 3.7%、`trail_moment` 4.3%、`plan_occurrence_override` 24.4%、`plan_item` 31.3%、`plan_occurrence` 55.7%、`recurrence_rule` 62.7%、`journal_stats_aggregator` 71.9%、`focus_timer_engine` 75.9% | 多为纯数据模型/构造器；服务层覆盖较高 |
| 分层覆盖率 | app 92.1% / core 83.2% / features 75.7% / data 66.9%（不含 `.g.dart`）/ shared 49.4% / l10n 生成物 31.1% | 同上 |
| 依赖 | Flutter 25 直接 / 175 锁定；web 5+6；server 3 dev | 57 个 Flutter 包可更新 |
| 未测项 | 构建耗时、包体大小、运行时帧率/内存、冷启动、Agent 任务成功率、回归缺陷数 | 需阶段二/四建立基线 |

---

## 26. v1.2 新增问题与优先级调整

| 新发现 | 证据 | 优先级 | 归并到 |
|---|---|---|---|
| 第三方许可声明不全（仅 2 包；journal 4 字体无 OFL） | `THIRD_PARTY_NOTICES.md`、`assets/journal/fonts/` | P1（上架前） | P1-9 发布就绪度 |
| IAP 为本地 demo | `store_controller.dart`、`unlock_repository.dart` | P1（上架前） | P1-9 |
| 无全局错误边界/崩溃上报/监控 | `lib/`、CI | P1 | P1-9 |
| 并发一致性：快照保存吞错、`updateSettings` 读改写无事务、`deleteFocusTag` 多步无事务 | `focus_session_controller`、`io_focus_store` | P1 | 新增 P1-10（数据一致性） |
| home 3.6s 整页重建 | `home_view.dart` | P1 | 新增 P1-11（性能热点） |
| Flutter↔web 数据漂移（routes/landmarks DIFF） | `web/lib/data/` | P1 | P1-6 |
| Android label `focustrail_flutter`、iOS 相册文案过期 | `AndroidManifest.xml`、`Info.plist` | P1（上架前） | P1-9 |
| 无生产回滚 runbook | `docs/` | P2 | P1-8 / 新增运维文档 |
| `tools/geo.test.mjs` 已失效（引用已删除的 `src/utils/geo.ts`） | `tools/geo.test.mjs` | P2 | P1-8 |
| web 无安全头/CSP；`track.js` 无校验 | `next.config.mjs`、`track.js` | P2 | P2-6 |
| 配置/env 分散无文档；`FEATURE_ENABLED` 默认开 | `wrangler.toml`、`--dart-define` | P2 | P1-7 |
| 数据模型索引不足、DB 未加密、无 `quick_check` | `app_database.dart` | P2 | 新增 P2-12（数据层） |
| 无 Isolate、无 ImageCache 配置、无性能基准 | `lib/` | P2 | 新增 P1-11 |
| 无 metrics/tracing/告警 | 全仓 | P2 | P1-9 |
| `tools/scene-renderer` test 占位 `exit 1` | `tools/scene-renderer/package.json` | P3 | P1-8 |
| 无 dependabot / `pub outdated` 评审 | CI | P3 | CI 效率 |

**优先级调整建议**：
- 若 1–2 个月内上架，P1-9 扩展为「发布就绪度 + 合规包」：图标、签名、隐私清单、错误边界/监控、IAP、许可清单、Android label、iOS 文案、回滚 runbook。
- P1-6 扩展为「跨端数据契约 + 漂移修复」：先修 `routes.json` / `trail_landmarks.json` 漂移，再加 CI diff。
- 新增 P1-10（数据一致性）与 P1-11（性能热点）排在热点拆分之前或并行，因为改动小、收益直接。

---

## 27. 阶段一完成度与边界（v1.2 收口）

### 27.1 什么叫「完整的阶段一报告」

阶段一的定义是**只读审计 + 基线 + 问题/债务/优先级 + 分阶段建议**，不写业务代码、不做重构。一份完整的阶段一报告至少应覆盖：

1. **架构总览**：仓库形态、分层、模块清单、依赖图、循环依赖、扇入/扇出。
2. **核心流程**：启动装配、主用户链路、数据流、覆盖层状态机、各 feature 细流程。
3. **测试体系**：分层、规模、耗时、覆盖率、CI 门禁、缺口。
4. **问题与债务**：分级问题清单、技术债务表、优先级与验收口径。
5. **工程与合规面**：依赖/许可、配置/env、数据模型、API/契约、并发/一致性、性能/缓存、日志/监控、部署/回滚、安全/隐私/权限/IAP。
6. **量化基线**：规模、churn、重复率、函数规模、覆盖率、未测项。
7. **决策与路线**：已确认决策、待产品决策、分阶段建议、Agent 工程闭环。

v1.2 已覆盖以上 7 项（v1.1 缺第 5 项的大部分与第 6 项的部分），因此可以称为**完整的阶段一报告**。

### 27.2 补齐 11 项后是不是「全阶段报告」

**不是。** 补齐 11 项只是让「阶段一」完整，不等于阶段二–五完成：

| 阶段 | 内容 | 当前状态 |
|---|---|---|
| 阶段一 | 只读审计、基线、问题/债务/优先级、分阶段建议 | ✅ v1.2 完整 |
| 阶段二 | 目标架构设计、ADR、模块/契约文档、测试分层方案、Agent 规范 | ⏳ 仅产出 `docs/architecture.md`、`docs/README.md` 初稿；ADR/模块/契约文档未做 |
| 阶段三 | 把 P0/P1/P2 排成可独立验证的小批次（含验收命令） | ⏳ 未做 |
| 阶段四 | 分模块实施（文档/CI/搬迁/拆分/发布就绪度等） | ⏳ 未执行（用户明确先不执行修复） |
| 阶段五 | 每批验收与指标对比 | ⏳ 未开始 |

### 27.3 本报告仍未覆盖/未测的内容

- 构建耗时、包体大小、运行时帧率/内存、冷启动时间。
- 真机/模拟器集成测试、持久化与迁移的真机验证。
- 商店合规逐项核对（隐私清单、IAP、许可、年龄分级等）。
- 175 个 Flutter 包的逐包许可证清单。
- web 运行时行为与浏览器兼容性；route_proxy 线上配额/日志实测。
- AI Agent 任务成功率、回归缺陷数（需建立任务日志后才有基线）。

### 27.4 下一步

1. **阶段二**：补 ADR 模板与首批 ADR（overlay 不进路由、i18n 生成物入库、web 冻结、TrailMap 统一引擎、core↔domain 搬迁方案）；补模块 README 与契约文档（provider/overlay/data schema/TrailMap 参数）。
2. **阶段三**：按 §10 与 §26 排批次，每批写清改动范围、验收命令、回滚方式。
3. **阶段四**：从纯文档/CI 门禁开始，再进入代码搬迁与拆分；每批跑 §9 指标对比。

