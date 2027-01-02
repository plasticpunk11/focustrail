# FocusTrail UI/UX B9 · 探索 a 改造记录（2027-01）

> 批次：P2 · B9 探索 `explore` a（搜索面板 / 路线列表与详情 / 地图覆盖层、标签与空状态）  
> 日期：2027-01-02  
> 依据：[UI/UX 改版执行计划](../ui-ux-redesign-execution-plan.md)、[design.md](../design.md) v1.4、[B0 基线报告](ui-ux-baseline-2027-01.md)、[B5 试点对拍记录](ui-ux-pilot-2027-01.md)、[B7 首页记录](ui-ux-home-2027-01.md)、[B8 专注会话记录](ui-ux-focus-2027-01.md)、[HTML 样张 v5](../../design-demo/ui-ux-direction-demo.html)  
> 范围：`focustrail_flutter/lib/features/explore/**`（搜索胶囊 / 搜索面板 / 筛选抽屉 / 漫游地点分区与抽屉 / 路线气泡 / 路线详情）、探索页内地图覆盖层与标签、2D/3D Pin 卡、共享地图标签与离线 chip、`AppShell` 搜索返回关闭、4 语言 ARB 与生成物；不改 `web/`、`server/`、主题 token 与既有 3D 地球视觉规范；地图周边控件、加载/错误/降级留 B10  
> 截图证据：`docs/review/assets/ui-ux-explore-2027-01/`（12 张）  
> Golden 更新：`explore_view_{en,ja}.png`（搜索胶囊 48dp + 筛选入口 + 地图离线 chip 语义字阶）、`explore_globe_shell_flat.png` 与 `pilot_focus_{light,dark}.png`（仅地图离线 chip 由旧 `sans` 切到 `caption` 语义字阶）

---

## 0. 结论摘要

**B9 探索 a 完成，自动化验证通过。**

- 搜索与筛选入口统一 44/48dp 触控热区：搜索胶囊高 48、筛选按钮 44、搜索行/清空/取消 44、区域预设横向滚动 + 44dp `AppPressable`、筛选抽屉全部 chip 44dp；筛选入口恢复为结果计数行右侧的紧凑按钮，不再占满整行。
- 搜索面板改为固定搜索行 + 可滚动 `CustomScrollView`（含底部安全区与底部留白）；结果行 72dp 高、48px 白框摄影缩略图、语义字阶与合并读屏标签；空态升级为图标 + 标题 + 说明 + 48dp「清除搜索与筛选」；`AppShell` 支持 Esc / Android 返回先收起搜索而不退出 Tab。
- 漫游地点分区移除硬编码琥珀色与发光阴影，卡片内容自适应高度、支持 200% 滚动；地点抽屉全部迁语义 token/字阶与 44/48dp 热区。
- 路线详情全量迁语义 token/字阶，移除指标 `FittedBox` 缩小，200% 下标题/指标/进度/成就卡/锁定提示/底部 CTA 可换行；路线不可用改为图标 + 标题 + 说明空态；滚动定位改用 `MotionTokens`。
- 地图浮层可读性：`RouteBubble` 语义字阶 + `AppPressable` + 本地化距离并支持多行；`ExploreBubbleOverlay` 按实际气泡高度避让；`MapPinCard` 去掉 1.3× 文本钳制，200% 改上下排布并按字号放宽卡宽，2D/3D 贴边钳制复用动态半宽；地图标签 / 漫游标签 / 聚合 / 队友名 / 离线 chip 统一 ≥11px 与语义字阶。
- 自动化：`explore_b9_test` 5/5、`explore_b9_overflow_test` 8/8（4 语言 × 1.3×/2.0×）、探索 + 地图 + 壳层 + 导航回归 64/64、`flutter test --tags golden` 全量通过（5 张 golden 按预期更新）、manual 7 用例生成 12 张截图、analyze 0 issue、`check_layers` / `check_docs_links` / `run_gates --smoke` 通过。
- 未包含：地图周边控件 / 加载与错误降级（B10）、真机帧时间与 TalkBack / VoiceOver 实机走查（B20–B23）。

---

## 1. 改动清单

### 1.1 搜索胶囊与搜索面板

- `explore_search_capsule.dart`：高度 48dp；搜索区与筛选区热区 ≥44dp；`AppPressable` 键盘/焦点/按压反馈；语义 token + `AppShadows.md`；正文 14px 语义字阶；筛选角标保留。
- `explore_search_panel.dart`：
  - 顶部搜索行固定，下方结果/区域/漫游分区进入 `CustomScrollView`，底部含安全区与 48dp 留白；
  - 清空、取消、筛选、区域预设均 ≥44dp；区域预设改横向滚动 + `AppPressable`，选中态 `actionPrimary` / `actionPrimaryInk`；
  - 结果计数 `liveRegion`；筛选入口为行内紧凑 `AppPressable`，`Wrap` 下 200% 自动换行；
  - 结果行最小高 72dp、48px 白框摄影缩略图、语义字阶、合并读屏标签 `exploreRouteRowSemantics`，距离走 `mapPinDistance`；
  - 空态改图标 + 标题 + 说明 + 48dp「清除搜索与筛选」按钮（新增 `exploreEmptyTitle` / `exploreEmptyAction` 四语言键）。
- `explore_filter_sheet.dart`：标题 `title`、重置按钮 44dp、chip 全部 44dp `AppPressable` + 选中语义、chip 组与图例均改 `Wrap`；图例项文本 `Flexible` 换行（修复 en 200% 溢出）；语义 token。
- `app_shell.dart`：探索搜索展开时 `PopScope.canPop` 为 false，Esc / Android 返回先 `closeSearch()`，不退出 Tab。

### 1.2 漫游地点分区与地点抽屉

- `roam_places_section.dart`：移除硬编码琥珀色、发光阴影与旧 token，改用 `statusWarning` 与语义色；卡片高度随内容增长，支持 200%；横向 `SingleChildScrollView`；字阶 ≥11px、`AppPressable` 44dp 热区。
- `roam_place_sheet.dart`：全量语义 token / 语义字阶；关闭 44dp、开始漫游 48dp；200% 下可滚动；计时/目标里程/标签 chip 行换行与安全区适配。

### 1.3 地图覆盖层、Pin 卡与标签

- `route_bubble.dart`：语义字阶、`AppPressable`、本地化距离、多行标题/副标题；气泡高度随字号增长。
- `explore_bubble_overlay.dart`：改 `CustomSingleChildLayout`，`resolveExploreBubbleLayout` 接收实际 `bubbleWidth` / `bubbleHeight` / `tailAbove`，按真实气泡尺寸避让屏幕边界与底部栏。
- `map_pin_card.dart`：移除 1.3× 文本缩放钳制；短名 11px + meta 11px 语义字阶；>1.3× 时短名与 meta 上下排布、卡宽按 `maxCardWidthFor` 放宽；Pin 卡绘制色走 `StorybookMapPalette` 新增 `pinFallbackTop/Mid/Bottom`（地图绘制域名例外）。
- `explore_map_shell_widgets.dart`：3D Pin 层去掉 1.3× 钳制，贴边钳制改用 `MapPinCard.maxCardWidthFor` 动态半宽。
- `trail_map_overlays.dart` / `trail_map_markers.dart`：地图标签、区域胶囊、聚合数、漫游标签、队友名、归因徽标与离线 chip 统一 ≥11px 与 `label` / `caption` / `numeric` 语义字阶；移除旧 `sans/mono` 工厂。
- `style_registry.dart`：`StorybookMapPalette` 增加 Pin 兜底渐变色。

### 1.4 路线详情

- `route_detail_{back_button,collapsed_bar,cover,title,metrics,map_card,profile_strip,progress_cards,milestones,disclaimer,unavailable,bottom_cta,scroll_content}.dart`：
  - 全量迁语义 token 与语义字阶；返回按钮 44dp、主 CTA 48dp；
  - 移除指标 `FittedBox` 缩小；指标标签用 NBSP 保持数值与 `m` 不拆行；标题不截断、指标可换行；
  - 进度/成就卡、锁定提示、免责声明在 200% 下换行/上下排；滚动内容底部留白随缩放增加；
  - 不可用态改图标 + 标题 + 说明（新增 `exploreRouteNotFoundTitle` 四语言键）；地图卡与海拔剖条 token/字阶统一；
  - 滚动定位与动效改 `MotionTokens`。
- `route_detail_sheet.dart`：根布局与滚动/底部安全区适配 200%。

### 1.5 测试与证据

- 新增 `test/features/explore/explore_b9_test.dart`（5 项）：搜索胶囊/面板 44dp 与空态重置、筛选抽屉与返回关闭、漫游地点卡/抽屉热区与无小字、路线详情 200%/热区、地图气泡与 Pin 卡 200% 断言。
- 新增 `test/features/explore/explore_b9_overflow_test.dart`（8 项）：zh / en / ja / zh_Hant × 1.3× / 2.0× 覆盖探索页、搜索面板与滚动、搜索空态、筛选抽屉、路线详情多屏、路线不可用空态、漫游地点抽屉。
- 新增 `test/manual/ui_ux_explore_screenshots_test.dart`（manual tag，7 用例 / 12 张）：`explore_{light,dark}`、`explore_search_{light,dark}`、`explore_detail_{light,dark}`、`explore_filter_light`、`explore_empty_light`、`explore_roam_light`、`explore_bubble_light`、`explore_search_en_200`、`explore_detail_ja_200`。
- 更新 `test/shared/map/map_pin_card_test.dart`：新增 200% 上下排布/卡宽断言。
- ARB：4 语言新增 `exploreEmptyTitle`、`exploreEmptyAction`、`exploreRouteRowSemantics`（name/region/distance）、`exploreRouteNotFoundTitle`；`exploreGainAndMax` 单位前使用 NBSP；已执行 `dart run tool/i18n.dart pseudo && flutter gen-l10n`（1316 键）。
- 5 张 golden 按预期更新：`explore_view_{en,ja}.png`、`explore_globe_shell_flat.png`、`pilot_focus_{light,dark}.png`（搜索胶囊改版 + 地图离线 chip 语义字阶）。

---

## 2. 前后对比

| 项目 | B0 基线 / 之前 | B9 探索 a |
|---|---|---|
| 搜索胶囊 | 较低胶囊、筛选热区偏小、旧样式 | 高 48dp、搜索/筛选热区 ≥44、`AppPressable` 键盘/焦点、语义 token 与 `AppShadows.md` |
| 搜索面板关闭 / 清空 | 关闭 34×34；面板固定高度 | 清空/取消/筛选入口 ≥44；固定搜索行 + `CustomScrollView` 滚动 + 底部安全区 |
| 区域预设 | 顶部标签条样式 | 横向滚动 chip 44dp + 选中语义，收进搜索面板 |
| 结果计数 / 筛选入口 | 旧排版，筛选入口易占满整行 | 计数 `liveRegion`，筛选入口紧凑右对齐，200% 自动换行 |
| 结果列表 | 小缩略图、旧 token | 72dp 行高、48px 白框摄影、语义字阶与合并读屏标签、本地化距离 |
| 搜索空态 | 纯文字 + 旧按钮 | 图标 + 标题 + 说明 + 48dp「清除搜索与筛选」 |
| 搜索返回 | 返回键直接退出 Tab / 页面 | 搜索展开时 Esc / Android 返回先收起搜索 |
| 筛选抽屉 | 旧 chip / 图例行、en 200% 溢出 | 44dp `AppPressable` chip、`Wrap` 图例（`Flexible` 换行）、选中语义、语义 token |
| 漫游地点卡 / 抽屉 | 硬编码琥珀色与发光、9.5–11px 小字 | `statusWarning` 语义色、≥11px、卡片自适应高度可滚动、44/48dp 热区 |
| 路线气泡 / 浮层避让 | 固定宽度估算、距离未本地化 | 语义字阶、本地化距离、多行、按实际气泡高度避让 |
| MapPinCard / 3D Pin | 1.3× 缩放钳制、9–10px | 去钳制、11px、200% 上下排布、动态卡宽与贴边半宽 |
| 地图标签 / 离线 chip | 9–10.5px、旧 `sans/mono` | ≥11px 语义字阶、聚合/队友/标签/归因一致 |
| 路线详情 | 指标 `FittedBox` 缩小、部分固定高度、200% 溢出 | 全量语义 token/字阶、200% 可换行/滚动、不可用空态、44/48dp 热区 |

截图：`docs/review/assets/ui-ux-explore-2027-01/`（12 张）；B0 对照见 `docs/review/assets/ui-ux-baseline-2027-01/`。

---

## 3. 客观验证记录

| 检查 | 命令 / 文件 | 结果 |
|---|---|---|
| B9 专项测试 | `flutter test --no-pub test/features/explore/explore_b9_test.dart` | 5/5 通过 |
| B9 4 语言 × 1.3× / 2.0× 溢出 | `flutter test --no-pub test/features/explore/explore_b9_overflow_test.dart` | 8/8 通过 |
| 探索 / 地图 / 壳层回归 | `flutter test --no-pub test/features/explore/explore_b9_test.dart test/features/explore/explore_b9_overflow_test.dart test/features/explore/explore_flow_test.dart test/features/explore/explore_roam_flow_test.dart test/features/explore/roam_place_sheet_test.dart test/features/explore/explore_bubble_layout_test.dart test/shared/map/map_pin_card_test.dart test/shared/map/map_pin_layout_test.dart test/shared/map/map_label_localization_test.dart test/features/i18n_overflow_test.dart test/features/navigation_test.dart test/features/ui_ux_shell_test.dart` | 64/64 通过 |
| Golden 全量 | `flutter test --no-pub --tags golden` | 27/27 通过（5 张按预期更新） |
| Manual 截图 | `flutter test --no-pub --tags manual test/manual/ui_ux_explore_screenshots_test.dart --update-goldens` | 7/7 用例通过，生成 12 张截图 |
| Analyze | `flutter analyze --no-pub lib/features/explore lib/shared/map/map_pin_card.dart lib/shared/map/style_registry.dart lib/shared/map/trail_map_markers.dart lib/shared/map/trail_map_overlays.dart lib/features/explore/globe/explore_map_shell_widgets.dart lib/app/app_shell.dart test/features/explore/explore_b9_test.dart test/features/explore/explore_b9_overflow_test.dart test/manual/ui_ux_explore_screenshots_test.dart test/shared/map/map_pin_card_test.dart` | No issues found |
| 分层 | `dart run tool/check_layers.dart` | 通过：domain 零 Flutter 依赖、feature 无交叉 import、Material ratchet 无新增 |
| 文档链接 | `node tools/check_docs_links.mjs` | 通过：161 个文件 / 554 个相对链接 / 0 断链（历史链接放行 14 个） |
| 日常门禁 | `node tool/run_gates.mjs --smoke` | 通过：format-check / check-layers / fn-scan / i18n / lint / 25 项冒烟测试 |

### 3.1 触控与可访问性

- 搜索：胶囊 48dp 高、搜索/筛选热区 44dp；清空/取消/筛选入口/区域预设 ≥44dp；空态重置按钮 48dp。
- 筛选：重置 44dp、chip 全部 44dp、`AppPressable` 支持键盘 Enter/Space 与焦点；选中态语义。
- 漫游：地点卡 `AppPressable` 44dp+；抽屉关闭 44dp、开始漫游 48dp；200% 可滚动。
- 详情：返回 44dp、底部 CTA 48dp；里程碑/地图卡/进度卡语义与读屏；不可用空态有标题与说明。
- 地图：气泡 `AppPressable`；Pin 卡 `button`/`selected` 语义与合并标签；地图标签 ≥11px，200% 可读不破版。
- 搜索面板结果计数 `liveRegion`；搜索展开时返回键收起搜索；路线行合并读屏标签（名称/区域/距离）。

### 3.2 200% 与 4 语言

- `explore_b9_overflow_test.dart` 覆盖 zh / en / ja / zh_Hant × 1.3× / 2.0×，包含搜索面板滚动、搜索空态、筛选抽屉、路线详情 4 屏滚动、不可用空态与漫游抽屉。
- 修复 en 200% 筛选图例 `Row` 溢出（39px / 63px）；修复指标单位 `m` 孤立换行（ARB NBSP）。
- 截图 `explore_search_en_200.png`、`explore_detail_ja_200.png` 确认搜索面板/详情在 200% 下可读、可滚动、无溢出。

---

## 4. B0 问题闭环（探索范围）

| B0 ID | 级别 | 探索范围状态 | 证据 |
|---|---|---|---|
| A1 主按钮不可见 | P0 | 已关闭（继承 B4；搜索空态/详情 CTA/筛选用 `AppButton`） | `app_button_test`、B9 截图 |
| A2 muted 对比度 | P0 | 已关闭（探索 UI 全部语义 token） | `contrast_matrix_test`、B9 测试源码扫描 |
| I1 触控 <44dp | P0 | 已关闭（搜索关闭/清空/筛选/胶囊/漫游/详情热区 ≥44/48） | `explore_b9_test`、`explore_b9_overflow_test` |
| T1 小字号泛滥 | P1 | 已关闭（探索页 28 处 ≤11.5px 清零；地图标签 ≥11px） | 源码扫描、B9 截图 |
| T2 语义字阶 | P1 | 已关闭（搜索/筛选/漫游/详情/气泡/Pin/地图标签全量语义字阶） | 代码、B9 测试 |
| V3 硬编码色值 | P1 | 已关闭（漫游琥珀/发光移语义 token；Pin 兜底色归地图绘制域） | `explore_b9_test`、代码 |
| A3 地图浮层 1.3× 钳制 | P1 | 已关闭（Pin 卡与 3D Pin 去钳制，200% 上下排布；地图周边控件留 B10） | `map_pin_card_test`、`explore_b9_test` |
| A4 语义覆盖 | P2 | 已关闭（区域预设选中、筛选 chip 选中、结果计数 liveRegion、路线行合并标签、气泡/卡片语义） | `explore_b9_test` |
| M1 动效常量 | P1 | 部分关闭（搜索面板/详情滚动定位等改 `MotionTokens`；`explore_map_shell` 状态机与地图控件留 B10） | 代码 |
| M2 减弱动效 | P1 | 部分关闭（搜索入口已有；气泡/Pin 静态、详情入场沿用既有 `MotionTokens`；地图控件留 B10） | 代码 |
| Q1 Golden 覆盖 | P1 | 已关闭（locale en/ja 探索、globe flat、pilot focus 5 张更新并全量复验；manual 12 张） | `flutter test --tags golden`、`docs/review/assets/ui-ux-explore-2027-01/` |
| L2 4 语言与缩放 | P1 | 已关闭（4 语言 × 1.3×/2.0× 溢出 8/8；en/ja 200% 截图） | `explore_b9_overflow_test` |

---

## 5. 已知边界与后续

- **B10 范围**：地图周边控件（缩放/复位/地球切换/归因）、加载/错误/降级状态、`explore_map_shell.dart` 状态机与 3D 地球视觉规范未改。
- **路线详情单位**：海拔/爬升仍用 `m` 字面量（已在 `exploreGainAndMax` 用 NBSP 防孤立换行），完整单位本地化可留 B18/B22。
- **真机与读屏**：未做真机帧时间 / TalkBack / VoiceOver 走查；地图标签真实底图观感需在 Web/真机走查（golden 为离线示意）。
- **共享 Golden 影响**：地图离线 chip 由旧 `sans` 切到 `caption` 语义字阶，导致 `explore_globe_shell_flat.png` 与 `pilot_focus_{light,dark}.png` 同步更新；属于同一地图标签字阶迁移，非 B8 专注逻辑变化。
- **搜索面板占位符**：200% 英文占位符单行截断，仍可清晰识别搜索用途；如需完整展示可在 B18 做多行提示。
- **共享文件**：本批修改 `lib/shared/map/{map_pin_card,style_registry,trail_map_markers,trail_map_overlays}.dart`、`lib/app/app_shell.dart` 与 `lib/l10n/arb/*`；`web/`、`server/`、主题 token 未动。

---

## 6. B9 人工走查清单（供验收使用）

- [ ] 探索首屏：搜索胶囊高 48、搜索/筛选热区舒适；浅色/深色下语义 token 对比度正常（`explore_{light,dark}.png`）。
- [ ] 搜索面板：输入/清空/取消/筛选入口 ≥44dp；区域预设横滑；结果计数朗读；结果行 72dp + 48px 白框缩略图（`explore_search_{light,dark}.png`）。
- [ ] 搜索空态：图标 + 标题 + 说明 +「清除搜索与筛选」按钮可用（`explore_empty_light.png`）。
- [ ] 筛选抽屉：chip 44dp、重置 44dp、图例在 en 200% 不溢出（`explore_filter_light.png`）。
- [ ] 搜索展开时按 Esc / Android 返回先收起搜索，不退出探索 Tab。
- [ ] 漫游地点卡：无硬编码琥珀/发光，内容自适应高度；地点抽屉 44/48dp 热区，200% 可滚动（`explore_roam_light.png`）。
- [ ] 路线气泡：多行标题/副标题、本地化距离、按真实高度避让底栏与边缘（`explore_bubble_light.png`）。
- [ ] 路线详情：返回 44dp、主 CTA 48dp、指标不缩小、200% 可滚动换行；不可用路线显示图标 + 标题 + 说明（`explore_detail_{light,dark}.png`、`explore_detail_ja_200.png`）。
- [ ] 地图标签 / Pin：200% 下 Pin 卡上下排布、贴边不被裁切；地图标签 ≥11px 可读。
