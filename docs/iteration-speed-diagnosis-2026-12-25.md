# 小改动为什么慢：第一性原理诊断与改进建议

> 日期：2026-12-25　｜　范围：`focustrail_flutter/` 与仓库级开发/验收流程
> 方法：先把"慢"拆成可测的周期，再在当前工作区实测，最后按乘数效应排序。
> **本文只做诊断与建议，不执行任何代码/配置修改。**
> 关联文档：`docs/dev-iteration-speed-plan.md`（2026-12-15）、`docs/dx-baseline.md`、`docs/globe-baseline/a7-report.md`、`docs/globe-baseline/a7-handover.md`。

---

## 0. 结论摘要

**小改动慢，不是因为改动本身大，而是因为每次改动都要支付一套与改动大小无关的固定成本。**

当前最紧的约束不是架构，而是三层叠加：

1. **本机资源接近耗尽（乘数级）**：C 盘只剩 **2.9 GB**（97% 已用），物理内存 7.2 GB 但可用仅 **0.6–0.8 GB**，CPU 是 4 核 8 线程的 Ryzen 5 2500U；`AppData/Local/Temp` 占 **1.7 GB**。在这个状态下，Dart 编译、Flutter 测试、Chrome 走查都会变慢、抖动，甚至因写盘失败而挂起。
2. **验证固定成本与改动大小脱钩（线性级）**：全量非 golden 测试 **4 分 44 秒**（745 个用例 / 118 个文件）；golden **3 分 40 秒**（18 个用例）；日常 `--smoke` 门禁 **140 秒**；提交前 `--skip-builds` 门禁 **540 秒**；`flutter build web --release` **268–319 秒**；Web 走查 **7–10 分钟**。改一行文案和改一个功能，付的钱几乎一样。
3. **流程与记录仪式（乘数级）**：近 37 次提交里，`docs/` 文件变更 **294 次**，超过 `focustrail_flutter/` 的 **249 次**；文件变更记录中 PNG **202 次**、JSON **92 次**、MD **47 次**。`docs/globe-baseline/` 一个目录就 **75 MB / 250 个文件 / 155 张 PNG**，单次提交 `d785104` 改了 **141 个文件、19,956 行**，绝大部分是截图、指标与报告。每次视觉小改都可能被要求重跑构建、走查、指标、golden、全量门禁并更新报告。

另外还有两个"当前就是红的/会误导"的问题：

- **当前 master 的 i18n 门禁是失败的**：`dart run tool/i18n.dart` 报 2 个文件 3 处新增裸中文（`cinematic_tokens.dart` 2 处、`globe_scene.dart` 1 处）。CI 的 `analyze-and-test` job 会因此失败；而本地 `run_gates` 根本不跑 i18n 检查，所以本地可能全绿、CI 才红。
- **fresh worktree 直接 `flutter analyze` 会报 31,419 个 issue**：因为缺少 `.dart_tool/package_config.json`，先跑 `flutter pub get`（12.6 秒）才恢复正常。新 worktree / 新 agent 会话 / 新机器都会踩一次。

**一句话建议**：先救环境和引导（P0），再把验证拆成"秒级内环 / 分钟级快路径 / 提交前全量"（P1），然后把 Web 视觉内环从 release 构建 + 全量走查改成热重载 + 小步验收（P2），最后收敛变更扇出与文档仪式（P3）。不要先拆大文件，也不要删测试换速度。

---

## 1. 第一性原理：这项任务到底是什么

"做一个小修改"不是"写几行代码"，而是把一个变更从想法变成**可验证、可合并、可回归**的软件。它是一条反馈回路：

```
T_cycle = T_env + T_locate + T_edit + T_feedback + T_verify + T_integrate + T_record
```

| 分量 | 含义 | 主导因素 | 与改动大小的关系 |
|---|---|---|---|
| `T_env` | 环境准备：SDK、pub get、磁盘/内存、临时目录 | 机器资源、工具链确定性 | 无关（每次会话/每次构建都付） |
| `T_locate` | 找到要改哪里 | 文件大小、命名、耦合 | 次线性 |
| `T_edit` | 改代码/文案/资源 | 单文件复杂度、扇出 | 线性于改动面 |
| `T_feedback` | 看到结果：热重载/编译/预览 | 编译图、构建模式、渲染环境 | 固定成本为主 |
| `T_verify` | 确认没坏：单测/全量/golden/走查 | 测试套件规模、并发、选测能力 | 固定成本为主 |
| `T_integrate` | 门禁/CI/构建/合并 | 串行步骤、CI job 数、缓存 | 固定成本为主 |
| `T_record` | 报告/截图/指标/文档/交接 | 流程要求、产物治理 | 固定成本为主 |

### 1.1 固定成本 vs 边际成本

这是理解"小改动特别慢"的关键：

- **边际成本**：真正因为这次改动而增加的工作（改几行、加一个测试）。
- **固定成本**：只要启动一次验证/构建/走查就要付的钱（编译整个 app 图、跑 745 个用例、编译全部 golden 入口、release build web、起 headless Chrome、跑 5 个 CI job、写一轮报告）。

小改动的边际成本很小，固定成本不变，所以**性价比最差**；大功能反而"摊薄"了固定成本。这不是错觉，是固定成本系统的数学结果。

### 1.2 反馈回路与排队效应

- 开发者体验（DevEx）研究的一致结论：**内环反馈在秒级，心流才保得住；分钟级开始掉上下文；十分钟级基本等于"批处理"**。当前视觉内环是"release build 4.5–5.3 分钟 + 走查 7–10 分钟 + 指标/报告"，单轮 15–25 分钟，已经不是交互式开发。
- 排队论：当资源利用率接近 100%，等待时间非线性上升。本机内存可用 <1 GB、磁盘 97% 满，编译/测试/Chrome 同时抢内存和 I/O，**加并发可能更慢**（换页、磁盘抖动、写盘失败重试）。
- Amdahl 定律：`run_gates` 是串行步骤（pub-get → format → analyze → check-layers → fn-scan → tests → golden → build），总时长是各步之和；只优化其中一步，收益被其他步骤吃掉。

### 1.3 验证的"信号/成本"比

测试和走查的价值是**降低回归风险**，不是"跑得越多越安心"。当每次小改动都跑全量：

- 信号被稀释：745 个用例里可能只有 5 个与本次改动相关；
- 成本固定：不管相关不相关都要编译/启动；
- 反馈变慢：人开始绕过验证或凭感觉提交，反而降低质量。

专家做法是**分层 + 选测 + 兜底**：内环只跑高相关、低成本检查；提交前/CI 跑全量兜底。不是二选一。

### 1.4 变更扇出（change fanout）

"改一处要动几处"是另一类成本，和编译/测试无关：

- 文案：4 份真实 ARB + 1 份伪语言 + 生成物（`l10n/generated` 28,410 行）；
- 平台双写：`providers_io` ↔ `providers_web`、`io_focus_store` ↔ `web_focus_store`；
- solo/party 两套归宿：海报生成/保存/分享、3-2-1 倒计时、进度公式各写一遍；
- 地球视觉：`lib/features/explore/globe/` 22 个文件 6,471 行 + 7 个 shader 1,400 行 + 5.4 MB globe 资产，视觉参数、shader、Dart 状态机、golden、文档分散在多处。

扇出靠**收敛所有权/共享实现**解决，不靠拆文件解决。

---

## 2. 涉及哪些领域，专家会怎么做

| 领域 | 关注点 | 专家做法 | 在本项目的映射 |
|---|---|---|---|
| **开发者体验工程（DevEx / DPE）** | 反馈回路时长、认知负荷、心流、lead time | 度量 DORA/SPACE；把内环压到秒级；提供"快路径"；减少等待与上下文切换 | 热重载调参；`--smoke` 真正 <60s；小改动验证矩阵 |
| **构建系统性能** | 增量正确性、构建图、缓存命中、可复现 | 固定工具链；避免全量重建；缓存依赖/产物；裁剪构建图；远程/云端构建 | SDK 已钉 3.47.9；但 fresh worktree 仍全量编译；release web 构建 4.5–5.3 分钟 |
| **测试工程** | 测试金字塔、测试选择、golden 策略、夹具复用 | 逻辑测试下沉；widget 测试只测集成缝；golden 小集合、显式路径、独立 job；按变更选测 + CI 全量兜底 | 65 个纯 `test()` 文件 vs 53 个 `testWidgets` 文件；23 个文件启动完整 App；golden 用 `--tags` 编译全部入口 |
| **CI/CD** | 反馈时长、缓存、并行、分阶段门禁 | PR 快速检查与慢检查分离；按路径过滤；缓存 pub/SDK/构建产物；取消旧运行；fail-fast | 5 个 job 全部从 `pub get` 冷启动；docs-only 也会触发 Flutter CI；本地门禁与 CI 检查项不一致 |
| **本地化工程** | 单一真源、生成链、伪本地化、review 噪音 | 生成物可复现、不手改、review 折叠；批量工具一次改多语言；CI 校验新鲜度 | 4 份 ARB + 伪语言 + 生成物；改文案要同提交跑 `pseudo` + `gen-l10n`；当前 master i18n 红 |
| **系统性能** | CPU/内存/磁盘/IO 瓶颈、资源饱和 | 先测量再优化；给编译/测试留足磁盘与内存；把重活移出弱机（云/CI）；清理临时文件 | C 盘 2.9 GB、内存 <1 GB、Temp 1.7 GB；D 盘还有 22 GB |
| **软件演化 / 可维护性** | churn × complexity、co-change、变更耦合 | 用变更热点而不是文件大小排序；收敛重复实现；重构前先固化行为 | 近期 churn 集中在 globe/map/focus；solo/party 重复；i18n 扇出 |
| **流程与人因** | WIP、定义完成、仪式成本、文档负担 | 限制 WIP；按风险分级验收；报告自动化；二进制产物不进 Git；决策记录短而准 | 75 MB 截图/指标入库；每轮 300 行报告/交接；单提交 141 文件 |

这些领域的共识高度一致：

1. **先测量，再优化**；凭体感优化通常改错地方。
2. **把非确定性当缺陷修**（SDK 漂移、磁盘满、fresh worktree 缺 package_config、本地/CI 门禁不一致）。
3. **以"变更"为分析对象**，不以"代码量"为分析对象。
4. **区分固定成本与边际成本**；小改动慢通常是固定成本问题。
5. **生成物不进人的视野**；二进制/截图产物不进 Git 主库。
6. **扇出靠收敛所有权解决，不靠拆文件解决**。
7. **重构前先固化行为**；测试分层而不是删测试。

---

## 3. 今天实测的数据（2026-12-25，当前 worktree）

> 口径：除标注"引自文档"外，均为今天在本机实测。当前工作区是 fresh worktree，首次运行包含测试资产/缓存重建，因此部分数字是"冷启动"值；但 `a7-report` 的 540 秒门禁是在已有缓存的原仓库测的，可互相印证。

### 3.1 单步耗时

| 项目 | 实测 | 备注 |
|---|---|---|
| `flutter pub get`（fresh worktree） | **12.6 s** | 57 个包有更新但受约束不升级 |
| `flutter analyze --no-pub`（无 package_config） | 20.7 s，**31,419 issues** | 全是缺依赖导致的误报，不是真实错误 |
| `flutter analyze --no-pub`（pub get 后） | **26.5 s**（工具内部 20.7 s） | 另一次在负载下 66.0 s |
| `dart format --output=none --set-exit-if-changed lib test tool` | **9.1 s** | 518 个文件，0 changed |
| `dart run tool/check_layers.dart` | **4.7 s** | 通过 |
| `dart run tool/fn_scan.dart --max-lines=200` | **4.3 s** | 告警不阻断 |
| `dart run tool/i18n.dart` | **19.6 s** | **失败**：2 文件 3 处裸中文 |
| 单文件测试 `test/core/widgets/bottom_nav_test.dart` | **44.9 s** | 15 个用例，执行约 2 s，其余是编译/启动 |
| 全量非 golden 测试 `--exclude-tags golden` | **4 分 44 秒** | 745 个用例 / 118 个文件；日志计时 3:44 + 约 60 s 启动/编译 |
| Golden 测试 `--tags golden` | **3 分 40 秒** | 18 个用例；日志计时 1:04 + 约 2 分 36 秒启动/编译 |
| `node tool/run_gates.mjs --smoke` | **140.4 s**（引自 `a7-report`） | 目标 <60 s；含 pub-get/format/analyze/layers/fn-scan/3 个测试文件 |
| `node tool/run_gates.mjs --skip-builds` | **540.1 s**（引自 `a7-report`） | 含全量测试 + golden，无构建 |
| `flutter build web --release` | **267.8 s**（干净）/ **319 s**（带 probe define）（引自 `a7-report`） | 4.5–5.3 分钟 |
| Web 走查 `a7-web-walkthrough.mjs` | **约 7–10 分钟**（引自 `a7-handover`） | 三视口、静帧 + screencast；A7 做了 5 轮 |

### 3.2 测试套件结构

| 指标 | 数值 |
|---|---|
| 测试文件 | **118** |
| 用例数（runner 实际） | **745** |
| 含 `testWidgets` 的文件 | **53** |
| 仅 `test()` 的文件 | **65** |
| 直接 import `app/app.dart` 的文件 | **6** |
| 使用 `pumpSeededApp`（启动完整 App + seed DB）的文件 | **23** |
| 使用 `loadCatalogFromDisk` 的文件 | **26** |
| 使用 `FontLoader` 的文件 | **10** |
| golden 测试文件 / `matchesGoldenFile` 断言 | **8 / 20** |
| `test/` 下 PNG | **63**（`test/golden/goldens` 17 张，其余在 feature 目录） |
| 最慢单文件（日志估算） | `archive_test.dart` 19 s、`journal_accessibility_layout_test.dart` 19 s、`app_locale_test.dart` 14 s、`focus_flow_test.dart` 14 s、`main_flow_i18n_test.dart` 13 s |

### 3.3 代码与产物规模

| 项 | 数值 |
|---|---|
| `lib/` Dart 文件 / 总行数 | **386 / 120,733** |
| 手写代码（排除 `.g.dart` 与 `l10n/generated`） | **80,892 行** |
| 生成代码 | 约 **39,841 行**（`l10n/generated` 28,410 + `app_database.g.dart` 11,431，占 lib 约 33%） |
| `assets/` | **96 MB**（journal 41M / images 24M / audio 18M / fonts 6.6M / globe 5.4M） |
| `docs/` | **77 MB**，其中 `docs/globe-baseline/` **75 MB / 250 文件 / 155 PNG** |
| `.git` | pack **288.8 MiB** + garbage **110.6 MiB** |
| `focustrail_flutter/build` | **227 MB**（`test_cache` 123 MB + `unit_test_assets` 105 MB） |
| `web/`（Next.js） | **61 MB**（其中 `web/public` 60 MB） |
| 当前 worktree 总计 | **490 MB** |
| 最大手写文件 | `journal_layout_engine.dart` 2,257；`onboarding_pages.dart` 2,203；`journal_models.dart` 1,916；`schedule_editor_sheet.dart` 1,732；`schedule_grid.dart` 1,698 |
| 近期 churn Top（12-20 起，lib） | `globe_view.dart` 5、`main.dart` 4、`globe_renderer.dart` 4、`globe_controller.dart` 4、`trail_map.dart` 3、`trail_layers.dart` 3、`focus_extras.dart` 3 |

### 3.4 本机资源

| 项 | 数值 |
|---|---|
| CPU | AMD Ryzen 5 2500U，4 核 / 8 线程 |
| 内存 | 7.2 GB 总量；测试/编译期间可用 **0.58–0.77 GB** |
| C 盘 | 80 GB 总量，**77–78 GB 已用，2.9–3.4 GB 可用（96–97%）** |
| D 盘 | 147 GB 总量，**22 GB 可用** |
| `AppData/Local/Temp` | **1.7 GB** |
| `~/.capy` | **490 MB** |
| Flutter SDK | PATH 第一项已是 `D:\flutter-3.47.9\bin\flutter`；`.dart_tool/version` = 3.47.9（P0-1 已生效） |

### 3.5 近期提交构成（2026-12-20 起，37 次提交）

| 维度 | 数值 |
|---|---|
| 变更文件按顶层目录 | `docs` **294**、`focustrail_flutter` **249**、`tools` 23、`design-demo` 8、`server` 7 |
| 变更文件按扩展名 | PNG **202**、Dart 154、JSON 92、MD 47、MJS 18、frag 13、JPG 12、PY 9 |
| 最大单提交 | `d785104`：141 文件，+19,956 行，主要是 `docs/globe-baseline/` 截图、指标与报告 |
| 其他大提交 | `c5d2368` 13 文件 +6,869/−3,091；`7177e68` 21 文件 +5,068；`3daab40` 14 文件 +3,739 |

### 3.6 当前门禁状态

- `dart run tool/i18n.dart` **失败**：
  - `lib/features/explore/globe/cinematic_tokens.dart:12` `'电影写实'`
  - `lib/features/explore/globe/cinematic_tokens.dart:13` `'航天摄影级大气散射与克制泛光'`
  - `lib/features/explore/globe/globe_scene.dart:178` `debugPrint('[explore-globe] 场景加载失败: $e')`
- `run_gates.mjs` 的步骤是：pub-get → format-check → analyze → check-layers → fn-scan → tests → golden → build-web → build-apk。**不包含** CI 里的 `i18n`、`check-content`、`gen-l10n` 新鲜度、`pseudo` 新鲜度检查。
- `docs/dx-baseline.md` 最后更新是 2026-12-15；`gates_log/` 在当前 worktree 不存在（被 gitignore，且未跑门禁）。也就是说，**当前没有可对比的最新基线**。

---

## 4. 根因排序（按乘数效应）

### R1｜本机资源耗尽（乘数级，最优先）

**证据**：C 盘 2.9 GB 可用（97%）；内存可用 0.6–0.8 GB；Temp 1.7 GB；`a7-handover` 记录 C 盘一度只剩约 270 MB，所有 flutter 命令必须把 `TEMP/TMP` 指到 D:；`docs/dx-baseline.md` 明确记录磁盘满会导致 `errno 112 / output.dill writeFrom failed`、`flutter test` 卡在 loading 后超时。

**为什么拖慢**：

- Dart/Flutter 编译是内存和磁盘密集型；可用内存 <1 GB 时，编译进程、测试进程、Chrome 会互相换页，墙钟时间显著拉长且不稳定（同一 analyze 26 s 到 66 s）。
- 磁盘 97% 满时，写入 `build/`、`.dart_tool/`、临时文件、Chrome profile 都可能变慢或失败；失败后重试又放大耗时。
- 本机是 2017 年的移动 APU；在资源充足时它也不是快机器，资源耗尽后更慢。

**判定**：这是当前**第一乘数**。不解决它，后面所有优化都会被环境抖动吃掉。

### R2｜验证固定成本与改动大小脱钩（线性级，最确定）

**证据**：

- 全量非 golden：4 分 44 秒 / 745 用例；golden：3 分 40 秒 / 18 用例；`--smoke`：140 秒；`--skip-builds`：540 秒。
- 单文件测试 45 秒，其中执行 2 秒，编译/启动约 43 秒。
- `--tags golden` 的日志第一行是 `app_locale_test.dart` 在 loading，说明 tag 过滤前仍会加载/编译非 golden 测试入口；3 分 40 秒里约 2 分 36 秒是启动/编译。
- 53 个 widget 测试文件；23 个用 `pumpSeededApp` 启动完整 App + seed DB；26 个从磁盘加载 catalog；10 个加载字体。很多用例的固定成本是"启动一个 App"，不是"断言一个逻辑"。
- `run_gates` 没有 `--changed`；2026-12-15 的提速计划评估后决定不启用（担心漏检），所以现在只有 `--smoke`（3 个文件）和全量两级。

**为什么拖慢**：改一行文案/样式，要么跑 9 分钟全量门禁，要么手工挑测试（容易漏）；没有"受影响范围"的概念。小改动最吃亏。

### R3｜Web 视觉内环过重（乘数级，当前最痛）

**证据**：

- `flutter build web --release` 267.8–319 秒；走查 7–10 分钟；A7 做了 5 轮走查，发现 7 个缺陷。
- `a7-handover` 明确写："走查脚本连的是构建产物，改代码后必须 `flutter build web` 再走查"；"单次 `--skip-builds` 约 8 分钟"。
- headless SwiftShader 下应用帧间隔 133–175 ms（5.6–7.5 fps），300 ms 的 cross-dissolve 只跨 1 帧，逐帧指标在本环境不可测；报告自己结论："需要 ≥30 fps 的 GPU 渲染或真机才能判"。
- golden 测试无 GPU，`FragmentProgram` 无法渲染，球体视觉不进 golden；`globe_transition_golden_test` 只固定 flat 分支外壳。也就是说，**正在调的地球 shader 视觉，golden 测不到，只能靠 release web 构建 + headless 走查**。

**为什么拖慢**：视觉调参的内环是"改 shader/Dart → release build 4.5–5.3 分钟 → 走查 7–10 分钟 → 看指标 → 再改"，单轮 15–25 分钟；而且 headless 软件渲染的帧率让过渡动画验收不可收敛，容易多轮返工。

### R4｜流程与文档仪式（乘数级，容易被忽略）

**证据**：

- 近 37 次提交：`docs` 变更 294 次 > `focustrail_flutter` 249 次；202 PNG、92 JSON、47 MD。
- `docs/globe-baseline/` 75 MB / 250 文件 / 155 PNG；`d785104` 单提交 141 文件 / +19,956 行。
- `a7-handover.md` 368 行、`a7-report.md` 317 行、`a7/web/metrics.json` 965 行、`a7/web/walkthrough.json` 4,800 行；每轮走查还要更新报告、计划状态行、交接文档。
- `AGENTS.md` 要求：改 ARB 同提交跑 `pseudo` + `gen-l10n`；提交前全量门禁；golden 以 Windows 为基准；关键基线变化同步更新 `docs/dev-iteration-speed-plan.md` 或对应 `docs/*.md`。

**为什么拖慢**：这些产物对复杂视觉迁移有价值，但它们把"完成"的定义从"代码通过验证"扩大到"构建 + 走查 + 指标 + 截图 + 报告 + 计划回写 + 交接文档"。对一个小改动，记录成本可能超过代码成本；75 MB 二进制进 Git 又反过来拖慢 clone/checkout/CI 和磁盘。

### R5｜变更扇出（线性级，长期）

**证据**：

- i18n：4 份真实 ARB（约 1,257–1,702 行）+ 1 份伪语言（1,206 行）+ 生成物（28,410 行）；改一个文案要同步 4 份 ARB、跑 pseudo、跑 gen-l10n。
- 平台双写：`providers_io` / `providers_web`、`io_focus_store` / `web_focus_store`（2026-12-15 计划已记录，co-change 6 次）。
- solo/party 重复：海报生成/保存/分享、3-2-1 倒计时、进度公式（2026-12-15 计划 §11.4 已记录）。
- 地球视觉：22 个文件 6,471 行 + 7 个 shader 1,400 行 + 5.4 MB 资产；视觉参数、shader、Dart 状态机、golden、文档分散。
- 近期 churn 集中在 globe/map/focus，说明当前"小改动"大概率落在这个高扇出簇。

**为什么拖慢**：改一处要动多处、测多处；漏一处往往等 golden/走查/用户才发现。

### R6｜工具链与引导摩擦（线性级，容易修）

**证据**：

- fresh worktree 无 `.dart_tool/package_config.json`：直接 `flutter analyze` 报 31,419 issues（20.7 s），先 `flutter pub get`（12.6 s）才正常。新 worktree/新 agent 会话/新机器都会踩。
- `run_gates --smoke` 仍跑 pub-get（12 s）+ format（9 s）+ analyze（26–66 s）+ check-layers（5 s）+ fn-scan（4 s）+ 3 个测试文件（约 45 s），合计 140 s；README 目标 <60 s。
- `run_gates` 串行执行所有步骤（为避免 `.dart_tool` 锁竞争，这是对的），但纯 Dart 检查（format/check-layers/fn-scan/i18n）彼此可以并行，且不必每次 smoke 都跑。
- 本地 `run_gates` 不跑 i18n/check-content/gen-l10n/pseudo 新鲜度，CI 跑；本地绿、CI 红是结构性可能，当前 master 就是 i18n 红。
- CI 5 个 job（analyze+test、golden Windows、build web、build apk、build ios），每个都从 `flutter pub get` 开始冷编译；`analyze-and-test` 还带 `--coverage`。未实测 CI 总时长（本机访问 origin 失败），但按本地冷编译成本推断，PR 反馈至少是 10 分钟级。
- `docs/dx-baseline.md` 停在 2026-12-15；没有持续仪表盘，优化效果不可证明。

### R7｜认知负荷（线性级，长期）

**证据**：当前最大手写文件 2,257 / 2,203 / 1,916 / 1,732 / 1,698 行；`fn_scan` 仍报多个 >200 行函数（如 `schedule_grid.dart:165` 215 行、`archive_view.dart:41` 204 行）。2026-12-15 计划记录 22 个 ≥600 行文件、5 个 >300 行 `build()`。

**为什么拖慢**：影响"找插入点/敢不敢改"，不直接拖慢编译；但会放大 `T_locate + T_edit`，且随团队/agent 数量放大。注意：这些大文件多数 churn 低（如 `journal_layout_engine`、`journal_models`、`onboarding_pages`），**不要为拆而拆**；优先处理高 churn 的 globe/map/focus 簇。

---

## 5. 建议怎么改（按优先级；本文不执行）

> 每条都给出"解决什么 / 预期收益 / 成本与风险 / 验收"。收益是方向性估计，除标注"实测"外，落地后需用 `measure_dx` 复测。

### P0｜先救环境与引导（0.5–1 天，收益最大）

| ID | 动作 | 解决什么 | 预期收益 | 成本/风险 | 验收 |
|---|---|---|---|---|---|
| P0-1 | **释放 C 盘**：清理 `AppData/Local/Temp`（1.7 GB）、`focustrail_flutter/build`（227 MB，可重建）、旧 `gates_log`/截图/临时日志；`git gc --prune=now` 清 110 MB garbage；把 `TEMP/TMP` 指向 D:（22 GB 可用）；目标 C 盘 ≥15 GB 可用 | R1 磁盘满/写盘失败/抖动 | 编译/测试不再因磁盘抖动变慢或失败；CI/本地都受益 | 低；注意不要删用户文件/未提交改动；`build/` 可重建 | `df -h /c` ≥15 GB；连续 3 次 `flutter test` 无 `errno 112`/超时 |
| P0-2 | **给内存留余量**：关闭不用的 Chrome/IDE/后台；把重活（全量测试、release build、走查）放到云机器或 CI；本机只做编辑 + 热重载 + 单文件测试；若长期本机开发，升级到 16 GB 内存 | R1 内存 <1 GB/换页 | 单文件测试/analyze 时间稳定；走查帧率不再被内存拖垮 | 中（云机器有成本；升级内存有成本） | 测试期间可用内存 ≥2 GB；analyze 波动 <20% |
| P0-3 | **把工作区/构建缓存迁到 D: 或云**：当前 worktree 在 C:（490 MB，且 C 盘只剩 2.9 GB）；D: 有 22 GB。可把仓库/worktree 放 D:，或把 `build/`、pub cache、Chrome profile 指到 D:；或直接用云端 workspace 跑重活 | R1 磁盘/IO | 构建/测试不再和系统盘抢空间 | 低—中；迁移路径需更新脚本/IDE 配置 | C 盘不再因本仓库增长；构建目录在 D: |
| P0-4 | **修 fresh worktree 引导**：`run_gates` / 启动脚本检测 `.dart_tool/package_config.json`，缺失时自动 `flutter pub get`；README/AGENTS 写明"新 worktree 先 pub get"；或提供 `tool/bootstrap` 一键脚本 | R6 31,419 误报/12.6 s 冷启动 | 新会话/新机器不再被 analyze 误报吓到；少一次无效排查 | 低 | 新 worktree 直接跑 `run_gates --smoke` 不报 31k issue |
| P0-5 | **修当前 master 的 i18n 红**：`cinematic_tokens.dart` 两处文案改 `AppLocalizations` 或加 `// i18n-ignore`（若确属调试/内部标签）；`globe_scene.dart:178` 的 `debugPrint` 改英文或加豁免 | R6 本地/CI 门禁不一致；红基线 | CI 恢复绿；小改动不再先修旧账 | 低 | `dart run tool/i18n.dart` 通过；CI `analyze-and-test` 绿 |
| P0-6 | **重建基线**：跑 `node tool/measure_dx.mjs`，把今天的 analyze/单测/smoke/全量/golden/build web/走查耗时写入 `docs/dx-baseline.md`；之后每次优化复测 | R6 无仪表盘 | 优化可证明、回归可见 | 低 | `docs/dx-baseline.md` 有 2026-12-25 数据；`gates_log` 有记录 |

### P1｜把验证拆成"秒级内环 / 分钟级快路径 / 提交前全量"（2–4 天）

| ID | 动作 | 解决什么 | 预期收益 | 成本/风险 | 验收 |
|---|---|---|---|---|---|
| P1-1 | **测试分层**：把 65 个纯 `test()` 文件（domain/data/纯逻辑）与 53 个 widget 文件分开；日常先跑受影响纯逻辑测试 + 对应 feature widget 测试；全量只在提交前/CI。给 `run_gates` 增加 `--fast`（或 `--changed`）：按 import 图 + feature→test 映射保守选测，映射不到/触及 app/core/data/domain/l10n/shared 就回退全量；CI 始终跑全量兜底 | R2 固定成本；小改动等全量 | 单 feature 改动验证从 4m44s 降到 1 分钟内（方向性）；漏检由 CI 全量兜底 | 中；选测启发式需回放历史提交验证 0 漏检（2026-12-15 计划因回放成本放弃；可改为"本地选测 + CI 全量"降低风险） | 本地 `--fast` 单 feature 改动 <90 s；CI 全量仍绿；回放样本 0 漏检 |
| P1-2 | **修 golden 运行方式**：`run_gates` 的 golden 步骤改为显式列出 8 个 golden 测试文件（`test/golden/*.dart` + `test/features/journal/passport_golden_test.dart` 等），不要用 `--tags golden` 让 runner 加载全部 118 个入口；本地只跑受影响 golden 文件；`--update-goldens` 只对受影响文件 | R2 golden 3m40s 中约 2m36s 是启动/编译 | 预计 golden 从 3m40s 降到约 1 分钟（需实测）；CI golden job 也受益 | 低；注意 feature 目录里的 golden 文件也要列全 | `flutter test --no-pub <8 个文件>` 墙钟 ≤60–90 s；golden 全绿 |
| P1-3 | **让 `--smoke` 真正 <60s**：package_config 存在时跳过 `pub-get`；把 format/check-layers/fn-scan/i18n 等纯 Dart 检查并行（不与 flutter test/build 并发）；smoke 只保留 analyze + 3 个冒烟测试（或把 analyze 移到 pre-commit）；把 i18n/check-content/gen-l10n 新鲜度加入本地快路径，消除本地/CI 差异 | R6 smoke 140s；本地/CI 不一致 | `--smoke` 从 140s 降到 <60s；本地能提前发现 CI 会红的问题 | 低—中；并行纯 Dart 工具需确认不写同一缓存 | `node tool/run_gates.mjs --smoke` <60s；本地与 CI 检查项一致 |
| P1-4 | **降低 widget 测试启动成本**：共享 harness 预加载 catalog/fonts；减少每个用例的 `DemoSeeder` 全量 seed（用最小 fixture）；对不需要资产的纯测试用 `--no-test-assets`；实测 `flutter test -j 2/4` 在 8 GB 机器上的墙钟时间（低内存下盲目加并发可能更慢）；缓存 `loadCatalogFromDisk` | R2 745 用例 4m44s；23 个文件启动完整 App | 全量测试预计降 30–50%（方向性）；单文件测试更稳 | 中；改 harness 可能影响测试隔离，需逐个验证 | 全量非 golden ≤2–3 分钟；单文件 ≤20 s；测试全绿 |
| P1-5 | **CI 分层与缓存**：PR 快速 job（format/analyze/纯逻辑测试）与慢 job（widget 全量/golden/build web/apk/ios）分离；按路径过滤（docs-only 不跑 Flutter；web build 只在 `focustrail_flutter/web`、`assets`、`shaders`、`lib` 变更时跑；android/ios 只在对应目录变更时跑）；缓存 pub、Flutter SDK、build 产物；`concurrency` 取消旧运行；fail-fast；把 `--coverage` 移到 nightly 或单独 job | R6 CI 5 个冷 job；PR 反馈 10 分钟级 | PR 快速反馈 <5 分钟；节省 CI 分钟数 | 中；路径过滤要保守，避免漏跑；缓存 key 要正确 | PR 快速 job <5 分钟；慢 job 只在需要时跑；主分支全量绿 |

### P2｜Web 视觉内环与产物治理（2–5 天）

| ID | 动作 | 解决什么 | 预期收益 | 成本/风险 | 验收 |
|---|---|---|---|---|---|
| P2-1 | **把内环和验收环分开**：视觉调参用 `tool\use-flutter.cmd run -d chrome` 热重载（秒级）或真机/GPU 浏览器；用 widget/golden 做确定性状态机检查；`flutter build web --release` + 走查只做里程碑验收，不做每次调参 | R3 release build 4.5–5.3 分钟 + 走查 7–10 分钟 | 视觉调参内环从 15–25 分钟降到秒级/分钟级；减少 5 轮走查式返工 | 低—中；需要确认热重载对 shader/资产的刷新行为；真机/GPU 环境需准备 | 改一个视觉参数到看到效果 ≤30 s（热重载）；里程碑走查 1 次通过 |
| P2-2 | **给走查加 quick 模式**：单视口/3 帧/跳过 screencast；并行三视口；减少等待；用 GPU 或真机浏览器替代 SwiftShader；只在需要逐帧指标时跑完整模式 | R3 走查 7–10 分钟；5.6–7.5 fps 不可测 | 快速走查 ≤2 分钟；完整走查保留给验收 | 低；quick 模式不能替代完整验收，需在文档标明 | `--quick` ≤2 分钟；完整模式仍可跑 |
| P2-3 | **截图/报告资产治理**：`docs/globe-baseline/` 75 MB / 155 PNG 移出 Git 主库（Git LFS、对象存储、Drive 或 CI artifact），仓库只保留最终基线图；PNG 压 WebP/压缩；每轮中间截图/指标不入库；报告由 `metrics.json` 自动生成，减少手写 300 行报告 | R4 文档仪式；R1 磁盘/git 体积 | 仓库/克隆/CI checkout 变小；每轮记录成本下降 | 中；需要迁移历史资产、更新文档链接；LFS 有配额成本 | `docs/globe-baseline` 入库体积 ≤5–10 MB；单轮中间产物不入库 |
| P2-4 | **定义"小改动快路径"**：在 `AGENTS.md` 增加改动类型→验证矩阵：文案/样式（热重载 + 受影响 widget/golden + `--smoke`）；逻辑（受影响单测 + `--fast`）；数据层（io/web 双测 + 真机/集成）；视觉地球（热重载调参 + 里程碑 release 走查）；原生（对应平台构建）。全量门禁/CI 异步跑，不阻塞小改动提交 | R4 仪式；R2 固定成本 | 小改动端到端从"全量门禁 + 走查 + 报告"降到"快路径 + 异步全量" | 低—中；需要团队约定，避免绕过必要验证 | 小改动（文案/样式）端到端 ≤10 分钟；全量仍在合并前通过 |

### P3｜收敛扇出与长期可维护性（1–3 周）

| ID | 动作 | 解决什么 | 预期收益 | 成本/风险 | 验收 |
|---|---|---|---|---|---|
| P3-1 | **i18n 工具化**：给 `tool/i18n.dart` 加 `add`/`sync` 命令，一次更新 4 份 ARB + pseudo + gen-l10n + 校验；生成物继续 `linguist-generated`；把 i18n 检查加入本地快路径 | R5 文案扇出；R6 本地/CI 不一致 | 改文案从"手工 4 文件 + 2 命令"变成 1 条命令；少漏 key | 低—中；需要设计 key 命名/占位符校验 | 新增一个 key 只需 1 条命令；CI 新鲜度检查通过 |
| P3-2 | **收敛 solo/party 重复**：按 2026-12-15 计划 §11.4，先补"同参同数"characterization 测试，再抽 `PosterActions`（海报生成/保存/分享）→ `SessionSummary`（进度/有效分钟/里程）；`PreSessionCountdown` 可选 | R5 结算/海报改两处 | 结算/海报类改动文件数 2→1；少漏一处 | 中；需先固化行为，golden 不能变 | 改海报/结算文案只动 1 个文件；golden 无 diff |
| P3-3 | **收敛平台双写**：`io_focus_store` / `web_focus_store` 抽共享行为 + 平台 adapter，参数化双测 | R5 数据层改两份 | 数据层新增行为只改 1 个 adapter + 共享测试 | 中；web 内存态行为不完全等价，需明确差异 | 新增平台差异只改 adapter 一处；双测通过 |
| P3-4 | **按变更原因拆热点**：优先 globe/map/focus 高 churn 簇；把 State 动作移入 controller、把 section widget 搬到独立文件；不要为拆而拆低 churn 大文件（`journal_layout_engine`、`journal_models`、`onboarding_pages`） | R7 认知负荷 | 改一个区块只读对应文件；`build()` 主体变短 | 中—高；纯搬迁也需 golden/测试兜底 | 热点文件 `build()` <120 行；golden 无 diff |
| P3-5 | **持续度量**：每月跑 `measure_dx`；把 analyze/单测/smoke/全量/golden/build web/走查/PR 反馈时间做成看板；回归即修 | R6 无仪表盘 | 优化可证明；防止再次退化 | 低 | 每月有基线记录；关键指标不退化 |

---

## 6. 不要做什么（常见误区）

1. **不要靠"拆文件"降编译时间**。Dart 增量编译按库/文件图工作，拆文件不减少总编译图，反而增加 import/part 维护成本；拆文件只降低阅读面，且要按变更原因拆。
2. **不要删测试/跳过 golden 换速度**。失去回归保护后，一次线上/视觉回归的修复成本远高于省下的几分钟。正确做法是分层、选测、CI 全量兜底。
3. **不要只升级 CPU 不解决磁盘/内存**。当前 C 盘 2.9 GB、内存 <1 GB 是更直接的瓶颈；换 CPU 但磁盘仍满、内存仍换页，收益有限。
4. **不要并发跑两个 `flutter test` / `flutter build`**。`.dart_tool` 锁竞争会挂起（2026-11-26 已观察到 P7）；纯 Dart 检查（format/check-layers/fn-scan/i18n）可以并行，但不要和 flutter test/build 抢。
5. **不要每轮视觉小改都走 release build + 全量走查 + 全量门禁 + 300 行报告**。把"调参内环"和"里程碑验收"分开；验收频率降下来，内环速度提上去。
6. **不要手工编辑生成物**（`lib/l10n/generated/**`、`app_database.g.dart`、`app_zh_XA.arb`）；也不要提交临时截图/日志/`gates_log`。
7. **不要用"行数"给优化对象排序**。按 churn × complexity / co-change 排序；低 churn 的大文件不是痛点。
8. **不要把"本地 smoke 绿"当成"CI 会绿"**。本地 `run_gates` 目前不跑 i18n/生成物新鲜度；要么补齐，要么明确文档说明。

---

## 7. 建议的验收指标（落地后复测）

| 指标 | 当前（2026-12-25） | 建议目标 | 测量方式 |
|---|---|---|---|
| C 盘可用空间 | 2.9 GB（97% 满） | ≥15 GB | `df -h /c` |
| 测试期间可用内存 | 0.6–0.8 GB | ≥2 GB | 任务管理器 / `wmic OS get FreePhysicalMemory` |
| fresh worktree 首次 analyze | 31,419 误报（未 pub get） | 0 误报（自动 pub get） | 新 worktree 直接跑 `run_gates --smoke` |
| `flutter analyze --no-pub` | 26.5 s（波动到 66 s） | ≤25 s 且稳定 | `measure_dx` |
| 单文件测试 | 44.9 s | ≤20 s | `measure_dx` |
| `--smoke` | 140.4 s | <60 s | `run_gates --smoke` |
| 全量非 golden | 4 分 44 秒（745 用例） | ≤2 分钟（分层/选测/并行后） | `run_gates --skip-builds --skip-golden` |
| golden | 3 分 40 秒（18 用例） | ≤60–90 s（显式文件） | `flutter test --no-pub <golden files>` |
| `--skip-builds` | 540.1 s | ≤3–4 分钟 | `run_gates --skip-builds` |
| `flutter build web --release` | 267.8–319 s | ≤3 分钟（缓存/机器/内环分离后） | `measure_dx` |
| Web 走查 quick | 7–10 分钟（完整） | ≤2 分钟（quick）；完整保留验收 | 走查脚本计时 |
| PR 快速 CI 反馈 | 未实测（结构上 5 个冷 job） | ≤5 分钟 | CI 计时 |
| 小改动端到端（文案/样式） | 15–25 分钟+ | ≤10 分钟 | 人工记录 5 次取中位数 |
| 视觉调参内环 | 15–25 分钟/轮 | ≤30 秒（热重载） | 秒表 5 次取中位数 |
| `docs/globe-baseline` 入库体积 | 75 MB / 155 PNG | ≤5–10 MB（最终基线） | `du -sh` |

---

## 8. 附录：复现命令与原始数据

### 8.1 环境

```bash
wmic cpu get NumberOfCores,NumberOfLogicalProcessors,Name
wmic OS get TotalVisibleMemorySize,FreePhysicalMemory
df -h /c /d
du -sh /c/Users/<user>/AppData/Local/Temp
where flutter
cd focustrail_flutter && cat .dart_tool/version
```

### 8.2 单步耗时（当前 worktree）

```bash
cd focustrail_flutter
time D:/flutter-3.47.9/bin/flutter.bat pub get
time D:/flutter-3.47.9/bin/flutter.bat analyze --no-pub
time D:/flutter-3.47.9/bin/flutter.bat test --no-pub test/core/widgets/bottom_nav_test.dart
time D:/flutter-3.47.9/bin/flutter.bat test --no-pub --exclude-tags golden
time D:/flutter-3.47.9/bin/flutter.bat test --no-pub --tags golden
D=/d/flutter-3.47.9/bin/dart.bat
time $D format --output=none --set-exit-if-changed lib test tool
time $D run tool/check_layers.dart
time $D run tool/fn_scan.dart --max-lines=200
time $D run tool/i18n.dart
```

### 8.3 规模与产物

```bash
cd focustrail_flutter
find lib -name '*.dart' | wc -l
find lib -name '*.dart' -exec cat {} + | wc -l
find lib -name '*.dart' ! -name '*.g.dart' ! -path '*/l10n/generated/*' -exec cat {} + | wc -l
find test -name '*_test.dart' | wc -l
find test -name '*.png' | wc -l
du -sh assets build .dart_tool test ../docs ../web
cd ..
git count-objects -vH
du -sh docs/globe-baseline
find docs/globe-baseline -type f | wc -l
find docs/globe-baseline -name '*.png' | wc -l
```

### 8.4 近期提交构成

```bash
git log --since=2026-12-20 --name-only --pretty='' | grep -v '^$' | awk -F/ '{print $1}' | sort | uniq -c | sort -rn
git log --since=2026-12-20 --name-only --pretty='' | grep -v '^$' | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -15
git log --since=2026-12-20 --pretty='%h' | while read h; do git show --stat --format='' $h | tail -1; done
```

### 8.5 当前 i18n 失败位置

```bash
cd focustrail_flutter
dart run tool/i18n.dart
# lib/features/explore/globe/cinematic_tokens.dart:12  '电影写实'
# lib/features/explore/globe/cinematic_tokens.dart:13  '航天摄影级大气散射与克制泛光'
# lib/features/explore/globe/globe_scene.dart:178      debugPrint('[explore-globe] 场景加载失败: $e')
```

### 8.6 数据口径说明

- 今天实测在 fresh worktree 上完成，首次运行包含 `build/test_cache`（123 MB）与 `build/unit_test_assets`（105 MB）重建；因此全量测试 4m44s、golden 3m40s 含冷启动成本。`a7-report` 的 `--skip-builds` 540.1 s 是在已有缓存的原仓库测得，可互相印证"全量门禁约 9 分钟"。
- `--smoke` 140.4 s、`--skip-builds` 540.1 s、`build web` 267.8/319 s、走查 7–10 分钟引自 `docs/globe-baseline/a7-report.md` 与 `a7-handover.md`（2026-12-25 同一天）。
- CI 总时长未实测：本机访问 `origin` 失败（`Recv failure: Connection was reset`），无法读取 CI 运行记录；CI 结构来自 `.github/workflows/flutter-ci.yml`。
- 本文所有"预计/方向性"收益均未执行验证，落地后需用 `tool/measure_dx.mjs` 复测；不要把它们当作承诺值。

---

*本文只做诊断与建议，未修改任何代码、配置、依赖或生成物。*
