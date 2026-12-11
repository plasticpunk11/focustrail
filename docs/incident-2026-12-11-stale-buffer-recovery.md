# 事故报告：并发会话旧 Buffer 覆盖工作树（2026-12-11）与恢复方案

> 状态：**v2 已评审修正，执行中**。v1 的影响面有漏判（13+1 → 实为 21+4），已按 mtime 时间窗取证修正。
> v1 的修复策略（方案 A：基于树上完好的新 API 重做、门禁全绿收敛）经复核**仍然成立**，且对新增受影响文件同样适用。

## 1. TL;DR

- 12:46–12:53 之间，一个并发运行的旧 AI 会话把它内存中的**旧版本文件内容整写覆盖**到工作树，覆盖 **29 个文件**（12:44–13:00 mtime 时间窗取证）后已被用户关闭。
- 其中 `pubspec.yaml` 为部分回退，**已精确恢复**（依据本会话留存的完整 diff，pub get 验证通过）；`design-demo/index.html` 被写入但内容与 HEAD 完全一致（**确认未受损**）。
- 实际受损 **21 个文件**（16 lib + 5 test），分三类：
  - **12 个 tracked 文件被整体回退到 HEAD**（v1 已识别其中 10 个）；
  - **8 个 tracked 文件被写入过期中间版本**（保留了结构性改动、丢失 l10n 层）——v1 漏判；
  - **4 个 untracked 新文件被写入过期快照**——v1 漏判。
- 当前工作树**编译不过**（16 个 error，集中于 4 个文件），i18n 门禁红（14 个文件超基线裸中文），分批提交被阻塞。
- 修复方式：**基于树上完好的新 API + 完整 ARB 键集重做这 21 个文件**（非字节级考古）。目标收敛于「门禁全绿」。
- 恢复后按既定 9 批次方案提交（见 §7）。
- ⚠️ 附带损失：`providers_web.dart` 中用户在途改动（12:41 analyze 报 `directive_after_declaration` 的那处）被旧 buffer 清掉，**无法恢复**；该文件当前编译干净，提交前需用户知悉此点。

## 2. 事实时间线（证据可查）

| 时间 | 事件 | 证据 |
|---|---|---|
| 12:38 | 完成工作日志写入 `.workbuddy/memory/2026-12-11.md`（i18n P0~P6-7、溢出修复、golden 重建、历史测试修复 478 全绿）；**日志明确记载当时 i18n check 全绿** | 日志 mtime + 内容 |
| 12:41 | 本会话首次 `git status`：223 M + ~140 未跟踪；`flutter analyze` 仅 1 error（providers_web 的 `directive_after_declaration`） | 首次 status 输出、`build/analyze_precommit.log` |
| 12:46 | 本会话读取 `pubspec.yaml` diff：含 maplibre 0.28.1、webview_flutter、analyzer、generate:true、l10n 资源、字体子集 ×6 | 本会话记录 |
| **12:51:20** | `pubspec.yaml` 被写回中间状态（保留 webview 改动、丢失 i18n 改动）——**非 git checkout（不是整体回退），是旧 buffer 整写** | 文件 mtime + 内容比对 |
| 12:51–12:53 | 事故窗口写入共 29 个文件（12:44–13:00 mtime 扫描，见 §4）；12:51:51 `pubspec.lock` 被 pub get 重写 | mtime + 内容比对 |
| 12:53 | 用户确认并发会话已关闭；本会话恢复 pubspec.yaml 六处丢失内容 | pub get 通过 |
| 13:05 | 重跑门禁：analyze 报 16 个 error，集中于 4 个文件 → 证实回退范围超出 pubspec | `build/gate.log` |
| 13:31–14:00 | **v2 评审**：mtime 时间窗扫描 + 逐文件 git 状态比对 + ARB 键对应抽查，查出 v1 影响面漏判（见 §4） | `find -newermt` 输出、i18n check 输出 |

## 3. 根因

- **直接原因**：两个会话同时打开同一工作树。旧会话退出/被关闭时，把其上下文中的旧文件 buffer 写回磁盘（典型「丢失更新」竞态，与 Edit 工具同文件多编辑的丢失更新同族，但来自外部进程）。
- **为何不是 git 回退**：pubspec.yaml 只被回退了一部分（保留 12:38 之前的 webview 改动、丢失 i18n 改动）——HEAD 版本不含 webview 改动，故排除了 `git checkout/restore`，指向「旧会话某个中间时刻的文件快照」。该旧快照的时刻介于「结构性改动完成」与「l10n 扫荡（12-10 14:09 定稿的 ARB + 之后一日的中文化适配）」之间。
- **为何 IDE 本地历史无效**：Trae/Qoder 系的 local history 只记录编辑器内的人工编辑；AI 会话经工具 API 写文件，不产生快照（已实测：Trae CN History 1036 条中 focustrail 命中 0）。
- **为何会话检索无效**：`conversation_search`（2026-12-09 起）0 命中，无法从旧会话 transcript 找回文件内容。
- **取证方法（v2 新增，已验证有效）**：`find -newermt "事故窗口"` 扫描 mtime，得到完整写入集合，再逐文件 `git status --porcelain` 区分「整体回退 / 过期改写 / 未受损」。此法把影响面从 13+1 修正为 29（受损 21）。

## 4. 影响面（v2 修正：受损 21 + 未损 8，共 29 个窗口写入文件）

分类依据：
- ❶ 直接证据 = analyze 报错定位；
- ❷ 间接证据 = ARB 键与裸中文一一对应（如 `focusSessionSoundWind`↔'山风'、`mapOfflineIllustration`↔'地图离线示意…'、`mapRegion*`↔'中国/日本/…'），且 12:38 日志记载 i18n check 全绿 → 当时不可能是裸中文；
- ❸ mtime 在事故窗口 + git 状态比对。

### 4.1 需重做的 21 个文件

| # | 文件 | git 状态 | 证据 | 丢失内容 |
|---|---|---|---|---|
| 1 | `lib/core/widgets/bottom_nav.dart` | 回退到 HEAD | ❶❸ | 标签走 `widget.tab.label(AppLocalizations.of(context))`（`lib/core/navigation/app_tab.dart:22`）；`ValueKey('nav-tab-${tab.id}')`；Semantics 同步 |
| 2 | `lib/features/home/ui/home_view.dart` | 回退到 HEAD | ❶❸ | `PlanBlock`/`planBlocksProvider` → `PlanItem` + `planItemsProvider`（providers_io.dart 已存在）；78 处中文字面量接 ARB `home*` 键（69 键） |
| 3 | `lib/features/focus_session/controller/focus_session_controller.dart` | 回退到 HEAD | ❶❸ | `showTargetReached` 补 `title:`/`body:`；`_engine.awayNotice` → `AwayOutcome.awaySeconds`（**类名更正：v1 误写为 AwayEvent**，实为 `AwayOutcome`，engine.dart:19） |
| 4 | `lib/features/focus_session/ui/focus_session_view.dart` | 过期改写（保留 +47 结构改动） | ❷❸ | **v1 漏判，最重灾区**：76 处 l10n 丢失，ARB `focusSession*` 键完美对应（计时模式/番茄/音效/随笔/加班等 60+ 键） |
| 5 | `lib/core/overlay/overlay_controller.dart` | 过期改写（保留 +15） | ❷❸ | **v1 漏判**：21 处，覆盖层 title getter（路线详情/出发配置/结伴徒步/邀请等待厅/专注会话）等接 l10n |
| 6 | `lib/features/party/ui/party_settle_view.dart` | 回退到 HEAD | ❷❸ | 38 处 l10n（ARB `partySettle*` ×25+ 齐全） |
| 7 | `lib/features/party/ui/party_waiting_view.dart` | 回退到 HEAD | ❷❸ | 33 处 l10n（`partyWaiting*` 齐全） |
| 8 | `lib/features/party/ui/party_widgets.dart` | 回退到 HEAD | ❷❸ | 2 处 l10n |
| 9 | `lib/shared/party/party_avatar.dart` | 回退到 HEAD | ❷❸ | 1 处（`partyAvatarSemantics`） |
| 10 | `lib/shared/painting/party_poster_painter.dart` | 回退到 HEAD | ❷❸ | 5 处（海报文字为绘制参数，从 settle view 传 l10n 文案进去） |
| 11 | `lib/shared/map/trail_map.dart` | 过期改写（保留 +766） | ❷❸ | **v1 漏判**：16 处——离线 chip ×2 接 `mapOfflineIllustration`/`mapOfflineMode`，其余 debugPrint 日志加 `// i18n-ignore` |
| 12 | `lib/shared/map/trail_layers.dart` | 过期改写（保留 +127） | ❷❸ | **v1 漏判**：34 处——地区显示名接 `mapRegion*`（中国/日本/北美/欧洲/大洋洲/南美/非洲/喜马拉雅，键齐全） |
| 13 | `lib/shared/map/debug_camera_panel.dart` | 过期改写（untracked 新文件） | ❷❸ | **v1 漏判**：5 处，开发者调试面板文案 → `// i18n-ignore`（无 ARB 键，12:38 绿态只能是豁免） |
| 14 | `lib/shared/map/focus_extras.dart` | 过期改写（保留 +24） | ❷❸ | **v1 漏判**：7 处 debugPrint 日志 → `// i18n-ignore` |
| 15 | `lib/shared/map/focus_terrain_webview_io.dart` | 过期改写（untracked 新文件） | ❷❸ | **v1 漏判**：3 处 onUnavailable 错误文案 → `// i18n-ignore`（无 ARB 键） |
| 16 | `test/features/party/party_focus_settle_test.dart` | 回退到 HEAD | ❶❸ | import 已删除的 `schedule_controller.dart` → `schedule_view_controller.dart`；`scheduleTickProvider` → `scheduleNowProvider` |
| 17 | `test/features/party/party_flow_test.dart` | 回退到 HEAD | ❷❸ | 断言适配 l10n 标签与新 API |
| 18 | `test/features/party/party_poster_test.dart` | 回退到 HEAD | ❷❸ | 同上 |
| 19 | `test/shared/party_teammate_markers_test.dart` | 回退到 HEAD | ❷❸ | 同上 |
| 20 | `test/shared/map/trail_layers_test.dart` | 过期改写（+54，未回退） | ❸ | mtime 在窗口内；无裸中文；与 stale lib 的一致性待全量测试验证 |
| 21 | （机动）`lib/shared/map/focus_terrain_webview.dart` / `_stub.dart` | 过期改写（untracked） | ❸ | mtime 在窗口内，无裸中文、无编译错误 → 大概率旧 buffer 内容≈最新版；不单独重做，靠 analyze+全量测试兜底 |

### 4.2 窗口写入但未受损 / 已恢复的 8 个

| 文件 | 结论 |
|---|---|
| `pubspec.yaml` | ✅ 已精确恢复（pub get 验证） |
| `pubspec.lock` | ✅ pub get 重写，正常 |
| `lib/l10n/generated/app_localizations*.dart` ×4 | ✅ 12:55 由完好的 ARB 重新生成（含 partySettle*/mapRegion* 新 getter） |
| `lib/app/overlay_host.dart`（+13） | ✅ 契约完好：`const PartyWaitingView()` / `PartySettleView(key, result…)`，是 party 重做的构造函数约束 |
| `lib/data/providers_io.dart`（+99） | ✅ 编译干净、`planItemsProvider` 在位；无法排除丢失极晚期微调，靠全量测试兜底 |
| `lib/data/providers_web.dart`（+100） | ⚠️ 编译干净，但 12:41 存在的用户在途 error（`directive_after_declaration`）已消失 → 该改动被旧 buffer 清掉，**不可恢复** |
| `design-demo/index.html` | ✅ v1 记「无法评估」；v2 实测与 HEAD 内容一致（cmp 报差异为 CRLF 规范化假象）→ **确认未受损** |

### 4.3 未受损确认

其余 ~210 个改动文件 + ~140 个新文件完好（ARB ×4 完好且未被窗口写入、i18n 全栈、日程重写、数据层 schema v9、文档、全部 goldens）；关键抽查（app_tab、engine、通知服务、字体文件、l10n.yaml）全部通过。

## 5. 修复策略对比（为何选重做）

| 方案 | 可行性 | 结论 |
|---|---|---|
| **A. 基于新 API + ARB 键重做（选定）** | 依赖方全部完好：ARB 1150 键齐全（party/home/focusSession/map 等全覆盖，未被窗口写入）、`app_tab.label(l10n)` 新签名在树、`planItemsProvider`/`scheduleNowProvider` 在树、`AwayOutcome.awaySeconds` 在树、生成层已含全部新 getter。重做以「门禁全绿」为收敛目标，不依赖丢失字节的还原 | ✅ 内容必然与树一致；工作量中上（21 文件，机械 l10n 替换 ~250 处 + 2 处 API 适配 + 若干 i18n-ignore 恢复） |
| B. 考古恢复原始内容 | IDE 历史 0 命中、会话检索 0 命中、无 git 快照（大部分从未 add/commit） | ❌ 恢复源不存在 |
| C. 先提交其余、21 文件留尾 | 中间 commit 编译不过；最终仍要重做 | ❌ 违反「每步门禁」惯例，留两次工作量 |

**关键定位**：重做的验收标准是 `flutter analyze` 0 error + 全量测试恢复 478 绿 + golden 全过 + i18n 四项门禁绿，**不是**逐字节复刻丢失内容。

## 6. 逐文件修复方案（执行顺序即依赖顺序）

### 6.1 `bottom_nav.dart`
- `Semantics.label` 与 `Text`：`widget.tab.label(AppLocalizations.of(context))`（`lib/core/navigation/app_tab.dart:22`）。
- `ValueKey('nav-tab-${widget.tab.label}')` → `'nav-tab-${widget.tab.id}'`；icon key 同理。
- 对照测试 `test/core/widgets/bottom_nav_test.dart`（完好、已适配新版）验收。

### 6.2 `home_view.dart`
- import `plan_block.dart` → `plan_item.dart`（+ occurrence 相关）；`planBlocksProvider` → `planItemsProvider`；`List<PlanBlock>` → `List<PlanItem>`（:81/:82/:538/:554 四处类型位）。
- 参考 `notification_bootstrap.dart`（完好）的新 API 用法。
- 中文字面量按 ARB `home*` 键替换（69 键已就绪）。

### 6.3 `focus_session_controller.dart`
- `showTargetReached` 补 `title: l10n.xxx, body: l10n.xxx`（ARB `focusSession*` 键）。
- `_engine.awayNotice` → 消费 `AwayOutcome.awaySeconds`（engine.dart:19-35，**v1 误写类名 AwayEvent，已更正**）；控制器内 `awayNotice` 字段链按新语义重写：离开超时提示由「引擎给文案」改为「引擎给秒数、控制器用 l10n 生成文案」（ARB `focusSessionDistractionHint` 即为此设计）。
- 参照 `focus_flow_test.dart`（完好）断言验收。

### 6.4 `focus_session_view.dart`（v1 漏判，新增）
- 76 处按 ARB `focusSession*` 键替换（音效标签表、计时模式、番茄轮次、随笔摘要、加班态等，键已逐一对应核实）。

### 6.5 `overlay_controller.dart`（v1 漏判，新增）
- 21 处 title/文案 getter 接 l10n；注意 getter 不持 context 的，改为接收 l10n 参数或由 overlay_host 在构建时传入（以 overlay_host 现有契约为准，**构造方式不改**）。

### 6.6 party UI 集群 ×5
- 全部硬编码中文 → `AppLocalizations`（键集已确认存在）。
- `party_settle_view` 已 import `app_tab.dart`/`format.dart`：注意 `format.dart` 新签名要求传 `l10n.localeName`。
- `party_poster_painter`：海报文字为绘制参数，从 settle view 传 l10n 文案进去（painter 本身不持 context）。
- 构造函数**不改**：`overlay_host.dart` 按 `PartySettleView(key, result…)` / `const PartyWaitingView()` 调用，现状签名即契约。

### 6.7 map 集群 ×5（v1 漏判，新增）
- `trail_map`：离线 chip ×2 接 `mapOfflineIllustration`/`mapOfflineMode`；其余 debugPrint 日志加 `// i18n-ignore`。
- `trail_layers`：地区显示名表接 `mapRegion*`（8 键）。
- `debug_camera_panel`（开发者调试面板）与 `focus_extras`/`focus_terrain_webview_io`（日志与错误回调）：无 ARB 键、12:38 绿态只能是豁免 → 加 `// i18n-ignore` 恢复原状。

### 6.8 测试 ×4+1
- `party_focus_settle_test`：import 改 `schedule_view_controller.dart`，`scheduleTickProvider` → `scheduleNowProvider`。
- `party_flow_test` / `party_poster_test` / `party_teammate_markers_test`：断言改走 l10n 文案（参照 `main_flow_i18n_test.dart` 的写法）。
- `trail_layers_test`：未被回退，跑全量时验证一致性，按需微调。

## 7. 恢复后验证与分批提交

### 7.1 门禁（顺序执行，避免并行 OOM——今日两次实测并发会 OOM/线程枯竭）
1. `flutter analyze` → 0 error（providers_web 的旧 error 已随用户在途改动一并丢失，不再入白名单）
2. `flutter test --concurrency=2` → 全量恢复 478 绿基线（含 golden `--tags golden`）
3. `dart run tool/i18n.dart check-content` + `dart run tool/check_layers.dart` → 绿
4. `dart run tool/i18n.dart check` → 14 个超基线文件全部清零（l10n 或 i18n-ignore）

### 7.2 分批提交（9 批，依赖序；v1 结构不变，各批纳入新增重做文件）
| # | commit | 内容 |
|---|---|---|
| 1 | `chore(repo)` | .gitignore（web/、.agents 等）+ skills-lock.json |
| 2 | `chore(deps)` | pubspec.yaml + pubspec.lock |
| 3 | `feat(data)` | 持久层 schema v5→v9 + tables/repositories/models/domain services/stores/seeders/providers |
| 4 | `feat(i18n)` | l10n 全栈 + 字体子集 + lproj + tool/i18n + locale goldens + 本批含重做的 bottom_nav/home_view/**focus_session_view/overlay_controller** |
| 5 | `feat(schedule)` | 日程重写 + 提醒链路 + schedule 测试/goldens（含 focus_session_controller 重做） |
| 6 | `feat(map)` | 地形 webview 3D + mapstyles + explore + 路线封面 + platform 配置（gradle/manifest）+ **map 集群重做 ×5** |
| 7 | `feat(ui)` | 设计系统（tokens/widgets/溢出修复）+ 其余视图 + party 集群重做 + 视觉 goldens |
| 8 | `test` | 历史遗留测试修复 + **5 个测试文件重做** |
| 9 | `docs` | 8 份计划/审查文档 + design-demo 原型 |

每个 commit 前用独立进程抽查该批文件 diff 与预期一致（防再次覆盖）。

## 8. 预防措施（防再次发生）

1. **单写者纪律**：任何 AI 会话开工前确认没有其它会话/IDE 挂在同一个仓库；旧会话必须先关再开新。
2. **会话快照**：每次会话开始时 `git stash create "wip-snapshot"`（tracked 文件）或把受影响文件拷贝到 `build/recovery-snapshot/`（untracked 文件）——被覆盖时可用快照恢复。本次执行前已先快照 25 个文件（build/recovery-snapshot.tar.gz）。
3. **写前校验**：批量写文件前先 `git diff --stat` 记录基线，写完复核；发现 diff 面积异常缩小立即停手。
4. **提交窗口最小化**：完成即提交，缩短「只存在于工作树」的时间窗。本次事故的根本放大器是 12 天未提交（最后全绿 11-27，事故发生在 12-11）。
5. **取证标准化**：疑似覆盖事故先用 `find -newermt "<窗口>"` 扫描 mtime 圈定全部写入文件，再逐文件 git 状态比对——不要只靠 analyze 报错定位（本次 analyze 只暴露了 4/21）。

## 9. v1 误判漏判清单（评审记录）

| # | v1 论断 | v2 查实结论 |
|---|---|---|
| 1 | 影响面 13+1 文件 | 实为 29 个窗口写入、21 个受损；漏 7 个 lib 文件（focus_session_view 76 处最重）+ 1 个测试 + 2 个机动 |
| 2 | 「party 集群改完后 i18n check 才变绿」 | 只对了 1/14：map/overlay/focus_session_view 等 14 个文件全部超基线，party 只是其中一部分 |
| 3 | party 集群裸中文 75/62/7/6/19 处 | 实测 38/33/2/1/5 处（计数口径不同，不影响修法） |
| 4 | 「AwayEvent.awaySeconds」 | 类名实为 `AwayOutcome`（awaySeconds 字段与行号区域正确） |
| 5 | design-demo/index.html「无法评估」 | 与 HEAD 内容一致，确认未受损 |
| 6 | 「地形 webview 未受损」 | 不成立：trail_map/trail_layers/debug_camera_panel/focus_extras/focus_terrain_webview_io 全部被过期改写 |
| 7 | （v1 未提） | providers_web 用户在途改动（directive_after_declaration）被清掉，不可恢复 |
| 8 | （v1 未提） | 生成的 app_localizations*.dart 12:55 重新生成，与完好 ARB 一致，无需处理 |
