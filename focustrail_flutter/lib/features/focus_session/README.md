# focus_session

对应 Web 源：components/DepartureConfigSheet.tsx + FocusSessionView.tsx + FocusTrailMap25D.tsx

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。

## Phase 3 交付说明

- `ui/departure_config_sheet.dart`：出发抽屉两步向导壳、状态/预填/出发倒计时与配置组装；具体区块已拆至 `ui/widgets/departure/`（B8c）：
  - `departure_timer_step.dart`：路线摘要、结伴邀请、计时模式/时长滑杆、番茄节奏；
  - `departure_tag_section.dart`：标签 CRUD/折叠展开与第 2 步组合；
  - `departure_developer_section.dart`：防分心开关与 1×/60× 倍速（开发者选项）；
  - `departure_shared.dart` / `departure_wizard_controls.dart`：共享面板、区块标题与向导指示点/底栏/缺路线兜底。
- `controller/focus_session_controller.dart`：`FocusTimerEngine` + 墙钟校准 + 生命周期温和暂停 + 5s 快照 + 里程碑 toast + 目标 prompt + 自动/手动结算；UI 不推导业务数值。
- `ui/focus_session_view.dart`：顶部状态条、混音 popover、暂停遮罩、结束确认、滑动 ≥96% 放弃；地图在 Phase 5 接入真实 `TrailMap`。B5 起 HUD 组件改为 `FocusSessionTopStatusStrip`（玻璃路线胶囊 `glass.regular`）、`FocusSessionTimerCard`（实心计时卡 64/800 Allo tabular，E8 200% 上限 104px）、`FocusSessionControlDock`（底部玻璃控制坞 `glass.thick`）、`FocusSessionPauseMask` + `FocusSessionPauseCard`、`FocusSessionMixerSheet`；同屏恰好 2 层玻璃，减弱动效下暂停卡/计时卡 120ms 淡入（`MotionTokens.reducedFade`）。
- `audio/ambient_audio_service.dart`：Phase 8 占位实现（调用点已打通、暂无声音，已登记附录 A）。

## Phase 5 交付说明

- `ui/focus_session_view.dart`：地图替换为 `shared/map/trail_map.dart` 的 `focus` 模式；透传 `settings.mapStyle/theme/animationQuality`，暂停/结算时冻结相机。
- 2026-12-21 架构收敛：WebView 真 3D 栈整体下线，专注页与探索页统一走原生 `TrailMap`，不再有 WebView/原生两条路径与回退状态机。地图视觉方案（中性灰纸 + 墨线）见 `docs/focus-session-map-visual-redesign.md`。
- 地形/轨迹参数位于 `shared/map/focus_extras.dart`，feature 不直接操作地图控制器。
- 真实地图在测试环境回退离线示意图；真机并排与帧率验收见迁移计划 Phase 9。

## 漫游入口（M2）与漫游专注页（M3）

- `ui/roam_departure_config_sheet.dart`：漫游出发配置（`RoamDepartureConfigOverlay` 载荷 `placeId` + 初始时长/计时模式/番茄周期）；复用 `DepartureTagStep` / `DepartureWizardBottomBar` / `DepartureMissingRoute` 与 `ui/widgets/departure/roam_departure_timer_step.dart`（5–90 分钟 5 步进、正计时 90 分钟上限、番茄 10–60、目标里程 = 计划分钟 × 100 m/min × 1.2）；出发时生成 seed 并调用 `RoamSessionPlanner().plan`，随后打开 `RoamSessionOverlay(spec: RoamSessionSpec)`。
- 漫游专注页（M3）：`RoamSessionOverlay` 直接构建 `FocusSessionView(routeId, config, roamSpec: spec, roamGraph: roamGraphProvider(spec.placeId))`，不再查 `catalog.routeById`。`FocusSessionController` 的 roam 分支：不 clamp 里程、不自动结算、跳过里程碑/自动音景；每次 tick 调 `RoamEncounterEngine` 触发 encounter toast（3.5s + 轻触感）；走超预生成路线时经 `RoamRouteExtender` 从当前节点延伸（禁止立即回头、重规划 encounters）；倒计时到点提示可继续/结束；正计时 90 分钟上限；5s 快照写入 roam 字段（`placeId`/`seed`/`graphVersion`/`algorithmVersion`/`roamWalkedMeters`/`currentNodeId`/`visitedEdgeIds`/`encounters`/`routeSnapshotJson`）；结束传 `RoamSettlementInfo` 落库 `roam_sessions` 并打开 `RoamSettleOverlay`。
- 漫游 UI：`FocusSessionScene` 传 `roamMode: true` + `roamZoomForRadius(place.radiusM)`；顶部状态条 `roamFocusTitle` + 地点名；`FocusSessionTimerCard` 隐藏进度条/剩余里程，显示 `Key('roam-walked-distance')` 的 `roamWalkedKm(formatDistance(sessionMeters))`；暂停遮罩/结束确认/目标提示走漫游文案；`FocusSessionView` 在 roam 时用 `state.roamRoute` 经 `RoamRouteResolver.buildRoute` 重建路线，跳过 `JourneyFeelings`，并从 `appState.activeFocusSnapshot` 取同 routeId 快照作为 `restoredSnapshot` 供首页恢复。
- 漫游结算（M4）：`RoamSettleOverlay` 由 `app/overlay_host.dart` 渲染为 `features/settlement/ui/roam_settlement_view.dart` 的 `RoamSettlementView`（M3 的占位页已移除）；本 feature 只负责结束落库并打开覆盖层。
- 现有 `DepartureConfigOverlay` / `FocusSessionOverlay` / `RoamSessionOverlay` 载荷字段未改（遵守 overlay 契约）。