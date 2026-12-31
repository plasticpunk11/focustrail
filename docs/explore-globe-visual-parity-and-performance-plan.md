# 探索页 3D 地球：视觉复刻与性能优化执行计划

> 状态：v13（2026-12-31）；**B0/B0.5/B1/B2 已完成，B0.5 判定 GO（路线 C）；B0.6 复核后不单独执行；V0 验证契约已完成；B3 已完成（尘粒出图、环 render_order、流星 QA 帧）；B4 已完成（暗角/ACES/深空黑位/国界收敛；Bloom 算法差异已量化并转 B6）；B5 已完成（scene 路径手势/标签/首帧门控/生命周期，Chrome 交接走查）；B6 已完成（尘粒 CPU→GPU、Bloom 链长 5、内置暗角、Web/纹理分档与 CanvasKit/domCanvas/Skwasm 对比）；B7 已与第一性原理性能计划 Phase 4 合并执行（2026-12-31）：里程碑 12 帧 + 逐层 A/B + 10 秒序列复跑、文档同步、性能门禁落地；性能残余（冷启动首帧 5.8 s、壳层 DPR1 33 ms p95、自适应质量误降级、Bloom 软膝、JS 堆）见 [第一性原理计划 §12.9](explore-globe-performance-first-principles-plan.md) 与 [b7/report.md](globe-baseline/b7/report.md) §11**。
> 目标：**完全复刻参考项目的 3D 地球形式**（逐层对齐 + 同参对拍 + 量化指标），同时让 Web 与手机端性能优于参考/当前实现。
> 验证口径（v10）：分层检查契约（§8.6–8.8）；整帧对拍只作里程碑冒烟，不承担定位职责。
> 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（Three.js 0.188 / WebGL2 / EffectComposer）。
> 范围：`focustrail_flutter/lib/features/explore/globe/**`、`assets/globe/**`、`hook/build.dart`、`pubspec.yaml`、平台工程配置。
> 说明：Android/iOS 无真机，移动端结论标注“未验证”；B0/B0.5 报告见 `docs/globe-baseline/`。

## 0. 已确认约束

| 项 | 约束 |
|---|---|
| 平台 | Android / iOS 为主，Web 作为开发预览端（Chrome 为主）；Windows 仅本地辅助 |
| 视觉 | 完全复刻参考 3D 地球形式；同相机/太阳/时间/视口/DPR 对拍 + 逐层 A/B + 分层量化指标（§8.6） |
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
2. **暗角**：参考在 tone map 前执行 `vig = clamp(1 - dot(uv*1.06, uv*1.06)*0.18, 0, 1); rgb *= mix(0.66, 1.0, vig)`（`shaders.ts:1900-1926`）。B4 用 `PostEffect(beforeTonemap)` 精确复刻；B6 因全屏 pass 成本（profile 1.49 ms）改为引擎内置 `ResolvePass`（intensity 0.04，角落 0.96 vs 参考 0.958），差异 <0.5%。
3. **Bloom**：参考 `UnrealBloomPass`（半分辨率基座、5 级 mip、半径 0.58；cinematic day 0.96/0.08、fusion 0.90/0.17、night 0.88/0.18；dreamy 0.92/0.12、0.84/0.22、0.82/0.24）。`scene3d` bloom 是 13-tap + 3x3 tent + soft-knee，基座最大边 256px；B4 需对比光晕宽度/亮度，必要时自定义后处理链或 patch。
4. **DPR 上限 2**：参考 `min(devicePixelRatio, 2)`（软件 GL 为 1）；3× 手机像素量降 2.25×。
5. **冷启动 P0**：B0.5 首次 `loadMs` 可达 118.9s/首帧黑屏；B1 必须 `warmUp`/预加载/加载态/错误态，目标热启动首帧 ≤1s、冷启动 ≤2s、无黑屏。
6. **包体提前治理**：B0.5 地球资源约 10.5MB 未压缩（shaderbundle 3.51MB + fstex 6.95MB）+ main.dart.js 2.53MB；KTX2/压缩/按需加载从 B1 起每批记录。
7. **能力探针前置（B0.6）**：B0.5 未验证 4200 星 GPU 点精灵/实例化、720 尘粒、3 条引导线、NE 国界 GPU 线、自定义 `PostEffect`、KTX2；B1 前先做 0.5–1 天最小探针。
8. **对拍升级（v9）**：验收改为四层契约——L0 静态契约、L1 数值黄金、L2 单层光栅标量、L3 里程碑全帧；整帧 SSIM/ΔE2000/直方图只在 ROI 掩码下作冒烟，不作验收依据（§8.6–8.8）。结果落 `docs/globe-baseline/parity/`。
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
| 视觉复刻 | 分层验收（§8.6）：L0 契约 + L1 数值黄金 + L2 单层光栅标量；整帧 SSIM/ΔE/直方图仅作冒烟 | 同左（真机后补） | 每层标量 + `docs/globe-baseline/parity/` |

> **指标口径（v9）**：每层 1–3 个可观测标量（如环带亮度 26.1 vs 27.7、暗角中心 0.9995、Bloom 光晕半宽 px），各带参考值与容差；整帧指标必须用 ROI 掩码屏蔽参考 HUD/Pin/标签/道路并冻结动画相位，只回答“有没有明显回归”。现状：`tools/globe_compare_metrics.mjs` 只有地球盘均值/相关/明暗占比，SSIM、ΔE2000、直方图未实现，B7 前不写成验收承诺。

**安全回退**（非默认路径）：无 WebGL2/软件渲染/Flutter GPU 不可用；极端低端设备实测无法维持 30fps；回退必须保持“能看、能交互”，不能比当前更慢。

## 3. 执行计划

> 原则：每批独立可回滚；先加开关/基线，再改行为；每批按 §8.7 选择检查层级（L0/L1 秒级必跑，L2 仅光栅变更，L3 仅里程碑），并记录耗时。

### 已完成

- **B0**：基线/对拍工具、参考 12 帧、Flutter POC 12 帧、Chrome 帧时间/内存/首帧、每层 CPU paint 耗时；报告 `docs/globe-baseline/b0/report.md`。
- **B0.5（GO 路线 C）**：`flutter_scene 0.25.1` 在 Chrome/CanvasKit 跑通；6 张 `.fmat` + 6 条极光帘幕 + Bloom/ACES/暗角；`sunrise`/`sunset`/`noon`/`polarNight`/`auroraCloseup` 对拍帧、2K/4K 性能、`presentation=dom`、真实 MapLibre + SceneView + 覆盖层/Pin 合成验证；报告 `docs/globe-baseline/b0.5/report.md`。
- **B5**：`flutter_scene` 路径接通拖动/双指/惯性（`GlobeGestureTracker`）+ 大洲大洋标签（`GlobeLabelLayer`）+ 首帧前骨架与 `globePresented` 门控 + `globeShouldTick` 生命周期门控；Chrome 1440×900 走查 3D→2D 交接、回球、拖动到 lat 52.9、Pin 命中；报告 `docs/globe-baseline/b5/report.md`。

### 批次（V0 已完成；其余待执行）

#### V0 — 验证契约与测量工具（已完成，见 `docs/globe-baseline/v0/report.md`）

> 动机：B3 的 4 个缺陷里 3 个与 GPU 无关（材质参数名不匹配 ×2、实例缓冲全零），只靠读源码才发现；B2/B3 每轮 5–7 分钟里约 4 分钟花在 release 构建与新进程首帧。先把“不需要出图的检查”变成秒级测试，再减少必须出图的次数。

- **L0 静态契约**：`test/features/explore/globe_parity_contract_test.dart` 解析 `.fmat` 的 `name`/`params`/`render_order`/`blending`/`instance_attributes`，与 `globe_scene_engine.dart` 的设置点双向校验（设置但未声明、声明但从未设置）；B3 的两次 `Unknown material parameter` 应变成测试失败，而不是整场景加载失败。
- **L1 数值黄金**：把参考里能在 CPU 复算的量固化为黄金向量（屏幕半径、投影点尺寸下限、星点尺寸分布、环带亮度公式、暗角 `vig` 分桶），Dart 复算并与期望值比对；覆盖亚像素尺寸、单位化、分布类问题。
- **L2 单层光栅探针**：先验证 `flutter_scene` 能否在 Dart 测试内离屏渲染（`Scene` → 纹理 → 读回像素）；能则单层检查变纯 `flutter test`，不能则保留浏览器单层小视口（512×512、单层、同会话多状态）。
- **冷启动分段计时**：POC 打点 HTML → CanvasKit wasm → `main` → 资源就绪 → 首个 `onTick`，定位 105s 落在哪一段；结论供 B6 使用，不把 105s 税留到验收前。
- **指标工具补 ROI**：`tools/globe_compare_metrics.mjs` 增加矩形/圆形 ROI、逐层掩码和标量输出；整帧相关降级为冒烟。
- **成本基线**：记录 L0/L1 单次耗时、L2 单帧耗时、release 构建耗时，作为“这次要不要跑 L2/L3”的判断依据。

**V0 结果**：L0 契约（`.fmat` 解析 + 角色参数 + 源码参数名）与 L1 数值黄金（地球盘半径/星点像素不变式/暗角公式）共 9 个测试约 1 s；引擎改为按 `hasParameter` 设参，缺参只告警一次；L2 探针确认 `flutter test` 无 Impeller，走浏览器单层替代；`globe_compare_metrics` 支持 `--roi`；新增 `tools/measure-globe-coldstart.mjs`。**关键发现**：引擎资源/场景构建 <1 s，全场景首帧 91.6–104.2 s；profile 复用无效；只开地球首帧 12.4 s——瓶颈在首帧管线/着色器编译且随材质数量增长，B6 先查编译与预热，不先动资源格式。详见 `docs/globe-baseline/v0/report.md`。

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

#### B3 — 行星带/尘粒/星场/流星/国界（已完成，见 `docs/globe-baseline/b3/report.md`）

- 行星带：环网格/材质（240×2），远/近半深度、地球本影、Cassini 缝、ribbon。
- 尘粒：GPU 粒子/实例化（720 颗）+ 3 条 hairline 引导线；地球阴影/闪烁。
- 星场：4200 星 GPU 点精灵/实例化 + 44% 银道聚集 + 65 hero 星 + Airy 星芒 + 闪烁/自转。
- 流星：4 条偶发流星（参考 `createMeteorSystem(4)`）。
- 国界/海岸：NE 50m 线几何（GPU 线/网格）；保持台湾/港澳合规处理。
- 标签/Pin：继续 Flutter 覆盖层。
- 可选 B3.5：如产品要求 3D 表面瓦片细节，再评估 NE2 瓦片/道路/参考标注。

**验收**：环/尘/星/流星/国界与参考观感一致；无 CPU 逐帧投影瓶颈；标签/Pin 位置正确。

**B3 结果**：行星带/引导线/星场/流星/国界按参考逐项移植，`orbitGroup` 朝向、环带 shader、星场分布与闪烁、流星预设与 shader、NE 50m 国界参数均与参考对齐；新增 dev-only `window.__globePoc.apply()` 状态切换与单会话批量截图，12 帧 + 两组逐层 A/B 落 `docs/globe-baseline/b3/`。像素确认：环带亮度 26.1 vs 参考 27.7、国界线亮度 96.9 vs 87.5（原 118.9）、星场像素 446 → 1 608。**收口**：尘粒改为星场同款 `InstancedMesh` + `instance_attributes` + 顶点广告牌，`dustQa` 开关差异 1113 px；环补 `render_order: 4`；流星补 `meteorQa` 位姿与帧，开关差异 115 px。**遗留**：国界仍亮约 11%，留 B4/B6 微调。

#### B4 — 后处理：Bloom/ACES/暗角/色彩管理（已完成，见 `docs/globe-baseline/b4/report.md`）

- 确认 ACES + exposure 1.06 与参考 `OutputPass` 一致；`PostEffect(beforeTonemap)` 暗角逐字对齐。
- Bloom：按 mood 对齐阈值/强度/半径；对比 `scene3d` bloom 与 `UnrealBloomPass` 的光晕宽度/亮度/5 级 mip；必要时自定义后处理链或 patch `scene3d`。
- 校准线性 HDR → ACES → sRGB；对拍深空黑位、城市灯、极光、晨昏线。

**验收**：暗角按 `vig` 分桶标量对齐（已完成）；Bloom 用 L2 单层帧测光晕半宽/亮度并与参考同位置比较；ACES 用 L1/L2 取色深空黑位、城市灯、晨昏线；L0 契约通过；全帧 12 帧只在收口跑一次。

**B4 结果**：暗角改为参考公式的 `PostEffect(beforeTonemap)`，A/B 实测中心 0.9995、角落 0.958，与参考 `mix(0.66,1,vig)` 同形同量级；ACES + exposure 1.06 与参考 `OutputPass` 口径一致。新增可复算标量与参考侧无侵入 A/B（`tools/bloom_halo_model.py`、`bloom_halo_measure.py`、`capture-globe-reference-bloom.mjs`、`globe_color_parity.py`）：**Bloom** 参数与峰值对齐（峰值 0.10 vs 0.11），但 scene3d 软膝 `knee=0.45` vs 参考硬阈 `smoothWidth=0.01` 导致白昼 bloom 能量 2.56e-3 vs ≤1.0e-4（约 25×，盘内平均 +1.1/255 的薄雾）、夜晚 3.0e-5 vs 3.72e-3（无城市灯光晕）；`threshold` 与 `knee` 绑定，调参无法同时满足两侧，转 B6 patch/自建链。**深空黑位**：`space.fmat` 去掉 `exposure/0.6` 双曝后，深空中位亮度 0.0076 → 0.0008，与参考一致；default 盘/晨昏带 ΔE 3.4/1.8，polarNight 0.9/3.3。**国界** 0.30/0.14 → 0.271/0.126，对比度降 3.7%。12 帧与 B3 相关 0.9924–0.9998、10 秒序列相邻帧最大平均 Δ亮度 0.00993；桌面帧时间 avg 28.9–32.6 ms / p95 66.7 ms（B2 为 17.36 ms），留 B6。**未完成**：Bloom 算法级对齐、夜间城市灯相位冻结复核、桌面帧时间回归、移动端真机。

#### B5 — 集成：交接/手势/Pin/生命周期（3–5 天）

- `SceneView` 放进 `ExploreMapShell`；与 2D `TrailMap`/MapLibre PlatformView 叠放、透明度、交接（`GlobeDissolveState`/`GlobeTransitionModel`）。
- 手势：拖动/双指缩放/滚轮/惯性/自动旋转；选中路线暂停自转；重置视角；与 `GlobeController` 位姿同步。
- Pin 卡/标签/搜索/筛选等 Flutter 覆盖层与 3D 场景的坐标/命中/层级。
- 生命周期：后台/不可见停帧；`warmUp`；资源 dispose；错误回退到 fragment/2D。
- 2D 交接：opacity 用材质/场景参数，避免每层 `saveLayer`；验证 `ScenePresentation.domCanvas` 与默认呈现。

**B5 结果**：scene 路径此前只有 pointer down/up + 滚轮，没有拖动/双指——抽出 `GlobeGestureTracker`（`globe_gesture.dart`）两引擎共用，`GlobeSceneEngineView` 新增 `interactive`/`showLabels`/`labels`/`onFirstFrame`；补 `GlobeLabelLayer`（大洲大洋文字）与 `GlobeSkeleton`（首帧前骨架），壳层用 `globePresented` 门控 Pin/复位按钮（修掉「黑屏 + 浮空卡片」）；`globeShouldTick` 统一 ticker 门控（后台/不可见/未就绪/淡出 → 0 fps，交接淡出期间继续渲染）。Chrome 1440×900（scene + `A7_PROBE`）实测：3D→2D 在 zoom 2.54 完成、`fade` 1→0、过渡三帧中心亮度 154.95→155.23 单调无黑帧；回球 zoom 1.51；拖动 lat 26→52.9；Pin 命中打开路线卡；`analyze` 0 issue、`--changed` 门禁 295 用例通过。**未完成**：`EXPLORE_GLOBE_PRESENTATION=dom` 只接开关未走查（转 B6）；交接透明度仍是单层 `Opacity`（稳态无 saveLayer，场景目标不透明无法做材质 alpha）；`maplibre_gl_web` 忽略 `gestureRecognizers`，2D 挂载后 web 滚轮被地图吞（A7 已记录的预览限制），第二段高纬交接未在 web 触发；移动端未验证。详见 `docs/globe-baseline/b5/report.md`。

**验收**：交接无闪/无黑；手势跟手；Pin 命中正确；后台 0 fps；Chrome 跑通；Android/iOS 未验证。交接/手势用 `run -d chrome` 热重载走查，不每次改 UI 都做 release 构建；覆盖层与场景参数由 L0 契约守护。

#### B6 — 性能调优（Web + 移动端，2–4 天）

- 用 `FLUTTER_SCENE_PROFILE`/Impeller timeline 定位 pass/绘制/绑定成本；优化 draw call、材质实例、纹理采样、粒子数量。
- 纹理：KTX2/ASTC/ETC2 + mipmap + 各向异性；按设备选 4K/2K/1K；Web 首屏按需加载；记录 gzip/br 体积。
- 渲染图：关闭不需要的 pass（AO/SSR/DOF/God rays 等默认关）；只保留 Bloom/ACES/暗角；DPR 上限 2。
- Web：Chrome release 冷/热启动、CanvasKit vs Skwasm、`domCanvas` vs 默认、p99 尖峰、内存。
- 移动端：真机或云真机（Firebase Test Lab / BrowserStack）跑 profile；60fps/120Hz、发热、内存、首帧；无真机则标注“未验证”。

**验收**：Web 与目标移动设备 60fps；p95 帧时间在预算内；内存/首帧/发热/包体达标；无可见降级；冷启动按 V0 分段结论落到具体瓶颈并记录优化前后。

**B6 结果**：尘粒开普勒差速移到 `dust.fmat` 顶点阶段（CPU 每帧 720 次
`setInstanceAttributes`/`Vector3` 分配清零），桌面 rAF 从 B4 的 avg 28.9 ms /
p95 66.7 ms 降到 **avg 17.39 ms / p95 17.2 ms / p99 33.4 ms**，移动视口
**16.74 / 16.9 / 17.1 ms**；`FLUTTER_SCENE_PROFILE` 确认剩余成本为
`ScenePass` 2.89 ms、`BloomPass` 1.29 ms、`PostEffectPass` 1.49 ms。改 Bloom 为
参考同链长 5 级 mip、关 firefly 加权；暗角从自定义 `beforeTonemap` PostEffect
改为 scene3d 内置 `ResolvePass`（intensity 0.04，角落 0.96 vs 参考 0.958），
省掉整个全屏 pass。Web 自动分档封顶 medium、中低档辅助贴图 1K；`domCanvas`
桌面 avg 17.09/p95 16.9 略优于默认，Skwasm 桌面 avg 21.35/p95 49.9 更差。
**未达标**：新浏览器进程首帧仍约 95 s（资源/场景 <1 s，全在首次管线编译；
同进程再加载 1.1–1.8 s）；Bloom 软膝仍使白昼能量约参考 20×、夜晚城市灯光晕
约 1/186；桌面 p99 33.4 ms 擦线、JS 堆 95–112 MB 高于 80 MB 预算；4K/2K
fstex 同时打包，移动端打包资产超 10 MB（Web 首屏实际传输 3.98 MB 达标）；
Android/iOS 未验证。详见
`docs/globe-baseline/b6/report.md`。

#### B7 — 验收、文档与回滚（2–3 天）

- 里程碑全量对拍（默认/朝阳/日落/正午/极夜/极光/交接）+ 逐层 A/B + 10 秒序列只跑一次；整帧指标带 ROI 掩码，定位问题回落到 L0–L2；Chrome 走查；Android/iOS 真机/云真机后补。
- 更新 `lib/features/explore/globe/README.md`、`docs/explore-globe-style-spec.md`、`docs/globe-assets.md`、`docs/architecture.md`（如边界变化）、`docs/README.md`。
- 记录性能前后对比、未达标项、回滚方式；feature flag 保留路线 A 一个版本。
- 提交前 `node tool/run_gates.mjs --skip-builds`；CI 全量兜底。

**验收**：门禁通过；性能/视觉预算达标；文档同步；可一键回退。

> **执行状态（2026-12-31，与第一性原理性能计划 Phase 4 合并）**：里程碑全量对拍（6 预设 × 桌面/移动 12 帧 + 逐层 A/B + 10 秒序列 desktop/mobile）已复跑一次，数据 `docs/globe-baseline/b7/final-parity/`；整帧指标为全圆盘原始值（未做 ROI 掩码，SSIM/ΔE2000 未实现，只作冒烟）；文档（globe/explore README、style-spec §8、globe-assets、docs/README、tools/README）已同步；性能门禁 `tools/globe-perf-gate.mjs` + `.github/workflows/globe-perf.yml`；Android/iOS 真机仍未验证；路线 A 回退保留（`EXPLORE_CINEMATIC_V1=false`）。详细数据见 [b7/report.md](globe-baseline/b7/report.md) §11。

### 路线 A（回退，仅 NO-GO 时启用）

现有 `FragmentProgram` 深度优化：B1A 晨昏线对齐；B2A 极光重做（逐命中线性加色/去平均/便宜 glow）；B3A 渲染图/填充率/缓存；B4A 低分辨率 Bloom；B5A UI 线程/生命周期；B6A 验收/文档。路线 C 已 GO，不投入路线 A，除非 B0.6/B1 发现阻断问题。

## 4. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| `flutter_scene`/`scene3d` pre-1.0 API 变化 | 升级/维护成本 | 锁定 0.25.1；适配层隔离；保留路线 A |
| Flutter GPU 开启/平台配置 | Android/iOS 构建/运行失败 | manifest/Info.plist 已配置；CI/真机验证；Web 无需 |
| `.fmat` 能力不足（实例化/点精灵/线） | 无法 1:1 移植 | B0.6 逐项探针；必要时拆材质/预烘/实例化 quad/程序星点 |
| 冷启动 shader 编译 118.9s / 首帧黑屏 | Web 首屏不可用 | B1 `warmUp`/预加载/加载态/错误态；V0 分段计时定位原因 |
| 曝光/色调映射口径错误 | 整体亮度/高光/饱和度差 1.77× | B1 起 `ToneMappingMode.aces` + `exposure: 1.06`；重新对拍 |
| Bloom 算法差异（scene3d 256px 基座 vs UnrealBloomPass 半分辨率 5 级） | 光晕宽度/亮度不一致 | B4 对比 kernel/spread；按 mood 调参；必要时自定义后处理链或 patch |
| 与 MapLibre PlatformView 合成 | 交接闪/黑/层级错 | B0.5 已验证最小叠放；B5 完整交接/手势/Pin |
| WebGL2/双 context/内存 | Web 预览卡顿/崩溃 | Chrome 先验证；CanvasKit/Skwasm 各跑；按需加载/KTX2 |
| 移动端真机缺口 | 性能/视觉结论偏差 | B6/B7 用真机或云真机；没有则明确标注未验证 |
| 预烘/KTX2 资产与许可 | 包体/合规 | 登记 `ATTRIBUTION.md`；控制包体；优先复用现有纹理 |
| 3D 瓦片/道路/参考标注范围争议 | 需求蔓延/网络依赖 | 不纳入 3D 视觉对拍；产品 2D MapLibre 承载；如需要单开 B3.5 |
| 性能优化改变视觉 | 用户不接受 | 每批对拍 + 容差；feature flag 可回退；不默认降级 |
| 测试盲区 | golden 不覆盖 GPU | L0/L1 纯 Dart 覆盖结构/数值；L2 单层帧覆盖光栅语义；golden 仍只管壳层/状态机 |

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
| `focustrail_flutter/lib/features/explore/globe/globe_gesture.dart` | B5 | 单指/双指手势 → 相机换算（两引擎共用） |
| `focustrail_flutter/lib/features/explore/globe/globe_labels.dart`、`globe_skeleton.dart` | B5 | 大洲/大洋标签覆盖层、加载骨架（两引擎共用） |
| `focustrail_flutter/shaders/*.frag`、`lib/features/explore/globe/*_layer.dart` | 路线 A | 回退路径（保留，不主动优化） |
| `focustrail_flutter/test/features/explore/globe_*`、`test/golden/` | B1–B7 | 单测/golden/基准 |
| `tools/capture-globe-batch.mjs`、`tools/globe_compare_metrics.mjs`、`tools/benchmark-globe-scene.mjs` | B1–B7 | 单会话批量对拍、逐层 A/B、分层标量、性能基准 |
| `docs/contracts/globe-parity.md`、`focustrail_flutter/test/features/explore/globe_parity_contract_test.dart` | V0 | 每层图元/uniform/顺序契约与双向参数校验（L0） |
| `focustrail_flutter/test/features/explore/globe_parity_vectors_test.dart`、`tools/globe_parity_vectors.mjs` | V0 | 数值黄金向量（按参考口径复算，L1） |
| POC `[globe-timing]` 分段、`tools/measure-globe-coldstart.mjs` | V0/B6 | 冷启动分段计时（HTML → wasm → main → 资源 → 首帧） |
| `docs/globe-baseline/b0.6/`、`docs/globe-baseline/parity/` | B0.6/B1–B7 | 能力探针、复刻评分卡、对拍帧 |
| `docs/globe-baseline/`、`docs/globe-assets.md`、`docs/explore-globe-style-spec.md` | B0/B7 | 基线/资产/视觉规范 |

## 6. 验收清单（最终）

- [x] B0 基线/对拍工具完成；参考项目同参帧可复现。
- [x] B0.5 spike 有明确 GO/NO-GO 结论与报告；GO 路线 C 在 Chrome 跑通；Android/iOS 未验证。
- [ ] B0.6 能力探针完成：星场/尘粒/引导线/国界/自定义后处理/KTX2/warmUp 有结论与替代方案；冷启动/包体基线落盘（复核后并入 B3/B4/B6；冷启动/包体基线已见 B2 报告）。
- [x] B1 场景骨架/地球/晨昏线/色彩管线落地：`flutter_scene` 接入、参考 earth shader、ACES 1.06、DPR 上限 2、12 帧对拍、`--fast` 通过；见 `docs/globe-baseline/b1/report.md`。
- [x] B2 极光/云/大气落地：参考 shader 逐项移植、双壳大气、云夜间采样修正、12 帧对拍 + 逐层 A/B + 10 秒序列、性能优于 B0；见 `docs/globe-baseline/b2/report.md`。
- [x] B3 行星带/尘粒/星场/流星/国界：环/引导线/星场/流星/国界已落地并有像素确认；尘粒 1113 px、流星 QA 115 px、环 `render_order: 4`；国界亮度留 B4/B6（见 `docs/globe-baseline/b3/report.md` §5）。
- [ ] B1 冷启动达标：热启动首帧 ≤1s、冷启动 ≤2s、无黑屏（B6 同进程热启动 1.1–1.8s；新进程首帧仍约 95s，管线编译未解）。
- [x] 冷启动分段计时（HTML → wasm → main → 资源 → 首帧）有结论：资源/场景 <1 s，首帧 91.6–104.2 s 在管线编译；只开地球 12.4 s（V0）。
- [x] V0 验证契约落地：L0/L1 测试、L2 探针结论、冷启动分段、ROI 指标工具；报告 `docs/globe-baseline/v0/report.md`。
- [x] B6 性能批次：尘粒 GPU 轨道、Bloom 5 级 mip、内置暗角、Web 分档/1K 辅助贴图、CanvasKit/domCanvas/Skwasm 与逐图层基准；报告 `docs/globe-baseline/b6/report.md`。**残余**：冷启动管线编译、Bloom 软膝、p99/堆/包体。
- [x] L0 契约与 L1 数值黄金在 `flutter test` 内通过；material 参数双向校验无遗漏（V0，9/9，约 1 s）。
- [ ] L2 单层光栅标量逐层对齐：暗角分桶（B4 ✓：中心 0.9995/角落 0.958）、Bloom 半宽与尾衰减（B4 已量：冲激 r50 40.2 vs 28.2 px、白昼能量 25×、夜晚 1/124，待 B6 算法对齐）、点尺寸下限、国界线宽（B4 对比度降 3.7%，仍有覆盖差）。
- [ ] 整帧 12 帧 + 10 秒序列只在里程碑跑一次并带 ROI 掩码；整帧 SSIM/ΔE 只作冒烟，不作逐层验收（B7）。**已跑一次（2026-12-31，`b7/final-parity/`），未做 ROI 掩码与 SSIM/ΔE2000**。
- [x] 极光形态/颜色/重叠亮度/细丝一致性接近参考；10 秒无跳变（B2；全圆盘原始指标与残余差异见报告）。
- [ ] 云/大气/行星带/尘粒/星场/流星/国界/标签全部纳入；默认视角/极光特写/交接无视觉回归（云/大气/极光/环/星场/国界/尘粒/流星已完成；标签已进 scene 路径，交接在 Chrome 1440×900 走查无黑帧；**B7/Phase 4 已复跑 12 帧 + 逐层 A/B + 10 秒序列，无缺层/无新闪烁**）。
- [ ] Bloom/暗角/ACES 同参对拍达标；Bloom 不糊成雾（暗角与 ACES 已达标；Bloom 参数/峰值对齐，但 scene3d 软膝使白昼泛薄雾、夜晚无城市灯光晕，需 B6 patch knee 或自建链）。
- [ ] Web：首屏新增 ≤4MB（gzip/br 后）、总首屏 ≤8MB；桌面/移动视口 p95 ≤16.7ms；无黑屏。B6 实测 medium 首屏新增 **3.98MB**、总首屏 **≈6.85MB**（达标）；桌面 p95 17.2ms（擦线）、移动视口 16.9ms（达标）、p99 33.4ms。
- [ ] 移动端：真机/云真机 60fps，p95 帧时间在预算内；UI 线程 ≤2ms；后台/静置 0 fps；无真机则标注“未验证”。
- [ ] 极光/云/Bloom 工作量相对 B0 降 ≥10×（目标 100×），记录实测数据。
- [ ] 内存/首帧/热稳定性达标；不默认降级；极端设备安全回退可用。
- [ ] 相关单测/golden/`--skip-builds` 通过；文档同步；可回滚。

## 7. 当前状态与命令

### 7.1 当前状态

- B0/B0.5 已完成，GO 路线 C；**B1/B2 已完成（有已知缺口）**；**B3 已完成**：尘粒 1113 px、流星 QA 115 px、环 `render_order: 4`；**V0 验证契约已完成**（报告 `docs/globe-baseline/v0/report.md`）；**B4 已完成**（暗角/ACES/深空黑位达标，Bloom 算法差异量化，国界下调）。
- **B5 已完成**（报告 `docs/globe-baseline/b5/report.md`）：scene 路径拖动/双指/惯性、标签层、首帧前骨架与 `globePresented` 门控、`globeShouldTick` 生命周期门控；Chrome 交接走查通过。缺口：单层 `Opacity` 交接（稳态无 saveLayer）、web 滚轮被 MapLibre 平台视图吞（A7 已知）、移动端未验证。
- **B6 已完成**（报告 `docs/globe-baseline/b6/report.md`）：尘粒 GPU 轨道、Bloom 5 级 mip、内置暗角、Web 分档封顶 medium、辅助贴图 1K、CanvasKit/domCanvas/Skwasm 与逐图层基准；桌面 avg 17.39/p95 17.2、移动视口 16.74/16.9。缺口：新进程首帧约 95 s 管线编译、Bloom 软膝/夜间城市灯、p99 33.4 擦线、JS 堆 95–112 MB、4K+2K 同时打包、移动端未验证。
- 未达标项：冷启动首帧约 95 s（新 Chrome 进程；同进程 1.1–1.8 s）、Bloom 白昼能量约参考 20×、夜晚无城市灯光晕、桌面 p99 33.4 ms、JS 堆高于 80 MB、移动端打包资产超 10 MB；夜间城市灯偏暗偏冷（相位未冻结，ΔE 15.2，4K 档无改善）；国界对比度仅降 3.7%。
- **B7 已与第一性原理性能计划 Phase 4 合并执行（2026-12-31）**：里程碑 12 帧 + 逐层 A/B + 10 秒序列、文档同步、性能门禁（`tools/globe-perf-gate.mjs`、`npm run perf:globe`、`.github/workflows/globe-perf.yml`）已落地；性能进展与残余（冷启动首帧 5.8 s、POC 全视口 p95 ≤17 ms、**壳层 DPR1 33 ms p95 / 自适应质量误降级并退 2D**）见 [第一性原理计划 §12.9](explore-globe-performance-first-principles-plan.md) 与 [b7/report.md](globe-baseline/b7/report.md) §11。
- 下一步：修壳层 UI 线程/覆盖层成本与自适应质量误降级（建议下一批）；Bloom 软膝 / 夜间城市灯光晕、JS 堆与 4K 按需加载按需单开。
- 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`；`node_modules` 已安装，Vite 端口 3100。
- 本机：Windows，Flutter 3.47.9，Chrome/Edge；无 Android/iOS 真机。
- 当前工作树改动：B0/B0.5/B1/B2/B3 产物、V0 契约/测试/冷启动工具与报告、计划文档、`flutter_scene` 接入与 B1–B3 代码；待提交。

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

# V0 测量：冷启动分段（全新 profile；--profile 复用目录=热启动）
node tools/measure-globe-coldstart.mjs --url http://127.0.0.1:8899/ --runs 1 \
  --json-out docs/globe-baseline/v0/coldstart.json

# V0 测量：只开目标层的像素探针（首帧约 12 s 起）
node tools/measure-globe-coldstart.mjs \
  --url "http://127.0.0.1:8899/?clouds=0&aurora=0&rings=0&stars=0&meteors=0&borders=0&dust=0&space=0"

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

## 8. 执行效率与验证分层（2026-12-29 复盘；2026-12-30 v9 改为分层检查契约，B3–B7 全程执行）

### 8.1 B2 耗时复盘

B2 实际约 3 小时 20 分，其中：Web release 构建约 8 分钟、对拍/诊断/序列截图约 15 分钟、`run_gates --fast` 223 秒、性能基准与 12 组指标约 6 分钟；**约 45 分钟花在排查“新 Chrome 配置首个页面长时间黑屏”**，另约 10 分钟因黑帧重拍。黑帧根因是 B0.5/B1 已记录的冷启动问题，不是 B2 shader 内容问题；`capture-globe-spike.mjs` 已加预热页与空白帧重载重试。

### 8.2 结论：合并会话 + 减少等待 + 日常关键预设 + 里程碑全量是对的，但还不是完整最优解

- 仅把多个预设/诊断/序列放进同一个 Chrome 启动，仍会在每个状态 `goto` 重新加载页面，省不掉每状态约 10–15 秒的 Flutter 启动 + 字体/纹理/着色器编译。
- 真正的大头是**避免页面重载**：让 dev-only POC 支持状态切换（相机/太阳/时间/图层）而不 reload，截图脚本等待“首帧实际呈现 + 画面稳定”而不是固定 `--wait 6000/8000`。
- 比“少重载”更前一步的是**不出页面**：状态/结构/数值（L0/L1）在 Dart 测试内判定，页面只用于光栅语义（L2）与里程碑（L3）。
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
| 改单层视觉/shader | L0 + L1（秒级）；`flutter run -d chrome` 热重载；桌面关键预设（`default` + `auroraCloseup`，必要时 `polarNight`）；受影响测试 | 不跑全量 12 帧、10 秒序列、性能基准 |
| 改混合/深度/后处理/点尺寸 | 上述 + L2 单层小视口（512×512）与参考同位置标量 | 全帧 12 帧（除里程碑收口） |
| 改逻辑/数据层 | 受影响单测 + `node tool/run_gates.mjs --smoke`；可用 `--changed --changed-from <ref>` / `gate_loop --plan` 预览选测 | 全量 `--skip-builds` 留里程碑 |
| 里程碑/提交前 | L0–L2 + 全量 12 帧（6 预设 × 2 视口）+ 逐层 A/B + 10 秒序列 + 性能基准 + `node tool/run_gates.mjs --skip-builds` | `flutter build web --release` 只在此节点跑 |
| CI | `flutter-ci.yml`：analyze/test/golden/覆盖率 ratchet | 不在标准 CI 承诺硬件 GPU 对拍/帧时间；需要自托管 GPU runner 或真机 |

- 每批报告固定记录：构建耗时、截图耗时、门禁耗时、首帧/资源就绪、帧时间、包体，作为下一批判断是否继续优化工具链的依据。
- 不并发跑两个 `flutter test`/`flutter build`，也不并发跑两个 Chrome GPU 对拍（帧时间基准会被污染）。

### 8.5 B3–B7 逐批减少等待的做法

总原则：**L0/L1 每次改动秒级跑；L2 只在光栅语义变化时跑；每批只在“里程碑/正式验收”节点跑一次全量构建 + 全量对拍 + 性能基准。迭代过程用热重载 + 单 Chrome 会话 + POC 状态切换 + 桌面关键预设。** 任何需要等待 8 秒以上固定等待、或每个参数都重载页面的步骤，先在当批开工时消掉；每批报告记录实际耗时，若截图/等待时间超过预算，先修工具链再继续。

| 批次 | 迭代期（不等待） | 里程碑（只跑一次） |
|---|---|---|
| B3 行星带/尘粒/星场/流星/国界 | 用 §8.3 的 POC 状态切换逐层开关（rings/dust/stars/meteors/borders）在同一个 Chrome 会话里对照；桌面只拍 `default`/`auroraCloseup` 关键帧；`run -d chrome` 热重载调参 | 全量 12 帧 + 逐层 A/B + 性能基准 + `--skip-builds`；B0.6 的实例化/粒子/线能力探针并入本批报告 |
| B4 Bloom/ACES/暗角 | 把 mood/bloom/exposure/vignette 参数接入 POC 状态切换，同一会话里连续对比；热重载 `PostEffect`/fmat；不每改一个参数就重拍 12 帧 | 全量 12 帧 + 10 秒序列 + 性能基准；确认暗角 `beforeTonemap` 与 Bloom 光晕宽度/亮度 |
| B5 集成/交接/手势/Pin/生命周期 | `flutter run -d chrome` 热重载走查交接/手势/Pin；只跑受影响 widget/golden 测试（`--changed`）；不每次改 UI 都做 release 构建 | 完整交接/手势/Pin/生命周期走查 + 全量 12 帧 + `--skip-builds` |
| B6 性能调优 | 同一次 release 构建里用 POC 状态切换批量跑 CanvasKit/Skwasm、presentation、DPR、tier 等配置；保留静态服务与 Chrome profile；用首帧信号代替固定等待；只对已稳定的代码测帧时间 | 最终 Web 桌面/移动视口性能 + 包体 + 真机/云真机 profile；Android/iOS 真机结果单独记录 |
| B7 验收/文档/回滚 | 只补受影响状态的帧/指标；文档与链接检查单独跑 | 最终全量对拍 + 逐层 A/B + 10 秒序列 + 性能对比 + `--skip-builds`/CI 全量兜底，只跑一次 |

- 通用底线：不为了“看一眼”启动完整 release 构建；不在日常重复跑全量 12 帧/10 秒序列/性能基准；不重复排查已知冷启动黑帧（工具已预热 + 空白帧重载）；CI 只承接 analyze/test/golden/覆盖率，硬件 GPU 对拍与帧时间留在本机/自托管 GPU 或真机。

### 8.6 分层检查契约：先状态/结构，再数值，最后才是像素（L0–L4，2026-12-30 v9）

像素对拍的成本是「构建 3–4 min + 新进程首帧约 105s + 截图/分析 1–2 min」，一轮 5–7 分钟，且只回答「不一样」，不回答「哪一层、为什么」。把“两张图相等”拆成四层，外加人工评审，按成本从低到高检查：

| 层 | 判什么 | 手段 | 单次成本 | 何时必跑 |
|---|---|---|---|---|
| L0 状态/结构 | 相机/太阳/时间/图层参数；图元类型、实例数、属性布局；blend/depth/`render_order`；uniform 名单 | `.fmat` 解析 + 双向参数校验 + 单测 | 毫秒 | 每次改材质/引擎/场景图 |
| L1 数值 | 屏幕半径、投影点尺寸下限、星点尺寸分布、环带亮度公式、暗角 `vig` 分桶 | Dart 复算 vs 黄金向量 | 秒 | 每次改公式/分布/尺寸 |
| L2 光栅 | 点尺寸钳制、混合、深度写、Bloom 光晕半宽、tone map/sRGB | 单层 512×512 离屏帧，或浏览器单层小视口（只开目标层） | 构建后约 12 s 首帧（地球档；全开约 100 s） | 只改光栅语义时 |
| L3 全帧 | 合成、覆盖层、序列稳定性 | 12 帧 + 10 秒序列 | 构建 + 冷启动 + 截图 | 里程碑一次 |
| L4 人工 | 观感是否可接受 | 人工评审 | 分钟 | L0–L3 通过后 |

按 V0/B3 实测推算：一次 L0/L1 反馈 <5 s；一次 L2 只开目标层约 12–30 s（复用构建），含 release 构建约 4–5 min；一次 L3 约 6–8 min。同一缺陷在 L0 抓到比在 L3 抓到便宜约两个数量级。L0/L1 是纯 Dart，可进 CI；L2/L3 需要硬件 GPU，只在本机/自托管 runner。

规则：

1. 每层先写“可观测标量 + 参考值 + 容差”，再实现；没有标量的层不算可验收（B3/B4 的环带亮度、暗角分桶就是模板）。
2. B3 的 4 个缺陷与层级对应：材质参数名不匹配 → L0；实例缓冲全零 → L0/L1；亚像素四边形被丢弃 → L1（投影尺寸）+ L2（光栅确认）；移动视口 reload → 工具层，不是渲染问题。
3. 只有 L2 能证明“像素真的出现”，所以逐层开关 A/B 保留，但只在光栅变更和收口时跑。
4. L3 不承担定位职责：整帧指标必须带 ROI 掩码、冻结动画相位；出现差异先回落到 L0–L2。
5. 整帧 SSIM/ΔE/直方图在当前工具里未实现，且参考帧含 HUD/相位，B7 前不写成验收承诺。

### 8.7 改什么跑什么（决策表）

| 变更 | 必跑 | 不必跑 |
|---|---|---|
| `.fmat` 参数名/声明/顺序 | L0 | release 构建、截图 |
| 几何/实例/分布/尺寸公式 | L0 + L1 | 全帧 12 帧 |
| 混合/深度/`render_order`/点尺寸 | L0 + L2 单层 | 全帧 12 帧（除收口） |
| Bloom/tone map/sRGB/暗角 | L2 单层 + 参考同位置标量 | 全帧 12 帧（除收口） |
| 相机/手势/状态机/覆盖层 | 单测 + `run -d chrome` 热重载走查 | release 构建、像素对拍 |
| 性能/包体 | release 构建 + 基准（独立会话） | 截图对照（截图会污染帧时间） |
| 文档/计划 | `node tools/check_docs_links.mjs` | Flutter/Chrome |

### 8.8 测量卫生

- **构建次数**：迭代用 `flutter run -d chrome` 热重载（改 `.fmat` 可直接热重载）；release 构建只给 L2 正式帧、性能基准和 L3。
- **冷启动税**：V0 实测资源/场景构建 <1 s，首帧 91.6–104.2 s 全在管线编译；profile 复用无效，只开地球 12.4 s。探针只开目标层，把首帧从约 100 s 降到约 12 s；B6 再攻编译本身。
- **截图**：单状态最多 2 张 + 页面帧计数确认，替代“连拍 8 张字节相等”；空白帧检测保留。截图会 stall GPU，不与 p95 帧时间同轮测。
- **相位**：对拍前冻结时间/动画相位，否则相位差会被算成视觉差（B3 整帧相关 0.46–0.87 的一部分来源）。
- **会话隔离**：一次只跑一个 Chrome GPU 会话；两个对拍并行会互相污染帧时间。
