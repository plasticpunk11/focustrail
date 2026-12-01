# cozyroom

FocusTrail 第四个 Tab 的 CozyRoom 卧室基地，正式路由为 `/cabin`。

## 职责

- `scene/`：原始 sprite 加载、7×7 等距投影、家具/角色绘制、热区、灯光与动画。
- `controller/cozy_room_controller.dart`：装修选择、相机重置、反馈和家具操作的瞬态状态。
- `ui/cozy_room_base_view.dart`：场景、HUD、奖励动作与快捷菜单组合。
- `ui/widgets/cozy_room_menu.dart`：菜单只返回 `CozyRoomMenuAction`，由页面层执行导航或持久化。
- `ui/widgets/cozy_room_hud.dart`：CozyRoom 自定义 HUD 按钮与金币徽标，保留 Semantics 和 48dp 触摸区。
- `ui/wardrobe_view.dart`、`collectibles_view.dart`、`diary_view.dart`：使用 FocusTrail 设计系统的全屏子页面。

## 边界

- feature 只允许 `ui/`、`controller/` 与 `scene/`；domain 模型/catalog/规则位于 `lib/domain/`，持久化位于 `lib/data/`。
- 只通过 `lib/data/providers.dart` 访问 Provider，不直接 import data 实现或其他 feature。
- 全屏页面通过 `OverlayAPI.openPage()` 打开，由 `app/overlay_host.dart` 组合渲染；确认框使用 `showAppConfirm()`，快捷菜单使用 `showAppSheet()`。
- 场景与 HUD 使用 `CozyRoomPalette`，不读取 FocusTrail 暗色场景 token；子页面使用主题 token 与项目标准控件。
- `orientation` 只表示水平镜像 0/1，不实现四向旋转；家具碰撞使用锚点，不使用 footprint。

## 验证

- `test/features/cozyroom/`：投影、placement、热区、交互、页面、数据与迁移测试。
- `test/golden/cozyroom_golden_test.dart`：场景固定时间点和三个子页面。
- `integration_test/cozyroom_performance_test.dart`：真机首屏、idle、平移和缩放帧时序探针。
