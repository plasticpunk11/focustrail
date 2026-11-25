# domain — 纯 Dart 业务层

- **禁止 import `flutter/material.dart` 或任何 Flutter UI 包**（CI 检查）。
- `models/`：29 个 Web 类型 + `TrailLandmark` / `MapRegionPreset`，手写 immutable class（`==` / `hashCode` / `copyWith`）。
- `services/`：settlement / trek_progress / narrative / analytics / achievement / streak / focus_timer 七大引擎。
- 所有数值口径以 `docs/flutter-migration-plan.md` 附录 C 为准；与 Node 期望值对拍（Phase 1）。
- 不直接访问 drift；repository 负责数据读写，引擎只接收纯数据。