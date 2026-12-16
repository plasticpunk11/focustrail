# FocusTrail 页面切换动效设计方案

> 范围：`focustrail_flutter`（iOS / Android / Flutter Web 预览）与 `web/`（Next.js 上线网页版，按本文对拍）
> 方法来源：`emilkowalski/skills`（本地 `.agents/skills/`，lock 于 commit `8660ace`）
> 状态：设计方案 v1.2（2026-12-16）；P0 / P1 / P2 已落地，P3 保留真机验证与 W-5 Web 对拍（见 §8）；v1（2026-12-15）的误判与漏判已在 v1.1 修正（见 §12）
> 取代：`docs/navigation-motion-spec.md`（v3，已删除；其中仍有效的结论已并入本文）

---

## 0. 结论先行

**页面切换动效不是「给每个页面加一个入场」，而是给两页之间的关系选一种运动语法。**

全量盘点后，FocusTrail 的页面关系只有六种。同样是「全屏覆盖层」，关系不同，运动就不同：

| 关系 | 覆盖的页面 | 运动语法 | 时长 | 现状 |
| --- | --- | --- | --- | --- |
| **同级** | 5 个主 Tab | 新页以不透明底层立即就位、旧页在上层淡出，无位移；唯一位移是底栏胶囊 | 旧页淡出 180ms（减弱 120） | 已落地（v1.1 修亮度塌陷） |
| **层级下钻** | `RouteDetail`、`TrekReport`、`Store`、`Settings` | 新层自右推入，下层视差后退 30% | iOS 320 / 260ms；Android 450ms FadeForwards | **缺口：硬切** |
| **底部面板** | `DepartureConfig`、`PartyCreate`；`showAppSheet` | 面板自底升起；scrim 淡入 | 320 / 220ms | 覆盖层缺口；Sheet 已落地 |
| **沉浸任务** | 进入：`FocusSession`、`PartyWaiting`、`JournalStudio`；收束：`Settlement`、`PartySettle` | 进入：自底升起，下层静止；收束：旧任务静止被覆盖，结果层淡入 + 24dp 上移 | 进入 340 / 260ms；收束 320 / 180ms | Studio 已落地；覆盖层全部硬切 |
| **同容器换内容** | 手记分段、全屏课表、引用轮换、撤销条、配置步骤… | ≤12dp 方向位移 / 淡入；旧内容更快退出 | 100 / 160ms | 大部分已落地；手记分段仍硬切 |
| **轻覆盖** | 确认框、Toast、气泡 | `scale 0.96 → 1` + 淡入 | 160 / 120ms | 沿用 shadcn 默认，待核对 |

会推翻或确立现状的九个判断：

1. **最大缺口不在 Tab，而在覆盖层栈。** `OverlayHost`（`lib/app/overlay_host.dart:21-37`）直接 `Stack` 渲染 10 类 `AppOverlay`，状态一变就硬切出现 / 消失。v3 覆盖了 Tab、页内、创作台、全屏课表与 Sheet，没有覆盖覆盖层栈这条。
2. **覆盖层不是路由，不能直接用 go_router / Material 的 `PageTransitionsBuilder`。** 单一导航源（`OverlayController` 栈，`lib/core/overlay/overlay_controller.dart`）必须保留；转场要做在 `OverlayHost` 里的「舞台」：记录每层的进入 / 退出 / 被覆盖状态，保留退出帧直到动画结束，并处理同帧 `close + open` 的替换式跳转（如 `DepartureConfig → FocusSession` 一帧关 2 层开 1 层，`departure_config_sheet.dart:210-215`）。
3. **同一个「全屏覆盖层」不该都横推。** 路线详情 / 设置 / 商店 / 报告 = 层级下钻（右推）；专注中 / 结伴等待 = 沉浸任务（纵升）；出发配置 / 结伴创建是贴底圆角面板（`departure_config_sheet.dart:236-256`、`party_create_sheet.dart:93-110`）= 底部面板（托盘升起）；结算 / 合影结算是任务收束（覆盖淡入），不是「再升起一层」。
4. **替换式跳转里，被新层完全盖住的旧层不播退场。** 专注中 340ms 自底升起时，被同时关掉的出发配置 / 详情保持静止、被逐帧覆盖，340ms 后卸载。两层朝不同方向运动是「过场动画」，不是「进入任务」。
5. **层级下钻需要 30% 下层视差，否则读起来像横幅而不是下一页。** 下层可能是 Tab 壳（`AppShell` 的 body + `BottomNav`），也可能是覆盖层栈里的下一层（`RouteDetail` 上开 `Store`）。栈内层由舞台平移，Tab 壳由 `AppShell` 按同一个 drill 进度平移；不压暗。
6. **`RouteDetail` 自带的 1100ms 入场（`route_detail_sheet.dart:66-80`）会与容器转场叠加。** 「一个容器只有一次入场」：容器 320ms 推入时，照片与标题不再二次入场；v1.1 定案把编辑式入场压进容器窗口（照片 0–320ms、标题 80–240ms），删除独立 1100ms 控制器（§5.2、§10 #14）。
7. **手记「手账本 / 成就护照」仍是硬切**（`journal_page.dart:211-243`，`_section` 直接 `setState` + 条件渲染），是有序分段，按同容器方向切换补 100 / 160ms。
8. **Android 覆盖层没有预测性返回，这是架构取舍，不用动画弥补。** 保留 `PopScope` 返回先退栈（`app_shell.dart:50-67`）；不为「预测性返回预览」把覆盖层迁成路由（会破坏单一导航源与状态保活）。Android 的下钻语法跟系统 `FadeForwards`（450ms，`FadeForwardsPageTransitionsBuilder`），iOS 跟 Cupertino 横推并压到 320 / 260ms。v1.1 补充：自建舞台的架构备选（Navigator pages 投影）与明确接受的损失写入 §7.6 决策记录。
9. **「已落地」的 Tab 交叉淡入有合成不透明度塌陷（v1.1 修正）。** 旧实现两页同时渐隐 / 渐显（旧 90ms→0、新 180ms 0→1），t=90ms 时合成不透明度 `1 − (1−0)(1−0.5) = 0.5`，每切一次都闪出画布底色；改为新页不透明置底、旧页在上层 180ms 淡出，合成恒为 1。

---

## 1. 现状盘点（2026-12-15）

### 1.1 一级页面（Tab）

| 场景 | 现状 | 位置 | 判断 |
| --- | --- | --- | --- |
| 5 Tab 切换 | 旧实现：旧页 90ms 线性淡出、新页 180ms 线性淡入，合成不透明度中途跌到 ~50%（闪底色）。**P0 已改为揭示式**：当前页不透明置底立即就位，旧页作上层残影 180ms 线性淡出后 `Offstage`；`animateTo(0)` 从当前值重定向；非活动层 `Offstage` + `TickerMode(false)` | `app/tab_branch_container.dart` | 保留（已修复） |
| 底栏胶囊 / 选中文字 | 单控制器 180ms `easeOutStrong` + `selectionClick()`；按压 0.97 | `core/widgets/bottom_nav.dart` | 保留 |
| 减少动效 | 旧页 120ms 线性淡出（位移 0） | `tab_branch_container.dart` | 已落地（P0） |

### 1.2 二级页面：全屏覆盖层栈（`OverlayHost`）

所有「二级页面」不是路由，而是 `overlayControllerProvider` 里的一个有序栈；`PopScope` 让系统返回先 `closeTop()`；`OverlayHost` 直接 `Stack` 渲染 `layers`，**没有任何入场 / 退场动画，是硬切**。「二级页面」之间可叠加（如 `RouteDetail` 上再开 `Store`），开口 API 有 `open` / `close` / `closeTop` / `closeIfContains<T>` / `closeAll`。

| `AppOverlay` | 宿主视图 | 形态 | 从哪里打开 | 现状 |
| --- | --- | --- | --- | --- |
| `RouteDetailOverlay` | `RouteDetailSheet` | 全屏；页内有 1100ms 照片 / 标题入场 | Home、Explore、Archive 路线卡 | 硬切 + 页内 1100ms 入场 |
| `DepartureConfigOverlay` | `DepartureConfigSheet` | 贴底圆角面板，70% 屏高 + 透明遮罩热区（点遮罩关闭） | `RouteDetail`（294 / 310 附近）、Archive（83） | 硬切 |
| `PartyCreateOverlay` | `PartyCreateSheet` | 贴底圆角面板，80% 屏高 + 透明遮罩热区 | `DepartureConfig`（400）、Home（169）、`PartyWaiting` / `PartySettle` 返回 | 硬切 |
| `FocusSessionOverlay` | `FocusSessionView` | 全屏沉浸：`bgCanvas` + 3D WebView / `TrailMap` + 计时 | `DepartureConfig`（215）、Home 快照恢复、`PartyWaiting` | 硬切 |
| `PartyWaitingOverlay` | `PartyWaitingView` | 全屏 | `PartyCreate`（76） | 硬切 |
| `SettlementOverlay` | `SettlementView` | 全屏结果海报 | `FocusSessionController`（486） | 硬切 |
| `PartySettleOverlay` | `PartySettleView` | 全屏合影结算 | `FocusSessionController`（483） | 硬切 |
| `TrekReportOverlay` | `TrekReportView`（`FullscreenPage`） | 全屏报告 | 当前无 `open` 调用点（宿主已注册） | 硬切 |
| `StoreOverlay` | `StoreView`（`FullscreenPage`，山野商店） | 全屏 | `RouteDetail`（236 / 281） | 硬切 |
| `SettingsOverlay` | `SettingsView` | 全屏设置 | Home 品牌栏（121） | 硬切 |

栈外还有两类二级页面：

- `JournalStudioPage`：根 Navigator `push`，纵向模态 340 / 260ms `easeDrawer`（已落地，`journal_studio_page.dart:27-58`）。
- `OnboardingFlow`：`hasSeenOnboarding == false` 时由 `AppShell` 直接挂载（`app_shell.dart:92`），内部页面已有 300ms 交叉淡入 / 上移；**容器本身没有入场 / 退场**，完成时硬切露出下层。

**同帧发生的组合跳转（舞台必须正确处理）**：

```
Home / Explore / Archive ─open─▶ RouteDetail ─open─▶ DepartureConfig ─close×2 + open─▶ FocusSession ─close + open─▶ Settlement
                                             ├─open─▶ Store ─close─▶ RouteDetail
                                             └─open─▶ PartyCreate ─close×2 + open─▶ PartyWaiting ─close×2 + open─▶ FocusSession(isParty) ─close + open─▶ PartySettle
Home ─open─▶ Settings ｜ Home ─open─▶ PartyCreate ｜ Home ─open─▶ FocusSession（快照恢复）
Archive ─open─▶ DepartureConfig（直接进入专注配置）
PartyWaiting / PartySettle ─close + open─▶ PartyCreate（返回创建）
Store ─close + open─▶ RouteDetail（从商店进路线）
Settlement ─close + open─▶ DepartureConfig（再走一次）
```

要点：`close + open` 同帧出现是常态，不是边缘情况；`open()` 对同 `runtimeType` 还有「先删旧实例再追加到栈顶」的单例语义（`overlay_controller.dart:110-117`）。`notification_bootstrap.dart:103` 会 `closeAll()`。

### 1.3 底部 Sheet、确认框、Toast

| 场景 | 现状 | 位置 | 判断 |
| --- | --- | --- | --- |
| `showAppSheet` / `showAppSheetFrame` | shadcn `showShadSheet`：`SlideEffect` 320 / 220ms `easeDrawer`，barrier `0xB3000000`，拖动关闭由 ShadSheet 提供 | `core/widgets/app_sheet.dart:64-80` | 时长曲线已落地；拖拽速度接管、中途反向未验证（P3） |
| 确认框 | `showShadDialog`（alert）默认动画 | `core/overlay/app_confirm.dart:26` | 按轻覆盖规范核对（§5.6） |
| Toast | `ShadSonner` 默认 | `core/feedback/toast.dart:17` | 沿用，不另做第二套 |

**v1.1 修正（scrim 误判）**：栈内面板（`DepartureConfig` / `PartyCreate`）的遮罩是 `Color(0x00000000)` 全屏热区——拦点击但不压暗；`showAppSheet` 却是 `0xB3000000`（70% 黑）。同一种「底部面板」关系有两套模态表达，而且透明热区是错误的可供性（背景看起来仍可操作）。决策见 §10 #13：统一 `scrimColor = Color(0x52000000)`（32% 黑）+ 200ms 线性淡入，两处收口（P2 落地，需把遮罩从面板容器拆出，使其不随面板位移）。

### 1.4 页内同容器切换

| 场景 | 现状 | 位置 | 判断 |
| --- | --- | --- | --- |
| 全屏课表 | 复用 `fullscreen` 状态就地展开；底栏 200ms 让位；撤销条 260ms 归位 | `schedule_view.dart:126-136`、`app_shell.dart` | 已落地 |
| 首页引用轮换 / 撤销条 | `ViewSwap` 160 / 100ms；撤销条另加 `AnimatedPositioned` 260ms | `view_swap.dart`、`home_quote_achieve.dart`、`schedule_undo_bar.dart` | 已落地 |
| 手记「手账本 / 成就护照」 | `_section` 直接 `setState`，条件渲染，**硬切** | `journal_page.dart:211-243` | **缺口**（§5.5） |
| 出发配置步骤（计时 / 标签） | `AnimatedSwitcher` 240ms，`easeOutCubic` / `easeInCubic`，横向 4% | `departure_config_sheet.dart:308-322` | 收敛到 160 / 100ms + `easeOutStrong` |
| 探索搜索面板 | `if (state.searchOpen) Positioned.fill(ExploreSearchPanel())`，无入场 | `explore_view.dart:211-212` | 缺口：顶部 −8dp + 淡入 180ms |
| 探索 chrome 让位 | 拖动地图后隐藏底栏与控件，1.2s 后恢复 | `explore_view.dart:232` | 保持语义，时长按 `MotionTokens.chrome` 200ms |
| 分段控件（joined） | 逐段变底色 120ms，不做滑动胶囊 | `app_segmented_control.dart` | 保留 |

### 1.5 Web（Next.js 16，`web/`）

- 路由是整页导航：`/`、`/explore`、`/routes/[id]`、`/experience`、`/app/explore`、`/app/routes/[id]`、`/app/focus/[id]`、`/app/settlement`、`/privacy`、`/terms`；`next.config.mjs` 为 `output: 'export'`（静态导出）。
- `ExploreShell` 的搜索 / 筛选面板用 CSS keyframes：`fade-in` 180ms、`panel-up` 240ms `cubic-bezier(0.22, 0.9, 0.28, 1)`、`sheet-up` 260ms、桌面版 `panel-left` 220ms、气泡 `bubble-in` 180ms `ease-out`（`web/app/globals.css:689, 744, 762, 922, 1142`）。keyframes 一旦触发不能中途反向。
- **没有** `prefers-reduced-motion` 规则，也没有 View Transitions 接入。
- `web/` 在 Flutter v1 冻结前只跟随数据并保持可构建（AGENTS.md）；本方案先定义对拍约束（§7.7），不修改 `web/` 代码。

### 1.6 现有测试与工具

- 已有动效测试：`test/app/tab_branch_container_test.dart`、`test/core/widgets/view_swap_test.dart`、`test/features/schedule/schedule_fullscreen_test.dart`。
- 覆盖层只有状态测试（`test/core/overlay_controller_test.dart`），没有转场测试。
- `motion_tokens.dart` 与 legacy `core/theme/motion.dart`（`FtMotion`）并存：`FtMotion.enter = cubic-bezier(0.16,1,0.3,1)`、`exit = easeIn`，与 `MotionTokens.easeOutStrong` 不是一套；`archive_range_filter.dart` 仍在用。本方案不新增 `FtMotion` 用法，`exit = easeIn` 不得用于新的 UI 离场（§7.2）。

---
## 2. 这项任务涵盖的领域，以及各领域专家会怎么做

「给页面切换加动效」表面是视觉问题，实际同时涉及 8 个领域（v1.1 再补 §2.9）；任何一块缺席，结果都会是「动效有了，但难用 / 掉帧 / 闪回 / 不可维护」。

### 2.1 运动设计 / Design Engineering

关注：该不该动、为什么动、动哪个属性、多快、什么曲线、怎么退、怎么被打断。

- 先过「频率 → 目的 → 角色」三道门，再谈曲线；能删的动效多于该加的（专业动效的一半是删掉什么）。
- 只用已有 token，不凭手感造 cubic-bezier；位移用强 ease-out（0.23, 1, 0.32, 1），移动 / 形变用强 ease-in-out（0.77, 0, 0.175, 1），抽屉用（0.32, 0.72, 0, 1）；**透明度用线性**（强曲线会把 180ms 淡入压成 30ms 硬切）。
- UI 转场 < 300ms；模态 / 抽屉 / Sheet 是文档化例外（200–500ms）；退出比进入更快、更简单，且同帧开始，不排队。
- 只有手势驱动才用弹簧；定位 / 状态反馈不用（回弹轻浮）。
- 用「第 50 次使用测试」验收：第 50 次点 Tab / 进详情时你会想跳过，它就太长。

落点：§4 决策框架、§5 每组 Timeline、§6.5 不动的清单。

### 2.2 交互设计与信息架构（IA）

关注：两个页面是什么关系？返回去哪？用户的心智模型是「钻进去」还是「起一个任务」？

- 先画关系图（同级 / 层级 / 任务 / 面板 / 同容器），每条边只允许一种运动语法；不为单页发明特例。
- 空间一致：从右来的回右边、从下来的回下边；平级没有方向，就不给方向。
- 有返回层级的页面用「推入」；独立任务用「纵向模态」；「同一份内容获得更多空间」就地展开，不新建页面。
- 不把「设置 / 商店」做成任务，也不把「专注中」做成详情。

落点：§0 六种关系表、§1.2 每个覆盖层的归属、§4.2 归属表。

### 2.3 移动平台规范（iOS HIG / Android Material 3 / Predictive Back）

关注：平台自己的返回手势、时长、视差、预测性返回预览。

- 关系决定语法，平台决定表达细节：iOS 用 Cupertino 横推（边缘返回、下层视差），但 `CupertinoRouteTransitionMixin.kTransitionDuration = 500ms`，必须压到 320 / 260；Android 跟系统 `FadeForwardsPageTransitionsBuilder`（450ms、`Curves.easeInOutCubicEmphasized`、新页 0.25 位移 + `Interval(0, 0.75)` 淡入、旧页 `Interval(0, 0.25)` 淡出并移到 −0.25）。
- 系统返回预览只在路由上存在。覆盖层不是路由 → 保留 `PopScope` 退栈，不为了预览迁路由；普通 `push`（如 `JournalStudioPage`）继续走系统能力。
- 平台差异写进矩阵（§6.3），不强行「两边一模一样」。

落点：§5.2 iOS / Android 两套参数、§6.3 平台矩阵、§6.4 返回与手势。

### 2.4 Flutter 渲染与性能工程（Impeller / Platform Views）

关注：每帧 < 16.7ms；只动合成属性；不重建整棵页面；platform view 的合成限制。

- 只动 `transform` / `opacity`（`FadeTransition` / `SlideTransition` / `Transform.translate`），不动 `height/width/margin`（全屏课表是已批准的「同一内容获得更多空间」特例，走 `AnimatedPositioned`）。
- 每层一个 `RepaintBoundary`；页面 child 传进 `AnimatedBuilder(child: ...)`，每帧只重建外壳；非顶层 / 非动画层 `TickerMode(false)`。
- 平台视图（Explore 的 MapLibre、专注页的 3D WebView / `TrailMap`）不保证参与 opacity 合成或跟随位移：必须真机验证，失败时按 §6.6 降级（纸色盖层 / 淡入代替位移），任何情况都不做 `Transform.scale`。
- 用 DevTools profile 模式看帧时间，不凭肉眼看模拟器。

落点：§6.6、§7.3、§9。

### 2.5 导航与状态架构（App Architecture / 状态机）

关注：谁是导航真源？转场状态放哪？中途反向怎么处理？退出层何时卸载？

- 业务状态先切换，动画只展示呈现值：「点击时状态就变了」，不等动画结束。
- 转场状态是呈现态：每层一个 0..1 的 `AnimationController`；一帧内多次变化时从**当前值**重定向（`animateTo` / `reverse()`），禁止 `forward(from: 0)`。
- 退出中的层要留到动画结束（ghost frame），立刻 `IgnorePointer` + `ExcludeSemantics`；被新层完全覆盖的层不播退场、静止等卸载。
- 匹配帧要用稳定 identity（层类型 + 业务 id），不能只靠 widget 位置。

落点：§7.3 OverlayStage 状态机、§6.1 打断用例。

### 2.6 无障碍（Accessibility / Reduce Motion）

关注：前庭敏感用户；语义与焦点；触控命中。

- `MediaQuery.disableAnimationsOf(context)` 与 CSS `prefers-reduced-motion` 必须和动画同时交付，不是后续补丁。
- 减弱动效 =「更少、更柔和」，不是全零：去掉位移 / 视差 / 缩放，保留 120ms 交叉淡入；全屏课表直接落位；拖拽 1:1 保留（直接操作不是装饰）。
- 非活动层 `ExcludeSemantics`；退场层从退场第一帧起不再接收指针与语义；关闭后焦点回到触发元素（P2 逐页核对）。

落点：§6.2、§9 验收。

### 2.7 设计系统与跨端一致性（Design Tokens / 文档治理）

关注：token 命名、唯一真源、Flutter 与 Web 对拍。

- token 按事件命名（`drillIn` / `taskIn` / `resultIn`），不按数字；文档是唯一真源，变更写变更记录。
- Web（CSS 变量）与 Flutter（`MotionTokens`）1:1 映射；不一致处（`FtMotion`、Web keyframes 的 0.22, 0.9, 0.28, 1）列清单逐步收口。

落点：§7.2 Token、§7.7 Web 对拍。

### 2.8 质量保障与验证（QA / Measurement）

关注：怎么证明「没跳帧、没闪、能打断」。

- 可自动化的用 widget test 逐毫秒 `pump`：断言某时刻的 opacity / offset / 帧数量 / 状态；覆盖中途打断、同帧替换、快速连点。
- 判不了的用真机 240fps 录屏逐帧看（空白帧、黑帧、platform view、视差）；慢放 2–5 倍看曲线；DevTools profile 看 p95 帧时间。
- 主观项用「第 50 次使用」测试，烦了先减时长，不加曲线。

落点：§9 验收标准。

### 2.9 v1.1 补充的领域（原 8 项之外）

- **感知心理学 / 视觉感知**：两页同时渐隐/渐显的合成不透明度塌陷、变化盲视、vection、感知时长。设计评审看合成值，不只看单层 opacity。
- **无障碍的其余面**：页面切换的语义公告（`namesRoute` / `scopesRoute`）、焦点转移与恢复、`ExcludeFocus`（`IgnorePointer + ExcludeSemantics` 不拦键盘焦点）、TalkBack / VoiceOver 的关闭动作、WCAG 2.2.2（Pause, Stop, Hide）与 2.3.3（Animation from Interactions）。
- **RTL 与文本方向**：横向位移（下钻推入 / 返回）按 `Directionality` 镜像，竖向（面板 / 任务 / 视差）不动。
- **触觉与声音设计**：转场触觉只在状态确认出现（Tab `selectionClick`），面板 / 任务不加；声音不随转场触发。
- **品牌 / 艺术指导**：动效是产品性格的一部分，需写成可引用的原则（§10 #15），否则下一个功能会各自发明曲线。
- **设备形态与窗口**：430dp 居中画框（`AppFrame`，`kAppMaxWidth`）、平板 / 折叠屏 / 横屏 / 分屏、键盘 inset 改变面板高度。
- **可观测性与回滚**：切换期间的帧时间埋点、低端机上关闭位移的降级开关、转场截图 / 录屏回归基线。
- **实验与度量**：把「第 50 次使用测试」落成可量化指标（转场中断次数、p95 帧时间、自评烦躁度）。

专业人士会额外做的动作：先拿真实内容做 240fps 原型并慢放评审，再写规范；设计与代码共用同一套 token；用 VoiceOver / TalkBack 完整走一遍；在低端安卓真机上实测（不只 DevTools profile）；PR 里过 `review-animations` 门禁；把本轮纠正写成规则（`learn-taste`）。

---

## 3. 从 emilkowalski/skills 挑选的 skills

本地 `.agents/skills/` 就是 `emilkowalski/skills` 全量（`skills-lock.json` 锁定 commit `8660ace`）。这些 skill 的代码示例是 Web/React 的，**方法论直接适用，代码要翻译成 Flutter 原语**（§3.4）。

### 3.1 选用的 skills（12 个）

| Skill | 在本任务中的职责 | 产出 / 落点 |
| --- | --- | --- |
| `ask-emil` | 路由：判断这是「缺动效 + 新建转场 + 延续既有体系」的组合，再排 skill 顺序 | §3.3 流程 |
| `find-animation-opportunities` | 只读扫全 App「该动但没动」的位置，强制过频率 / 目的 / 速度 / 功能四道门，并明确拒绝不该动的 | §1 盘点、§4、§6.5 |
| `emil-design-eng` | 总纲哲学：频率表、目的清单、easing / duration 表、spring 适用面、可打断、性能、reduced motion | §4、§5 |
| `animate` | 每条转场的构建顺序：先过门 → 目的 → 工具 → 属性 → 曲线时长 → 打断 → 退出；「不摆选项菜单，直接给结论」 | §5 各组 Timeline |
| `choreograph` | 多元素编排：Lead / Support / Static 角色、one entrance per container、退出同时且更短、高频不 stagger | §5 角色列、§5.2 视差、§5.4 收束 |
| `apple-design` | 空间一致性与材质层级；从当前值启动、可抓取、可反向；模态 / 抽屉的弹簧与阻尼取舍；reduce motion | §5.2–5.4、§6.1 |
| `gestures` | 拖拽两阶段（track 1:1 / release 物理）；松手按距离或速度；回弹要快 | §5.3 面板拖拽（P3）、§6.4 |
| `interrupt-ui` | 打断硬规则：从当前位置重定向、不屏蔽点击、状态在点击时切换、退场层立即 `pointer-events: none` | §6.1、§7.3、§9 |
| `animation-performance` | 帧预算、只动合成属性、child 复用、平台视图 / 合成层 | §6.6、§7.3、§9 |
| `remove-animations` | 反向门禁：列出明确不做的动效（Tab 内容位移、列表 stagger、地图相机、blur 半径、冷启动整页淡入） | §6.5 |
| `review-animations` | 实施完成后的严格评审门禁（默认挑刺，通过要挣得） | 实施后 PR 检查 |
| `learn-taste` | 会话收尾：把本轮的设计纠正写成规则与原因，避免下次重犯 | 实施收尾（写入仓库规则） |

可选参考：`animation-vocabulary`（统一 crossfade / parallax / push / scrim / stagger 等术语）。

### 3.2 不选的 skills 及原因

| Skill | 不选原因 |
| --- | --- |
| `animate-expo` | React Native / Expo 专用（JS 线程、原生手势）；本项目是 Flutter |
| `mobile-native` | Web 手机端 CSS 问题（100vh、sticky hover、输入缩放）；不是页面转场问题，Web 移植期再按需取 |
| `pick-ui-library` | Web 组件库选型清单；「不引入动画库」的结论走 §7.1 第一性原理，不套 Web 库表 |
| `prototype` | Web 变体切换器；本任务是在既有 Flutter 代码上定规范，不是做视觉选型 demo |
| `break-ui` | 最坏数据压力测试，与动效设计无关 |
| `fix-layout-shift` | Web 加载期 CLS（字体 / 图片 / 横幅），另一个问题域 |
| `ask-sonner` / `write-swift` / `stringers` | 与任务无关 |

### 3.3 使用顺序（从盘点 → 定标 → 落地 → 评审）

```
ask-emil（定路线）
  → find-animation-opportunities + emil-design-eng   （该动什么 / 不该动什么；过四道门）
  → animate + choreograph + apple-design + gestures  （为每种关系定属性、曲线、时长、角色、时间线）
  → interrupt-ui + animation-performance + remove-animations（打断、性能、删减）
  → review-animations                                 （实施后按严格门禁评审）
  → learn-taste                                       （收尾沉淀成仓库规则）
```

### 3.4 Web/React 规则 → Flutter 原语的翻译

| skill 里的说法 | 本项目的 Flutter 对应 |
| --- | --- |
| CSS `transition` / 从当前值重定向 | `AnimationController.animateTo` / `reverse()`（不 `from: 0`）；`ImplicitlyAnimatedWidget` |
| `transform` / `opacity` 合成属性 | `SlideTransition` / `FadeTransition` / `Transform.translate`；避免在动画中改约束 |
| `AnimatePresence mode="popLayout"`（退出项立即脱离布局） | 舞台里退出帧 `Positioned.fill` 叠放 + `IgnorePointer`；被覆盖帧静止到卸载 |
| `@starting-style` / 入场 | `AnimationController.forward()` + `FadeTransition` / `SlideTransition` |
| `prefers-reduced-motion` | `MediaQuery.disableAnimationsOf(context)` |
| Spring / velocity | `SpringSimulation` / `AnimationController.animateWith`（仅手势驱动用；页面转场用曲线即可） |
| `transform-origin` 对齐触发点 | 气泡用 `Transform.scale(alignment: ...)`；模态不锚定 |
| 顶栏 / 滚动驱动的 pointer 处理 | `IgnorePointer` + `ExcludeSemantics` + `TickerMode` |

---
## 4. 决策框架：关系 → 语法

### 4.1 三道门（任何转场先过）

**门 1：频率**（决定预算上限）

| 频率 | 场景 | 允许的动效 |
| --- | --- | --- |
| 一天几十次 | Tab 切换、分段切换、返回 | 近乎无感：≤ 200ms，只动透明度；不做 stagger |
| 一天几次 | 下钻详情、底部面板、沉浸任务、结果页 | 标准转场：200–340ms；可以有位移 |
| 一周几次 | 创作台、结伴回顾 | 可以有「进入任务」的仪式感：340ms |
| 一次 | Onboarding、首次成果报告 | 唯一可以叙事的区域 |

**门 2：目的**（说不出就不做）：反馈 / 空间一致 / 状态指示 / 防跳变 / 解释 / 愉悦（仅低频）。

**门 3：角色**（一次事件只能有一个 Lead）

| 场景 | Lead | Support | Static |
| --- | --- | --- | --- |
| Tab 切换 | 底栏胶囊（唯一位移） | 新页淡入、旧页淡出 | 页面内容、底栏托盘 |
| 层级下钻 | 新层（自右推入） | 下层视差 −30% | 新层内部内容 |
| 底部面板 | 面板（自底升起） | scrim（若有颜色） | 下层页面 |
| 沉浸任务 | 任务层（自底升起） | — | 下层（被覆盖前静止） |
| 任务收束 | 结果层（淡入 + 24dp） | 旧任务（静止被覆盖） | 结果内部内容 |
| 同容器换内容 | 新内容块 | 旧内容块（更快退出） | 容器、标题 |

### 4.2 六种关系与归属（全部覆盖层一个不漏）

| 关系 | `AppOverlay` / 页面 | 判定理由 |
| --- | --- | --- |
| 同级 | 5 个 Tab（`AppTab`） | 平级跳转，顺序无空间语义 |
| 层级下钻 | `RouteDetailOverlay` | 从路线卡进入对象详情，返回回到原卡 |
| 层级下钻 | `TrekReportOverlay` | 从归档进入某次旅程的报告，有返回层级 |
| 层级下钻 | `StoreOverlay` | 从 `RouteDetail` 进入山野商店，返回回详情 |
| 层级下钻 | `SettingsOverlay` | 从 Home 品牌栏进入设置页，有返回层级 |
| 底部面板 | `DepartureConfigOverlay` | 贴底圆角面板 70% 高 + 遮罩热区，配置出发参数 |
| 底部面板 | `PartyCreateOverlay` | 贴底圆角面板 80% 高 + 遮罩热区，创建房间 |
| 沉浸任务 · 进入 | `FocusSessionOverlay` | 全屏沉浸（地图 / 3D + 计时），隐藏底栏 |
| 沉浸任务 · 进入 | `PartyWaitingOverlay` | 全屏等待厅，进入结伴流程 |
| 沉浸任务 · 收束 | `SettlementOverlay` / `PartySettleOverlay` | 专注结束后的结果层，替代会话层 |
| 沉浸任务 · 进入（路由） | `JournalStudioPage` | 根 Navigator 纵向模态（已落地 340 / 260） |
| 首启（一次性） | `OnboardingFlow` | 首次启动 / 回放；只做容器淡入淡出 |
| 底部面板（Sheet） | `showAppSheet` / `showAppSheetFrame` | shadcn sheet 路由，320 / 220 已落地 |
| 轻覆盖 | `showAppConfirm` / Toast / 地图气泡 | 居中对话框、短提示、锚定气泡 |

### 4.3 关系总表（一眼查数）

| 关系 | 进入 | 退出 | 曲线 | 下层行为 |
| --- | --- | --- | --- | --- |
| 同级 Tab | 新页立即不透明置底；旧页上层 180ms 淡出（减弱 120ms） | 同 | 线性（opacity） | 静止 |
| 层级下钻（iOS） | 320ms `translateX 100%→0` | 260ms 逆播 | `easePage`（Cupertino `fastEaseInToSlowEaseOut`） | `translateX 0→−30%`，不压暗 |
| 层级下钻（Android） | 450ms `translateX 0.25→0` + 淡入 0–75% | 450ms 逆播 | `easeInOutCubicEmphasized` | `translateX 0→−0.25` + 淡出 0–25% |
| 底部面板 | 320ms `translateY 100%→0` | 220ms 逆播 | `easeDrawer` | 静止；遮罩热区不淡入（现为透明） |
| 沉浸任务 · 进入 | 340ms `translateY 100%→0` | 260ms 逆播 | `easeDrawer` | 静止；被覆盖的旧层不播退场 |
| 沉浸任务 · 收束 | 320ms 淡入 + `translateY 24dp→0` | 180ms 淡出 + 向下 16dp | 线性 + `easeOutStrong` | 旧任务静止被覆盖，进场完成后卸载 |
| 同容器换内容 | 160ms 淡入 + 12dp 方向位移 | 100ms 淡出 + 反向 4dp | 线性 + `easeOutStrong` | 容器不动 |
| 轻覆盖 | 160ms `scale 0.96→1` + 淡入 | 120ms 淡出 | 线性（opacity） | 遮罩 200ms |

> 相比 v3（只定了 Tab、页内与创作台纵向模态），本表把全部全屏覆盖层按各自的关系归入语法，不再一刀切。

---

## 5. 动效规范（逐关系 Timeline）

每组按 `choreograph` 的格式给出：Element / Role / Starts / Duration / Motion / Relationship；随后列出「不动的」与「要真机感受的」。

### 5.1 同级：Tab 切换（已落地，保留）

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 底栏胶囊（位置 + 宽度） | Lead | 0ms | 180ms | 位移 + 宽度插值，`easeOutStrong` | — |
| 选中项文字揭示 | Support | 0ms | 180ms | 裁剪揭示，不重排 | 与胶囊同控制器 |
| 新页 | Support | 0ms | — | 立即以 opacity 1 置底就位（不淡入） | 作为旧页淡出的不透明底层 |
| 旧页 | Support | 0ms | 180ms（减弱 120ms） | 置于上层，opacity 1→0，线性；到 0 后 `Offstage` | 揭示新页 |
| 触觉 | Support | 0ms | — | `selectionClick()` | 与胶囊同帧 |

- **合成不透明度恒为 1**：新页不透明置底、旧页在上层淡出。禁止两页同时渐隐 / 渐显（v1 原方案在 t=90ms 只合成 50%，会闪画布底色）；测试要断言合成值，而不只是两层各自在 (0,1)。
- 指针与语义在点击时已切到新页；残影页 `IgnorePointer + ExcludeSemantics`。快速连点：重新成为当前页的残影立即置 1；切走的页从当前值继续 `animateTo(0)`。
- 不做位移、stagger、hero、3D 翻转。

### 5.2 层级下钻：`RouteDetail` / `TrekReport` / `Store` / `Settings`

**iOS（Cupertino 语法）**

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 新层（如 `RouteDetail`） | Lead | 0ms | 320ms | `translateX 100% → 0`，`easePage`（Cupertino `fastEaseInToSlowEaseOut`：慢起—快中—慢收）；前缘可加轻投影（复用现有阴影级别） | — |
| 下层（Tab 壳，或上一个覆盖层，如 `RouteDetail` 上的 `Store`） | Support | 0ms | 320ms | `translateX 0 → −30%`，同曲线；不压暗 | Together（视差） |
| 底栏（若下层是 Tab 壳） | Support | 0ms | 320ms | 随壳一起位移 −30% | Together |
| 新层内部内容 | Static | — | — | 随容器整体移动，不二次入场 | — |

- **返回（pop）**：顶层 `translateX 0→100%`，下层 `−30%→0`，260ms，`easePage`；同帧开始。
- **曲线不要换成 `easeOutStrong`（v1.1 修正）**：0.23,1,0.32,1 起步即冲出大半位移，观感从「推入」变「弹出」。320 / 260 只压时长，不换 Cupertino 的性格。
- **中途反向**：一律 `controller.reverse()` / `animateBack(0)` 从当前值走，不回到 0 / 1 再播。
- **不压暗**：层级下钻是「空间推进」，不是模态；遮罩会把它读成覆盖层。
- **与页内入场的合并（`RouteDetail`，v1.1 定案）**：`route_detail_sheet.dart:66-80` 的 1100ms 独立入场删除（P1）；保留的编辑式入场压进容器窗口——照片 1.05→1 走 0–320ms、标题揭示 80–240ms，容器推入结束后不再有第二段入场。同步更新 `docs/route-detail-redesign.md` §5.1。
- **减弱动效**：见 §6.2。
- **共享元素（P1 评估结论：暂不实现）**：路线卡照片 → 详情封面是最自然的连续；`Hero` 在自建覆盖层栈不可用（见 §7.6 架构代价），如需做用舞台内 matched-geometry（封面照片在 320ms 内插值到位），不引入 `Hero` 路由耦合。评估后确认 matched-geometry 需要把路线卡照片的渲染矩形跨 Tab 壳 / 覆盖层帧传递，并跨越 `RouteDetail` 滚动容器重建，收益集中在首次进入详情、成本与回归面偏高，本阶段不做；容器推入 + 封面 0–320ms 压缩入场已足够建立空间连续。

**Android（Material 3 FadeForwards 语法，与系统路由观感一致）**

复用 Flutter SDK `FadeForwardsPageTransitionsBuilder` 的数值（`page_transitions_theme.dart:451-560`）：

| 元素 | 开始 | 时长 | 动作 |
| --- | --- | --- | --- |
| 新层 | 0ms | 450ms | `translateX 0.25 → 0`；opacity `Interval(0, 0.75)` 淡入；曲线 `Curves.easeInOutCubicEmphasized` |
| 下层 | 0ms | 450ms | `translateX 0 → −0.25`；opacity `Interval(0, 0.25)` 淡出 |
| 过渡底色 | 0ms | 450ms | `context.tokens.bgCanvas`（避免两页之间黑帧） |

- 返回逆播 450ms。
- 不用 `CupertinoPageRoute` 500ms 那套；不为对齐 320ms 丢系统手感。
- **落地注意（v1.1）**：根是 `ShadApp`（无 Material `PageTransitionsTheme`），不能直接复用 `FadeForwardsPageTransitionsBuilder`，按上表常量手写在舞台的 drill builder；平台判定用 `defaultTargetPlatform`（不用 `Theme.of(context).platform`）；过渡底色用 `context.tokens.bgCanvas`（不是 `colorScheme.surface`——本工程没有 Material `ColorScheme`）。Android 分支与视差同属 P1。

**手势返回（P3，可选）**：iOS 左缘 20dp 水平拖拽，控制器 1:1 跟手；松手按「进度 ≥ 30% 或速度 > 500dp/s」决定完成 / 取消，取消从当前位置回弹（`gestures`）。Android 不做自定义手势——系统返回键 / 手势经 `PopScope` → `closeTop()` 后播 450ms 退出；由于覆盖层不是路由，没有预测性返回预览（已知取舍）。

**下层视差接线**：下钻进度由舞台持有。若下层是栈内覆盖层，舞台直接对它 `Transform.translate(−0.30 × 宽度 × progress)`；若下层是 Tab 壳，`OverlayHost` 通过 `ValueNotifier<double> drillProgress` 通知 `AppShell`，由 `AppShell` 对「body + BottomNav」整体做同一个平移（§7.4）。

### 5.3 底部面板：`DepartureConfig` / `PartyCreate`（栈内）与 `showAppSheet`

**栈内面板（`DepartureConfig` 70% 高、`PartyCreate` 80% 高）**

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 面板 | Lead | 0ms | 320ms | `translateY 100% → 0`，`easeDrawer` | — |
| Scrim | Support | 0ms | 200ms | opacity 0→1，线性；统一 `scrim`（`Color(0x52000000)`，32% 黑） | Together，不随面板位移 |
| 下层（`RouteDetail` / Tab） | Static | — | — | 不动、不压暗（仅 scrim 统一压暗）、不缩放 | — |

- **Scrim 统一（v1.1 决策，P2 落地）**：现状栈内面板是透明全屏热区（`Color(0x00000000)`，拦点击不压暗），`showAppSheet` 是 `0xB3000000`（70% 黑），v1 却写「保持同一套 token」——不成立且透明热区是错误的可供性。两处收口到同一个 `scrim` 色值 + 200ms 线性；栈内面板需把遮罩从面板容器里拆出（跟着控制器淡入，不随面板 `translateY` 移动）。
- **退出**：面板 220ms `translateY 0→100%`，`easeDrawer`；scrim 180ms 淡出（当前无色则仅热区移除）。点遮罩 / 返回键 / 关闭按钮都走同一退场。
- **不弹跳**：一天几次的配置面板不用弹簧。
- **减弱动效**：150ms 淡入淡出，不升起（`reducedFadeSlow`）。
- **性能与视觉基准**：面板退场期间下层保持静止；`easeDrawer` (0.32,0.72,0,1) 长尾明显，320ms 观感约 400ms 以上，真机慢放核对。
- **拖拽（P3，可选）**：面板已有 grabber（`departure_config_sheet.dart:268` 附近、`party_create_sheet.dart:121` 附近）但没有拖拽手势；若要加：按下 1:1 跟手（无缓动）、松手「位移 ≥ 30% 或速度 > 800dp/s」关闭、否则临界阻尼回弹（`damping 1.0, response 0.3`），scrim 透明度 = 1 − 进度。关闭动画期间可再次抓住并反向。

**`showAppSheet`（shadcn sheet 路由，已落地）**：320 / 220ms `easeDrawer` + barrier `0xB3000000`；拖动关闭由 ShadSheet 提供。P3 核对：拖到一半松手的速度接管、入场中途反向、关闭期间点击是否能穿透到下层（`shadcn_ui` 行为需真机确认）。与栈内面板是两套实现，**视觉参数保持同一套 token**（`sheetIn/sheetOut/easeDrawer/scrim`）。

### 5.4 沉浸任务与任务收束

#### A. 进入：`FocusSession` / `PartyWaiting` / `JournalStudio`

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 任务层 | Lead | 0ms | 340ms | `translateY 100% → 0`，`easeDrawer` | — |
| 下层（被 `closeIfContains` 关掉的 `DepartureConfig` / `PartyCreate` / `RouteDetail` / `PartyWaiting`） | Static → 卸载 | 0ms | — | 不播退场，原地静止；被任务层逐帧覆盖，340ms 后卸载 | Covered |
| 任务层内部（计时、地图、3D、工具） | Static | — | — | 随容器整体移动，不二次入场 | — |

- **退出**：260ms `translateY 0→100%`，`easeDrawer`；下层不做「恢复动画」（它本来没动）。
- `JournalStudioPage` 已按同一参数落地（根 Navigator push，340 / 260）。
- **不做下拉关闭**：专注 / 创作台可能损坏未保存内容，关闭走明确按钮或系统返回。
- 若未来要做「背景缩到 0.96」的卡片堆叠，只在 iOS 且幅度 ≤ 4%；Android 不缩放（默认不做）。
- **减弱动效**：150ms 淡入，不升起。
- **包含 platform view 的页（`FocusSession`）**：见 §6.6。

#### B. 收束：`Settlement` / `PartySettle`

关系 = 任务层内部「会话 → 结果」的替换，不是「再升起一层任务」。

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 旧（`FocusSession`） | Support | 0ms | — | 静止在下，立刻 `IgnorePointer`，结果层到位后卸载（视觉上被覆盖 = 交叉淡入） | Covered |
| 新（`Settlement`） | Lead | 0ms | 320ms | opacity 0→1（线性）+ `translateY 24dp → 0`（`easeOutStrong`） | — |
| 结果内部 | Static | — | — | 不 stagger、不二次入场 | — |

- **退场（用户关闭结果）**：180ms opacity 1→0 + 向下 16dp，露出下面的 Tab。
- **减弱动效**：100ms 淡入。
- 触发点：`focus_session_controller.dart:480-488` 同帧 `closeIfContains<FocusSessionOverlay>(); open(SettlementOverlay / PartySettleOverlay)` —— 舞台按「新层为全屏 → 旧层 covered」处理，自动得到交叉淡入。

### 5.5 同容器换内容

统一规则（`ViewSwap`，已覆盖引用轮换 / 撤销条 / 空态）：

| 元素 | 角色 | 开始 | 时长 | 动作 |
| --- | --- | --- | --- | --- |
| 旧内容 | Support | 0ms | 100ms | opacity→0 + 反向 4dp |
| 新内容 | Support | 0ms | 160ms | opacity→1 + 同向 12dp→0 |

- 方向 = 新索引 − 旧索引（从右往左选，新内容从左侧进入，向左推）；**只有有顺序的分段才给方向**；无方向的替换用向上 6–12dp。
- 最多保留两层；第 3 次点击取消最旧的一层；不 stagger；不缩放、不 3D 翻转。

本仓库的差距与补齐：

| 位置 | 现状 | 目标 |
| --- | --- | --- |
| 手记「手账本 / 成就护照」`journal_page.dart:211-243` | 硬切 | 方向切换：旧 100ms / 新 160ms、12dp；`_SectionSwitch` 选中底色 120ms |
| 出发配置步骤 `departure_config_sheet.dart:308-322` | 240ms、easeInCubic、4% 横向 | 160 / 100ms、`easeOutStrong`、12dp（方向按步骤前进/后退） |
| 探索搜索面板 `explore_view.dart:211` | 直接出现 | 顶部 −8dp + 淡入 180ms；与 chrome 让位（200ms）同帧开始 |
| 探索 chrome 让位 | 260ms（v3 目标 200） | `MotionTokens.chrome` 200ms，不跟手指 |
| 全屏课表 / 首页引用 / 撤销条 | 已落地（260/220、160/100） | 保留 |
| 列表数据更新 | 各类 `AnimatedContainer` | 被改变的行 120ms 高亮；其余行 200ms 隐式动画；1–2 项不做 stagger，> 5 项只动容器 |

> `ViewSwap` 当前用 `AnimatedSwitcher`：退出动画会把同一条 tween 反向播放，所以有方向时旧内容会和新内容同侧进出（文件注释已写明）。方向化需要新增 `DirectionalViewSwap`（两控制器 / 两层，§7.5），不要直接给 `ViewSwap` 塞方向。

### 5.6 轻覆盖（确认框 / Toast / 气泡）

| 元素 | 角色 | 开始 | 时长 | 动作 |
| --- | --- | --- | --- | --- |
| 对话框 / 气泡 | Lead | 0ms | 160ms | `scale 0.96→1` + opacity 0→1；`easeOutStrong`（scale）/ 线性（opacity） |
| 退场 | — | — | 120ms | opacity 1→0（+ `scale 1→0.98`） |
| Toast | — | 0ms | 180ms / 120ms | 同边进同边出；不 keyframes，可被打断 |

- 确认框（`showAppConfirm` → `ShadDialog.alert`）不锚定触发点，保持居中；气泡 / popover 的 `alignment` 对齐触发元素。
- P3 核对 shadcn 默认时长是否已接近 160 / 120ms；偏离则用 `ShadDialog` / `ShadSonner` 的既有参数覆盖，不另起组件。

### 5.7 首启 Onboarding

- 内部页面切换保留现有 300ms 交叉淡入 / 上移（`onboarding_flow.dart:190-240`）——这是「一次」频率的叙事区，不缩减。
- **容器**：完成 / 跳过 / 回放关闭时 240ms 淡出（`onboardingFade`），不再硬切露出下层；回放打开时同值淡入。首次冷启动不额外整页淡入（闪屏后直接落在目标屏）。
- 减弱动效：直接落位（0ms）。

---
## 6. 全局规则

### 6.1 打断与连续操作（`interrupt-ui` 硬规则）

1. **从当前位置重定向**：所有动画用 `animateTo` / `reverse()`（或 `controller.value` 驱动的 `CurvedAnimation`），禁止 `forward(from: 0)`、禁止先归零再播。
2. **不屏蔽点击**：进入 / 退场期间不设 `isAnimating` 门禁、不禁用按钮；状态在点击时切换，动画只展示。
3. **退场层立即失效**：从退场第一帧起 `IgnorePointer(ignoring: true)` + `ExcludeSemantics(excluding: true)`，避免「关闭中仍吃掉下层点击」。
4. **同一次点击只触发一次转场**：重复 `open` 同层 / 重复点击入口必须在控制器层幂等（现有 `open()` 已按 `runtimeType` 去重）。
5. **必须通过的用例**：

| # | 用例 | 期望 |
| --- | --- | --- |
| 1 | 100ms 内连点 5 个 Tab | 不出现两页同时全亮，不出现空白帧（已有测试） |
| 2 | 打开 `RouteDetail` 后 100ms 内按返回 | 从当前进度反向，无跳变，最终卸载 |
| 3 | 打开 `RouteDetail` 再开 `Store`，然后连按两次返回 | 先回 `RouteDetail`，再回 Tab；两次退出可重叠、不残留 |
| 4 | `DepartureConfig` 点开始专注（同帧关 2 开 1） | 340ms 后栈里只剩 `FocusSession`；旧两层 340ms 内不可点、无残留 |
| 5 | 专注结束触发结算，立即关闭结算 | 结算淡出、露出 Tab，无「先回专注页」闪回 |
| 6 | Sheet 入场到一半点关闭 | 从当前位置向下，不回弹到顶再关 |
| 7 | 退场进行中立刻再次打开同一入口 | 复用同一帧，从当前值向前，不重播 |

### 6.2 减弱动效（Reduce Motion）

判断入口：`MediaQuery.disableAnimationsOf(context)`。减弱动效 = **去位移 / 去视差 / 去缩放，保留淡入**，不是「缩短但保留位移」。

| 场景 | 处理 |
| --- | --- |
| 减弱动效 | 120ms 旧页上层淡出（新页已不透明置底），位移 0；胶囊直接落位（已落地） |
| 层级下钻 | 120ms 淡入 / 淡出（底层不透明），无位移、无视差 |
| 底部面板 / Sheet | 150ms 淡入淡出，不升起 |
| 沉浸任务 / Studio | 150ms 淡入，不升起 |
| 任务收束 | 100ms 淡入，无位移 |
| 同容器 | 100ms 淡入，位移 0 |
| 全屏课表 | 直接落位（0ms），不做高度动画；底栏同时消失 |
| 轻覆盖 | 120ms 淡入 |
| 拖拽 | 保留 1:1 直接操作（不属于装饰） |
| 路由 push（Studio 以外） | 系统「减弱动态效果」下走淡入 |

新 token：`reducedFade = 120ms`、`reducedFadeSlow = 150ms`（面板 / 任务）、`reducedFadeResult = 100ms`（结果）。

### 6.3 平台矩阵

| 关系 | iOS | Android | Flutter Web（预览，同一份 Dart） |
| --- | --- | --- | --- |
| Tab | 揭示式：新页不透明置底、旧页 180ms 上层淡出（减弱 120ms） | 同 | 同 |
| 层级下钻 | 320 / 260 横推 + −30% 视差 | 450ms FadeForwards（0.25 位移 + 淡入淡出区间） | 以 iOS 语法为基准（录屏对拍基准） |
| 底部面板 | 320 / 220 `easeDrawer` | 同 | 同 |
| 沉浸任务 | 340 / 260 纵升 | 同 | 同 |
| 任务收束 | 320 / 180 | 同 | 同 |
| 系统返回 | 返回键 / 边缘手势退栈；P3 自实现下钻边缘拖拽 | 返回键 / 手势 → `PopScope` 退栈（无预测性预览） | 浏览器后退不动 overlay 栈（与现状一致） |

平台选择（v1.1）：舞台取 `defaultTargetPlatform`（app 根是 `ShadApp.router`，没有 Material `Theme` / `PageTransitionsTheme`，不能写 `Theme.of(context).platform`）——`android` → FadeForwards 常量分支（手写）；其他（iOS、含 Flutter Web 预览）→ Cupertino 分支。`web/` 上线版不分平台（§7.7）。

### 6.4 系统返回与手势

- `AppShell` 的 `PopScope`（`app_shell.dart:50-67`）保持逻辑：`overlay.isNotEmpty → closeTop()`；全屏课表 → 收起；不改变 `canPop` 条件。退出中的帧不计入「逻辑上还有覆盖层」，用户连按返回直接退下一层 / 退出应用，不锁。
- 关闭按钮、遮罩点击、返回键调用同一个 `close / closeTop / closeIfContains`，自然播放同一退场。
- 下钻边缘拖拽（P3）只在「栈顶是 drill 且无其他覆盖」时启用，左缘 20dp 起始；与地图拖动无冲突（此时地图不在顶层，已 `IgnorePointer`）。
- Sheet 拖拽由 shadcn 提供；P3 核对「位移 ≥ 30% 或速度 > 800dp/s 关闭，否则回弹」。

### 6.5 不动的清单（`remove-animations` 的反向门禁）

1. **Tab 页面内容**：不做位移、缩放、hero、3D 翻转；只改透明度。
2. **底栏托盘**：除胶囊、选中文字和隐藏 / 显示外，不缩放、不变形、不改模糊半径。
3. **Tab 内的列表与卡片**：进入 Tab 不逐项 stagger。
4. **地图相机与 3D 场景**：不因切 Tab、收 chrome、开面板而移动镜头。
5. **模糊与材质**：不对外层 `BackdropFilter` 的 blur 半径做动画；底栏玻璃在交叉淡入期间保持静态。
6. **冷启动**：不做整页淡入；闪屏后直接落在目标屏。
7. **覆盖层内二次入场**：容器已经在动，内部照片 / 标题 / 列表不再各自入场（`RouteDetail` 的 1100ms 必须收敛）。
8. **结果页 / 设置页**：不做逐项 stagger、不做庆祝式粒子（成就庆祝另立规范）。

### 6.6 平台视图（地图 / 3D WebView）硬约束

涉及页面：Explore Tab（MapLibre platform view）、`FocusSession`（`FocusTerrainWebView` / `TrailMap`）、`RouteDetail` 的轨迹地图卡片、`TrekReport`。

- 页面根必须有不透明 `bgCanvas` 底（`FocusSessionView` 已是 `ColoredBox(bgCanvas)`），避免交叉淡入露出黑 / 白帧。
- 不得对 platform view 做 `Transform.scale`；可跟随整层位移，但必须真机验证。
- Tab 切换（揭示式）：若 platform view 不参与 opacity 合成（上层淡出不变暗 / 出现黑块），该分支改用**纸色盖层**——点击后 80ms 用 `bgCanvas` 盖满内容区，完全遮住时切页，再 100ms 淡出盖层（总 180ms）；其余 Tab 保持揭示式（新页置底、旧页上层淡出）。
- 沉浸任务升起（`FocusSession`）：340ms 位移期间若 WebView / 地图出现黑块、撕裂或不跟随，该页降级为 150ms 淡入（不做位移）；不要用缩放掩盖。
- 下钻视差：对包含 platform view 的 Tab 壳平移 −30% 时同样按此验证；若异常，该 Tab 作为下层时不做视差（仅新层推入），其余 Tab 保留视差。

### 6.7 方向、几何与无障碍补充（v1.1）

- **方向（RTL）**：`Directionality.of(context) == TextDirection.rtl` 时，下钻的新层 `translateX` 起点取相反侧、下层视差取相反符号；面板 / 任务 / 结果与视差符号不变。转场时长、曲线不变。
- **几何基准**：`AppFrame` 把应用约束在 `kAppMaxWidth = 430dp` 并居中（`app/app_frame.dart`、`core/theme/layout.dart:8`）。凡按宽度算的位移（drill 起点、下层视差）取舞台 / 画框的实际布局宽度（`LayoutBuilder` constraints 或 `RenderBox.size.width`），**不取 `MediaQuery.sizeOf(context).width`**——平板 / 桌面 / Web 预览下后者是整个窗口宽。
- **语义公告**：自定义覆盖层栈不会获得 `ModalRoute` 的自动页面公告。进入新层时对新层标 `Semantics(scopesRoute: true, namesRoute: true, label: 标题)`，或 `SemanticsService.announce` 一次标题；关闭后焦点回到触发元素（P2 逐页）；非顶层除 `ExcludeSemantics` 外还要 `ExcludeFocus`。
- **减少闪烁与眩晕**：所有转场有限时长、可中断；弱动效保留淡入（不位移、不视差、不缩放）；不做视差滚动的整页缩放。

---

## 7. 实现设计

### 7.1 要不要引入动画库：不引入（沿用结论）

- 页面转场拆成三件事：**时间函数**（补间）、**状态所有权**（谁在动、何时反向）、**合成**。库主要改善第一件；本项目的难点在第二件（覆盖层栈的进出 / 覆盖 / 打断 / 保留帧）。
- 需求面窄：四类 builder + 一个 `ViewSwap`；内置 `AnimationController` / `Curve` / `FadeTransition` / `SlideTransition` 已足够，且便于 widget test 逐帧断言。
- 重新评估条件：需要跨路由共享元素（先用内置 `Hero`）、复杂弹簧编排、designer 时间线（Rive / Lottie，属于插画不是页面转场）。

### 7.2 Token（`lib/core/theme/motion_tokens.dart`）

已有（全部在用）：

| Token | 值 | 用途 |
| --- | --- | --- |
| `press` | 100ms | 按压缩放 |
| `tabOut` | 180ms | Tab 旧页上层淡出（新页立即不透明置底；v1.1 修） |
| `capsule` | 180ms | 底栏胶囊 / 槽宽 |
| `segment` | 120ms | joined 分段底色 |
| `viewOut` / `viewIn` / `viewShift` | 100 / 160ms / 12dp | 同容器换内容 |
| `chrome` | 200ms | 地图 chrome 让位 |
| `label` | 180ms | 选中文字透明度 |
| `modalIn` / `modalOut` | 340 / 260ms | 沉浸任务（Studio 已在用） |
| `expandIn` / `expandOut` | 260 / 220ms | 全屏课表就地展开 |
| `sheetIn` / `sheetOut` | 320 / 220ms | 底部面板 / Sheet |
| `scrim` | 200ms | 遮罩淡入 |
| `pagePush` / `pagePop` | 320 / 260ms | 层级下钻（iOS） |
| `easeOutStrong` | Cubic(0.23, 1, 0.32, 1) | 位移、形变 |
| `easeInOutStrong` | Cubic(0.77, 0, 0.175, 1) | 屏内几何展开 |
| `easeDrawer` | Cubic(0.32, 0.72, 0, 1) | 模态 / 面板升起 |

新增（本方案）：

| Token | 值 | 用途 |
| --- | --- | --- |
| `drillParallax` | `0.30` | 下钻下层视差比例 |
| `fadeForwards` | 450ms | Android 下钻（与 SDK `FadeForwardsPageTransitionsBuilder.kTransitionMilliseconds` 对齐） |
| `fadeForwardsShift` | `0.25` | Android 下钻平移比例（新 0.25→0，旧 0→−0.25） |
| `resultIn` / `resultOut` / `resultRise` / `resultFall` | 320 / 180ms / 24dp / 16dp | 任务收束（进场升 24dp、退出沉 16dp） |
| `reducedFade` / `reducedFadeSlow` / `reducedFadeResult` | 120 / 150 / 100ms | 减弱动效（一般 / 面板任务 / 结果） |
| `onboardingFade` | 240ms | Onboarding 容器淡入 / 淡出 |
| `easePage` | `Curves.fastEaseInToSlowEaseOut` | 层级下钻（Cupertino 实测曲线；只压时长不换曲线） |
| `drillEdgeWidth` | 20dp | iOS 下钻边缘返回热区（P3） |
| `viewShiftOut` | 4dp | 方向化同容器切换旧内容反向位移 |
| `searchPanelIn` | 180ms | 探索搜索面板入场 |
| `scrimOut` | 180ms | 面板退场时遮罩淡出 |
| `toastIn` / `lightOut` | 180 / 120ms | Toast 进入 / 轻覆盖退场 |

规则：

- 透明度一律线性（不叠第二次缓动）；位移 / 形变才套 `easeOutStrong` / `easeDrawer`；`easePage` 只用于下钻；`easeInOutCubicEmphasized` 只在 Android FadeForwards 分支用 `Curves.easeInOutCubicEmphasized`。
- 平台判定用 `defaultTargetPlatform`；遮罩 / 底色取 `DesignTokens`，不写 Material `Theme` / `colorScheme`（本工程没有）。
- `FtMotion`（`core/theme/motion.dart`）不再新增使用；其中 `exit = Curves.easeIn` 不得用于新离场（`animate` 硬规则：UI 永不用 ease-in）。`archive_range_filter` 下一次改动时把 `enter / instant` 迁到 `MotionTokens`。

### 7.3 覆盖层舞台（`OverlayHost` → 常驻的 `OverlayStage`）（v1.1 修订）

新增 `lib/core/navigation/overlay_motion.dart`（枚举 + 映射 + 稳定匹配键）与 `lib/app/overlay_stage.dart`（舞台 widget）：

```dart
enum OverlayMotion { drill, panel, task, result, fade /* onboarding 等 */ }

OverlayMotion overlayMotionOf(AppOverlay o) => switch (o) {
  RouteDetailOverlay() || TrekReportOverlay() || StoreOverlay() ||
  SettingsOverlay() => OverlayMotion.drill,
  DepartureConfigOverlay() || PartyCreateOverlay() => OverlayMotion.panel,
  FocusSessionOverlay() || PartyWaitingOverlay() => OverlayMotion.task,
  SettlementOverlay() || PartySettleOverlay() => OverlayMotion.result,
};
```

稳定 `overlayFrameKey(AppOverlay)`（只用于匹配，不作 widget key）：`detail-$routeId` / `departure-$routeId` / `party-create-$routeId` / `focus-$routeId-$savedAtMs` / `party-waiting` / `settlement-${session.id}` / `party-settle-${session.id}` / `report-$trekId` / `store` / `settings`。

**常驻与身份（v1.1 修正）**

- `OverlayHost` 始终返回 `OverlayStage(layers: overlay.layers, layerBuilder: ...)`。**删掉 `overlay_host.dart:27-29` 的 `if (overlay.isEmpty) return SizedBox.shrink()`**：逻辑栈在关闭瞬间就空了，退场帧还在舞台上，提前返回会连同 State 与控制器销毁（最后一次关闭没有退场）。
- 帧的 widget key 用**帧实例**（`ObjectKey(frame)`）；稳定 `matchKey` 只参与匹配。禁止把 `detail-$routeId` 直接当 Stack 的 `ValueKey`：退场中重开 / 被覆盖期间重开同一 id 会产生重复 key。

**帧与阶段**：

```dart
enum _Phase { entering, active, exiting, covered }

class _Frame {
  AppOverlay overlay;
  String matchKey;                 // overlayFrameKey，只用于匹配
  OverlayMotion motion;
  final AnimationController controller; // 线性 0..1；时长随方向设置
  _Phase phase;
  _Frame? coveredBy;
  final Set<_Frame> covered = <_Frame>{};
  _Frame? below;                   // 上一轮排列里正下方的帧（残影插回位置）
}
```

**`_sync(next: List<AppOverlay>)` 规则**（`didUpdateWidget` 触发；`_reduceMotion` 在 `didChangeDependencies` 读 `MediaQuery.maybeDisableAnimationsOf`）：

1. 现有帧里有相同 `matchKey`（含 `exiting` / `covered`）→ 复用：更新 payload；若在 `exiting` / `covered` 则复活为 `entering`，`controller.forward()` 从当前值继续（SDK 按剩余距离缩放时长），**不 `from: 0`**。
2. 没有同 key、但有同 `runtimeType` 的**活帧**（`entering` / `active`）→ 原位替换：复用槽位、更新 `matchKey` / overlay / motion、`controller.value = 1`、不播动画；帧随逻辑栈顺序重排。
3. 其余新层 → 新建帧 `entering`，`controller.forward(from: 0)`。
4. 逻辑栈里消失的活帧：
   - 若本轮存在正在进场的全屏新帧（`entering` 且 `motion != panel`）→ `covered`：冻结控制器、不移除、不播退场；记录 `coveredBy` 与覆盖者的 `covered` 集合。
   - 否则 → `exiting`：`controller.animateBack(0, duration: 退场时长)`；值已为 0 则立即移除。
   - 开始退场的同时，**立即移除它 `covered` 的帧**：覆盖者中途被关闭 / 反向时，被它遮住的帧不能留在树上，也不能在覆盖者淡出时重新露出（业务上那些层已经关闭）。
5. **`covered` 帧的三种卸载触发**：覆盖者进场 `completed`；覆盖者开始退场（同轮）；覆盖者被移除（级联）。**不能只挂「进场完成回调」**——覆盖者中途反向时 `completed` 永不触发，会造成永久残影。
6. 排序：活帧按逻辑栈顺序；`exiting` / `covered` 帧按上一轮的 `below` 锚插回（锚帧还在就插在其后，不在就沿 `below` 向下找；找不到落底）。
7. `AnimationStatus.dismissed` 的 `exiting` 帧移除并 `dispose` 控制器（只 dispose 一次）。`closeAll()`（`notification_bootstrap.dart:103`）时没有新全屏帧 → 所有帧同轮进入 `exiting`，各自按时长退出。
8. 逻辑栈顶 ≠ 呈现栈顶：`_topLive` = 列表里最后一个 `entering` / `active` 帧。页面自身从业务状态派生的 `isTop`（如 `route_detail_sheet.dart:129`）在退场第一帧就翻转——依赖它的资源门禁（地图卡 `active`、`explore_view.dart:80` 的 `overlayEmpty`）不能在转场帧里改读业务值，P1 逐页核对。

**渲染**：

```dart
Stack(
  fit: StackFit.expand,
  children: [
    for (final f in _frames)
      Positioned.fill(
        key: ObjectKey(f),
        child: IgnorePointer(
          ignoring: f != _topLive,
          child: ExcludeSemantics(
            excluding: f != _topLive,
            child: ExcludeFocus(
              excluding: f != _topLive,
              child: TickerMode(
                enabled: f == _topLive,
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: f.controller,
                    child: layerBuilder(context, f.overlay),
                    builder: (context, child) => _buildTransition(f, child!),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
  ],
)
```

`_buildTransition` 读 `controller.value`（线性 progress），每个属性各自套曲线；`disableAnimations` 时统一只返回 `Opacity(opacity: value)`：

| motion | 进入（value 0→1） | 退出（value 1→0） |
| --- | --- | --- |
| `drill` | P0：`translateX (1−easePage) → 0`（320ms）；P1：Android `FadeForwards`（0.25 位移 + `Interval(0,0.75)` 淡入，`bgCanvas` 底）+ 下层 `translateX 0→−0.25` / `Interval(0,0.25)` 淡出 + −30% 视差 | 同一 builder 反向（260ms；Android 450ms） |
| `panel` | `translateY (1−easeDrawer) → 0`（320ms） | 反向（220ms） |
| `task` | `translateY (1−easeDrawer) → 0`（340ms） | 反向（260ms） |
| `result` | opacity 线性 + `translateY (1−easeOutStrong) × 24dp`（320ms） | opacity 线性 + 向下 `16dp`（180ms） |
| `fade` | opacity 线性（240ms） | 反向 |

- `IgnorePointer` / `ExcludeSemantics` / `ExcludeFocus`：非栈顶活层全部屏蔽；**退场第一帧起就是 `!topLive`**，天然满足 interrupt-ui 的「立刻 pointer-events: none」；退场帧下面的活帧立刻恢复可点。
- 被 `covered` 的帧在覆盖者到位前仍要绘制（result 的交叉淡入靠它），只是不接收输入、语义与焦点。
- `TickerMode(false)`：非顶层（含被覆盖的活层，如 `RouteDetail` 被 `Store` 压住时）内部动画停表。
- 退场帧的 `controller` 由舞台自己的 `vsync`（`TickerProviderStateMixin`）驱动，不依赖子层 ticker。
- 语义公告：新层进入时按 §6.7 标 `scopesRoute/namesRoute`（或 announce）。
- 宽度基准：drill 起点与视差用舞台该帧的实际布局宽（`LayoutBuilder` / `RenderBox`），不取 `MediaQuery.sizeOf(context).width`。
- 减弱动效时长：drill 120 / panel·task 150 / result 100ms（`reducedFade*` token），只淡入、无位移。

**禁则**：不在 `build` 里创建 controller；不在 diff 里 `setState` 同步修改正在遍历的列表；`controller.dispose()` 只在帧移除后且仅一次。

### 7.4 下层视差（drill parallax）

- **栈内**：舞台在 build 时计算每一帧的 `parallax`——若它的上一帧（紧邻的上层活帧）是 `drill` 且正在进场 / 已就位，则 `parallax = 上层.controller.value`；应用 `Transform.translate(offset: Offset(-0.30 * width * parallax, 0))`（配合 `ClipRect` 防止溢出）。`RouteDetail` 上的 `Store` 即走这条。
- **Tab 壳**：`OverlayHost` 新增可选参数 `ValueNotifier<double>? drillProgress`（由 `AppShell` 持有）。舞台取「所有活着的 `drill` 帧的 `controller.value` 最大值」写入——`RouteDetail` 存在时为 1，推入 `Store` 仍为 1（AppShell 保持 −30%），`Store` 退出回 0 后仍为 1，`RouteDetail` 退出时才回到 0。`AppShell`（改成 `ConsumerStatefulWidget`）把 `navigationShell` 与 `BottomNav` 包进同一个 `ValueListenableBuilder` + `Transform.translate(Offset(-width * 0.30 * p, 0))`；`OverlayHost` 与 `OnboardingFlow` 不包（它们本来就在上层）。
- 性能：`Transform.translate` 不触发布局；给被平移的 body 加 `RepaintBoundary`；platform view 的 Tab 按 §6.6 验证。
- 降级开关：某个 Tab 的 platform view 验证失败时，该 Tab 作为下层 `parallax` 置 0（仅新层推入），其余不变。
- 宽度基准（v1.1）：`AppFrame` 把应用约束在 `kAppMaxWidth = 430dp` 居中；平移量按 AppShell / 舞台的实际约束宽（`LayoutBuilder` constraints.maxWidth 或 `RenderBox.size.width`），不是 `MediaQuery.sizeOf(context).width`。平台视图存在时按 §6.6 验证；降级说明（纸色盖层 / 不做位移）与 `prefers-reduced-motion` 同步提供。

### 7.5 `ViewSwap` 方向化（`core/widgets/view_swap.dart`）

现状：`AnimatedSwitcher` + `SlideTransition`（begin `Offset(0, 0.2)`）。退出动画会把同一条 tween 反向播放——**有方向时旧内容会从新内容同一侧退出**（文件注释已指出）。所以新增 `DirectionalViewSwap`（或给 `ViewSwap` 加 `direction: -1 | 0 | 1` 并换内部实现）：

- 两层槽位（old / new），各自 `AnimationController`；`key` 变化时：old `controller.reverse()`（100ms，位移 0 → `(-direction * 4dp)`，opacity 1→0），new `controller.forward(from: 0)`（160ms，位移 `direction * 12dp → 0`，opacity 0→1）；同帧开始。
- 最多两层：第 3 次切换时直接移除最旧的（`dispose`）。
- `direction == 0` 时沿用现有 `ViewSwap`（向上 20% → 0 / 6–12dp）。
- 透明度线性；位移 `easeOutStrong`；`disableAnimationsOf` 时只做 100ms 淡入、位移 0。
- 调用点：`journal_page.dart` 的 `_section`（替换 `if (_section == 0) ... else ...`）；`departure_config_sheet.dart:308` 的步骤切换改用同一组件（去掉 `easeInCubic`）。
- 测试：`test/core/widgets/view_swap_test.dart` 现有用例保留，新增方向断言（old 位移方向与 new 相反）。

### 7.6 路由型页面（`JournalStudioPage` 与未来的 go_router 详情）

- `JournalStudioPage` 保持根 Navigator `PageRouteBuilder`：340 / 260 `easeDrawer` 纵向；减弱动效 150ms 淡入（已落地）。它与覆盖层栈互斥（在 push 的路由里调用 `overlay.open` 会出现在路由下层——不在本方案范围内，保持现状）。
- 未来若出现走 go_router 的详情路由：iOS 用 `CupertinoPageRoute` 子类把 `transitionDuration` 覆写为 `pagePush 320`、`reverseTransitionDuration` 为 `pagePop 260`（保留边缘返回与 30% 视差）；Android 保留默认 `PredictiveBackPageTransitionsBuilder`（450ms FadeForwards + 预测性返回）。**不要**用 `CustomTransitionPage` 做 iOS 详情（丢边缘返回）。
- 当前覆盖层详情（`RouteDetail` 等）不迁移到 go_router：单一导航源优先（迁移计划 §3 规则 6），且它们是「栈内可叠加的覆盖层」。
- **架构备选与接受的损失（v1.1 决策记录）**：保留覆盖层状态驱动**不排除** Navigator——可把 `OverlayController.layers` 投影成 `Navigator(pages: ...)`（Navigator 2.0）。单一导航源与稳定 Page key 的状态保活都成立，且能免费获得 Android 预测性返回预览、iOS 边缘滑动返回、`Hero`、路由语义公告与关闭后的焦点恢复。本方案选择自建舞台换来的收益：Tab 壳与 BottomNav 的栈外 −30% 视差、「被覆盖旧层不播退场」的替换语义、与 `StatefulShellRoute` 及根路由（Studio / ShadSheet / confirm）并存时更小的改动面。**明确接受的损失**：预测性返回预览、Hero / 共享元素、边缘滑动返回、自动语义公告与焦点恢复需自建（P1/P3）或不做。若后续必须补齐其中 ≥2 项，优先评估迁移到 Navigator pages 投影，而不是继续在舞台上重造。`OverlayHost` 位于 `AppShell` 这条路由内：根路由（Studio / `showAppSheet` / `showAppConfirm`）永远在它上面，从这些路由里 `open` 覆盖层会渲染在路由下层——把它定为不变式（加 assert / 测试），或后续把 `OverlayHost` 提到 `ShadApp.builder` 根层，消除隐式 z-order。
- **决策记录中的「不动」**：不为单页特例改语法；不引入动画库（§7.1）；不做 Tab 横滑。

---
### 7.7 Web（Next.js 16，`web/`）对拍规范

本轮不改 `web/` 代码（Flutter v1 冻结前只跟随数据并保持可构建，AGENTS.md）；这里把对拍目标写死，作为 W-5 移植期的验收依据。

**Token → CSS 变量映射（1:1，禁止另造曲线）**

```css
:root {
  --motion-duration-press: 100ms;
  --motion-duration-tab-out: 180ms;
  --motion-duration-tab-in: 0ms; /* 新页不透明置底立即就位 */
  --motion-duration-view-out: 100ms;
  --motion-duration-view-in: 160ms;
  --motion-duration-chrome: 200ms;
  --motion-duration-panel-in: 320ms;
  --motion-duration-panel-out: 220ms;
  --motion-duration-task-in: 340ms;
  --motion-duration-task-out: 260ms;
  --motion-duration-result-in: 320ms;
  --motion-duration-result-out: 180ms;
  --motion-duration-drill-in: 320ms;
  --motion-duration-drill-out: 260ms;
  --motion-duration-reduced-fade: 120ms;
  --motion-duration-onboarding-fade: 240ms;
  --motion-ease-out-strong: cubic-bezier(0.23, 1, 0.32, 1);
  --motion-ease-in-out-strong: cubic-bezier(0.77, 0, 0.175, 1);
  --motion-ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);
  --motion-ease-page: cubic-bezier(0.4, 0, 0.2, 1); /* Cupertino fastEaseInToSlowEaseOut 的近似；如要 1:1 用分段 cubic */
  --motion-drill-parallax: 0.30;
}
```

**Web 现状 → 对拍目标**

| 关系 | Web 位置（现状） | 现状 | 对拍目标 |
| --- | --- | --- | --- |
| 一级 Tab | 无 5 Tab 单壳；`components/AppShell.tsx` 只是带返回头的页面壳；`/app/*` 是多页 | 浏览器整页导航 | 多页结构不做假 Tab 转场（整页导航保持即时）；Flutter v1 冻结后若做单壳，再按新规范（新页不透明置底、旧页 180ms 上层淡出） |
| 层级下钻 | `/` → `/routes/[id]`、`/explore`、`/experience`、`/app/explore` → `/app/routes/[id]`、`/app/focus/[id]`、`/app/settlement`（`<a href>` / `router.push`） | 无转场 | 若移植期启用 View Transitions（Next 的 `viewTransition` 或 `document.startViewTransition`）：push 320 / 260、下层 −30%、`--motion-ease-page`；`prefers-reduced-motion` 时只淡入 120ms；不支持则保持浏览器默认，不硬做 |
| 底部面板 / Sheet | `.search-panel`（`panel-up` 240ms）、桌面 `panel-left` 220ms；`.filter-sheet`（`sheet-up` 260ms，位移仅 24px + opacity 0.6）；`.panel-scrim`（`fade-in` 180ms） | keyframes；曲线 `cubic-bezier(0.22, 0.9, 0.28, 1)`；位移只有 24px | 时长改 `--motion-duration-panel-in/out`（320 / 220），曲线改 `--motion-ease-drawer`，面板位移改为 `translateY(100%) → 0`，scrim 200ms 线性；**keyframes 换 transition / `@starting-style`**，保证中途可反向 |
| 轻覆盖 | `.route-bubble` 等 `bubble-in` 180ms `ease-out`、`fade-in` 180ms | keyframes | 160ms `scale(0.96) → 1` + 淡入、`--motion-ease-out-strong`；退出 120ms |
| 减弱动效 | 无 | 缺失 | 全局 `@media (prefers-reduced-motion: reduce)`：去位移 / 视差、保留 120ms 淡入；拖拽不处理 |

**其他约束**

- 不新增运行时动画依赖（与 Flutter 侧不引入动画库一致）；优先 CSS transition + `@starting-style`（静态导出 `output: 'export'` 不受影响）。
- **出口动画的 CSS 限制（v1.1）**：`@starting-style` 只覆盖入场；元素被从 DOM 移除时 transition 不会播放，出口需要 `transition-behavior: allow-discrete`（如 `display`）+ `@starting-style` 或延迟卸载（`transitionend` 后再移除）。View Transitions 在 Next 静态导出下需检测 `document.startViewTransition` 可用性，且快照式转场无法中途反向——只用于下钻（P3 评估），不用在可拖拽的面板。
- Web 现有 keyframes 数值偏离本方案（240 / 260ms、0.22,0.9,0.28,1、24px 位移），移植时按上表改；改完在该文件标注对应 `--motion-*` 来源，便于下次对拍。
- `web/` 与 Flutter 的页面清单差异（Web 没有 `Schedule`、`Journal`、`Archive` Tab 与覆盖层栈；有 `/experience`、`/routes/[id]` 等 SEO 页）在 W-5 逐页映射时记录，不在本文展开。

---

## 8. 落地顺序

| 阶段 | 内容 | 影响面 | 预估 |
| --- | --- | --- | --- |
| **P0** | 覆盖层舞台：`OverlayMotion` + `overlayFrameKey` + 常驻 `OverlayStage`（entering / active / exiting / covered / 原位替换 / 复活 / covered 生命周期 / 逻辑栈空不卸载）+ 四类 builder（drill / panel / task / result，drill 用 iOS/默认语法）+ 10 类覆盖层接线 + `IgnorePointer` / `ExcludeSemantics` / `ExcludeFocus` / `TickerMode` / `RepaintBoundary` + 减弱动效 + widget 测试；**Tab 揭示式切换**（新页不透明置底、旧页 180ms 上层淡出，减弱 120ms）+ 测试断言合成不透明度 | `app/overlay_host.dart`、新增 `app/overlay_stage.dart`、`core/navigation/overlay_motion.dart`、`core/theme/motion_tokens.dart`、`app/tab_branch_container.dart`、`test/app/overlay_stage_test.dart`、`test/app/tab_branch_container_test.dart` | 1 天 |
| **P1** | 层级下钻视差：栈内下层 −30% + `AppShell` body/BottomNav 的 `drillProgress` 平移（按画框约束宽）；Android FadeForwards 分支（`defaultTargetPlatform` + 手写常量 + `tokens.bgCanvas`）；`RouteDetail` 1100ms 入场压进容器 0–320ms 窗口；页面 `isTop` / `explore overlayEmpty` 改读呈现态；共享元素（路线卡照片 → 详情封面）评估 | `app/app_shell.dart`、`app/overlay_host.dart`、`features/explore/ui/route_detail_sheet.dart`、`features/explore/ui/explore_view.dart` | 0.5–1 天 |
| **P2** | 页内缺口：`DirectionalViewSwap` + 手记 `_section` 方向切换；出发配置步骤切到 160 / 100；探索搜索面板入场；Onboarding 收尾淡入淡出；scrim 统一（`scrim = 0x52000000`，拆出面板遮罩不随面板位移，`showAppSheet` 同步）；语义公告（`scopesRoute` / `namesRoute`）+ 关闭后焦点恢复；RTL 镜像 | `core/widgets/view_swap.dart`、`journal_page.dart`、`departure_config_sheet.dart`、`party_create_sheet.dart`、`explore_view.dart`、`onboarding_flow.dart`、`core/widgets/app_sheet.dart` | 0.5–1 天 |
| **P3** | 真机验证（platform view、240fps 录屏、帧时间）；iOS 下钻边缘返回手势；栈内面板拖拽 + Sheet 速度接管；轻覆盖参数核对；Web 对拍清单（W-5 时执行）；转场帧时间埋点 / 低端机降级开关 | 真机 + `web/` | 1 天 + |

**P0 已落地（2026-12-16）**：覆盖层舞台 + Tab 揭示式切换。**P1 / P2 已落地（2026-12-16）**：栈内 −30% 视差 + `AppShell` drillProgress 平移（按画框约束宽）、Android FadeForwards 手写分支、`RouteDetail` 320ms 窗口内的照片/标题入场、`isTop` / 探索地图交互门禁改读呈现态；`DirectionalViewSwap`（手记分段 / 出发配置步骤）、探索搜索面板入场、Onboarding 容器淡入淡出、面板遮罩拆出统一 `0x52000000` + 200ms 线性（`showAppSheet` barrier 色值同步）、新层 `scopesRoute/namesRoute` 语义公告与关闭后焦点恢复、RTL 下钻镜像；轻覆盖确认框 / Toast 用 shadcn 既有 `animateIn/out` 覆盖到 160/120 与 180/120。**P3 待做**：真机 240fps 录屏与帧时间、iOS 边缘返回手势、面板拖拽、`showAppSheet` barrier 独立 200ms（当前随 sheet 路由 320/220）与 Web W-5 对拍。

---

## 9. 验收标准

### 9.1 可自动化（widget test，逐帧 `pump`）

| 检查 | 方法 | 通过线 |
| --- | --- | --- |
| 覆盖层入场 | `open(RouteDetailOverlay)` 后 `pump()` 一帧，再 `pump(320ms)` | 首帧 controller 已启动（value > 0 且 < 1）；320ms 后新帧就位（value = 1）；无空帧 |
| 任务升起 | `open(FocusSessionOverlay)`（同帧关 `DepartureConfig` + `RouteDetail`） | 340ms 内旧帧仍在树中但 `IgnorePointer + ExcludeSemantics`；340ms 后只剩 `FocusSession`，旧帧已卸载 |
| 任务收束 | 触发 `SettlementOverlay` | 0ms 时旧会话帧仍在；320ms 后会话帧卸载；无中间空白帧 |
| 打断（退回） | 推入 `RouteDetail` 100ms 后 `closeTop()` | controller 值连续（相邻 pump 差值 < 0.2），不回到 1 或 0 再播；最终栈空 |
| 打断（复活） | 退场中再次 `open` 同一层 | 复用同一帧，controller 从当前值向前；树中不出现第二个同 key 帧 |
| 面板退场 | 关闭 `DepartureConfig` | 220ms 后帧移除；退场第一帧即不可点 |
| Tab 合成不透明度 | 切 Tab 中途采样两层 opacity | 新页 opacity = 1；旧页 in (0,1)；合成 `1 − (1−旧)(1−新)` 恒为 1，不闪画布底色 |
| 覆盖者中途退场 | `open(Settlement)`（覆盖 FocusSession）100ms 后 `closeTop` | 被覆盖的 FocusSession 同轮移除，不在 Settlement 退场时重新露出；Settlement 180ms 后移除，无残留 |
| 逻辑栈空仍保舞台 | 最后一次 `closeTop` 后首帧 | 退场帧仍在树中；时长到后才移除；`OverlayStage` 始终存在（不再 `SizedBox.shrink`） |
| 帧 key 唯一 | 退场 80ms 再 `open` 同一层 | 复用同一帧（树中该层只有 1 个帧），从当前位置继续，无 duplicate key 异常 |
| 呈现栈顶 | 关闭 `Store` 首帧 | Store 帧 `IgnorePointer / ExcludeSemantics / ExcludeFocus` 为 true；下层 `RouteDetail` 立即恢复可点 |
| 下钻视差 | 推入 `RouteDetail` 途中采样下层 `Transform` | 下层偏移 = −0.30 × 宽 × 进度；返回时回到 0 |
| 减弱动效 | `MediaQuery(disableAnimations: true)` 下重复上述 | 无位移（offset 恒为 0），时长 ≤ 120ms（任务 / 面板 ≤ 150ms） |
| 手记分段方向 | 切到「成就护照」 | 旧内容 100ms 退出、新内容 160ms 到位，位移方向相反 |
| 返回键 | 覆盖层非空时触发系统返回 | 关闭栈顶；`canPop` 行为与现在一致 |
| 回归 | `test/app`、`test/core`、`test/features/navigation_test.dart` 及 overlay 相关 feature 测试 | 全部通过 |

### 9.2 必须真机看的

1. **240fps 录屏逐帧**：`RouteDetail` 推入 / 返回 0–320ms，确认无空白帧、无黑帧、下层视差平滑、没有额外压暗。
2. **地图 / 3D 页面**：`FocusSession` 自底升起全程 WebView / `TrailMap` 不黑块、不撕裂；Explore Tab 交叉淡入按 §6.6 验证（纸色盖层兜底）；`RouteDetail` 内的地图卡片推入时正常。
3. **替换式跳转**：`DepartureConfig → FocusSession` 一次点击：配置面板静止被覆盖、340ms 后无残留；`FocusSession → Settlement` 交叉淡入无闪白。
4. **连续操作**：§6.1 的 7 个用例在真机手动复现（尤其 2 / 4 / 6）。
5. **返回手势**：Android 系统返回中途不卡死、连按正常；iOS 下钻边缘拖拽（若实现）拉到一半反向不跳变。
6. **帧时间**：DevTools profile，切换期间 p95 < 16.7ms，掉帧 < 1%。
7. **第 50 次测试**：连续切 Tab / 进出详情 50 次，仍「无感」；如果开始烦，减时长而不是加曲线。
8. **Web 对拍（W-5 时）**：面板 / Sheet 入场中途可反向；出口 transition 生效（`allow-discrete` / 延迟卸载）；`prefers-reduced-motion` 生效。
9. **无障碍（v1.1）**：VoiceOver / TalkBack 在新层进入时读出新页面标题，关闭后焦点回到触发元素；RTL 下下钻推入方向镜像；平板 430dp 画框下视差宽度正确（不取整窗宽）。

---

## 10. 已确定的决策

| # | 决策 | 选择 | 理由 |
| --- | --- | --- | --- |
| 1 | 全屏覆盖层怎么动 | **在 `OverlayHost` 做覆盖层舞台**，不迁 go_router 路由 | 单一导航源、状态保活、栈内可叠加；路由转场反而丢 `closeIfContains` 语义 |
| 2 | 运动语法来源 | **按页面关系分六类**，不为单页定制 | 同级无方向、下钻有层级、任务是纵升、收束是覆盖淡入 |
| 3 | 同帧 `close + open` 替换 | **被全屏新层完全覆盖的旧层不播退场**，静止到覆盖完成后卸载 | 避免两层朝不同方向运动；结果页交叉淡入自然成立 |
| 4 | 层级下钻平台差异 | **iOS 320 / 260 横推 + −30% 视差；Android 450 FadeForwards** | iOS 压掉 Cupertino 500ms 的拖；Android 跟系统，不自定义预测性返回 |
| 5 | 任务收束（结算） | **覆盖式淡入 + 24dp，不进位升起** | 它是任务的结果，不是新任务 |
| 6 | 底部面板 vs 沉浸任务 | 面板 320 / 220（`easeDrawer`），任务 340 / 260（`easeDrawer`） | 面板是配置、任务是进入；共享曲线不同预算 |
| 7 | 动画库 | **不引入** | 难点是覆盖层栈状态机而非补间；内置动画可逐帧测试 |
| 8 | Tab 横滑 | **不做** | 与地图拖动、手记画布、翻页书冲突；Tab 无空间顺序 |
| 9 | Android 返回 | **保留 `PopScope` 退栈；覆盖层没有预测性返回预览** | 架构取舍，写明限制，不为动画迁路由 |
| 10 | 文档治理 | **旧 `docs/navigation-motion-spec.md` 删除，本文为唯一真源（含 Web 对拍）** | 避免两份规范漂移；同步 `route-detail-redesign.md` §5.1、`flutter-migration-plan.md` 规则 7 |
| 11 | 架构备选（v1.1） | **保留自建舞台，接受预测性返回 / Hero / 边缘滑动返回 / 自动语义公告与焦点恢复的自建或缺失** | 换 Tab 壳栈外视差、covered 替换语义、与根路由并存的小改动面；若后续需补齐 ≥2 项，优先评估 Navigator pages 投影（§7.6） |
| 12 | Tab 交叉淡入（v1.1 修正） | **新页不透明置底立即就位、旧页在上层 180ms 线性淡出** | 两页同时淡入淡出在 t=90ms 只合成 50% 不透明度，每切必闪画布底色 |
| 13 | 栈内面板 scrim（v1.1） | **统一 `scrim = 0x52000000`（32% 黑）+ 200ms 线性；`showAppSheet` 同步** | 透明热区拦点击却不压暗是错误可供性；同一「底部面板」关系不能两套模态表达（P2） |
| 14 | `RouteDetail` 1100ms 入场（v1.1 定案） | **压进容器 320ms 窗口（照片 0–320ms、标题 80–240ms），删除独立 1100ms 控制器** | 一次入场原则；同步 `route-detail-redesign.md` §5.1（P1） |
| 15 | 动效原则（v1.1） | **贴地、不弹跳；只有出发与收束有重量；其余克制到近无感** | 品牌级 motion identity，新功能先过这三句，避免各自发明曲线 |

---

## 11. 方案边界

- 本文只定义「页面之间怎么切换」：Tab、全屏覆盖层栈、Sheet、确认框 / Toast、Onboarding 容器、页内同容器。
- 不覆盖：按压 / hover 细节（`AppPressable` 已有）、列表滚动、加载骨架、成就庆祝、Onboarding 内部叙事（保留现有 300ms）、地图相机、插画 / 图标动效。
- P0 / P1 / P2 已落地（2026-12-16）；P3（真机验证、iOS 边缘手势、面板拖拽、Web W-5 对拍等）待做，互不阻塞；Web 侧只在 W-5 移植期执行 §7.7。
- 所有时长以 60fps 为基准按毫秒执行，不按帧数换算。

---

## 12. 变更记录

| 版本 | 变更 |
| --- | --- |
| v1（2026-12-15） | 取代并删除 `docs/navigation-motion-spec.md`（v3）。范围扩到全部 10 类全屏覆盖层 + Sheet / 轻覆盖 / Onboarding 容器 + Web 对拍；新增「领域与专家做法」「emilkowalski/skills 选型」「六种关系归属表」「覆盖层舞台状态机」「同帧替换的 covered 规则」「下钻 30% 视差与 Android FadeForwards 分支」「任务收束语法」「手记分段方向化」「Reduce Motion 统一」「验收与落地顺序」 |
| v1.2（2026-12-16） | P1 / P2 落地：下钻视差与 Android FadeForwards、`RouteDetail` 入场压缩进 320ms 容器窗口、呈现态门禁（`OverlayFrameScope` / `OverlayPresentationScope`）、`DirectionalViewSwap`、搜索面板入场、Onboarding 容器淡入淡出、面板遮罩拆出统一、语义公告与焦点恢复、RTL 下钻镜像；轻覆盖确认框/Toast 覆盖 shadcn 默认参数；补 P1/P2 widget 测试；共享元素评估暂不实现 |
| v1.1（2026-12-16） | 评审修订并落地 P0：① 修正 Tab 交叉淡入合成不透明度塌陷（揭示式：新页不透明置底、旧页 180ms 上层淡出）；② 修正不存在的 `Theme.of` / `colorScheme.surface`（改用 `defaultTargetPlatform` + `tokens.bgCanvas`）；③ iOS 下钻曲线回到 Cupertino `fastEaseInToSlowEaseOut`（`easePage`）；④ 统一 scrim 决策（32% 黑，拆出面板遮罩）；⑤ 状态机补漏：covered 生命周期（覆盖者完成 / 退场 / 移除三触发）、舞台常驻、呈现态 vs 逻辑态、帧实例 key、`closeAll`、原位替换限定活帧；⑥ 下钻视差宽度基准改为画框约束宽；⑦ 无障碍补语义公告、焦点、`ExcludeFocus`；⑧ 补 RTL、设备形态、可观测性、触觉/声音、品牌等领域；⑨ 补架构备选决策记录（Navigator pages 投影）与 z-order 不变式；⑩ 定案 `RouteDetail` 1100ms 压进容器窗口；⑪ 补动效原则与 Web 出口动画限制；⑫ 同步 `route-detail-redesign.md` §5.1 / `flutter-migration-plan.md` 规则 7 |
