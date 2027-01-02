# FocusTrail UI/UX B7 · 首页改造记录（2027-01）

> 批次：P2 · B7 首页 `home`  
> 日期：2027-01-02  
> 依据：[UI/UX 改版执行计划](../ui-ux-redesign-execution-plan.md)、[design.md](../design.md) v1.2、[B0 基线报告](ui-ux-baseline-2027-01.md)、[B5 试点对拍记录](ui-ux-pilot-2027-01.md)、[HTML 样张 v5](../../design-demo/ui-ux-direction-demo.html)  
> 范围：`focustrail_flutter/lib/features/home/**`、首页 ARB 4 语言、首页测试 / golden / manual 截图；基于 B6 全局壳层（`capy/b6-flutter-shell`，commit `a24a13ba`）；不改 `web/`、`server/`、不改 B6 壳层文件与主题 token  
> 截图证据：`docs/review/assets/ui-ux-home-2027-01/`（7 张）  
> Golden：`focustrail_flutter/test/golden/goldens/pilot_home_{light,dark}.png`（按 B7 预期更新）

---

## 0. 结论摘要

**B7 首页改造完成，自动化验证通过。**

- 首屏补回唯一主行动：有进行中旅程时显示「继续旅程」→ 打开当前路线出发配置；无进行中旅程时显示「开始一段旅程」→ 去探索选路线；存在未结算快照时让位给恢复卡，避免同屏两个主按钮。
- 首页补齐加载 / 错误 / 空三种状态：加载骨架、错误说明 + 重试、空态说明 + 去探索；四语言文案全部走 ARB。
- 分区标题右侧「全部」从纯装饰文本改为可点击入口（≥44dp 热区，去探索 Tab）。
- 全部首页卡片复核：照片画框、语义 token、间距节奏、200% 字号；时令大卡改为内容自适应高度，不再固定 214dp 截断标题；修复 `homeMoods` / 世界书架引用不存在的 `camino-sarria`（改为 `camino-frances`）；世界路线卡距离元信息与成就距离单位迁入 ARB。
- 首页不使用毛玻璃（玻璃留给底栏 / Sheet / 浮层）；首页范围无硬编码色值、无 `<11px` 文本、无 `inkMuted`。
- 自动化：首页 12 项测试通过（新增 B7 7 项）；试点三屏 4 语言 × 1.3× / 2.0× 溢出 8/8、对比度矩阵通过；pilot 首页 golden 2/2 更新并复验；B7 manual 截图 7/7 生成；analyze 0 issue；`check_layers` 通过。
- 未包含：G2 人工签收仍待用户复核；B7 基于 B6 全局壳层分支（`capy/b6-flutter-shell`）执行，复用 B6 的底栏玻璃 / 浮层 / 转场，不改 `app_shell.dart` / `bottom_nav.dart` 等壳层文件。

---

## 1. 改动清单

### 1.1 首屏主行动与入口层级

- 新增 `lib/features/home/ui/widgets/home_primary_cta.dart`：全宽 `AppButton` primary（高 52dp，`play` / `compass` 图标），作为首屏唯一主 CTA。
  - 有进行中旅程 → `homeContinueJourney`「继续旅程」，打开 `DepartureConfigOverlay(routeId: activeRoute.id)`。
  - 无进行中旅程 → `homeStartJourney`「开始一段旅程」，跳转探索 Tab。
  - 存在未结算快照时隐藏主 CTA，由恢复卡的「恢复计时」承担唯一主行动。
- `home_view.dart` 顺序：品牌栏 → 今日卡 →（恢复卡）→（进行中旅程卡）→ 主 CTA → 发现内容流 → 编辑手记 → 成就三格。
- `home_section_rail.dart`：`HomeSectionHead` 新增 `onMore`，右侧「全部」改为 `AppPressable`（min 44×44dp），语义标签包含分区名；四个分区均接到探索 Tab。

### 1.2 加载 / 错误 / 空状态

- 新增 `lib/features/home/ui/widgets/home_state_views.dart`：
  - `HomeLoadingSkeleton`：今日卡 / 旅程卡 / 主 CTA / 分区标题 / 时令卡的静态骨架，`Semantics(label: commonLoading, liveRegion: true)`。
  - `HomeErrorState`：`triangleAlert` 图标 + `homeLoadErrorTitle` / `homeLoadErrorBody` + 48dp「重试」按钮；重试 invalidate `catalogProvider` / `treksProvider`。
  - `HomeEmptyState`：`compass` 图标 + `homeEmptyTitle` / `homeEmptyBody` + 48dp「去探索」按钮。
- `home_view.dart` 监听 `catalogProvider` 与 `treksProvider` 的 `AsyncValue`：加载时显示骨架；加载失败显示错误态；路线库为空显示空态（保留今日卡、手记与成就，但隐藏主 CTA 与发现区）。
- `home_discover_sections.dart`：各分区仅在数据非空时渲染；全部策展数据都匹配不到路线时回落到空态，避免出现空标题。

### 1.3 全部首页卡片与数据修复

- `home_route_cards.dart`：
  - 时令大卡去掉固定 `height: 214`，改为 `minHeight: 214` + 底部对齐内容列；标题不再 `maxLines: 2 + ellipsis`，200% 下卡片随标题增高（B5 遗留风险关闭）。
  - 编辑精选 / 心境 / 世界路线卡标题上限放宽到 3 行，减少 200% 下路线名截断；卡片内边距改走 `AppSpacing`。
  - 世界路线卡元信息改用 `l10n.homeWorldMeta(season, km)`，不再硬编码 `km` 拼接。
- `home_catalog_data.dart`：`homeMoods` 与 `homeWorldShelfIds` 的 `camino-sarria` 改为真实目录中的 `camino-frances`（B5 遗留数据问题关闭），「朝圣长线」与「世界路线」不再静默丢卡。
- `home_achievements_row.dart`：距离单位改走 `l10n.homeDistanceUnit`。
- `home_snapshot_card.dart`：未结算路线标题不再 2 行截断；主按钮「恢复计时」高 44 → 48dp。
- 间距统一：`home_brand_bar` / `home_achievements_row` / `home_journey_entry` / `home_snapshot_entry` / `home_today_bar` / `home_strips` / `home_route_cards` / `home_quote_achieve` / `home_card_parts` 改用 `AppSpacing`（页面边距统一 `space.page = 16`，卡片内边距 8/12/16）。
- `home_today_bar.dart` 保持 `24/800` Allo tabular 数字、山径线与 ≥44dp 整卡热区；无新增大字/小字回归。

### 1.4 i18n（ARB）

新增 8 个键，zh / en / ja / zh_Hant 四语言同步，并重新生成 `app_zh_XA.arb` 与 `lib/l10n/generated/**`：

| Key | zh | 用途 |
|---|---|---|
| `homeContinueJourney` | 继续旅程 | 有进行中旅程时的主 CTA |
| `homeLoadErrorTitle` | 首页暂时没能加载 | 错误态标题 |
| `homeLoadErrorBody` | 路线或旅程数据读取失败，请稍后重试。 | 错误态说明 |
| `homeEmptyTitle` | 还没有可探索的路线 | 空态标题 |
| `homeEmptyBody` | 路线库暂时为空，稍后再试，或去探索页看看。 | 空态说明 |
| `homeExploreCta` | 去探索 | 空态行动按钮 |
| `homeWorldMeta` | `{season} · {km} km` | 世界路线卡元信息 |
| `homeDistanceUnit` | km | 成就距离单位 |

重试按钮复用既有 `commonRetry`，加载语义复用 `commonLoading`。

### 1.5 测试与证据

- 新增 `test/features/home/home_b7_test.dart`（7 项）：主 CTA 继续旅程 → 出发配置；无进行中旅程 → 探索；「全部」热区与跳转；加载骨架 → 内容；错误态重试恢复；空态 → 探索；错误态 200% 无溢出；同时断言首页无 `BackdropFilter`。
- 更新 `test/features/home/home_today_bar_test.dart`（首屏主 CTA 与新首屏布局断言）、`test/features/home/home_i18n_test.dart`（新 ARB 键）。
- 更新 `test/golden/pilot_screens_golden_test.dart` 图片预缓存（`camino-sarria` → `camino-frances`）并更新 `pilot_home_light.png` / `pilot_home_dark.png`。
- 新增 `test/manual/ui_ux_home_screenshots_test.dart`（manual tag，7 张）：`home_light` / `home_dark` / `home_en_200` / `home_ja_200` / `home_loading` / `home_error` / `home_empty`。

---

## 2. 前后对比

| 项目 | B5 试点 | B7 首页 |
|---|---|---|
| 首屏主行动 | 只有今日卡与旅程卡，无明确主 CTA | 旅程卡下方全宽主 CTA「继续旅程 / 开始一段旅程」；快照态由恢复卡主按钮承担 |
| 分区「全部」 | 纯文本 + chevron，不可点 | ≥44dp 可点击，跳转探索 Tab |
| 加载 / 错误 / 空 | 无专门状态（空数据直接渲染空列表） | 骨架 / 错误重试 / 空态去探索三套完整状态 |
| 时令大卡 200% | 固定 214dp，标题 2 行省略 | 内容自适应高度，标题完整换行 |
| 朝圣长线 / 世界路线 | `camino-sarria` 不存在，卡片被过滤 | `camino-frances`，卡片正常出现 |
| 单位文案 | 世界卡硬编码 `km`、成就硬编码 `km` | `homeWorldMeta` / `homeDistanceUnit` ARB |
| 卡片间距 | 部分 16 / 10 / 6 字面量 | 统一 `AppSpacing` 尺度 |
| 毛玻璃边界 | 首页无玻璃 | 保持无玻璃，新增测试断言 |

截图：`docs/review/assets/ui-ux-home-2027-01/home_{light,dark,en_200,ja_200,loading,error,empty}.png`；B5 对照仍保留在 `docs/review/assets/ui-ux-pilot-2027-01/`。

---

## 3. 客观验证记录

| 检查 | 命令 / 文件 | 结果 |
|---|---|---|
| 首页测试 | `flutter test --no-pub test/features/home` | 12/12 通过（含新增 B7 7 项） |
| 试点 4 语言 × 1.3× / 2.0× 溢出 | `flutter test --no-pub test/features/pilot_overflow_test.dart` | 8/8 通过 |
| 试点 UI 断言 | `flutter test --no-pub test/features/ui_ux_pilot_test.dart` | 4/4 通过 |
| 对比度矩阵 | `flutter test --no-pub test/theme/contrast_matrix_test.dart` | 通过（B4/B5 语义色矩阵回归） |
| Analyze | `flutter analyze --no-pub lib/features/home test/features/home test/manual/ui_ux_home_screenshots_test.dart test/golden/pilot_screens_golden_test.dart` | No issues found |
| Golden | `flutter test --no-pub --tags golden test/golden/pilot_screens_golden_test.dart --plain-name 'B5 首页 golden' --update-goldens` | 2/2 通过，首页 light/dark 基准按预期更新 |
| Manual 截图 | `flutter test --no-pub --tags manual test/manual/ui_ux_home_screenshots_test.dart --update-goldens` | 7/7 通过，生成 7 张截图 |
| 分层 | `dart tool/check_layers.dart` | 通过：`domain 零 Flutter 依赖、feature 无交叉 import、Material ratchet 无新增` |
| 文档链接 | `node tools/check_docs_links.mjs` | 通过：扫描 159 个文件 / 527 个相对链接 / 0 断链（放行 14 个历史链接） |

### 3.1 触控与可访问性

- 首页主 CTA：`AppButton` primary 高 52dp（≥48dp），语义标签为按钮文案。
- 分区「全部」：`AppPressable` 最小 44×44dp，语义标签 `全部 · 分区名`。
- 首页图标按钮（结伴 / 设置）：共享 `AppIconButton` 44×44dp。
- 错误 / 空态行动按钮：`AppButton` 48dp；错误态使用 `Semantics(liveRegion: true)`；加载骨架使用 `Semantics(label: commonLoading, liveRegion: true)`。
- 无 `<11px` 文本（`ui_ux_pilot_test` 首页断言通过）；无 `tokens.inkMuted`；无硬编码 `Color(0x...)`；无 `BackdropFilter` / `GlassSurface`。
- 200%：`pilot_overflow_test` 4 语言 × 1.3× / 2.0× 通过；`home_b7_test` 错误态 2.0× 通过；`home_en_200` / `home_ja_200` 截图确认时令标题完整换行、主 CTA 单行可读。

---

## 4. B0 问题闭环（首页范围）

| B0 ID | 级别 | 首页范围状态 | 证据 |
|---|---|---|---|
| A1 主按钮不可见 | P0 | 已关闭（继承 B4；首页主 CTA / 恢复 / 错误 / 空态均走 `AppButton`） | `app_button_test`、首页 golden、B7 截图 |
| A2 muted 对比度 | P0 | 已关闭（首页全部 `tokens.textMuted` / 语义文本 token） | `contrast_matrix_test`、`ui_ux_pilot_test` |
| I1 触控 <44dp | P0 | 已关闭（首页新增 CTA 52、全部入口 ≥44、恢复 48、空/错行动 48；其余继承共享组件） | `home_b7_test`、`ui_ux_pilot_test` |
| T1 小字号泛滥 | P1 | 已关闭（首页无 <11px） | `ui_ux_pilot_test` |
| T2 语义字阶 | P1 | 首页全部走 `AppTextStyles` 语义 / 兼容工厂；无裸 `fontSize` | 代码扫描 |
| V3 硬编码色值 | P1 | 已关闭（首页 0 处 `Color(0x...)`） | 代码扫描 |
| M2 减弱动效 | P1 | 首页手记轮换在减弱动效下暂停；今日卡进度 / ViewSwap 走 `MotionTokens` | 代码 / 既有测试 |
| Q1 Golden 覆盖 | P1 | 首页 light/dark golden 已更新；B7 另生成 7 张状态 / 200% 截图 | `pilot_home_*`、`docs/review/assets/ui-ux-home-2027-01/` |
| L2 4 语言与缩放 | P1 | 首页 4 语言 × 1.3× / 2.0× 溢出通过；新增 8 个 ARB 键四语言对齐 | `pilot_overflow_test`、`home_i18n_test` |
| V5 间距尺度 | P2 | 首页页面边距与主要卡片间距统一到 `AppSpacing`；剩余 3/4 等微调值（chip 垂直 4、照片卡内边距 4）均走 token | 代码扫描 |
| B5 遗留：`camino-sarria` | — | 已关闭（改 `camino-frances`） | `home_catalog_data.dart` |
| B5 遗留：200% 时令标题省略 | — | 已关闭（自适应高度 + 完整换行） | `home_en_200.png` |

> 首页手记每 3.6s 轮换的 `Timer.periodic` 属于内容节奏而非视觉转场，本轮未改 `core/theme/motion_tokens.dart`（避免与并行 B6 共享文件冲突）；B21 动效全量审计时可统一收敛。

---

## 5. 已知边界与后续

- **基于 B6 壳层，G2 仍待复核**：本批只改 `features/home/**`、首页 ARB / 测试 / golden / 截图，未改 `app_shell.dart`、`bottom_nav.dart`、`overlay_stage.dart` 等 B6 壳层文件；B7 分支已叠在 `capy/b6-flutter-shell` 之上，B6 合并后可直接合入 B7。
- **真机性能与读屏**：首页无玻璃、无重动画，本轮未做真机帧时间 / TalkBack / VoiceOver 走查，按计划留给 B20–B23。
- **数据加载失败**：错误态目前由 `catalogProvider` / `treksProvider` 的 `AsyncValue` 驱动；如果未来首页接入更多异步区块，需沿用同一状态壳。
- **B7 manual 截图**写入新目录 `docs/review/assets/ui-ux-home-2027-01/`，不覆盖 B5 的 `ui-ux-pilot-2027-01/` 证据。

---

## 6. B7 人工走查清单（供 G2 / 验收使用）

- [ ] 首页首屏：有进行中旅程时看到唯一主按钮「继续旅程」，点击进入出发配置；无进行中旅程时为「开始一段旅程」，点击进入探索。
- [ ] 存在未结算快照时：恢复卡「恢复计时」为唯一主按钮，首页主 CTA 隐藏。
- [ ] 分区标题右侧「全部」可点击并进入探索；触控热区 ≥44dp。
- [ ] 时令策展 / 编辑精选 / 按心境 / 世界路线四区在 4 语言下无空标题、无缺卡；「朝圣长线」与「世界路线」包含卡米诺法兰西。
- [ ] 加载骨架、错误重试、空态去探索三态在 light/dark 与 200% 下布局正常。
- [ ] 首页 light/dark 与 `home_en_200` / `home_ja_200` 截图与 `design-demo/ui-ux-direction-demo.html` 首页风格一致。
- [ ] 首页无毛玻璃卡片；毛玻璃只出现在全局底栏 / 浮层。
