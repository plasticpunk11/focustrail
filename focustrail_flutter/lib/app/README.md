# app — 组合根（composition root）

> 只做装配与全局协调，不放业务逻辑与 feature UI。入口：`main.dart` → `FocusTrailApp`（`lib/app/app.dart`）。
> 总图见 [docs/architecture.md](../../../docs/architecture.md) §2 / §5；覆盖层契约见 [docs/contracts/overlay.md](../../../docs/contracts/overlay.md)。

## 职责

| 文件 | 职责 |
|---|---|
| `app.dart` | `FocusTrailApp`：`ShadApp.router`、主题/语言（读 `settingsProvider`）、`appThemeModeProvider`、`NotificationBootstrap`、`JournalFeedbackHost`、`AppFrame` |
| `bootstrap.dart` | `warmUpApp(container)`：非 Web 预热 `ambientAudioProvider.warmUp()`（组合根可 import feature） |
| `error_boundary.dart` | 全局错误边界：`FlutterError.onError` / `PlatformDispatcher.instance.onError` / `runZonedGuarded`，最小结构化日志上报（`focustrail.error`） |
| `router.dart` | `routerProvider`：`StatefulShellRoute` + 5 个主 Tab（`AppTab`），覆盖层不注册路由 |
| `app_shell.dart` | 5 Tab 外壳：`BottomNav`、常驻 `OverlayHost/OverlayStage`、`OnboardingHost`、`PlanReminderCoordinator`、Tab 视差 |
| `overlay_host.dart` | 把 `OverlayController` 栈投影到 `OverlayStage`；10 个 `AppOverlay` 分支与语义标题 |
| `overlay_stage.dart` | 覆盖层四相位（entering/active/exiting/covered）与可打断转场帧 |
| `onboarding_host.dart` | 引导容器级淡入淡出（240ms），内部页面切换由 `OnboardingFlow` 负责 |
| `notification_bootstrap.dart` | 通知通道初始化、点击回调、冷启动点击 → 预填出发 |
| `plan_reminder_coordinator.dart` | 监听日程/开关/会话/标签变化，串行重排提醒 |
| `tab_branch_container.dart` | Tab 揭示式切换（旧页 180ms 淡出，不位移；非活动分支 Offstage） |
| `app_frame.dart` | 430dp 居中画框（平板/折叠屏） |
| `scaffolding/app_scaffold.dart` | 自建页面骨架（无 Material Scaffold） |
| `theme/` | `AppShadTheme`（DesignTokens → shadcn 主题）、`ShadColorSchemeMapper` |

## 非职责

- 不实现 feature 业务/页面；不直接访问 drift/repository（只经 `data/providers.dart`）。
- 不新增第二套导航源；覆盖层不注册路由。
- 不放测试专用实现（放 `test/support/`）。

## 依赖与测试

- 依赖：全部层（组合根）；`main.dart` 只 import `app/`（`check_layers` 规则 13）；globe POC 独立入口在 `lib/dev/globe_scene_poc_main.dart`。
- 测试：`test/app/`（`app_locale_test`、`error_boundary_test`、`notification_bootstrap_test`、`onboarding_host_test`、`overlay_stage_test`、`tab_branch_container_test`）、`test/features/navigation_test.dart`、`test/core/overlay_controller_test.dart`、相关 golden。

## 常见改动

- 加 Tab：`core/navigation/app_tab.dart` 枚举 + `router.dart` 分支 + `app_shell.dart` 底栏；更新 `docs/architecture.md` §3。
- 加覆盖层：按 [overlay 契约](../../../docs/contracts/overlay.md) 改 4 处（类型、Host、motion、语义/测试）。
- 改主题：`theme/app_shad_theme.dart` / `shad_color_scheme.dart`；跑主题/视觉 golden。
- 改启动：`main.dart` 只保留容器创建、`runGuardedApp`（安装错误边界 + `warmUpApp` + `runApp`）与 `FocusTrailApp`；POC 在 `lib/dev/globe_scene_poc_main.dart`，预热在 `app/bootstrap.dart`，错误边界在 `app/error_boundary.dart`。
