# explore/globe — 探索页原生 3D 地球

> 探索页写实地球的 Flutter 原生分层实现（23 文件 / 6,471 行，审计 v1.2 口径）；只被 `features/explore` 使用。
> 总图见 [docs/architecture.md](../../../../../docs/architecture.md) §3；视觉/交接见 [explore/README.md](../README.md)、[docs/explore-globe-style-spec.md](../../../../../docs/explore-globe-style-spec.md)。

## 职责

- 球体渲染：shader 球体、云/大气、极光/行星带/尘粒、星场/星云/流星、外晕/暗角、NE 50m 国界/海岸线 + 大洲大洋标签。
- 相机与投影：`globe_controller.dart`（`GlobeCamera` / `GlobeLightingMode`）、`globe_projection.dart`、`globe_renderer.dart`（纹理分档）。
- 3D↔2D 交接：`globe_transition.dart`（`GlobeStage`、`handoffZoom`、回滞）、`globe_dissolve.dart`（预演带）、`explore_map_shell.dart`（产品入口状态机）。
- 对拍/QA：`globe_view.dart`（POC 视图，独立入口 `lib/dev/globe_poc_main.dart`）、`a7_probe.dart`（`A7_PROBE=true` 时写 `window.__a7`，否则空实现）。

## 非职责

- 不是独立路由；不服务专注页（专注页用 `shared/map/trail_map.dart` 的 `focus` 模式）。
- 不直接使用 `maplibre_gl`；2D 地图统一走 `TrailMap`。
- 不承载 WebView 3D 栈（已下线，见 ADR-0004）；不新增第三套地图实现。
- 不直接访问 drift/repository；不 import 其他 feature。

## 状态机与开关

- `GlobeStage`：`globe` / `flat` / `paused` / `failed`；首屏即 3D 全球态，2D 不挂载。
- 预热：缩放到 `handoffZoom − 0.8` 或开始手势时挂载 2D（`jumpTo`，被地球盖住）；进入 2D 于 `handoffZoom`，回 3D 于 `handoffZoom − 0.35`（单侧回滞）。
- `handoffZoom = clamp(clarityZoom, fitZoom+0.35, fitZoom+0.85)`；2D 未就绪保持地球，就绪后自动完成；地球失败同尺度退化 2D。
- 纹理分档：`GlobeTextureTier.high/medium/low`（审计 §20：约 105 / 33 / 10 MiB）；`resolveTier` 按设备/视口选择。
- 特性开关：`--dart-define=EXPLORE_CINEMATIC_V1=false` 回退纯 2D；`A7_PROBE=true` 开启探针；对拍走独立入口 `lib/dev/globe_poc_main.dart`（同参查询）。

## 依赖与测试

- 依赖：`core/`（主题/动效）、`domain/`（route/landmark/enums）、`shared/map/`（`TrailMap`、`map_pin_*`、`style_registry`）、`l10n/generated`；不依赖其他 feature。
- 测试：`test/features/explore/globe_*`（8 文件：a1 透视、a3 几何、a4 空间、a6 生产、b2b3 几何、borders、camera、transition）；golden：`test/golden/globe_transition_golden_test.dart`；对拍帧在 `docs/globe-baseline/`。

## 常见改动

- 改视觉层：对应 `*_layer.dart` / `*_painter.dart` / `globe_scene.dart`；跑 globe 测试 + golden，更新 `lib/features/explore/README.md` 与对拍说明。
- 改交接阈值/状态机：`globe_transition.dart` + `explore_map_shell.dart`；跑 `globe_transition_test` + `globe_transition_golden_test`。
- 改纹理/分档：`globe_renderer.dart` + 资产烘焙脚本（`tools/bake_globe_*`）；注意内存与首帧。
- 改探针：`a7_probe*.dart`；确认未开启时为空实现、不进入发布包产品逻辑。
