# 测试分层与验证方案（现行）

> 基线：`1a341fa`（2026-12-25）。相关：[architecture.md](architecture.md) §7、[ADR-0009](decisions/0009-coverage-strategy.md)、[ADR-0010](decisions/0010-test-layering-manual-tag.md)、[dev-iteration-speed-plan.md](dev-iteration-speed-plan.md)、[dx-baseline.md](dx-baseline.md)。
> 本文是测试分层、测试选择、覆盖率、golden 与失败产物的现行口径；历史计划只作参考。

## 1. 测试分层

| 层 | 目录 | 范围 | 运行方式 | 备注 |
|---|---|---|---|---|
| Unit（domain） | `test/domain/`（32 文件） | 纯 Dart 引擎/模型：结算、计时、进度、叙事、日程展开、统计、成就、布局引擎 | `flutter test test/domain` | 零 Flutter 依赖；最快 |
| Unit（data/core/shared） | `test/data/`（10）、`test/core/`（6）、`test/shared/`（10）、`test/theme/`（1） | DB/迁移、repository、store parity、内容契约、overlay controller、地图纯函数、party、poster | `flutter test test/data test/core test/shared test/theme` | 内容契约已有 `catalog_test` / `content_overlay_test` |
| Widget/流程（features） | `test/features/`（49 + 1 harness） | 局部 widget 与整 App 流程；14 个文件用 `pumpSeededApp`，25 个用局部 `pumpWidget` | `flutter test test/features/<name>` | 整 App 流程是主要耗时来源 |
| App 壳 | `test/app/`（5） | 路由、shell、overlay stage、locale、notification bootstrap、onboarding host | `flutter test test/app` | — |
| Contract | `test/data/` + `tools/check_web_data.mjs` | Flutter 内容契约 + 跨端数据契约（B2）；route_proxy API 契约待补（B10b） | 见 §3 | 不重复造 Flutter 内容契约 |
| Golden | `test/golden/`（4）+ `test/features/journal/passport_golden_test.dart` | 视觉基准（Windows 参考环境） | `flutter test --tags golden` | CI 5 文件 / 19 用例 / 21 张基准 |
| Integration | `integration_test/`（1 文件，B5d） | 首启 seed→首页→探索→出发→专注→结算→保存旅记→重启恢复 | `flutter test integration_test/app_smoke_test.dart -d <device>`；无设备降级 `-d flutter-tester` | 文件 SQLite 跨重启持久化已覆盖；真机待复跑 |
| Manual | `test/features/journal/journal_{visual_preview,screen_preview,evidence_capture}_test.dart` | 截图/证据工具，默认空跑 | `flutter test --tags manual --dart-define=JOURNAL_*=true` | 已打 `manual` tag，CI 排除 |

- 规模（2026-12-25 实测）：128 个 dart 测试文件（含 helpers/support/fixtures）；非 Golden **745 passed**（6m20s 冷，Windows）；Golden **18 passed**（2m51s 冷，Windows）。
- 静态门禁：`flutter analyze` 0 issue（冷 152.8s）；`dart format --set-exit-if-changed` 518 文件 0 变更（7.0s）；`dart run tool/check_layers.dart` ok；`fn_scan` 26 个函数 >150 行（告警不阻断）。

## 2. 测试选择映射（改 X 跑哪些测试）

> 不启用启发式 `--changed`；CI 始终全量兜底。本地 `--changed` 采用 [ADR-0012](decisions/0012-incremental-gate-strategy.md) 的确定性选测：`focustrail_flutter/tool/changed_tests.mjs` 内显式「路径 → 下表映射行」规则并集 ∪ import/part 反向依赖闭包（含 `test/helpers` 闭包），排除 golden/manual 标签，按 **40% 文件 / 35% 用例**双封顶回退全量；未命中规则或改动 `pubspec.yaml`/`focustrail_flutter/tool/**` 一律回退全量。选测理由写入 `gates_log/.changed-selection.json`，支持 `--changed-from <git-ref>` 回放批次 diff。提交前按批次纪律跑全量非 Golden（L2）。

| 改动类型 | 先跑（相关） | 提交前 | 备注 |
|---|---|---|---|
| domain 纯逻辑/模型 | `flutter test test/domain/<相关>_test.dart` | `flutter test --exclude-tags golden` | 改共享模型/引擎跑全量 domain |
| data schema/迁移 | `flutter test test/data/database_test.dart test/data/focus_store_test.dart test/data/focus_store_parity_test.dart test/data/seed_test.dart` | 全量非 Golden | 迁移用例覆盖 v1→v11 |
| 内容 JSON/ARB | `dart run tool/i18n.dart`、`dart run tool/i18n.dart check-content`、`flutter gen-l10n`、`dart run tool/i18n.dart pseudo`；`flutter test test/data/catalog_test.dart test/data/content_overlay_test.dart test/features/i18n_overflow_test.dart` | 全量非 Golden + Golden（locale） | 生成物同提交；不手改 |
| provider/数据入口 | `flutter test test/data test/app` | 全量非 Golden | 跑 `check_layers` |
| overlay | `flutter test test/core/overlay_controller_test.dart test/app/overlay_stage_test.dart test/features/navigation_test.dart` | 全量非 Golden + Golden | 转场视觉 |
| map/globe | `flutter test test/shared/map test/features/explore/globe_*_test.dart test/features/explore/explore_flow_test.dart test/features/focus_session/focus_flow_test.dart` | 全量非 Golden + Golden | `globe_transition_golden_test`、`locale_golden_test`、`visual_baseline_test` |
| home | `flutter test test/features/home test/features/navigation_test.dart` | 全量非 Golden | 3.6s 定时重建见 B7 |
| explore | `flutter test test/features/explore test/shared/map test/data/catalog_test.dart` | 全量非 Golden + Golden | `locale_golden_test`、`globe_transition_golden_test` |
| schedule | `flutter test test/domain/recurrence_rule_test.dart test/domain/plan_occurrence_expander_test.dart test/domain/plan_item_split_test.dart test/domain/timeline_layout_test.dart test/domain/occurrence_packing_test.dart test/domain/quick_schedule_parser_test.dart test/domain/plan_reminder_planner_test.dart test/features/schedule test/app/notification_bootstrap_test.dart` | 全量非 Golden + Golden | `schedule_golden_test` |
| journal | `flutter test test/domain/journal_*_test.dart test/features/journal test/data/journal_repository_test.dart` | 全量非 Golden + Golden | `passport_golden_test`；3 个手动预览见 §4 |
| archive | `flutter test test/domain/archive_analytics_test.dart test/features/archive`；`dart run tool/check_layers.dart` | 全量非 Golden + Golden | 领域口径/widget 交互/模拟数据；`locale_golden_test` 的 archive 基准（四语言 + 2.0× 字号） |
| party | `flutter test test/features/party test/shared/party_*_test.dart test/domain/party_model_test.dart` | 全量非 Golden | 合影/队友标记 |
| focus_session | `flutter test test/features/focus_session test/domain/focus_timer_engine_test.dart test/domain/settlement_engine_test.dart test/domain/trek_progress_engine_test.dart test/data/focus_store_test.dart` | 全量非 Golden + Golden | 快照/结算链路 |
| settlement | `flutter test test/features/settlement test/domain/settlement_engine_test.dart test/shared/poster_actions_test.dart` | 全量非 Golden + Golden | 海报 `visual_baseline_test`（含漫游海报基准） |
| roam | `flutter test test/domain/roam_*_test.dart test/features/explore/explore_roam_flow_test.dart test/features/focus_session/roam_*_test.dart test/features/settlement/roam_*_test.dart test/features/archive/roam_trek_report_test.dart test/features/home/roam_home_finished_count_test.dart test/features/journal/roam_journal_studio_test.dart test/shared/painting/roam_poster_test.dart` | 全量非 Golden + Golden | 含离线 5/30/90 分钟生成与手账合成性能用例；`visual_baseline_test` 漫游海报 |
| settings | `flutter test test/features/settings test/data/focus_store_test.dart test/data/focus_tag_archive_test.dart test/app/app_locale_test.dart` | 全量非 Golden | 设置读改写见 B6 |
| store | `flutter test test/features/store test/data/focus_store_test.dart` | 全量非 Golden | IAP 为本地 demo |
| onboarding | `flutter test test/features/onboarding_flow_test.dart test/app/onboarding_host_test.dart test/data/seed_test.dart` | 全量非 Golden | — |
| app 壳/路由/主题 | `flutter test test/app test/features/navigation_test.dart test/core/widgets/bottom_nav_test.dart test/theme/design_tokens_test.dart` | 全量非 Golden + Golden | `locale_golden_test`、`visual_baseline_test` |
| web | `node tools/check_web_data.mjs`；`node web/scripts/sync-data.mjs && git diff --exit-code -- web/lib/data`；`cd web && npm ci && npx tsc --noEmit && npm run build` | 同上 + CI | 冻结期只跟随数据 |
| route_proxy | `cd server/route_proxy && npm ci && npx tsc --noEmit`；`node --test`（B10b 后） | CI（server-ci） | 止损/加固见 B10 |
| tools | `node --check tools/*.mjs tools/*.js` | CI（tools-ci） | 语法门禁；route_proxy 单测在 B10b 补 |
| CI/门禁 | `node tool/run_gates.mjs --skip-builds` | 全量 | 见 §7 |

## 3. 覆盖率基线（2026-12-28 实测）与 ratchet

测量命令：`cd focustrail_flutter && flutter test --coverage --exclude-tags golden,manual`（CI Ubuntu 1000 用例全绿，6m26s；本地冷编译更慢）。

| 口径 | 覆盖率 | 命中/可执行行 | 文件数 | 说明 |
|---|---|---|---|---|
| 整体 | **63.4%** | 36,262 / 57,171 | 477 | 含生成物；lcov 只统计被测试 import 的文件（477 个），真实整体略低 |
| 手写（剔除 `l10n/generated`、`*.g.dart`） | **77.1%** | 31,175 / 40,417 | 472 | — |
| domain | **91.6%** | 7,587 / 8,279 | 105 | 此刻的远方 P0/P1 新增模型与引擎已补测 |
| app | 92.9% | 770 / 829 | — | — |
| core | 89.7% | 1,073 / 1,196 | — | — |
| features | 75.7% | 17,868 / 23,593 | — | — |
| data | 40.9% | 3,911 / 9,571 | — | 含生成物 |
| shared | 54.6% | 2,155 / 3,950 | — | 地图/绘画/结伴 |
| l10n 生成物 | 29.4% | 2,809 / 9,546 | — | 不纳入 ratchet |

- domain 低覆盖文件（2026-12-28）：`journal_models` 79.9%、`plan_occurrence_override` 24.4%、`roam_catalog` 73.4%、`plan_item` 31.3%、`focus_timer_engine` 75.9%、`journal_stats_aggregator` 76.6%、`journal_layout_engine` 88.9%、`plan_occurrence` 55.7%、`recurrence_rule` 62.7%、`trail_moment` 4.3%（多为纯数据模型/构造器）。
- **ratchet 策略**（ADR-0009）：domain 行覆盖不低于基线；初始 floor **88.0%**（留 0.6pp 测量波动），之后只升不降；不设全局 90% 硬阈值。B5b 已落地 `tool/check_coverage.mjs`，CI `analyze-and-test` 在测试后运行 `node tool/check_coverage.mjs --min-domain=88.0 --diff-base=origin/master`；失败时直接打印未覆盖行最多的 domain 文件，并上传 `coverage-lcov` 产物。
- **diff coverage**：优先检查变更行（domain/data/core/shared 新增/修改行），目标 ≥80%；默认告警，加 `--diff-fail` 可阻断。命令示例：`node tool/check_coverage.mjs --min-domain=88.0 --diff-base=origin/master`。2026-12-28 实测 42.6%（告警不阻断）。
- 不刷数字：不为达标写无断言测试；纯模型/构造器不强制补测；优先服务层与回归高风险路径。

## 4. 手动测试与 `manual` tag

3 个 `JOURNAL_*` 测试已打 `manual` tag（B5a），默认直接 return；CI 用 `--exclude-tags golden,manual` 排除：

| 文件 | 门控 | 产物目录 |
|---|---|---|
| `test/features/journal/journal_visual_preview_test.dart` | `--dart-define=JOURNAL_PREVIEW=true` | `test/features/journal/journal-preview/` |
| `test/features/journal/journal_screen_preview_test.dart` | `--dart-define=JOURNAL_SCREEN_PREVIEW=true` | `test/features/journal/journal-screen-preview/` |
| `test/features/journal/journal_evidence_capture_test.dart` | `--dart-define=JOURNAL_EVIDENCE=true` | `test/features/journal/journal-evidence/` |

已落地（B5a，ADR-0010）：
1. 3 个文件已加 `@Tags(<String>['manual'])`；`dart_test.yaml` 已声明 `manual` tag。
2. CI 默认 `flutter test --coverage --exclude-tags golden,manual`；本地按需 `flutter test --tags manual --dart-define=JOURNAL_PREVIEW=true`。
3. 43 张手动 PNG（约 4.4 MB）保留为验收证据或后续清理；不参与 CI 回归。

## 5. Integration 冒烟

- 已落地（B5d）：`integration_test/app_smoke_test.dart` 覆盖首启 `seedIfEmpty`（含二次幂等校验）→ 首页 → 探索搜索选路线 → 路线详情 → 出发配置（60× 正计时短时长专注）→ 扎营结算 → 工作室生成并点击「保存」旅记 → 销毁 widget 树/ProviderContainer/DB 连接后从同一文件 SQLite 重启 → 会话、旅记记录与旅记 Tab UI 恢复。
- 真机/模拟器运行：`flutter test integration_test/app_smoke_test.dart -d <device>`；不阻塞 PR，可手动或定时执行。
- 无设备降级运行：`flutter test -d flutter-tester integration_test/app_smoke_test.dart`（使用真实文件 SQLite + 同步/后台 drift 连接，不用 `pumpAndSettle`，避免地球动画导致无限等待）。
- 2026-12-26 实测：本机 `adb devices` 为空且未安装 Android emulator，沙箱拦截 Flutter 默认设备发现依赖的 `reg.exe`，因此以显式 `-d flutter-tester` 降级验证通过（43s 测试体，含跨关闭重开 SQLite 持久化断言）；真机/模拟器上复跑仍为待做项。

## 6. Golden 更新政策与失败产物

- 参考环境：**Windows**；CI `golden-regression` job 跑 `flutter test --tags golden`（5 个 `@Tags('golden')` 文件：`test/golden/` 4 个 + `test/features/journal/passport_golden_test.dart`；19 用例 / 21 张基准）。
- 资产：64 张 PNG = 21 张 CI 基准 + 43 张手动预览/证据（`journal-evidence` 2.2 MB、`journal-preview` 1.5 MB、`journal-screen-preview` 0.7 MB）。
- 更新政策：只有确认视觉变更是预期时才更新基准；命令 `flutter test --update-goldens --tags golden`（Windows 参考环境）；golden 变更与代码同提交，并在 PR 说明原因；**不为了 CI 变绿盲目更新**；不删除 CI golden 来省时间（编译成本在 App 代码，不在 golden 数量）。
- 失败产物路径：**`test/**/failures/`**（覆盖 `test/golden/failures/` 与 `test/features/journal/failures/` 等所有 golden 测试）。CI 已上传 `focustrail_flutter/test/**/failures/`（B5a）。
- 手动预览目录（`journal-preview` / `journal-screen-preview` / `journal-evidence` / `passport-golden`）是基准/证据资产，不是失败产物。

## 7. 门禁命令速查

在 `focustrail_flutter/` 下：

```bash
node tool/run_gates.mjs --smoke        # 日常快速验证（3 个文件）
node tool/run_gates.mjs --changed      # 确定性增量选测（lint + analyze + 选中测试，ADR-0012）
node tool/run_gates.mjs --changed --changed-from <git-ref>  # 回放某批 diff 的增量选测
node --test tool/changed_tests_test.mjs  # 确定性选测单测（part/helper 闭包、golden/manual 隔离、双封顶）
node tool/run_gates.mjs --skip-builds  # 提交前全量（测试 + golden，不构建）
node tool/run_gates.mjs                # 发布前全量（含 Web/APK 构建）
dart run tool/check_layers.dart        # 分层边界
dart run tool/fn_scan.dart --max-lines=150 --top=20   # 大函数告警
flutter test --exclude-tags golden,manual   # 全量非 Golden / 手动
flutter test --tags golden                  # Golden（Windows 参考）
flutter test --tags manual --dart-define=JOURNAL_PREVIEW=true  # 手动截图（按需）
flutter test --coverage --exclude-tags golden,manual  # 生成 coverage/lcov.info
node tool/check_coverage.mjs --min-domain=88.0 --diff-base=origin/master  # 覆盖率门禁
```

- 不要并发跑两个 `flutter test` / `flutter build`（`.dart_tool` 构建锁）。
- 纯 Dart 检查默认串行（`FOCUSTRAIL_LINT_JOBS=1`）；`i18n` 系列改直接 `dart tool/i18n.dart check-all` 跳过 `dart run` 构建钩子并合并为单次 analyzer JIT，伪语言生成拆到无 analyzer 依赖的 `dart tool/i18n_pseudo.dart`（低内存 Windows 上可用内存 <1GB 时 analyzer JIT 仍可能 OOM，需先释放内存，`run_gates.mjs` 会给出诊断提示）。Dart VM 可能在打印完成标记后不退出，`run_gates.mjs` 用完成哨兵 + 5s 宽限、分级无输出看门狗（纯 Dart 90s / Flutter 300s）收敛；资源预警（可用内存 <1.5GB 或盘余量 <10GB）不阻断。
- 非 Windows：用 `FOCUSTRAIL_FLUTTER_SDK` 指定 3.47.9 SDK，直接执行 `flutter analyze` / `flutter test`；`run_gates.mjs` 当前 Windows-only（B11b 跨平台化）。
- CI：`.github/workflows/flutter-ci.yml` 5 job（analyze/test + 覆盖率 ratchet、Windows golden、web 构建、Android debug APK、iOS no-codesign）；`web-ci.yml`（数据契约 + sync diff + typecheck + build）、`server-ci.yml`（route_proxy typecheck）、`tools-ci.yml`（脚本语法）已补（B2）；route_proxy 单测在 B10b。

### 低内存本机降级路径（CI 全量兜底）

本机物理内存 6.9 GB、D 盘余量紧张时，Dart analyzer JIT 与 `flutter test` 在可用内存 <1.5 GB 会 OOM（`0xC0000409`）。此时不再强跑本地 `--smoke` / `--changed` / `--skip-builds`，改用：

| 场景 | 命令 | 说明 |
|---|---|---|
| 本地快循环 | `node tools/gate_loop.mjs` | 只跑 `run_gates.mjs --fast`（3 冒烟）；可用内存 ≥1536 MB 时附带 `node --test tool/changed_tests_test.mjs` |
| 查看影响面 | `node tools/gate_loop.mjs --plan` | 纯 Node 打印确定性选测结果，不启动任何 Dart 进程 |
| 触发 CI 全量 | `node tools/gate_loop.mjs --ci [--watch]` | `gh workflow run flutter-ci.yml --ref <当前分支>`；推送 `focustrail_flutter/**` 改动也会自动触发 |
| 本地快循环 + CI | `node tools/gate_loop.mjs --full [--watch]` | 先本地快循环，再触发 CI |

CI 的 `analyze-and-test`（ubuntu-latest，全量 + 覆盖率 ratchet）与 `golden-regression`（windows-latest，Windows 参考基准）共同承担全量兜底；**云端 Linux 不能替代 Windows golden job**。注意 golden 基准依赖 Windows 字体/渲染，不要在低内存本机 `--update-goldens`。

## 8. 未测/无基线

- 构建耗时、包体大小、运行时帧率/内存、冷启动时间。
- 真机/模拟器 integration 复跑与迁移真机验证（B5d 已在宿主 flutter-tester + 文件 SQLite 降级通过）。
- route_proxy 线上配额/日志实测、API 契约测试。
- AI Agent 任务成功率、回归缺陷数（需建立任务日志）。
