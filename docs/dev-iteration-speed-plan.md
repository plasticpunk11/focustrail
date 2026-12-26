# 开发迭代提速计划

> 仓库：`focustrail_flutter`（Flutter 移动端）
> 制定日期：2026-12-15　｜　基线提交：`c19894b`
> 修订：v1.1（2026-12-15）新增 §11「三项决策与落地」；据此修订 P1-1 / P2-1 / P3-1、§9.1 资产目标、§10 时间盒、附录 B。
> 修订：v1.2（2026-12-15）§11.2 改为「两条 web 并存」：预览走 Flutter web，`web/` 作 Flutter 完成后移植的上线网页版；新增 W-3「3D 共享 `focus_map.html`」，消除预览期 3D 缺口。
> 修订：v1.3（2026-12-15 10:30）复测基线：更正「UI 零依赖 data/domain-services」的表述与 SDK 现状（`.dart_tool` 已是 3.47.9，漂移入口在 PATH 上的 3.50.2）；P0-1/P0-2 改为机制性约束；新增 §12「当前代码没有考虑到的 7 件事」。
> 修订：v1.4（2026-12-15 10:36）两项待确认均已确认并落档：W-4 `web/` 移植前停止新增功能；`src/` 空目录已删除。新增 §13「执行后的量化预期」。
> 修订：v1.5（2026-12-15 10:50）独立复审：新增 §2.4（11 项误判/非最优解及证据）；修正门禁耗时基线、字体/资产收益、Dart 跨文件私有性、拆文件顺序、P0-1 不删全局 PATH、W-2 ignore 规则与 W-3 删除范围；§9/§11/§13 同步。
> 修订：v1.6（2026-12-15 11:00）明确 P0-1 保证边界：仓库级配置不能覆盖裸 `flutter`；补充"用户 PATH 前置 3.47.9、保留 3.50.2"作为本机级可选加固（需确认），并改写 §2.4 R6。
> 修订：v1.7（2026-12-15 11:00）**P0-1 定稿**：用户确认采用两层方案——仓库级（`.vscode` + wrapper + `run_gates` 预检）+ 本机级（将 `D:\flutter-3.47.9\bin` 前置到用户 PATH，保留 3.50.2 在后）；"需确认/可选"表述全部移除，写入 §7 P0-1、§2.4 R6、附录 B.1。
> 修订：v1.8（2026-12-25）执行环境迁移与门禁快路径：`build/` junction 到 D、`TEMP/TMP` 指到 D、清理 C 盘临时文件；`run_gates` 新增 `--fast`、跳过无效 `pub-get`、并行纯 Dart 检查、显式 golden 入口、补齐 i18n 检查；修复 master i18n 红；CI 加并发取消/超时/显式 golden。实测与复审见 §14。
> 目标：把「一个小修改从动手到确认通过」的时间压下来，并让它可度量、可回归。

---

## 0. 结论摘要

1. **上一轮"不是架构问题"的结论成立，但排序依据错了。** 架构本身干净（feature 交叉依赖 0、反向依赖 0；UI 不碰 database/repository，24 个 UI 文件只经 `data/providers.dart` 读 provider，32 个 UI 文件直接用纯 domain service）。真正的时间去向不在"模块职责是否混乱"。
2. **第一优先级是工具链确定性，不是代码结构。** 项目锁 Flutter 3.47.9：`.dart_tool/version` 与 `package_config` 当前都是 3.47.9，门禁也走绝对路径 `D:/flutter-3.47.9/bin/flutter.bat`；但交互终端的 `flutter` 仍解析到 `D:/Download/flutter`（3.50.2）。跑一次门禁是 3.47.9，随手敲一次 `flutter run` 就是 3.50.2——两套工具链来回切换会让 kernel/dill 缓存整体失效、退化为全量重编。这是乘数级问题——它让其它所有优化的收益归零。
3. **第二优先级是"冷启动/提交前的固定成本 + 验证成本"**：assets 93.3 MiB（字体 46.10MB，其中单个 `NotoSerifSC.ttf` 23.96MB）、16 个原生插件、509 个用例 + 129 张 golden 串行跑。**门禁耗时被上一版低估**：11-27 日志里 245 用例时 tests 步骤 74s、整轮约 114s；现在 509 用例，全量（不含构建）预计 2.5–3.5 分钟。`build/test_cache` 122MB + `unit_test_assets` 103MB 是缓存，只在首次/资源变化时重建，不是每次测试都付。资产也不在热重载路径上，只在冷启动/安装/构建时收费。
4. **第三优先级是"变更扇出"，而不是"文件多大"**。co-change 分析显示存在三个稳定的耦合团：专注流程（4 个页面 + controller 总是一起改）、地图（6 个文件一起改）、平台双写（`*_io.dart` / `*_web.dart` 必须成对改）。这才是"改一处要动好几处"的来源。**其中专注簇的成因已在 §11.4 核实并修正**：不是"状态判定分散在多个页面"（计时真源本就唯一），而是 solo / party 两种归宿各写一遍会话前倒计时与海报三连。
5. **大文件清单不止 13 个。** 按 600 行口径是 22 个；按 `churn × 行数` 排序后，真正的高频痛点是 `trail_map`、`focus_session_view`、`home_view`、`settings_view`、`route_detail_sheet`，以及**不在原清单里**的 `settlement_view`（666 行但 churn=8）、`focus_session_controller`（547 行 churn=7）、`bottom_nav`（588 行 churn=7）。**但拆文件不是第一解法**：这 5 个页面已有 15–25 个私有 section widget，过载的是 State 里的动作方法与 300+ 行 `build()` 编排；先移职责、再抽 section widget、最后才拆文件（§2.4 R3）。
6. **`lib/l10n/generated` 不应该拆。** 它是 gen-l10n 的单一输出，拆了会被下次生成覆盖，且编译收益远小于维护成本。要治的是"人工维护面"和"diff 可见性"，不是生成物本身（详见 §5）。伪语言 `app_zh_XA.arb` 已由 `dart run tool/i18n.dart pseudo` 生成，不需要再"改成脚本派生"，缺的是 CI 新鲜度校验（§2.4 R7）。
7. 存在一项被忽略的产品级扇出：**同一产品曾有三套实现**——Flutter app、`web/`（Next.js 16 + Cloudflare，12 月仍在改，未入库）、`src/`（**空目录骨架，0 文件**，已删）。需求如果在多端并行，任何"小修改"都要乘 2 或 3。**本轮已决（§11.2）**：两条 web 并存（预览 = Flutter web；上线 = `web/` 在 Flutter 完成后移植），3D 收敛到 `assets/webview/focus_map.html` 一份实现——确定可删 `Focus3DMap.tsx` 335 行，`FocusMap.tsx` 372 行需先解决 `/experience` 页依赖，净减 335–707 行；`src/` 空目录已确认清理（2026-12-15），`web/` 移植前停止新增功能（W-4 已确认）。

---

## 1. 方法：先把"慢"拆成可测的量

"慢"是一个复合指标。按第一性原理拆开：

```
T_lead_time = T_定位 + T_编辑 + T_编译/热重载 + T_验证 + T_收尾(diff/review) + T_环境排障
```

每一项的主导因素完全不同：

| 分量 | 主导因素 | 代码行数的影响 |
|---|---|---|
| T_定位 | 文件粒度、命名、搜索 | 次线性（有 IDE / grep） |
| T_编辑 | 单文件复杂度、耦合团 | 次线性 |
| T_编译/热重载 | 变更影响文件数 × 单文件成本 + 固定启动成本 | 几乎无关 |
| T_验证 | 测试套件规模 × 并行度 + 构建产物 | 弱相关 |
| T_收尾 | 生成物、格式化、diff 面积 | 弱相关 |
| T_环境排障 | 工具链确定性 | 无关 |

**推论：** 优化顺序应按"影响每一次修改的乘数"排，而不是按"代码看起来多不多"排。行数只影响前两项，且影响是次线性的；编译与验证是固定成本，改一行和改一百行往往一样贵。

### 1.1 本计划使用的度量口径

| 指标 | 定义 | 测量方式 |
|---|---|---|
| 热重载延迟 P50 | 保存到界面更新 | 手工秒表 × 10 次，或 `flutter run --verbose` 时间戳 |
| 冷/增量构建时间 | `flutter build web --release` 全量与二次 | 同上 |
| 单测最小编译成本 | 单文件 `flutter test` 用时 | `time flutter test <file>` |
| 分析成本 | `flutter analyze --no-pub` | 同上 |
| 变更扇出 | 一次提交触及的源文件数中位数 | `git show --stat` |
| 变更耦合 | 同提交共现次数 | co-change 统计（见附录 A） |
| 热点分 | `churn × 行数` | 同上 |

### 1.2 这属于什么领域，专家会怎么做

这个问题不属于"架构设计"，它横跨四个成熟领域：

| 领域 | 关注点 | 代表方法 |
|---|---|---|
| **开发者体验工程（DevEx / DPE）** | 反馈回路时长、认知负荷、心流保持 | DORA 四指标（尤其是 change lead time）、DevEx 三要素框架、DX 预算与 SLO |
| **构建系统性能** | 增量正确性、构建图、缓存命中 | 可复现构建（hermetic）、构建扫描（build scan）、固定成本 vs 边际成本分析 |
| **可维护性分析** | 代码演化、热点、变更耦合 | CodeScene / Adam Tornhill 的 hotspot（churn × complexity）、co-change、change coupling |
| **本地化工程** | 生成链、翻译工作流、伪本地化 | 单一真源（ARB）、生成物不入 review、伪语言自动派生 |

上述领域有一个高度一致的共识，恰好推翻"代码太多所以慢"的直觉：

1. **先测量，再优化。** 没有 P50/P90 数据前不动手；凭体感优化通常改错地方（本计划 §2.2 就是这个错误的实例）。
2. **把非确定性当缺陷修。** 工具链漂移、缓存失效、环境差异，比"慢"更昂贵——因为它们让每次测量的结论都不可复现。这是本计划的 P0。
3. **以"变更"为分析对象，不以"代码"为分析对象。** 行数是静态属性，churn 与 co-change 才是动态属性；优化对象应该是"经常一起改的那组文件"。
4. **区分固定成本与边际成本。** 改一行和改一百行付同样的编译/验证费，说明瓶颈在固定成本，拆文件不会改善。
5. **生成代码不进人的视野。** 生成物可复现、可折叠、不手改；治理对象是"人工维护面"。
6. **扇出靠收敛所有权解决，不靠拆分解决。** 拆文件降低阅读量，只有收敛状态才能降低"要改几处"。
7. **重构前先固化行为。** 对没有测试覆盖的耦合团，先写 characterization test（Feathers），再动结构。

**"不考虑沉没成本"的正确用法：** 不是"推倒重写"，而是"假设今天从零开始，会不会做成这样"。按这个标准检验：
- 分层结构（app/core/domain/data/features）——会，而且现在比 11 月更干净；
- Flutter 选型与 Riverpod 手写 provider——会；
- 把 1,069 条文案塞进单个 ARB 加生成物入库——**不会**，会分域并让生成物隐形；
- 让专注状态分散在 4 个页面各自判定——**不会**，会收进一个 selector；
- 仓库里同时躺着 `web/`、`output/`（以及早先的 `src/` 空壳）、`.box-agent-scratch/` 和两套 SDK——**不会**。

结论：需要重做的是**环境层与资产层**，不是应用骨架。

---

## 2. 上一轮判断复盘

### 2.1 站得住的（有实测支撑）

| 结论 | 证据 | 状态 |
|---|---|---|
| feature 之间零交叉 import | `grep` 实测 0 处 | ✅ 成立 |
| UI 不直连数据库/仓库 | 75 个 UI 文件，`data/database` 与 `data/repositories` 命中 0 | ✅ 成立 |
| UI 只经唯一入口读数据 | 24 个 UI 文件 import `data/providers.dart`（规则 9 允许的唯一入口），未绕过 | ✅ 成立（设计允许） |
| UI 直接用纯 domain service | 32 处（如 `archive_analytics`），无状态、可单测 | ✅ 成立（设计允许） |
| `features/core/shared → app` 反向依赖已清零 | 实测 0 处（11 月评审时为 133 处） | ✅ 成立，且比评审时更好 |
| 双 SDK 漂移导致全量重编 | PATH 的 `flutter`=3.50.2；项目钉 3.47.9（README / gates / CI）；复测时 `.dart_tool/version`=3.47.9、`package_config` 指向 `D:/flutter-3.47.9` | ✅ 成立，升为 P0；漂移入口在交互终端，不在生成物 |
| 门禁是全量串行 | `tool/run_gates.mjs` 步骤顺序 | ✅ 成立 |
| 单次验证至少 30 秒级 | 实测 analyze 30s、单文件测试 26s | ✅ 成立 |

### 2.2 误判（3 处，需修正）

**M1｜用"行数"给优化对象排序，是错的度量。**
上轮说"13 个文件（4.6%）承载 34.3% 代码"，数字本身没错，但它回答的是"代码集中在哪里"，不是"改动集中在哪里"。按 `churn × 行数` 重排后，前 10 名里有 4 个不在原清单内，而原清单里 `journal_layout_engine`（2257 行）churn 仅 2、`journal_models`（1916 行）churn 仅 2、`onboarding_pages`（2203 行）churn 仅 2——**大而稳定，不是痛点**。反过来 `settlement_view` 只有 666 行，churn=8，是真正的高频改动点。行业内的标准做法（Adam Tornhill / CodeScene）就是用 churn × complexity 定位热点，而不是按体量排序。

**M2｜"改一句文案要同步 5 份 ARB"表述不严谨。**
实际是 1069 个 key × 5 份 ARB，但其中 `app_zh_XA.arb`（伪语言，1072 行）是给伪本地化测试用的派生文件，正常流程由工具生成，不应手工维护。人工维护面是 4 份。结论方向（文案改动放大 diff）成立，但成本被我高估了约 20%。

**M3｜"diff 噪音大"的判断方向对，但数字引用失真。**
实测最近 12 次提交的文件数为 274 / 108 / 104 / 60 / 60 / 31 / 25 / 11 / 11 / 9 / 9 / 7，**中位数 18**。上轮引用的"平均 56 文件/提交"是被两次 i18n 批量迁移（274、104）拉高的均值，不代表日常；但"日常只有 7–11 个文件"同样是我挑着说，也不准确。
准确表述：**中位数 18 个文件/提交，其中源码与测试大致成对出现**（例：`4eb9e22` 11 个文件含 1 个测试，`5b5f120` 60 个文件含 17 个测试）。这属于健康节奏，不是问题；真正被放大的只有批量迁移那两次。结论"提交面积不是瓶颈"保留，但依据要换成中位数与构成，而不是均值。

### 2.3 漏判（7 项，按影响排序）

**L1｜assets 体积被完全忽略。**
`assets/` 合计 93.3MiB（`du -sh` 94M）：journal 41M、images 24M、audio 18M、fonts 10M、其余 3M。其中 `assets/journal/fonts/NotoSerifSC.ttf` 单个 23.96MB，而同一字体族在 `pubspec.yaml` 里还挂了 `NotoSerifSC-Subset.ttf`（2.59MB）。字体合计 46.10MB，占资产一半。这是**冷启动/首次安装/构建打包/Web 首载**的固定成本（不在热重载路径上），与代码改动无关。

**L2｜16 个原生插件与 NDK 构建，被一句"依赖偏重"带过。**
`.flutter-plugins-dependencies` 中 android 插件 16 个，含 maplibre_gl（platform view）、flutter_soloud（CMake/NDK）、webview_flutter、flutter_local_notifications。历史记录里首次 release 构建曾耗时约 25 分钟（NDK 27 安装）。切平台（web ↔ android）意味着整套原生构建图重建。

**L3｜没有分析"变更耦合"，因此漏掉了真正的扇出来源。**
co-change 实测（38 次提交，涉及 lib）：
- `focus_session_view ↔ home_view` 7 次；`focus_session_controller ↔ focus_session_view / home_view / settings_view` 各 6 次；`settings_view ↔ settlement_view` 6 次。→ **专注流程四个页面 + controller 是一个耦合团**。（§11.4 已核实其机制：耦合来自 solo / party 两套归宿重复实现同一件事；计时与状态判定本身只有 `FocusTimerEngine` 一处。本节"状态语义调整要动 4–5 个文件"的说法过于笼统，以 §11.4 为准。）
- `trail_map ↔ trail_layers / focus_extras / overlay_host / app / bottom_nav` 各 6 次。→ **地图是第二个耦合团**。
- `providers_io ↔ providers_web` 6 次；`io_focus_store ↔ web_focus_store` 6 次，且都与 `app_database` 共现。→ **平台双写**：一次数据层改动天然要改两份实现。
- `catalog / enums / route ↔ settlement_engine / trek_progress_engine` 5 次。→ 领域模型团，属正常强内聚，不建议动。

**L4｜"同一产品三套实现"未纳入考虑。**
`web/` 是 Next.js 16.5 项目（maplibre-gl 6.21、zustand、Cloudflare Pages），`web/app/app/{explore,focus,routes,settlement}` 与 Flutter 的 feature 一一对应，12 月仍在修改，且 `.gitignore` 明确写着"web/ 新 Next.js 项目暂不入库"。`src/` 是**空目录骨架**（7 个目录、0 个文件），真正的早期 React+Vite 版只剩 `.box-agent-scratch/wandernote_src/` 一份 `react-example` 脚手架副本（20 个代码文件 / 9,338 行，Dec 12），不属交付物。若产品需求仍在多端推进，则"小修改"的成本要乘以端数——这已经超出 Flutter 架构范畴。

**L5｜`lib/dev` 的性质我上轮说错了——它不是死代码，但位置不对。**
实测引用关系：
- `dev/analytics_engine_reference.dart`（604 行）被 `test/domain/analytics_summary_test.dart` 与 `test/domain/golden_parity_test.dart` 引用，是 golden 对拍的**参考实现**，删除会直接破坏测试；
- `dev/theme_preview_page.dart`（429 行）被 `test/widget_test.dart` 引用，是 widget 测试的宿主页；
- `dev/map_style_smoke_page.dart` 被 dev 内的 `web_map_smoke_main.dart` 引用，是地图样式冒烟入口。

所以上轮"lib/dev 是死代码、可删"是**误判**。真实问题只有一个：**测试基准实现放在 `lib/` 下**，会进入 `flutter analyze` 的扫描范围、混淆"生产代码"边界，也被 `check_layers` 的豁免讨论反复提及。正确处置是移出 `lib/`（如 `test/support/`、`tool/`），而不是删除。

**L6｜工作区噪音会拖慢 IDE 索引、搜索与 AI 上下文。**
根目录存在 `node_modules/`（21 项）、`web/node_modules` + `web/.next`、`output/`（36 项）、`.box-agent-scratch/`（62 项，含一份完整项目副本 `head2`，其 `build/` 里有 51MB 的 dill）、139 个 PNG 入库（129 张 golden）。这些不在 Flutter 构建图里，但会让编辑器索引、全局搜索、`git status` 变慢，也让 AI 每次会话要过滤大量无关文件。

**L7｜测试与门禁的真实规模被低估。**
101 个测试文件、509 个用例、129 张 golden 基准（`test/` 11MB）。`run_gates` 串行执行且注释明确"绝不能并发跑两个 flutter test/build"。全量门禁 = 6 个分析/检查步 + 509 用例 + golden + `build web --release` + `build apk --debug`。这是"每次提交前要等很久"的直接来源，而它对"改一行"和"改一百行"收费相同。

### 2.4 v1.5 复审：误判、过时结论与"不是最优解"的地方（11 项）

> 本节是对 v1.4 的独立复审，不是新增建议。每条都给出可复现证据；被修正的正文已同步改掉，不留两套口径。

| # | 原判断（出处） | 复审结论与证据 | 已做的修正 |
|---|---|---|---|
| R1 | 全量门禁（不含构建）约 85s，目标 ≤60s（§9.1/§13） | **低估值**。`gates_log` 2026-11-27 全量轮：245 用例时 tests 步骤 74s（日志末尾 `01:14 +245`），整轮约 114s。当前 509 用例（2.08×），全量（不含 golden/构建）预计 **2.5–3.5 分钟**；原 85s 与"整轮 ≤60s"均不成立 | 基线改为日志实测 + 估算；日常只用 `--smoke`（11-27 实测 3 文件/23 用例 24s），全量只在提交前跑，不设 60s 目标（§3.7/§9.1/§13） |
| R2 | 拆出来的私有 widget 保持私有（§6.3 #4） | **技术错误**。Dart 的 `_` 私有符号不能跨库访问，移到新文件要么改公开名、要么 `part` | 改为：优先放 feature 内 `widgets/` 用清晰类名（仅 feature 内可见，不算公共 API）；`part` 只在强耦合 State 私有成员时用，不作默认（§6.3） |
| R3 | 先拆 `build()`，抽 `_buildXxx()` 就能降阅读量（§6.3 #2/P2-4） | **手段与目标不匹配**。同文件内抽 `_buildXxx()` 不减文件长度、不改状态依赖；这 5 个页面已有 15–25 个私有 section widget，真正过载的是 State 里的动作方法与 `build()` 编排 | 顺序改为：**移职责（动作进 controller）→ 抽有名字的 section widget 到文件 → 才考虑拆文件**；`build()` 行数只作手段，验收改为"打开文件数"（§6.3/P2-4） |
| R4 | 三款装饰体切 GB2312 一级，−6.37MB（§11.3 F-2） | **不是最优解**。①字体资产只影响冷启动/安装/构建，不在热重载路径，对"小修改慢"几乎无贡献；②旅行日记的高频内容正是地名，二级字/生僻字（黟县、婺源、甪直一类）会句中掉字体，破坏手账观感；③真正的包体杠杆是图片：46 张约 1200px JPEG 共 23.8MB，抽样 3 张重编码 q80 后为原体积的 **26–27%（−74%）** | F-2 移出提速主计划，降级为**可选包体专项**；提速计划只保留零渲染差异的 F-1（删同族冗余子集 −2.59MB）。图片重编码另列，不混入提速收益（§11.3/§13） |
| R5 | 图片/音频审计后 assets 可到 ≤78MiB（§9.1/P1-2） | **无依据**。按文件名扫描全部资产，仅 1 张图 `route_cover_camino-sarria.jpg`（0.53MB）未被引用；`maplibre-gl.js/css` 由 `focus_map.html` 的 `<link>/<script>` 引用，不是冗余 | 删除"≤78MiB"目标与承诺；P1-2 改为"引用扫描已完成，无可观删除空间"；包体改走可选图片重编码（§7/§9.1） |
| R6 | P0-1 推荐把 `D:/Download/flutter/bin` 从用户 PATH 移后（§7 P0-1） | **有副作用且没必要**。README 已有 `tool/use-flutter.cmd`；全局删 PATH 会影响其他项目/会话；`run_gates.mjs` 还硬编码 `D:/flutter-3.47.9`，换机不可移植。但仅靠仓库级配置**不能**让裸 `flutter` 变 3.47.9（当前 PATH 只有 3.50.2） | P0-1 定稿为两层（均已确认）：仓库级（`.vscode` + wrapper + `run_gates` 预检与 `FOCUSTRAIL_FLUTTER_SDK` 回退）+ 本机级（把 3.47.9 **前置**到用户 PATH，保留 3.50.2 在后，不删除）；并写明保证边界（§7 P0-1 下方） |
| R7 | 伪语言"应由脚本从 `app_zh.arb` 派生"（§5.4 S3） | **已存在，属于误判**。`tool/i18n.dart` 已有 `dart run tool/i18n.dart pseudo` 并生成 `app_zh_XA.arb`（`tool/i18n.dart:20,177-195`）。真正缺的是 CI 新鲜度校验：CI 只 diff `l10n/generated`，不重生成伪语言 | 改为：CI 增加 `dart run tool/i18n.dart pseudo && git diff --exit-code -- lib/l10n/arb/app_zh_XA.arb`；`.gitattributes` 标记 `app_zh_XA.arb` 为 generated（§5.4 S3） |
| R8 | W-3 移植时删 `Focus3DMap.tsx` + `FocusMap.tsx`，移植清单少 707 行（§11.2/§13） | **夸大**。`FocusMap.tsx`（372 行）被 `/experience` 页面直接使用（`web/app/experience/page.tsx:1,49`），不是 focus 流程里的重复 3D；只有 `Focus3DMap.tsx`（335 行）可确定被 iframe 替代 | 改为：确定可删 335 行；`FocusMap.tsx` 需先决定 `/experience` 是否改嵌入或保留，净减 335–707 行，不是保证 707（§11.2/§13） |
| R9 | assets 是"每次 `flutter run` 都要打包/推送"的固定成本（§4 第 2 层） | **表述夸大**。热重载不重传资产；资产成本只发生在首次/换设备安装、冷启动、构建打包与 Web 首载 | 措辞改为"冷启动/构建固定成本"；同时下调字体瘦身对"日常小修改"的权重（§4/§13） |
| R10 | W-2 给 `web/` 补入库快照；README 不用动（§11.2/P1-7） | **执行细节缺失**。根 `.gitignore` 有 `web/`，直接 `git add web` 加不进去，必须先改为忽略 `web/node_modules`、`web/.next`、`web/out` 等再入库；另外 README 首行仍写"对应 Web 版 `../src`（React 19 + Vite）"，`src/` 已删，文档失真 | W-2 增加 ignore 规则调整与验收（`git ls-files web` > 0）；P1-7 增加 README 同步（web/ 双轨说明、W-4、生成命令）（§11.2/§7） |
| R11 | `flutter run -d chrome` 一次修改 3 秒内可见的前提未核实（§11.2 W-1） | **可行，但命令要用 wrapper**。3.47.9 SDK 源码确认 Web hot reload 默认开启（`web-experimental-hot-reload` `defaultsTo: true`，flag 已标 deprecated）；裸 `flutter` 会落到 3.50.2，所以 W-1 命令必须是 `tool\use-flutter.cmd run -d chrome` 或先固定 SDK | W-1 命令改为 wrapper 形式；3s 仍只是目标，需 P0-3 实测（§11.2） |

---

## 3. 全量测量数据（2026-12-15）

### 3.1 代码规模

| 项 | 数值 |
|---|---|
| `lib/` Dart 文件 | 286 |
| `lib/` 总行数 | 105,166 |
| 手写（排除 `.g.dart` 与 `l10n/generated`） | 281 文件 / 68,397 行 / 均值 243 行 |
| 生成代码 | 36,769 行，**占 lib 的 35.0%** |
| `test/` + `integration_test/` | 101 文件 / 17,413 行 / 509 用例 |
| 最大手写文件 | `shared/map/trail_map.dart` 2,635 行 |
| ≥600 行的手写文件 | 22 个（其中 UI 层 18 个） |
| ≥1000 行的手写文件 | 13 个 |

### 3.2 生成物

| 生成物 | 行数 | 说明 |
|---|---|---|
| `l10n/generated/` 5 个文件 | 25,335 | 1,069 key × 5 语言；`app_localizations_zh.dart` 单文件 11,172 行 |
| `data/database/app_database.g.dart` | 11,431 | drift schema v3，14 张表 |
| 被 `l10n/generated` import 的源文件 | **73 个** | 占 lib 的 26%，覆盖绝大多数 UI |

### 3.3 资源与依赖

| 项 | 数值 |
|---|---|
| `assets/` 合计 | 93.3 MiB（`du -sh` 94M；journal 41M / images 24M / audio 18M / fonts 10M / 其余 3M） |
| 最大单一资产 | `assets/journal/fonts/NotoSerifSC.ttf` 23.96MB |
| 字体合计 | 约 46.10MB（14 个 ttf） |
| Android 原生插件 | 16 个 |
| `build/` / `.dart_tool/` | 224MB / 11MB（其中 `build/test_cache` 122MB + `build/unit_test_assets` 103MB，是**持久缓存**：首次测试或资产变化时重建，不是每次测试都重付） |
| `build/` 内 kernel 快照 | 复核时无 115MB dill（上一版测量时曾见同日 2 份，后已清理）；`.dart_tool` 现为 3.47.9。漂移条件仍在：裸 `flutter` 仍是 3.50.2 |

### 3.4 热点（churn × 行数，非生成代码，Top 12）

| 分 | churn | 行数 | 文件 | 在原 13 清单内 |
|---|---|---|---|---|
| 21,080 | 8 | 2,635 | `shared/map/trail_map.dart` | ✅ |
| 13,816 | 8 | 1,727 | `features/focus_session/ui/focus_session_view.dart` | ✅ |
| 13,424 | 8 | 1,678 | `features/home/ui/home_view.dart` | ✅ |
| 13,020 | 7 | 1,860 | `features/explore/ui/route_detail_sheet.dart` | ✅ |
| 12,888 | 8 | 1,611 | `features/settings/ui/settings_view.dart` | ✅ |
| 8,052 | 6 | 1,342 | `features/focus_session/ui/departure_config_sheet.dart` | ✅ |
| **5,328** | **8** | **666** | **`features/settlement/ui/settlement_view.dart`** | ❌ 漏 |
| 5,196 | 3 | 1,732 | `features/schedule/ui/widgets/schedule_editor_sheet.dart` | ✅ |
| **4,640** | **5** | **928** | **`features/party/ui/party_settle_view.dart`** | ❌ 漏 |
| 4,514 | 2 | 2,257 | `domain/services/journal_layout_engine.dart` | ✅（churn 极低，非热点） |
| **4,116** | **7** | **588** | **`core/widgets/bottom_nav.dart`** | ❌ 漏 |
| **3,829** | **7** | **547** | **`features/focus_session/controller/focus_session_controller.dart`** | ❌ 漏 |

### 3.5 函数级复杂度

| 指标 | 数值 |
|---|---|
| 函数总数（手写） | 1,230 |
| >300 行的函数体 | 5 个 |
| >200 行 | 9 个 |
| >120 行 | 46 个 |
| 最长的 `build()` | `schedule_editor_sheet.dart:139`，**378 行** |
| 次长 | `settings_view.dart:49`，368 行 |

### 3.6 工具链状态

| 项 | 值 |
|---|---|
| 项目声明 | Flutter 3.47.9（`README` + `tool/use-flutter.ps1` 强校验 + CI） |
| 交互终端解析（PATH） | Flutter 3.50.2 / Dart 3.14.2（`D:/Download/flutter`）——直接敲 `flutter` 用的就是它 |
| 门禁解析 | Flutter 3.47.9 / Dart 3.13.7（`tool/run_gates.mjs` 硬编码 `D:/flutter-3.47.9/bin/flutter.bat`） |
| `.dart_tool/version` | 3.47.9（与门禁一致） |
| `package_config` flutter root | `file:///D:/flutter-3.47.9/packages/flutter` |
| 本机两套 SDK | `D:/Download/flutter` 3.50.2（PATH 默认）；`D:/flutter-3.47.9` 3.47.9（项目锁） |
| `analyze --no-pub` 实测 | 30s（工具内部计时 18.9s），exit=1（3 条 deprecation info）；上一版 03:xx 实测；11-27 日志为 14.5s（随机器负载波动） |
| 单文件测试实测 | 26s（编译 22s + 执行 4s）；上一版 03:xx 实测 |
| Web 热重载 | 3.47.9 默认开启（源码 `web-experimental-hot-reload` `defaultsTo: true`，flag 已标 deprecated）；前提是用 3.47.9 的 `tool\use-flutter.cmd run -d chrome` |

### 3.7 门禁耗时复核（11-27 日志 → 当前）

> 上一版写的"全量门禁（不含构建）~85s"没有日志支撑；重新按 `gates_log` 的时间戳与 Flutter 自带计时核算。

| 轮次 | 用例数 | tests 步骤 | 整轮（不含 golden/构建） | 说明 |
|---|---|---|---|---|
| 11-27 23:16Z（`--smoke` 3 文件） | 23 | **24s** | 约 61s（pub-get→tests 结束） | 日志 `00:12 +23 All tests passed` |
| 11-27 23:17Z（全量非 golden） | 245 | **74s** | **约 114s**（23:17:37→23:19:31） | 日志 `01:14 +245 All tests passed` |
| 当前（2026-12-15） | 509（2.08×） | **待测**（按线性外推 ≥150s） | **待测**（预计 2.5–3.5 分钟） | 之后又新增 264 个用例、日志停在 11-29，不能沿用旧值 |
| golden（129 张）+ build-web + build-apk | — | — | **未测** | 上一版"固定收 5–15 分钟"无日志依据，撤回 |

**由此修正目标**：日常验证用 `--smoke`（11-27 基线 24s，当前仍只有 3 个文件，目标 <60s 可信）；**全量门禁不设"≤60s"目标**——509 个用例 + analyze 30s 已超过 60s，优化全量耗时要另做测试分层，不在本轮硬指标里；全量只在提交前跑。

---

## 4. 根因模型：四层，按"乘数效应"排序

每一层都作用于**每一次**修改，但量级不同。上轮把注意力放在第 4 层（认知负荷），这是排序错误。

### 第 1 层：环境确定性（乘数级）

只要 SDK 指纹在 3.47.9 与 3.50.2 之间摆动，Dart 的增量编译缓存（kernel/dill）就整体失效，退化为全量编译。当前 `.dart_tool` 是 3.47.9（最后一次跑的是门禁/测试），但 PATH 上的 `flutter` 是 3.50.2：不改任何依赖，随手一条 `flutter run` 就会切换指纹。这不是"编译慢一点"，而是"每次改一行都按全量收费"。上一版测量时 `build/` 里同时存在两份 115MB 快照，就是这种来回切换留下的现场；快照可以清掉，只需两条命令就会再生成。

**判定标准：** 连续三次 `flutter run` 之间不切换 SDK，热重载应稳定在秒级；一旦切回，首次必为全量。

### 第 2 层：固定成本（线性于"启动一次"，与改动大小无关）

- assets 93.3MiB：成本发生在**首次/换设备安装、冷启动、构建打包、Web 首载**——热重载不重传资产。所以它拖慢"每天第一次 run"和发布构建，不直接拖慢"保存→看到"。
- 16 个原生插件 + NDK：Android 侧构建图重建成本高，切平台代价大。
- 门禁：509 用例 + 129 golden + 两次构建，串行执行；11-27 实测 245 用例时 tests 74s、整轮 114s，当前全量（不含构建/golden）预计 2.5–3.5 分钟；含 golden/构建的整轮未测。
- 生成链：改 ARB 会重写 l10n 生成物（约 25k 行），改 drift schema 才触发 build_runner；日常改 UI/逻辑不触发 build_runner，不像上一版暗示的"任何触发点都重写 36,766 行"。

**特征：** 改一个字符和改一个功能，冷启动/提交门禁的成本几乎相同。所以"小修改"的性价比最差——这正是用户的体感来源。注意两类"小修"体感不同：只改 Dart UI 时痛在热重载/验证；改 ARB、数据层、平台层时痛在扇出与生成链。

### 第 3 层：变更扇出（线性于"改一处要动几处"）

co-change 数据说明扇出来自三处，且都不是"模块职责过多"：

| 耦合团 | 成员 | 共现频次 | 性质 |
|---|---|---|---|
| 专注流程 | `focus_session_view` / `focus_session_controller` / `home_view` / `settings_view` / `settlement_view` | 6–7 次 | 同一业务概念（当前专注状态、设置、结算）分散在 4 个页面 + 1 个 controller，各自持有视图逻辑 |
| 地图 | `trail_map` / `trail_layers` / `focus_extras` / `overlay_host` / `app` / `bottom_nav` | 6 次 | 地图是平台视图，装配点跨 app 层与 core 层 |
| 平台双写 | `providers_io` ↔ `providers_web`、`io_focus_store` ↔ `web_focus_store` | 6 次 | 条件导出，改一次必须改两份并测两份 |

**注意：** 这类扇出无法通过"拆文件"消除。拆文件只降低单次阅读量，不降低"要改几个文件"。降低扇出需要收敛**两种归宿的重复实现**（§11.4：solo / party 各写一遍海报与倒计时），这是设计动作，不是排版动作；计时真源已唯一，不需要再包一层 selector。

### 第 4 层：认知负荷（影响 T_定位 + T_编辑）

- 22 个 ≥600 行文件，18 个在 UI 层；5 个 `build()` 超过 300 行。
- 单文件 19–21 个私有 widget 类，全部塞在同一个文件里。
- 一个 378 行的 `build()` 意味着：任何"改这个页面某个区块"的需求，都要先读完整个 378 行才能确认插入点与状态依赖。

**特征：** 影响的是"敢不敢改 / 找不找得到"，不直接影响编译。它排在最后，但它是唯一会随团队人数放大的成本。

---

## 5. 专项 A：`lib/l10n/generated` 要不要拆？

### 5.1 事实

- 5 个文件、25,335 行，占 `lib` 的 24%。
- 单语言实现文件 11,172 行，全部是 `String get xxx => '...';` 形式的 getter。
- 73 个源文件 import `app_localizations.dart`（伞文件），因此伞文件是 UI 层的公共依赖。
- 1,069 个 key，命名已是 camelCase 前缀式（`commonCancel`、`tabHome`、`journalHubTitle`），天然按域聚集，但 gen-l10n 不生成分组结构。

### 5.2 拆分的技术可行性

Flutter 的 `gen-l10n` 只有一个 `output-dir`，一次生成"1 个抽象类 + N 个语言实现 + 1 个 delegate"。要按 feature 拆成多套，需要：

1. 建多个 `arb-dir`（如 `l10n/arb/home/`、`l10n/arb/schedule/`），多次调用 `flutter gen-l10n` 生成多个 delegate；
2. 在 `MaterialApp.localizationsDelegates` 注册多个 delegate；
3. 把 73 个 import 点改为各自域的门面类（`HomeL10n.of(context)`）；
4. 处理跨域共用 key（`common*` 有相当数量）、回退链、伪语言、`untranslated.json` 基线、CI 门禁；
5. 每次加 key 要先判断归属域。

成本：一次性改造 + 长期归属判断 + 5 份 ARB 变成 N×5 份文件。收益：单次改动只重编对应域。

### 5.3 收益测算（关键判断）

`app_localizations_zh.dart` 是 11,172 行、纯 getter、零逻辑的类。这类文件的编译成本与行数近似线性但系数极低，**推断**单文件 kernel 编译在百毫秒量级；真正的成本在于"73 个 UI 文件因为伞文件变更而失效"。

但即便拆分成功，改文案仍会让"该域的 UI 文件"失效（伞文件换成域门面，扇出从 73 降到该域的文件数，约 10–15）。省下的是 50 多个文件的失效重编，而 Flutter 的 kernel 增量对这些文件的重编本来就在秒级。

**结论：投入产出不成立。不拆。**

> 该判断为推断，验证方法见附录 A.5：对 `app_localizations_zh.dart` 单独做一次 `dart compile kernel` 计时，若单文件 >1s 再重新评估。

### 5.4 更优解（按 ROI 排序，全部低成本）

**S1｜让生成物"不可见"而不是"不存在"。**
`.gitattributes` 增加：

```
lib/l10n/generated/**  linguist-generated=true
lib/data/database/*.g.dart  linguist-generated=true
lib/l10n/arb/app_zh_XA.arb  linguist-generated=true
```

作用：GitHub/GitLab 默认折叠 diff、语言统计不计入。零风险，5 分钟。

**S2｜明确"不手工编辑生成物"的流程约束。**
现状是"生成物入库"（`l10n.yaml` 注释说明这是 Flutter 3.50 起 synthetic-package 废弃后的选择），合理。但需要在 `README` 与 `AGENTS.md` 写明：改文案只改 `app_zh.arb` 等真实语言 ARB，再跑 `dart run tool/i18n.dart pseudo`（刷新伪语言）与 `flutter gen-l10n`（CI 只检查 generated 是否最新：CI 流程为 `flutter gen-l10n && git diff --exit-code -- lib/l10n/generated`），提交时同提交。

**S3｜给伪语言加"新鲜度"门禁（生成器已经存在，上一版误判为缺脚本）。**
现状：`dart run tool/i18n.dart pseudo` 已从 `app_zh.arb` 生成 `app_zh_XA.arb`（`tool/i18n.dart:20,177-195`），无需另写脚本。真正缺的是校验——CI 目前只跑 `dart run tool/i18n.dart`（裸中文检查）与 `gen-l10n` diff，**不会重生成伪语言**，所以手改 `app_zh_XA.arb` 或改了 `app_zh.arb` 忘刷新都查不出来。动作：CI 增加一步

```
dart run tool/i18n.dart pseudo
git diff --exit-code -- lib/l10n/arb/app_zh_XA.arb
```

review 端则靠 S1 的 `linguist-generated=true` 折叠。

**状态（2026-12-15）**：已落地 `.github/workflows/flutter-ci.yml` 的「Pseudo localization up to date」步骤；首次启用即发现并刷新 `app_zh_XA.arb` 与 `app_localizations_zh.dart` 的 9 处漂移。

**S4｜治理 key 数量（唯一能真正减小生成物的办法）。**
4. 治理 key 数量（唯一能真正减小生成物的办法）。**已盘点，未直接合并**：见 `docs/i18n-key-audit.md`——4 语言各 1,069 个 key，跨语言完全一致的重复 26 组 / 31 个冗余 key（全合并 `1069→1038`，−2.9%）；其中 A 类高置信 14 组 / 16 键、B 类需语境确认 12 组 / 15 键。后续按批次合并并同步调用点，合并时同提交刷新伪语言与生成物。

**明确不做：** 按 feature 拆多套 delegate（S1–S3 已覆盖 90% 的痛点，S4 覆盖剩余部分，而拆分带来的归属判断成本会长期存在）。

---

## 6. 专项 B：超大文件的完整清单与拆分策略

### 6.1 文件级（≥600 行，22 个，含非 UI）

| 行数 | churn | 文件 | 层 | 处置 |
|---|---|---|---|---|
| 2,635 | 8 | `shared/map/trail_map.dart` | shared | **拆**（耦合团中心） |
| 2,257 | 2 | `domain/services/journal_layout_engine.dart` | domain | 暂不拆（churn 低、纯逻辑） |
| 2,203 | 2 | `features/onboarding/ui/onboarding_pages.dart` | UI | 暂不拆（churn 低） |
| 1,916 | 2 | `domain/models/journal_models.dart` | domain | 不拆（模型集合，天然聚合） |
| 1,860 | 7 | `features/explore/ui/route_detail_sheet.dart` | UI | **拆** |
| 1,732 | 3 | `features/schedule/ui/widgets/schedule_editor_sheet.dart` | UI | **优先拆 `build()`** |
| 1,727 | 8 | `features/focus_session/ui/focus_session_view.dart` | UI | **拆**（耦合团中心） |
| 1,698 | 2 | `features/schedule/ui/widgets/schedule_grid.dart` | UI | 暂不拆 |
| 1,678 | 8 | `features/home/ui/home_view.dart` | UI | **拆** |
| 1,611 | 8 | `features/settings/ui/settings_view.dart` | UI | **优先拆 `build()`**（368 行） |
| 1,517 | — | `features/journal/ui/canvas/journal_element_views.dart` | UI | 按元素类型拆（已有天然边界） |
| 1,342 | 6 | `features/focus_session/ui/departure_config_sheet.dart` | UI | **拆** |
| 1,255 | — | `features/journal/ui/studio/journal_tool_dock.dart` | UI | 按工具组拆 |
| 928 | 5 | `features/party/ui/party_settle_view.dart` | UI | 拆 |
| 859 | 5 | `features/party/ui/party_waiting_view.dart` | UI | 拆 |
| 736 | — | `features/schedule/controller/schedule_actions.dart` | controller | 按动作族拆 |
| 700 | — | `features/journal/controller/journal_studio_controller.dart` | controller | 暂不拆 |
| 684 | — | `features/journal/ui/canvas/doodle_painter.dart` | painter | 不拆（单一算法） |
| 666 | **8** | `features/settlement/ui/settlement_view.dart` | UI | **拆**（上轮漏判） |
| 652 | — | `domain/services/archive_analytics.dart` | domain | 不拆 |
| 649 | 6 | `shared/map/trail_layers.dart` | shared | 随 `trail_map` 一起拆 |
| 604 | — | `dev/analytics_engine_reference.dart` | dev | **移出 lib**（被 2 个测试引用，非死代码） |

### 6.2 函数级（比文件级更值得动）

| 行数 | 位置 | 说明 |
|---|---|---|
| 378 | `schedule_editor_sheet.dart:139` `build()` | 一个方法覆盖整个编辑面板 |
| 368 | `settings_view.dart:49` `build()` | 同上 |
| 331 | `focus_session_view.dart:105` `build()` | 同上 |
| 313 | `route_detail_sheet.dart:125` `build()` | 同上 |
| 310 | `journal_tool_dock.dart:227` `build()` | 同上 |
| 283 | `journal_element_views.dart:264` `_buildPhoto()` | 单元素构建 |
| 263 | `home_view.dart:77` `build()` | 同上 |
| 189 | `trail_map.dart:619` `_installLayers()` | 图层装配，可按图层组拆 |

事实：**46 个函数超过 120 行，9 个超过 200 行。** 这些比"文件有多少行"更接近"改起来有多难"。

### 6.3 拆分原则（避免"为拆而拆"）

1. **按变更原因拆，不按行数拆。** 一个文件里如果有 3 个区块的修改理由各不相同（配色、布局、业务分支），就拆；如果 20 个 widget 总是同时改（同一屏的视觉稿），拆了反而增加跳转成本。
2. **先移职责，再拆视图，最后才拆文件。** 这 5 个页面已经不是"一个巨型类"——它们各有 15–25 个小 widget，真正过载的是 State 里的动作方法和 `build()` 编排。先做职责搬迁（例：`settings_view.dart:419-638` 的 10 个动作里，`_setTheme`/`_replayOnboarding`/`_restorePurchases`/`_resetDemo`/`_clearAll` 与 `SettingsActions`（`settings_controller.dart`，41 行）高度重合，应把不依赖 BuildContext 的编排移入 controller，view 只保留展示 + 本地瞬态）；再把 `build()` 里的大段区块抽成**独立 section widget**（`HomeTodayCard`、`FocusMixerPopover`、`SettingsThemeSection` 这类有名字的类）。**只在同一个 State 类里抽 `_buildXxx()` 不算解决**：文件没变短、状态依赖没变少，只是把一段长方法切成几段。
3. **一次只搬一个区块，纯移动不改逻辑。** 用 IDE 的 extract widget 后立即跑该 feature 的测试，确保 golden 不变；涉及 `build()` 内局部变量捕获的，先把依赖显式收成参数再搬。
4. **拆出去的 widget 要能被别的文件 import，Dart 没有"跨文件私有"。** `_TodayCard` 这类 `_` 开头的类一旦离开原文件就不可见。优先放到 feature 内 `widgets/` 子目录、改成清晰类名（如 `HomeTodayCard`），仅 feature 内使用，不算跨 feature 的公共 API；只有与 State 私有字段强耦合、不方便收参数的区块才用 `part 'widgets/xxx.dart';`，且 `part` 不是默认手段。
5. **不以 600 行作为验收。** 行数只是告警线；验收是"改一类需求打开的文件数"与"单屏 `build()` 主体是否一眼能看完（目标 <120 行）"。`journal_models.dart`、`doodle_painter.dart` 这类稳定的大文件不拆是正确的。
6. **拆分顺序按收益排**：`settings_view`（动作已在 controller 有同类，搬起来最顺）→ `route_detail_sheet`（展示用 `_TitleBlock/_MetricsRow/_MapCard` 等已是独立类，搬到 `widgets/` 改动小）→ `home_view`（section 清晰）→ `focus_session_view`（按阶段/弹层分组）→ `settlement_view`（先做 C-2 收敛海报，再拆）。`trail_map` 单独按图层装配拆（P2-3），不与 UI 文件混在一起做。

---

## 7. 修改计划

原则：**先消除不确定性，再削固定成本，最后动代码结构。** 前两步不碰业务代码，风险最低，收益覆盖每一次修改。

### P0｜让"同一个改动每次都一样快"（0.5–2 小时）

| ID | 动作 | 具体做法 | 验收 | 风险 |
|---|---|---|---|---|
| P0-1 | 让 3.47.9 成为本机默认，并让其它入口失败得早（**仓库级 + 用户 PATH 前置，已确认**） | **仓库级**：① 仓库根新建 `.vscode/settings.json`：`"dart.flutterSdkPath": "D:/flutter-3.47.9"`；② IDE 任务/终端/文档/Agent 规则统一用 `tool/use-flutter.cmd`；③ `tool/run_gates.mjs` 开头校验 SDK 版本与 `.dart_tool/version` 一致，默认路径从 `FOCUSTRAIL_FLUTTER_SDK` 读取、未设置才回退 `D:/flutter-3.47.9`。**本机级（已确认，纳入执行）**：把 `D:\flutter-3.47.9\bin` 前置到用户 PATH，**保留** `D:\Download\flutter\bin` 在后（显式绝对路径仍可调 3.50.2，不删 SDK）；改完重启终端/IDE，`where flutter` 第一项须为 3.47.9。仅做仓库级时裸 `flutter` 仍会落到 3.50.2（见下方保证边界） | 新开终端 `where flutter` 第一项=3.47.9；IDE 内 `flutter --version`=3.47.9；`flutter run` 后 `.dart_tool/version` 不变；`run_gates` 对不匹配 SDK 直接失败 | 仓库级低；PATH 前置会影响本机其他 Flutter 项目（已查仅 `cishicike/quietflutter`，sdk `^3.11.5`，兼容 3.47.9） |
| P0-2 | 固化 SDK 约束并验证缓存不再分叉 | 在 P0-1 落地后删一次 `.dart_tool` 与 `build/` 让它重建（当前已无旧 dill，本步主要是验证不会再生成第二套缓存）；CI 已锁定 3.47.9，保持 | 连续 3 次 `flutter run` 后 `.dart_tool/version` 不变，`build/` 不再出现两份指纹目录 | 低（触发一次全量，之后正常） |
| P0-3 | 记录基线 | 把附录 A.1 固化为 `tool/measure_dx.mjs`（或 `.ps1`），输出到 `docs/dx-baseline.md`：至少测热重载 P50（5 次）、`--smoke`、全量门禁（不含构建）、单文件测试；填入 §9 表 | 有日期与 P50/P90 数字，后续可对比 | 无 |
| P0-4 | 日常验证降级 | 改用 `node tool/run_gates.mjs --smoke`（3 个文件；11-27 实测 23 用例 24s）；仅提交前跑全量 | 当前日常单轮验证 < 60s | 无 |

> 为什么排第一：它是唯一的**乘数**问题。SDK 漂移不解决，后面所有优化的收益都会被一次全量重编吃掉。

**P0-1 的保证边界（2026-12-15 复测，必须说清）**

- 当前机器的 Bash 搜索路径 `PATH` 里**只有** `/d/Download/flutter/bin`（3.50.2），`D:\flutter-3.47.9\bin` 根本不在 PATH。所以只要有人（或 Agent、脚本、旧终端）在项目里直接敲 `flutter ...`，用的就是 3.50.2。
- 仓库里的 `.vscode/settings.json` 只影响 IDE 的 Dart/Flutter 插件分析、构建入口，**不会把终端里的 `flutter` 改掉**；`tool/run_gates.mjs` 只覆盖走门禁的命令；`tool/use-flutter.cmd` 只覆盖主动用 wrapper 的命令；CI 有版本断言。
- 因此分层结论：**受控入口（IDE 插件 / wrapper / 门禁 / CI）保证 3.47.9；本机级 PATH 前置后，裸 `flutter` 也默认 3.47.9。** 该 PATH 前置已于 2026-12-15 确认纳入 P0-1：把 `D:\flutter-3.47.9\bin` 前置到用户 PATH（保留 3.50.2 在后），然后重启 IDE/终端。验收：新终端 `where flutter` 第一项必须是 3.47.9；若第一项仍是 3.50.2，P0-1 不算完成，不进入 P1。
- 即便做了 PATH 前置，仍无法从仓库层面拦截"显式调用 `D:\Download\flutter\bin\flutter.bat`"或已缓存旧 SDK 的进程；所以最后一道防线是 `run_gates` 预检 + CI 断言，让偶发漂移立刻报错，而不是悄悄产出全量重编。

### P1｜削固定成本与噪音（1 周内，多为配置级改动）

| ID | 动作 | 依据 | 验收 | 风险 |
|---|---|---|---|---|
| P1-1 | 字体只做零风险去重（F-1） | 删 `assets/fonts/NotoSerifSC-Subset.ttf`（−2.59MB，码位被全量完全包含，零渲染差异）；**F-2 装饰体子集化撤出提速主计划**（旅行地名二级字会掉字体，且字体不影响热重载，见 §2.4 R4） | 字体 46.10 → 43.51MB（−5.6%）；golden 无 diff | 无（只删文件 + 改 pubspec） |
| P1-2 | 资产引用扫描（已完成） | 按文件名扫描：仅 1 张 0.53MB 图片未引用；其余图片/音频/webview 资源均有引用。**据此不再承诺"审计到 ≤78MiB"**。若要做包体，另立可选专项：46 张 JPEG 23.8MB 重编码（抽样 q80 为原体积 26–27%），需抽检画质与 golden | 引用扫描结论落档；包体专项不进本轮时间盒 | 无 |
| P1-3 | 生成物隐形 | `.gitattributes` 标记 `linguist-generated`：`lib/l10n/generated/**`、`lib/data/database/*.g.dart`、`lib/l10n/arb/app_zh_XA.arb` | review 时 generated 默认折叠 | 无 |
| P1-4 | 测试基准迁出 `lib/`（卫生项，不直接提速） | `dev/analytics_engine_reference.dart`（604 行）被 2 个测试引用，移到 `test/support/`；`dev/theme_preview_page.dart` 被 `test/widget_test.dart` 引用，同步迁移并改 import | `lib/` 下不再有测试专用实现；测试全绿 | 低（纯路径迁移） |
| P1-5 | 工作区隔离 | 把 `web/`、`output/`、`.box-agent-scratch/`、`node_modules/` 加入 `.vscode/settings.json` 的 `files.watcherExclude` / `search.exclude`（`src/` 已删，不用再加） | 全局搜索不再命中 node_modules 与副本 | 无 |
| P1-6 | 保守的受影响测试选择（`--changed`，可选） | 不先写手工 feature→test 映射。先用 import 关系 + 测试目录约定做**保守选择**：变更在 `features/<x>` → 跑 `test/features/<x>`（存在时）+ `test/widget_test.dart`；变更触及 `app/core/data/domain/l10n/shared` 或映射不到 → 直接全量。上线前回放历史提交验证 **0 漏检**；做不到就不启用，只保留 `--smoke` + 全量 | 单 feature 改动验证 < 90s；回放 0 漏检；不满足则明确不交付 | 中。启发式误判会导致漏测，宁可不做 |
| P1-7 | 文档与规则同步 | ① README 首行改成真实结构（`web/` 是完成后移植的上线网页版；`focustrail_flutter/web/` 只做预览；W-4 移植前不加功能），删掉已不存在的 `../src` 描述；② README/AGENTS 写清：改 ARB → `dart run tool/i18n.dart pseudo` + `flutter gen-l10n` → 同提交；日常用 `tool\use-flutter.cmd` 与 `--smoke`，提交前全量 | 文档可查、与仓库一致 | 无 |

> **P1 状态（2026-12-15）**：P1-1～P1-5、P1-7 已完成（根级 `AGENTS.md` 已补齐，并与 `focustrail_flutter/README.md` 对齐）；P1-6 `--changed` 评估后明确不启用。

### P2｜降变更扇出与认知负荷（2–3 周，需设计）

> **状态（2026-12-15 复核）**：五项实现均已完成，P2-4/P2-5 的 `build()` 验收本轮通过。
> P2-1（`64f0634`）/ P2-2（`ec4cd6a`）为上一批；P2-4/5（settings `dbf76bc` → route_detail
> `d7fd627` → home `edfd977` → focus_session `c94a36f` → settlement `846f39f`）与 P2-3
> （trail_map 拆 part，`7acfb8e`）已落地；本轮继续把 4 个主页面里残留的 `build()` 编排
> 抽到独立 section/视图文件并移出派生计算。复核结果：5 个热点 UI 文件
> settings 320 / route_detail 324 / home 288 / focus_session 290 / settlement 219 行
> （合计 1,441，均 <600），`build()` 主体 86 / 115 / 117 / 117 / 86 行（全 <120）；
> `trail_map.dart` 604 行、`build()` 131 行（<1,200 / <150）；≥600 行手写文件 22 → 17。
> 全量门禁 `--skip-builds` ALL GATES PASSED（591 用例 + 16 golden，389.1s）。
> P2-3 真机冒烟仍待有 Android/iOS 设备时补做（本轮 `flutter devices` 仅有 Windows/Chrome/Edge）。

| ID | 动作 | 依据 | 验收 | 风险 |
|---|---|---|---|---|
| P2-1 | 收敛专注流程的重复实现 | 见 §11.4。计时真源（`FocusTimerEngine`）本就单一，重复在"会话前倒计时 / 结算海报三连 / 进度公式"三处。**调整顺序：先做 C-2（海报，≈200 行同构逻辑、与 churn 最高的结算页绑定）→ C-1（纯函数，顺手做）→ C-3（3-2-1 倒计时只重复 ~35 行，降为"下次改到该流程时再做"）** | 改结算文案或海报样式只动 1 个文件；golden 无 diff | 中高。已定"先补测试再收敛"（§11.4 顺序） |
| P2-2 | 平台双写收敛 | `io_focus_store` / `web_focus_store` 各 6 次共现且总是成对改（store 420/460 行 + providers 237/213 行）；抽出共享行为 + 平台差异最小接口，用同一套参数化测试覆盖两侧 | 新增平台差异只改 adapter 内一处 | 中 |
| P2-3 | 地图装配拆分 | `trail_map` 2,635 行 / churn 8 / `_installLayers()` 189 行；按图层组（轨迹、里程碑、徒步者、地形）拆为独立装配函数/文件 | `trail_map.dart` < 1,200 行，`build()` < 150 行 | 中。地图有平台视图生命周期，需真机验证 |
| P2-4 | 热点页面：先移职责，再拆 section widget | 不是"只抽 `_buildXxx()`"。按 §6.3 顺序：① 把 State 里可外移的持久化/编排动作并入已有 controller（`settings_view` 的 5 个动作与 `SettingsActions` 重合，最优先）；② 把 `build()` 里的大段区块抽成独立命名的 section widget（放 feature 内 `widgets/` 或独立文件），每个 `build()` 主体 < 120 行 | 每个 `build()` 主体 < 120 行；打开 1 个 section 只需读对应 widget；golden 不变 | 低—中（纯搬迁，但收参数时要逐个核对局部变量） |
| P2-5 | 5 个热点文件按变更原因拆分 | 顺序：`settings_view` → `route_detail_sheet` → `home_view` → `focus_session_view` → `settlement_view`。文件内已有 15–25 个 section widget，把它们按区块搬到 `widgets/`（类名去掉 `_`、仅 feature 内使用）；目标每个主文件 <600 行（方向，不作硬验收） | 改一个区块只开 1 个 section 文件；主文件不再同时承载状态动作 + 全部展示；golden 无 diff | 中（涉及命名公开化与 `part` 取舍，按 §6.3 #4） |

### P3｜产品级决策（3 项已全部确认）

| ID | 议题 | 状态 |
|---|---|---|
| P3-1 | `web/`（Next.js）与 Flutter app 的关系 | **已决（§11.2）**：两条并存——预览走 Flutter web，`web/` 是 Flutter 完成后移植的上线网页版；3D 由共享 `focus_map.html` 统一 |
| P3-2 | `src/` 空目录是否清理 | **已确认并完成（2026-12-15）**：7 个空目录、0 个文件，已删除；无代码变更 |
| P3-3 | `web/` 移植前是否停止新增功能（W-4） | **已确认（2026-12-15）**：停止新增功能，只跟随 `sync-data` 并保持可构建，Flutter v1 冻结后一次性移植 |

---

## 8. 明确不做（避免二次返工）

| 不做 | 原因 |
|---|---|
| 拆 `lib/l10n/generated` | 生成物，拆了会被覆盖；收益 < 维护成本（§5.3） |
| 按行数批量拆文件 | 行数不是变更频率；`journal_layout_engine`、`journal_models`、`onboarding_pages` 大但稳定 |
| 全量 import 风格迁移（相对 → package） | 1,158 处改动，零功能收益，纯粹制造 diff |
| 引入 `riverpod_generator` / 扩大 build_runner | 与"减少生成链"目标相反；现有 107 个手写 provider 已可用 |
| 为"架构好看"重排目录 | 分层已达标（交叉依赖 0、反向依赖 0），重排只增加风险 |
| 迁移到第三方 i18n 方案 | gen-l10n 已够用，迁移成本远大于收益 |
| 删除 golden 测试 | 129 张基准是视觉回归的唯一防线，问题在"每次都全跑"，不在"存在" |
| 把装饰体切到 GB2312 一级（原 F-2） | 旅行地名二级字会掉字体，破坏手账观感；字体不在热重载路径。要减包体先做图片重编码（可选专项，§11.3） |
| 删除用户 PATH 上的 Flutter 3.50.2 | 会影响其他项目；项目级用 `.vscode` + `tool/use-flutter.cmd` + 门禁预检即可 |
| 给全量门禁设 ≤60s 目标 | 509 用例 + analyze 30s 已超 60s；日常用 `--smoke`，全量只在提交前，先测真实基线 |
| 把 `_buildXxx()` 抽取当成主要解法 | 同文件内切方法不减行数、不改状态依赖；先移职责、再抽 section widget 到文件（§6.3） |
| 在映射未经验证前启用 `--changed` | 启发式漏测比慢更贵；先回放历史提交验证 0 漏检，否则只保留 `--smoke` + 全量 |

---

## 9. 基线、目标与回归口径

### 9.1 基线表（待 P0-3 填入实测）

| 指标 | 当前 | 目标 | 测量方式 |
|---|---|---|---|
| 热重载延迟 P50 | 待人工测（脚本无法可靠计时） | ≤ 2s | 附录 A.1 |
| 单文件测试 | 21.6s（2026-12-15 04:05Z，`docs/dx-baseline.md`） | ≤ 20s（当前未达标） | `time flutter test <file>` |
| `analyze --no-pub` | 51.0s（2026-12-15 04:04Z，`docs/dx-baseline.md`；11-27 日志 14.5s） | ≤ 25s（当前未达标） | 同上 |
| 日常验证 `--smoke`（3 文件） | 111.6s（2026-12-15 04:05Z；11-27 基线 24s，受机器负载影响） | < 60s（当前未达标） | `node tool/run_gates.mjs --smoke` |
| 全量门禁（不含构建） | 389.1s（2026-12-15 09:52Z，591 用例 + 16 golden，`--skip-builds`） | 不设 ≤60s；只在提交前跑 | `run_gates --skip-builds` |
| 全量门禁（含构建） | 未测 | 保持全量，只在提交前跑 | `run_gates` |
| assets 体积 | 95,117,899 B ≈ 90.7 MiB（字体合计 43.50MB，F-1 已删冗余子集） | ≤ 90.7 MiB（达到目标） | `du -sb assets` |
| 生成代码占比 | 35.0% | 不上升 | 附录 A.3 |
| 日常提交文件数中位数 | 18 | 不显著上升（当前源码:测试≈1:1 属正常） | `git show --stat` |

### 9.2 回归口径

- 每次结构调整后必须：该 feature 的测试全绿 + golden 无 diff。
- P2 类改动（涉及状态所有权）必须先补"当前行为"测试，再重构，最后对比。
- 不以"行数下降"作为验收，以"改一次需要动几个文件"作为验收（用 co-change 复查）。

---

## 10. 执行顺序与时间盒

```
第 1 天   P0-1 → P0-2 → P0-3 → P0-4        （2h，不碰业务代码）
第 1 天   W-2（web/ 入库快照，保留）          （0.5h，见 §11.2）
已完成    P3-2（src/ 空目录清理）               （2026-12-15，无文件）
已确认    W-4（web/ 移植前停止新增功能）        （只跟随 sync-data，保持可构建）
P1-2 已完成（引用扫描：仅 0.53MB 未引用，无可观删除空间）
第 2–3 天 P1-1 → P1-3 → P1-4 → P1-5  （配置与卫生项；F-2 已移出）
第 1 周末 P1-7 → P1-6（可选）              （文档/流程固化；--changed 先回放验证）
第 2 周   P2-4 → P2-5（先移职责，再拆 section widget 到文件）  （见 §6.3）
第 2 周   W-3（Focus3DMap 335 行确定替换；FocusMap/experience 另议）  （150–250 行，见 §11.2）
第 3 周   P2-3（地图）                        （独立，风险中等）
第 3 周末 P2-1 步骤 1（补「同参同数」测试）     （§11.4，测试先行）
第 4 周   P2-1 C-2 海报 → C-1 进度 → C-3（可选）→ P2-2（双写）
```

**判断是否成功：** 不看代码变短了多少，看三件事——
1. 连续三次修改，热重载是否都在秒级；
2. 改一个专注流程相关的小需求，需要打开的文件数是否从 4–5 个降到 2 个以内（判定依据是 §11.4 的三处重复是否消除，不是行数）。
3. 提交前的全量门禁是否只在"准备提交"时跑，而不是每次保存都跑。

---

## 11. 三项决策与落地（2026-12-15 定稿）

> 本节取代上一版「附录 B：需要你确认的三件事」。事实均为当日实测，复现命令见文末。

### 11.1 先澄清一个事实：项目里有两个 "web"

| 路径 | 性质 | 规模 | 是否入库 | 用途 |
|---|---|---|---|---|
| `focustrail_flutter/web/` | Flutter 的 web 平台目录（`index.html` / `manifest.json` / `icons`） | 纯脚手架 | 是 | Flutter web 目标；`build/web` 当前无产物 |
| `web/`（仓库根） | 独立 Next.js 16 应用，`output: export` + `wrangler pages deploy` | 42 个 `.ts/.tsx`、5,556 行 | **否**（`git ls-files web` = 0） | 由 `scripts/sync-data.mjs` 直接读取 `focustrail_flutter/assets/data/*.json`，部署到 Cloudflare Pages |

`docs/web-growth-edition-tech-plan.md` 把后者定义为「引流版」（SEO + 下载转化，V1 复刻 explore / focus_session / settlement）。因此「web 只是开发预览」与仓库现状不一致：**能当预览的是 Flutter web，根目录 `web/` 是第二个独立实现，而且没有版本保护。**

### 11.2 决策 A：两条 web 并存，职责分离（2026-12-15 修订）

**你的定位（已采纳）**

| 路径 | 角色 | 生命周期 |
|---|---|---|
| `focustrail_flutter/web/` | 开发期预览通道（Flutter web 目标） | 持续使用 |
| `web/`（仓库根，Next.js） | 上线网页版；Flutter 开发完成后移植 | 保留，移植期转正 |

**结论**：两条都保留。预览仍走 Flutter web；`web/` 不承担预览职责。**但「延后移植」不能消除预览期的 3D 缺口**——这是两件不同的事。

**为什么延后移植不解决问题**

- 缺口的定义是「改 Flutter 3D 时，能不能在 web 上立刻看到效果」。把移植放到开发之后，等于**整个开发期都看不到**，而 3D（相机曲线、地形夸张、轨迹发光）恰恰是最需要秒级反馈的部分。
- 移植解决的是「上线版有没有真 3D」。`web/` 现在就有真 3D（`maplibre-gl` + AWS DEM + `setTerrain`），所以上线形态本身没有缺口。
- 代价转移：`web/` 的 3D 是**第二套实现**：`Focus3DMap.tsx` 335 行是 focus 流程的真 3D；`FocusMap.tsx` 372 行是 `/experience` 页面在用的独立地图组件（`web/app/experience/page.tsx:1,49`），两者与移动端 `assets/webview/focus_map.html` 各写一遍。延后移植只是把「同步成本」推迟到移植期一次性付出；其中 `FocusMap.tsx` 还牵扯 `/experience` 页面，不能按 707 行直接净删（§2.4 R8）。

**关键发现：3D 缺口可以很便宜地补上，不必等移植**

`assets/webview/focus_map.html` 是自包含的 15.8KB 页面（本地 `maplibre-gl.js` + 内联样式），协议已经干净：

| 方向 | 机制 |
|---|---|
| Flutter → JS | `window.__focus.apply(msg)`，支持 `init` / `route` / `progress`（1Hz）/ `teammates` / `quality` |
| JS → Flutter | `window.FocusMap.postMessage(JSON)`，事件为 `ready` / `error` / `tap` / `stats` |
| 无通道时 | 已内置「独立浏览器打开自动 demo」兜底，不会报错 |

因此 Flutter web 侧只需：iframe 载入同一份 HTML + 一个 20 行的包装页（把 `FocusMap.postMessage` 影子到 `parent.postMessage`）+ Dart 侧条件导出（io 走 `webview_flutter`，web 走 `HtmlElementView`）。**Flutter → JS 是同源直调 `contentWindow.__focus.apply`，连 postMessage 都不用。** 估计 150–250 行，不动现有移动端代码。

**动作**

| ID | 动作 | 验收 |
|---|---|---|
| W-1 | 预览命令固定 `tool\use-flutter.cmd run -d chrome`（3.47.9 的 Web 热重载默认开启，无需实验 flag）；动效用同机录屏与 iOS 逐段对照 | 一次修改 3 秒内可见（目标，P0-3 实测） |
| W-2 | 先改根 `.gitignore`：把整目录 `web/` 改为只忽略 `web/node_modules/`、`web/.next/`、`web/out/`、`web/tsconfig.tsbuildinfo` 等构建产物，再提交 `web/` 源码快照（5,556 行目前 `git ls-files web` = 0，无任何版本保护）；保留在仓库，不加 `archive/` | `git ls-files web` 能列出源码；新克隆可构建；可检出、可回滚 |
| W-3 | **3D 单一真源**：`assets/webview/focus_map.html` 作为移动端与 Flutter web 的唯一 3D 实现——移动端 webview 已用；Flutter web 加 iframe 适配；Next.js 移植时用 iframe 替换 `Focus3DMap.tsx`（335 行，确定可删）。`FocusMap.tsx`（372 行）服务 `/experience` 页面：先评估改造为同一 iframe（可能需扩展协议支持该页交互），或暂时保留，不默认删除 | web 预览能显示真 3D，且与移动端同一份 JS；移植净减 **335 行确定 + 最多 372 行待定**（不是保证 707） |
| W-4 | 移植闸门：Flutter v1 功能冻结后一次性移植。移植前 `web/` **只跟随数据（`sync-data`）并保持可构建，不新增功能** | 开发期不出现「同一需求写两遍」 |
| W-5 | 移植后以 `docs/page-transition-motion-design.md` 为唯一动效真源做对拍；3D 因共享 HTML 无需对拍 | README 可查 |

**预览保真度（W-3 执行后）**

| 项 | 保真度 | 说明 |
|---|---|---|
| 交互与动效 | 100% | 同一份 Dart 代码、同一套曲线与时长 |
| 3D 地形 | **100%**（W-3 后） | 同一份 `focus_map.html` + 同一份 MapLibre/dem 参数；iframe 与 webview 只是宿主不同 |
| 首屏体积 / SEO | 不适用 | 预览不需要这两项 |

> W-3 未执行前，3D 保真度为 0%（web 上 `FocusTerrainWebView` 是桩），3D 调参仍需真机。

**为什么不把 3D 也在 Flutter 里用 `maplibre_gl` 重写**：那会变成第三套渲染路径（webview HTML / maplibre_gl Dart / Next.js TSX），把「统一」的成本再提高一层。共享同一份 HTML/JS 是唯一能让三端 3D 天然一致的结构。

### 11.3 决策 B：字体只做零风险去重，包体另走图片（v1.5 修订）

> 复审结论：原 F-2（三款装饰体切 GB2312 一级，−6.37MB）**不是最优解**，撤出提速主计划。理由：①字体资产不在热重载路径上，对"小修改慢"几乎无贡献；②这是旅行手账，地名里的二级字/生僻字（黟县、婺源、甪直一类）会在手写体/复古体句子中间掉回衬线体；③包体真正的杠杆是图片——46 张 JPEG 共 23.8MB，抽样重编码 q80 只有原体积的 26–27%。

现状（`assets/` 下 14 个字体文件，合计 46.10MB）：

| 文件 | 体积 | 用途 |
|---|---|---|
| `journal/fonts/NotoSerifSC.ttf` | 23.96MB | journal 正文/导出，30,928 字形 |
| `journal/fonts/ZCOOLXiaoWei.ttf` | 6.02MB | journal 复古体（`.retro`），7,016 字形 |
| `journal/fonts/MaShanZheng.ttf` | 5.59MB | journal 手写体（`.handwriting`），7,015 字形 |
| `fonts/NotoSerifSC-Subset.ttf` | 2.59MB | 同族常用字子集，4,038 字形 |
| `fonts/NotoSansSC-Subset.ttf` | 1.87MB | UI 正文（子集） |
| `journal/fonts/ZCOOLKuaiLe.ttf` | 1.44MB | journal 活泼体（`.playful`），7,053 字形 |
| 其余 8 个（TC/JP 子集、拉丁、等宽） | 4.63MB | UI |

**两个实测结论**

1. `NotoSerifSC-Subset.ttf` 的 4,038 个码位**全部包含在**全量字体的 30,928 个码位里，两者 `usWeightClass`（200）、`unitsPerEm`（1000）、表结构一致。→ 删子集**零渲染差异**。
2. 三款装饰体对 GB2312 全部 6,763 字的覆盖率是 100%，它们本来就只有 GB2312 覆盖。切到一级（−6.37MB）意味着约 3,000 个二级字掉回衬线体；对旅行地名来说这不是"0.5% 的小概率"，而是常见场景。

**动作（提速主计划内）**

| ID | 动作 | 省 | 依据 |
|---|---|---|---|
| F-1 | 删 `assets/fonts/NotoSerifSC-Subset.ttf` | −2.59MB | cmap 被全量完全包含，字重/upem/表结构一致，零渲染差异 |
| F-3 | 保留 `NotoSerifSC.ttf` 全量 | 0 | journal 正文与 PNG 导出要覆盖用户任意输入；系统宋体回退会让 iOS 与 Android 字形不同 |
| F-4 | 在 `pubspec.yaml` 每个 family 上注明使用范围与回退链 | 0 | 防止下次误删全量字体 |

合计：字体 46.10 → **43.51MB**（−2.59MB，−5.6%）；assets 93.3 → **约 90.7MiB**（−2.8%）。

**包体专项（可选，不计入本轮提速收益，也不在本轮时间盒）**

- **图片重编码（首选）**：`assets/images` 46 张共 23.8MiB，多为 1200px 宽、单张 0.5–1.2MB 的高质量 JPEG。抽样 3 张用 Pillow `quality=80, optimize=True, progressive=True`：1232→316KB、1210→309KB、1092→289KB（为原体积的 26–27%）。若全量适用，图片约从 23.8MiB 降到 6–9MiB（推算，需逐张抽检人脸/文字/天空渐变，并重生成受影响 golden）。收益约为原 F-2 的 2–3 倍，且不牺牲字体功能。
- **字体 F-2（仅保留为备选）**：只有在包体仍是硬约束、且统计过 journal 实际文本/导出内容里二级字比例并接受回退时才做；不默认执行。
- 不做：不引入运行时字体下载（Flutter 无官方按需字体通道，需自建 CDN + `FontLoader`，与「离线可用」的 journal 冲突）；不删任一 `JournalFontStyle`。

**验收**：字体合计 ≤43.6MB；golden 无 diff；assets ≤90.8MiB。F-2 的"≤38MB / 二级字回退"不再是本轮验收项。

### 11.4 决策 C：专注状态

**先纠正我上一轮的说法**：我说「专注状态分散在 4 个页面各自判定」并不准确。核对结果是——计时真源本来就是干净的。

- `FocusTimerEngine`（domain，13 个单测）**只被** `focus_session_controller` 使用（`grep -rln FocusTimerEngine lib test` 只命中 engine、README、controller、engine 测试）。
- 因此「是否进行中 / 剩余或超时 / 目标是否达成 / 能否结算」这些语义只有一处实现，页面只读 `FocusSessionState`。

**真正的重复有 3 处**（这才是 co-change 的来源）：

| # | 重复内容 | 位置 | 证据 |
|---|---|---|---|
| 1 | 3-2-1 会话前倒计时：700ms 轮询、3→0、`cancel` 后触发 | `focus_session/ui/departure_config_sheet.dart:157-175`、`party/ui/party_waiting_view.dart:72-88` | 两个 `_startCountdown()` 逐字同构，仅末尾 `_launch()` / `_fire()` 不同 |
| 2 | 海报三连：`_generatePoster` / `_savePoster` / `_sharePoster` | `settlement/ui/settlement_view.dart:140-234`、`party/ui/party_settle_view.dart:81-180` | `_sharePoster` 仅文件名前缀与文案 key 不同，`_savePoster` 同构 |
| 3 | 进度百分比公式 | 两个结算视图 | 均为 `totalMeters <= 0 ? 0 : metersEarned / totalMeters`，各写一遍 |

这解释了变更耦合：2026-09 至今触及专注簇的 15 次提交里，`focus_session_view` / `home_view` / `settlement_view` 各 8 次、controller 7 次。改一条「结算」需求，要在 solo 与 party 两种归宿各改一遍——**成本翻倍来自「两种归宿」这件事，不来自「模块职责过多」。**

**收敛设计（三步，均不改行为）**

| 步骤 | 产出 | 归属 | 说明 |
|---|---|---|---|
| C-1 | `SessionSummary` 值对象 + 唯一 `progressPct` 实现 | `domain/models` | 纯函数，可单测；吸收 `SettlementResult` 与 `_PartySummary` 的公共数值（进度、有效分钟、里程、标签名） |
| C-2 | `PosterActions`：生成/保存/分享一份实现，注入 `PosterRenderer` 与文案 provider | `shared/` | solo 与 party 只提供数据 + 布局 spec，不再各自处理 busy/错误/分享回退 |
| C-3 | `PreSessionCountdown`：一个 3-2-1 控制器 | `shared/` | 出发配置与结伴等待复用，统一处理 dispose 与重复触发 |

**顺序（按你选的「先补测试再收敛」）**

1. **固化行为**：现有覆盖为 `focus_flow_test`(6 例)、`settlement_view_test`、`party_flow_test`、`party_focus_settle_test`、`party_poster_test`、`focus_timer_engine_test`(13 例)。先补 3 条「同参同数」断言：相同里程与时长下，solo 与 party 的 `progressPct`、有效分钟、分摊里程一致。
2. **C-2 先做**（重复体量最大：两套海报生成/保存/分享约 200 行，且与 churn=8 的结算页绑定）；用 fake renderer 覆盖成功 / 失败 / 取消三条路径。
3. **C-1 随 C-2 一并收**（`SessionSummary` + 唯一 `progressPct`，纯函数、零 UI 风险），先写测试再改调用点。
4. **C-3 降级为可选**：3-2-1 倒计时只重复约 35 行（`departure_config_sheet.dart:157-175`、`party_waiting_view.dart:72-88`），单独抽 `PreSessionCountdown` 的收益不抵一层新抽象；等下次需求改到该流程时再顺手合并。
5. 删旧实现，跑 golden 与全量门禁。

**验收**：改「结算文案」或「海报样式」只需动 1 个文件；`party_settle_view ↔ settlement_view` 的 co-change 次数下降；golden 无 diff。

**为什么不做「把专注状态收进一个大 ViewModel」**：engine 已是单一真源，再包一层只会把 500ms tick 的写入放大到更多 widget，反而更慢。

### 11.5 对 §7 计划的连带修订

| 原条目 | 修订 |
|---|---|
| P1-1 字体瘦身 | 由 §11.3（v1.5）取代：只做 F-1 删冗余子集（−2.59MB，46.10 → 43.51MB）；F-2 装饰体子集化移出提速计划，改为可选包体专项（首选图片重编码） |
| P1-2 图片/音频审计 | 引用扫描已完成：仅 1 张 0.53MB 图片未引用；取消"≤78MiB"目标 |
| P2-1 收敛专注状态所有权 | 由 §11.4 取代：C-2（海报）→ C-1（进度）优先，C-3（倒计时）降为可选 |
| P3-1 `web/` 定位 | 已决（§11.2）：两条并存，按 W-1～W-5 执行；W-4 已确认——移植前 `web/` 停止新增功能 |
| P3-2 `src/` | **已确认并执行（2026-12-15）**：7 个空目录已删除，0 文件；真正的旧 React 版在 `.box-agent-scratch/` 里，不受影响 |

### 11.6 剩余待确认（0 项）

2026-12-15 10:35 两项均已确认：
1. **W-4**：`web/` 在移植前停止新增功能，只跟随 `sync-data` 并保持可构建；Flutter v1 功能冻结后一次性移植。
2. **P3-2**：根目录 `src/` 空壳已删除（7 个目录、0 个文件）。

### 11.7 React 端清单核对（2026-12-15 实测）

「项目里有两个 React 版本」这个印象需要修正——**真正在维护的 React 代码只有一份**。

| 位置 | 内容 | 规模 | 状态 |
|---|---|---|---|
| `web/` | Next.js 16.5 + React 19.3.1，`output: export` + Cloudflare Pages | 42 个 ts/tsx，5,556 行 | **唯一在维护的 React 应用**；未入库（W-2 待补快照） |
| `.box-agent-scratch/wandernote_src/` | Vite 8 + React 19 的 `react-example` 脚手架副本 | 20 个代码文件，9,338 行（Dec 12） | 临时工作区副本，不属交付物，随 scratch 回收 |
| `src/`（仓库根） | 早期 React 版的**目录骨架** | 7 个目录，**0 个文件** | 已于 2026-12-15 删除 |
| `design-demo/` | 静态 HTML 设计原型（`index.html` 2,937 行 + 多个对比页） | 非 React | 设计真源，保留 |

结论：
1. 「两个 React 版本」不成立——`src/` 里没有代码，第二份 React 只存在于 scratch 副本中。
2. 真正的风险不是「版本重复」，而是 `web/` **未入库**：5,556 行没有任何版本保护，一次误删或覆盖就没了。W-2 应提前到与 P0 同一天执行。
3. `design-demo/` 是视觉真源（`web/` 与 Flutter 的设计依据），不要与「旧实现」混为一谈。

---

## 12. 当前代码没有考虑到的 7 件事（第一性原理）

> 这里不是列"缺功能"，而是代码与流程里**没有为"快速且可重复地修改"预留机制**的地方。前 4 项直接决定"改一次要多久"，后 3 项决定"改一次要付多少额外代价"。它们都不需要推倒重来，但都需要被当成一等公民对待。

| # | 没考虑到的事 | 现状证据（2026-12-15 复测） | 为什么拖慢"小修改" | 对应动作 |
|---|---|---|---|---|
| 1 | **工具链入口没有唯一真相** | 项目锁 3.47.9，`.dart_tool`=3.47.9，门禁硬编码 3.47.9 绝对路径；但 PATH 上的 `flutter`=3.50.2 | 人和门禁用不同 SDK，缓存来回失效；靠"记得先 dot-source"不是机制，一忘就全量重编 | P0-1、P0-2 |
| 2 | **验证没有"受影响范围"的概念** | `run_gates` 只有 `--smoke` / `--skip-golden` / `--skip-builds`，没有 `--changed`；101 测试文件 / 509 例 / 129 golden 只能整类跑；全量（不含构建）11-27 时 245 用例已要 ~114s，现在预计 2.5–3.5 分钟 | 改一行和改一百行验证费用几乎相同；日常要么等全量，要么靠人挑测试、容易漏 | P1-6（保守 `--changed`，回放 0 漏检才启用；否则只留 `--smoke`） |
| 3 | **solo 与 party 共享的是复制粘贴，不是协议** | `_startCountdown` 2 份；海报 `_generatePoster/_savePoster/_sharePoster` 2 套；进度公式 2 份 | 结算 / 海报的每个需求默认要改两处，漏一处往往等 golden 或用户才发现；倒计时只有 35 行、风险低 | C-2（海报）→ C-1（进度）；C-3 可选 |
| 4 | **平台分叉靠"成对改文件"维持** | `providers_io.dart` 237 行 / `providers_web.dart` 213 行；`io_focus_store` ↔ `web_focus_store`；co-change 6 次 | 数据层每加一个字段或行为，必须改两份、测两份；web 侧还只是内存态，行为不完全等价 | P2-2（抽共享行为 + 参数化双测） |
| 5 | **预览通道有两条未声明的盲区** | Flutter web 上 `FocusTerrainWebView` 是桩（3D 不显示）；`providers_web` 注释写明"仅用于视觉预览与对拍，不持久化" | 3D 调参、持久化/迁移类修改在预览里看不到效果，只能回真机，反馈从秒级变分钟级 | W-3；README 明示这两条盲区 |
| 6 | **生成物和人的工作面混在一起** | 生成代码 36,769 行（占 lib 35%）正常入库显示；i18n 4 份真实语言 + 1 份伪语言；129 张 golden PNG 入库 | diff / 搜索 / review 噪音大，手改生成物风险高，一个 key 要同步 4 份 ARB | S1–S4、P1-3 |
| 7 | **改进本身没有仪表盘** | 热重载 P50 从未测过；`gates_log` 最新记录停在 2026-11-29；没有统一的测量脚本 | 只能凭体感判断"快了没有"，优化效果不可证明，回归也看不见 | P0-3 + `tool/measure_dx` |

**如果今天只做一件事**：做 P0-1——让裸 `flutter` 和门禁指向同一个 SDK。它是唯一会让其它所有优化白费的乘数项，成本不到半小时。
**如果只动一处代码**：先做 C-2（把 solo / party 两套海报生成/保存/分享收成一份 `PosterActions`）。约 200 行同构逻辑、与 churn 最高的结算页绑定，比先抽 35 行倒计时或只写一个 `progressPct` 更值。

---

## 13. 执行完成后的提升：分项、数字与证据等级

> 口径：**实测** = 今天在仓库里量到的（或 11-27 日志里可核算的）；**推算** = 对实测数字做算术；**验收线** = 计划的通过标准，不是承诺值；**未测** = 没有基线，不编造百分比。**v1.5 已按 §2.4 复审结果修订**：字体只算 F-1；全量门禁不设 60s；W-3 只算确定的 335 行。

### 13.1 能给出数字的（实测或由实测推算）

| 维度 | 指标 | 现在 | 完成后 | 变化 | 依据 |
|---|---|---|---|---|---|
| 冷启动/包体 | 字体总体积 | 46.10 MB（实测） | 43.51 MB | **−2.59 MB（−5.6%）** | 仅 F-1（§11.3） |
| 冷启动/包体 | assets 总体积 | 93.3 MiB（实测） | 约 90.7 MiB | **−2.8%** | 仅 F-1；F-2 已移出，不承诺 ≤78MiB |
| 变更扇出 | 结算 / 海报样式改动文件数 | 2（`settlement_view` + `party_settle_view`） | 1 | **−50%** | C-2 验收；golden 不变 |
| 变更扇出 | 专注类小需求平均打开文件数 | 4–5 | ≤ 2 | **−50%～−60%** | C-2 + C-1 验收；C-3（倒计时）可选 |
| 变更扇出 | 平台数据层新增一处平台行为 | 2（io + web 成对改） | 1 个 adapter + 共享测试 | 改动文件 **−50%** | P2-2 验收 |
| 阅读面（复核） | 5 个热点 UI 文件行数合计 | 7,542（实测） | 1,441 | **−81%**（目标 <3,000） | 320+324+288+290+219；本轮复核 |
| 阅读面（复核） | Top 5 `build()` 主体行数合计 | 1,700（实测） | 521 | **−69%**（目标 <600） | 86+115+117+117+86；本轮复核 |
| 阅读面（复核） | `trail_map.dart` | 2,635（实测） | 604 | **−77%**（目标 <1,200） | P2-3 复核；`build()` 131 行（<150） |
| 阅读面（复核） | ≥600 行手写文件数 | 22（实测） | 17 | −5 个（−23%） | 本轮复核 |
| 验证成本 | 日常验证 `--smoke`（3 文件） | 24s（11-27 实测，23 用例） | < 60s（当前仍是同样 3 文件） | 已是秒级，**保持**；相对全量省 80%+ | P0-4 验收 |
| 验证成本 | 单文件测试 | 26s（实测） | ≤ 20s | 约 −23% | P0-3 之后复测 |
| 验证成本 | 全量门禁（不含 golden/构建） | 约 114s（11-27，245 用例）；当前 509 用例预计 **2.5–3.5 分钟**（待测） | 不设 60s；只在提交前跑 | 不给虚假降幅；先测真实基线 | §3.7 |
| 预览保真 | focus 流程 3D 在 Flutter web 的可用度 | 0%（桩） | 100%（同一份 `focus_map.html`） | 从不可见到与真机同源 | W-3 验收 |
| 移植成本 | Next.js 可确定的重复 3D | `Focus3DMap.tsx` 335 行（实测） | 0（iframe 复用） | **−335 行确定**；`FocusMap.tsx` 372 行待 `/experience` 决策 | §11.2 |
| 开发期双端税 | 每个新功能实现遍数 | 2（若两端并行） | 1（Flutter 完成后再移植） | 开发期 **−50%** | W-4 已确认 |

补充：
- **可选包体专项（不计入上表）**：`assets/images` 46 张 JPEG 共 23.8MiB；抽样 3 张 q80 重编码为原体积的 26–27%。若全量适用，图片可降到 6–9MiB（推算），相当于比原 F-2 多省 2–3 倍，而且不牺牲 journal 字体。需逐张抽检画质与 golden 差异，单独立项。
- **review 噪音**：36,769 行生成代码（占 lib 35%）在 Git/IDE 里被标记、折叠，需要人看的 diff 少约三分之一；这不是时间百分比。

### 13.2 没有可靠数字、只给验收线的

| 指标 | 现状 | 完成后 | 为什么不给百分比 |
|---|---|---|---|
| 热重载延迟 P50 | **未测** | 目标 ≤2s；连续 3 次修改不因 SDK 切换触发全量重编 | 唯一能确定的是"消除随机全量重编"；P50 从未测过，先由 P0-3 建基线 |
| 全量门禁（含 golden / 构建） | 未测（上一版"5–15 分钟"无日志依据，已撤回） | 只在提交前跑；降幅先测基线 | 245 用例时不含 golden/构建已 114s，含 129 golden 与两次构建只会更长 |
| Web release / APK debug 构建时间 | 未测 | 基本不变（资产只 −2.8%） | 主成本在 16 个原生插件与 NDK 构建图，拆文件/删 2.59MB 字体不改变它 |
| "改一个小需求"端到端 lead time | 未测 | 不给单一百分比 | T_定位 + T_编辑 没有基线；应分项看"验证 <1 分钟""要改的文件数减半" |

### 13.3 按改动类型看，体感会怎样

| 改动类型 | 现在 | 完成后 |
|---|---|---|
| 改文案 / 配色 / 间距并确认 | 编译受 SDK 切换影响；验证靠手工挑测试或跑全量（当前预计 2.5–3.5 分钟） | 热重载稳定（目标 ≤2s），`--smoke` 基线 24s / 目标 <60s；反馈最确定的一项 |
| 改结算 / 海报 | solo、party 各改一处，漏一处靠 golden 或用户抓 | 海报只改共享实现 1 处（2 个文件 → 1 个）；C-3 倒计时若不做，仍两处（35 行，低风险） |
| 大 UI 页面局部调整 | 在 1,600–1,900 行文件、300+ 行 `build()` 里找插入点 | 目标：对应 section 是独立 widget 文件、`build()` 主体 <120 行；只抽 `_buildXxx()` 不算 |
| 数据层加字段 / 加平台差异 | io 与 web 两份实现都要改、都要测 | 共享行为 + 一个 adapter；但持久化类修改仍需真机验证（web 内存态盲区仍在） |
| 提交前回归 | 全量门禁 + golden + 两次构建，串行 | 全量保留但只在提交前跑；先测出真实基线，不再把 85s 当现状 |

### 13.4 不会提升 / 不承诺的

- **首次冷构建与原生 Android 编译基本不变**。16 个原生插件、NDK 构建图是主成本；本计划只删 2.59MB 冗余字体，不改变构建图。
- **字体不在热重载路径上**，F-2 已撤出；assets 成本主要落在首次安装、冷启动、打包与 Web 首载。
- **预览盲区**：W-3 只补 focus 流程的 3D；`providers_web` 内存态不持久化、`/experience` 的 `FocusMap.tsx` 迁移仍未解决，持久化/迁移类修改只能真机或集成测试验证。
- **拆文件不减少编译时间**；且只在同文件里抽 `_buildXxx()` 也不减少阅读面。有效的是移职责 + 搬 section widget 到独立文件。
- 在 P0-3 测出热重载 P50 与全量门禁基线前，**任何"整体提速 X%"都是编的**；本计划只承诺上面有依据的分项数字与验收线。

### 13.5 执行完先看这 5 个数

1. 新开终端 `where flutter` 第一项=3.47.9（第二项可保留 3.50.2）；IDE 内与 `tool\use-flutter.cmd` 下 `flutter --version`=3.47.9，`.dart_tool/version` 不变，`run_gates` 预检通过。
2. 连续 3 次 `tool\use-flutter.cmd run -d chrome` 后 `.dart_tool/version` 不变；热重载 P50 ≤2s（P0-3 记录）。
3. `node tool/run_gates.mjs --smoke` <60s（11-27 基线 24s）；全量门禁只在提交前跑且已记录真实基线。
4. `du -sb assets` 减少 ≥2.59MB；字体目录 ≤43.6MB；golden 无 diff。
5. 结算/海报类小需求只改 1 个文件，golden 无 diff。

---

## 附录 A：测量命令

### A.1 基线测量（固化为 `tool/measure_dx.mjs`，见 P0-3）

```powershell
. .\tool\use-flutter.ps1
flutter --version
flutter analyze --no-pub                       # 记秒数
flutter test --no-pub test/core/widgets/bottom_nav_test.dart   # 记秒数
flutter run -d chrome                          # 手记 5 次热重载，取 P50
```

### A.2 热点（churn × 行数）

```bash
cd <repo-root>
git log --name-only --format="" -- focustrail_flutter/lib \
  | grep -E "^focustrail_flutter/lib/.*\.dart$" \
  | grep -vE "\.g\.dart$|l10n/generated" \
  | sed 's|^focustrail_flutter/||' | sort | uniq -c > /tmp/churn.txt
cd focustrail_flutter
while read c f; do [ -f "$f" ] && echo "$c $(wc -l < "$f") $f"; done < /tmp/churn.txt \
  | awk '{printf "%6d %4d %6d %s\n", $1*$2, $1, $2, $3}' | sort -rn | head -20
```

### A.3 生成代码占比

```bash
cd focustrail_flutter
find lib -name "*.dart" -exec wc -l {} + | tail -1
find lib -name "*.dart" ! -name "*.g.dart" ! -path "*/l10n/generated/*" -exec wc -l {} + | tail -1
```

### A.4 函数长度扫描

脚本：`.box-agent-scratch/fnscan.py`（本次分析使用），运行：

```bash
cd focustrail_flutter && python ../.box-agent-scratch/fnscan.py lib
```

若长期使用，建议移到 `tool/fn_scan.dart` 并纳入门禁（阈值：单函数 >200 行告警）。**已落地（2026-12-15）**：`tool/fn_scan.dart` 已加入 `run_gates.mjs` 的 `fn-scan` 步骤（>200 行告警、不阻断）；当前 5 个函数超过 200 行。

### A.5 验证 l10n 拆分的收益前提

```bash
cd focustrail_flutter
time dart compile kernel lib/l10n/generated/app_localizations_zh.dart -o /tmp/zh.dill
```

若单文件编译 > 1s，§5.3 的"不拆"结论需要重新评估；否则维持。

### A.6 co-change（变更耦合）

```bash
cd <repo-root>
python - <<'PY'
import subprocess, collections, itertools
out = subprocess.run(['git','log','--pretty=format:@@@','--name-only',
                      '--','focustrail_flutter/lib'],
                     capture_output=True, text=True, encoding='utf-8').stdout
commits, cur = [], []
for line in out.splitlines():
    s = line.strip()
    if s == '@@@':
        if cur: commits.append(cur)
        cur = []
    elif s.startswith('focustrail_flutter/lib') and s.endswith('.dart') \
            and '.g.dart' not in s and '/generated/' not in s:
        cur.append(s.replace('focustrail_flutter/',''))
if cur: commits.append(cur)
pairs = collections.Counter()
for c in commits:
    for a, b in itertools.combinations(sorted(set(c)), 2):
        pairs[(a, b)] += 1
for (a, b), n in pairs.most_common(20):
    if n < 3: break
    print(n, a, '<->', b)
PY
```

> 注意：历史中包含已删除的 `cabin` / `collection` 模块，统计结果里会出现它们的文件；当前活跃模块为 schedule / journal / focus_session / onboarding / explore / archive / party / home / settings / settlement / store。

---

## 附录 B：决策记录

### B.1 已决策（2026-12-15）

| 议题 | 决策 | 章节 |
|---|---|---|
| `web/` 定位 | 两条并存：`focustrail_flutter/web/` 作开发预览，根目录 `web/` 作 Flutter 完成后移植的上线网页版；3D 收敛到共享 `focus_map.html` | §11.2 |
| 字体 | **v1.5 修订**：只删同族冗余子集 F-1（−2.59MB，零渲染差异）；三款装饰体子集化撤出提速计划（可选包体专项，手账地名二级字会掉字体）；全量衬线体保留 | §11.3 |
| 专注流程收敛 | 先补「同参同数」characterization 测试，再抽 `PosterActions`（C-2）→ `SessionSummary`（C-1）；`PreSessionCountdown`（C-3）降为可选 | §11.4 |
| `web/` 移植前节奏（W-4） | **停止新增功能**，只跟随 `sync-data` 并保持可构建；Flutter v1 冻结后一次性移植 | §11.2 / §11.6 |
| `src/` 空目录（P3-2） | **已清理**：7 个空目录、0 文件，2026-12-15 删除 | §11.6 |
| SDK 默认（P0-1） | **两层均已确认**：仓库级（`.vscode` 的 `dart.flutterSdkPath` + 统一 `tool/use-flutter.cmd` + `run_gates` 版本预检与 `FOCUSTRAIL_FLUTTER_SDK` 回退）；本机级（把 `D:\flutter-3.47.9\bin` 前置到用户 PATH，保留 3.50.2 在后，重启终端/IDE） | §7 P0-1 |

### B.2 待确认

无。两项待确认项已于 2026-12-15 10:35 确认并记录在 §11.6；§13 给出执行后的量化预期与证据等级。

### B.3 本节事实的复现命令

```bash
cd <repo-root>

# 两个 web 各自是什么
ls focustrail_flutter/web           # Flutter 平台脚手架
head -20 web/package.json           # Next.js 应用
git ls-files web | wc -l            # 0 = 未入库

# web/ 依赖 Flutter 数据
head -12 web/scripts/sync-data.mjs

# 字体清单与体积
cd focustrail_flutter && python -c "
import os
for r,d,fs in os.walk('assets'):
    for f in fs:
        if f.lower().endswith(('.ttf','.otf')):
            p=os.path.join(r,f); print('%8.2f MB %s'%(os.path.getsize(p)/1048576,p))
"

# 计时引擎的实际使用者（验证「真源单一」）
grep -rln FocusTimerEngine lib test

# 会话前倒计时的重复
grep -n "_startCountdown" -A 14 lib/features/focus_session/ui/departure_config_sheet.dart \
    lib/features/party/ui/party_waiting_view.dart

# web 端 3D 走桩
head -12 lib/shared/map/focus_terrain_webview.dart

# 字体两个关键结论（冗余判断 + 装饰体覆盖率）
python -c "
from fontTools.ttLib import TTFont
base='assets/'
full=TTFont(base+'journal/fonts/NotoSerifSC.ttf',lazy=True)
sub=TTFont(base+'fonts/NotoSerifSC-Subset.ttf',lazy=True)
fc=set(full.getBestCmap()); sc=set(sub.getBestCmap())
print('subset 码位缺失于全量:',len(sc-fc))
gb=set()
for hi in range(0xB0,0xF8):
    for lo in range(0xA1,0xFF):
        try: gb.add(ord(bytes([hi,lo]).decode('gb2312')))
        except: pass
for n in ['ZCOOLXiaoWei','MaShanZheng','ZCOOLKuaiLe']:
    cm=set(TTFont(base+'journal/fonts/%s.ttf'%n,lazy=True).getBestCmap())
    print(n,'GB2312 覆盖', len(gb&cm),'/',len(gb))
"
```

---

## 14. 2026-12-25 执行记录（环境迁移 + 门禁快路径）

> 依据 `docs/iteration-speed-diagnosis-2026-12-25.md` 复审后执行；本节只记录已落地项与实测，未落地项列在末尾。

### 14.1 已落地

| 项 | 内容 | 验证 |
|---|---|---|
| C→D 环境迁移 | `TEMP/TMP`（用户级）→ `D:\Temp`；`focustrail_flutter/build` 用 NTFS junction → `D:\focustrail-build\<jam>\build`；清理 `AppData\Local\Temp` 1.2 GB；移走 C 盘 140 MB 中断 clone（`C:\Users\<user>\focustrail`）；主仓 `git gc --prune=now`（pack 288.8→227.8 MiB） | C 盘可用 3.5→4.7 GB；`build` 为 Junction 且测试缓存落在 D |
| 修复 i18n 红 | `cinematic_tokens.dart` 两处 mood 文案加 `// i18n-ignore`（同步改生成器 `tools/export_cinematic_globe.mjs`）；`globe_scene.dart` debugPrint 改英文 | `dart run tool/i18n.dart` 通过 |
| `run_gates` 快路径 | 新增 `--fast`（仅 3 个冒烟测试）；`package_config` 新鲜时跳过 `pub-get`；纯 Dart 检查（format/layers/fn-scan/i18n）并行；golden 改为显式 5 个入口 + `-j 1`；本地补齐 i18n / i18n-content；子进程 `TEMP/TMP` 指到 `D:/tmp-flutter` | `--smoke` 61.2 s、`--fast` 35.3 s、golden 52.8 s、`--skip-builds` 514.7 s 全绿 |
| 减少检查频率 | `lint` / `analyze` / `golden` 按输入指纹缓存（`gates_log/.stamps.json`），输入未变时跳过，`--no-cache` 强制重跑；只改 docs 等非代码路径时整套门禁直接跳过；新增 `--changed`（仅单 feature 改动时按 import 图选测，跨 feature/非 feature 自动回退全量）；安装 `.githooks/pre-commit`（仅暂存 Dart 时跑 `--fast`） | 连续两次 `--smoke`：71.9 s → 33.7 s；`--changed` 选中 13 个测试（60 用例）135.9 s 通过 |
| 修复 golden 抖动 | `passport_golden_test.dart` 连续 `savePage` 未传 `now`，`WebMemoryJournalStore` 用微秒时间戳生成 page id，同微秒会互相覆盖，导致页数在 2/3 之间抖动（36px diff）；改为显式时间戳并更新 `wall.png` / `filter.png` 基准 | golden 连续两次 18 用例全绿 |
| CI | `concurrency` 取消旧运行；各 job 加 timeout；format 限定 `lib test tool`；analyze/test 加 `--no-pub`；去掉 `--coverage`；golden 显式 5 个入口；analyze/golden 加 pub cache；Web/Android/iOS 构建只在 push `master` 或 `workflow_dispatch` 跑（PR 只跑 analyze/test/golden） | 工作流静态检查 |
| 文档 | `AGENTS.md` 验证节奏改为 `--fast / --smoke / --skip-builds / 全量` 四级，并记录 build junction 与 TEMP 约定 | — |

### 14.2 实测对比（本机，2026-12-25）

| 指标 | 文档基线 | 执行后 | 说明 |
|---|---|---|---|
| `--smoke` | 140.4 s | **61.2–75.7 s**（无改动复跑 33.7 s） | 跳过 pub-get + 并行 lint + 暖测试缓存；lint 指纹命中时只跑测试 |
| `--fast`（3 冒烟文件） | — | **35.3 s**（冷 89.8 s） | 仅测试，内环用 |
| golden（18 用例） | 220 s | **52.8–65.3 s** | 显式 5 入口，省去加载全部 118 个入口 |
| 全量非 golden（745 用例） | 284 s | **272.4 s** | 未改测试结构 |
| `--skip-builds` | 540.1 s | **514.7 s** | 其中 analyze 冷缓存 136.9 s（暖 39.6 s） |
| C 盘可用 | 2.9–3.5 GB | **4.7 GB** | 且后续 build/temp 不再增长在 C |

### 14.3 复审结论（对诊断文档的修正）

- **C→D 不是 I/O 提速**：C 与 D 同属一块 256 GB LITEON SSD；迁移只解决 C 盘空间压力，不改变磁盘速度。D 盘实际只剩 16 GB（非 22 GB），只适合放可重建的 `build/` 与 `TEMP`，不适合整体搬仓库/worktree。
- **多项已在 D**：`PUB_CACHE=D:\PubCache`、`GRADLE_USER_HOME=D:\GradleHome`、`ANDROID_HOME=D:\Android\Sdk`、`PLAYWRIGHT_BROWSERS_PATH`、页面文件 `D:\pagefile.sys` 均已在 D，文档 P0-3 的对应建议属于已完成项。
- **CI 两处误判**：`docs-only` 不会触发 Flutter CI（workflow 已有 paths 过滤）；CI 已有 `Pseudo localization up to date` 步骤，并非「只 diff l10n/generated」。
- **golden 实际 5 个文件**：另 3 个含 `matchesGoldenFile` 的文件被 `JOURNAL_PREVIEW` 等 `fromEnvironment` 开关挡住，默认不执行；文档「8 文件 / 20 断言」口径偏大。
- **C 盘 ≥15 GB 目标不现实**：C 盘 77 GB 已用主要是用户应用（AppData 19.5 GB、`.office-raccoon` 8.3 GB、`.workbuddy` 6.5 GB 等），开发侧清理只能释放约 1.3 GB；现实目标是止住增长并保持 ≥4–5 GB。
- **冷启动成本被低估**：新 worktree 首次 analyze 3m51s、第二次 86.7s、暖缓存 39.6s；冒烟测试冷 89.8s、暖 35.3s。每个新 Capy 线程/新 worktree 都会付一次冷缓存成本，文档只记录了暖值。

### 14.4 未执行（需要单独决策或硬件）

- `docs/globe-baseline/` 75 MB / 155 PNG 迁出 Git（LFS 迁移会重写历史并需 force push；WebP 转换需改全部文档链接；ffmpeg 无损重压仅省约 1%，不值得）。
- 内存升级到 16 GB（硬件）；本机 7.2 GB 在测试期间仍会吃紧。
- 平台双写完全收敛（`ec4cd6a` 已收敛结算编排与付费过滤，剩余 `providers_io/web`、`io/web_focus_store` 需逐项确认 web 内存态差异）。
- i18n `add/sync` 工具命令（P3-1，属功能增强，不影响当前内环耗时）。
- 诊断文档 P3-2/P3-4 已过时：solo/party 海报三连与进度公式已在 `64f0634` 收敛；`trail_map`、`focus_session_view`、`home_view`、`settings_view`、`settlement_view`、`route_detail_sheet` 已在 `7acfb8e`/`846f39f`/`c94a36f`/`edfd977`/`d7fd627`/`dbf76bc`/`35bae9f`/`64d629e`/`a64a0c9`/`96dac3b` 拆分（当前分别 739/323/285/320/219/328 行）。

---

*本计划的所有数字均来自 2026-12-15 在 `c19894b` 上的实测；标注"推断/待测"的项未被实际测量，不作为结论依据。2026-12-25 的执行与复测见 §14。*
