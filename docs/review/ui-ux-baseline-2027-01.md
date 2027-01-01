# FocusTrail UI/UX 基线诊断（B0 · 2027-01）

> 批次：P0 · B0 基线诊断（只读审查，不改 `lib/`、不改 golden、不动 `web/` 与 `server/`）
> 日期：2027-01-01
> 依据：[UI/UX 改版执行计划](../ui-ux-redesign-execution-plan.md)、[design.md](../design.md)、[AGENTS.md](../../AGENTS.md)、[architecture.md](../architecture.md)、[testing.md](../testing.md)、[agent-workflow.md](../agent-workflow.md) §2
> 方法：`apple-design` review 视角（无障碍 → 平台惯例 → 视觉工艺 → 交互 → 内容）+ 代码静态盘点 + WCAG 对比度计算 + Flutter widget test 390×844@2x 截图留档 + 对照各 feature 设计文档
> 基线截图：`docs/review/assets/ui-ux-baseline-2027-01/`（21 张，light/dark）
> 范围：`focustrail_flutter/`；根目录 `web/`、`server/` 不在本轮范围

---

## 0. 结论摘要

**一句话：设计系统的骨架已经成型（9+3 色 token、4 类字体角色、MotionTokens、核心组件封装、1300×4 ARB 全对齐），但“最后一公里”存在系统性缺口——最严重的是主按钮标签与底色同色导致 CTA 文字不可见，以及暗色 muted 文本、小字号、触摸目标三类可访问性硬伤。**

| 级别 | 数量 | 含义 |
|---|---|---|
| **P0** | 3 | 阻断级：功能不可见或 WCAG/HIG 硬性失败，B4/B5 前优先修 |
| **P1** | 11 | 高：影响可读性 / 一致性 / 效率，本轮必改 |
| **P2** | 18 | 中：打磨项，可与 P1 同批或随后处理 |
| **P3** | 6 | 低 / 观察与保留项 |

最关键的 5 个发现：

1. **P0 · `AppButton` 主按钮标签不可见**：`app_button.dart:61-63` 把标签颜色设为 `theme.textTheme.p.color`（`inkPrimary`），而主按钮底色是 `ctaBg`；light 下 `#111112` 落在 `#141416` 上对比度 **1.03:1**，dark 下 `#F5F5F3` 落在 `#F5F5F3` 上 **1.00:1**。`settlement_light.png` / `settlement_dark.png` 实测主 CTA 只剩图标、文字消失；出发配置的「下一步 / 出发」、日程保存、路线详情 CTA 等 20 处未显式传 `labelColor` 的主按钮同样受影响。现有 golden 未覆盖这些页面，所以 CI 没有拦住。
2. **P0 · 文本对比度不达标**：dark `inkMuted #6E6E76` 在 `bgCanvas/bgSurface/bgElevated` 仅 **3.92 / 3.67 / 3.36:1**，light `inkMuted` 在 `bgElevated` 仅 **4.27:1**，而它被大量用于 10–12px 辅助文字；Passport `inkMuted/lockedInk` 4.26 / 4.08:1、Onboarding 浅色 `inkMuted` 4.38:1、dark destructive 按钮 3.59:1 同样低于 4.5:1。
3. **P0 · 触摸目标低于 44dp**：设置步进按钮 34×34、设置分段项高 34、设置开关 46×27、通用分段控件高 36、日程完成勾选宽 26、引导返回 34×34、探索搜索关闭 34×34、引导页码点 22×44。
4. **P1 · 排版尺度失控**：621 次 `AppTextStyles` 调用里 **279 次（45%）显式 ≤11.5px**（8px×3、8.5×13、9×11、9.5×30、10×43、10.5×40、11×98、11.5×41），实际使用 **32 档字号（8–72）**，最小 8.5px；没有语义字阶层级 API，主题 `textTheme` 与页面直接调用两套并存。
5. **P1 · 硬编码与毛玻璃/动效未成体系**：484 处 `Color(0x...)`（不含 token 与生成物）、90 处硬编码 `Duration` 字面量、25 档圆角；毛玻璃只有 4 处 `BackdropFilter`（3 个不同 sigma），底栏在 dark 下仍是硬编码浅色玻璃（`home_dark.png` / `schedule_dark.png` 可见），无减弱透明度/低端机回退；45 个含动画文件中 22 个有减弱动效判断，页面切换、明信片翻面、设置控件等仍缺失。

**总体评级：Needs work（方向与骨架 Good，落地质量需要系统性收口）。**
设计论题是成立的：暖白/墨黑极简骨架 + 山径手记/贴纸/等距插画的品牌连续性；当前最需要补的不是“再加一种风格”，而是把可读性、触控、材质与动效统一到一套可执行 token 上。

---

## 1. 设计资产盘点

### 1.1 色彩 tokens

来源：`focustrail_flutter/lib/core/theme/design_tokens.dart`、`lib/app/theme/shad_color_scheme.dart`、`lib/app/theme/app_shad_theme.dart`。

| 角色 | Light | Dark | 说明 |
|---|---|---|---|
| `bgCanvas` | `#F6F6F4` | `#0A0A0B` | 画布 |
| `bgSurface` | `#FFFFFF` | `#131315` | 卡片 / 表面 |
| `bgElevated` | `#ECECE8` | `#1C1C20` | 抬高表面 / 分段槽 |
| `inkPrimary` | `#111112` | `#F5F5F3` | 主文字 |
| `inkSecondary` | `#5C5C62` | `#A1A1A8` | 次文字 |
| `inkMuted` | `#6E6E76` | `#6E6E76` | 辅助文字（**两套同值，暗色对比不足**） |
| `hairline` | `rgba(17,17,18,.10)` | `rgba(255,255,255,.10)` | 描边 |
| `ctaBg` / `ctaInk` | `#141416` / `#F8F8F6` | `#F5F5F3` / `#0A0A0B` | 主 CTA |
| `success` | `#3F6B52` | `#9BC7A9` | 状态 |
| `warning` | `#806037` | `#D6B783` | 状态 / 纸张混色 |
| `danger` | `#9B463D` | `#E0A198` | 状态 / 危险 |
| `scrim` | `rgba(0,0,0,.32)` | `rgba(0,0,0,.62)`（shad custom） | 遮罩 |
| shad `destructive` | `#C42B32` | `#E5484D` | 危险按钮（fg 分别 `#F8F8F6` / `#F5F5F3`） |
| shad `success` | `#1A7F37` | `#3FB950` | 成功状态 |

- 9 个颜色 token 与根目录 `web/src/index.css` 逐项对齐，`test/theme/design_tokens_test.dart` 有 4 条断言守住；**保留**。
- 3 个状态色已存在但未进入 `tokenOrder`；实际页面另有一套 shad `destructive/success` 色，导致“危险/成功”存在两套绿/红值（`DesignTokens.danger #9B463D` vs shad `#C42B32`），B2 需明确唯一语义来源。
- 主题 `ShadTextTheme.p` 为 14px/1.45/`inkPrimary`；`small` 用 `inkSecondary`，`muted` 用 `inkMuted`；`disabledOpacity: 0.4`（`app_shad_theme.dart:32`）。

### 1.2 字体与字阶

- 打包字体：`assets/fonts/` 6.6 MB（Plus Jakarta Sans、Noto Sans SC/TC/JP 子集、Playfair Display、Noto Serif TC/JP 子集、JetBrains Mono）+ `assets/journal/fonts/` 38 MB（NotoSerifSC 24 MB 全量 + MaShanZheng 5.6 MB、ZCOOLKuaiLe 1.5 MB、ZCOOLXiaoWei 6.1 MB）；OFL 许可文件齐全，子集化流程见 [assets-optimization.md](../assets-optimization.md)。
- 角色分工：`AppFonts`（`text_styles.dart`）定义 UI 拉丁 `PlusJakartaSans`、CJK 回退链 `NotoSansSC/TC/JP`、编辑衬线 `PlayfairDisplay` + `NotoSerifSC/TC/JP`、等宽数字 `JetBrainsMono`；`AppFonts.applyLocale` 在 locale 变化时切换 CJK 回退顺序；`AppTextStyles.sans/editorial/mono` 通过 `fontVariations` 写 wght 轴。
- 行高分档：正文 CJK 1.6 / 拉丁 1.4，标题 CJK 1.5 / 拉丁 1.3（`AppTextStyles.bodyHeight/titleHeight`）；但 `AppShadTheme` 的 `textTheme` 把 p 固定为 1.45、lead 1.5、h1–h4 固定 1.08–1.25，未随 CJK 分档。
- **实测字号分布**（`lib/` 非生成物，正则匹配 `AppTextStyles.sans/editorial/mono` 后 220 字符内的 `size:`；共 621 次调用，13 次未显式传 size）：

| 字号 | 次数 | 字号 | 次数 | 字号 | 次数 |
|---|---|---|---|---|---|
| 8 | 3 | 12 | 132 | 19 | 9 |
| 8.5 | 13 | 12.5 | 22 | 20 | 9 |
| 9 | 11 | 13 | 44 | 21 | 1 |
| 9.5 | 30 | 13.5 | 5 | 22 | 4 |
| 10 | 43 | 14 | 34 | 23 | 1 |
| 10.5 | 40 | 14.2 | 1 | 24 | 9 |
| 11 | 98 | 14.5 | 2 | 27 | 1 |
| 11.5 | 41 | 15 | 13 | 28 | 2 |
| | | 16 | 14 | 30 | 1 |
| | | 17 | 3 | 34 | 1 |
| | | 18 | 13 | 40 | 4 |
| | | | | 52 | 1 |
| | | | | 72 | 3 |

  - **≤11.5px 共 279 次（45%）**；按 feature：schedule 61、journal 35、focus_session 30、explore 28、onboarding 24、home 21、party 21、archive 12、settlement 11、store 8、settings 6。
  - 另有 25 处直接 `fontSize:` 字面量（8–26）与 35 处裸 `TextStyle(`，绕过 `AppTextStyles`（丢失 CJK fallback / wght 轴 / tabular figures）。
  - 最小字号出现在 `bottom_nav.dart:582`（角标 8px）、`schedule_grid_parts.dart:202/322/699`（8.5px）、`onboarding_flow.dart:298-303`（10px 装饰字）、`home_quote_achieve.dart:107`（9.5px）、`roam_places_section.dart:170/205/217`（9.5–10px）。

### 1.3 动效 tokens

- `MotionTokens`（`lib/core/theme/motion_tokens.dart`）：press 100ms、tabOut/capsule/label 180ms、segment 120ms、viewOut 100ms / viewIn 160ms、sheetIn 320 / sheetOut 220、pagePush 320 / pagePop 260、reducedFade 120/150/100 等；曲线 `easeOutStrong (0.23,1,0.32,1)`、`easeInOutStrong`、`easeDrawer`、`easePage`；全库 `MotionTokens.` 引用 90 次。
- 另有 `FtMotion`（`core/theme/motion.dart`，仅 `archive_period_filter.dart:34` 使用一次 `FtMotion.instant`）与 `OnbMotion`（`onboarding_theme.dart:117-134`，5 个时长 + 4 条曲线）；三套并存。
- 硬编码时长：`Duration(milliseconds: 数字)` 115 处 + `Duration(seconds: 数字)` 8 处 = 123 处；剔除 `core/theme`（33 处）后仍有 **90 处**散落在 UI：explore 19、journal 14、shared/map 13、focus_session 10、onboarding 8、schedule 5、core/widgets 5、settings 4、party 3、archive 3、core/services 2、home 1、core/feedback 1 等。
- 裸曲线/时长：`Curves.*` / `Cubic(` 41 处；`AnimationController` / `Animated*` 出现在 45 个文件。

### 1.4 布局与形状

- `layout.dart`：`kAppMaxWidth = 430`、`kSheetHeightRatio = 0.9`、`kSheetFrameHeightRatio = 0.8`。
- 圆角：`BorderRadius.circular / Radius.circular` 共 **25 档**：1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 20, 22, 24, 26, 32, 48, 99, 999。高频：999×48、16×38、12×35、10×23、20×11、24×8、26×5。典型值：主题控件 10（`app_shad_theme.dart:30`）、`AppSurface` 卡片 16、`AppSheet` 顶部 24、`BottomNav` 托盘 35 / 项 28、设置自建分段 9 / 开关 999、档案卡片 20。
- 间距：`EdgeInsets.*` 字面量值覆盖 0–19+（4×46、6×50、8×89、10×61、12×94、14×43、16×63、18×28、20×…）；页面边距 16（`AppPage` 默认）/ 18（archive、settings）/ 20（home gutter）并存；无 spacing token。
- 硬编码尺寸：`width/height: 数字` 遍布各 feature（如 34/36/44/46/56/70 等），未收敛到组件规格。

### 1.5 组件清单

**共享组件**（`lib/core/widgets/`，22 个文件，3292 行）：`AppActionRow`、`AppActionSurface`、`AppButton`、`AppIcon`、`AppIconButton`、`AppInput`、`AppPage`、`AppPressable`、`AppProgress`、`AppScrubber`、`AppSectionHeader`、`AppSegmentedControl`、`AppSeparator`、`AppSheet`、`AppSlider`、`AppSpinner`、`AppSurface`、`AppSwitch`、`BottomNav`、`DashedRoundedBox`、`FullscreenPage`、`InvertedImage`、`ViewSwap`。

- 其它共享层：`lib/shared/overlay/*`（覆盖层栈/转场）、`lib/core/overlay/app_confirm.dart`（确认框）、`lib/core/feedback/toast.dart`（Toast）、`lib/shared/map/map_pin_card.dart`、`lib/shared/painting/*`（海报/剖面绘制）。
- 规范组件已有较好实践：`AppIconButton` 默认 44dp 热区 + 必填 `label` + `Semantics`；`AppButton` 48dp 高、loading 防重复、`Semantics`；`AppPressable` 统一 Focus/GestureDetector/键盘激活/按压 120ms；`AppActionRow` minHeight 56；`AppSegmentedControl` 支持 FocusNode/方向键/Enter/Space 与组语义。
- 分叉/重复：
  - 设置页自建 `SettingsStepperButton`（34×34，`settings_controls.dart:84-110`）、`SettingsSegmentedItem`（高 34，`:155-212`）、`SettingsSwitch`（46×27，`:219-260`），与共享 `AppSegmentedControl`（高 36）、`AppSwitch` 并存；
  - `settings_rows.dart:114` 自建 action row `minHeight 60`，与 `AppActionRow` 的 56 不一致；
  - `settings_controls.dart:286-296` 主题预览卡用 8 个硬编码 swatch 色（可登记为示意图例外，但其余阴影/描边色仍应走 token）。
- 图标：Kubai 图标统一（`KubaiLineIcon` / `KubaiDuotoneIcon` 等共 313 处引用），生产 `lib/` 无 `lucide_icons` / Material 图标导入；仅 `lib/dev/globe_scene_poc_main.dart` 使用 Material（开发入口，不影响产品）。

### 1.6 硬编码统计（非生成物）

| 指标 | 数量 | 备注 |
|---|---|---|
| `Color(0x...)` | **484**（不含 `design_tokens.dart` 与生成物） | feature 内：journal 114、onboarding 44、explore 32、focus_session 24、party 21、home 20、settings 17、schedule 16、archive 8、store 1、settlement 1；shared/map 128、shared/painting 37、theme 29、core/widgets 15 |
| `Colors.*` | 1 | 基本未使用 Material 色 |
| `fontSize:` 字面量 | 25 | 8–26px；另有 35 处裸 `TextStyle(` |
| `Duration` 字面量 | 123（剔除 theme 后 90） | 见 §1.3 |
| 圆角档位 | 25 档 | 见 §1.4 |
| `Semantics(` | 121 | 分布：archive 33、journal 17、explore 17、core/widgets 12、schedule 10、settings 8、shared/map 5、party 5、onboarding 5、focus_session 3 |
| raw `GestureDetector(` | 143 | 与 `AppPressable` 并存 |
| `HapticFeedback.*` | 7 | 仅 bottom_nav 1、focus controller 2、schedule grid 4 |
| `BackdropFilter` | 4 处（+1 处 ImageFiltered） | bottom_nav、focus_session_sheet、focus_session_top_strip、focus_session_hud；onboarding photo_print 用 ImageFiltered blur |

---

## 2. 问题清单（P0–P3，含证据）

> 级别定义：**P0** 阻断级（功能不可见或 WCAG/HIG 硬性失败，B4/B5 前优先修）；**P1** 高（影响可读性/一致性/效率，本轮必改）；**P2** 中（打磨，可与 P1 同批或随后）；**P3** 低/观察或保留项。

### 2.1 视觉一致性（V）与材质（G）

| ID | 级别 | 问题 | 证据 | 改法方向 / 批次 |
|---|---|---|---|---|
| **V1** | **P1** | **暗色模式底部导航仍是硬编码浅色玻璃 + 墨色**：托盘 `0xBDFFFFFF`、图标/文字 `#0B0B0C`、阴影/描边 `0x1C000000/0x0F000000`，不读取 `tokens.isDark`；暗色下整条底栏发白，与画布 `#0A0A0B` 冲突。 | `bottom_nav.dart:57`（`_ink = 0xFF0B0B0C`）、`:130-136`（sigma 28、`0xBDFFFFFF`、`0x0F000000`）、`:575-582`（角标硬编码 `#9B463D` / 8px 白字）；截图 `home_dark.png`、`schedule_dark.png`、`journal_dark.png` 均可见白色托盘；`design-demo/index.html:96` 同样固定浅色（历史来源）。 | B6 全局壳层：玻璃表面与墨色改为 token 派生（light/dark 两套），并加入透明度/纯色回退。 |
| **V2** | **P1** | **Onboarding 自建整套色板，且暗色纸面层级倒置**：`OnbPalette` 硬编码 14 色 × 2 套（共 36 处 `Color(0x)`，含页面内 8 处），dark `paper #191816` 比 `bgSurface #131315` 更亮；light `inkMuted #7B7365` 在 `paper #FAF7EF` 上仅 **4.38:1**。文档声称“推导自现有 token”，实际是近似硬编码。 | `onboarding_theme.dart:29-72`（light/dark 全量色值）、`:117-134`（OnbMotion 私有常量）；`onboarding-redesign.md` §6.1；`onboarding_flow.dart:298-303`、`begin_page.dart:311-315` 等页面内硬编码；截图 `onboarding_light.png` / `onboarding_dark.png`。 | B2 定义纸张/材质派生规则；B17 把 OnbPalette 改为由 `DesignTokens + warning` 派生，保留手账观感但修正层级与对比度。 |
| **V3** | **P1** | **硬编码色值广泛散落**：feature 内 300+ 处 `Color(0x)`；除地图/海报绘制域外，home 卡片白色渐变（`home_route_cards.dart:49-51/175-177/267`）、settings 开关/阴影（`settings_controls.dart:181/252/286-296/327`）、party 结算白字与等待厅深色（`party_settle_hero_section.dart:38-129`、`party_waiting_chrome_section.dart:137-167`）、explore roam 琥珀点（`roam_places_section.dart:55/129-148`）均未走 token 或登记例外。 | 统计见 §1.6；具体行号如上；`archive_palette.dart:12-35` 以 `inkPrimary` alpha 0.15–1 生成标签色；`schedule_palette.dart:25-40` 直接写 6 组 Tailwind 色。 | B2 建立语义色/品牌绘制域与例外登记表；B6–B17 逐屏迁移，地图/海报绘制域（`shared/map` 128、`shared/painting` 37）登记为品牌绘制例外。 |
| **V4** | **P2** | **圆角 25 档**：从 1 到 999 共 25 个取值，控件/卡片/Sheet/底栏各自为政（10/16/24/35/28/9/12/14/20/26/32…）。 | §1.4 统计；`app_shad_theme.dart:30`（10）、`app_surface.dart:29`（16）、`app_sheet.dart:87`（24）、`bottom_nav.dart:51-52`（35/28）、`settings_controls.dart:177`（9）、`archive_palette.dart:8`（20）。 | B2 收敛为 5–6 档（如 8/12/16/24/999），页面只引用 token。 |
| **V5** | **P2** | **间距无尺度、页面边距 16/18/20 并存**：`EdgeInsets` 字面量多档；`AppPage` 默认 16、archive/settings 18、home gutter 20、sheet 20/24。 | §1.4；`app_page.dart:21`、`archive_palette.dart:6`、`settings_view.dart:85`、`home_view.dart:228`。 | B2 定义 4/8/12/16/20/24/32 spacing token；页面边距统一。 |
| **V6** | **P2** | **自建设置控件与共享组件分叉**：`SettingsStepperButton`（34×34）、`SettingsSegmentedItem`（高 34）、`SettingsSwitch`（46×27）与 `AppSegmentedControl`（36）、`AppSwitch` 两套实现；自建行高 60 vs `AppActionRow` 56。 | `settings_controls.dart:84-110/155-212/219-260`、`settings_rows.dart:114`、`app_segmented_control.dart:65`、`app_action_row.dart:47`。 | B16 优先回归共享组件；如必须保留自建，补齐尺寸/键盘/焦点/禁用态并抽到 core。 |
| **V7** | **P2** | **毛玻璃材质没有 token / 共享组件 / 回退**：全库仅 4 处 `BackdropFilter`（sigma 28/26/16 + 去饱和矩阵），3 个 sigma、3 个表面透明度（`0xBD` / 0.8 / 0.92）未 token 化；`AppSheet`、`AppConfirm`、`Toast` 仍是纯色；无减弱透明度、低端机、Web 预览回退。 | `bottom_nav.dart:130-136`、`focus_session_sheet.dart:56-68`、`focus_session_top_strip.dart:50-51`、`focus_session_hud.dart:32-41`、`app_sheet.dart:63`（纯色 bgSurface）、`app_confirm.dart`、`toast.dart`；`explore_search_capsule.dart:29` 注释记录已因性能删除一处 blur。 | B2 定义 glass tokens（blur sigma / surface alpha / highlight border / fallback 纯色）；B4 实现共享 Glass 组件；B6 底栏/Sheet/Toast/Confirm 统一；同屏最多两层叠加。 |
| **V8** | **P3** | **保留：图标与基础组件语言已统一**：Kubai 图标 313 处，生产无 Material/Lucide 图标；`AppButton/AppIconButton/AppPressable/AppSurface/AppSheet/AppActionRow` 具备 Focus/Semantics 基础。 | 见 §1.5；`app_pressable.dart:17-25`、`app_icon_button.dart:12-13`、`bottom_nav.dart` 注释。 | 保留，作为 B4–B6 统一改造的底座。 |

### 2.2 排版（T）

| ID | 级别 | 问题 | 证据 | 改法方向 / 批次 |
|---|---|---|---|---|
| **T1** | **P1** | **小字号泛滥**：279/621 次调用 ≤11.5px（45%），最小 8/8.5px；关键信息（日程时间/标签、漫游卡片、结算统计、设置说明、结算/结伴标签）使用 8.5–11px；配合 muted 低对比进一步降低可读性。 | §1.2 分布表；`schedule_grid_parts.dart:202/322/699`（8.5）、`schedule_block_tile.dart:333`（9.5）、`bottom_nav.dart:582`（8）、`home_quote_achieve.dart:107`（9.5）、`roam_places_section.dart:170/205/217`（9.5–10）、`settlement_stats_card.dart:86-141`（11）、`party_settle_hero_section.dart:53`（9.5）、`onboarding_flow.dart:298-303`（10）。 | B2 定最小字号（正文 ≥14–15、辅助 ≥12、脚注 ≥11）；B5–B17 逐屏把 8.5–11px 提到 ≥11/12，并重新排版。 |
| **T2** | **P1** | **没有语义字阶 API，实际出现 32 档字号（8–72）**：`AppTextStyles.sans/editorial/mono` 只接受原始 `size`，相邻档位 9/9.5/10/10.5/11/11.5/12/12.5/13/13.5/14/14.2/14.5 并存；`AppShadTheme.textTheme` 的 h1–h4/p/small/muted 与页面直接调用数值不一致。 | §1.2；`text_styles.dart:83-152`（工厂仅 size/weight/height）；`app_shad_theme.dart:36-95`（h1 34、h2 28、h3 24、h4 20、p 14、small 12、muted 12）；`app_button.dart:61-63`（取 `textTheme.p`）。 | B2 定义 `display/headline/title/body/label/caption/numeric` 七级（字号/字重/行高/字距/CJK 分档），`AppTextStyles` 新增语义入口并逐步替换直接 size。 |
| **T3** | **P2** | **行高/字阶不随语言分档**：`AppShadTheme` 的 p 固定 1.45、lead 1.5、h1–h4 固定 1.08–1.25，未用 `AppTextStyles.bodyHeight/titleHeight`；正文常用 12/13/13.5/14/15 混用；长文（日记 1.75–1.84）与卡片正文（1.45）无统一规则。 | `app_shad_theme.dart:36-95`；`text_styles.dart:70-75`；`diary_detail_view.dart:471/493`（1.84）、`:458`（11.5）；`settlement_stats_card` 等。 | B2 明确 CJK/拉丁行高分档并让 `AppShadTheme` 复用；B12 校准日记长文。 |
| **T4** | **P2** | **直接 `fontSize` / 裸 `TextStyle` 绕过工厂**：25 处 `fontSize:` 字面量（8–26）与 35 处 `TextStyle(`，丢失 CJK fallback、wght 轴与 tabular figures。 | `bottom_nav.dart:582`、`achievement_passport_view.dart:182/203/367/399/425`、`passport_sticker_detail.dart:309/449/492/509/608`、`diary_detail_view.dart:264/337/598`、`debug_camera_panel.dart:55-143`（开发面板）等。 | B2/B4 让主题与组件只走 `AppTextStyles` 语义入口；开发面板例外。 |
| **T5** | **P2** | **长文案/截断/行长缺少约束**：布局只按 `kAppMaxWidth 430`，无 CJK 40 字/拉丁 80 字符行长上限；大量单行 ellipsis（roam 卡、日程块、结算）在 en/ja/zh_Hant 下可能丢信息；现有 overflow 测试仅覆盖 4 Tab × ja/zh。 | `layout.dart:10`（只有最大宽度）；`roam_places_section.dart:157-181`（多处 maxLines 1 + ellipsis）；`schedule_block_tile.dart:224-231`；`i18n_overflow_test.dart:17-25`。 | B2 定行长与截断规则；B18/B22 补 4 语言长文案与 2.0× 走查。 |

### 2.3 交互（I）

| ID | 级别 | 问题 | 证据 | 改法方向 / 批次 |
|---|---|---|---|---|
| **I1** | **P0** | **触摸目标低于 44dp**：设置步进 34×34；设置分段项高 34；设置开关 46×27；通用分段控件高 36；日程完成勾选宽 26（视觉 17×17）；引导返回 34×34；探索搜索关闭 34×34；引导页码点 22×44。 | `settings_controls.dart:93-94/173/230-231`、`app_segmented_control.dart:65`、`schedule_block_tile.dart:276-281/353-354`、`onboarding_flow.dart:267-268/392-393`、`explore_search_capsule.dart:93-94`；对照 `app_button.dart:25`（48）、`app_icon_button.dart:16`（44）、`app_action_row.dart:47`（minHeight 56）。 | B2 定 44/48dp 触控规范；B5–B17 逐屏修（设置控件、日程勾选、引导返回、探索关闭等）；B20 真机/Web 走查。 |
| **I2** | **P2** | **交互反馈与触觉不一致**：全库仅 7 处 `HapticFeedback`（底栏切换、专注暂停/结束、日程拖拽/完成）；143 处 raw `GestureDetector` 中不少无按压态/焦点态（设置控件、日程勾选、引导返回/跳过/圆点），与 `AppPressable`（120ms 缩放、Focus/键盘）不一致。 | `bottom_nav.dart:314`、`focus_session_controller.dart:310/348`、`schedule_grid.dart:814/832/911/917`；`settings_controls.dart:89/168/225/302`、`schedule_block_tile.dart:70/276`、`onboarding_flow.dart:276/310/388/435`；`app_pressable.dart:95-106`。 | B2 定反馈/触觉使用规则；B20 补齐主要操作触觉与按压反馈。 |
| **I3** | **P2** | **自建控件缺键盘/焦点/禁用态**：`SettingsSwitch`、`SettingsSegmentedItem`、`SettingsStepperButton` 仅 `GestureDetector + Semantics`，无 Focus 可见态、无 Enter/Space、无 disabled 语义（步进按钮仅 `onTap: null`）；`AppSegmentedControl` 已有 FocusNode/方向键实现，两套体验不一致。 | `settings_controls.dart:84-110/155-212/219-260`（无 FocusNode）；`app_segmented_control.dart` 文档与 `_focusNodes` 实现。 | B16 回归共享组件或补齐键盘/焦点；B20 统一交互规范。 |
| **I4** | **P2** | **空/载入/错误状态分散，无骨架屏**：`AppPage` 的 loading/error/empty 插槽只有 7 处使用，`AppSpinner` 直接使用 20 处；错误/空态文案与布局各自实现（archive、diary、focus 等），缺少统一空态插画与骨架屏。 | `app_page.dart:13-58`；`archive_view.dart:74`、`diary_notebook_view.dart:326/357`、`diary_detail_view.dart:120`、`postcard_detail_view.dart:130`、`focus_session_overlays.dart:112-118`；统计 `AppPage(` 7 vs `AppSpinner(` 20。 | B18 统一 loading/empty/error 组件与骨架屏；B2 定状态规范。 |
| **I5** | **P3** | **保留：危险操作确认框与按钮语义已有安全默认**：`showAppConfirm` 初始焦点在取消、destructive 带语义提示、`AppActionRow` 危险操作有 `commonDangerousAction` 前缀。 | `app_confirm.dart:12/67-78`、`app_action_row.dart:43`。 | 保留；B20 复核文案与触觉。 |

### 2.4 动效（M）

| ID | 级别 | 问题 | 证据 | 改法方向 / 批次 |
|---|---|---|---|---|
| **M1** | **P1** | **动效常量多源 + 硬编码时长散落**：`MotionTokens` 90 次引用，但仍有 90 处硬编码 `Duration`（剔除 theme）；`FtMotion` 仅剩 1 处使用；`OnbMotion` 另起 5 时长 + 4 曲线；同一类交互（分段/开关/Toast/按压）时长不统一。 | `settings_controls.dart:172/229/241`（160/180/180ms + `Curves.easeOut`）、`onboarding_theme.dart:117-134`、`holo_sticker_card.dart:82-90`（2200/800/2600ms）、`postcard_detail_view.dart:49`（500ms）、`focus_session_top_strip.dart:96-97`（400ms）、`explore_map_shell.dart:126-133`（550/750/320ms）、`party_widgets.dart:45-46/113-114`（160ms）、`schedule_header.dart:287-288`（180ms）、`departure_wizard_controls.dart:26-27`（220ms）、`app_pressable.dart:95-106`（120ms vs `MotionTokens.press` 100ms）；`motion.dart` 仅 `archive_period_filter.dart:34` 使用。 | B2 定动效 tokens（时长/曲线/编排）；B21 统一到 `MotionTokens`，删除/合并 `FtMotion`、`OnbMotion`；补 token 单测。 |
| **M2** | **P1** | **减弱动效覆盖不足**：45 个含动画文件中 22 个有 `disableAnimations/maybeDisableAnimationsOf` 判断；仍有：Onboarding 页面切换 `_switch` 460ms 无判断、明信片翻面 `_flip` 500ms 无判断、专注顶栏 `AnimatedSwitcher` 400ms、设置控件 160/180ms、结伴控件 160ms、日程 header 180ms、出发向导 220ms 等。 | `onboarding_flow.dart:30/135`（0 处 disableAnimations）、`postcard_detail_view.dart:49`（0 处）、`focus_session_top_strip.dart:96-97`、`settings_controls.dart:172/229/241`、`party_widgets.dart:45-46/113-114`、`schedule_header.dart:287-288`、`departure_wizard_controls.dart:26-27`；对照已处理的 `bottom_nav.dart:68`、`holo_sticker_card.dart:73-74`、`onboarding_timeline.dart:58`、`explore_search_entrance.dart:30`。 | B2 定减弱动效规则（只留淡入/时长 ≤120ms）；B21 全量审计并补测试。 |
| **M3** | **P2** | **两套以上动效 token 重复**：`FtMotion`（enter 0.16,1,0.3,1 / standard 300ms）与 `MotionTokens`、`OnbMotion`（settleCurve 0.22,0.9,0.28,1 / settle 460ms）曲线相近但不相同；`MotionTokens` 内部还保留 `tabOut/capsule/label/chrome` 等近似 180/200ms 值。 | `motion.dart:5-27`、`motion_tokens.dart:18-112`、`onboarding_theme.dart:117-134`。 | B21 单一来源 `MotionTokens`，页面不得自建动效常量。 |
| **M4** | **P2** | **同类交互时长/曲线不一致**：分段切换 120ms（`MotionTokens.segment`）vs 设置分段 160ms；按压 100ms vs 120ms；Toast 180/120ms vs 页面自建 160–500ms；无统一“进入/退出/强调”编排。 | 同上；`motion_tokens.dart` 的 `press/segment/viewIn/viewOut/toastIn/lightOut` 与各页面字面量对照。 | B2/B21 统一时长梯度与曲线映射表。 |
| **M5** | **P2** | **毛玻璃性能与回退缺失**：底栏 `BackdropFilter sigma 28` 在所有 Tab 常驻（含地图/地球页），无 reduced transparency / 低端机 / Web 降级；专注顶栏 sigma 16、Sheet sigma 26；计划要求同屏最多两层模糊与回退策略，当前无检测/降级；探索搜索胶囊已因性能删掉一处 blur（注释可证）。 | `bottom_nav.dart:130-131`、`focus_session_top_strip.dart:50-51`、`focus_session_sheet.dart:56-57`、`explore_search_capsule.dart:29-31`；`docs/explore-globe-performance-first-principles-plan.md` 记录 Web/移动性能约束。 | B2 定毛玻璃性能预算与回退；B6 实现回退开关；B21 实测 60/120fps。 |
| **M6** | **P3** | **保留：动画实现方式健康**：统一 Flutter 内置 `AnimationController`/隐式动画，无第三方动画库；底栏支持中途打断重定向；部分页面已有 reduce-motion 分支。 | `motion_tokens.dart:5-14` 注释、`bottom_nav.dart:220-250`、`onboarding_timeline.dart:54-65`、`holo_sticker_card.dart:73-74`。 | 保留；B21 扩展覆盖。 |

### 2.5 可访问性（A）

| ID | 级别 | 问题 | 证据 | 改法方向 / 批次 |
|---|---|---|---|---|
| **A1** | **P0** | **`AppButton` 主按钮/危险按钮标签与底色同色或对比不足**：`labelStyle` 默认取 `theme.textTheme.p.color`（`inkPrimary`），而主按钮底色为 `ctaBg`。实测 light 主按钮 **1.03:1**、dark 主按钮 **1.00:1**（文字不可见）；destructive light **3.36:1** / dark **3.59:1**（<4.5）。受影响：20 处未传 `labelColor` 的主按钮（出发向导「下一步/出发」、结算「查看旅记」、日程保存、路线详情 CTA、筛选/标签管理/空态主按钮等）及 `showAppConfirm` 危险确认按钮。 | `app_button.dart:61-63/82/87/136-138`；`app_shad_theme.dart:75-80`（p color = inkPrimary）；`shad_color_scheme.dart:25-26/34-35`；截图 `settlement_light.png` / `settlement_dark.png`（主 CTA 只剩图标）；`settlement_bottom_actions.dart:72-77`、`departure_wizard_controls.dart:76-97`、`route_detail_bottom_cta.dart:117`、`schedule_editor_sheet.dart:1431-1434`、`app_confirm.dart:67-78`。 | **立即修（B4/B5 前）**：`AppButton` 按 variant 设置前景色（primary 用 `ctaInk`、destructive 用 `destructiveForeground`），`labelColor` 仅作显式覆盖；补 `AppButton` 对比度单测 + 截图 golden。 |
| **A2** | **P0** | **系统级文本对比度不达标（WCAG AA 4.5:1）**：dark `inkMuted #6E6E76` 在 `bgCanvas #0A0A0B` **3.92**、`bgSurface #131315` **3.67**、`bgElevated #1C1C20` **3.36**；light `inkMuted` 在 `bgElevated #ECECE8` **4.27**；Passport `inkMuted #7A7469` on `canvas #F7F5F0` **4.26**、`lockedInk #7E7B73` on `paperSurface #FCFBF7` **4.08**；Onboarding light `inkMuted #7B7365` on `paper #FAF7EF` **4.38**；shad dark destructive 文字 **3.59**。这些 muted 色被大量用于 10–12px 标签（如设置分段未选中、日程/档案辅助信息、漫游卡、结算统计）。 | 计算脚本结果见 §5.2；`design_tokens.dart:36/52`、`passport_palette.dart:11/28`、`onboarding_theme.dart:45-49`、`shad_color_scheme.dart:34-35`；使用示例 `settings_controls.dart:195-200`（未选中用 `inkMuted` on `bgElevated`）、`archive_heatmap_card.dart:211/228`、`settlement_stats_card.dart:86-141`。 | B2 重新校准 muted 色（暗色至少提到 ~#8A8A92 并复核 4.5:1；light elevated 上的 muted 加深或换 `inkSecondary`）；Passport/Onboarding 例外同步修正；把对比度矩阵写入 design.md 并用脚本回归。 |
| **A3** | **P1** | **地图标签/信息卡文本缩放被钳制在 1.3×**：系统 200% 字号时，`map_pin_card` 与探索壳层控件仍只放大 130%，不满足“文本缩放 200% 不破版/可读”的目标（需确认是否登记例外）。 | `map_pin_card.dart:125-127`、`explore_map_shell_widgets.dart:117-119`（`clamp(maxScaleFactor: 1.3)`）；现有 200% 测试仅覆盖部分页面（见 L2）。 | B2 记录地图浮层缩放策略（优先允许 200% 或提供可展开文本）；B22 复测。 |
| **A4** | **P2** | **语义标签覆盖不均**：日程完成勾选只有 `GestureDetector + SizedBox + _RoundCheck`，无 `Semantics` label/checked 状态；部分自建交互未声明 button/selected；121 处 `Semantics` 中 archive/explore 较多，focus/settings/party/onboarding 较少。 | `schedule_block_tile.dart:276-281/353-367`（无 Semantics）；`settings_controls.dart:221-253`（开关 Semantics 声明 `button: true, toggled` 而非 switch role）；`app_icon_button.dart:60-66`（良好示例）。 | B22 全量屏幕阅读器走查；B20 补关键控件语义。 |
| **A5** | **P2** | **大字号破版风险**：大量固定高度/单行约束（底栏 70/项 56 + label maxLines 1；日程块固定高度；设置行 minHeight；引导页固定版式），2.0× 只验证了 4 Tab × ja/zh；schedule、overlay、settings、party 未验证。 | `bottom_nav.dart:47-54/536-540`、`schedule_grid_parts.dart` 固定分钟高度、`i18n_overflow_test.dart:17-25`。 | B18/B22 补全页面 4 语言 × 200% 测试与修复。 |
| **A6** | **P3** | **保留：颜色不是唯一状态载体（多数路径）**：日程标签带文字名，档案热力图有日期/时长语义标签，底栏选中态有墨点+文字+胶囊多重编码。 | `schedule_palette.dart` 仅 dot/竖条着色、文字用 `inkPrimary`；`archive_heatmap_card.dart:356-369`；`bottom_nav.dart:470-500`。 | 保留；B22 色弱模拟复查一次。 |

### 2.6 i18n 与 4 语言（L）

| ID | 级别 | 问题 | 证据 | 改法方向 / 批次 |
|---|---|---|---|---|
| **L1** | **P1** | **可见文案硬编码**：Onboarding 页眉装饰字 `'FOCUSTRAIL'` 写死英文；日程时长单位直接拼 `${minutes}m` / `${hours}h${rest}m`（m/h 未本地化）；`'24:00'` 直接写死。 | `onboarding_flow.dart:298-303`；`schedule_block_tile.dart:288-292`；`schedule_grid_parts.dart:304`；`schedule_block_tile.dart:224-231`（调用处）。 | B2 定文案规则；B14/B17 把单位/装饰字纳入 ARB 或设计为语言无关的图形标记（装饰字需确认是否保留）。 |
| **L2** | **P1** | **4 语言与文本缩放回归覆盖不足**：ARB 1300 key × 4 语言完全对齐、`untranslated.json` 为空（**基础很好，保留**），但测试覆盖窄：`i18n_overflow_test.dart` 只测 ja/zh × home/explore/archive/journal（缺 schedule，缺 en/zh_Hant）；locale golden 只有 en/ja 的 schedule/archive/explore；没有 zh_Hant 的页面基线。 | `lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb`（各 1300 key）；`i18n_overflow_test.dart:17-25`；`locale_golden_test.dart:20-30/46/82/106`。 | B22 补 en/zh_Hant × 5 Tab × 1.3/2.0× 的溢出与截图基线；B18 加长文案用例。 |
| **L3** | **P2** | **日期/数字/单位格式不统一风险**：日程时间/时长手工拼接，部分页面日期用 intl 占位符；本轮未发现中文硬编码可见文案（除 L1 与 `lib/dev` 调试页、domain 异常消息），但缺少统一格式化工具/规则。 | `schedule_block_tile.dart:288-292`、`schedule_grid_parts.dart:304`；其余可见文案基本走 `AppLocalizations`（grep 结果）。 | B2 定日期/数字/单位规则；B14/B15 统一走 ARB 占位符/intl。 |
| **L4** | **P3** | **保留：i18n 基础健康**：4 语言 key 全对齐、无未翻译残留、伪语言生成流程与 CI 新鲜度校验已存在；`test/features/i18n_overflow_test.dart`、locale golden 与 `docs/i18n-key-audit.md` 可复用。 | §1.2 与 `docs/README.md`、`docs/i18n-key-audit.md`。 | 保留，不重建机制。 |

### 2.7 测试与基线（Q）

| ID | 级别 | 问题 | 证据 | 改法方向 / 批次 |
|---|---|---|---|---|
| **Q1** | **P1** | **Golden 覆盖不足，暗色仅 2 张**：`test/golden/goldens/` 18 张 + passport 3 张；暗色只有 `schedule_day_dark.png` 与 `elevation_profile_dark.png`；home / focus_session / settings / settlement / store / party / onboarding 没有 golden；locale golden 仅 en/ja 的 3 个页面。**A1 的不可见主按钮因此没被任何 golden 拦住。** | `test/golden/goldens/` 文件列表；`test/golden/schedule_golden_test.dart:213-229`（唯一暗色页面 golden）；`test/golden/locale_golden_test.dart`；`test/features/journal/passport_golden_test.dart`。 | B4/B5 起为试点屏与关键状态补 light/dark golden；B19/B24 扩到全页面与 4 语言；golden 更新需记录原因。 |
| **Q2** | **P2** | **没有自动化设计约束检查**：硬编码色值/字号/时长、对比度、触摸目标均无 lint/单测门禁；对比度目前只在评审时手动计算；`apple-design/scripts/contrast.mjs` 未接入仓库工具链。 | 统计见 §1.6；`tools/` 现有检查列表（`check_docs_links.mjs`、`check_web_data.mjs` 等，无设计约束检查）。 | B24 加轻量静态检查（禁止新增硬编码色/字号/时长、token 对比度矩阵测试、关键组件最小触控尺寸测试）。 |
| **Q3** | **P2** | **manual 截图工具未固化**：`dart_test.yaml` 已声明 `manual` tag，但本次 B0 截图用的临时脚本在采集后已删除（遵守 B0 只读）；后续 B5/B19/B22 需要可复用的多语言/多主题截图脚本。 | `focustrail_flutter/dart_test.yaml`；`docs/testing.md` §4（原 journal 预览测试已随 B6 删除）。 | B5 前在 `test/support/` 或 `tools/` 固化截图脚本（manual tag），产出统一目录。 |
| **Q4** | **P3** | **本机低内存验证限制**：本机空闲内存约 1 GB，单测冷编译约 4.8 分钟（hooks 需先烘焙 flutter_scene 资产）；全量非 Golden/覆盖率/Windows golden 按 AGENTS 降级交给 CI。 | 本次执行记录；`AGENTS.md`「低内存本机降级路径」。 | 保留现状；B4+ 提交前跑 `node tool/run_gates.mjs --changed` 或推送 CI 全量。 |

---

## 3. 保留 / 收敛清单

### 3.1 保留（品牌资产与已成型基础）

| 资产 | 保留理由 | 备注 |
|---|---|---|
| `DesignTokens` 9 色 + 3 状态色（暖白/墨黑） | 与 Web CSS 1:1、单测守护；整体对比度良好（除 muted） | 仅校准 `inkMuted` 与统一 danger/success 来源 |
| 字体角色：Plus Jakarta Sans + Noto Sans SC/TC/JP + Playfair + Noto Serif SC/TC/JP + JetBrains Mono + 3 个手写装饰字体 | OFL 齐全、子集化成熟、locale 回退链与 golden 已覆盖 | 装饰字体仅 canvas 使用，不进 UI fallback |
| `AppTextStyles` 工厂、`AppFonts.applyLocale`、CJK/拉丁行高分档 | 已解决多语言字形与行高基础问题 | 新增语义层级，不推倒重来 |
| `MotionTokens` 语义时长/曲线 + reducedFade | 已有较完整的转场 token 与注释依据 | 合并 FtMotion/OnbMotion 与页面字面量 |
| 核心组件：`AppButton`（修前景色）、`AppIconButton`、`AppPressable`、`AppSurface`、`AppActionRow`、`AppSegmentedControl`、`AppSheet`、`AppPage`、`AppSwitch`、`AppIcon`、`BottomNav` 动效模型 | 已具备 Focus/Semantics/热区基础，是统一改造的底座 | 设置页自建控件回归或补齐 |
| Kubai 图标体系（Line/Two-tone，313 处） | 全库统一，无 Material/Lucide 残留 | 保留 |
| 品牌资产：山径手记/贴纸拼贴（Passport 固定暖纸、HoloSticker、明信片纸张）、手写字体、Onboarding 纸张叙事、3D 地球视觉规范 | 用户确认的品牌连续性；Passport 固定浅色是 `achievement-passport-redesign-execution-plan.md §1` 的明确决策 | 在 design.md 登记为**品牌例外**，不强行暗色化 |
| i18n：1300 key × 4 语言全对齐、`untranslated.json` 为空、伪语言与 CI 校验 | 基础质量高 | 不重建机制，只补覆盖与硬编码 |
| 现有 golden（21 张）、manual tag、`test/helpers/app_harness.dart` | 可复用为回归底座 | 扩展页面/主题/语言覆盖 |

### 3.2 收敛（需要统一）

| 主题 | 现状 | 目标（B2 写入 design.md，B4+ 落地） |
|---|---|---|
| 文本对比度 | dark muted 3.36–3.92、light elevated 4.27、Passport 4.08–4.26、Onboarding 4.38、dark destructive 3.59 | 全部普通文本 ≥4.5:1；大字 ≥3:1；对比度矩阵 + 自动测试 |
| 字号与字阶 | 32 档（8–72）、279 次 ≤11.5px、25 处 fontSize 字面量 | 7 级语义字阶；正文 ≥14–15、辅助 ≥12、脚注 ≥11；页面只走语义入口 |
| 圆角/间距 | 圆角 25 档；间距无 token；页面边距 16/18/20 | 圆角 5–6 档、spacing 6–7 档；页面边距统一 |
| 毛玻璃 | 4 处 blur、3 个 sigma、3 个表面透明度；无回退 | glass token（sigma/alpha/highlight/fallback）+ 共享组件；同屏 ≤2 层；低端机/Web/减弱透明度回退 |
| 动效 | MotionTokens + FtMotion + OnbMotion + 90 处字面量；22/45 文件有减弱判断 | 单一 MotionTokens；补齐 disableAnimations；补动效单测 |
| 触控与反馈 | 34/27/26/36 等小目标；7 处触觉；143 raw GestureDetector | ≥44/48dp；统一按压/焦点/触觉规则 |
| 硬编码色 | 484 处（feature 300+）；feature 私有色板 | 全部走 token 或登记例外（地图/海报绘制域、Passport 纸、Onboarding 纸张、Schedule 分类色、主题预览 swatch） |
| 组件 | 设置自建控件 vs 共享组件 | 回归共享组件或补齐规格后入 core |
| 状态与测试 | 空/载入/错误分散；golden 覆盖窄；无设计约束检查 | 统一状态组件/骨架屏；golden 扩到核心屏与暗色/4 语言；加静态检查 |

---

## 4. 逐 feature 对照设计文档

| Feature | 设计文档 | 现状与主要问题 | 保留 |
|---|---|---|---|
| home | 无专门设计文档（`design-demo/home-ia-prototype.html`） | 21 处 ≤11.5px（HomeTodayBar 11、quote 9.5、strips 10、route cards 10）；`home_route_cards.dart:49-51/175-177/267` 白色渐变硬编码；`home_today_bar.dart:69-110` 小字 + 固定行；截图 `home_light/dark.png`（dark 底栏浅色）。 | 品牌标题、时令策展/编辑精选卡片、照片渐变语言 |
| explore | `explore-map-ia-redesign.md`、`explore-globe-style-spec.md`、`explore-globe-*` 计划 | 28 处 ≤11.5px（roam 卡片 9.5–11、英文名 9.5）；`roam_places_section.dart:55/129-148` 琥珀硬编码；`explore_search_capsule.dart:93-94` 关闭 34×34；地图标签/信息卡 clamp 1.3（`map_pin_card.dart:125-127`、`explore_map_shell_widgets.dart:117-119`）；`explore_map_shell.dart` 6 处硬编码时长。 | 黑白灰清透地图、缩放分级、起终点符号、3D 地球视觉（本轮不改） |
| focus_session | `focus-session-map-visual-redesign.md` | 30 处 ≤11.5px（top strip sublabel 9.5、sheet hint 11）；`focus_session_top_strip.dart:96-97` AnimatedSwitcher 400ms 无减弱；3 处玻璃 sigma 16/26 无 token；`focus_session_hud.dart:32-41` 去饱和矩阵无回退。 | 暂停去饱和、计时信息架构、结束确认安全默认 |
| settlement | PRD（无专门设计文档） | **P0 A1 主按钮不可见（截图实测）**；11 处 ≤11.5px（stats 11、encounter 10）；`settlement_poster_preview.dart:37` 硬编码遮罩；无 golden。 | 结算数据层级、海报绘制（已有 visual_baseline golden） |
| journal | `travel-journal-design.md`、`achievement-design.md`、`journal-diary-postcards-execution-plan.md` | 114 处硬编码色（passport 28、holo 19、postcard paper 14、diary_l10n 7 等）；35 处 ≤11.5px（diary 10–11.5、passport 10.5–11）；`passport_palette.dart:11/28` 对比 4.26/4.08；Passport 固定浅色为刻意决策。 | 手账/贴纸拼贴/手写/纸感/明信片翻面品牌资产；Passport 浅色纸登记例外 |
| archive | `footprint-redesign-execution-plan.md` | 12 处 ≤11.5px（heatmap 10–11、hourly 10）；`archive_palette.dart:12-35` alpha 标签色（仅装饰）；`archive_heatmap_card.dart:211/228` muted 11px。 | 统计卡/日历锚点/热力图语义标签 |
| schedule | `schedule-plan-design.md` | 61 处 ≤11.5px（8.5–11.5，最密集）；`schedule_block_tile.dart:280` 勾选宽 26；`schedule_palette.dart:25-40` 6×2 Tailwind 硬编码；`schedule_grid_parts.dart:304` `'24:00'`；5 处硬编码时长。 | 时间网格、6 色分类语义、拖拽/撤销交互 |
| settings | 无专门设计文档 | 17 处硬编码（`settings_controls.dart:286-296` 预览 swatch 可例外；其余阴影/描边）；自建控件 34×34 / 高 34 / 46×27；未选中 `inkMuted` on `bgElevated` 4.27（light）/ 3.36（dark）；6 处 ≤11.5px；`settings_rows.dart:114` 行高 60 vs 56。 | 分组结构、语言/主题预览、本地优先账户卡 |
| store | `docs/decisions/0011-free-strategy-iap.md` | 8 处 ≤11.5px（10–11）；1 处硬编码；无 golden。 | 免费策略与权益展示 |
| onboarding | `onboarding-redesign.md` | 44 处硬编码色（OnbPalette 36 + 页面 8）；`onboarding_theme.dart:117-134` 私有动效；返回 34×34、圆点 22×44；`onboarding_flow.dart:30/135` 切换无减弱；`onboarding_flow.dart:298-303` `'FOCUSTRAIL'`；10–11.5px 小字 24 处；暗色纸 `#191816` 高于 `bgSurface #131315`。 | 7 屏纸张叙事、落纸/显影/生长/呼吸动效、手写与照片显影 |
| party | `party-trek-focus-design.md` | 21 处 ≤11.5px（9.5–11.5）；21 处硬编码色（hero 白字透明度、等待厅 `#EB0A0A0B`、插画 `#111113`）；3 处硬编码时长；无 golden。 | 合影结算、邀请海报、等待厅深色氛围 |

---

## 5. 证据与附录

### 5.1 基线截图（21 张，390×844 @2x，zh，demo 数据）

目录：`docs/review/assets/ui-ux-baseline-2027-01/`

| 页面 | light | dark | 备注 |
|---|---|---|---|
| 首页 | `home_light.png` | `home_dark.png` | dark 底栏为硬编码浅色玻璃 |
| 探索 | `explore_light.png` | `explore_dark.png` | widget test 无 GPU，地球退化 2D 示意；仅壳层/控件留档 |
| 日程 | `schedule_light.png` | `schedule_dark.png` | 已注入 3 条示例日程 |
| 旅记 | `journal_light.png` | `journal_dark.png` | 默认日记视图 |
| 足迹 | `archive_light.png` | `archive_dark.png` | 默认视图 |
| 设置 | `settings_light.png` | `settings_dark.png` | overlay |
| 商店 | `store_light.png` | `store_dark.png` | overlay |
| 专注会话 | `focus_session_light.png` | `focus_session_dark.png`（+`focus_session_light2.png`） | 直接打开 `FocusSessionOverlay`，地图为 2D 退化；壳层/顶栏/底部 Sheet 可读 |
| 结算 | `settlement_light.png` | `settlement_dark.png` | **主 CTA 标签不可见（A1 证据）** |
| 引导 | `onboarding_light.png` | `onboarding_dark.png` | 首屏 |

截图限制：Flutter widget test 不加载平台视图/GPU，探索与专注会话中的地图/地球不是真机渲染；3D 地球视觉规范由 `explore-globe-style-spec.md` 与既有 golden 另行约束。截图由临时 manual 测试生成，测试文件已删除（不提交），PNG 保留作 B0 证据与后续对拍基线。

### 5.2 WCAG 对比度实测（hex 计算，含 alpha 合成）

失败项（普通文本要求 ≥4.5:1，大字 ≥3:1）：

| 前景 / 背景 | 对比度 | 判定 | 使用位置示例 |
|---|---|---|---|
| dark `inkMuted #6E6E76` / `bgElevated #1C1C20` | **3.36** | FAIL | 设置未选中分段、抬高表面辅助文字 |
| dark `inkMuted` / `bgSurface #131315` | **3.67** | FAIL | 卡片辅助文字 |
| dark `inkMuted` / `bgCanvas #0A0A0B` | **3.92** | FAIL | 页面级辅助文字 |
| Passport `lockedInk #7E7B73` / `paperSurface #FCFBF7` | **4.08** | FAIL | 成就锁定文字 |
| Passport `inkMuted #7A7469` / `canvas #F7F5F0` | **4.26** | FAIL | 成就页辅助文字 |
| light `inkMuted #6E6E76` / `bgElevated #ECECE8` | **4.27** | FAIL | 设置未选中分段 |
| Onboarding light `inkMuted #7B7365` / `paper #FAF7EF` | **4.38** | FAIL | 引导页辅助文字 |
| dark destructive fg `#F5F5F3` / `#E5484D` | **3.59** | FAIL（普通文字） | `showAppConfirm` 危险按钮 |
| light destructive fg `#111112` / `#C42B32` | **3.36** | FAIL（普通文字） | `showAppConfirm` 危险按钮 |
| light `AppButton` primary `#111112` / `#141416` | **1.03** | FAIL（不可见） | 20 处主按钮（A1） |
| dark `AppButton` primary `#F5F5F3` / `#F5F5F3` | **1.00** | FAIL（不可见） | 20 处主按钮（A1） |

通过项（节选）：

| 前景 / 背景 | 对比度 |
|---|---|
| light `inkPrimary` / `bgCanvas` | 17.44 |
| light `inkSecondary` / `bgCanvas` | 6.14 |
| light `inkSecondary` / `bgElevated` | 5.61 |
| light `inkMuted` / `bgCanvas` | 4.67 |
| light `inkMuted` / `bgSurface` | 5.05 |
| light `ctaInk` / `ctaBg` | 17.30 |
| dark `inkPrimary` / `bgCanvas` | 18.13 |
| dark `inkSecondary` / `bgCanvas` | 7.71 |
| dark `inkSecondary` / `bgElevated` | 6.62 |
| dark `ctaInk` / `ctaBg` | 18.13 |
| light `success/warning/danger` on `bgCanvas` | 5.65 / 5.32 / 5.82 |
| dark `success/warning/danger` on `bgCanvas` | 10.49 / 10.33 / 9.16 |
| Onboarding dark `inkMuted` / `paper` | 4.98 |
| Passport `accent` / `canvas` | 4.59 |
| 底栏墨色 `#0B0B0C` / 浅色玻璃合成 | 19.28（light）/ 10.77（dark，但视觉冲突见 V1） |

### 5.3 复现与统计口径

- 颜色/时长/字号/圆角统计基于 `focustrail_flutter/lib/` 非生成物（排除 `lib/l10n/generated/**`、`*.g.dart`、`test/golden/goldens/**`）；`Color(0x` 统计排除 `design_tokens.dart`；字号统计按 `AppTextStyles.(sans|editorial|mono)(` 后 220 字符内的 `size:` 匹配，并单独统计 `fontSize:` 字面量。
- 对比度按 WCAG 2.1 相对亮度公式计算；半透明背景先与 `bgCanvas` 合成，半透明前景先与背景合成。
- 截图采集：Flutter 3.47.9 / Windows，390×844 逻辑分辨率、DPR 1、`RepaintBoundary.toImage(pixelRatio: 2)` 输出 PNG；字体加载 PlusJakartaSans/NotoSansSC/TC/JP/NotoSerifSC/PlayfairDisplay/JetBrainsMono；locale 固定 zh；时间 2026-12-08 10:30。
- 文档链接检查：`node tools/check_docs_links.mjs`。

---

## 6. 验收与后续建议

### 6.1 B0 验收对照

| 验收项 | 结果 |
|---|---|
| 设计资产盘点（tokens / 字体 / 组件 / 硬编码色值字号时长） | 完成，见 §1 |
| 四维现状审查（视觉一致性 / 排版 / 交互 / 动效） | 完成，见 §2.1–2.4 |
| a11y 与 4 语言基线 | 完成，见 §2.5–2.6 与 §5.2 |
| 核心页面 light/dark 截图留档 | 完成，21 张见 §5.1 |
| 对照各 feature 设计文档 | 完成，见 §4 |
| 问题有截图或代码证据与级别 | 完成（P0×3、P1×11、P2×18、P3×6） |
| `node tools/check_docs_links.mjs` | 通过（见交付记录） |
| 不改 `lib/` / golden / `web/` / `server/` | 遵守（仅文档 + 截图 + 进度记录） |

### 6.2 给 B1/B2 的优先建议

1. **B1 方向文档直接回应 A1/A2/I1/T1**：把“可读性优先”落成硬指标——普通文本 ≥4.5:1、最小字号 ≥11（正文 14–15）、触控 ≥44dp、主按钮前景必须使用 CTA ink；在「不做什么」中明确不再新增 <11px 文本与 <44dp 热区。
2. **B2 设计系统先定 5 个 token 组**：语义字阶（7 级）、色彩/对比度矩阵（含 muted 校准与 danger/success 单一来源）、圆角/间距尺度、毛玻璃 token（sigma/alpha/highlight/fallback）、动效 token（单一 MotionTokens + 减弱动效）。
3. **A1 是独立于风格的 P0 代码缺陷**：建议在进入 B4 前先作为 hotfix 修掉（`AppButton` 按 variant 取前景色 + 对比度单测 + settlement/出发向导 golden），否则 P2 铺开时所有主 CTA 都会持续不可见。
4. **例外登记**：Passport 固定浅色纸、地图/海报绘制域、主题预览 swatch 在 B2 明确写为品牌例外；BottomNav 浅色玻璃、Onboarding 自建色板不建议继续作为例外（属于可统一项）。
5. **测试固化**：B5 前补可复用的 manual 截图脚本；B4 起补 light/dark golden 与对比度/触控尺寸测试，避免 A1 类问题再次漏网。
