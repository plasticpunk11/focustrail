# domain — 纯 Dart 业务层

- **禁止 import `flutter/material.dart` 或任何 Flutter UI 包**（CI 检查）。
- `models/`：Web 类型对应的手写 immutable class（`==` / `hashCode` / `copyWith`）。
- `services/`：结算 / 徒步进度 / 叙事 / 统计 / 成就 / 连续天数 / 计时 / 日程展开与提醒 等纯引擎
  （具体文件数见目录，不在文档里写死）。
- `support/`：`date_key.dart`（本地日期 key / 相对日期）、`format.dart`（距离/时长/计时格式化）。
- 手账布局：`services/journal_layout_engine.dart` 为公开入口与分发器，9 个模板、`JournalExtractedContentBag` 抽取与几何助手按职责拆在 `services/journal_templates/`（同一 library 的 `part`，不对外扩大私有 API）。
- `analytics_engine.dart` 已移到 `test/support/analytics_engine_reference.dart`：它是 Web 对拍参照物，
  **仅测试基准、非运行时**，生产统计唯一走 `ArchiveAnalytics`。
- 所有数值口径以 `docs/flutter-migration-plan.md` 附录 C 为准。
- 不直接访问 drift；repository 负责数据读写，引擎只接收纯数据。
- 派生值（trek 聚合、每日分钟、成就进度）只做「由 sessions 派生的缓存」，重建规则见
  `trek_aggregate_rebuilder.dart`。
