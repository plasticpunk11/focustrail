# explore/globe — 探索页原生 3D 地球（flutter_scene）

> 探索页写实地球的 Flutter 原生实现，3D 引擎为 `flutter_scene 0.25.1`（材质/场景由构建 hook 生成）；只被 `features/explore` 使用。
> 总图见 [docs/architecture.md](../../../../../docs/architecture.md) §3；视觉/交接见 [explore/README.md](../README.md)、[docs/explore-globe-style-spec.md](../../../../../docs/explore-globe-style-spec.md)。

## 职责

- 场景渲染：`globe_scene_engine.dart`（`flutter_scene` 适配层：地球/云/大气/极光/行星带/尘粒/星场/流星/国界与 Bloom/ACES/暗角）、`globe_scene_engine_view.dart`（`SceneView` 包装、加载/错误态、DPR 上限 2、首帧信号、标签与手势覆盖层）。
- 相机与投影：`globe_controller.dart`（`GlobeCamera` / `GlobeLightingMode`）、`globe_projection.dart`、`globe_texture_tier.dart`（纹理分档与内存预算）。
- 像素与质量治理（性能计划 Phase 3）：`globe_pixel_budget.dart`（物理像素预算 `min(1, sqrt(budget/physical))`、交互期动态分辨率控制器）、`globe_adaptive_quality.dart`（滑动窗口帧时间 + 迟滞的自适应质量档）、`globe_env_profile.dart` / `globe_env_probe*.dart`（WebGL2/软件渲染探测与回退档，Web/非 Web 条件导出）。
- 手势换算：`globe_gesture.dart`（`GlobeGestureTracker`：单指拖动、双指按累计比增量缩放、抬手交惯性）；壳层 `Listener` 只负责 pointer down/up 与滚轮交接判定。
- 覆盖层：`globe_labels.dart`（`GlobeLabelLayer`，大洲/大洋文字；`GlobeLabelTextCache` 预排版缓存 + `RepaintBoundary`）、`explore_map_shell_widgets.dart`（Polaroid Pin 卡；卡片子树按 routeId 复用、每帧只更新位置/透明度）；层级固定为「场景 → 标签 → Pin 卡」。
- 覆盖层通知（性能计划 1.2）：`GlobeController.pose`（`ValueListenable<GlobeCamera>`）承载每帧变化的位姿，`ChangeNotifier` 只发低频语义切换（如太阳预设）。标签层/Pin 层/`SceneView` 相机直接监听 `pose`，**拖动/自转不触发 widget 重建**。
- 骨架态：`globe_skeleton.dart`（纹理/管线未就绪或首帧未出图时的径向微光占位，替代纯黑）。
- 3D↔2D 交接：`globe_transition.dart`（`GlobeStage`、`handoffZoom`、回滞）、`globe_dissolve.dart`（预演带）、`explore_map_shell.dart`（产品入口状态机）。
- 对拍/QA：独立入口 `lib/dev/globe_scene_poc_main.dart`、`globe_poc_bridge*.dart`、`a7_probe*.dart`（`A7_PROBE=true` 时写 `window.__a7`，否则空实现）。

## 开发期 Flutter Web 预览：地球 WebView（iframe）

- 仅 **Flutter Web debug**（`kIsWeb && kDebugMode`，`--dart-define=EXPLORE_GLOBE_WEBVIEW` 默认开）生效：`ExploreMapShell` 用 `GlobeWebView`（`globe_webview*.dart`，`HtmlElementView` + `<iframe>`）替换 `GlobeSceneEngineView`，iframe 加载 `tools/globe-webview` 构建出的参考地球（`web/globe_webview/index.html`）。
- 预览只替换地球渲染：参考地球自己处理拖拽/缩放/自动旋转/双击；位姿经 `postMessage`（`globe_webview_protocol.dart`，`ready`/`pose`/`preload2d`/`enter2d`/`userInteract`）回传给 `GlobeController`，Flutter 的 `GlobeLabelLayer`、`_GlobePinLayer`、复位按钮与 2D `TrailMap` 交接保持原逻辑；壳层回发 `pause`/`autoRotate`/`reset`/`restore`。
- iframe 10 s 未 `ready` 或报错 → 自动回退原生 `GlobeSceneEngineView`；预览启用时跳过原生环境探测（软件渲染/无 WebGL2 退化）。移动端/release/profile/测试恒走原生地球。
- 启动：`node tool/web_preview.mjs`（先构建 `tools/globe-webview` 再 `flutter run -d chrome`）；或已构建后直接 `tool\use-flutter.cmd run -d chrome`。调试 embed 用 `--dart-define=EXPLORE_GLOBE_WEBVIEW_URL=http://127.0.0.1:3110/`；关闭预览用 `--dart-define=EXPLORE_GLOBE_WEBVIEW=false`。
- 非职责：不是产品地图栈（ADR-0004 不变），不进入上线网页版方案；后续 React Web 版另行实施。决策见 [ADR-0014](../../../../../docs/decisions/0014-dev-web-preview-globe-webview.md)。

## 非职责

- 不是独立路由；不服务专注页（专注页用 `shared/map/trail_map.dart` 的 `focus` 模式）。
- 不直接使用 `maplibre_gl`；2D 地图统一走 `TrailMap`。
- 不承载产品 WebView 3D 栈（已下线，见 ADR-0004）；不新增第三套地图实现。开发期 Flutter Web 预览的参考地球 iframe 见上节（ADR-0014）。
- 场景材质统一走 `assets/globe/materials/*.fmat`。
- 不直接访问 drift/repository；不 import 其他 feature。

## 状态机与开关

- `GlobeStage`：`globe` / `flat` / `paused` / `failed`；首屏即 3D 全球态，2D 不挂载。
- 预热：缩放到 `handoffZoom − 0.8` 或开始手势时挂载 2D（`jumpTo`，被地球盖住）；进入 2D 于 `handoffZoom`，回 3D 于 `handoffZoom − 0.35`（单侧回滞）。
- `handoffZoom = clamp(clarityZoom, fitZoom+0.35, fitZoom+0.85)`；2D 未就绪保持地球，就绪后自动完成；地球失败同尺度退化 2D。
- 纹理分档：`GlobeTextureTier.high/medium/low`（审计 §20：约 105 / 33 / 10 MiB）；`resolveTier` 按设备/视口选择。B6 起 Web 自动分档封顶 medium（原生桌面仍可 high），中低档辅助贴图（normal/data/dark）取 1K。
- 场景渲染：尘粒轨道在 `dust.fmat` 顶点阶段按 `time` 复算（CPU 只上传一次种子）；Bloom 用参考同链长 5 级 mip；暗角走 scene3d 内置 `ResolvePass`（intensity 0.04，角落 ≈0.96，省一个全屏 PostEffect）。
- 特性开关：`--dart-define=EXPLORE_CINEMATIC_V1=false` 回退纯 2D；`EXPLORE_GLOBE_PRESENTATION=flutter` 回退 `ScenePresentation.flutterCanvas`（默认 2.5 起为 `domCanvas`）；`EXPLORE_GLOBE_ON_DEMAND=false` 关闭按需渲染（回退 B6 的连续出帧）；`A7_PROBE=true` 开启探针；对拍走独立入口 `lib/dev/globe_scene_poc_main.dart`（同参查询）。
- 按需渲染（性能计划 1.6 / P14）：产品壳层传 `renderOnDemand: kExploreGlobeOnDemand`，`SceneView` 走 `SceneRenderMode.onDemand` + `settleFrames: 2`；`pose` 变化时 `SceneViewController.requestFrame()` 唤醒。相机静止（手动停转/选中路线/减少动效）后 ticker 自动睡眠（0 fps）；减少动效时 `frozenTime: 0` 冻结云/极光/星闪相位。POC 对拍入口保持连续出帧。
- 加载并行（1.3）：核心层 5 个材质 + 5 张纹理、延后层 18 个材质（含 6 条极光）+ 星场 JSON + 国界 bin 各自一次并发发出，分阶段 await 只为记录 `onLoadStage`。
- 云层查表（2.2，默认开）：`cloud.fmat` / `earth.fmat` 的云噪声改读离线烘焙云图 `assets/globe/cloud_field_2k.png`（R=cumulus、G=cirrus，`tools/bake_globe_cloud_field.py`），地球云影与云层共用同一张图；`earth.fmat` 关云时整段跳过采样。`--dart-define=EXPLORE_GLOBE_CLOUD_MAP=false` 换回 `earth_procedural.fmat` / `cloud_procedural.fmat`；POC 用 `?cloudmap=0` 同构建 A/B。
- core-first 渐进揭幕（2.4，默认开）：`loadCore` 只建地球/云/双层大气/深空 + 5 张贴图，`SceneView.warmUp` 只编译这批管线即揭幕；首帧（`onFirstFrame`）后由 post-frame 启动 `loadDeferred`，加载极光/行星带/尘粒/引导线/星场/流星/国界，先用 `scene.warmUp(includeOffscreen: true, extraNodes: [deferredRoot], sliceBudget: 8ms)` 在屏幕外预热帧分片编译再挂进场景，结束时回调 `onLayersReady`（失败也回调、只记日志）。`--dart-define=EXPLORE_GLOBE_PROGRESSIVE=false` 回退为全量 `load()` 后一次揭幕；POC 用 `?progressive=0` 对照。
- 深空烘焙（2.1，默认开）+ 早 Z 排序（2.3）：`space.fmat` 读离线烘焙静态色场 `assets/globe/space_field_1k.png`（`tools/bake_globe_space_field.py`，sRGB×16 编码），只保留太阳日冕/圆盘的解析叠加；`render_order: 1` 让地球（默认 0）先画写深度，深空被 early-Z 剔除。`--dart-define=EXPLORE_GLOBE_SPACE_MAP=false` 换回 `space_procedural.fmat`；POC 用 `?spacemap=0` 同构建 A/B。
- 加载骨架（2.6）：`GlobeSkeleton(progress, label)` 显示阶段文案（壳层按 l10n 传入 `exploreGlobeLoadingPreparing/Compiling`）与 `SceneView.onWarmUpProgress` 的确定进度；`loadingLabelBuilder` 可空（POC 只显示进度）。启动空闲预热评估为不做。
- 生命周期：`globeShouldTick`（`globe_transition.dart`）是唯一 ticker 门控——后台/不可见/未就绪/整层淡出即停帧（0 fps）；交接淡出期间仍渲染，避免定格。首帧呈现（`onFirstFrame`）之前不挂 Pin/复位按钮，骨架盖住场景。
- 物理像素预算（3.1，默认开）：`globeRenderPixelRatio = min(dpr, dprCap) × min(1, sqrt(pixelBudget / (w·h·pr²))) × qualityScale × interactionScale`，只缩放 3D 内部渲染目标（标签/Pin 仍按设备 DPR 绘制）。默认预算 2.6 MP（1440×900@DPR1 的 2 倍）：1440×900@1、390×844@DPR3 不降；1440×900@DPR2 → 0.708、1920×1080@1.5 → 0.747、4K@1 → 0.560。`--dart-define=EXPLORE_GLOBE_PIXEL_BUDGET=0` 关闭；POC `?pixelbudget=0` 同构建对照。
- 交互期动态分辨率（3.2，默认开）：`GlobeController.interaction` 由拖动/缩放/滚轮触发（`tick`/`setPose` 不触发）；视图经 `GlobeInteractionScale` 在交互期把内部比例降到 0.75，停手 200 ms 后恢复 1.0，稳态视觉不变。`--dart-define=EXPLORE_GLOBE_INTERACTION_SCALE=false` 回退。
- 自适应质量（3.3，默认开）：`GlobeAdaptiveQuality` 用 1.5 s 滑动窗口（慢帧 >22 ms 占比 ≥60%、≥12 样本）降级、4 s 窗口（快帧 ≤15 ms 占比 ≥85%）回升，任意两次变化间隔 ≥2 s；降级顺序固定 `full → noFxaa（AntiAliasingMode.none）→ scaled（×0.75）→ reducedLayers（隐藏极光/行星带/尘粒/星场/流星/国界）→ lowTier（壳层落 low 纹理档并重建引擎，本会话钉住不回升）`。全层就绪后才开始观察（避开延后层分片编译的一次性慢帧）。最低档仍持续低帧率 → 一次性回调退化 2D。`--dart-define=EXPLORE_GLOBE_ADAPTIVE_QUALITY=false` 回退；POC 默认关，`?adapt=1` 开。
- 环境探测与回退（3.4，默认开）：启动时探测一次 WebGL2 与渲染器；无 WebGL2 → 直接 2D（复用失败退化形态）；软件渲染（SwiftShader/llvmpipe/Basic Render 等）→ DPR 上限压到 1 + 钉住 low 纹理档；不新增视觉分支。`--dart-define=EXPLORE_GLOBE_ENV_PROBE=false` 回退；POC `?dprcap=1` 模拟。
- tier 随视口更新（3.5）：壳层监听视口/DPR 变化，防抖 350 ms 后用 `GlobeTextureTiers.nextTierForViewport` 重算；换档重建引擎（同进程 `scene3d` 管线缓存复用），骨架重新盖住并等新引擎首帧后恢复 Pin/标签；环境/自适应钉住的 override 不回升。
- 基准与门禁（Phase 4）：`npm run perf:globe`（= `node tools/globe-perf-gate.mjs --run`，POC release 构建后跑冷启动 + 4 视口 `idle/drag/wheel`，对比 `docs/globe-baseline/b7/perf/perf-gate-baseline.json`，超阈值退出 1；`--advisory` 只报告）；产品壳层矩阵 `node tools/benchmark-globe-shell.mjs --no-probe`（按截图字节数等地球出图再 settle）。已知未达标（见 `docs/globe-baseline/b7/report.md` §11）：壳层 DPR1 稳态 ~33 ms p95；自适应质量在壳层会误降级到 low 档乃至退 2D（`--dart-define=EXPLORE_GLOBE_ADAPTIVE_QUALITY=false` 可关）。

## 依赖与测试

- 依赖：`core/`（主题/动效）、`domain/`（route/landmark/enums）、`shared/map/`（`TrailMap`、`map_pin_*`、`style_registry`）、`l10n/generated`；不依赖其他 feature。
- 测试：`test/features/explore/globe_*`（a1 透视与分档、a6 生产、b2b3 几何、b3 材质/星场资产、b5 集成、borders、camera、parity 契约/向量、transition、l2 probe、perf phase1/2/3）；golden：`test/golden/globe_transition_golden_test.dart`；对拍帧在 `docs/globe-baseline/`。

## 常见改动

- 改视觉层：对应 `assets/globe/materials/*.fmat` / `globe_scene_engine.dart` / `globe_scene_engine_view.dart`；跑 globe 测试 + golden，更新 `lib/features/explore/README.md` 与对拍说明。
- 改交接阈值/状态机：`globe_transition.dart` + `explore_map_shell.dart`；跑 `globe_transition_test` + `globe_transition_golden_test`。
- 改纹理/分档：`globe_texture_tier.dart` / `globe_scene_engine.dart` + 资产烘焙脚本（`tools/bake_globe_*`）；注意内存与首帧。
- 改探针：`a7_probe*.dart`；确认未开启时为空实现、不进入发布包产品逻辑。
