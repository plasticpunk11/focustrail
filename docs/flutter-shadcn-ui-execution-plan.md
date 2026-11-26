# FocusTrail Flutter × shadcn_ui 迁移执行计划

> 版本：v1.1<br>
> 适用范围：`focustrail_flutter/`<br>
> 目标：统一标准控件、提升交互质量、建立单一 UI 设计系统<br>
> 实施方式：分阶段提交，每阶段独立验证、独立回滚<br>
> 本轮执行范围：P0–P5（基础、Settings、Home 试点）；P6–P11 暂缓
>
> v1.1 执行补充决议（2026-11-25，经权威源核实后确认）：
> - **目标 Flutter 版本改为 `3.47.9`（Dart 3.13.7）**，替代原 P1 的 3.50.0。version="3.50.0" 存在静默构建缺陷（点号资源不进 APK、split APK 版本号重复），3.50.1 虽修复但发布仅 5 天、观察期不足；3.47.9 含证书安全修复、已稳定 25 天，且满足 shadcn_ui 0.61.2 的 `flutter >=3.47.0` 约束。
> - **SDK 隔离方式**：本地 Flutter 为全局共享，升级采用独立副本目录，仅本工程使用；CI 锁定同一版本。
> - **custom_lint 阻塞处理**：P0 基线实测发现 `dart run custom_lint` 卡死，根因是 Dart 3.11 新增 `DotShorthandInvocation` AST 节点与 `riverpod_lint 2.6.5`（`analyzer ^7`）不兼容。经核实项目零 `@riverpod` 注解（Riverpod 2.x 传统 Provider API），该插件无实际检查产出。决议：从 dev_dependencies 与 analysis_options.yaml plugins 中移除 `riverpod_lint`/`custom_lint`，保留 Riverpod 业务代码零改动。`custom_lint` 门禁项相应移除并在 CI 同步；本决议为 P0 工具链修复，不属 UI 迁移范围。
> - **真机验收**：本轮只做自动化门禁（analyze/test/golden/Web+Android build）；真机与多浏览器验收后续人工进行。
> - **P2 根集成实测决议**：保留文档原方案 `ShadApp.router + routerConfig`（不改用 custom）。但因 shadcn_ui 0.61.2 依赖独立 `material_ui`，同名类型与 flutter/material 不兼容，需三处适配：① `themeMode` 传 `material_ui.ThemeMode`（从 flutter ThemeMode 转换）；② `localizationsDelegates` 显式注入 flutter 版 `GlobalMaterialLocalizations` 等三个 delegate（否则旧 TextField/DropdownButton 抛 `No MaterialLocalizations found`）；③ builder 内包 flutter `Theme(data: AppTheme)` 兼容 49 处旧页面。实测：漏掉②③会导致 16 个 feature 测试失败。详见 §3.1。
> - **P3 兼容层时序修订（2026-11-25，第一性原理复盘后确认）**：原 §7.1 P3 第 4 项要求"移除 Material `Scaffold`"存在时序错误。`Scaffold` 是整套 Material 基础设施的宿主（ink 渲染祖先、SnackBar Messenger、SafeArea 语义）；业务 Material 控件要到 P11 才清零，若在 P3 提前移除，P3–P10 形成"兼容层真空"，实测导致 33 个测试失败（`InkWell`/`DropdownButton`/`Slider` 抛 `No Material widget found`）。**修订决议**：Material `Scaffold` 保留为过渡期兼容宿主直到 P11；`AppScaffold` 在 P3 建好但不启用，P11 与 flutter `Theme` 桥一起原子切换并移除。此决议替代 §7.1 P3 第 4 项原文；§3.3 架构图与 §12 P3 DoD 已同步。尝试过的"透明 Material 桥"补丁方案已否决（虽能把失败从 33 降到 2，但引入新 hack，不如保留原生 Scaffold 干净）。
> - **一键门禁脚本（2026-11-26，P7 后新增）**：全部自动化门禁统一通过 `focustrail_flutter/tool/run_gates.mjs` 执行（在 `focustrail_flutter/` 目录下 `node tool/run_gates.mjs [--skip-builds]`），不要逐条手敲命令。脚本特性：串行执行（**严禁并发跑两个 flutter test/build——P7 实测并发会争抢 .dart_tool build 锁导致进程挂死 47 分钟**）、每步独立超时 + 日志落盘 `gates_log/`、golden 挂死自动 kill 重试一次、test/analyze 用 `--no-pub`。详见 §10.0。
> - **P7 实测决议**：`AppSlider` 改为受控实现（`ShadSliderController` + `didUpdateWidget` 同步，替代 P3 的 ValueKey 重建——实测会在连续拖动时中断手势）；ShadSlider 轨道只有 tap 定位、pan 只绑 thumb、`onPanUpdate` 需第二个 move 事件才触发（widget 测试拖动必须分两步 move）。详见 §8.3。
> - **P8 实测决议（2026-11-26）**：① `AppSegmentedControl` 新增 `expand`（按可用宽度等分），统计范围「日/周/月/年」与足迹「统计洞察/旅程档案」改用 shadcn ToggleGroup；默认 false，设置页布局不变。② `showAppToast` 增加同 key 1.5s 真实时间去重（不使用 Timer，避免给 widget 测试留下挂起计时器），仅用于防连击；窗口后再次触发仍正常显示。③ 旅程报告骨架迁移到 `FullscreenPage`（返回 key `fullscreen-back`），archive_test 返回定位同步；热力图原 Material `Tooltip` 因移除 Material import 改为 `Semantics` 标签，点击热力图查看详情的路径不变。④ 海报预览按钮改 `AppButton`，容器改 `maxWidth + Wrap` 自适应（320dp 不溢出）；海报导出绘制零改动。详见 §8.4。

---

## 1. 已确认决策

| 决策项 | 结论 |
|---|---|
| 目标项目 | 仅 Flutter 端；根目录 React Web 项目不改 |
| 组件系统 | `shadcn_ui` 作为标准控件底座，项目只保留有业务含义的薄封装 |
| Material 边界 | 业务代码不直接使用 Material/Cupertino 组件、主题或覆盖层 API；迁移期由根级兼容桥服务旧页面 |
| Flutter 基础设施 | 保留 `Focus`、`Semantics`、`MediaQuery`、`Navigator`、`PopScope` |
| 路由 | 保留 GoRouter、现有 URI、Tab 状态和覆盖层不注册路由的约定 |
| 页面骨架 | 自建 `AppScaffold`、`AppPage`、`FullscreenPage` |
| 视觉方向 | 品牌化 shadcn：采用其结构、状态与交互能力，通过 FocusTrail token 定制黑白品牌；不像素级恢复现有样式 |
| 首个试点 | 设置页 `SettingsView` + 旅程页 `HomeView` |
| 后续范围 | 完整迁移所有标准控件 |
| 特色界面 | 地图、海拔图、木屋、专注 HUD、目标环、结算海报继续自定义 |
| 验收平台 | Flutter Web + 真机；Android 必验，iOS 纳入现有发布目标 |
| 依赖版本 | 精确锁定 `shadcn_ui: 0.61.2`，不引入第二套 UI 库 |

### 1.1 最终架构原则

1. **一套视觉语言**：所有标准按钮、输入、选择、弹窗、抽屉、提示使用 shadcn 或项目薄封装。
2. **一套主题来源**：颜色、字体、圆角、尺寸、状态只从 `DesignTokens` 和 `AppShadTheme` 派生。
3. **一套覆盖层入口**：业务覆盖层仍由 `OverlayController` 单一状态源管理。
4. **特色界面不强组件化**：自定义绘制区域只替换其中的标准控件与交互语义。
5. **业务规则零改动**：Riverpod、drift、计时、路线、购买、同步、导出规则保持不变；UI 状态与生命周期可在隔离层调整。

### 1.2 组件分层

| 层级 | 范围 | 实现约束 |
|---|---|---|
| 标准控件 | Button、IconButton、Input、Select、Switch、Slider、Dialog、Sheet、Toast | shadcn + 项目薄封装；feature 不直接使用 raw shadcn |
| 项目复合组件 | SectionHeader、ActionRow、Surface、页面头部、导航 | 基于标准控件与统一 token 组合 |
| 特色交互表面 | 地图、海拔图、木屋、HUD、目标环、海报、BottomNav 几何 | 保留自定义视觉，但复用尺寸、状态、动效与 Semantics |

### 1.3 品牌化策略

- **采用 shadcn**：组件结构、variant、状态模型、焦点/键盘能力、覆盖层行为。
- **定制 FocusTrail**：颜色、字体、圆角、密度、图标族、hover/pressed/focused/selected 状态。
- **保留自定义**：品牌插画、地图、HUD、目标环、木屋、海报、BottomNav 几何。
- **禁止**：feature 内复刻标准按钮/输入/弹窗；默认蓝紫配色、Geist 字体和默认大圆角直接进入生产主题。

---

## 2. 目标、非目标与成功标准

### 2.1 目标

- 统一标准控件的尺寸、边框、圆角、状态、焦点和动效。
- 统一 Dialog、Sheet、Toast、表单错误和危险操作确认方式。
- 改善移动端点击热区、键盘操作、屏幕阅读器和大字体体验。
- 消除业务代码中的 Material 默认组件与自制标准控件。
- 建立可测试、可升级、可审查的 UI 架构。

### 2.2 非目标

- 不修改根目录 React Web 项目。
- 不重写地图、海拔图、木屋、专注 HUD、目标环、海报绘制。
- 不改变现有信息架构、设置项含义和主要业务流程。
- 不把业务覆盖层注册为 GoRouter 路由。
- 不引入 GetWidget、Forui、Fluent UI 等第二套组件库。
- 不直接采用 shadcn 默认蓝紫配色、默认字体和默认大圆角风格。

### 2.3 最终成功标准

- 业务 feature 零直接 Material/Cupertino import。
- 所有标准控件由 shadcn 或项目薄封装提供，且与组件画廊一致。
- 原黑白 token、五族字体和 430dp 画框保留。
- 设置页和旅程页率先达到验收标准。
- 核心流程的默认、加载、空态、错误、成功、禁用状态完整且反馈一致。
- Web 键盘、Android TalkBack、320/390/430dp、横屏和 200% 文字下主要流程可完成。
- Web、Android 真机、iOS 真机完成对应验收。
- CI 能阻止新增 Material 控件、页面内硬编码样式和绕过公共入口的覆盖层调用。

---

## 3. 最终架构

### 3.1 应用根

> **P2 实测适配（2026-11-25）**：保留 `ShadApp.router`（它用 WidgetsApp.router，天然提供 Directionality、HeroControllerScope）。但 `shadcn_ui 0.61.2` 依赖独立 `material_ui` 包，其 `ThemeMode`/`MaterialLocalizations` 与 `flutter/material.dart` **同名不同类型**，需三处适配（缺任一都会让 feature 测试大面积失败）：① `themeMode` 传转换后的 `material_ui.ThemeMode`；② `localizationsDelegates` 显式注入 flutter 版三个默认 delegate；③ builder 内包 flutter `Theme(data: AppTheme)`。曾尝试 `ShadApp.custom + 裸 Router`，因缺 Directionality/Localizations 导致 16 个测试失败，已否决。

使用 `ShadApp.router` 作为唯一应用根节点：

- 接入现有 `routerConfig`（GoRouter）。`ShadApp` 内部自动挂载 `ShadToaster + ShadSonner`，无需手动包。
- 使用 `AppShadTheme.light/dark`（`ShadThemeData` 工厂，从 `DesignTokens` 派生）。
- 继续使用 `appThemeModeProvider`；`themeMode` 传 `material_ui.ThemeMode`（从 flutter `ThemeMode` switch 三值转换，因类型不兼容）。
- **必须显式传 `localizationsDelegates`**：`GlobalMaterialLocalizations.delegate`、`GlobalWidgetsLocalizations.delegate`、`GlobalCupertinoLocalizations.delegate`（来自 `flutter_localizations`，需加入直接依赖）。shadcn 自带的 `GlobalMaterialLocalizations` 属 `material_ui`，旧 `TextField`/`DropdownButton` 找不到 flutter 版会抛 `No MaterialLocalizations found`。`supportedLocales` 含 `zh_CN` / `en_US`。
- builder 内包 flutter `Theme(data: AppTheme.light/dark)` 作为迁移期兼容桥——49 处旧 `Theme.of(context)` 仍从同一份 `DesignTokens` 派生。P11 业务 Material 清零后移除。
- **Material `Scaffold` 作为过渡期兼容宿主保留到 P11**（见文首 P3 时序修订）：`app_shell.dart` 在 P3–P10 继续用 Material `Scaffold` 提供 ink 祖先 / SnackBar Messenger / SafeArea；`AppScaffold` 已建好但暂不接管。P11 原子执行 `Scaffold → AppScaffold` 并移除 Theme 桥。
- 保留 `AppFrame` 的 430dp 居中画框（在 builder 的 Theme 内）。
- 原计划的 `materialThemeBuilder` 参数不采用：它返回 `material_ui.ThemeData`，无法服务 flutter/material 旧页面；由上述显式 flutter `Theme` 替代。

### 3.2 覆盖层

- **全屏业务页面栈**：由 `OverlayController + OverlayHost` declaratively 渲染，保持现有 URI 不变。
- **短暂模态栈**：确认框、标准 Sheet 由统一 `OverlayPresenter` 调用 `showShadDialog` / `showShadSheet` 呈现。
- 每个覆盖层有稳定 id 和类别；同一类别按明确规则去重，不允许 controller 与 Navigator route 各自成为真相源。
- 关闭按钮、barrier、Android 返回、Web 返回和 route pop 都必须同步 controller；关闭后焦点返回触发元素。
- 不直接把 `ShadDialog` 或 `ShadSheet` 当作普通子 Widget 塞进 `Stack`，避免缺少 barrier、焦点陷阱和路由返回行为。
- Dialog/Sheet 不改变 GoRouter URI，不进入 GoRouter 路由表。
- Toast 不属于业务覆盖层栈，只通过根级 Sonner 显示。

### 3.3 文字架构图

```text
main.dart
└─ UncontrolledProviderScope
   └─ FocusTrailApp
      └─ ShadApp.router
         ├─ routerConfig：现有 GoRouter
         ├─ theme / darkTheme：AppShadTheme
         ├─ themeMode：material_ui.ThemeMode（转换自 appThemeModeProvider）
         ├─ localizationsDelegates：flutter 版三个默认 delegate（P2 适配）
         └─ builder（ShadToaster + ShadSonner 由 ShadApp 自动挂载）
            └─ Theme(data: AppTheme)：迁移期 flutter Material 兼容桥
               └─ AppFrame：430dp 居中画框
                  └─ DesignTokensScope
                     └─ GoRouter Router
                        └─ StatefulNavigationShell
                           ├─ PopScope：优先关闭业务覆盖层
                           └─ Stack
                              ├─ Material Scaffold（P3–P10 兼容宿主，P11 → AppScaffold）
                              │  ├─ 当前 Tab 页面
                              │  │  └─ AppPage / FullscreenPage
                              │  └─ BottomNav：保留自定义胶囊视觉
                              ├─ OverlayHost：全屏业务页面
                              ├─ OverlayPresenter：ShadDialog / ShadSheet
                              └─ OnboardingFlow

feature
├─ 使用 core 薄封装，不直接使用 raw shadcn
├─ 通过 OverlayAPI 打开页面、Sheet、Dialog
└─ 不直接 import Material，不直接调用 Material 覆盖层 API

app/platform/compat
└─ 唯一允许接触 Material ThemeData、material_ui/cupertino_ui 的兼容层
```

---

## 4. 前置阶段：SDK、CI 与基线

### 4.1 当前阻塞项

当前 CI 固定 Flutter `3.41.9`，而 `shadcn_ui 0.61.2` 要求：

- Flutter `>=3.47.0`
- Dart `>=3.11.0`

因此必须先升级 SDK，再引入 shadcn_ui。

### 4.2 P0：建立迁移基线

执行清单：

1. 记录当前 Flutter、Dart、`pubspec.lock` 和 Git 基线。
2. 在未改 UI 的状态下运行（实际执行统一走 `tool/run_gates.mjs`，见 §10.0；下列命令仅列门禁清单）：
   - `dart format --set-exit-if-changed .`
   - `flutter analyze`
   - ~~`dart run custom_lint`~~（见执行补充决议：Dart 3.11 与 riverpod_lint 2.6.5 不兼容导致卡死，已移除该门禁）
   - `dart run tool/check_layers.dart`
   - `flutter test --exclude-tags golden`
   - `flutter test --tags golden`
   - `flutter build web --release`
   - `flutter build apk --debug`
3. 记录 Web release gzip、Android APK 体积、冷启动和核心页面帧耗时。
4. 输出 Material/自制标准控件清单，作为后续“只减不增”的基线。
5. 确认地图、音频、通知、分享、相册插件的平台支持矩阵。

**回滚点 R0：** 尚未修改依赖和代码；基线失败先修复现有问题。

### 4.3 P1：升级 Flutter，暂不引入 shadcn_ui

1. 本地（独立副本）和 CI 统一锁定 Flutter `3.47.9`（Dart 3.13.7）——见文首执行补充决议。
2. 若 `3.47.9` 与现有插件不兼容，再评估 `3.47.x` 其他补丁或 `3.50.1`（需重新评估稳定性）；不得回退 `3.50.0`。
3. 不得继续使用 `3.41.9` 绕过依赖约束。
4. CI 四个现有 job 统一锁定同一版本，并增加版本断言。
5. 升级后重新执行 P0 全部门禁。
6. 本阶段不改 UI、provider、数据库或业务逻辑。

**进入 P2 条件：**

- SDK 满足 shadcn_ui 0.61.2。
- 现有测试全绿。
- Web 与 Android 构建通过。
- 地图、音频、通知、分享完成基本冒烟。

**回滚点 R1：** 单独回退 CI 版本和本地 SDK，不触碰业务代码。

### 4.4 P2：依赖与根集成技术验证

1. 在 `pubspec.yaml` 精确锁定 `shadcn_ui: 0.61.2`。
2. 直接使用的 Lucide 图标包按解析结果显式锁定。
3. 不做无关依赖整体升级。
4. 验证：
   - `ShadApp.router + routerConfig` 与 GoRouter 共用。
   - 明暗主题与现有主题模式 provider。
   - `ShadThemeData` 颜色、字体、圆角、尺寸和 `ShadTextTheme` 映射。
   - 根级 `ShadSonner` 与中文 `ShadLocalizations`。
   - `ShadSheet` 的滚动、拖动关闭、安全区和键盘 inset。
   - `showShadDialog` alert 变体 / `showShadSheet` 与 `OverlayController` 的状态同步。
   - Material/Shadcn 混合渲染期间，旧页面主题不漂移。
   - MapLibre、通知、音频、分享在 Web/Android 正常初始化。
5. 验证 Dialog/Sheet 的焦点、barrier、返回键和 Semantics 不逃逸到下层页面。

**回滚点 R2：** 单独回退 shadcn_ui、图标依赖和锁文件；已验证的 SDK 升级可保留。

---

## 5. 目录与主题设计

### 5.1 主题文件

| 路径 | 职责 |
|---|---|
| `lib/app/theme/design_tokens.dart` | 保留现有 9 个颜色 token；增加间距、圆角、控件高度和交互状态语义 token |
| `lib/app/theme/app_text_styles.dart` | 从现有 `app_theme.dart` 提取字体和 `AppTextStyles`，作为唯一字体定义源 |
| `lib/app/theme/app_shad_theme.dart` | 生产 `ShadThemeData` 的 `AppShadTheme` 工厂 |
| `lib/app/theme/shad_color_scheme.dart` | 将 FocusTrail token 映射为 `ShadColorScheme` |
| `lib/app/theme/design_tokens_scope.dart` | 通过 `InheritedWidget` 向自定义绘制和旧页面提供同一份 token |
| `lib/app/theme/motion.dart` | 语义化动效 token；标准控件与特色动效向其收敛 |
| `lib/app/theme/app_theme.dart` | 迁移期 Material ThemeData 兼容工厂，只从 `DesignTokens` 派生；P11 移除 |
| `lib/app/platform/compat/material_theme_bridge.dart` | 唯一 Material ThemeData 根级兼容桥，迁移期服务旧页面和插件 |

### 5.2 颜色映射

| FocusTrail token | Shadcn 语义 |
|---|---|
| `bgCanvas` | `background` |
| `inkPrimary` | `foreground` / `cardForeground` |
| `bgSurface` | `card` |
| `bgElevated` | `popover` / `secondary` / `accent` |
| `inkSecondary` | `secondaryForeground` / `mutedForeground` |
| `inkMuted` | 弱化文本、装饰图标、禁用文本 |
| `hairline` | `border` / `input` |
| `ctaBg` | `primary` |
| `ctaInk` | `primaryForeground` |

新增语义 token：

- `focusRing`：键盘焦点环。
- `scrim`：覆盖层遮罩。
- `hover` / `pressed` / `selected`：交互状态。
- `destructive` / `destructiveForeground`：清空、重置、丢弃。
- `success` / `successForeground`：成功反馈。

正文和重要控件文字使用 `inkSecondary` 或更高对比度颜色；`inkMuted` 不用于关键正文。

### 5.3 尺寸与动效

- 间距：4 / 8 / 12 / 16 / 24 / 32dp。
- 输入和普通控件圆角：10–12dp；卡片 16dp；特色容器 24dp；胶囊只用于导航和标签。
- Android 标准点击区域至少 48dp，iOS 至少 44pt；主 CTA 48dp。
- 36dp 以下紧凑控件只允许出现在宽屏指针环境，并保留外层点击热区。
- 动效使用语义 token：`press`、`hover`、`selection`、`overlayEnter`、`overlayExit`、`pageTransition`、`continuousAmbient`。
- 普通状态切换 120–180ms；Sheet/Dialog 进入约 250ms、退出约 200ms；退出不快于进入。
- 只动画 `opacity/transform` 等非布局属性；按压反馈不改变控件布局边界。
- `MediaQuery.disableAnimations` 与用户 `animationQuality` 共同决定是否降级；系统减少动效优先。
- 图标统一迁移到 Lucide；导航 24dp，常规 20dp，紧凑操作 18dp，并统一线宽。

### 5.4 页面骨架

| 路径 | 决策 |
|---|---|
| `lib/app/scaffolding/app_scaffold.dart` | 自建无 Material Scaffold；负责背景、安全区、键盘 inset、底部导航孔位和页面几何 |
| `lib/core/widgets/app_page.dart` | 普通页面容器；统一滚动、padding、loading/error/empty 插槽 |
| `lib/core/widgets/fullscreen_page.dart` | 保留 56dp 头部、44dp 返回热区、标题、trailing、bottomBar 和 430dp 正文约束 |
| `lib/app/app_frame.dart` | 保留现有 430dp 居中画框 |
| `lib/app/app_shell.dart` | 只负责 Tab、Scaffold（P3–P10 兼容宿主，P11 → AppScaffold）、BottomNav、OverlayHost、OnboardingFlow 和 PopScope 组合 |

### 5.5 标准控件公共层

新增薄封装，只处理 FocusTrail 的尺寸、状态、语义和业务常用组合，不复制 shadcn 绘制实现：

- `lib/core/widgets/app_button.dart`
- `lib/core/widgets/app_icon_button.dart`
- `lib/core/widgets/app_input.dart`
- `lib/core/widgets/app_select.dart`
- `lib/core/widgets/app_segmented_control.dart`
- `lib/core/widgets/app_switch.dart`
- `lib/core/widgets/app_slider.dart`
- `lib/core/widgets/app_progress.dart`
- `lib/core/widgets/app_spinner.dart`
- `lib/core/widgets/app_surface.dart`
- `lib/core/widgets/app_action_surface.dart`
- `lib/core/widgets/app_action_row.dart`
- `lib/core/widgets/app_separator.dart`
- `lib/core/widgets/app_section_header.dart`
- `lib/core/widgets/app_typography.dart`

规则：

- feature 不自行组合出第二套按钮、输入框或弹窗样式，也不直接使用 raw shadcn 组件。
- 自定义可点击卡片使用 `AppActionSurface`，由公共层统一 Focus、Semantics、键盘和按压反馈。
- `primary_button.dart`、`modal_ui.dart`、`bottom_sheet.dart` 完成引用迁移后删除。
- 只为有项目默认值、语义或业务组合的组件创建封装；纯转发层不进入公共 API。

### 5.6 Overlay、Dialog、Sheet、Toast 公共入口

| 路径 | 职责 |
|---|---|
| `lib/app/overlay/overlay_controller.dart` | 继续作为业务覆盖层唯一状态源；新增 ConfirmDialog、标准 Sheet 类型 |
| `lib/app/overlay/overlay_host.dart` | 渲染全屏业务页面 |
| `lib/app/overlay/overlay_presenter.dart` | 监听状态并调用 `showShadDialog` / `showShadSheet`，返回后同步状态 |
| `lib/app/overlay/overlay_api.dart` | feature 唯一入口：打开页面、Sheet、确认框、关闭栈顶 |
| `lib/app/overlay/app_confirm.dart` | `AppConfirm` 统一封装 alert 变体、初始焦点和危险操作语义 |
| `lib/app/feedback/toast.dart` | `showAppToast`，只委托给 ShadSonner |
| `lib/app/app.dart` | 根级挂载 ShadSonner |

明确规则：

1. feature 不直接调用 `showShadDialog`、`showShadSheet`、`showDialog`、`showModalBottomSheet`。
2. 所有阻挡页面或形成业务页面的覆盖层必须进入 `OverlayController`。
3. 保留现有“同 runtimeType 替换并置顶”的行为。
4. Android 返回、Web 浏览器返回和关闭按钮统一关闭对应层。
5. Toast 不属于业务覆盖层栈；最多同时显示 3 条，重复消息去重，危险操作可携带撤销动作。

---

## 6. 组件映射表

| 现有组件或 API | 目标 |
|---|---|
| `MaterialApp.router` | `ShadApp.router + GoRouter routerConfig` |
| Material `Scaffold` | `AppScaffold` |
| `AppBar` / `SliverAppBar` | `FullscreenPage` 或 `AppPage + CustomScrollView` 自绘头部 |
| `FilledButton` | `AppButton(primary)` → `ShadButton` |
| `OutlinedButton` | `AppButton(outline)` |
| `TextButton` | `AppButton(ghost)`；低强调链接使用 link 变体 |
| `IconButton` | `AppIconButton` → `ShadIconButton` |
| `TextField` | `AppInput` → `ShadInput` |
| 多行输入 | `ShadTextarea` |
| `DropdownButton` / `ModalDropdown` | `AppSelect` → `ShadSelect` |
| 2–4 个短选项 | `AppSegmentedControl` → 单选 `ShadToggleGroup` |
| 5 个以上或长文案选项 | `AppSelect` → `ShadSelect` |
| `Switch` / 自制 `_Switch` | `AppSwitch` → `ShadSwitch` |
| `Slider` / `SliderTheme` | `AppSlider` → `ShadSlider` |
| `Divider` | `AppSeparator` → `ShadSeparator` |
| `LinearProgressIndicator` | `AppProgress` → `ShadProgress` |
| `CircularProgressIndicator` | `AppSpinner`，使用 Framework 轻量绘制 |
| `Card` / `Material + InkWell` | `AppSurface` / `ShadCard`；可点击时补 Focus、Semantics、键盘和状态 |
| `InkWell` / `InkResponse` | `AppActionSurface` 或 shadcn Button |
| `showModalBottomSheet` / `AppBottomSheet` | `AppSheet` → `ShadSheet` |
| Material Drawer 需求 | 不使用 Drawer；统一使用 `ShadSheet` |
| `showDialog` / `_ConfirmRow` | `AppConfirm` → `showShadDialog(variant: ShadDialogVariant.alert)` |
| `SnackBar` / `ScaffoldMessenger` / `_notice` | `showAppToast` → `ShadSonner + ShadToast` |
| Material Icons | Lucide 图标；测试改按 key/语义定位 |
| `Theme.of(context)` | `ShadTheme.of(context)` 或 `DesignTokensScope` |
| `ModalCard` | `AppSurface` / `ShadCard` |
| `ModalPillButton` / `ModalPrimaryAction` | `AppButton` 的 outline/primary 变体 |
| `_StepButton` | `AppIconButton` 的减/加操作 |
| `_ActionRow` / `_ConfirmRow` | `AppActionRow` / `AppConfirm` |

### 6.1 明确保留的特色界面

- `HomeView` 的 `_FocusRingPainter` 和目标环。
- MapLibre 地图及地图交互。
- 海拔剖面。
- 木屋场景和 idle 动画。
- 专注 HUD 核心绘制。
- 结算海报、分享海报、明信片导出绘制。
- 底部导航胶囊的几何、毛玻璃和位移动效。
- 430dp 居中画框。
- 反相图片和现有品牌排版。

这些区域只替换其中的标准按钮、输入、选择、进度、Toast 和交互语义。

---

## 7. 试点阶段

### 7.1 P3：基础架构迁移

1. `lib/app/app.dart` 切换到 `ShadApp.router`。
2. 保留 GoRouter、`AppFrame`、主题模式 provider 和 debug banner 配置。
3. 完成 `AppShadTheme`、`DesignTokensScope`、`AppScaffold`、`AppPage`、`FullscreenPage`。
4. ~~`lib/app/app_shell.dart` 移除 Material `Scaffold`~~ → **修订**：保留 Material `Scaffold` 作为过渡期兼容宿主到 P11（见文首 P3 时序修订），`AppScaffold` 已建好但不启用；保留 Stack、Tab、BottomNav、OverlayHost、OnboardingFlow。
5. 保留覆盖层优先消费返回事件的 `PopScope` 行为。
6. 建立 overlay/dialog/sheet/toast 公共入口。
7. 建立组件画廊：Button、IconButton、SegmentedControl、Switch、Surface、Progress、Confirm、Toast 的唯一参考样式。
8. 测试 Harness 从 Material 测试壳切换到 Shadcn 测试壳。

**回滚点 R3：** 根节点、主题和骨架作为独立提交整体回退；业务 feature 尚未开始迁移。

### 7.2 P4：SettingsView 试点

目标文件：`lib/features/settings/ui/settings_view.dart`

| 编号 | 改造项 | 执行决策 | 验收点 |
|---|---|---|---|
| S1 | 页面骨架 | 使用 `AppPage` | 滚动、安全区、键盘、430dp 画框正常 |
| S2 | `_Group` | 使用 `AppSurface/ShadCard + AppSectionHeader` | 四组设置一致，分组标题可被 Semantics 识别 |
| S3 | `_RowDivider` | 替换为 `AppSeparator` | 深浅主题、大字体下不断裂 |
| S4 | 主题双选 `_Choice` | 使用 `AppSegmentedControl`，图标改 Lucide | 明暗切换、选中态、焦点和语义正确 |
| S5 | 换算 50/100/200m | 使用 `AppSegmentedControl` | 三个选项可见，当前值可朗读 |
| S6 | 每日目标 `_StepButton` | 使用两个 `AppIconButton` | 15–240 边界禁用，每次 15 分钟，44dp 热区 |
| S7 | 宽限期 10/20/60/关闭 | 使用 `AppSegmentedControl` | 四项短文案可见，“关闭”语义明确 |
| S8 | 两个自制 `_Switch` | 使用 `AppSwitch` | label、value、enabled、toggled 语义完整 |
| S9 | 登录/退出操作 | 使用 `AppActionRow` | 整行焦点唯一，退出有危险提示 |
| S10 | 导出、重看引导、恢复购买 | 使用 `AppActionRow + AppSpinner` | loading 防重复点击，错误不吞掉 |
| S11 | 重置/清空 `_ConfirmRow` | 改为 `AppConfirm/ShadAlertDialog` | 初始焦点在取消，说明数据影响 |
| S12 | `_notice` / `_toast` | 删除页内反馈状态，改用 `showAppToast` | 反馈不改变页面高度，可被 Semantics 感知 |
| S13 | 加载态 | 使用 `AppSpinner` 或 `AppProgress` | 不出现 Material 默认进度组件 |
| S14 | provider 与持久化 | 保持不变 | 不新增状态迁移，不改变默认值 |

Settings 禁止事项：

- 不保留私有标准控件。
- 不使用 Material Icon 作为测试定位依据。
- 不保留页内 `_notice` 作为第二套 Toast。
- 不改变设置项业务含义。

### 7.3 P5：HomeView 试点

目标文件：`lib/features/home/ui/home_view.dart`

| 编号 | 改造项 | 执行决策 | 验收点 |
|---|---|---|---|
| H1 | 页面骨架 | 使用 `AppPage`（外壳 Scaffold 兼容宿主保留到 P11） | 页面自身无 Material Scaffold/AppBar |
| H2 | `_CircleIconButton` | 替换为 `AppIconButton` | 设置入口 44dp 热区、焦点、语义正常 |
| H3 | 继续徒步、挑选路线、恢复计时 | 使用 `AppButton(primary)` | 保留 48dp 主 CTA 和业务条件 |
| H4 | 换一条路线 | 使用 `AppButton(outline)` | 与主 CTA 层级清晰 |
| H5 | 丢弃快照 | 使用 ghost/destructive 变体 | 危险语义明确，必要时进入 AppConfirm |
| H6 | `_SnapshotCard` | 容器改 `AppSurface`，操作改 AppButton | 快照恢复/丢弃流程不变 |
| H7 | `_ActiveJourneyCard` | 保留图片、渐变、标题和里程；进度改 `AppProgress` | activeTrek、activeRoute、nextMilestone 不变 |
| H8 | `_StarterCard` 路线行 | InkWell 改 `AppActionSurface` | 整行键盘可达，按压反馈一致 |
| H9 | `_TodayFocusCard` | 保留数据布局，统一文字、容器和标准操作 | todayMinutes 等业务数据不变 |
| H10 | `_FocusRingPainter` | 原样保留 CustomPainter | 不替换为 ShadProgress；补 progress value 语义 |
| H11 | Material Icons | 迁移到 Lucide | 保留稳定 key，测试按 key/语义定位 |
| H12 | loading/error/empty | 使用 AppPage 状态插槽 | 不出现 Material 默认进度或错误页 |
| H13 | 动画 | 保留业务动画，标准控件使用 FtMotion | 禁止用 pumpAndSettle 等待持续动画 |

Home 验收重点：

- 有活动旅程、无活动旅程、有快照、无快照四种状态。
- 明暗主题。
- 320/390/430dp 和宽屏 430dp 居中。
- 文字缩放至 200%。
- Web 鼠标 hover、键盘 Tab、Enter/Space。
- Android 真机触摸与 TalkBack。

---

## 8. 后续完整迁移阶段

### 8.1 阶段总表

| 阶段 | 范围 | 主要文件 | 前置依赖 |
|---|---|---|---|
| P6 | Explore + 地图边界 | explore_view、explore_search_panel、route_detail_sheet | AppInput、AppSheet、AppProgress、FullscreenPage |
| P7 | Focus Session | departure_config_sheet、focus_session_view | AppSlider、AppInput、AppButton、FullscreenPage |
| P8 | Settlement / Archive / TrekReport | settlement_view、archive_view、trek_report_view | AppToast、FullscreenPage、AppProgress |
| P9 | Collection / Cabin | 三本图鉴、cabin_view、三个 modal | AppSurface、AppInput、AppProgress、AppToast |
| P10 | Onboarding / Store | onboarding_flow、store_view | core 标准控件稳定 |
| P11 | 清理与收口 | Material import、Material Icons、旧封装、测试 Harness、CI | 所有 feature 完成 |

### 8.2 P6：Explore

文件：

- `lib/features/explore/ui/explore_view.dart`
- `lib/features/explore/ui/widgets/explore_search_panel.dart`
- `lib/features/explore/ui/route_detail_sheet.dart`

执行：

1. 搜索框迁移到 `AppInput`，保留 `explore-search` key。
2. `SliverAppBar` 改为 `FullscreenPage/AppPage + CustomScrollView`。
3. 路线详情按钮、分割线、加载和确定进度迁移。
4. 地图实现不重写；插件兼容只进入 `app/platform/compat`。
5. 海拔图保持 CustomPainter。
6. 验证键盘、搜索焦点、地图平移和 Sheet 关闭不抢手势。

### 8.3 P7：Focus Session

> **P7 实测决议（2026-11-26）**：
> - **AppSlider 改为受控实现**：原 P3 版本用 `ValueKey<double>(value)` 重建 ShadSlider 同步外部值，实测会在连续拖动时每次回调都重建元素、中断手势。改为 StatefulWidget 内部持有 `ShadSliderController`，外部值变化经 `didUpdateWidget` 同步（值相等时跳过），拖动不中断；键盘方向键增减由 ShadSlider 内建支持。AppSlider 此前零消费方，本阶段为首次启用。
> - **ShadSlider 交互模型**：轨道仅响应 tap 定位（`onTapDown`），pan 手势只绑定在 thumb 上；且首个越过 slop 的 move 事件只完成 arena 裁决（`onPanStart`），`onPanUpdate` 从第二个 move 事件起连续触发。测试的边界钳制用轨道 tap（tapAt 左右端内缩 1px）+ thumb 起手两步 move 验证。
> - **出发配置骨架**：DepartureConfigSheet 为全屏覆盖层页（非底部抽屉），统一骨架落地为 `FullscreenPage`（返回 44dp AppIconButton，key `fullscreen-back`）；倒计时遮罩保留为 Stack 顶层。原 §8.3 第 3 条「使用统一 AppSheet」按此解释执行，信息架构零改动。
> - **测试定位迁移**：focus_flow_test 的 `TextField→AppInput`、`Icons.close→LucideIcons.x`、`arrow_back_ios_new→Key('fullscreen-back')`；新增「时长滑块：键盘方向键增减与边界值钳制」用例（§9.1）。explore_flow_test 的返回按钮定位同步修正。

文件：

- `lib/features/focus_session/ui/departure_config_sheet.dart`
- `lib/features/focus_session/ui/focus_session_view.dart`

执行：

1. `TextField/FilledButton/TextButton/Divider` 全部迁移。
2. Slider 和 `SliderTheme` 迁移为 `AppSlider`。
3. 出发配置统一骨架（全屏页走 `FullscreenPage`，见上方 P7 实测决议）。
4. 专注 HUD 保留自定义绘制。
5. 验证 Slider 拖动与滚动、计时返回、loading 防重复、Web 键盘和真机触摸（自动化部分已过；真机后续人工验收）。

### 8.4 P8：Settlement / Archive / TrekReport

文件：

- `lib/features/settlement/ui/settlement_view.dart`
- `lib/features/archive/ui/archive_view.dart`
- `lib/features/archive/ui/trek_report_view.dart`

执行：

1. 删除全部 `SnackBar/ScaffoldMessenger`，迁移到 `showAppToast`。
2. 按钮、进度、加载、可点击行统一迁移。
3. 结算海报与分享导出绘制保持不变。
4. 验证 Toast 在覆盖层关闭后仍可见、不重复、不遮挡底部主动作。

> **P8 落地说明**：`settlement_view` 的 `ScaffoldMessenger/SnackBar` 全部替换为 `showAppToast`（失败提示用 `destructive`）；可点击卡片改 `AppActionSurface`，统计折叠行改 `AppActionRow`，进度改 `AppProgress`，海报预览按钮改 `AppButton`。`archive_view` 骨架改 `AppPage`，列表分段改 `AppSegmentedControl(expand: true)`，旅程卡片改 `AppActionSurface`；`trek_report_view` 骨架改 `FullscreenPage`，滑块改 `AppSlider`，分割线改 `AppSeparator`。四个文件的 Material import 与 legacy allowlist 条目已同步移除。

### 8.5 P9：Collection / Cabin

文件：

- `lib/features/collection/ui/encounter_book_view.dart`
- `lib/features/collection/ui/achievement_book_view.dart`
- `lib/features/collection/ui/souvenir_book_view.dart`
- `lib/features/cabin/ui/cabin_view.dart`
- `lib/features/cabin/ui/modals/journal_modal.dart`
- `lib/features/cabin/ui/modals/photo_album_modal.dart`
- `lib/features/cabin/ui/modals/base_stats_modal.dart`

执行：

1. SnackBar、CircularProgressIndicator、LinearProgressIndicator、Divider 全部替换。
2. 木屋场景和点击热区绘制保留，交互外壳迁移。
3. 日记输入使用 AppInput/ShadTextarea。
4. Modal 统一通过 OverlayController/OverlayHost 呈现。

### 8.6 P10：Onboarding / Store

文件：

- `lib/features/onboarding/ui/onboarding_flow.dart`
- `lib/features/store/ui/store_view.dart`

执行：

1. 只迁移标准按钮、卡片、选择、加载和反馈。
2. 保留引导视觉和商店商品布局。
3. 验证首次启动、购买恢复、失败 Toast、覆盖层与 Tab 导航关系。

### 8.7 P11：清理与收口

1. 删除 `primary_button.dart`、`modal_ui.dart`、`bottom_sheet.dart` 中遗留 Material 实现。
2. 完成 BottomNav 的 `InkResponse` 替换，保留毛玻璃几何和稳定 key。
3. `lib/app/navigation_tab.dart` 的 Material Icons 改为 Lucide。
4. 检查 `uses-material-design`；仅插件或构建确需时保留。
5. 删除测试中的 MaterialApp/Scaffold Harness。
6. 移除 layer checker 全部临时 legacy allowlist。
7. **原子切换**：`app_shell.dart` 的 Material `Scaffold → AppScaffold`，同时移除 `app.dart` builder 内的 flutter `Theme(data: AppTheme)` 兼容桥（见文首 P3 时序修订）。此时业务 Material 控件已清零，页面不会失去 ink 祖先。
8. 补齐 shadcn_ui MIT 许可证声明。

---

## 9. 测试策略

### 9.1 现有测试适配

| 测试 | 适配决策 |
|---|---|
| `test/features/settings/settings_test.dart` | 保留业务流程；主题断言改 ShadTheme/DesignTokens；控件改按 key 和语义定位 |
| `test/features/navigation_test.dart` | 保留四 Tab、URI 不变、PopScope、BottomNav 几何和 430dp 断言 |
| `test/helpers/app_harness.dart` | 改用 ShadApp.router/AppScaffold；保留内存数据库、固定时钟和视口 |
| `test/golden/visual_baseline_test.dart` | 现有 CustomPainter Golden 保留；SDK 像素变化逐项确认，不批量更新 |
| `test/widget_test.dart` | 改 Shadcn/AppScaffold Harness，验证 token 映射 |
| `test/core/widgets/bottom_nav_test.dart` | 保留宽度、DPR、文字缩放、减少动画、明暗、焦点与语义覆盖 |
| `test/features/cabin/base_modals_test.dart` | 不再按 `TextField` 类型定位，改按 AppInput key/语义 |
| `test/features/focus_session/focus_flow_test.dart` | Slider 增加键盘与边界值测试 |

### 9.2 Widget 测试

先以组件画廊确定唯一参考样式，再迁移页面。每个迁移后的标准控件至少覆盖：

- 默认、hover、pressed、focused、disabled、loading。
- 明暗主题。
- 390dp 和 320dp。
- 文字缩放 100%/200%。
- 点击、键盘 Enter/Space、焦点移动。
- 危险操作确认和取消。
- Toast 成功、失败、重复消息。
- Sheet 拖动关闭、barrier 点击、返回键。
- Dialog 关闭后焦点返回触发元素。

### 9.3 Semantics 与无障碍

- 图标按钮具有明确 label。
- Switch 提供 label、value、enabled、toggled。
- Slider 提供当前值、范围和增减语义。
- SegmentedControl 提供选中状态和组标签。
- 目标环提供 progress value。
- Dialog/Sheet 打开后焦点进入覆盖层，关闭后返回原焦点。
- 危险操作不能仅用红色表达。
- Web 可用键盘完成主要操作。
- Android 真机使用 TalkBack 检查主要流程。

### 9.4 Golden

新增覆盖：

- AppButton 全部变体和状态。
- AppInput/AppSelect/AppSwitch/AppSlider。
- Dialog、底部 Sheet、Toast。
- SettingsView 明暗主题。
- HomeView 四种主要业务状态。

约束：

- 固定字体、DPR、视口、主题、时钟和动画状态。
- 不纳入网络地图、平台视图、真实时间和随机数据。
- 继续以 Windows 作为唯一 Golden 参考环境。
- 只基准必要区域，避免重复整套业务绘制。

### 9.5 持续动画与 `pumpAndSettle`

1. 测试 Harness 提供“关闭非必要动画”开关。
2. 有界动画使用固定 `pump(Duration)`。
3. 木屋 idle、HUD、持续进度场景禁止无条件 `pumpAndSettle`。
4. 不为通过测试修改生产动画逻辑。

### 9.6 Web 与真机验收

**Flutter Web：**

- Chrome、Edge、Safari 最新稳定版。
- 320/390/430dp 和宽屏 1024dp 以上。
- 键盘焦点、hover、文本输入、Sheet 键盘交互。
- 浏览器前进/后退与 GoRouter URI。
- 地图初始化、字体加载、Toast 和 Dialog 层级。
- 无 Material 默认控件闪烁。

**Android 真机：**

- 主流尺寸和至少一台小屏/低端设备。
- TalkBack、系统返回、键盘、安全区。
- 地图、音频、通知、分享。
- 前台/后台切换后的计时与覆盖层状态。

**iOS 真机：**

- SafeArea、键盘、返回手势、地图和分享。
- CI 增加无签名 iOS 构建或模拟器构建。

### 9.7 性能与包体预算

| 指标 | 验收预算 |
|---|---|
| Web release gzip 增量 | 不超过基线 10%，且不超过 1 MiB |
| Android APK 增量 | 不超过基线 8%，且不超过 2 MiB |
| 首页/设置页冷启动 | 不劣于基线 5% 以上 |
| 页面滚动与交互动效 p95 帧耗时 | 不劣于基线 5% 以上 |
| 10 分钟核心流程内存峰值 | 不增加超过 32 MiB |

测量要求：

- 使用 profile/release，不使用 debug 数据。
- 固定设备、路线数据、主题、网络条件和动画起点。
- Web 检查 `main.js`、字体和图标 tree-shaking。
- Android 检查 APK/AAB 和方法数。
- 超预算先优化导入和主题开销。

---

## 10. CI 门禁

### 10.0 一键门禁脚本 `tool/run_gates.mjs`（P7 后新增，本地执行首选）

所有阶段（P0–P11）的自动化门禁统一通过此脚本执行，**不要逐条手敲命令**：

```bash
cd focustrail_flutter
node tool/run_gates.mjs              # 全量（含 web/apk 构建，约 25 分钟）
node tool/run_gates.mjs --skip-builds  # 快速门禁（pub/format/analyze/layers/tests/golden，约 6 分钟）
```

环境变量可覆盖 SDK 路径：`FLUTTER_BIN` / `DART_BIN`（默认 `D:/flutter-3.47.9/bin/*.bat`）。

行为约定：

1. **严格串行**。两个 `flutter test`/`build` 并发会争抢 `.dart_tool` build 锁，可能把兄弟进程挂死在 loading 阶段（P7 实测挂死 47 分钟）。等待门禁结果时也不要并行手工再跑 flutter 命令。
2. 每步独立超时 + 完整日志落盘 `gates_log/<时间戳>-<步骤>.log`（已 gitignore）。`flutter test` 卡在 loading（进程 CPU 近乎为 0）即视为挂死，超时后自动 `taskkill /T /F` 并重试；仅 golden 步骤允许超时重试一次，其余步骤失败立即中止后续步骤。
3. 步骤顺序：pub-get → format-check → analyze → check-layers → tests（非 golden，`--no-pub`）→ golden（`--no-pub`）→ build-web → build-apk。`--no-pub` 依赖首步 pub-get 保证 package_config 一致；改动 pubspec 后直接跑脚本即可。
4. 任一步骤失败先读 `gates_log/` 对应日志再修，不要凭 exit code 猜。
5. 本脚本只覆盖自动化门禁；真机/多浏览器验收仍按 §10.3 物理设备冒烟人工执行。

### 10.1 `tool/check_layers.dart` 新规则

保留：

- domain 零 Flutter / `dart:ui` 依赖。
- feature 无交叉 import。
- feature 内不得出现 data/domain 子目录。

新增：

1. `domain/data/core/shared/features` 禁止直接 import：
   - `package:flutter/material.dart`
   - `package:flutter/cupertino.dart`
   - `package:material_ui/**`
   - `package:cupertino_ui/**`
2. feature 禁止直接使用 Material `Scaffold`、`ScaffoldMessenger`、`SnackBar`、Material Icons。
3. feature 禁止直接调用 Material 或 shadcn route 级 Dialog/Sheet API。
4. 唯一永久 Material 兼容 allowlist：`lib/app/platform/compat/**`。
5. core 可依赖 shadcn_ui，但不得反向依赖 feature 或 app 私有实现。
6. shared 地图如需 Material 类型，通过 app 兼容桥注入。

迁移期 ratchet：

- 未迁移旧文件可进入临时基线，但必须记录具体 Material import。
- 新文件、新增 import、新增 Material 用法直接失败。
- 每迁移一个 feature，删除对应临时条目。
- P11 后临时基线必须为空，CI 运行严格模式。

### 10.2 Flutter 版本门禁

- 四个现有 job 使用同一精确版本。
- 每个 job 在依赖解析前断言 Flutter 版本。
- 缓存 key 包含 Flutter 版本和 `pubspec.lock`。
- CI 使用锁文件解析。
- 不允许临时切换 Flutter 版本规避失败。

### 10.3 构建矩阵

| Job | 平台 | 触发 |
|---|---|---|
| analyze-test | Linux 或 Windows | 每个 PR |
| layer check | 与 analyze-test 同 job | 每个 PR |
| golden-regression | Windows | 每个 PR |
| build-web | Web release | 每个 PR |
| build-android | Android debug APK | 每个 PR |
| build-ios-no-sign | macOS，无签名构建 | 每个 PR |
| profile-performance | Android profile + Web release | 每日或阶段合并前 |
| size-regression | Web gzip + Android 包体 | 每日 |
| physical-device-smoke | Android 真机；iOS 真机如适用 | 每阶段人工验收 |

### 10.4 合并门禁

- format。
- analyze 无 error/warning。
- ~~custom_lint~~（见执行补充决议：已移除）。
- layer check。
- 非 Golden 全量测试。
- Windows Golden。
- Web release build。
- Android build。
- iOS build。
- 依赖许可证检查。
- 包体和性能预算。

---

## 11. 风险登记

| 风险 | 等级 | 触发信号 | 缓解措施 | 停止/回滚条件 |
|---|---|---|---|---|
| Flutter SDK 升级破坏插件 | 高 | 地图、音频、通知、分享失败 | 先只升级 SDK；3.47.9 失败则评估 3.47.x 其他补丁 | SDK 阶段回退 |
| shadcn 与 GoRouter 根集成冲突 | 高 | URI、Tab、深链接或返回变化 | P2 独立验证；保留 routerConfig 和导航测试 | 不合并根迁移 |
| 纯 shadcn 缺少 Scaffold | 高 | 键盘遮挡、SafeArea、焦点或返回异常 | AppScaffold 独立实现并建立测试矩阵 | 阻塞试点，不退回 feature Scaffold |
| 地图插件依赖 Material 类型 | 高 | shared/map 被迫 import Material | `app/platform/compat` 类型桥，由 app 注入 | 暂停 Explore 批次 |
| Dialog/Sheet 直接渲染缺少模态行为 | 高 | 焦点逃逸、barrier 无效、返回异常 | 统一 OverlayPresenter 路由化呈现 | 阻塞 overlay 迁移 |
| Web 与真机差异 | 高 | 字体、Sheet、Dialog、焦点或触摸不一致 | 浏览器矩阵 + 真机；固定字体和动画 Golden | 试点不得验收 |
| 持续动画导致测试超时 | 中 | 木屋、HUD、目标环测试挂起 | Harness 关闭非必要动画；固定 pump | 只修测试，不改生产动画 |
| shadcn 上游 API 变化 | 中 | 构造器、主题字段或行为变化 | 精确锁版本；升级独立 PR；先读 changelog | 回退依赖和锁文件 |
| 传递依赖被误判 | 中 | 依赖树含 material_ui/cupertino_ui | 允许必要传递依赖；门禁只限制项目源码直接引用 | 不删必要传递依赖 |
| 临时 allowlist 永久化 | 中 | legacy 条目长期存在 | 每阶段删除；P11 强制零 legacy | 禁止最终合并 |
| 主题双源 | 中 | Material Theme 与 ShadTheme 漂移 | DesignTokens 单源；MaterialTheme 仅兼容桥 | 回退主题提交 |
| Toast 层级或语义异常 | 中 | Toast 被遮挡、重复或不朗读 | 根级 Sonner；去重；Semantics 测试 | 暂停反馈入口切换 |
| 包体或性能超预算 | 中 | Web/Android 增量超阈值 | 按需导入；避免整包 barrel；profile 对比 | 优化后重测 |
| Flutter SDK cache 不可写 | 中 | pub/build 在 cache 写入失败 | 区分沙箱写入限制、网络与代码问题 | 标记环境阻塞，不改代码绕过 |
| 误改 React Web 或业务逻辑 | 高 | diff 超出允许路径 | 路径 allowlist；UI 与业务提交分离 | 回退越界提交 |

---

## 12. 各阶段 Definition of Done

| 阶段 | DoD |
|---|---|
| P0 基线 | 现有测试和构建全绿；记录 SDK、锁文件、控件清单、性能和包体基线 |
| P1 SDK | 本地与 CI 一致；满足 shadcn 最低版本；现有功能无回归 |
| P2 技术验证 | 0.61.2 精确锁定；GoRouter、主题、Sonner、Sheet、Dialog、插件冒烟通过 |
| P3 基础架构 | ShadApp.router 根迁移；AppScaffold 建好但不启用（Scaffold 兼容宿主保留到 P11）；overlay/toast 单一入口；组件画廊；Harness 切换 |
| P4 Settings | S1–S14 完成；无私有标准控件；设置流程、Semantics、Golden、Web/真机通过 |
| P5 Home | H1–H13 完成；四种业务状态通过；目标环和业务动画保留；Web/真机通过 |
| P6 Explore | 搜索、详情、地图、海拔图通过；shared 无 Material；键盘和 Sheet 手势无冲突 |
| P7 Focus | Slider、出发配置、HUD、计时返回和 loading 通过；无 Material 标准控件 |
| P8 结果与档案 | SnackBar 清零；海报不变；Toast 层级和重复消息测试通过 |
| P9 Collection/Cabin | 木屋绘制保留；标准控件迁移；Modal 焦点和输入测试通过 |
| P10 Onboarding/Store | 首次启动、购买恢复、商店覆盖层和错误反馈通过 |
| P11 收口 | 全仓零业务 Material import；legacy allowlist 为空；原子执行 `Scaffold → AppScaffold` 并移除 flutter Theme 兼容桥；旧封装和 Material Harness 删除 |

---

## 13. 最终验收清单

### 13.1 架构与依赖

- [ ] 根节点为 `ShadApp.router`，GoRouter `routerConfig` 不变。
- [ ] `shadcn_ui` 精确锁定 0.61.2，MIT 许可证已声明。
- [ ] 业务代码零直接 Material/Cupertino 组件和主题依赖。
- [ ] Material 兼容只存在于 `lib/app/platform/compat`。
- [ ] `material_ui/cupertino_ui` 仅作为必要传递依赖保留。
- [ ] 未引入第二套 UI 库。
- [ ] OverlayController 仍是业务覆盖层唯一状态源。
- [ ] Dialog/Sheet 通过 OverlayPresenter 呈现，不直接塞进 Stack。
- [ ] React Web 项目和根目录 React 配置零改动。

### 13.2 视觉与交互

- [ ] 原 9 个颜色 token 和黑白基调保留。
- [ ] 五族现有字体保留，无 Material TextTheme 业务依赖。
- [ ] 430dp 居中画框保留。
- [ ] 组件画廊成为标准控件的唯一参考样式。
- [ ] 按钮、输入、选择、弹窗、抽屉、Toast 的尺寸、状态和动效统一。
- [ ] 核心流程的加载、空态、错误、成功和禁用状态反馈一致。
- [ ] 地图、海拔图、木屋、专注 HUD、目标环、海报保持自定义绘制。
- [ ] BottomNav 自定义几何保留，交互和 Semantics 已迁移。

### 13.3 功能与测试

- [ ] Settings 四组设置、开关、步进、确认和反馈通过。
- [ ] Home 有/无旅程、有/无快照及恢复流程通过。
- [ ] Explore、Focus、Settlement、Archive、Collection、Cabin、Onboarding、Store 全量迁移。
- [ ] SnackBar、Material Dialog、Material BottomSheet、Material 标准控件清零。
- [ ] Widget、Semantics、Golden、导航、覆盖层、持续动画测试通过。
- [ ] CI analyze/test/layer/golden/Web/Android/iOS 门禁通过（custom_lint 按执行补充决议移除）。

### 13.4 Web 与真机

- [ ] Flutter Web 在 Chrome、Edge、Safari 完成主要流程。
- [ ] Web 键盘、焦点、hover、浏览器返回和 URI 正常。
- [ ] Android 真机完成触摸、TalkBack、返回、键盘、地图、音频、通知和分享验收。
- [ ] iOS 真机完成 SafeArea、返回手势、键盘、地图和分享验收。
- [ ] 320/390/430dp、宽屏、DPR 1/2/3、文字放大 200% 无阻断性溢出。

### 13.5 性能与可维护性

- [ ] Web gzip 与 Android 包体增量在预算内。
- [ ] 冷启动、帧耗时和内存峰值在预算内。
- [ ] shadcn API 有基础 smoke test，后续升级可独立验证。
- [ ] layer checker 严格模式无临时 allowlist。
- [ ] 每阶段保留独立回滚点，工具链、UI 与业务逻辑未耦合提交。

---

## 14. 参考资料

- [Flutter Shadcn UI 官方入门](https://mariuti.com/flutter-shadcn-ui)
- [shadcn_ui pub.dev](https://pub.dev/packages/shadcn_ui)
- [ShadApp.router API](https://pub.dev/documentation/shadcn_ui/latest/shadcn_ui/ShadApp/ShadApp.router.html)
- [ShadThemeData API](https://pub.dev/documentation/shadcn_ui/latest/shadcn_ui/ShadThemeData-class.html)
- [ShadColorScheme API](https://pub.dev/documentation/shadcn_ui/latest/shadcn_ui/ShadColorScheme/ShadColorScheme.html)
- [ShadForm API](https://pub.dev/documentation/shadcn_ui/latest/shadcn_ui/ShadForm/ShadForm.html)
- [showShadDialog API](https://pub.dev/documentation/shadcn_ui/latest/shadcn_ui/showShadDialog.html)
- [showShadSheet API](https://pub.dev/documentation/shadcn_ui/latest/shadcn_ui/showShadSheet.html)
- [Flutter SDK Archive](https://docs.flutter.dev/release/archive)
