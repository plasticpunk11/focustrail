# ADR-0012：分层门禁与确定性增量选测（本地快循环）

- 状态：已接受并落地（2026-12-27；基于实测修订后实施）
- 日期：2026-12-27
- 决策者：FocusTrail 架构组
- 相关文档：[testing.md](../testing.md) §2 / §7、[ADR-0010](0010-test-layering-manual-tag.md) §6、[dev-iteration-speed-plan.md](../dev-iteration-speed-plan.md)、`focustrail_flutter/tool/run_gates.mjs`、`focustrail_flutter/tool/changed_tests.mjs`

## 背景

2026-12-26 足迹页改版（A→D 四批）实测暴露了本地验证环的成本问题，会话 22:03–02:10（246 分钟）中：

- 411 次工具调用，工具执行累计 152 分钟（其中 `TaskOutput` 等待 102 分钟）；`run_gates` 调用 26 次、`flutter test` 29 次。
- 完整 `--skip-builds` 跑了 4 次，前 3 次分别因 D 盘写满 ENOSPC、2 个测试失败、并行 Dart 挂起超时而失败；最终通过那次 1007.9s（lint 171s / analyze 58s / 非 Golden 测试 578s / Golden 201s）。
- 改动横跨 `lib/domain`、`lib/features/archive`、`lib/l10n/arb`、`lib/l10n/generated`、`test/**` 与 golden，`tool/changed_tests.mjs` 旧版「改动全部落在单个 feature 内才选测」直接回退全量，快路径完全失效。
- Windows 本机 5 路并行纯 Dart 检查（`run_gates.mjs` 无并发上限的 `Promise.all`）多次出现 `dart format` 打印完成却不退出、锁等待 180–240s 超时；pre-commit 钩子中曾出现 `dart` 进程 CPU 0.03s 卡死 7 分钟。

### 根因实测（2026-12-27，修订初稿误判后补测）

初稿把挂起归因于「并发过高」，并设计「并发上限 2 + 60s 无输出看门狗」。实测证明这一归因不完整、方案会误杀正常检查：

| 实验 | 结果 | 结论 |
|---|---|---|
| 系统资源 | 物理内存 **7.07 GB，可用仅 600–670 MB**；D 盘 **5.7 GB / 147 GB** | 内存与页面文件空间双重紧张，是 Dart VM 退出挂起/OOM 的根本约束 |
| 5 路并行纯 Dart 检查 | 总 **273.3s**；`format-check` 计算 10.01s 却到 273.3s 才退出；`i18n-content` 170.9s；`i18n` 61.6s | 复现历史挂起 |
| 并发上限 2 | 前三项 13.0/8.5/6.4s，但两个 `dart run` 同时触发构建钩子时 **OOM 崩溃 `0xC0000409`（Out of memory）**，总 324.1s | `dart run` 不能并发，并发 2 反而更糟 |
| 纯串行 5 项 | `check-layers` 4.2s、`fn-scan` 3.4s；`format-check` 计算 8.77s 后仍挂起至 250.4s 才退出 | 串行解决 OOM，但治不了 Dart VM 打印完成后的退出挂起 |
| 完成哨兵 + 5s 宽限 | 10.0s 识别 `Formatted 577 files (0 changed) in 7.77 seconds.`，13.3s 收进程树结束 | 在输出完成后终止滞留进程，`250s → 13s` |
| 直接 `dart tool/i18n.dart`（跳过 `dart run` 构建钩子） | 21.3s / 17.1s 干净退出 | 避免 Dart 3.13 构建钩子（`objective_c`、`flutter_scene`）在低内存下 OOM/静默 100–210s；`package:` 由 `.dart_tool/package_config.json` 解析 |
| 合并 `check-all`（单 VM 同时跑基线与内容校验） | **15.7s** 干净退出（可用内存 1.66 GB） | 少一次 analyzer JIT 编译；可用内存 <1 GB 时仍会 `Out of memory`，属硬件资源下限，需先关闭常驻应用 |

因此根因是**低内存下 Dart 3.13 构建钩子 OOM + Dart VM 退出阶段挂起**，不是单纯的并发争抢；「60s 无输出即杀」会把已成功输出、只是尚未退出的 `dart format` / `dart run` 误判为 FAIL，串行重试再被杀，导致 lint 永久失败。

现行约束：[ADR-0010](0010-test-layering-manual-tag.md) §6 与 [testing.md](../testing.md) §2 明确「不引入启发式 `--changed` 测试选择；用文档化映射 + CI 全量兜底」。因此本决策**不推翻 CI 全量口径**，只改造本地开发环，并把「文档化映射」从人工执行升级为可自动求并集的确定性选测。

## 决策

一句话：**本地用「显式路径映射并集 ∪ import/part 反向依赖闭包 + 文件/用例双封顶」做增量验收，用「串行 + 完成哨兵 + 分级看门狗」治理低内存挂起，CI 保持全量兜底；批次纪律保证全量只在每批收尾跑一次。**

### 1. 确定性本地增量选测（只影响 `--changed`）

`tool/changed_tests.mjs` 的 `selectChangedTests` 从「单 feature 硬门槛」改为：

1. **显式路径 → 映射行规则**：在 `changed_tests.mjs` 内维护 `CATEGORY_RULES` 与 `FEATURE_EXTRAS`，逐条对应 [testing.md](../testing.md) §2「改 X 跑哪些测试」表，覆盖 `lib/domain`、`lib/data`、`lib/core`、`lib/shared`、`lib/app`、`lib/features/<name>`、`lib/l10n/{arb,generated}`、`assets/**`、`test/**`。**未命中任何规则（如 `pubspec.yaml`、`analysis_options.yaml`、`focustrail_flutter/tool/**`）一律回退全量**，不做语义猜测。
2. **import/part 反向依赖闭包**：`buildImportGraph` 同时解析 `import` / `export` / `part`（仓库有 32 处 `part` 文件，如 `lib/shared/map/trail_map_layers.dart`、`lib/domain/services/journal_templates/*.dart`），对 `lib/` 下改动文件求所有直接/间接依赖它的测试；改 `part` 文件时同时把宿主库及其全部 `part` 纳入影响面。
3. **test 辅助文件闭包**：`reverse` 图同时对 `test/helpers/**`、`test/support/**` 等辅助文件建边，改 `test/helpers/app_harness.dart` 会选中所有导入它的流程测试。
4. **domain 精确化**：Dart 测试必须静态 import 被测代码，因此 domain 改动由 import/part 闭包精确覆盖，不再叠加「全量 `test/domain`」的粗粒度映射（否则足迹页 4 批会选中 75/122 文件触发封顶；精确化后为 45/122，且零漏判）。
5. **ARB/i18n 特例**：改动命中 `lib/l10n/arb/**` 或 `assets/**` 时，除映射并集外，本地新增 `i18n-freshness` 步骤：`flutter gen-l10n` + `dart tool/i18n_pseudo.dart` 后比对生成物内容指纹（不用 `git diff --exit-code`，避免未提交生成物时本地假红）；伪语言实现从 `tool/i18n.dart` 拆到无 analyzer 依赖的 `tool/i18n_pseudo.dart`（CI 的 `dart run tool/i18n.dart pseudo` 复用同一实现，输出完全一致），低内存下 3.2s 完成、无 OOM；基线与 `check-content` 由 lint 的 `dart tool/i18n.dart check-all` 单进程覆盖。
6. **golden / manual 隔离**：`selectChangedTests` 通过 `@Tags` 显式剔除 golden（5 文件）与 manual（3 文件），`--changed` 的 `tests` 步骤固定传 `--exclude-tags golden,manual`（与 CI 一致）。`--changed` 不再无条件跳过 golden，而是沿用 `goldenFingerprint` 指纹决定是否跑 golden 步骤（见 §3.4）。
7. **双门限封顶**：选中文件数 > 全部 `*_test.dart` 的 **40%**，或估算用例数 > 全量用例数的 **35%**，回退全量非 Golden（保守阈值，宁可多跑不可漏判）。
8. **可审计输出**：选中文件数/用例数及占比、命中映射行、回退原因写入 `gates_log/.changed-selection.json` 并打印到控制台。
9. **批次回放**：支持 `--changed-from <git-ref>`，按 `git diff --name-only <ref>..HEAD` 叠加工作区改动计算选测，便于逐批回放。

以足迹页 A→D 4 批 diff 实测回放：`selectChangedTests` 选中 **45 个测试文件 / 约 238 个用例**（占 122 文件 / 703 用例的 36.9% / 33.9%），排除 5 个 golden 与 3 个 manual；初稿估算的「40–60 个用例」实为约 238 个用例（低估约 4 倍）。

**明确不做**：不改 CI 的 `flutter test --coverage --exclude-tags golden,manual` 与 golden 全量；不引入基于历史失败率、变更词频或机器学习的启发式选测；不降低覆盖率 ratchet 与 golden 政策（[ADR-0009](0009-coverage-strategy.md)、[ADR-0010](0010-test-layering-manual-tag.md)）。

### 2. 分层反馈环与批次纪律

| 层 | 触发时机 | 命令 | 目标 |
|---|---|---|---|
| L0 | 单个文件/函数改完 | `flutter test test/domain/<相关>_test.dart` 等映射表「先跑」 | 秒级~1 分钟 |
| L1 | 每批开发完成、提交前 | pre-commit `--fast` + `node tool/run_gates.mjs --changed`（可加 `--changed-from <ref>`） | 3–6 分钟（含 lint/analyze；golden 触发时 +1 分钟） |
| L2 | 每批收尾（或最后一次汇总） | `node tool/run_gates.mjs --skip-builds` | 10–17 分钟，全量一次 |
| L3 | PR / push 任意分支 | `.github/workflows/flutter-ci.yml` 现有全量 + coverage ratchet + Windows golden + 构建 | 兜底，不改动 |

**低内存本机降级路径（2026-12-27 补充）**：本机 6.9 GB RAM / D 盘余量紧张，可用内存 <1.5 GB 时连 `flutter test` 与 analyzer JIT 都会 OOM。此时 L0/L1 收敛为 `node tools/gate_loop.mjs`（`--fast` + 内存足够时跑选测单测），L2 全量直接上移到 L3 CI（推送 `focustrail_flutter/**` 自动触发，或 `node tools/gate_loop.mjs --ci [--watch]` 手动触发）；`node tools/gate_loop.mjs --plan` 可纯 Node 查看确定性影响面。Windows golden 基准留在 CI 的 `windows-latest` job，不在低内存本机更新。

**流程约束**：大型多批次任务必须「每批完成即提交 + 增量验收」，禁止把多个批次堆在同一工作区到最后才做全量验证。本次的主要时间损失正来自此：问题在最后集中爆发，且无法通过 git 二分或按批回滚定位。

### 3. 低内存 Windows 工具链可靠性治理（`run_gates.mjs`）

1. **纯 Dart 检查默认串行 + 跳过构建钩子**：`FOCUSTRAIL_LINT_JOBS` 默认 **1**（可显式调大，>1 时失败项自动串行重试一次）。串行实测 `check-layers` 4.2s / `fn-scan` 3.4s / `format-check` 计算 8.8s；`i18n` 系列改为直接 `dart tool/i18n.dart ...`（不再 `dart run`）并新增 `check-all` 单进程模式同时跑基线与覆盖层校验，实测 **15.7s**（可用内存 1.66 GB），避免构建钩子 OOM 与 100–210s 静默启动。可用物理内存 <1 GB 时 analyzer JIT 仍会 OOM，需先释放内存。
2. **完成哨兵 + 短宽限**：对 5 项纯 Dart 检查注册输出完成标记（`Formatted N files (X changed) in ...`、`[check_layers] ok:`、`[fn_scan] 单函数`、`[i18n] ok:`、`[check-content] ok:`）；命中后给 5s 宽限，若 Dart VM 仍未退出则收进程树，按哨兵指示的退出码判 OK/FAIL。实测把 `format-check` 的 250s 挂起收敛到 13s。
3. **分级无输出看门狗**：纯 Dart 检查 90s 无新输出、Flutter 步骤 300s 无新输出时记诊断并杀进程树；硬超时保留（format 120s / check-layers 90s / fn-scan 90s / i18n 240s / i18n-content 240s），只作兜底，不再依赖超时收场。
4. **Golden 输入指纹精确化**：`goldenFingerprint` 保留 `lib/`、`assets/`、`shaders/`、`pubspec.yaml`、`pubspec.lock` 全量（零漏判，因为 golden 入口经 `app_harness → app.dart` 传递依赖 421/441 个 lib 文件，按 UI 路径白名单收窄会漏判 `core/l10n`、`domain/models`、`shared/painting`、`controller` 等真实视觉依赖）；仅把 `test/` 收窄到 golden 入口的传递依赖闭包（当前 11 个文件，由 `getGoldenReachableTestFiles` 动态计算），消除其余 121 个普通测试文件改动白跑 53–65s golden 的浪费。
5. **资源前置预警**：启动时检查可用物理内存 < 1.5 GB 或工作区所在盘剩余 < 10 GB 给出可操作提示（关闭常驻应用 / 清理 `gates_log`、`build`、`D:/Temp`），不阻断执行。当前 D 盘 5.7 GB，提示会持续出现，需配合清理。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 维持现状（共享层一律全量） | 零漏判风险、零改动 | 大改动反复付 10–17 分钟，且抖动会放大到 3 小时 | 本次已证明不可接受；用双封顶 + CI 全量兜底替代 |
| 纯启发式影响分析（按历史失败率/语义相似度选测） | 理论上更精确 | 与 ADR-0010 §6 冲突；实现复杂、结果不可审计 | 选「显式映射并集 + import/part 图」的确定性方案 |
| 并发上限 2 + 60s 全局无输出看门狗（初稿） | 看似降低锁等待 | 实测两个 `dart run` 并发 OOM，且 60s 看门狗误杀已成功输出的 format/i18n | 改为纯 Dart 串行 + 直接执行脚本跳过构建钩子 + 完成哨兵 + 分级看门狗 |
| Golden 指纹收窄到 UI 路径（初稿） | 理论上 domain 改动不触发 golden | 421/441 lib 文件在 golden 传递依赖内，白名单漏判视觉依赖 | 改按 golden 传递依赖动态计算 `test/` 子集，lib 保持全量 |
| 把全量门禁本身并行拆快（`-j 4`、拆分测试分片） | 单次全量变快 | 本机 7GB 内存下并发正是 OOM/挂起来源 | 降并发到 1，靠分层减少全量次数 |
| 只改执行习惯，不动 `run_gates.mjs` | 零工具链风险 | 挂起与 ENOSPC 仍会偶发吃掉 3–7 分钟/次 | 习惯纪律 + 最小可靠性修复一起做 |
| 把 golden 移到只在 CI 跑 | 本地更快 | 本地无法在提交前发现视觉回归，违背 golden 政策 | 精确化 `test/` 指纹即可，不取消本地 golden |

## 后果

- **正面**：多区域大改动的本地往返预期从约 100 分钟门禁等待降到 25–35 分钟；Dart VM 退出挂起从 170–250s 收敛到 ≤15s（完成哨兵），`dart run` OOM 崩溃消除；选测理由可审计、CI 全量底线不变。
- **负面/代价**：需维护 `changed_tests.mjs` 的显式路径规则与 `docs/testing.md` §2 映射表的一致性；双封顶仍会在超大改动时回退全量（这是有意的保守设计）；本机内存/磁盘紧张时需外部清理，工具链只能预警不能根治。
- **与 ADR-0010 的关系**：[ADR-0010](0010-test-layering-manual-tag.md) §6 的「不引入启发式 `--changed`」继续对 CI 与总体口径生效；本 ADR 仅补充本地 `--changed` 的确定性选测（显式映射 + import/part 图，非启发式），不废弃 ADR-0010。已同步在 ADR-0010 §6 标注适用范围，并在 [decisions/README.md](README.md) 登记 ADR-0012。
- **涉及文件**：`focustrail_flutter/tool/changed_tests.mjs`、`focustrail_flutter/tool/changed_tests_test.mjs`、`focustrail_flutter/tool/run_gates.mjs`、`focustrail_flutter/tool/i18n.dart`、`focustrail_flutter/tool/i18n_pseudo.dart`、`docs/testing.md` §2 / §7、[ADR-0010](0010-test-layering-manual-tag.md) §6、`docs/decisions/README.md`、`AGENTS.md`、本 ADR。CI 工作流无需改动。
- **验证方式**：
  1. `node --test tool/changed_tests_test.mjs`（6 项：part/helper 闭包、golden/manual 隔离、双封顶、未归类回退、golden 传递依赖）；并对足迹页 4 批 diff 回放 `node tool/run_gates.mjs --changed --changed-from 357bccf~1`，核对选中 45 文件 / 238 用例、排除 5 golden + 3 manual 与 `.changed-selection.json` 日志；
  2. 收尾跑一次 `node tool/run_gates.mjs --skip-builds`；
  3. 用完成哨兵实测 `format-check` 从 250s 收敛到 ~13s，并验证并发 2 的 `dart run` OOM 不再触发；
  4. `node tools/check_docs_links.mjs` 保持 0 断链。

## 状态变更记录

| 日期 | 变更 | 说明 |
|---|---|---|
| 2026-12-27 | 创建 | 基于足迹页改版 246 分钟会话实测提出分层门禁与确定性选测方案，待确认 |
| 2026-12-27 | 修订并落地 | 补测根因（7GB 内存 / 600MB 可用 / `dart run` OOM / Dart VM 退出挂起），纠正初稿对挂起根因、选测规模、golden 指纹与看门狗的误判；改为串行 + 完成哨兵 + 分级看门狗、精确 golden `test/` 指纹、双封顶与 `--changed-from` 回放 |
