# 探索页 3D 地球：视觉复刻与性能优化执行计划

> 状态：v8（2026-12-30）；**B0/B0.5/B1/B2 已完成，B0.5 判定 GO（路线 C）；B0.6 复核后不单独执行，剩余能力探针并入 B3/B4/B6；B3 部分完成（尘粒未出图），B4 暗角已完成、Bloom 待收口；B5–B7 待执行**。
> 目标：**完全复刻参考项目的 3D 地球形式**（逐层对齐 + 同参对拍 + 量化指标），同时让 Web 与手机端性能优于参考/当前实现。
> 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（Three.js 0.188 / WebGL2 / EffectComposer）。
> 范围：`focustrail_flutter/lib/features/explore/globe/**`、`assets/globe/**`、`hook/build.dart`、`pubspec.yaml`、平台工程配置。
> 说明：Android/iOS 无真机，移动端结论标注“未验证”；B0/B0.5 报告见 `docs/globe-baseline/`。

## 0. 已确认约束

| 项 | 约束 |
|---|---|
| 平台 | Android / iOS 为主，Web 作为开发预览端（Chrome 为主）；Windows 仅本地辅助 |
| 视觉 | 完全复刻参考 3D 地球形式；同相机/太阳/时间/视口/DPR 对拍 + 逐层 A/B + 量化指标 |
| 日照 UI | 不加日照滑杆、初始视角不改；只保留 QA 太阳预设 |
| 性能 | Web 与手机端都要更优秀；移动端 60fps、无卡顿/掉帧/低发热；100× 作为渲染成本 stretch goal |
| 降级 | 不默认关 Bloom/降分辨率/降纹理；**DPR 上限 2 是参考自身口径，属于对齐而非降级**；仅极端设备/软件渲染安全回退 |
| 方案 | 路线 C：`flutter_scene 0.25.1`（pre-1.0，锁定版本）；路线 A（现有 FragmentProgram）保留为回退 |
| 包体 | 移动端新增资产 ≤10 MB；Web 首屏新增 ≤4 MB（gzip/br 后）、总首屏 ≤8 MB；优先 KTX2 + 按需加载 |
| 范围 | 地球、云、大气、极光、行星带、尘粒、星场、**流星**、国界/海岸、Bloom、暗角全部纳入；标签/Pin 留 Flutter 覆盖层 |
| 不纳入 3D 对拍 | 参考的 NE2 动态瓦片、道路/参考标注、3D 路线/标记（产品 2D MapLibre / Flutter 覆盖层承载；可选 B3.5） |
| 真机 | 当前无 Android/iOS 真机；B6/B7 需真机或云真机补测，未测前标注“未验证” |

## 1. 参考对齐要点（v4 复核修正）

1. **曝光/色调映射**：参考 `ACESFilmicToneMapping + toneMappingExposure = 1.06`（`GlobeViewport.tsx:394-395`）。`scene3d` 的 `ToneMappingMode.aces` 与 Three.js 0.188 同源（shader 内 `exposure / 0.6`），因此必须用 **`ToneMappingMode.aces` + `exposure: 1.06`**。B0.5 spike 的 `0.6` 是对齐旧 POC 的 Narkowicz，不是参考口径。
2. **暗角**：参考在 tone map 前执行 `vig = clamp(1 - dot(uv*1.06, uv*1.06)*0.18, 0, 1); rgb *= mix(0.66, 1.0, vig)`（`shaders.ts:1900-1926`）。B4 用 `PostEffect(beforeTonemap)` 精确复刻；B1 暂用引擎内置近似。
3. **Bloom**：参考 `UnrealBloomPass`（半分辨率基座、5 级 mip、半径 0.58；cinematic day 0.96/0.08、fusion 0.90/0.17、night 0.88/0.18；dreamy 0.92/0.12、0.84/0.22、0.82/0.24）。`scene3d` bloom 是 13-tap + 3x3 tent + soft-knee，基座最大边 256px；B4 需对比光晕宽度/亮度，必要时自定义后处理链或 patch。
4. **DPR 上限 2**：参考 `min(devicePixelRatio, 2)`（软件 GL 为 1）；3× 手机像素量降 2.25×。
5. **冷启动 P0**：B0.5 首次 `loadMs` 可达 118.9s/首帧黑屏；B1 必须 `warmUp`/预加载/加载态/错误态，目标热启动首帧 ≤1s、冷启动 ≤2s、无黑屏。
6. **包体提前治理**：B0.5 地球资源约 10.5MB 未压缩（shaderbundle 3.51MB + fstex 6.95MB）+ main.dart.js 2.53MB；KTX2/压缩/按需加载从 B1 起每批记录。
7. **能力探针前置（B0.6）**：B0.5 未验证 4200 星 GPU 点精灵/实例化、720 尘粒、3 条引导线、NE 国界 GPU 线、自定义 `PostEffect`、KTX2；B1 前先做 0.5–1 天最小探针。
8. **对拍升级**：6 组预设 + 逐层 A/B + ROI 掩码（屏蔽参考 HUD/Pin/标签）+ SSIM/ΔE2000/亮度直方图/局部取色 + 10 秒序列稳定性；结果落 `docs/globe-baseline/parity/`。
9. **架构边界**：`globe_scene_engine` 适配层隔离 `flutter_scene`/`scene3d` API；`ExploreMapShell`/`GlobeController`/`GlobeTransitionModel` 状态机不改；feature flag `EXPLORE_GLOBE_ENGINE=scene|fragment` 保留回退。
10. **每批性能门禁**：B1–B7 每批记录首帧/冷启动、帧时间 p50/p95/p99、内存、包体。

### 1.1 参考层与 Flutter 对应

| 层 | 参考实现 | 路线 C 目标 |
|---|---|---|
| 深空穹顶 | 半径 68 球（40×28），Milky Way/暗裂/星云/日冕 | 球网格 + 参考 shader（B1 已移植最小版） |
| 星场 | 4200 星 + 44% 银道聚集 + 65 hero 星 + Airy 星芒 | GPU 点精灵/实例化（B3） |
| 流星 | `createMeteorSystem(4)` | 4 条偶发流星（B3） |
| 地球 | 128×96 球 + day/night/normal/data/dark + 晨昏线/城市灯/极光反照 | 参考 shader 逐项移植（B1） |
| 云 | 1.016R 球壳 + `sampleClouds`/`sampleCirrus` + 自阴影/晨昏色/城市底光 | 参考 shader 逐项移植（B2） |
| 大气 | 内层 1.012R + 外层 1.15R 球壳，`sunBias`/Mie/晨昏暖弧 | 参考 shader 逐项移植（B2） |
| 极光 | 6 条 224×18 帘幕 + `Vertex()` billow + fbm3/细丝/亚暴/四色光谱 + additive | 参考 shader 逐项移植（B2） |
| 行星带/尘粒 | 环 240×2 + 720 尘粒 + 3 条 hairline 引导线 | GPU 网格/粒子（B3） |
| 国界/海岸 | NE 50m 矢量线 GPU 绘制 | GPU 线/网格（B3） |
| 后处理 | UnrealBloom + Vignette + ACES + sRGB | 精确对齐（B4） |
| 标签/Pin | DOM/Canvas 覆盖层 | 继续 Flutter 覆盖层（不放进 3D） |

## 2. 性能预算

| 指标 | Web（Chrome release） | 移动端（Android/iOS 真机） | 测量方式 |
|---|---|---|---|
| 帧时间 | 桌面 1440×900：p50/p95 ≤16.7ms、p99 ≤33ms；移动视口 390×844：p95 ≤16.7ms | 中端 p95 ≤16.7ms；高端 120Hz 尽量 p95 ≤8.3ms | Chrome rAF + FrameTiming；`flutter run --profile` + DevTools/Impeller timeline |
| UI 线程 | ≤2ms/帧 | ≤2ms/帧 | Timeline |
| GPU/光栅 | 不靠默认降级；p99 尖峰 ≤2 帧 | 中端 ≤8ms/帧；高端 ≤4ms/帧 | `FLUTTER_SCENE_PROFILE` / Impeller timeline |
| 首帧/冷启动 | 热启动 ≤1s；冷启动 ≤2s；无黑屏 | 热启动 ≤1s；冷启动 ≤2s；无黑屏 | A7 probe / `[globe-timing]` 日志 |
| 包体 | 首屏新增 ≤4MB（gzip/br 后）、总首屏 ≤8MB；地球资源 ≤10MB 未压缩 | 新增资产 ≤10MB；优先 KTX2/ASTC/ETC2 | 构建产物统计 |
| 内存 | JS 堆 used ≤80MB；无逐帧增长 | medium 档 ≤40 MiB 纹理；无逐帧增长 | DevTools memory / 真机 profiler |
| 静置/后台 | 0 fps，ticker 停止 | 0 fps，ticker 停止 | 帧计数/探针 |
| 连续 5 分钟 | 无明显掉帧/内存增长 | 无明显热降频/掉帧 | 真机温度/帧率记录 |
| 极光/云/Bloom 工作量 | 相对 B0 降 ≥10×（目标 100×） | 同左 | 着色器指令/像素计数 + 实测 |
| 视觉复刻 | 逐层 A/B + 同参对拍：SSIM ≥0.95、地球盘 ΔE2000 p95 ≤3、亮度直方图相关 ≥0.98；10 秒序列无可见闪烁 | 同左（真机后补） | `docs/globe-baseline/parity/` + 人工评审 |

**安全回退**（非默认路径）：无 WebGL2/软件渲染/Flutter GPU 不可用；极端低端设备实测无法维持 30fps；回退必须保持“能看、能交互”，不能比当前更慢。

## 3. 执行计划

> 原则：每批独立可回滚；先加开关/基线，再改行为；每批跑对应测试 + 对拍 + 性能记录。

### 已完成

- **B0**：基线/对拍工具、参考 12 帧、Flutter POC 12 帧、Chrome 帧时间/内存/首帧、每层 CPU paint 耗时；报告 `docs/globe-baseline/b0/report.md`。
- **B0.5（GO 路线 C）**：`flutter_scene 0.25.1` 在 Chrome/CanvasKit 跑通；6 张 `.fmat` + 6 条极光帘幕 + Bloom/ACES/暗角；`sunrise`/`sunset`/`noon`/`polarNight`/`auroraCloseup` 对拍帧、2K/4K 性能、`presentation=dom`、真实 MapLibre + SceneView + 覆盖层/Pin 合成验证；报告 `docs/globe-baseline/b0.5/report.md`。

### 待执行

#### B0.6 — 能力探针与冷启动/包体基线（0.5–1 天；复核后并入 B3/B4/B6，不单独执行）

> 2026-12-29 复核：B2 所需 `.fmat` 能力已在 B0.5/B1 验证，不需要先做 B0.6；B2 报告已记录冷启动/首帧/包体基线。剩余探针按归属并入：InstancedMesh/GPU 粒子/点精灵、hairline 引导线、NE 国界线/网格 → B3；`PostEffect(beforeTonemap)` → B4；KTX2/冷启动黑屏与 118.9s 根因 → B6。能力矩阵在对应批次报告里逐项给出“可用/不可用 + 替代方案”。

- 验证 `InstancedMesh`/GPU 粒子/点精灵（4200 星、720 尘粒）、3 条 hairline 引导线、NE 国界 GPU 线/网格、`PostEffect(beforeTonemap)`、KTX2、`SceneView.warmUp`。
- 测 release Web 冷/热启动首帧、`loadMs`、shaderbundle/fstex 体积（gzip/br 后）；定位 B0.5 118.9s 冷启动原因。
- 产出 `docs/globe-baseline/b0.6/report.md`（能力矩阵 + 替代方案 + 基线）。

**验收**：每项能力有“可用/不可用 + 替代方案”；冷启动/包体有可复现数据。

#### B1 — 场景骨架 + 地球/太阳/晨昏线 + 色彩管线（已完成，见 `docs/globe-baseline/b1/report.md`）

- 新增 `globe_scene_engine` 适配层；`ExploreMapShell` 通过 `EXPLORE_GLOBE_ENGINE=scene|fragment` 选择引擎（默认 fragment，B1 对拍通过后切 scene）。
- 引入 `flutter_scene 0.25.1`、`vector_math`、`hooks`；配置 Android manifest / iOS Info.plist 的 Flutter GPU 开关；接入 `hook/build.dart`（`buildTextures`/`buildMaterials`/`buildScenes`）与 `flutter_scene_generated/` 资产。
- 地球球体（128×96）+ day/night/normal/data/dark 纹理；参考 earth shader 逐项移植（噪声 hash、城市灯、晨昏线权重/宽度、云影、NE2 tile 覆盖值、cinematic 调色、`direct_output` 软件 GL 回退）。
- 色彩管线：`ToneMappingMode.aces` + `exposure: 1.06`；DPR 上限 2；暗角 B1 用引擎内置近似，B4 换精确 `PostEffect`。
- 相机/手势/自动旋转接入 `SceneView`；默认 `lat=26, lon=74, distance=3.68, sun=34/16`；QA 太阳预设。
- 冷启动：`Scene.initializeStaticResources()` + `SceneView.warmUp` + 加载态/错误态；目标热启动 ≤1s、冷启动 ≤2s、无黑屏。
- 对拍：默认/朝阳/日落/正午/极夜；逐层 A/B；记录首帧/帧时间/内存/包体。

**B1 结果**：12 帧对拍全部出图、无黑屏；地球/晨昏线/色彩方向与参考一致；桌面/移动视口 rAF p50/p95 约 16.7ms；`flutter analyze` 0 issue、`--fast` 门禁通过。**未达标**：资源就绪 5.6s/4.3s、首帧 2.67s/1.22s（冷启动 ≤2s 未达成）；桌面 p99 33ms/max 150ms；云/大气/极光/环仍为 spike 级；星场/流星/尘粒/国界未实现；Bloom/暗角仍为引擎近似。默认仍走 fragment（B1 场景尚无国界/标签等，待 B3/B5 补齐后切默认）。详见 `docs/globe-baseline/b1/report.md`。

**验收**：地球/晨昏线/色彩同参对拍达到 §2 视觉指标；朝阳/日落差异明显；默认视角不回归；Chrome 跑通；无黑屏；Android/iOS 未验证。

#### B2 — 极光/云/大气（5–8 天；已完成，见 `docs/globe-baseline/b2/report.md`）

- 极光：6 条帘幕（224×18）+ `Vertex()` billow + 参考 `NOISE_3D_GLSL` fbm3/细丝/亚暴/四色光谱 + additive + depth test；逐帘幕独立加色。
- 云：1.016R 球壳 + 参考 `sampleClouds`/`sampleCirrus`；自阴影、晨昏金/玫瑰、夜间城市底光。
- 大气：内层 1.012R + 外层 1.15R 球壳，`sunBias` 昼/夜、Mie 前向散射、晨昏暖弧。
- 对拍：极光特写/默认/朝阳/日落；10 秒序列检查闪烁/漏帘；逐层 A/B。

**B2 结果**：新增内层大气材质并把外层大气重写为参考 BackSide 外晕；云/极光按参考逐项对齐（修正云夜间纹理双重提亮、对齐 render order）；6 组预设 12 帧对拍 + 逐层 A/B + 桌面/移动 10 秒序列（相邻帧最大平均亮度差 0.0096/0.0173，无闪烁/漏帘）；桌面 rAF avg 17.36ms（B0 40.85ms）、移动视口 p95 16.76ms（B0 33.49ms）；analyze 0 issue、`--fast` 门禁通过。**未达标**：冷启动/首帧（资源就绪 5.87s/4.22s、首帧 2.69s/1.36s）、新配置首页面长时间黑屏、桌面 p99/max 尖峰、Bloom/暗角仍为引擎近似；星场/流星/尘粒/国界未迁移。详见 `docs/globe-baseline/b2/report.md`。

**验收**：极光形态/颜色/重叠亮度接近参考；云/大气观感一致；无可见闪烁；性能优于 B0。

#### B3 — 行星带/尘粒/星场/流星/国界（3–5 天；部分完成，见 `docs/globe-baseline/b3/report.md`）

- 行星带：环网格/材质（240×2），远/近半深度、地球本影、Cassini 缝、ribbon。
- 尘粒：GPU 粒子/实例化（720 颗）+ 3 条 hairline 引导线；地球阴影/闪烁。
- 星场：4200 星 GPU 点精灵/实例化 + 44% 银道聚集 + 65 hero 星 + Airy 星芒 + 闪烁/自转。
- 流星：4 条偶发流星（参考 `createMeteorSystem(4)`）。
- 国界/海岸：NE 50m 线几何（GPU 线/网格）；保持台湾/港澳合规处理。
- 标签/Pin：继续 Flutter 覆盖层。
- 可选 B3.5：如产品要求 3D 表面瓦片细节，再评估 NE2 瓦片/道路/参考标注。

**验收**：环/尘/星/流星/国界与参考观感一致；无 CPU 逐帧投影瓶颈；标签/Pin 位置正确。

**B3 结果**：行星带/引导线/星场/流星/国界按参考逐项移植，`orbitGroup` 朝向、环带 shader、星场分布与闪烁、流星预设与 shader、NE 50m 国界参数均与参考对齐；新增 dev-only `window.__globePoc.apply()` 状态切换与单会话批量截图，12 帧 + 两组逐层 A/B 落 `docs/globe-baseline/b3/`。像素确认：环带亮度 26.1 vs 参考 27.7、国界线亮度 96.9 vs 87.5（原 118.9）、星场像素 446 → 1 608。**未完成**：尘粒 0 像素（实例化与 `BillboardGeometry` 两条路径都不出图，见报告 §5）；流星在 6 组预设视锥内不可见（参考同参数下同样不可见，需专用 QA 位姿）；环缺显式 `render_order`。

#### B4 — 后处理：Bloom/ACES/暗角/色彩管理（2–3 天；暗角已完成，Bloom 待收口，见 `docs/globe-baseline/b4/report.md`）

- 确认 ACES + exposure 1.06 与参考 `OutputPass` 一致；`PostEffect(beforeTonemap)` 暗角逐字对齐。
- Bloom：按 mood 对齐阈值/强度/半径；对比 `scene3d` bloom 与 `UnrealBloomPass` 的光晕宽度/亮度/5 级 mip；必要时自定义后处理链或 patch `scene3d`。
- 校准线性 HDR → ACES → sRGB；对拍深空黑位、城市灯、极光、晨昏线。

**验收**：Bloom/暗角/ACES 同参对拍达标；无过曝/灰雾；性能达标。

**B4 结果**：暗角改为参考公式的 `PostEffect(beforeTonemap)`（`shaders/vignette_post.frag` + build hook shaderbundle），A/B 实测中心 0.9995、角落 0.958，与参考 `mix(0.66,1,vig)` 同形同量级；ACES + exposure 1.06 与参考 `OutputPass` 口径一致；Bloom 参数（0.17/0.58/0.90）与参考逐一对应，但算法不同（scene3d 13-tap/256px vs UnrealBloomPass 5 级 mip），光晕宽度尚未实测对齐。**未完成**：Bloom 光晕宽度/软硬对拍、深空黑位/城市灯/晨昏线取色、含新暗角的 12 帧 + 10 秒序列复跑。

#### B5 — 集成：交接/手势/Pin/生命周期（3–5 天）

- `SceneView` 放进 `ExploreMapShell`；与 2D `TrailMap`/MapLibre PlatformView 叠放、透明度、交接（`GlobeDissolveState`/`GlobeTransitionModel`）。
- 手势：拖动/双指缩放/滚轮/惯性/自动旋转；选中路线暂停自转；重置视角；与 `GlobeController` 位姿同步。
- Pin 卡/标签/搜索/筛选等 Flutter 覆盖层与 3D 场景的坐标/命中/层级。
- 生命周期：后台/不可见停帧；`warmUp`；资源 dispose；错误回退到 fragment/2D。
- 2D 交接：opacity 用材质/场景参数，避免每层 `saveLayer`；验证 `ScenePresentation.domCanvas` 与默认呈现。

**验收**：交接无闪/无黑；手势跟手；Pin 命中正确；后台 0 fps；Chrome 跑通；Android/iOS 未验证。

#### B6 — 性能调优（Web + 移动端，2–4 天）

- 用 `FLUTTER_SCENE_PROFILE`/Impeller timeline 定位 pass/绘制/绑定成本；优化 draw call、材质实例、纹理采样、粒子数量。
- 纹理：KTX2/ASTC/ETC2 + mipmap + 各向异性；按设备选 4K/2K/1K；Web 首屏按需加载；记录 gzip/br 体积。
- 渲染图：关闭不需要的 pass（AO/SSR/DOF/God rays 等默认关）；只保留 Bloom/ACES/暗角；DPR 上限 2。
- Web：Chrome release 冷/热启动、CanvasKit vs Skwasm、`domCanvas` vs 默认、p99 尖峰、内存。
- 移动端：真机或云真机（Firebase Test Lab / BrowserStack）跑 profile；60fps/120Hz、发热、内存、首帧；无真机则标注“未验证”。

**验收**：Web 与目标移动设备 60fps；p95 帧时间在预算内；内存/首帧/发热/包体达标；无可见降级。

#### B7 — 验收、文档与回滚（2–3 天）

- 全量对拍（默认/朝阳/日落/正午/极夜/极光/交接）+ 逐层 A/B + 10 秒序列；Chrome 走查；Android/iOS 真机/云真机后补。
- 更新 `lib/features/explore/globe/README.md`、`docs/explore-globe-style-spec.md`、`docs/globe-assets.md`、`docs/architecture.md`（如边界变化）、`docs/README.md`。
- 记录性能前后对比、未达标项、回滚方式；feature flag 保留路线 A 一个版本。
- 提交前 `node tool/run_gates.mjs --skip-builds`；CI 全量兜底。

**验收**：门禁通过；性能/视觉预算达标；文档同步；可一键回退。

### 路线 A（回退，仅 NO-GO 时启用）

现有 `FragmentProgram` 深度优化：B1A 晨昏线对齐；B2A 极光重做（逐命中线性加色/去平均/便宜 glow）；B3A 渲染图/填充率/缓存；B4A 低分辨率 Bloom；B5A UI 线程/生命周期；B6A 验收/文档。路线 C 已 GO，不投入路线 A，除非 B0.6/B1 发现阻断问题。

## 4. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| `flutter_scene`/`scene3d` pre-1.0 API 变化 | 升级/维护成本 | 锁定 0.25.1；适配层隔离；保留路线 A |
| Flutter GPU 开启/平台配置 | Android/iOS 构建/运行失败 | manifest/Info.plist 已配置；CI/真机验证；Web 无需 |
| `.fmat` 能力不足（实例化/点精灵/线） | 无法 1:1 移植 | B0.6 逐项探针；必要时拆材质/预烘/实例化 quad/程序星点 |
| 冷启动 shader 编译 118.9s / 首帧黑屏 | Web 首屏不可用 | B1 `warmUp`/预加载/加载态/错误态；B0.6 定位原因 |
| 曝光/色调映射口径错误 | 整体亮度/高光/饱和度差 1.77× | B1 起 `ToneMappingMode.aces` + `exposure: 1.06`；重新对拍 |
| Bloom 算法差异（scene3d 256px 基座 vs UnrealBloomPass 半分辨率 5 级） | 光晕宽度/亮度不一致 | B4 对比 kernel/spread；按 mood 调参；必要时自定义后处理链或 patch |
| 与 MapLibre PlatformView 合成 | 交接闪/黑/层级错 | B0.5 已验证最小叠放；B5 完整交接/手势/Pin |
| WebGL2/双 context/内存 | Web 预览卡顿/崩溃 | Chrome 先验证；CanvasKit/Skwasm 各跑；按需加载/KTX2 |
| 移动端真机缺口 | 性能/视觉结论偏差 | B6/B7 用真机或云真机；没有则明确标注未验证 |
| 预烘/KTX2 资产与许可 | 包体/合规 | 登记 `ATTRIBUTION.md`；控制包体；优先复用现有纹理 |
| 3D 瓦片/道路/参考标注范围争议 | 需求蔓延/网络依赖 | 不纳入 3D 视觉对拍；产品 2D MapLibre 承载；如需要单开 B3.5 |
| 性能优化改变视觉 | 用户不接受 | 每批对拍 + 容差；feature flag 可回退；不默认降级 |
| 测试盲区 | golden 不覆盖 GPU | 真机/Chrome 截图 + 对拍脚本；golden 只覆盖壳层/状态机 |

## 5. 文件地图

| 文件/目录 | 批次 | 用途 |
|---|---|---|
| `focustrail_flutter/lib/dev/globe_poc_main.dart`、`globe_view.dart` | B0 | 对拍参数/冻结时间 |
| `focustrail_flutter/pubspec.yaml`、`android/app/src/main/AndroidManifest.xml`、`ios/Runner/Info.plist` | B1 | 引入 `flutter_scene`/`vector_math`/`hooks`、开启 Flutter GPU |
| `focustrail_flutter/hook/build.dart` | B1 | `buildTextures`/`buildMaterials`/`buildScenes` 资产管线 |
| `focustrail_flutter/assets/globe/materials/*.fmat` | B1–B4 | 地球/极光/云/大气/环/深空/星场/流星材质 |
| `focustrail_flutter/lib/features/explore/globe/globe_scene_engine.dart` | B1 | `flutter_scene` 适配层/场景构建/资源生命周期 |
| `focustrail_flutter/lib/features/explore/globe/globe_scene_engine_view.dart` | B1/B5 | `SceneView` 包装、加载/错误态、warmUp、DPR 上限 2 |
| `focustrail_flutter/lib/features/explore/globe/explore_map_shell.dart` | B1/B5 | 引擎选择、交接、手势、Pin |
| `focustrail_flutter/lib/features/explore/globe/globe_controller.dart` | B1/B5 | 相机/太阳参数、手势 |
| `focustrail_flutter/shaders/*.frag`、`lib/features/explore/globe/*_layer.dart` | 路线 A | 回退路径（保留，不主动优化） |
| `focustrail_flutter/test/features/explore/globe_*`、`test/golden/` | B1–B7 | 单测/golden/基准 |
| `tools/capture-globe-parity.mjs`、`tools/benchmark-globe-scene.mjs` | B1/B6 | 逐层 A/B、SSIM/ΔE、10 秒序列、性能基准 |
| `docs/globe-baseline/b0.6/`、`docs/globe-baseline/parity/` | B0.6/B1–B7 | 能力探针、复刻评分卡、对拍帧 |
| `docs/globe-baseline/`、`docs/globe-assets.md`、`docs/explore-globe-style-spec.md` | B0/B7 | 基线/资产/视觉规范 |

## 6. 验收清单（最终）

- [x] B0 基线/对拍工具完成；参考项目同参帧可复现。
- [x] B0.5 spike 有明确 GO/NO-GO 结论与报告；GO 路线 C 在 Chrome 跑通；Android/iOS 未验证。
- [ ] B0.6 能力探针完成：星场/尘粒/引导线/国界/自定义后处理/KTX2/warmUp 有结论与替代方案；冷启动/包体基线落盘（复核后并入 B3/B4/B6；冷启动/包体基线已见 B2 报告）。
- [x] B1 场景骨架/地球/晨昏线/色彩管线落地：`flutter_scene` 接入、参考 earth shader、ACES 1.06、DPR 上限 2、12 帧对拍、`--fast` 通过；见 `docs/globe-baseline/b1/report.md`。
- [x] B2 极光/云/大气落地：参考 shader 逐项移植、双壳大气、云夜间采样修正、12 帧对拍 + 逐层 A/B + 10 秒序列、性能优于 B0；见 `docs/globe-baseline/b2/report.md`。
- [ ] B3 行星带/尘粒/星场/流星/国界：环/引导线/星场/流星/国界已落地并有像素确认；**尘粒未出图**、流星缺专用 QA 帧（见 `docs/globe-baseline/b3/report.md` §5）。
- [ ] B1 冷启动达标：热启动首帧 ≤1s、冷启动 ≤2s、无黑屏（当前资源就绪 5.9s/4.2s、首帧 2.7s/1.4s，B6 处理）。
- [ ] 朝阳/日落/正午/极夜四组对拍通过；地球盘 ΔE2000 p95 ≤3、SSIM ≥0.95（B7 补 ROI/SSIM/ΔE 自动评分）。
- [x] 极光形态/颜色/重叠亮度/细丝一致性接近参考；10 秒无跳变（B2；全圆盘原始指标与残余差异见报告）。
- [ ] 云/大气/行星带/尘粒/星场/流星/国界/标签全部纳入；默认视角/极光特写/交接无视觉回归（云/大气/极光/环/星场/国界已完成；尘粒、标签与交接待 B3 收口/B5）。
- [ ] Bloom/暗角/ACES 同参对拍达标；Bloom 不糊成雾（暗角已按参考 `beforeTonemap` 公式复刻并 A/B 验证；Bloom 仅参数对齐，光晕宽度待收口）。
- [ ] Web：首屏新增 ≤4MB（gzip/br 后）、总首屏 ≤8MB；桌面/移动视口 p95 ≤16.7ms；无黑屏。
- [ ] 移动端：真机/云真机 60fps，p95 帧时间在预算内；UI 线程 ≤2ms；后台/静置 0 fps；无真机则标注“未验证”。
- [ ] 极光/云/Bloom 工作量相对 B0 降 ≥10×（目标 100×），记录实测数据。
- [ ] 内存/首帧/热稳定性达标；不默认降级；极端设备安全回退可用。
- [ ] 相关单测/golden/`--skip-builds` 通过；文档同步；可回滚。

## 7. 当前状态与命令

### 7.1 当前状态

- B0/B0.5 已完成，GO 路线 C；**B1/B2 已完成（有已知缺口）**；**B3 部分完成**：环/引导线/星场/流星/国界按源码对拍落地并有像素确认，尘粒未出图。报告 `docs/globe-baseline/b1|b2|b3/report.md`。
- 未达标项：冷启动首帧约 105s（新 Chrome 进程，profile 不缓存）、同进程第二页 1.6–3.4s；桌面 p99 33ms/max 133ms；尘粒 0 像素；流星需专用 QA 位姿；Bloom/暗角仍为引擎近似（scene3d 暗角在 tone map 之后，参考在之前）。
- 下一步：B3 收口（尘粒绘制路径、环 `render_order`、流星 QA 帧）→ B4 后处理（`PostEffect(beforeTonemap)` 暗角 + Bloom 光晕宽度）→ B5 集成 → B6 性能（冷启动 105s 根因/KTX2/真机）→ B7 验收。
- 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`；`node_modules` 已安装，Vite 端口 3100。
- 本机：Windows，Flutter 3.47.9，Chrome/Edge；无 Android/iOS 真机。
- 当前工作树改动：B0/B0.5/B1/B2/B3 产物、计划文档、`flutter_scene` 接入与 B1–B3 代码；待提交。

### 7.2 常用命令

```bash
# Flutter 工程
cd focustrail_flutter
tool\use-flutter.cmd pub get
tool\use-flutter.cmd analyze
node tool/run_gates.mjs --fast
node tool/run_gates.mjs --smoke
node tool/run_gates.mjs --skip-builds

# 路线 C Web 构建（B1 起）
tool\use-flutter.cmd build web --release --no-tree-shake-icons --dart-define=EXPLORE_GLOBE_ENGINE=scene

# 参考项目（B0 对拍）
cd /d/BaiduNetdiskDownload/星图地球-·-minimalist-3d-globe
npm run dev

# 文档链接检查
cd focustrail_flutter
node ../tools/check_docs_links.mjs
```

### 7.3 不要做

- 不加日照滑杆、不改初始视角（只加 QA 用太阳参数/预设）。
- 不把“关 Bloom/降分辨率/降纹理”作为默认路径；DPR 上限 2 是参考口径，不算降级。
- 不把标签/Pin 放进 3D 引擎（继续 Flutter 覆盖层）。
- 不把参考的 NE2 瓦片/道路/参考标注/3D 标记混入 3D 视觉对拍。
- 不并发跑两个 `flutter test` / `flutter build`。
- 不提交 `.temp/`、`gates_log/`、`build/`、`.dart_tool/`、截图产物、`node_modules/`。
- 不声称 Android/iOS 已验证；没有真机就明确写“未验证”。

## 8. 执行效率与验证分层（2026-12-29 复盘，B3–B7 全程执行）

### 8.1 B2 耗时复盘

B2 实际约 3 小时 20 分，其中：Web release 构建约 8 分钟、对拍/诊断/序列截图约 15 分钟、`run_gates --fast` 223 秒、性能基准与 12 组指标约 6 分钟；**约 45 分钟花在排查“新 Chrome 配置首个页面长时间黑屏”**，另约 10 分钟因黑帧重拍。黑帧根因是 B0.5/B1 已记录的冷启动问题，不是 B2 shader 内容问题；`capture-globe-spike.mjs` 已加预热页与空白帧重载重试。

### 8.2 结论：合并会话 + 减少等待 + 日常关键预设 + 里程碑全量是对的，但还不是完整最优解

- 仅把多个预设/诊断/序列放进同一个 Chrome 启动，仍会在每个状态 `goto` 重新加载页面，省不掉每状态约 10–15 秒的 Flutter 启动 + 字体/纹理/着色器编译。
- 真正的大头是**避免页面重载**：让 dev-only POC 支持状态切换（相机/太阳/时间/图层）而不 reload，截图脚本等待“首帧实际呈现 + 画面稳定”而不是固定 `--wait 6000/8000`。
- CI 边界要写清：标准 GitHub-hosted runner 可跑 analyze/test/golden/覆盖率，但**没有硬件 GPU**；B0.5 已确认视觉/帧时间结论要求硬件 GPU，软件 GL 的帧时间不可比。Chrome 对拍/性能不能直接甩给标准 CI，需要本机、自托管 GPU runner 或云真机。

### 8.3 B3 开工前优先改造（按收益排序；B3–B7 全程复用，不重复走慢路径）

1. **POC dev-only 状态切换**（收益最大）：在 `lib/dev/globe_scene_poc_main.dart` 暴露仅 dev 的 JS 入口（如 `window.__globePoc.apply({lat, lon, dist, sun, sunLat, lighting, clouds, aurora, rings, bloom, space, time, frozen})`），或监听 `hashchange`；相机/太阳/时间/图层切换不 reload 页面。配套把 `GlobeSceneEngine` 的 `sun_dir`/lighting/图层可见性从“仅 `load()` 设置一次”改为可更新（或保留材质、切换 `Node` 可见性）。只进 dev 入口，不进产品路由。
2. **首帧/稳定帧信号**：POC 在首帧实际呈现后输出 `[globe-timing] first-frame`（例如首次 `onTick` 之后）；截图脚本等到该信号 + 连续两帧画面差低于阈值再截图，替代固定 8 秒等待；保留空白帧检测与重载兜底。
3. **单 Chrome 会话批处理**：把预设/逐层 A/B/序列/性能前的页面加载合并到一次 Chrome 启动，预热页只开一次；即使第 1 项暂未做，也能省掉多次浏览器启动与预热。
4. **可选实验**：Chrome `userDataDir` 指向被忽略的临时目录（如 `D:/Temp/globe-chrome-profile`）保留 GPU shader cache，验证能否省掉预热页。
5. **shader 调参走热重载**：改 `.fmat`/视觉参数先用 `tool\use-flutter.cmd run -d chrome` 迭代；只有需要测量帧时间/包体或出正式对拍帧时才跑 `flutter build web --release`。

### 8.4 验证分层（日常 / 里程碑）

| 场景 | 本地必跑 | 可选/不跑 |
|---|---|---|
| 纯文档/计划 | `node tools/check_docs_links.mjs` | 不跑 Flutter/Chrome |
| 改单层视觉/shader | `flutter run -d chrome` 热重载；桌面关键预设（`default` + `auroraCloseup`，必要时 `polarNight`）；受影响测试 | 不跑全量 12 帧、10 秒序列、性能基准 |
| 改逻辑/数据层 | 受影响单测 + `node tool/run_gates.mjs --smoke`；可用 `--changed --changed-from <ref>` / `gate_loop --plan` 预览选测 | 全量 `--skip-builds` 留里程碑 |
| 里程碑/提交前 | 全量 12 帧（6 预设 × 2 视口）+ 逐层 A/B + 10 秒序列 + 性能基准 + `node tool/run_gates.mjs --skip-builds` | `flutter build web --release` 只在此节点跑 |
| CI | `flutter-ci.yml`：analyze/test/golden/覆盖率 ratchet | 不在标准 CI 承诺硬件 GPU 对拍/帧时间；需要自托管 GPU runner 或真机 |

- 每批报告固定记录：构建耗时、截图耗时、门禁耗时、首帧/资源就绪、帧时间、包体，作为下一批判断是否继续优化工具链的依据。
- 不并发跑两个 `flutter test`/`flutter build`，也不并发跑两个 Chrome GPU 对拍（帧时间基准会被污染）。

### 8.5 B3–B7 逐批减少等待的做法

总原则：**每批只在“里程碑/正式验收”节点跑一次全量构建 + 全量对拍 + 性能基准；迭代过程用热重载 + 单 Chrome 会话 + POC 状态切换 + 桌面关键预设。** 任何需要等待 8 秒以上固定等待、或每个参数都重载页面的步骤，先在当批开工时消掉；每批报告记录实际耗时，若截图/等待时间超过预算，先修工具链再继续。

| 批次 | 迭代期（不等待） | 里程碑（只跑一次） |
|---|---|---|
| B3 行星带/尘粒/星场/流星/国界 | 用 §8.3 的 POC 状态切换逐层开关（rings/dust/stars/meteors/borders）在同一个 Chrome 会话里对照；桌面只拍 `default`/`auroraCloseup` 关键帧；`run -d chrome` 热重载调参 | 全量 12 帧 + 逐层 A/B + 性能基准 + `--skip-builds`；B0.6 的实例化/粒子/线能力探针并入本批报告 |
| B4 Bloom/ACES/暗角 | 把 mood/bloom/exposure/vignette 参数接入 POC 状态切换，同一会话里连续对比；热重载 `PostEffect`/fmat；不每改一个参数就重拍 12 帧 | 全量 12 帧 + 10 秒序列 + 性能基准；确认暗角 `beforeTonemap` 与 Bloom 光晕宽度/亮度 |
| B5 集成/交接/手势/Pin/生命周期 | `flutter run -d chrome` 热重载走查交接/手势/Pin；只跑受影响 widget/golden 测试（`--changed`）；不每次改 UI 都做 release 构建 | 完整交接/手势/Pin/生命周期走查 + 全量 12 帧 + `--skip-builds` |
| B6 性能调优 | 同一次 release 构建里用 POC 状态切换批量跑 CanvasKit/Skwasm、presentation、DPR、tier 等配置；保留静态服务与 Chrome profile；用首帧信号代替固定等待；只对已稳定的代码测帧时间 | 最终 Web 桌面/移动视口性能 + 包体 + 真机/云真机 profile；Android/iOS 真机结果单独记录 |
| B7 验收/文档/回滚 | 只补受影响状态的帧/指标；文档与链接检查单独跑 | 最终全量对拍 + 逐层 A/B + 10 秒序列 + 性能对比 + `--skip-builds`/CI 全量兜底，只跑一次 |

- 通用底线：不为了“看一眼”启动完整 release 构建；不在日常重复跑全量 12 帧/10 秒序列/性能基准；不重复排查已知冷启动黑帧（工具已预热 + 空白帧重载）；CI 只承接 analyze/test/golden/覆盖率，硬件 GPU 对拍与帧时间留在本机/自托管 GPU 或真机。

### 8.6 源码级对拍优先（2026-12-30 起，B3 起强制）

像素对拍的成本是「构建 3–4 min + 新进程首帧约 105s + 截图/分析 1–2 min」，一轮 5–7 分钟，且只能告诉你「不一样」，不告诉「为什么」。B3 改为：

1. 先按层做**源码对拍**：图元类型（`Points`/`Mesh`/`LineSegments` vs `InstancedMesh`/`BillboardGeometry`/`LineSegmentsGeometry`）、实例属性布局、尺寸/距离换算公式、混合模式、深度写/测、`render_order`、以及每个 uniform 的参考数值；
2. 只有「源码一致」之后才进像素确认，并用**逐层开关**的像素差证明该层真的产生像素（避免肉眼误判「看起来有」）；
3. 一轮改动尽量合并（材质 + 引擎 + 工具），把构建次数压到每批 1–2 次。

B3 用这条路径直接发现了两个肉眼看不出的问题（星场/尘粒的亚像素丢弃、尘粒实例数据全零）。后续批次：**先对源码，再对像素**；像素帧只用于最终验收与报告。
