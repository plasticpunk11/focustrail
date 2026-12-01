# cabin

保留 FocusTrail 旧基地能力的数据与页面模块。CozyRoom 场景已取代旧木屋场景，并由
`features/cozyroom` 承载；本目录不再包含 `CabinView`、scene 或 painters。

## 目录

- `controller/cabin_controller.dart`：`CabinStats` 及基地统计相关 Provider，供基地档案与其它旧能力使用。
- `ui/modals/base_stats_modal.dart`：基地档案、昵称与累计专注/里程等统计。
- `ui/modals/journal_modal.dart`：山行日记。
- `ui/modals/photo_album_modal.dart`：旅途照片。

## 边界

- 只允许 `ui/` 与 `controller/`，禁止 import 其他 feature。
- 持久化字段走 drift + stream；瞬态 UI 状态留在 controller。
- 页面通过 core Overlay 类型打开，由 `app/overlay_host.dart` 在组合根渲染。
- 旧木屋的昼夜场景、家具摆件和 HUD 不再属于本模块，也不映射到 CozyRoom 场景。
