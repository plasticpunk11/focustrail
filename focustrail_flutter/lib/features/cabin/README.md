# cabin

对应 Web 源：components/HomeCabinView.tsx + BaseDiorama3D.tsx + utils/baseSceneBuilder.ts
（扁平 2.5D 基地、7 对象、5 类摆件、3 modals、HUD、Dock）。

## 目录

- `controller/cabin_controller.dart`：`CabinStats`（附录 C.7 数值映射）与
  `cabinStatsProvider` / `cabinShowLabelsProvider` / `cabinHourProvider` / `cabinIsNightProvider`。
- `ui/cabin_view.dart`：场景容器 + 手势命中 + 跟随标签 + HUD + 底部 Dock。
- `ui/scene/cabin_layout.dart`：固定逻辑画布（430×760）与等距角房间几何、
  7 对象命中多边形 / 标签锚点、5 类摆件落点（Painter 与命中测试的唯一来源）。
- `ui/scene/cabin_palette.dart`：昼夜双调色板（沿用 Web 材质色值）。
- `ui/scene/cabin_scene_motion.dart`：单 Ticker 动效 + 抬升阻尼。
- `ui/interactions/cabin_hit_test.dart`：屏幕坐标 → 逻辑画布 → 命中对象。
- `ui/painters/`：floor → wall → window → furniture → character → props → particles
  共 7 层，由 `cabin_scene_painter.dart` 汇总。

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导；
  基地数值由 `CabinStats` 单点派生。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。

## 对应关系

| Web | Flutter |
|---|---|
| `HomeCabinView`（HUD / Dock / 动作映射） | `ui/cabin_view.dart` |
| `BaseDiorama3D`（正交相机 / raycast / 标签投影 / idle 动画） | `CabinScenePainter` + `CabinSceneMotion` + 标签覆盖层 |
| `baseSceneBuilder`（房间与家具/摆件） | `scene/cabin_layout.dart` + `ui/painters/*` |
| `BaseModals`（日记 / 影集 / 手账） | Phase 7（当前由 Overlay 骨架承接） |