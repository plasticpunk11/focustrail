# B0.5 `flutter_scene` 技术验证报告（最终版）

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §6 B0.5。
> 日期：2026-12-29。状态：**已完成，判定 GO（路线 C）**。
> 环境：Windows 11 x64，Chrome headless（ANGLE / AMD Radeon Vega 8，D3D11），Flutter 3.47.9，`flutter_scene 0.25.1`，CanvasKit 默认路径。
> Android/iOS 无真机，**未验证**；Skwasm/WebGPU 未验证。
>
> **v4 复核修正（2026-12-29）**：本报告 §7 的 `exposure: 0.6` 是为对齐旧 POC 的 Narkowicz ACES，**不是参考口径**；参考项目用 `ACESFilmicToneMapping + toneMappingExposure = 1.06`，而 `scene3d` 的 ACES 与 Three.js 0.188 同源。B1 起改为 `ToneMappingMode.aces` + `exposure: 1.06` 并重新对拍；本报告的性能/合成结论仍有效，视觉帧仅作 B0.5 历史基线。另：冷启动 `loadMs` 可达 118.9s / 首帧黑屏，B1 必须用 `warmUp`/加载态解决。

## 1. 结论

**GO**：`flutter_scene 0.25.1` 在 Flutter 3.47.9 Web（Chrome/CanvasKit）可构建、可运行、无崩溃/上下文丢失；`.fmat` 覆盖参考所需的核心能力（顶点位移、加色/alpha 混合、深度测试/写入、sampler、uniform、后处理）；帧时间优于 B0 基线；与真实 MapLibre GL JS 地图、Flutter 覆盖层/Pin 的叠放、透明度和手势归属已验证可行。

按用户确认，B0.5 只验证**技术可行性**，不要求与参考逐像素一致；视觉精细对齐、完整 `ExploreMapShell`/`TrailMap` 状态机集成、Android/iOS 真机验证留给 B1–B7。

## 2. 临时 spike 工程

- 位置：`D:\globe_scene_spike`（**临时工程，不在仓库内，不合并主线**）。
- 依赖：`flutter_scene: 0.25.1`、`vector_math: ^2.1.4`、`hooks: ^2.0.0`。
- 构建：`cd /d/globe_scene_spike && flutter build web --release --no-tree-shake-icons`（约 2–2.5 分钟）。
- 静态服务：`node tools/serve-static.mjs --root "D:/globe_scene_spike/build/web" --port 8766`。
- 构建 hook：`hook/build.dart` 调用 `buildTextures`（9 张纹理，normal/data 标记 `TextureContent.normal/data`）、`buildScenes`、`buildMaterials`；`pubspec.yaml` 的 `flutter.assets` 已加入 `assets/` 与 `flutter_scene_generated/`。

## 3. 已实现的场景内容

| 层 | 实现 | 验证点 |
|---|---|---|
| 地球 | `assets/materials/earth.fmat`（unlit，球体 R=1，128×64）；移植 `earth_cinematic.frag` 的日/夜/法线/数据/暗图/云影/噪声、海陆替换、极冠、晨昏三带、城市灯、极光地面反照 | `.fmat` sampler/uniform/多纹理、线性 HDR 输出 |
| 云 | `cloud.fmat`（unlit alpha，球壳 R=1.016，96×48）；按参考 `NOISE_3D_GLSL` + `sampleClouds`/`sampleCirrus` 移植，含自阴影、晨昏金/玫瑰、夜间城市底光、极光极区反照 | alpha 混合、深度测试、`depth_write=false` |
| 大气 | `atmosphere.fmat`（unlit additive，球壳 R=1.15，64×32）；移植 `atmosphere_cinematic.frag` 的内/外晕、Mie 前向散射、晨昏暖弧 | additive 混合、深度测试 |
| 极光 | `aurora.fmat`（unlit additive，`culling: none`，`depth_write=false`）；6 条 224×18 帘幕网格，`Vertex()` 做参考的 drift billow，片元使用参考 `NOISE_3D_GLSL` 的 fbm3/细丝/亚暴/四色光谱 | `.fmat` 顶点位移、additive、深度、6 个材质实例 |
| 行星带 | `ring.fmat`（unlit alpha，`culling: none`）；自建 240×2 环网格（UV=径向/角度），移植 `ring_cinematic.frag` 的 ribbon/gossamer/fineGrain/azimuthBreath/glint/地球本影 | 环网格、alpha 混合、深度遮挡 |
| 深空 | `space.fmat`（unlit opaque，R=50 内表面球）；移植 `space_cinematic.frag` 的银河/暗裂/星云/日冕，并加最小程序星点 | 背景球、线性 HDR、ACES |
| 后处理 | `EnvironmentSettings(toneMapping: aces, exposure: 0.6, bloomEnabled: true, bloomThreshold: 0.90, bloomIntensity: 0.17, bloomScatter: 0.58, vignetteEnabled: true, vignetteIntensity: 0.18, vignetteRadius: 0.75, vignetteSmoothness: 0.5)`；FXAA | HDR + Bloom + ACES + 暗角 |
| 相机/参数 | `PerspectiveCamera` fov=40°，默认 `lat=26, lon=74, dist=3.68, sun=34, sunLat=16`；支持 `lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/bloom/time/frozen/cloudOpacity/auroraOpacity/composite/presentation/benchmark/maplibre/space/globeOpacity/globeInteractive` | 同参对拍、冻结时间、合成/基准开关 |

## 4. 对拍帧

`docs/globe-baseline/b0.5/cur/`（6 组预设 × 桌面/移动）：

- 有效帧：`sunrise`、`sunset`、`noon`、`polarNight`、`auroraCloseup`（桌面 1440×900 / 移动 390×844）。
- `default` 视角：shader 对齐后的首次冷启动拍摄因 shader 编译超过等待时间得到黑屏，未纳入最终对拍；default 视角的合成帧见 `docs/globe-baseline/b0.5/composite/`（`default_*_maplibre.png`、`default_*_composite.png`）。这是拍摄/冷启动问题，不是渲染失败（同一套 shader 在其余 5 组正常出图）。
- 诊断/对照：`docs/globe-baseline/b0.5/poc-clouds/`（POC 仅云层对照帧）。

采集命令：

```bash
node tools/capture-globe-spike.mjs \
  --url http://127.0.0.1:8766/ \
  --out docs/globe-baseline/b0.5/cur \
  --states default,sunrise,sunset,noon,polarNight,auroraCloseup
```

> 注意：`capture-globe-spike.mjs` 在 `[globe-timing] ready` 后默认等待 12 秒再截图，并对 <20KB 的截图重试；冷启动首次加载仍可能因 shader 编译较慢而需要更长时间，建议先热一次页面或调大 `--wait`。

## 5. 性能基准（Chrome headless，5 秒稳态）

原始数据：`docs/globe-baseline/b0.5/perf/chrome.json`（2K 纹理）与 `docs/globe-baseline/b0.5/perf-4k/chrome.json`（4K 纹理）。

| 指标 | B0 POC 桌面 1440×900 | B0.5 spike 桌面 2K | B0.5 spike 桌面 4K | B0 POC 移动 390×844 | B0.5 spike 移动 2K | B0.5 spike 移动 4K |
|---|---:|---:|---:|---:|---:|---:|
| 资源就绪（含首帧） | 5645 ms | 5467 ms | 5485 ms | 4236 ms | 4205 ms | 3823 ms |
| `flutter-first-frame` | 2262 ms | 2174 ms | 2204 ms | 1281 ms | 1013 ms | 965 ms |
| rAF avg | 40.85 ms | 18.58 ms | 18.24 ms | 24.39 ms | 16.72 ms | 16.67 ms |
| rAF p50 | 33.75 ms | 16.67 ms | 16.67 ms | 17.16 ms | 16.67 ms | 16.67 ms |
| rAF p95 | 50.31 ms | 16.80 ms | 16.82 ms | 33.49 ms | 16.92 ms | 16.78 ms |
| rAF p99 | 50.46 ms | 66.65 ms | 66.67 ms | 34.00 ms | 17.26 ms | 17.11 ms |
| rAF >16.7ms 帧数 / 总数 | 121 / 122 | 62 / 270 | 67 / 275 | 126 / 205 | 64 / 299 | 65 / 301 |
| FrameTiming build avg / p95 | 11.94 / 15.42 ms | 4.55 / 7.18 ms | 4.80 / 7.22 ms | 8.54 / 10.91 ms | 4.60 / 5.93 ms | 5.12 / 7.15 ms |
| FrameTiming raster avg / p95 | 702.13 / 22.52 ms | 0.78 / 1.32 ms | 0.83 / 1.46 ms | 12.05 / 15.17 ms | 0.70 / 1.02 ms | 0.78 / 1.09 ms |
| FrameTiming total avg / p95 | 714.86 / 35.78 ms | 5.63 / 8.47 ms | 5.97 / 8.76 ms | 20.88 / 25.28 ms | 5.59 / 6.89 ms | 6.28 / 8.50 ms |
| JS 堆 used / total | 70.8 / 80.8 MB | 62.1 / 79.6 MB | 76.8 / 93.3 MB | 123.5 / 137.4 MB | 51.2 / 67.0 MB | 78.5 / 95.0 MB |
| 资源传输 / 解码 | 59.07 / 59.05 MB | 15.17 / 15.16 MB | 15.17 / 15.16 MB | 58.16 / 58.21 MB | 15.11 / 15.16 MB | 15.11 / 15.16 MB |

说明：

- **桌面**：p50 16.67ms（约 60fps）对比 B0 的 33.75ms（约 30fps），p95 16.8ms 对比 50.3ms；2K 与 4K 纹理帧时间基本一致。B0 桌面 POC 使用 4K 纹理，spike 4K 档为同口径对比。
- **移动视口**：p50 16.67ms 与 B0 的 17.16ms 接近，p95 16.8–16.9ms 明显优于 B0 的 33.49ms；4K 档在 390×844 视口仍保持 60fps。
- **首帧/资源**：首帧与资源就绪略优于 B0；JS 堆低于 B0（4K 档桌面因纹理更大略高）；资源传输 15.1MB 低于 B0 的 59MB，但 B0 含大量字体，spike 未带入产品字体，不能直接等同包体收益。
- **p99 尖峰**：桌面 2K/4K 均出现 p99 66.6ms（约 2–3 帧）和 max 150–267ms；移动视口 p99 17.1–17.3ms。桌面尖峰疑似 shader/GC/首段预热，需 B6 用 `FLUTTER_SCENE_PROFILE`/Impeller timeline 定位。
- **FrameTiming raster 偏低**：Web 端 `FrameTiming.raster` 只反映 Flutter 引擎侧，不能代表全部 GPU 成本；本报告以 rAF 帧间隔为主指标。
- **包体风险**：spike 地球相关资源约 10.5MB 未压缩（shaderbundle 3.51MB + fstex 6.95MB），另加 `main.dart.js` 2.53MB；Web 首屏新增 ≤4MB（gzip/br）、总首屏 ≤8MB 的目标需在 B6 用 KTX2/按需加载/裁剪 shader 达成。
- 无 Android/iOS 真机，移动端结论仅代表 Chrome 390×844 视口，**真机未验证**。

## 6. 合成/手势验证（真实 MapLibre GL JS + SceneView + Flutter 覆盖层）

验证脚本：`tools/verify-globe-spike-composite.mjs`；结果：`docs/globe-baseline/b0.5/composite/verification.json`。

| 场景 | 配置 | 结果 |
|---|---|---|
| `maplibre_globe_interactive` | MapLibre + SceneView（`globeOpacity=1`）+ Flutter 覆盖层/Pin；地球可交互 | 拖动后 MapLibre 中心不变（deltaLng=0），记录到 globe gesture，**pass** |
| `maplibre_handoff_to_map` | `globeOpacity=0`、`globeInteractive=0`，交给 MapLibre | 拖动后 MapLibre 中心变化（deltaLng=-41.08），无 globe gesture，**pass** |
| `maplibre_blend` | `globeOpacity=0.5`，地球半透明叠在 MapLibre 上 | MapLibre 中心不变，globe gesture 生效，**pass** |
| `maplibre_dom_canvas` | `presentation=dom`（`ScenePresentation.domCanvas`）+ MapLibre | 2 个 canvas（MapLibre + SceneView DOM canvas），MapLibre 中心不变，globe gesture 生效，**pass** |

截图：

- `docs/globe-baseline/b0.5/composite/default_desktop_1440x900_composite.png`：SceneView + Flutter 覆盖层/Pin。
- `docs/globe-baseline/b0.5/composite/default_desktop_1440x900_maplibre.png`：真实 MapLibre GL JS 地图 + SceneView + 覆盖层/Pin。
- `docs/globe-baseline/b0.5/composite/default_desktop_1440x900_maplibre_opacity0.png`：仅 MapLibre + 覆盖层/Pin。
- `docs/globe-baseline/b0.5/composite/default_desktop_1440x900_maplibre_opacity50.png`：地球 50% 叠在 MapLibre 上。
- `docs/globe-baseline/b0.5/composite/default_desktop_1440x900_maplibre_dom.png`：DOM canvas 呈现 + MapLibre。
- `docs/globe-baseline/b0.5/dom/default_*_dom.png`：`presentation=dom` 对拍帧。

说明：这是独立 spike 中的真实 MapLibre GL JS（本地 `maplibre-gl.js` v4.7.1）+ `HtmlElementView` + `SceneView` + Flutter 覆盖层/Pin 验证，不是 `ExploreMapShell`/`TrailMap` 的完整状态机集成；完整交接动画、`GlobeDissolveState`、Pin 命中/层级留待 B5。

## 7. 关键实现结论（已验证）

- **`flutter_scene 0.25.1` 在 Flutter 3.47.9 Web（Chrome/CanvasKit）可构建、可运行**；`SceneView` 正常出帧，无崩溃/上下文丢失。
- **`.fmat` 能力**：`unlit` 自定义输出、`sampler2D`、`vec3/float` uniform、`Vertex()` 顶点位移、`blending: additive/alpha`、`culling: none/front/back`、`depth_write: false`、`depth_test: less_equal`、`vertex_displaces_position: true` 均可用。
- **后处理**：`EnvironmentSettings` 的 ACES + Bloom + vignette 可用；Bloom 阈值/强度/散射可对齐参考 0.90/0.17/0.58。
- **纹理管线**：`buildTextures` 会把 loose image 烘成 `.fstex`；`loadTexture('assets/globe/...')` 按源路径加载；`loadFmatMaterial('assets/materials/*.fmat')` 按源路径加载。
- **构建 hook 注意**：`flutter_scene:init` 只装 `buildScenes`/`buildMaterials`，**不会自动加 `buildTextures`**；需要手工在 `hook/build.dart` 列出纹理并调用 `buildTextures`，否则运行时报 `No cooked texture for source ...`。
- **`.fmat` 采样器命名**：sampler 参数在 GLSL 里是**裸名字**（如 `texture(day_map, uv)`），不是 `material_params.day_map`；标量/向量才是 `material_params.xxx`。
- **`.fmat` unlit 输出语义**：非 additive 的 unlit 输出是 `vec4(base.rgb, 1.0) * base.a`，所以 `material.base_color` 要传**直通色 + alpha**（`vec4(col, alpha)`），不要自己再预乘；additive 输出是 `vec4(base.rgb * base.a, 0.0)`，传 `vec4(col * alpha, 1.0)` 或 `vec4(col, alpha)` 均可（按 alpha 缩放）。
- **曝光口径**：引擎 `ToneMappingMode.aces` 内部会再乘 `1/0.6`，而 `EnvironmentSettings.exposure` 也会先乘一次；为对齐现有 POC 的 Narkowicz ACES 口径，spike 用 `exposure: 0.6`（总曝光 1.0）。若直接照参考写 `1.06`，会整体过亮约 1.77×。
- **精度**：`.fmat` fragment 默认 `precision mediump float`；已在各 `.fmat` 的 `fragment` 块顶部加 `precision highp float;`。
- **噪声/云对齐**：spike 的极光/云最初用了与参考不同的 `hash31`/`fbm3`，云还是简化版；已改为参考 `NOISE_3D_GLSL` 与 `sampleClouds`/`sampleCirrus`，`cloudOpacity` 用参考 palette 的 0.25、`auroraOpacity` 用参考 mood 的 1.12。对齐后 sunrise/sunset/noon/polarNight/auroraCloseup 的云/晨昏/极光方向明显更接近参考。
- **极光**：6 条帘幕网格 + `Vertex()` billow + fbm3 细丝/亚暴 + additive 已跑通；默认帧顶部/底部可见绿色帘幕。
- **行星带**：环网格 + 本影 + alpha 已可见；默认帧左右两侧可见暗带。
- **星场**：spike 用 `space.fmat` 内程序星点做最小版本，未实现参考的 4200 星 GPU 点精灵/hero 星芒；B3 正式迁移时替换。尘粒/引导线未在 spike 实现，B3 补。

## 8. 视觉评估（B0.5 口径：方向正确，不要求逐像素一致）

- 地球/大气/云/极光/环/深空均能出图；晨昏线、朝阳/日落暖色、云层晨昏金/玫瑰、极光四色与叠加方向正确。
- 与参考的剩余差距（留待 B1–B4）：云/极光精细调参、星场（4200 星/hero 星芒）、尘粒/引导线、国界/标签（产品中由 Flutter 覆盖层负责）、Bloom/色彩管理校准、环/尘细节。
- 参考帧包含参考项目自身的 HUD/Pin/标签，对拍时只比较地球/云/大气/极光/环/深空层，UI 不参与对比。

## 9. 风险清单

| 风险 | 现状 | 对策/备注 |
|---|---|---|
| `flutter_scene` pre-1.0 API | 0.25.1 可用；API 面较大 | 锁定 0.25.1；B1 加适配层隔离；保留路线 A 回退 |
| Flutter GPU / WebGL2 | Chrome/CanvasKit 跑通；WebGL2 可用 | Skwasm/WebGPU 未验证；Android/iOS 无真机，**未验证** |
| 冷启动 shader 编译 | 观察到首次加载 `loadMs` 可达 118.9s、等待不足时首帧黑屏 | B1/B5/B6 做 `warmUp`/预编译/加载态；拍摄脚本已加长等待与重试 |
| `.fmat` 能力 | 顶点位移/加色/深度/sampler/uniform/后处理已验证 | 4200 星 GPU 点精灵、尘粒实例化未在 spike 验证；B3 补 |
| 与 MapLibre/2D 合成 | 独立 spike 中真实 MapLibre + SceneView + 覆盖层/Pin + 手势归属已验证 | 完整 `ExploreMapShell`/`TrailMap` 状态机、交接动画、Pin 命中留 B5 |
| 性能尖峰 | 桌面 p99 66.6ms（2–3 帧）、max 150–267ms | B6 用 `FLUTTER_SCENE_PROFILE`/Impeller timeline 定位；关注 GC/shader/预热 |
| 包体/首屏 | spike 地球资源约 10.5MB 未压缩 + main.dart.js 2.53MB | B6 用 KTX2、按需加载、裁剪 shader；目标 Web 首屏新增 ≤4MB（gzip/br）、总首屏 ≤8MB |
| 移动端真机 | 无真机 | 所有移动端结论标注“未验证”；后续补真机性能/视觉/发热测试 |
| 云 shader 成本 | 参考 `sampleClouds`/`sampleCirrus` 多次 fbm3，比简化版重 | Chrome 移动视口仍 60fps；真机需 B6 实测，必要时预烘云图/降采样 |
| 视觉未完全对齐 | 方向正确，细节待调 | 按用户确认留 B1–B4；每批对拍 + 容差 |

## 10. 后续（交给计划 B1–B7）

- **B1**：`globe_scene_engine` 适配层 + 地球/太阳/晨昏线 `.fmat` 正式移植；恢复参考朝阳/日落权重；QA 太阳预设；相机/手势接入。
- **B2**：极光/云/大气正式移植与对拍；10 秒序列检查闪烁/漏帘。
- **B3**：行星带/尘粒/星场/国界；标签/Pin 继续用 Flutter 覆盖层。
- **B4**：Bloom/ACES/暗角/色彩管理校准。
- **B5**：`SceneView` 放进 `ExploreMapShell` 3D 层，接 `TrailMap`/MapLibre 状态机、交接、手势、Pin、生命周期。
- **B6**：性能调优（KTX2、按需加载、pass 裁剪、p99 尖峰定位、真机 60fps/热稳定）。
- **B7**：全量对拍、文档、回滚与门禁。

## 11. 复现命令

```bash
# 1) 启动 spike 静态服务
node tools/serve-static.mjs --root "D:/globe_scene_spike/build/web" --port 8766

# 2) 6 组对拍
node tools/capture-globe-spike.mjs --url http://127.0.0.1:8766/ \
  --out docs/globe-baseline/b0.5/cur \
  --states default,sunrise,sunset,noon,polarNight,auroraCloseup

# 3) 性能基准（2K / 4K）
node tools/benchmark-globe-b0.mjs --url http://127.0.0.1:8766/ \
  --out docs/globe-baseline/b0.5/perf --seconds 5 \
  --query "lat=26&lon=74&dist=3.68&sun=34&sunLat=16&lighting=fusion&clouds=1&aurora=1&rings=1&bloom=1&time=0&benchmark=1"
node tools/benchmark-globe-b0.mjs --url http://127.0.0.1:8766/ \
  --out docs/globe-baseline/b0.5/perf-4k --seconds 5 \
  --query "lat=26&lon=74&dist=3.68&sun=34&sunLat=16&lighting=fusion&clouds=1&aurora=1&rings=1&bloom=1&time=0&benchmark=1&tier=4k"

# 4) 合成/手势验证（真实 MapLibre + SceneView + 覆盖层）
node tools/verify-globe-spike-composite.mjs --url http://127.0.0.1:8766/ \
  --out docs/globe-baseline/b0.5/composite/verification.json

# 5) 如需改 spike 后重建
cd /d/globe_scene_spike && flutter build web --release --no-tree-shake-icons
```
