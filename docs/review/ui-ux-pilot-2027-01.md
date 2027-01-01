# FocusTrail UI/UX 试点对拍记录（B5 · 2027-01）

> 批次：P2 · B5 试点屏对拍（首页 / 专注会话 / 设置）  
> 日期：2027-01-01  
> 依据：[UI/UX 改版执行计划](../ui-ux-redesign-execution-plan.md)、[design.md](../design.md) v1.2、[B0 基线报告](ui-ux-baseline-2027-01.md)、[HTML 样张 v5](../../design-demo/ui-ux-direction-demo.html)  
> 范围：`focustrail_flutter/` 的 3 个试点屏（首页 / 专注会话 / 设置）；不改 `web/`、`server/`，不替换原生 `TrailMap` 引擎，不动 `BottomNav`（B6）  
> 截图证据：`docs/review/assets/ui-ux-pilot-2027-01/`（11 张）  
> 新 golden：`focustrail_flutter/test/golden/goldens/pilot_{home,settings,focus}_{light,dark}.png`（6 张）  
> 人工 G2 签收：待用户按 §7 清单逐项走查确认

---

## 0. 结论摘要

**B5 已完成试点三屏改造并通过自动化验证，G2 人工走查待用户签收。**

- 首页：今日卡（`24/800` 数字 + 山径进度线）、当前旅程卡、时令策展大卡（5dp 暖白画框 + 季节短标签 + 媒体保护遮罩）、编辑精选双列卡（3dp 暖白画框）与首页其他卡片按 `docs/design.md` 对拍；无 <11px 文本。
- 专注会话：顶部路线胶囊（`glass.regular`）+ 底部控制坞（`glass.thick`）共 2 层玻璃；计时卡 `64/800` Allo tabular（200% 上限 104px）；暂停遮罩去饱和 + 暂停卡；混音底部 Sheet；漫游/暂停/恢复/结束路径保持原有断言与文案约束。
- 设置：返回钮 + 28/700 标题 + 本地优先徽章；账号卡；共享 `AppSegmentedControl` / `AppSwitch` 回归；步进按钮 44×44；主题预览卡 2px 选中边框 + 44dp swatch；200% 下 header / 行 trailing 自动堆叠。
- 自动化：4 语言 × 1.3× / 2.0× 溢出巡检（首页、设置、专注、混音 Sheet）通过；6 张 pilot golden 生成并复验；11 张前后/状态截图生成；对比度矩阵、触控尺寸、玻璃层数、减弱动效均有测试断言。
- 未覆盖：真机/低端机帧时间与 TalkBack/VoiceOver 实机走查不在 B5，按计划留给 B20–B23；G2 由用户人工签收。

---

## 1. 试点范围与改动文件

### 1.1 设计 token / 文案

- `lib/core/theme/semantic_tokens.dart`：新增 `AppSemanticTokens.photoFrame`（`photo.frame`：light `#FFFFFF` / dark `#F5F5F3`）与 `photoScrim`（`photo.scrim`：`#000000` 基色，首页时令卡 44/66/84% 渐变）。
- `lib/core/theme/motion_tokens.dart`：新增 `MotionTokens.linear`（减弱动效线性淡入，替代裸 `Curves.linear`）。
- ARB 4 语言（`zh` / `en` / `ja` / `zh_Hant`）+ 伪语言重新生成：精简首页/设置/专注长文案，`homeViewSchedule` / `homeAllMore` 去掉箭头后缀，新增季节短标签 `homeSeason1Season..homeSeason4Season`，`focusSessionProgressStats` 收敛为 `{walked}` / `{remaining}` 两个占位符；已执行 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`。
- `lib/shared/map/trail_map_overlays.dart`：地图离线提示 `_Chip` 文本 10px → 11px（消除试点专注页唯一 <11px 文本）。

### 1.2 三屏组件

- 首页：`lib/features/home/ui/home_view.dart` 与 `ui/widgets/{home_card_parts,home_today_bar,home_strips,home_catalog_data,home_route_cards,home_section_rail,home_discover_sections,home_quote_achieve,home_snapshot_card,home_brand_bar,home_achievements_row,home_snapshot_entry,home_journey_entry}.dart`。
- 设置：`lib/features/settings/ui/settings_view.dart` 与 `ui/widgets/{settings_controls,settings_section_card,settings_rows,settings_header,settings_profile_card,settings_focus_section,settings_schedule_section,settings_appearance_section,settings_data_section,settings_danger_section,settings_footer}.dart`。
- 专注会话：`lib/features/focus_session/ui/widgets/{focus_session_top_strip,focus_session_sheet,focus_session_hud,focus_session_scene,focus_session_mixer,focus_session_overlays,focus_session_banners,focus_session_dialogs,focus_session_party}.dart`。
- 共享组件回归：设置页删除自建 `SettingsSegmented` / `SettingsSegmentedItem` / `SettingsSwitch`，统一使用 `AppSegmentedControl` / `AppSwitch`；步进按钮改 44×44 `AppIconButton`；主题卡改 `AppPressable`。

### 1.3 测试与证据

- 新增：`test/features/ui_ux_pilot_test.dart`、`test/features/pilot_overflow_test.dart`、`test/golden/pilot_screens_golden_test.dart`、`test/manual/ui_ux_pilot_screenshots_test.dart`。
- 更新：`test/features/home/home_today_bar_test.dart`（新今日卡）、`test/features/home/home_i18n_test.dart`（新 ARB key）、`test/theme/contrast_matrix_test.dart`（锁定 `photo.frame` / `photo.scrim`）。
- 截图：`docs/review/assets/ui-ux-pilot-2027-01/`（11 张）。
- 受影响既有 golden（已更新并记录原因）：`explore_globe_shell_flat.png`、`explore_view_en.png`、`explore_view_ja.png`——地图离线提示 chip 由 10px 提到 11px（消除 <11px UI 文本），仅 chip 区域像素变化；其余既有 golden 未改。

---

## 2. 前后对比

基线截图位于 `docs/review/assets/ui-ux-baseline-2027-01/`，B5 截图位于 `docs/review/assets/ui-ux-pilot-2027-01/`，均为 390×844（首页/设置为 390×1000）Windows golden 基准，zh 语言（额外含 en/ja/zh_Hant 200% 各 1 张）。

| 屏幕 | 基线（B0） | B5 试点 | 主要变化 |
|---|---|---|---|
| 首页 light | `ui-ux-baseline-2027-01/home_light.png` | `ui-ux-pilot-2027-01/home_light.png` | 今日卡改为 24/800 数字 + 山径线；旅程卡 3dp 白框缩略图；时令大卡 5dp 暖白画框 + 季节短标签 + 深色渐变保护；编辑精选双列白框摄影；全部文本 ≥11px |
| 首页 dark | `home_dark.png` | `home_dark.png` | 暗色画布/表面/语义文字 token；白框保持暖白 `#F5F5F3`（1A）；照片不反相；无浅色硬编码卡片 |
| 设置 light | `settings_light.png` | `settings_light.png` | 返回圆钮 + 28/700 标题 + 本地优先徽章；账号卡；分组卡；共享分段/开关；步进 44×44；主题预览卡 2px 选中边框 |
| 设置 dark | `settings_dark.png` | `settings_dark.png` | 暗色表面与边框 token；开关/分段/选中态按语义色；主题预览深色卡可见 |
| 专注会话 light | `focus_session_light.png` | `focus_light.png` | 顶部路线胶囊 `glass.regular`；计时卡实心 `surface.default` 64/800 tabular；底部控制坞 `glass.thick`；暂停遮罩 + 暂停卡；混音 Sheet |
| 专注会话 dark | `focus_session_dark.png` | `focus_dark.png` | 顶部/底部玻璃使用 dark token；计时卡 dark surface；按钮前景 `text.onCta` / `text.onDestructive` 对比达标 |
| 专注暂停 / 混音 | — | `focus_paused.png`、`focus_mixer.png` | 暂停时地图去饱和、计时卡淡出、暂停卡出现；混音 Sheet 9 行 ≥44dp 热区 |
| 200% 抽查 | — | `home_en_200.png`、`settings_ja_200.png`、`focus_zh_Hant_200.png` | 4 语言 × 2.0× 无 RenderFlex 溢出；设置 header / 行 trailing 堆叠；专注计时 104px 上限；旅程卡标题完整换行 |

### 2.1 对拍要点

- **字体**：UI 拉丁与数字/计时使用 Allo；计时 `64/800` + `tabularFigures`，今日专注数字 `24/800`；标题/正文/辅助/徽标全部走 `AppTextStyles` 语义入口。
- **白框摄影**：首页时令大卡 5dp 画框、路线与精选卡 3dp 画框 + 1dp hairline + 柔和阴影；全幅专注背景与地图不加框；暗色保持暖白。
- **毛玻璃**：专注页同屏恰好 2 个 `GlassSurface`（顶部 regular、底部 thick），每个玻璃区域 1 个 `BackdropFilter`；计时卡/暂停卡/混音 Sheet 为实心表面，不叠玻璃。
- **动效**：试点交互走 `MotionTokens`；减弱动效下暂停卡/计时卡退化为 120ms 淡入（`MotionTokens.reducedFade`），测试断言通过。
- **文案**：4 语言精简，删除英文眉标与冗余解释；`homeViewSchedule` / `homeAllMore` 不再带 ` ›`；季节短标签 4 语言对齐。

---

## 3. 客观验证记录

### 3.1 自动化测试

| 检查 | 命令 / 文件 | 结果 |
|---|---|---|
| 试点 UI 断言 | `test/features/ui_ux_pilot_test.dart` | 4/4 通过：首页无 <11px / 今日卡 24/800 / 白框在位；设置共享分段开关 / 步进 44 / 无小字；专注 2 层玻璃 / 64/800 / 暂停与混音；减弱动效 120ms |
| 4 语言 × 1.3× / 2.0× 溢出 | `test/features/pilot_overflow_test.dart` | 8/8 通过：zh / en / ja / zh_Hant × 1.3 / 2.0，覆盖首页、设置（含滚动）、专注、混音 Sheet |
| 首页既有测试 | `home_today_bar_test.dart`、`home_i18n_test.dart`、`home_quote_rotation_test.dart` | 通过（按新 UI / 新 ARB key 更新断言） |
| 设置既有测试 | `test/features/settings/settings_test.dart` | 通过 |
| 漫游会话 | `test/features/focus_session/roam_session_controller_test.dart` | 通过（暂停/恢复、文案禁用词、快照恢复） |
| 对比度矩阵 | `test/theme/contrast_matrix_test.dart` | 通过；新增锁定 `photo.frame` / `photo.scrim` |
| 分层 | `dart run tool/check_layers.dart` | 见 §3.4 最终门禁记录 |
| Golden | `test/golden/pilot_screens_golden_test.dart` | 6/6 通过（light/dark × 首页/设置/专注）；全量 golden 回归中仅 3 张探索页因 chip 11px 更新，复验通过 |
| 截图脚本 | `test/manual/ui_ux_pilot_screenshots_test.dart` | 9/9 通过，生成 11 张证据图 |

### 3.2 对比度

- 沿用 B4 的 `AppSemanticTokens` 语义色与 §3.3.2 对比度矩阵（`contrast_matrix_test` 全矩阵通过）。
- 试点屏文字全部使用 `text.primary` / `text.secondary` / `text.muted` / `text.onMedia` / `text.onCta` / `text.onDestructive` / `status.*`，不使用 legacy `inkMuted` 作为启用文字。
- 照片上文字使用 `text.onMedia` + 首页时令卡 44/66/84% 黑色保护渐变（底部 ≥65%），地图离线提示 chip 使用 `text.muted` on `bgSurface` 85%。
- 主题预览 swatch 固定色属于已登记例外 E4（`docs/design.md` §4.6）；其余试点颜色走 token（含新增 `photo.scrim`）。

### 3.3 触控目标

| 控件 | 断言 / 实测 |
|---|---|
| 设置步进 `-` / `+` | 44×44（`ui_ux_pilot_test` 断言） |
| 设置分段控件 | 高度 ≥44（共享 `AppSegmentedControl`） |
| 设置开关 | 44×44 热区（共享 `AppSwitch` 52×32 轨道） |
| 设置主题卡 | 高度 ≥44（`AppPressable` + 44 swatch） |
| 专注结束按钮 | 高度 ≥48（`focus-end`） |
| 专注混音行 | 每行高度 ≥44（`FocusSessionMixRow` 9 行） |
| 专注暂停/继续/混音 | 顶栏与底部 dock 按钮 ≥44，`focus-toggle-pause` 唯一可用 |

### 3.4 字号、溢出与 200%

- 试点三屏 UI 文本无 <11px（`_expectNoTinyText` 覆盖首页、设置、专注、混音 Sheet）；地图离线 chip 10px → 11px。
- 4 语言 × 1.3× / 2.0× 溢出测试 8/8 通过；设置页 header 徽章与行 trailing 在 `textScale > 1.3` 时自动上下堆叠。
- 200% 截图抽查：`home_en_200.png`（旅程卡标题完整换行，说明/地区多行）、`settings_ja_200.png`（header / 步进 / 分段 / 开关堆叠）、`focus_zh_Hant_200.png`（计时 104px 上限、顶栏与 dock 换行、无溢出）。
- 说明：200% 下首页时令策展标题仍按 2 行省略号收束（编辑标题，非按钮/关键动作），已在 G2 清单中请人工确认可接受。

### 3.5 毛玻璃与性能

- 玻璃层数：专注页 2 个 `GlassSurface`（regular + thick），每个玻璃区域 1 个 `BackdropFilter`；测试断言 `FocusSessionTopStatusStrip` / `FocusSessionControlDock` 各 1 个；无玻璃叠玻璃。
- 回退：`GlassTokens` / `GlassSurface` 的 solid / highContrast / reduceTransparency 回退由 B4 提供，B5 组件统一走共享组件；暂停遮罩的去饱和矩阵不是模糊，保留。
- 性能：B5 未做真机帧时间 / 低端机 / Web 实测（计划归属 B20–B21 / B23）；当前证据为静态层数约束与 golden 稳定渲染。**G2 如需性能签收，请在真机预览复核玻璃页帧率。**

### 3.6 最终门禁

| 门禁 | 结果 |
|---|---|
| `flutter test --no-pub ...`（§3.1 测试集） | 通过（见执行记录） |
| `flutter test --no-pub --tags golden test/golden/pilot_screens_golden_test.dart` | 通过 6/6 |
| `flutter test --no-pub --tags manual test/manual/ui_ux_pilot_screenshots_test.dart` | 通过 9/9 |
| `dart analyze`（试点相关目录 + 新测试） | **No issues found**（theme / home / settings / focus_session / trail_map_overlays / 新测试 / contrast_matrix_test） |
| `dart run tool/check_layers.dart` | 通过：`domain 零 Flutter 依赖、feature 无交叉 import、Material ratchet 无新增` |
| `node tools/check_docs_links.mjs` | 通过：157 文件 / 507 相对链接 / 0 断链（放行 14 历史链接） |
| `node tool/run_gates.mjs --smoke` | 通过（本机低内存路径） |

> 本机低内存环境按 `AGENTS.md` 约定：本地跑 smoke + 受影响测试 + pilot golden；全量 analyze / 测试 / golden / 构建由 GitHub Actions `flutter-ci.yml` 兜底。

---

## 4. B0 P0 / P1 试点相关关闭表

| B0 ID | 级别 | 问题 | B5 关闭情况 | 证据 |
|---|---|---|---|---|
| **A1** | P0 | `AppButton` 主按钮 / 危险按钮标签与底色同色 | **已关闭（试点屏）**；B4 全局修复，B5 设置/专注使用共享 `AppButton`（主按钮 `text.onCta`、结束按钮 `text.onDestructive`） | `app_button_test`、`ui_ux_pilot_test`、`pilot_settings_*` / `pilot_focus_*` |
| **A2** | P0 | 系统级 muted 文本对比度不足 | **已关闭（试点屏）**；试点文字全部走 `AppSemanticTokens` 的 `text.muted` 等，B4 对比度矩阵回归 | `contrast_matrix_test`、`ui_ux_pilot_test` 无 <11px / 低对比 muted |
| **I1** | P0 | 触摸目标 <44dp（设置步进/分段/开关等） | **已关闭（试点屏）**；设置步进 44、分段 44、开关 44、主题卡 44、专注 CTA 48、混音行 44 | `ui_ux_pilot_test`、`component_specs_test` |
| **T1** | P1 | 小字号泛滥（279 次 ≤11.5px，最小 8/8.5px） | **已关闭（试点屏）**；三屏及混音 Sheet 无 <11px；地图离线 chip 提到 11px | `ui_ux_pilot_test` `_expectNoTinyText` |
| **T2** | P1 | 无 7 级语义字阶，32 档字号并存 | **已关闭（试点屏）**；首页/设置/专注全部使用 `AppTextStyles` 语义入口（headline/title/body/label/caption/numeric/badge） | B4 `text_styles` + B5 组件代码 / `ui_ux_pilot_test` 计时卡断言 |
| **M1** | P1 | 动效常量多源 + 硬编码时长 | **已关闭（试点屏）**；试点交互使用 `MotionTokens`（含新增 `linear`），无裸 `Duration(milliseconds:...)` / `Curves.*` | 代码扫描 + `ui_ux_pilot_test` 减弱动效断言 |
| **M2** | P1 | 减弱动效覆盖不足 | **已关闭（试点屏）**；暂停卡/计时卡 `reducedMotionOf` → 120ms 淡入，顶栏/混音/设置动效走 `MotionTokens.adaptive` | `ui_ux_pilot_test`「减弱动效」用例 |
| **Q1** | P1 | Golden 覆盖不足（暗色仅 2 张） | **已关闭（试点屏）**；新增 6 张 pilot golden（首页/设置/专注 × light/dark） | `test/golden/pilot_screens_golden_test.dart` + `goldens/pilot_*` |
| **L2** | P1 | 4 语言与文本缩放回归覆盖不足 | **已关闭（试点屏）**；新增 4 语言 × 1.3/2.0 溢出巡检 + 3 张 200% 截图 | `pilot_overflow_test`、`home_en_200` / `settings_ja_200` / `focus_zh_Hant_200` |
| **Q3** | P2 | manual 截图工具未固化 | **已关闭**；新增 `test/manual/ui_ux_pilot_screenshots_test.dart`（manual tag，可复用） | 11 张截图在 `docs/review/assets/ui-ux-pilot-2027-01/` |
| **V3** | P1 | 硬编码色值广泛散落 | **部分关闭（试点屏）**；试点组件走语义 token，新增 `photo.frame` / `photo.scrim`；主题 swatch 按 E4 例外；其余 feature 留 B6–B17 | 代码扫描 + `docs/design.md` §3.3.1 / §4.6 |

> 未在 B5 范围内关闭的 B0 项（V1 底栏、V2 Onboarding、M3/M4 全量动效、I3 其他自建控件、A3/A5 等）保留在 B6–B24 批次，见 [ui-ux-baseline-2027-01.md](ui-ux-baseline-2027-01.md) 与执行计划 §12。

---

## 5. 后续批次 / 遗留

- **B6 全局壳层**：BottomNav 玻璃与角标、AppSheet / AppConfirm / Toast 统一玻璃、转场。
- **B7 首页 / B8 专注会话 / B16 设置 + 商店**：试点之外的完整屏铺开（首页世界书架/心情/成就、专注漫游与结伴细节、设置数据/危险区/主题预览完整交互等）。
- **B20–B21**：真机触觉/按压/减弱动效全量审计与帧时间实测。
- **B22**：全屏 TalkBack/VoiceOver、颜色非唯一载体、4 语言长文案与 200% 全量走查。
- **B24**：设计约束静态检查与防回归（含 `<11px`、原始色值/时长、对比度、44dp 热区）。
- 本机未执行全量 `flutter analyze`（低内存超时风险），由推送后的 GitHub Actions 全量兜底。

---

## 6. 风险与说明

- 200% 下时令策展大卡标题保持 2 行省略（固定 300×214 卡片）；如 G2 认为不可接受，可在 B7 改为自适应高度或更短标题。
- 首页 `homeMoods` 引用 `camino-sarria` 而当前 catalog 只有 `camino-frances`（B0 遗留数据问题，不在 B5 试点首屏范围）；截图预缓存已跳过未知路线，B7 铺开首页时需处理。
- 专注页真机性能与 Web 预览玻璃帧率未在 B5 实测，留 B21/B23。
- 截图使用 seeded demo 数据（非真实用户数据），Windows golden 基准。

---

## 7. G2 人工走查清单（待用户签收）

请在 light / dark、zh / en / ja / zh_Hant、100% / 200% 下对照 `docs/review/assets/ui-ux-pilot-2027-01/` 与 demo `design-demo/ui-ux-direction-demo.html` 逐项确认：

### 7.1 首页

- [ ] 今日卡：`24/800` 数字、山径进度线、连续天数、查看日程入口与 demo 一致；无 <11px 小字。
- [ ] 当前旅程卡：3dp 白框缩略图、里程/进度、无关键文案截断（200% 下 `home_en_200.png` 标题完整换行）。
- [ ] 时令策展：5dp 暖白画框、季节短标签（4 语言）、照片上白字可读；200% 标题省略可接受。
- [ ] 编辑精选：3dp 白框、难度徽标、双列卡间距与圆角；暗色白框保持暖白。
- [ ] 其他首页卡片（快照、品牌栏、成就、书架、心情等）无旧样式残留 / 无溢出。

### 7.2 专注会话

- [ ] 顶部路线胶囊 `glass.regular` 与底部控制坞 `glass.thick` 在 light/dark 下可读、不叠第三层玻璃。
- [ ] 计时卡 64/800 tabular 居中、目标/下一站/进度/百分比信息层级正确；漫游模式隐藏进度与剩余。
- [ ] 暂停遮罩去饱和 + 暂停卡出现，恢复后立即消失（`roam_session_controller_test` 已断言）；暂停/继续按钮唯一。
- [ ] 混音 Sheet 9 行 ≥44dp、关闭/完成按钮可用；200% 无溢出（`focus_zh_Hant_200.png`）。
- [ ] 减弱动效下暂停卡/计时卡 120ms 淡入，无位移/缩放。

### 7.3 设置

- [ ] Header：返回钮、28/700 标题、本地优先徽章；200% 自动堆叠（`settings_ja_200.png`）。
- [ ] 账号卡：头像、昵称、账号状态、连接同步按钮；200% 按钮下移不挤压。
- [ ] 专注分组：步进 44×44、分段控件共享样式、开关 44 热区；每日目标/切出宽限/分心监测/屏幕常亮行为不变。
- [ ] 外观分组：主题预览 2px 选中边框 + 44 swatch；语言/地图/微动画行 200% 堆叠不溢出。
- [ ] 数据/危险区/页脚：危险按钮对比度与确认框正常；无旧英文眉标 / 旧文案。

### 7.4 自动化与证据

- [ ] 确认 `ui_ux_pilot_test`、`pilot_overflow_test`、`roam_session_controller_test`、`contrast_matrix_test` 结果与 §3.1 一致。
- [ ] 确认 6 张 pilot golden 与 11 张截图已纳入提交，且未误改无关 golden。
- [ ] 确认 `docs/design.md` v1.2、执行计划 §12 与本记录已同步。

> 签收方式：在 PR / 会话中确认「G2 通过」或列出需修改项；G2 未通过前不进入 B6–B19 铺开。
