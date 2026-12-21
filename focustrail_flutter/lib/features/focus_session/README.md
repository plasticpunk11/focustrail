# focus_session

对应 Web 源：components/DepartureConfigSheet.tsx + FocusSessionView.tsx + FocusTrailMap25D.tsx

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。

## Phase 3 交付说明

- `ui/departure_config_sheet.dart`：标签 CRUD、正倒计时、预设/滑杆、3 档换算（即时写设置）、4 通道混音、防分心、1×/60×、3×700ms 出发倒计时。
- `controller/focus_session_controller.dart`：`FocusTimerEngine` + 墙钟校准 + 生命周期温和暂停 + 5s 快照 + 里程碑 toast + 目标 prompt + 自动/手动结算；UI 不推导业务数值。
- `ui/focus_session_view.dart`：顶部状态条、混音 popover、暂停遮罩、结束确认、滑动 ≥96% 放弃；地图在 Phase 5 接入真实 `TrailMap`。
- `audio/ambient_audio_service.dart`：Phase 8 占位实现（调用点已打通、暂无声音，已登记附录 A）。

## Phase 5 交付说明

- `ui/focus_session_view.dart`：地图替换为 `shared/map/trail_map.dart` 的 `focus` 模式；透传 `settings.mapStyle/theme/animationQuality`，暂停/结算时冻结相机。
- 2026-12-21 架构收敛：WebView 真 3D 栈整体下线，专注页与探索页统一走原生 `TrailMap`，不再有 WebView/原生两条路径与回退状态机。地图视觉方案（中性灰纸 + 墨线）见 `docs/focus-session-map-visual-redesign.md`。
- 地形/轨迹参数位于 `shared/map/focus_extras.dart`，feature 不直接操作地图控制器。
- 真实地图在测试环境回退离线示意图；真机并排与帧率验收见迁移计划 Phase 9。