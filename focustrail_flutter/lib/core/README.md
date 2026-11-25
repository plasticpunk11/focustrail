# core — 跨 feature 通用能力

- `utils/geo.dart`：直译 Web `utils/geo.ts`（haversine、累计里程表、轨迹插值/切分）。
- `utils/format.dart`：`formatDistance` / `formatDurationCompact` / `formatTimerMmSs`（≥1h 出 HH:MM:SS）。
- `utils/date_key.dart`：本地日期 key（`YYYY-MM-DD`）、昨日判定、seed 相对日期生成。
- `constants.dart`、`widgets/`：Phase 2 起补充跨 feature 组件。
- 单测：`test/domain/geo_format_test.dart`。