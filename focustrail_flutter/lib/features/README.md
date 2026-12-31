# features — 11 个功能模块

> 每个 feature 只允许 `ui/` 与 `controller/`；禁止 feature 之间交叉 import；跨 feature 复用下沉 `lib/shared/` 或 `lib/core/`。
> 分层规则由 `dart run tool/check_layers.dart` 强制；总图见 [docs/architecture.md](../../../docs/architecture.md)。

| feature | 目录 | 职责 | 入口 | README |
|---|---|---|---|---|
| 旅程 | `home/` | 今日条、旅程入口、推荐路线、成就 | `ui/home_view.dart` | [home](home/README.md) |
| 探索 | `explore/` | 3D 地球 + 2D 地图交接、搜索/筛选、路线详情 | `ui/explore_view.dart`、`globe/explore_map_shell.dart` | [explore](explore/README.md) |
| 日程 | `schedule/` | 日/三日/周网格、拖拽、重复系列、提醒、撤销 | `ui/schedule_view.dart`、`controller/schedule_actions.dart` | [schedule](schedule/README.md) |
| 旅记 | `journal/` | 日记本（山径手记：路标尺 + 记录卡 + 专注出勤月历弹窗、只读详情与图片预览）、成就护照、明信片画廊与翻面 | `ui/journal_page.dart`、`controller/diary_providers.dart` | [journal](journal/README.md) |
| 足迹 | `archive/` | 足迹回顾：日/周/月/自定义区间、同期对比、趋势/时段/标签/坚持日历、记录 Sheet | `ui/archive_view.dart` | [archive](archive/README.md) |
| 专注会话 | `focus_session/` | 计时引擎、地图、音频、里程碑、组队 | `ui/focus_session_view.dart`、`controller/focus_session_controller.dart` | [focus_session](focus_session/README.md) |
| 结算 | `settlement/` | 统计、明信片、海报、分享 | `ui/settlement_view.dart` | [settlement](settlement/README.md) |
| 结伴 | `party/` | 创建、等待厅、合影结算 | `ui/party_create_sheet.dart`、`ui/party_waiting_view.dart` | [party](party/README.md) |
| 引导 | `onboarding/` | 7 屏手记式引导 | `ui/onboarding_flow.dart` | [onboarding](onboarding/README.md) |
| 设置 | `settings/` | 外观、语言、专注、日程、数据、危险操作 | `ui/settings_view.dart`、`controller/settings_controller.dart` | [settings](settings/README.md) |
| 商店 | `store/` | 路线解锁、恢复购买 | `ui/store_view.dart`、`controller/store_controller.dart` | [store](store/README.md) |

## 边界

- 只允许 `ui/` 与 `controller/`；禁止 `data/`、`domain/` 子目录。
- 禁止 import 其他 `features/<b>`；禁止 import `lib/app/**`；禁止 import `lib/dev/**`。
- 数据只通过 `lib/data/providers.dart`；业务数值由 `lib/domain/services` 计算，UI 不自行推导。
- 覆盖层不注册路由：通过 `OverlayController` 打开（见 [overlay 契约](../../../docs/contracts/overlay.md)）。
- 禁止 `Scaffold` / `ScaffoldMessenger` / `SnackBar` / `showDialog` / `showModalBottomSheet` / `showShadDialog` / `showShadSheet`；统一走 `OverlayController` + `core/feedback/toast.dart`。
- 跨 feature 复用下沉 `shared/`（地图、绘画、结伴、overlay、通知）或 `core/`（主题、通用组件、工具）。

## 测试与常见改动

- 测试按 feature 放在 `test/features/<name>/`；纯领域逻辑在 `test/domain/`；共享组件在 `test/shared/`；视觉基准在 `test/golden/`。
- 改 X 跑哪些测试见 [docs/testing.md](../../../docs/testing.md) §测试选择映射；改完跑 `dart run tool/check_layers.dart` + `flutter analyze` + 相关测试。
- 新 feature 清单：建 `ui/` + `controller/` + `README.md`；在 `app/router.dart` / `app_shell.dart` 接入（仅组合根）；补测试；更新 `docs/architecture.md` §3。
- 改共享文件（`data/providers.dart`、`core/theme/*`、`domain/models/*`、ARB）前先读 [docs/agent-workflow.md](../../../docs/agent-workflow.md)。
