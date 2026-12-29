# B1 报告：场景骨架 + 地球/太阳/晨昏线 + 色彩管线

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §3 B1。
> 日期：2026-12-29。状态：**B1 已完成（有已知缺口，见 §5）**。
> 环境：Windows 11 x64，Chrome headless（ANGLE / AMD Radeon Vega 8，D3D11），Flutter 3.47.9，`flutter_scene 0.25.1`，CanvasKit。
> Android/iOS 无真机，**未验证**。

## 1. 本批落地内容

- `pubspec.yaml`：接入 `flutter_scene 0.25.1`、`vector_math ^2.1.4`、`hooks ^2.0.0`；新增 `assets/globe/materials/` 与 `flutter_scene_generated/` 资产声明。
- `hook/build.dart`：`buildTextures`（9 张地球/云/噪声纹理，normal/data 标记）、`buildScenes`、`buildMaterials`。
- `assets/globe/materials/*.fmat`：从 B0.5 spike 迁入 6 张材质；`earth.fmat` 按参考 `shaders.ts` 重写：
  - 参考 `NOISE_3D_GLSL`（hash31/vnoise3/fbm3/sampleClouds）逐字移植；
  - 参考城市灯（云遮挡、双频微闪、慢 twinkle、色温分层、limb attenuation）；
  - 参考晨昏线权重/宽度（`twiGoldWidth mix(7.2,8.6)`、`twiRose mix(8.2,9.8)`、`sunsetRichness` 乘三项、rim 0.72/0.52）；
  - NE2 tile 覆盖值（sat 1.55 / con 1.55 / bri 0.88 / pivot 0.78 / replaceWhiteOcean）、cinematic mood 调色、`direct_output` 软件 GL 回退。
- `lib/features/explore/globe/globe_scene_engine.dart`：`flutter_scene` 适配层（场景构建、材质参数、时间推进、相机、dispose）。
- `lib/features/explore/globe/globe_scene_engine_view.dart`：`SceneView` 包装（加载/错误态、`warmUp`、DPR 上限 2、`frozenTime` QA 参数、`autoTick` 门控）。
- `lib/features/explore/globe/explore_map_shell.dart`：新增 `EXPLORE_GLOBE_ENGINE=scene|fragment` 开关；默认仍走 fragment，B1 对拍通过后可切 scene。
- `lib/dev/globe_scene_poc_main.dart`：路线 C 对拍入口（与 `globe_poc_main.dart` 共用 lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/bloom/space/tier/frozen 参数）。
- Android `AndroidManifest.xml` 增加 `EnableFlutterGPU`；iOS `Info.plist` 增加 `FLTEnableFlutterGPU`。

## 2. 对拍帧

`docs/globe-baseline/b1/cur/`（6 组预设 × 桌面 1440×900 / 移动 390×844，共 12 张）：

- `default`、`sunrise`、`sunset`、`noon`、`polarNight`、`auroraCloseup`。
- 采集命令：

```bash
node tools/capture-globe-spike.mjs \
  --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b1/cur \
  --states default,sunrise,sunset,noon,polarNight,auroraCloseup \
  --wait 8000
```

- 12 帧全部出图，无黑屏；`[globe-timing] {"ready":true,"engine":"flutter_scene","tier":"medium"}` 正常。
- 与参考 B0 帧（`docs/globe-baseline/b0/ref/`）人工对照：地球表面 NE2 调色、晨昏线暖/玫瑰/蓝三带、城市灯、极光帘幕、行星带、深空方向一致；参考帧的国界/标签/Pin 由产品 Flutter 覆盖层承载（B3/B5），不在 B1 对拍范围。
- 尚未产出 SSIM/ΔE 自动评分脚本（B0.6/B7 补）。

## 3. 性能（Chrome headless，5 秒稳态）

原始数据：`docs/globe-baseline/b1/perf/chrome.json`。

| 指标 | 桌面 1440×900 | 移动视口 390×844 |
|---|---:|---:|
| 资源就绪（含首帧） | 5597 ms | 4300 ms |
| `flutter-first-frame` | 2673 ms | 1220 ms |
| rAF avg | 17.79 ms | 16.72 ms |
| rAF p50 | 16.67 ms | 16.67 ms |
| rAF p95 | 16.81 ms | 16.75 ms |
| rAF p99 | 33.32 ms | 17.10 ms |
| rAF max | 150.02 ms | 33.36 ms |
| rAF >16.7ms 帧数 / 总数 | 52 / 282 | 53 / 299 |
| JS 堆 used / total | 126.9 / 143.2 MB | 154.1 / 166.9 MB |

说明：

- 桌面/移动视口 p50/p95 均约 60fps；桌面仍有 p99 33ms 与 max 150ms 尖峰（B6 用 `FLUTTER_SCENE_PROFILE` 定位）。
- 资源就绪 5.6s/4.3s、首帧 2.67s/1.22s，**未达到 B1 冷启动 ≤2s 目标**；B0.5 同口径为 5.47s/4.21s，说明瓶颈在 Flutter 启动 + 字体/纹理加载，B6 用 KTX2/按需加载/裁剪字体处理。
- JS 堆高于 B0.5（62/51MB）主要因为本 POC 入口带入了产品字体与完整 Flutter 资源；不是地球渲染本身。
- 包体：`flutter_scene_generated/` 约 15MB（含 2K+4K 纹理；移除未用的 cloud/noise 后约 13.4MB），材质 shaderbundle 175KB；Web 首屏新增 ≤4MB（gzip/br）目标需 B6 KTX2/按需加载达成。

## 4. 验证

- `flutter analyze`（B1 新增/修改文件）：0 issue。
- `node tool/run_gates.mjs --fast`：通过（209s）。
- Web release 构建：`flutter build web --release --no-tree-shake-icons --dart-define=EXPLORE_GLOBE_ENGINE=scene` 通过；POC 入口构建通过。
- 未跑全量 `--skip-builds`/golden（B7 前补）；Android/iOS 未验证。

## 5. 已知缺口与下一步

| 缺口 | 现状 | 下一步 |
|---|---|---|
| 冷启动/首帧 | 5.6s/4.3s 资源就绪，首帧 2.67s/1.22s | B6：KTX2、按需加载、字体裁剪、warmUp 预编译 |
| 桌面 p99/max 尖峰 | p99 33ms、max 150ms | B6：`FLUTTER_SCENE_PROFILE`/Impeller timeline 定位 |
| 云/大气/极光/环 | 仍为 B0.5 spike 级材质 | B2/B3 按参考逐项精修 |
| 星场/流星/尘粒/国界 | 未实现（B1 仅深空程序星点） | B0.6 能力探针 + B3 |
| Bloom/暗角 | 引擎内置近似；暗角在 tone map 后 | B4：参考暗角 `PostEffect(beforeTonemap)` + Bloom 对齐 |
| 自动评分 | 仅人工对照 | B0.6/B7：SSIM/ΔE/亮度直方图/10 秒序列 |
| 主 App 集成 | 开关已接，默认 fragment；未在完整 ExploreMapShell 走查 | B5：交接/手势/Pin/生命周期 |
| 移动端真机 | 无真机 | B6/B7：真机或云真机 |
