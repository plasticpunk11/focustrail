# FocusTrail UI/UX 全局壳层交付记录（B6 · 2027-01）

> 批次：P2 · B6 全局壳层（`app_shell` / `BottomNav` / `OverlayStage` / Sheet / Confirm / Toast / Tab 转场 / 根级玻璃回退）  
> 日期：2027-01-02  
> 依据：[UI/UX 改版执行计划](../ui-ux-redesign-execution-plan.md)、[design.md](../design.md) v1.3、[B0 基线报告](ui-ux-baseline-2027-01.md)、[B5 试点对拍记录](ui-ux-pilot-2027-01.md)  
> 范围：`focustrail_flutter/` 的全局壳层与共享浮层；不改 `web/`、`server/`，不替换原生 `TrailMap` 引擎，不动各 feature 页面主体（B7–B17 继续铺开）  
> 截图证据：`docs/review/assets/ui-ux-shell-2027-01/`（10 张）  
> 新 golden：`focustrail_flutter/test/golden/goldens/shell_nav_{light,dark}.png`（2 张）；更新既有 golden：`schedule_editor.png`

---

## 0. 结论摘要

**B6 全局壳层已完成并通过自动化验证；G2 人工走查清单仍保留给用户复核，B6 按用户「执行下一步」发令先行。**

- 底栏：托盘统一走共享 `GlassSurface(glass.regular)`，light / dark 两套 token 派生填充、描边、高光与阴影；暗色不再复用浅色玻璃（关闭 B0 V1）；选中胶囊 / 图标 / 文字 / 墨点 / 角标全部走语义 token；非激活图标 ≥0.80；角标 11px + 数量并入语义标签；标签按 E6 钳制 1.3×；`hidden` 时不可点击 / 不可聚焦 / 语义排除。
- 浮层：`AppSheet` 顶部表面统一 `glass.thick`（含 `solid` 回退），顶部圆角 24、grabber 36×4、底部安全区由内容容器处理；`showAppConfirm` 统一 `surface.default` / `radius.lg` / `surface.scrim` / `title` + `body` 字阶与初始焦点取消；`AppToastHost` 替换 ShadSonner 为统一 `glass.thick` Toast（最大宽 360、2.8s 自动消失、`liveRegion`、destructive 图标、防连击、浮在底栏上方）。
- Tab 转场：新页叠在旧页之上 180ms 线性淡入 + 8dp 上移（`easeOutStrong`），旧页保持不透明让合成恒为 1，完成后 `Offstage` 保留状态；减弱动效 120ms 淡入、不位移。
- 根级材质回退：`FocusTrailApp` 挂载 `GlassQualityScope` 与 `reduceTransparencyProvider` / `lowEndDeviceProvider`；Web / 高对比 / 减弱透明度 / 低端机统一走 `solid` 回退（无 `BackdropFilter`）。
- 返回与安全区：覆盖层遮罩使用语义 `surface.scrim`（暗色 62%）；iOS 全屏下钻层新增左边缘右滑返回（24dp 边缘条、跟手、1/3 行程或 700dp/s 关闭、未达阈值回弹），Android 不启用边缘手势、继续走系统返回键 / `PopScope`。
- 自动化：`ui_ux_shell_test` 10 项、更新后的 `bottom_nav_test` / `bottom_nav_math_test` / `tab_branch_container_test` / `overlay_stage_test` 通过；golden 全量（含新 2 张底栏 golden）通过；manual 截图 10/10 通过；`dart analyze` 相关文件 0 issue。
- 未覆盖：真机帧时间 / 低端机与 Web 预览实测（B21 / B23）；TalkBack / VoiceOver 与 iOS 边缘返回真机走查（B20 / B22）；低端机自动判定与设置页「减弱透明度」开关（B16 / B21）。

---

## 1. 改动清单

### 1.1 壳层与导航

- `lib/core/widgets/bottom_nav.dart`：`_GlassTray` 改用 `GlassSurface(variant: regular, borderRadius: pill, showShadow: true)`；删除自绘 `BackdropFilter`、硬编码白色玻璃 / 墨色 / 阴影 / 描边；选中胶囊 `state.selected`、图标 / 文字 / 墨点 `text.primary`；图标 pop 280ms `easeSpring`（`MotionTokens.iconPop`）；标签 `AppTextStyles.label`；角标 11px `overlay.badge` / `action.destructiveInk`、最小 16×16；角标数并入语义标签；`hidden` 增加 `ExcludeFocus` / `ExcludeSemantics`；标签文本缩放按 E6 上限 1.3×。
- `lib/core/widgets/bottom_nav_math.dart`：非激活图标不透明度 0.64 → 0.80（交互态 0.85 → 0.92），满足 `glass.regular` 非激活 ≥0.80。
- `lib/core/theme/motion_tokens.dart`：新增 `tabRise = 8`、`iconPop = 280ms`。
- `lib/app/tab_branch_container.dart`：重写 Tab 转场为「新页上层交叉淡入 + 8dp 上移，旧页置底保持不透明」；退场完成后旧页 `Offstage` 不卸载，保留各 Tab 状态；减弱动效 120ms 淡入、无位移；快速连续切换以最后一次为准且不叠加。
- `lib/app/overlay_stage.dart`：面板遮罩改用 `surface.scrim`（暗色 62%）；iOS `drill` 顶层新增 `_EdgeSwipeBack` 边缘右滑返回（RTL 镜像到右边缘）。
- `lib/shared/overlay/overlay_motion.dart`：新增 `enableEdgeSwipeBack`（仅 iOS 原生）。
- `lib/app/app.dart`：新增 `reduceTransparencyProvider` / `lowEndDeviceProvider`（默认 false；B16 接设置），根级挂载 `GlassQualityScope` 与 `AppToastHost`。
- `lib/app/app_frame.dart`、`lib/app/scaffolding/app_scaffold.dart`、`lib/core/widgets/fullscreen_page.dart`：画布 / 描边 / 文字色收敛到语义 token（`surface.canvas`、`border.hairline`、`text.primary`、`text.muted`）。

### 1.2 浮层与反馈

- `lib/core/widgets/app_sheet.dart`：ShadSheet 透明底 + `GlassSurface(glass.thick, radius.lg, shadow.glass)` 顶部表面；`useSafeArea: false` 让玻璃延伸到屏幕底边；`AppSheet` 内容底部按 `max(原 padding, 安全区 + 16)` 留白；`AppSheetFrame` 用 `SafeArea(top: false)`；grabber 颜色走 `text.muted`；统一 36×4。
- `lib/features/explore/ui/widgets/explore_filter_sheet.dart`：修复 `showAppSheet` 内再返回 `AppSheet` 的双层 grabber / 双层滚动。
- `lib/core/overlay/app_confirm.dart`：`surface.default` + `radius.lg` 24 + `border.hairline` + `shadow.md`；遮罩 `surface.scrim`；标题 `title`、说明 `body`；动效走 `MotionTokens`（减弱动效只淡入不缩放）；初始焦点取消、`barrierLabel` 取取消文案、A1 危险按钮前景沿用 B4 修复。
- `lib/core/feedback/toast.dart`：移除 ShadSonner 依赖，新增根级 `AppToastHost` / `AppToastHostState`；Toast 统一 `GlassSurface(glass.thick, radius.sm)`、最大宽 360、2.8s 自动消失、`liveRegion`、destructive 用 `triangleAlert` + `status.danger`、最多 3 条、同一文案 1.5s 去重、定位在底栏占位上方并随键盘上移；关闭覆盖层后仍可见。

### 1.3 测试与证据

- 新增：`test/features/ui_ux_shell_test.dart`（10 项：底栏 light/dark 玻璃与 token、solid 回退、根级 provider 回退、角标与语义、E6 钳制、hidden 语义；Sheet 玻璃与回退；Confirm 规格与焦点；Toast 玻璃 / 宽度 / liveRegion / 去重 / 自动消失 / destructive）。
- 新增：`test/golden/shell_nav_golden_test.dart`（2 张底栏玻璃 golden）；`test/manual/ui_ux_shell_screenshots_test.dart`（10 张截图）。
- 更新：`test/core/widgets/bottom_nav_test.dart`（语义 token 选中底 / 图标色 / 圆角 / IgnorePointer 定位）、`test/core/widgets/bottom_nav_math_test.dart`（非激活 ≥0.80）、`test/app/tab_branch_container_test.dart`（新交叉淡入 + 8dp 上移规格）、`test/app/overlay_stage_test.dart`（iOS 边缘右滑 / Android 不启用）、`test/features/settlement/settlement_view_test.dart`（注释更新为 AppToastHost）、`test/features/ui_ux_pilot_test.dart`（专注页玻璃层数断言限定在 `FocusSessionView` 子树内，避免把 B6 底栏玻璃计入专注页 2 层）。
- 更新 golden：`test/golden/goldens/schedule_editor.png`——`AppSheet` 顶部改为 `glass.thick` 表面后，`ScheduleEditorSheet` 捕获包含玻璃表面与描边，尺寸 390×800 → 390×802；仅此 1 张既有 golden 变化。

---

## 2. 自动化验证记录

| 检查 | 命令 / 文件 | 结果 |
|---|---|---|
| 壳层单元 / Widget 测试 | `flutter test --no-pub test/features/ui_ux_shell_test.dart` | 10/10 通过 |
| 底栏回归 | `flutter test --no-pub test/core/widgets/bottom_nav_test.dart test/core/widgets/bottom_nav_math_test.dart` | 通过（含 320dp / DPR2/3 / 200% 不溢出 / 语义） |
| Tab 转场 | `flutter test --no-pub test/app/tab_branch_container_test.dart` | 5/5 通过（交叉淡入 + 8dp、合成恒为 1、快速切换、状态保留、减弱动效） |
| 覆盖层舞台 | `flutter test --no-pub test/app/overlay_stage_test.dart` | 通过（含新增 iOS 边缘右滑 / Android 不启用） |
| 导航 / 结算 / 探索流程 | `flutter test --no-pub test/features/navigation_test.dart test/features/settlement/settlement_view_test.dart test/features/explore/explore_flow_test.dart` | 通过 |
| 试点 / 设置 / 日程 / 商店 / 引导回归（批次 1） | `flutter test --no-pub test/features/ui_ux_shell_test.dart test/features/settings/settings_test.dart test/features/schedule/schedule_editor_test.dart test/features/schedule/schedule_sheets_test.dart test/features/schedule/schedule_fullscreen_test.dart test/features/store/store_test.dart test/features/onboarding_flow_test.dart` | 28/28 通过 |
| 社交 / 成就 / 存档 / 多语言 / 溢出回归（批次 2） | `flutter test --no-pub test/features/party/party_flow_test.dart test/features/journal/journal_achievements_flow_test.dart test/features/archive/archive_test.dart test/features/main_flow_i18n_test.dart test/features/i18n_overflow_test.dart test/features/ui_ux_pilot_test.dart test/features/pilot_overflow_test.dart test/features/home/home_i18n_test.dart` | 首跑 45/46，唯一失败为 `ui_ux_pilot_test` 将 B6 底栏玻璃计入专注页玻璃层数；断言限定 `FocusSessionView` 子树后 `ui_ux_pilot_test.dart` 4/4 通过，其余 42 项首跑通过 |
| Golden 全量 | `flutter test --no-pub --tags golden` | 27/27 通过（新 2 张底栏 golden + 更新后的 `schedule_editor.png`） |
| 截图工具 | `flutter test --no-pub --tags manual test/manual/ui_ux_shell_screenshots_test.dart` | 10/10 通过 |
| 静态分析 | `dart analyze`（改动 lib + 测试文件） | 0 issue |
| 文档链接 | `node tools/check_docs_links.mjs` | 通过：扫描 158 个文件，517 个相对链接，0 断链（历史/已知断链放行 14 个） |

### 2.1 截图证据（`docs/review/assets/ui-ux-shell-2027-01/`）

| 文件 | 内容 |
|---|---|
| `nav_light.png` / `nav_dark.png` | 首页 + 底栏玻璃（light / dark）；暗色托盘由 dark token 派生，非浅色玻璃 |
| `nav_en_200.png` | en + 200%：底栏标签按 E6 钳制 1.3×，图标 + 完整语义标签可用 |
| `nav_reduce_transparency.png` | 根级减弱透明度：底栏走 `surface.default` 纯色回退，无模糊 |
| `sheet_light.png` / `sheet_dark.png` | `ExploreFilterSheet`：`glass.thick` 顶部表面 + grabber + 遮罩 |
| `confirm_light.png` / `confirm_dark.png` | `showAppConfirm` destructive：`surface.default`、初始焦点取消、危险按钮前景 |
| `toast_light.png` / `toast_dark.png` | 根级 Toast：`glass.thick`、位于底栏上方、`liveRegion` |

### 2.2 对比度 / 触控 / 安全区 / 动效

- 对比度：沿用 B4 `contrast_matrix_test` 全矩阵（`glass.regular` / `glass.thick` / `glass.clear` 最坏背景）；底栏文字 / 图标使用 `text.primary`（非激活 ≥0.80），角标 `action.destructiveInk` on `overlay.badge` 5.28 / 5.06:1；Sheet / Toast 使用 `glass.thick`，允许 `primary` / `secondary` / `muted`。
- 触控：底栏每项高 56 / 托盘 70、宽度 ≥48；Toast 不参与命中测试；Sheet grabber 与关闭按钮沿用 ShadSheet 拖动 / 遮罩 / 返回键；Confirm 按钮 48dp（`AppButton`）。
- 安全区：底栏 70 + max(安全区, 16)；Sheet 玻璃延伸至底边、内容底部按安全区留白；`AppSheetFrame` 底部 `SafeArea`；Toast 底部按底栏占位 + 键盘 inset 上移。
- 焦点：`hidden` 底栏 `ExcludeFocus` / `ExcludeSemantics`；Confirm 初始焦点取消；覆盖层关闭后焦点恢复（既有 `overlay_stage_test`）。
- 动效：Tab 交叉淡入 / 8dp 上移（180ms，reduce 120ms 淡入）；底栏胶囊 220ms、图标 pop 280ms `easeSpring`（reduce 直接终态）；Sheet 320 / 220ms；Toast 180 / 120ms；Confirm 160 / 120ms；iOS 边缘右滑跟手可取消；`disableAnimations` 下均退化为淡入 / 终态。
- 玻璃层数：首页 / 普通页面 1 层（BottomNav）；Sheet 打开时 Sheet 1 层 + 底栏 1 层 = 2 层；Sheet 内容卡片保持不透明；专注页 2 层（B5 已验证）。

---

## 3. B0 问题关闭表（B6 范围）

| B0 ID | 级别 | 问题 | B6 关闭情况 | 证据 |
|---|---|---|---|---|
| **V1** | P1 | 暗色底栏硬编码浅色玻璃 + 墨色 | **已关闭**：`GlassSurface(glass.regular)` 按 light / dark token 派生填充 / 描边 / 高光 / 阴影；图标 / 文字 / 墨点走 `text.primary`；暗色不再复用浅色玻璃 | `ui_ux_shell_test` light/dark 断言；`nav_light.png` / `nav_dark.png`；`shell_nav_{light,dark}.png` |
| **V7** | P2 | 毛玻璃无 token / 共享组件 / 回退（壳层部分） | **已关闭（壳层）**：底栏 / Sheet / Toast / Confirm 全部统一走 `GlassSurface` + `GlassTokens`；同屏 ≤2 层；页面内其余硬编码留 B7–B17 | `ui_ux_shell_test`、`glass_surface_test`、`sheet_*` / `toast_*` 截图 |
| **M5** | P2 | 毛玻璃性能与回退缺失（根级回退部分） | **已关闭（回退开关）**：根级 `GlassQualityScope` + `reduceTransparencyProvider` / `lowEndDeviceProvider`；Web（`kIsWeb`）/ 高对比 / 减弱透明度 / 低端机统一 `solid` 回退；真机帧时间与自动低端机判定留 B21 / B23 | `ui_ux_shell_test` 根级 / 高对比 / 减弱透明度回退；`nav_reduce_transparency.png` |
| **I1** | P0 | 触控目标 <44dp（底栏角标 8px 部分） | **已关闭（底栏）**：角标字号 8 → 11、最小 16×16；底栏项高 56 / 托盘 70 维持 ≥44；其余自建控件按批次关闭 | `ui_ux_shell_test` 角标断言；`bottom_nav_test` |
| **Q1** | P1 | Golden 覆盖不足（壳层部分） | **已补充**：新增 2 张底栏 light/dark golden；`schedule_editor` 按预期更新 | `shell_nav_golden_test`、`goldens/shell_nav_*.png` |
| **A1** | P0 | 主按钮 / 危险按钮前景 | 沿用 B4 修复：`AppConfirm` 使用 `AppButton` primary / destructive，确认框危险按钮前景达标 | `app_button_test`、`confirm_*` 截图 |
| **E6** | 例外 | 底栏标签文本缩放上限 1.3× | **已实现**：标签 `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`；完整语义标签始终可用 | `ui_ux_shell_test` E6 断言；`nav_en_200.png` |

> 未在 B6 范围内关闭的 B0 项（V2 Onboarding、V3 其余页面硬编码、M1/M2 全量动效、I3 其他自建控件等）保留在 B7–B24 批次。

---

## 4. 设计系统同步

- `docs/design.md` 升至 **v1.3**（兼容新增实现记录）：新增 `MotionTokens.tabRise` / `iconPop` 落地说明；根级 `GlassQualityScope` + `reduceTransparencyProvider` / `lowEndDeviceProvider` 挂载记录；组件表备注 B6 已完成底栏 / Sheet / Toast / Confirm 统一。
- 未新增语义色 token、未改 `DesignTokens` 9 项与 web CSS 契约、未改字体。
- 例外 E6 已按规范实现；无新增例外。

---

## 5. 遗留与未验证

- 真机 / 低端机 / Web 预览的玻璃帧时间与 p95 未实测（B21 / B23）；Web 预览走 `kIsWeb` → `solid` 回退，需在 Web 预览确认纯色托盘观感。
- TalkBack / VoiceOver 实机走查与 iOS 边缘右滑真机手感留 B20 / B22；当前仅 widget 测试验证进度跟手与阈值。
- `lowEndDeviceProvider` 目前默认 false，低端机自动判定与设置页「减弱透明度」开关在 B16 / B21 接入。
- en 200% 下底栏选中标签在 390dp 窄槽内仍会视觉截断（E6 已登记：图标 + 完整语义标签可用）；如 G2 认为不可接受，可在 B7/B18 进一步改为高缩放仅显示图标。
- G2 人工走查清单（[ui-ux-pilot-2027-01.md](ui-ux-pilot-2027-01.md) §7）已于 2027-01-01 由用户签收；B5 已合并 PR #21。
- 本机低内存环境未跑全量非 golden 测试 / analyze，由推送后的 GitHub Actions `flutter-ci.yml` 兜底；本地已验证改动相关测试、golden 全量与 manual 截图。

---

## 6. 回滚

- 单批提交 / PR；回滚即恢复 `bottom_nav.dart`、`app_sheet.dart`、`toast.dart`、`app_confirm.dart`、`tab_branch_container.dart`、`overlay_stage.dart`、`app.dart` 等壳层改动，并恢复 `schedule_editor.png` 与删除 `shell_nav_*` golden / 截图 / 测试；不影响 B4/B5 与各 feature。

---

## 7. B6 壳层补充（PR #22）

在 PR #23 的 B6 实现之上补充覆盖层/引导的焦点与返回一致性：

- `lib/app/app_shell.dart`：覆盖层或引导可见时，底层 Tab 壳与底栏同时 `IgnorePointer` / `ExcludeSemantics` / `ExcludeFocus`（inert），并隐藏底栏；`OverlayPresentationScope.isEmpty` 计入引导显示状态；新增 `CallbackShortcuts` 处理 Esc：有覆盖层时关闭最顶层，无覆盖层且课表全屏时退出全屏。
- `lib/app/onboarding_host.dart`：不可见时 `ExcludeSemantics` / `ExcludeFocus`，避免退场淡出期间读屏或焦点落到引导内容。
- `test/features/navigation_test.dart`：新增「覆盖层打开时底层 Tab 与底栏 inert（不可点 / 不可聚焦 / 无读屏）」回归，关闭后焦点排除恢复。

验证：`test/features/navigation_test.dart` 6/6 通过；`flutter analyze --no-pub` 0 issue；`dart run tool/check_layers.dart` 通过；`node tools/check_docs_links.mjs` 通过；`node tool/run_gates.mjs --smoke` 通过。该补充不改变 PR #23 的底栏 / Sheet / Toast / Tab 转场实现与既有 golden。
