# 探索页写实 3D 地球移植执行计划（星图地球 → Flutter）

> **2026-12-24 边界修订**：2D 侧不再「沿用 GoMap」。全 App 2D 已改为参考项目的
> 亮色 Storybook 样式，交接阈值/溶解/Pin 卡等口径由
> `docs/explore-2d-storybook-handoff-plan.md` 接管。本文中「沿用 GoMap」「不改
> `style_registry` / 样式家族」「不需要改 GoMap 样式」等表述（§0 边界②、§3 表格
> `style_registry` 行、§9 决策 3）**以新计划为准**；3D 地球本体（B0–B6）仍按本文执行。

| 项 | 值 |
|---|---|
| 状态 | **执行中**：B0 / B1a / B2 / B3 已完成（B0 的 C 路线 spike 按决策暂缓），B1b、B4、B5 待执行；代码目前只有 Web POC（`?globePoc=1`），尚未接入探索页（进度与偏差见 §11） |
| 日期 | 2026-12-23 |
| 参考源 | `D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（React 19 + Three.js 0.188，约 8,950 行 TS/GLSL） |
| 目标 | `focustrail_flutter` 探索页（`lib/features/explore/`） |
| 已确认边界 | ① 视觉基准 = 参考项目默认态 `cinematic + fusion`；② 放大后进入 2D 平面，样式为**亮色 Storybook**（2026-12-24 由「沿用 GoMap」变更，见 `docs/explore-2d-storybook-handoff-plan.md`）；③ 不沿用过往绘本插画地球规范与原型，重新来；④ 实现路线 = 路线 A（Flutter 原生分层保真，见 §0 补充核实）；⑤ `refLabels` 用 NE 50m 矢量国界替代，不启用 Esri 商业服务；⑥ 默认自动旋转开启，减少动态效果时关闭；⑦ 不做 5 个相机预设，仅保留默认全球态与「回到全球」 |
| 仓库约束 | Flutter 3.47.9 / Dart 3.13.7；`AGENTS.md` 分层边界与 WebView 3D 栈下线约定；`tool/run_gates.mjs` 门禁 |
| 三端兼容结论 | **Android / iOS / Web 均可兼容，但 Web 需专项适配**（§5.7）；原稿遗漏 Web 端，且原「地球在 MapLibre 之下淡入」的交接方案在三端均不成立，本次已改为「MapLibre 常驻底层 + 地球层在上淡出」 |

---

## 0. 结论先行：最优解是什么

**最优解 = Flutter 原生「分层保真」复刻 + 离线烘焙同源资产 + MapLibre 常驻底层、地球层在上顺序淡出。** 不采用 WebView 内嵌 Three.js，也不在 B0–B5 主线引入原生 3D 引擎；但保留 `flutter_scene` 作为 B0 后的低成本回路 spike（见 §0.1 修订）。

先算清楚为什么：

1. **用户已把 2D 端定为「沿用现有 GoMap」**，这意味着地球只是「缩小时的视觉形态」，不需要把参考项目整套运行时（球面瓦片流送、Esri 覆盖层、3D 路线标记、相机预设面板）搬进 Flutter。WebView 最大的优势——「几乎原样搬过来」——因此被大幅削弱。
2. **AGENTS.md 明文记载**：WebView 真 3D 栈（`focus_terrain_webview*.dart`、`assets/webview/`、桥接协议）已于 2026-12-21 整体下线，地图统一走原生 `TrailMap`。重新引入 WebView 会同时带回双 WebGL context、与 MapLibre 的手势协同、离线缓存、页面栈生命周期、双端 WebView 差异五类回归。
3. **极光与行星带的视觉主体是「分布 + 光谱 + 光学遮挡」，不是可交互的 3D 几何**。参考项目最贵的是运行时 3D 分形噪声（fbm3 4 octave，在地球/云/极光/星云 shader 中被调用十余次）；把这些高成本噪声**离线烘焙成纹理与帘幕序列帧**，Flutter 侧只做采样 + 光照公式 + CustomPainter 投影，能用约 1/10 的工程成本拿到视觉上的高度接近，且中端机帧率可控。
4. **唯一无法逐像素复刻的**是 EffectComposer + UnrealBloomPass 的 HDR 多级卷积、以及 3D 折叠极光帘幕绕球旋转时的真实视差。这两项用预烘焙光晕层 + 帘幕方位序列帧逼近；在默认静态视角下差异极小，旋转中接受轻微差异。

### 三条路线对比（代价算清楚）

| 路线 | 外观一致度 | 工程成本 | 与仓库约束冲突 | 中端机风险 | 结论 |
|---|---|---|---|---|---|
| **A. Flutter 原生分层保真**（推荐主线） | 85–95% 视觉神似；P0 锚定项可逐色对齐 | 中（约 3–5 周，含对拍迭代） | 无 | 可控（纹理分档、禁实时 fbm） | **选它**（按已确认决策） |
| B. WebView 内嵌 Three.js | 最高，接近逐帧一致 | 低（打包 + 资源本地化 + 桥接） | **直接违反** AGENTS.md 2026-12-21 红线 | 高：4K 纹理 + HDR RT + Bloom，双 WebGL context 与 MapLibre 并存 | 仅当「像素级一致是硬红线且愿意推翻红线」时启用 |
| C. `flutter_scene` 原生 3D（原表述为 Filament / 自研 GLES·Metal 插件） | **可接近逐像素一致**（顶点几何 + HDR Bloom + ACES + KTX2 全栈） | 中高（重写着色器与后处理，但**无需双端各写一套引擎**；约 6–10 周） | 无（见 §0.1 修订） | 中：需打开 Flutter GPU、与 MapLibre PlatformView 合成仍需验证 | **B0 后做 2–3 天 spike 复核，不预先排除** |

> **回路开关**：① 若 B0 对拍后认为「P1 近似不可接受，必须逐像素一致」，先启动 C 的 spike（2–3 天），仍不达标再切 B 并显式修订 AGENTS.md 的 WebView 3D 下线约定；② 若 B2 极光视差为硬指标，同样优先复评 C。本计划默认按路线 A 写。

### 0.1 能力核实与近似度（2026-12-23 补充并修订）

**Flutter 官方渲染能力**（`https://docs.flutter.dev/ui/advanced/shaders`）：`ui.FragmentProgram` 不支持顶点着色器，只支持 `sampler2D` 与两参数 `texture(sampler, uv)`，不支持 UBO/SSBO、额外 varying、unsigned int / bool；`ImageFilter.shader` 仅 Impeller 支持；输出为预乘 alpha。因此 3D 折面极光（顶点 billow）、Points 粒子（`gl_PointSize`）、多 pass HDR Bloom 均无法在标准 FragmentProgram 内原生实现。

> **【2026-12-23 审查修订 · Web 端】** 文档上述官方限制中「`ImageFilter.shader` 仅 Impeller 支持」在 Web 端意味着**不可用**（Web 无 Impeller，走 CanvasKit/Skwasm Skia），但本方案的泛光近似用的是标准 `ImageFilter.blur`，不依赖 `ImageFilter.shader`，不受影响。相反，**Web 端自 Flutter 3.10 起已支持 `ui.FragmentProgram`**；本机 3.47.9 SDK 的 `bin/cache/flutter_web_sdk/kernel/amd-canvaskit/dart_sdk.js` 可核实 `CkFragmentProgram.fromBytes` → `MakeRuntimeEffect` → `SkRuntimeEffect|makeShader` / `makeShaderWithChildren`，`CanvasKitRenderer.createFragmentProgram` 从 `ui_web.assetManager.load(assetKey)` 加载编译产物。因此路线 A 的地球片元 shader 在 Web 端有官方实现路径，但 sampler 上限与打包链路须在 B1 Web POC 实测（§5.7）。

**原生 3D 引擎现状核实（修订）**：
- `flutter_scene` **0.25.1**（pub.dev，2026-12 发布，作者为原 Flutter GPU/Impeller 核心成员）：**要求 Flutter 3.47.6 (stable) 或更高，与本项目锁定的 3.47.9 完全兼容**；支持 iOS / Android / Web（Web 内置 WebGL2 后端，CanvasKit 与 Skwasm 均可用且无需 flag；native 端需一次性开启 Flutter GPU，3.47 起 Impeller 已是默认）。自带顶点 + 片元自定义材质 `.fmat`、KTX2 压缩纹理、HDR/ACES 色调映射、bloom 与完整后处理栈、粒子系统、`SceneView` 屏幕截图为 `ui.Image`。**原稿「仍为早期预览、仅 main channel、与 3.47.9 冲突」的判断已过时，予以撤销**。需保留的风险：pre-1.0、minor 版本可能有破坏性变更；与 MapLibre PlatformView 的顺序透明度交接仍待验证；`SceneView` 与现有 `run_gates.mjs` golden 体系的兼容性待评估。
- `flutter_filament`（beta）：需 beta channel + Git LFS clone，iOS release 存在 skybox bug（随库发 debug 版）、KTX2 未支持、双端 Filament 版本不一致、自定义材质需匹配版本 `uberz` 编译。不选。
- `flutter_sceneview` 4.39.0 / `interactive_3d` 2.6.1：以 GLB 模型查看器为中心，PlatformView + 原生渲染器（Android Filament / iOS RealityKit·SceneKit）；与 Three.js 自定义 ShaderMaterial 不是同一套材质与后处理体系。不选。

**关键判断（修订）**：`flutter_scene` 让路线 C 的「3D 几何自由度 + 全栈后处理 + 三端一致」在 3.47.9 上变得可行，且不再需要 Android/iOS 双端各写一套引擎；它的代价转为「重写 46-uniform 地球 shader / 6 条极光帘幕 / 环与尘粒的成本 + 引入 pre-1.0 引擎依赖 + 与 MapLibre 的交接收敛」。因此**不预先排除 C**，但尊重已确认决策，B0–B5 仍按 A 执行，B0 后安排一次 2–3 天 C spike，用「同一张 B0 基准帧 + 三端可运行」作为客观判据。

**路线 A 逐层接近度**（工程估计，非实测；B0 同参对拍后校准）：

| 视觉层 | 接近度 | 差距来源 |
|---|---|---|
| 深空 / 银河 / 4200 星场 / 流星 | 98% | 可离线烘焙 + 同种子绘制 |
| 城市灯 / 晨昏线 / 大气 | 96% | 同 NASA 纹理，光照公式直译 |
| 地球日间海陆 | 92% | 地球态不拉近，无球面瓦片细化影响很小 |
| 云层 | 92% | 预烘焙 4–8 相位替代实时 3D 域扭曲 |
| 行星环 + 720 尘粒 | 91% | 3D 投影保留阴影/Cassini 缝/前后遮挡，差在抗锯齿与加色精度 |
| 手势惯性 | 88% | OrbitControls damping 与 Flutter 手势物理不同 |
| 极光帘幕 | 85% | 球壳/序列帧缺少 3D 折面绕球视差；加帘幕序列帧密度可提到 ~90% |
| 泛光 / 暗角 / ACES | 80% | 无 HDR 多级卷积，用预模糊光晕 + 局部 blur 近似 |

整体观感：默认静止视角约 **90–95%**（第一眼难分辨）；旋转与极光大幅起伏时约 **80–88%**。

### 「外观一模一样」的诚实边界

| 级别 | 定义 | 内容 | 验收方式 |
|---|---|---|---|
| **P0 像素级锚定** | 颜色、位置、尺寸、亮度必须对齐 | 深空银河底色与星云、星场分布与星芒、地球昼夜融合色与海陆/城市灯、晨昏线三带、双层大气蓝青边缘、极光四色光谱与偶极分布、行星环三条丝带与 Cassini 缝、默认相机与太阳角 | 同参对拍截图 + 局部取色对比 + 人工签字 |
| **P1 高保真近似** | 视觉成立，允许实现差异 | 3D 折面极光帘幕 → 球壳/薄壳帘幕序列帧；UnrealBloom → 预模糊光晕层 + 局部 `ImageFilter.blur` 加色；720 颗开普勒尘粒 → `CustomPainter` 3D 投影粒子；4 条流星 → 周期动画；128×96 球面顶点法线 → 片元解析球面法线 | 动态走查 + 关键帧评审 |
| **P2 明确放弃** | 写进文档，不假装能做到的 | ACES HDR 多 pass 卷积逐像素一致；OrbitControls 阻尼曲线逐帧一致；3D 极光绕球视差；球面瓦片流送与 Esri 参考图层（2D 端已定沿用 GoMap） | 不作为验收项 |

---

## 1. 涉及领域与各科专家会怎么做

| # | 领域 / 专家角色 | 会先追问什么 | 会怎么做 | 本项目落点 |
|---|---|---|---|---|
| 1 | **计算机图形学 / 实时渲染工程师** | 「哪些 shader 特性是 Flutter 不提供的？每像素噪声预算多少？」 | 先做 GLSL 能力矩阵：逐条比对 WebGL2 GLSL ES 3.00 与 `ui.FragmentProgram`（GLSL ES 1.00、仅片元、无 `gl_PointSize`、无自定义顶点/几何、无多 pass）；把 fbm 类高成本噪声移到离线烘焙，运行时只留光照与采样 | `shaders.ts:93-350` 的 `EARTH_SHADE_BODY_GLSL` 拆成「可直译的光照公式」与「必须预烘焙的噪声」两部分；另含极冠 `fbm3`（`shaders.ts:140`）与极光地面反照 `vnoise3`（`shaders.ts:302`） |
| 2 | **3D 引擎 / 跨平台架构师** | 「WebView 红线能不能破？两套渲染器如何共享手势与生命周期？」 | 评估「整体搬运 vs 分层复刻」的总拥有成本，优先选不引入第二套运行时的方案；把地球与 MapLibre 置于同一 `ExploreMapShell` 下统一手势所有权 | 路线 A；`ExploreMapShell` 统一协调；**MapLibre 常驻底层、地球层在上淡出**（§5.2 修订），不新增 WebView |
| 3 | **Flutter 图形与性能工程师** | 「4K 底图 + 夜灯 + 法线 + 云 + 极光同时驻留，内存与首帧多少？」 | 纹理分档（4K/2K/1K）、预热 `FragmentProgram`、`RepaintBoundary` 隔离、静置停 ticker、后台释放 `ui.Image`；**标准 `FragmentProgram` 无压缩纹理上传，故只能靠分辨率分档与序列帧按需加载控显存** | 中端档 4 张 2K ≈ 42.7 MiB（含 mipmap，未压缩）；高/中/低档纹理清单与序列帧预算见 §2.3、§5.6；静置 0 fps |
| 4 | **地图学 / GIS 工程师** | 「球心经纬度与 MapLibre zoom 怎么换算？交接会不会跳变？」 | 用尺度匹配公式求等效 zoom，而不是硬编码阈值；球面叠加与平面叠加分离；反经线/极点用显式 LOD 与解析切线帧避免接缝 | $z_h=\log_2(R_{px}\cos\varphi\cdot\pi/256)$，手机 1.105 / 桌面 1.837；当前 `trail_map.dart:423` 锁 2.0 必须放宽，但**实际可达 minZoom 受视口高度约束**（§5.7） |
| 5 | **交互设计师 / 手势状态机工程师** | 「缩放越过阈值时谁吃手势？反向缩放能否随时打断？」 | 设计显式状态机（Globe / Transition / Flat / Paused / Fallback）+ 顺序透明度曲线，禁用 50/50 线性交叉淡化；**定义地球态搜索/筛选结果的可见性与点击路径** | 地球态单指旋转、双指缩放；过渡中只一层吃手势；反向缩放按当前缩放重算，不排队；地球态路线点位方案见 §5.4.1 |
| 6 | **视觉设计 / 美术指导** | 「『一模一样』是色值一致还是观感一致？默认视角是哪一帧？」 | 冻结参考项目默认态 `App.tsx:62-78` 的**瓦片/NASA 加载完成态**为唯一视觉真源，导出 Token JSON，建立同参对拍基线与人工评审清单 | `cinematic + fusion`，`lat 26 / lon 74 / dist 3.68 / FOV 40 / sunAngle 34 / sunLat 16`，极光+云+轨道+参照标签全开；6 条极光帘幕参数见 §5.3 |
| 7 | **地理数据合规与许可专家** | 「NASA、Natural Earth II、OpenFreeMap、Esri 各自什么许可？港澳台怎么表述？」 | 逐项登记来源与署名；区分公有领域 / ODbL / 商业服务条款；**把『台湾不单列为国家』落实到 GeoJSON 过滤/合并动作** | NASA 公共领域（逐张核实 three-globe 示例图 credits）、NE2 CC0、OSM ODbL 署名；Esri 默认不启用；NE 50m 数据处理见 §7 |
| 8 | **产品与范围管理者** | 「这次是替换已定稿绘本风，还是并存？旧原型怎么办？」 | 明确单一真源，避免两套规范同时有效导致验收分裂；给每个阶段设 kill criterion | 已确认「重新来」：不修改旧文档与旧原型，但新计划生效后以本文为真源 |
| 9 | **质量工程 / QA** | 「视觉怎么自动化？129 张 golden 会不会全废？」 | 先做最便宜的关键帧对拍（B0），再补新增 golden；分层检查与 `--smoke` 日常化，全量门禁只在提交前跑；**明确 shader 层在 `flutter test` 无 GPU 下的 golden 盲区** | 新增 golden 固定种子/固定时间，覆盖壳层与状态机；shader 视觉走查走真机/Web 截图对拍，不假称 golden 覆盖 |
| 10 | **无障碍与本地化专家** | 「减少动态效果时极光、星尘、流星怎么办？读屏怎么说？」 | 动效全可关、静态替代；地球画布给语义摘要；五语同步；**Web 端用 `MediaQuery.disableAnimationsOf` 对接 `prefers-reduced-motion`** | 减少动态效果下冻结自动旋转、帘幕相位、尘粒、流星；保留静态星环与极光 |

---

## 2. 参考项目逐层拆解（真源）

### 2.1 默认视觉状态（`src/App.tsx:62-78, 134-141`）

```
styleId: 'ne2'          # Natural Earth II 底图（CC0）
moodId: 'cinematic'     # 电影写实（styles.ts:89-139）
lightingMode: 'fusion'  # 昼夜融合，晨昏线可见
layers: aurora=true, clouds=true, orbits=true, refLabels=true, roads=false
sunAngle: 34, sunLat: 16, realtimeSun: false
autoRotate: true        # App.tsx:135
camera: lat 26, lon 74, distance 3.68, FOV 40（GlobeViewport.tsx:96-100, 376）
```

`cinematic` 关键色值（`styles.ts:89-139`）：`spaceBg #040811`、`atmosphereInner #63d6ff`、`atmosphereOuter #2d7cd6`、`auroraColorEdge #9e54ff` / `Low #23f0ad` / `Mid #2dc8ff` / `High #e04878`、`cityLightWarm #f09a40`、`twilightWarm #f29248` / `Rose #c85b74` / `Color #2c4c9e`、`ringInner #9ab0c4` / `ringOuter #768ea6` / `ringDust #c9d7e6` / `ringAccent #e8dcc8`、`bloomStrengthDay 0.08 / Fusion 0.17 / Night 0.18`、`vignetteDarkness 0.18`。

> **对拍基准态必须显式锁定（审查补充）**：参考项目的 `ne2` 启动先显示 `textureBuilder.ts` 用 `world-atlas/countries-50m.json` + 气候包络程序生成的 2048×1024 本地 Canvas 底图，再异步加载 `GLOBE_STYLES.ne2.tileSource`（`klokantech.github.io/naturalearthtiles/.../natural_earth_2_shaded_relief.raster/{z}/{x}/{y}.png`, z2–6）与 `realMaps.ts` 的 NASA 纹理替换。B0 截帧必须取**瓦片与 NASA 纹理加载完成后的终态**，否则 Flutter 侧烘焙终态与参考项目初始态对拍会凭空产生色差。

### 2.2 视觉层 → 源码 → Flutter 对应策略

| 层 | 参考源码 | 实现机制 | Flutter 策略 |
|---|---|---|---|
| 银河深空穹顶 | `shaders.ts:1567-1647` | 68 半径 BackSide 球；fbm3 星云、倾角银河带与暗裂、日冕 | 离线烘焙 2K 等距柱状星云纹理 + `CustomPainter` 日冕；或直接片元采样 |
| 黑体星场 | `shaders.ts:1650-1799` | 4200 点，44% 沿银道面，65 颗带 Airy 四芒星芒，色温 O/B→M，闪烁，种子 88123 | 固定种子预生成 4200 点坐标/色温/大小；`CustomPainter` 一次绘制，星芒单独画；减少动态效果时冻结闪烁 |
| 流星 | `shaders.ts:1802-1897` | 4 条复用光带，周期 11.5–21s | `CustomPainter` 同周期同方向同轨迹 |
| 地球球体 | `shaders.ts:93-350, 459-552`；`GlobeViewport.tsx:433-454` | 128×96 球；`EARTH_SHADE_BODY_GLSL` 约 258 行、46 个 uniform；NASA Black Marble 城市灯、SRTM 地形法线、海面 Schlick 高光、晨昏线三带、极光地面反照、云影、Fresnel 大气内缘；极冠/极光反照含 `fbm3`/`vnoise3`（`shaders.ts:140,302`） | 移植光照公式到 `shaders/earth_cinematic.frag`；噪声类（云、城市微闪、极冠、极光反照）全部预烘焙；纹理采样数受控 |
| 真实地图数据 | `realMaps.ts:3-9, 44-208` | NASA CDN `earth-night.jpg`(4K)、`earth-topology.png`(2K)、`earth-dark.jpg`(2K)、`earth-water.png`(1600×800)；运行时算 SRTM 法线与 `dataMap`(R=rough,G=land,B=elev) | **离线下载并随包内置**；法线与 dataMap 在构建期计算好，不在 App 运行时算；逐张核实 three-globe 示例图 credits 与许可（§7） |
| 双层程序云 | `shaders.ts:48-70, 716-849` | 3D 域扭曲 cumulus + cirrus，无极点拉伸；自阴影、晨昏染色、夜间城市底照 | 离线烘焙 2K 云 RGBA 纹理（或 8 相位序列帧），运行时按 `uTime` 偏移采样 + 光照调制 |
| 内外大气 | `shaders.ts:852-991` | 内缘 FrontSide 加色（`pow(1-ndv,3.6)`），外晕 BackSide 加色（`pow(rim,4.2)` / `8.5`） | 球 shader 内缘 + 外圈径向渐变叠加层 |
| **极光帘幕** | `shaders.ts:994-1165`；`GlobeViewport.tsx:552-589` | **6 条** 224×18 折叠偶极几何（南北各 3 条）；顶点 `billow` 摆动；fbm3 域扭曲 + 细射线 + 亚暴波；4 色发射光谱；DoubleSide 加色；地磁倾角 `rotation.set(0.09, 0, 0.20)` | **P1 核心**：先做球壳极光 shader（磁纬带 + 预烘焙噪声 + 四色光谱 + `limbBoost`）；对拍不足则离线烘焙 8 方位 × 8 相位帘幕序列帧；6 条帘幕精确参数见 §5.3 |
| **行星尘环带** | `shaders.ts:1168-1278`；`GlobeViewport.tsx:592` | `RingGeometry(1.24,1.62,...)`；3 条高斯丝带 r=0.30/0.54/0.76；Cassini 缝；`computeEarthShadow` 本影/半影 + 琥珀折射唇 | `CustomPainter` 3D 投影环平面，近半/远半分段处理球遮挡，同一组高斯参数与阴影解析式 |
| **开普勒尘粒** | `shaders.ts:1281-1419`；`GlobeViewport.tsx:596` | `Points` 默认 720 颗（函数默认 2200），`omega=0.032/r^1.5` 差速，种子 419931，阴影与闪烁 | 固定种子 720 点，按同公式算角度后投影绘制，尺寸随视距缩放 |
| 发丝轨道弧 | `shaders.ts:1422-1516` | `RingGeometry` 细弧 + 虚线/扫光 + 地球阴影 | `CustomPainter` 同半径与倾角投影 |
| 球面瓦片流送 | `tileLayer.ts:1-810`；`vectorTileCanvas.ts:1-214` | z2–6 NE2 栅格 / z4–12 OpenFreeMap PBF 客户端重绘 | **不做**（2D 端已定沿用 GoMap；地球态用内置 4K/2K NE2 烘焙底图） |
| 矢量国界 | `vectorBorders.ts:1-112` | Natural Earth 50m 国界与海岸线 | **保留**：用 NE 50m 矢量国界替代 `refLabels`（已确认决策 ⑤）；烘焙成 4K 透明叠层或按缩放画简化矢量，并做港澳台合规过滤（§7） |
| Esri 参考/道路覆盖 | `styles.ts:448-451`；`GlobeViewport.tsx:487-510` | ArcGIS 透明 PNG32 边界/地名/道路 | **默认不做**：商业服务条款 + 网络依赖 |
| 后处理 | `GlobeViewport.tsx:660-681`；`shaders.ts:1899-1926` | EffectComposer + UnrealBloomPass + Vignette + OutputPass；ACESFilmicToneMapping；软件 WebGL 时 `uDirectOutput=1` 跳过 composer | 用静态预模糊光晕层 + 局部 `ImageFilter.blur` 加色近似；暗角用径向渐变；ACES 在片元内近似；Web 软件 WebGL 走同一降级链 |

### 2.3 关键算式（已复算）

- **交接等效缩放**（MapLibre 512px 瓦片，世界宽 $512\cdot 2^z$ CSS px；球心处局部尺度匹配，球半径 $R_{px}$ 对应地球半径 $R_e$ 的地面弧长）：
  $R_e = R_{px}\cdot\dfrac{2\pi R_e\cos\varphi}{512\cdot 2^z}\Rightarrow z_h=\log_2\!\left(\dfrac{\pi R_{px}\cos\varphi}{256}\right)$
  - 手机 $R=195\text{dp},\varphi=26^\circ$ → **$z_h=1.105$**；$\varphi=45^\circ$ → **$0.759$**
  - 桌面 $R=324\text{dp},\varphi=26^\circ$ → **$z_h=1.837$**
  - 推导说明：分母 256 与「512 瓦片」并不矛盾，因为 $512/2\pi=256/\pi$；本式是**球心局部尺度匹配**，不是「球半径 = 90° 大圆弧长」，故公式与三处数值均复算正确，**不要改**。
  - 结论：`trail_map.dart:423` 的 `MinMaxZoomPreference(2.0, 18.0)` 会在交接前卡住相机，探索模式必须放宽；但 MapLibre GL JS 的**实际可达最小 zoom 还受视口高度约束**（512px 高视口无法缩到 z<0，见 `maplibre-gl` `map.ts` 与 issue #1619），因此「设 minZoom=-2」不等于「能到 z=0」，须按 §5.7 三端实测反推球半径与交接阈值。
- **纹理内存**（RGBA8，含 mipmap ≈ 4/3×）：4K = **42.7 MiB**；2K = **10.7 MiB**；1K = **2.7 MiB**。单张算式复算正确。
  - **审查修订（原稿低估）**：`ui.FragmentProgram.setImageSampler` 只接受解码后的 `ui.Image`（`https://api.flutter.dev/flutter/dart-ui/ImageSamplerSlot-class.html`），标准路径**不支持 ASTC/ETC2/KTX2 压缩纹理上传**；WebP/KTX2 只减少包体与下载量，不减少运行时显存。因此「压缩纹理降到约 1/4」**不成立**，不得计入内存预算。
  - **审查修订（原稿漏算序列帧）**：8 方位 × 8 相位帘幕序列帧 = **64 张纹理**。若按 512×256 RGBA（含 mipmap 0.67 MiB/张）全量驻留 = **≈ 42.7 MiB**；1024×512 则 ≈ **170 MiB**。必须采用「按需解码/淘汰 + 分辨率 ≤512×256 + 单张 atlas 分块」，或把序列帧降为 4×4 并只作后备。
  - 分档预算（未压缩、含 mipmap）：**中端** = day/night/normal/cloud 各 2K + data/nebula 各 1K + 帘幕 4×4@256×128 ≈ 4×10.7 + 2×2.7 + 2.7 ≈ **51 MiB**；**高端** = day/night 4K + normal/cloud 2K + data/nebula 1K + 帘幕 8×8@512×256 按需 ≈ 2×42.7 + 2×10.7 + 2×2.7 + ≤43 ≈ **155 MiB 上限**；**低端** = 全套 1K + 静态云/极光 ≈ **≤16 MiB**。B1 须以真机内存实测校准。
  - **B1a–B3 实际加载（2026-12-23 复核）**：渲染器固定 7 sampler = day/night/normal/data/dark/cloud 各 2K + noise 1K（1024²），按上式 ≈ **69.3 MiB**，高于中端 51 MiB 预算；原因是预算表未计 `earth_dark_2k`，且假设 `data` 为 1K。B5 必须把 data/dark（可选 cloud）降到 1K 或按端分档，不能按当前 6×2K 直接发布。

---

## 3. Flutter 现状核对与不动项

| 文件 / 位置 | 现状（已核对） | 本次改动 |
|---|---|---|
| `lib/features/explore/ui/explore_view.dart:131-160` | 直接挂 `TrailMap(mode: explore)` + 搜索胶囊 + 筛选 + 气泡 | 外层换成 `ExploreMapShell`：**`TrailMap` 常驻底层**，地球全套层与过渡层叠在其上；保留搜索胶囊、筛选、气泡与拖动让位逻辑 |
| `lib/shared/map/trail_map.dart:423` | `minMaxZoomPreference: const MinMaxZoomPreference(2.0, 18.0)` | 仅 `TrailMapMode.explore` 放宽下限；其余 4 种模式不动 |
| `lib/shared/map/trail_map.dart:498-543` | 探索页 `_initialCamera()` fit 全部路线（maxZoom 4.0）；`MapSession.instance.cameraFor(_ownerId)` 记忆相机 | 首次进入改为地球态；区域初始相机由交接写回；**明确重进探索页时 `MapSession` 记忆相机与地球态的优先级**（§5.4.1） |
| `lib/shared/map/style_registry.dart:46` | `resolve({theme, focusMode})` 只返回 gomap（`vectorAttribution = 'OpenFreeMap © OpenMapTiles · Data from OpenStreetMap'`） | **已改（2026-12-24）**：默认返回亮色 Storybook `storybook_light`（`MAP_STYLE_FAMILY=gomap` 回退）；细节见 `docs/explore-2d-storybook-handoff-plan.md` §4.1 |
| `lib/shared/map/trail_map_layers.dart` | 自行 resolve 样式取 palette | **不改** |
| `lib/features/explore/controller/explore_controller.dart` | `resetToGlobal` 走 MapLibre camera | 改为请求模式回 `GlobalGlobe`；`focusTarget` 在球体态可打断交接并飞往 |
| `pubspec.yaml:60-72` | 资源清单无 `assets/globe/`、无 `shaders:` | 增加 `shaders:` 与 `assets/globe/`（B1a 已落地） |
| `AGENTS.md` 分层边界 | domain 零 Flutter 依赖；feature 间禁交叉 import；feature 只经 `lib/data/providers.dart` 访问数据 | 新增 `lib/features/explore/globe/**` 全部落在 explore feature 内，遵守边界 |
| `tool/run_gates.mjs` | 校验 SDK 3.47.9；509 用例 + 129 golden，全量约 2.5–3.5 分钟；发布前含 `flutter build web` | 每批独立 commit 前跑 `--skip-builds`；日常 `--smoke`；**Web 构建不能再等到发布前才首次验证** |

**明确不动**：专注页 3D 地形与建筑、预览/足迹/回放地图、`gomap_light/dark.json`、数据层与 domain 层、现有 i18n 流程、过往绘本风文档与原型（不删不改，仅以本文为新真源）。

---

## 4. 视觉对齐基准与验收口径

### 4.1 同参对拍法（B0 最先做，成本最低）

1. 在参考项目本地运行（`npm install && npm run dev`），锁定默认态 `App.tsx:62-78`，**等待 NE2 瓦片（z2–6）与 NASA 纹理加载完成**，用固定视口（手机 390×844、桌面 1440×900）截 3 张基准帧：默认 `global`、极光 `aurora`、星环 `ringHorizon`。
2. Flutter POC 用完全相同的相机参数、视口、时间相位截帧；Android/iOS/Web 各截一组（Web 用 Chrome + Skwasm/CanvasKit 两种渲染器各一组）。
3. 比较口径：全图 SSIM 作参考，**主要用于局部取色与构图人工评审**（深空 RGB、球心与半径、晨昏线位置、极光绿/紫峰值、行星环亮度与倾角、城市灯密度）。不把「全图逐像素 diff = 0」当目标——P2 项已明确放弃。

### 4.2 视觉验收清单

- 深空：银河斜带与暗裂可见，星场有银道面聚集与少量四芒星芒，暗角克制。
- 地球：NE2 海陆色、城市灯只在夜半球出现且呈细密网点而非糊块；晨昏线由金橙 → 玫瑰 → 钴蓝过渡；极点无放射状条纹，反经线无 1px 亮线。
- 极光：南北磁纬椭圆带（6 条帘幕），四色光谱从下缘氮紫红 → 氧绿 → 青 → 氧红，有竖向射线与亚暴起伏，只增强夜半球；减少动态效果时静止但保留形态。
- 行星带：三条薄丝带 + Cassini 缝，地球本影投在环上，环在球前/球后遮挡正确；720 尘粒与发丝轨道不抢戏。
- **交接（A7 定稿）**：`z < handoffZoom − 0.35` 纯地球（地球层不透明覆盖在已就位的 2D 之上）；`handoffZoom − 0.35 ≤ z < handoffZoom` 为预演带：空间装饰（星场/流星/银河）→ 极光/环/尘粒 → 大气外晕与云 → 球面 → 光晕按 `spaceKeep` 逐层时间平滑退出，同时把晨昏线/夜面/城市灯/方向光压到日面平涂；`z ≥ handoffZoom` 且 2D 就绪 → 同中心同尺度 `jumpTo` 后淡出地球。反向缩回 `handoffZoom − 0.35` 时溶解状态从 0 渐显（不瞬现）。**注意**：外晕在 `spaceKeep < 0.15` 前已基本退完，避免蓝色加色光晕残留覆盖在奶油色 Storybook 上；此顺序仅因「地球在上、平台视图在下」才成立。细节见 §5.4 与 `docs/globe-baseline/a7-report.md`。
- 减少动态效果：关闭自动旋转、帘幕相位、尘粒、流星、闪烁；保留静态极光与星环。
- 合规：NE 50m 国界叠层中不出现「台湾国界」，香港/澳门/台湾按中国规范表述（§7）。

---

## 5. 技术方案

### 5.1 资产与 Token 同源管线（先做，锁定外观）

新增 `tools/export_cinematic_globe.mjs`：
1. 直接解析/复用参考项目 `styles.ts` 的 `MOOD_PRESETS.cinematic` 与 `GLOBE_STYLES.ne2`，输出 `focustrail_flutter/assets/globe/cinematic_tokens.json` 与 Dart 常量（避免手抄色值漂移）。
2. 离线下载并归档 `realMaps.ts:3-9` 的 NASA 纹理（记录 URL、校验和、逐张来源/许可与署名），在构建期生成 SRTM 法线图与 `dataMap`（R=rough, G=land, B=elev），输出分档 WebP/PNG；**不输出 KTX2 作为路线 A 的显存方案**（标准 FragmentProgram 无法消费压缩纹理，见 §2.3），KTX2 仅保留给路线 C spike。
3. 离线烘焙（B1a–B3 实际为 Python 程序化烘焙，未引入 headless GL；如后续需要更高保真再补 GLSL 离线渲染）：
   - `cloud_2k.png`（Python 多尺度噪声；`cloud_1k.png` 留 B5 分档；不产出相位序列帧，云层在 shader 内按 `uTime` 偏移采样）
   - `aurora_curtain_4x4.webp` / `aurora_curtain_8x8.webp`（8 方位 × 8 相位透明帘幕序列，作为极光 P1 后备；默认按 4×4@256×128 打包，8×8 仅高端按需加载，见 §2.3。B2 球壳方案已通过默认视角走查，序列帧暂未烘焙）
   - `noise_1k.png`（极光/云域扭曲用无缝噪声）+ `starfield.json`（4200 点固定种子 88123）；星云由 `space_background_painter.dart` 程序化绘制（固定种子，不烘 `nebula_2k.png`，省 ≈10.7 MiB）
   - `earth_day_4k.webp` / `_2k.webp`（**以 klokantech NE2 shaded-relief 瓦片 z4 拼接的终态为准**，不以 `textureBuilder.ts` 的 2K 初始程序图为基准；4K = 4096×2048；烘焙 4K 透明 NE 50m 国界叠层并做港澳台合规过滤）
4. 资产来源与许可清单写入 `assets/globe/ATTRIBUTION.md`，并统计 Web 首屏下载体积（见 §5.7）。

### 5.2 渲染管线（分层，审查修订：MapLibre 常驻底层）

> **修订原因**：原稿把地球层放在 MapLibre 之下、让 GoMap 淡入盖住地球。但 `gomap_light.json` 第一层是不透明 `background: #EFF3ED`，且 `maplibre_gl 0.28.1` Android 默认 `surfaceView` 不支持背后 widget 透出（须改 `translucentTextureView` 并移除 GoMap background 层，iOS/Web 亦需额外验证），该交接在原稿给出的架构下**三端均不成立**。改为 MapLibre 常驻底层后，不再需要透明 MapLibre 与 `translucentTextureView`，三端合成语义统一为「Flutter widget 叠在 PlatformView 之上」，且可保留默认 `surfaceView` 性能。

```text
ExploreMapShell（统一手势所有权 + 状态机）
├─ MapLibre 平面层（GoMap，常驻底层；相机随交接同步到目标中心/zoom，永不透明化）
├─ 背景层：银河深空 + 4200 星场 + 流星（CustomPainter / RepaintBoundary，随地球层淡出）
├─ 行星带远半（CustomPainter，先于球绘制）
├─ 球体层：FragmentProgram（earth_cinematic.frag）
│    采样 day/night/normal/data/cloud（实际另含 dark/noise，共 7 sampler）；晨昏线 + 城市灯 + 极光地面反照 + 大气内缘
│    加色极光壳层（同方向采样预烘焙噪声，或帘幕序列帧）
├─ 行星带近半 + 720 尘粒 + 发丝轨道（CustomPainter，地球阴影解析式）
├─ 局部光晕层（预模糊光晕 + 局部 ImageFilter.blur 加色，近似 UnrealBloom）
└─ 探索页 chrome（搜索胶囊 / 筛选 / 气泡 / 缩放条，位置不变）
```

> **B2/B3 实际差异（见 §11.1）**：极光层当前绘制在地球层之前（默认视角一致，高纬残差）；“局部光晕层”尚未单独实现，泛光只由大气外晕与暗角近似。

### 5.3 极光与行星带的具体移植算法

**极光（P1 首选：球壳 shader）**：
- 以磁纬椭圆带定义极光区（参考 `shaders.ts:300-305` 的 `auroraZone = exp(-pow((absLat-0.90)/0.105,2))` 与 `createAuroraOvalGeometry` 的折叠纬度扰动）；
- **6 条帘幕精确参数**（`GlobeViewport.tsx:552-589`，父组 `auroraTiltGroup.rotation.set(0.09, 0, 0.20)`，几何 `baseRadius=1.018`, `segments=224`, `heightSegs=18`；Flutter B2 实现取 192 列 × 12 高度段以控制主线程成本，见 §11.1）：
  | 半球 | `lat` | `height` | `wave` | `seed` |
  |---|---|---|---|---|
  | 北 | 70.0 | 0.165 | 0.048 | 0.4 |
  | 北 | 66.8 | 0.135 | 0.056 | 2.3 |
  | 北 | 63.6 | 0.105 | 0.042 | 4.1 |
  | 南 | -69.5 | 0.155 | 0.046 | 1.7 |
  | 南 | -66.0 | 0.125 | 0.052 | 3.6 |
  | 南 | -63.0 | 0.095 | 0.038 | 5.5 |
- 用预烘焙 3D 无缝噪声纹理做域扭曲与竖向射线条纹（替代 `fbm3` 实时调用），叠加亚暴行波 `sin(ang*2 - uTime*0.65)`；
- 四色光谱按高度参数 `v` 混合 `uColorEdge → uColorLow → uColorMid → uColorHigh`（`shaders.ts:1139-1141`），下缘提亮；
- 按 `nightBoost` 只在夜半球增强（`shaders.ts:1148`），按 `limbBoost` 增强球缘；加色混合。
- 若对拍显示缺少「帘幕高出球面的悬浮感」，切到序列帧方案：离线用参考 GLSL 烘焙帘幕，运行时按相机方位选帧并做 alpha 混合；序列帧分辨率与驻留数受 §2.3 显存预算约束。

**行星带（CustomPainter 3D 投影）**：
- 环平面与参考项目同倾角（`orbitGroup.rotation.set(0.26, 0.14, -0.34)`，`GlobeViewport.tsx:590`），用同一透视相机参数把环上点投影到屏幕；
- 径向光学深度直接复用 `shaders.ts:1241-1251`：`ribbonA/B/C` 三条高斯（中心 0.30/0.54/0.76，宽 0.085/0.068/0.052）+ `gossamer` + `fineGrain` + `azimuthBreath`；
- 地球阴影复用 `PLANET_SHADOW_GLSL`（`shaders.ts:74-89`）：把世界坐标投到太阳方向，算到轴距离与半影扩张，生成本影衰减与琥珀折射唇；
- 遮挡：把环按深度分成远半/近半两段，远半在球体层之前绘制、近半在球体层之后绘制；
- 720 尘粒用固定种子 419931（`shaders.ts:1297`）生成 `aRadius/aAngle/aHeight/aSize/aPhase/aTint`，每帧按 `omega = 0.032 / r^1.5` 更新角度并投影，尺寸按 `4.6 / -mvPosition.z` 缩放。

### 5.4 地球 ↔ 平面交接状态机（A7 定稿：单侧回滞 + 时间平滑溶解）

> **2026-12-25 A7 修订**：原「`z_h ± 0.35` 双侧带 + 按 zoom 直接算透明度」已废弃，
> 改为**中心地表分辨率公式 + 单侧回滞 + 冻结式时间平滑溶解**。真源见
> `docs/explore-2d-storybook-handoff-plan.md` §4.2 与 `docs/globe-baseline/a7-report.md`。

| 状态 | 条件 | 渲染与手势 |
|---|---|---|
| `globe`（含 `preHandoff` 预演带） | `z < handoffZoom` | 地球层不透明（`_fade=1`）；`spaceKeep` 目标 = `1 − smoothstep(z, handoff−0.35, handoff)`，逐帧 `1−exp(−k·dt)` 平滑；地球吃单指旋转/双指缩放，MapLibre `gestureRecognizers: {}` |
| `flat` | `z ≥ handoffZoom` 且 2D 已就绪（样式 + 首帧） | 2D 相机先 `jumpTo` 到球体中心/等效 zoom，再淡出地球（300ms）；MapLibre 吃手势；探索/预览禁用 rotate/tilt |
| 回 3D | `z ≤ handoffZoom − 0.35` | 按地图中心/zoom 反算球体距离；溶解状态先置 0 再渐显（星空/空间不瞬现） |
| `paused` | App 后台 / 切 Tab | 停地球 ticker、停云/帘幕/尘粒/流星；2D 相机记忆到 `MapSession` |
| `failed` | shader / 纹理加载失败或超时 | 不显示调试文字；同尺度切 2D（`TrailMap` 不可用时走离线示意） |

`handoffZoom = clamp(clarityZoom, fitZoom + 0.35, fitZoom + 0.85)`，其中
`fitZoom` 取首屏距离 `max(3.68, fit)` 的等效 zoom，`clarityZoom` 由 DPR 与 day 贴图
宽度按 1:1 采样距离反算；`φ` 与球体相机统一夹 ±82。防抖：进入 2D 后 550ms 内不回地球，
回地球后 750ms 内不再次进入；滚轮需 320ms 窗口累计 70px（或越过 `handoff + 0.25` 兜底）。
首屏 2D 不挂载，`z ≥ handoff − 0.8` 时按当前球体位姿预热，未就绪时保持地球。
`MapSession.preWarm()` 保留。

#### 5.4.1 探索页产品交互闭环（审查补充，B4 必须定稿）

原稿「`GlobalGlobe` 仅地球 + 空间装饰」会让搜索/筛选后的路线点位、气泡在地球态完全消失，产品闭环断裂。B4 必须明确并验收以下三条：
1. **地球态路线表达**：至少把筛选后的路线中点/地标以轻量球面投影点（复刻参考项目 `markers.ts` + `destinations.ts` 的 3D 标记思路，或最小可用圆点）画在地球层上；点击点位后先平滑缩放到 `z > z_h + 0.35` 交接到 GoMap，再复用现有 `selectRoute` 飞行与气泡逻辑，不重写路线详情。
2. **搜索/筛选响应**：地球态下搜索胶囊与筛选结果必须即时反映在地球标记数量上；若某筛选结果为空，给出与平面态一致的空态。
3. **重进探索页的相机记忆**：`MapSession.instance.cameraFor(_ownerId)` 若记录 `z > z_h + 0.35`，可先恢复平面态；若首次进入或记录为全球态，进 `GlobalGlobe`。`resetToGlobal` 统一回 `GlobalGlobe` 并重置 `MapSession`。

### 5.5 文件清单（遵循现有分层）

```text
focustrail_flutter/
  shaders/earth_cinematic.frag                 # 已落地（B1a，7 sampler / 35 uniform）
  assets/globe/
    cinematic_tokens.json                      # 已落地（B0，34/34 参数核对）
    earth_day_4k.webp / earth_day_2k.webp      # 已落地（4K = 4096×2048）
    earth_night_4k.jpg / earth_night_2k.jpg    # 已落地
    earth_dark_2k.jpg                          # 已落地（夜侧暗底）
    earth_normal_2k.png / earth_data_2k.png    # 已落地
    cloud_2k.png                               # 已落地；cloud_1k 待 B5 分档
    noise_1k.png / starfield.json              # 已落地；星云为程序化，不产 nebula_2k.png
    aurora_curtain_4x4.webp / 8x8.webp         # 后备方案；B2 未触发，暂未产出
    borders_ne50m_4k.png                       # B5 待产出（含港澳台合规过滤）
    ATTRIBUTION.md                             # 已落地
  lib/features/explore/globe/
    cinematic_tokens.dart                      # B0 生成物
    globe_controller.dart                      # 已落地（B1a）
    globe_projection.dart                      # 已落地（B2）
    globe_renderer.dart                        # 已落地（B1a）
    globe_view.dart                            # 已落地（B1–B3 POC，B4 接入探索页）
    space_background_painter.dart              # 已落地（B3）
    aurora_layer.dart                          # 已落地（B2）
    ring_belt_painter.dart                     # 已落地（B2）
    globe_halo_painter.dart                    # 已落地（B3，外晕 + 暗角）
    explore_map_shell.dart                     # B4 待建
    globe_transition.dart                      # B4 待建
    globe_asset_warmer.dart                    # B5 待建
  tools/export_cinematic_globe.mjs             # 已落地（B0）
  tools/bake_globe_assets.py                   # B1a 主烘焙（云/星场以专用脚本为准）
  tools/bake_globe_cloud.py                    # B2 云层重烘（权威）
  tools/bake_globe_starfield.py                # B3 星场重烘（权威）
  tools/recompile_web_shader.mjs               # B1a Web shader 重编译
  tools/capture-globe-compare.mjs              # B1a 起同参对拍
  test/features/explore/globe_camera_test.dart         # 已落地（几何/交互）
  test/features/explore/globe_b2b3_geometry_test.dart  # 已落地（Euler/遮挡/阴影）
  test/features/explore/globe_transition_test.dart     # B4 待建
  lib/main.dart                                # `?globePoc=1` Web POC 入口
  docs/explore-cinematic-globe-migration-plan.md（本文）
```

### 5.6 性能预算与降级（审查修订：分端、计入序列帧与 Web 下载）

| 项 | 预算 |
|---|---|
| 单帧 Dart 主线程 | ≤ 6 ms（4200 星点 + 720 尘粒的投影变换计入） |
| FragmentShader 纹理采样 | ≤ 8 张；禁止每像素 > 2 次 3D fbm（全部离线烘焙）；**B1a 实测：7 张 sampler 在 Web CanvasKit 下构建通过**；Web 端不支持 `getImageSampler(name)`，必须按 shader 声明顺序 `setImageSampler(index, image)`（CanvasKit/Skwasm 均抛 `UnsupportedError`）；uniform slot 与创建它的 `FragmentShader` 实例强绑定，必须单一实例复用，跨实例赋值静默为 0 |
| 中端档纹理内存 | ≈ 51 MiB（含 mipmap、未压缩、含 4×4 帘幕帧；**无压缩纹理红利**），见 §2.3；B1a–B3 实际 6×2K + noise 1K ≈ **69.3 MiB**，B5 必须降至预算内 |
| 静置能耗 | 无动效 / 减少动态效果时 0 fps，不空转 ticker |
| 首帧（Android/iOS） | 预热后 ≤ 400 ms，冷启动 ≤ 800 ms；加载期显示静态地球占位，不黑屏 |
| 首屏下载（Web） | **目标 ≤ 8 MiB（gzip/br 后）**：默认只拉 1K/2K 日图+夜灯+云+星场，4K 与 8×8 帘幕按需；若超出，Web 强制中/低档，不把移动端预算套到 Web |
| 降级链 | 完整 → 停帘幕/尘粒动画 → 2K/1K 静态纹理 → 静态地球位图 → MapOnly（Web 可用 MapLibre globe 降级） |
| **测试盲区** | `flutter test` 无 GPU，`FragmentProgram` 不可渲染 → golden 只覆盖壳层与状态机；shader 外观靠 B0 同参对拍 + 真机/Web 截图走查，不假称 golden 已覆盖 |

### 5.7 三端兼容矩阵与 Web 专项（审查新增）

| 能力 | Android | iOS | Web | 依据与动作 |
|---|---|---|---|---|
| `ui.FragmentProgram` 地球 shader | ✅ Impeller（3.47 默认） | ✅ Impeller（3.47 默认） | ✅ CanvasKit/Skwasm Skia（3.10+；B1a 已实测 `flutter build web` 打包与 7 sampler 构建） | Web 只能按序 `setImageSampler(index, image)`，原生可用 `getImageSampler(name)`；uniform slot 不可跨 shader 实例复用 |
| `ImageFilter.shader` | ✅ Impeller | ✅ Impeller | ❌ 无 Impeller | 本方案不用它（用标准 `ImageFilter.blur`），不构成阻塞 |
| `maplibre_gl 0.28.1` | ✅ maplibre-native（OpenGL ES/Vulkan） | ✅ maplibre-native（Metal） | ✅ maplibre-gl-js，**需 WebGL2、Safari 15+** | 要求 Android 7.0+/iOS 15.5+/WebGL2；Web 双 WebGL context（CanvasKit/Skwasm + MapLibre GL JS） |
| 地球在上淡出交接 | ✅ 默认 `surfaceView` 可用 | ✅ PlatformView 上叠 Widget | ✅ HtmlElementView 上叠 Widget | 无需 `translucentTextureView`、无需改 GoMap background；iOS/Web 仍需实测 Opacity 合成 |
| minZoom 下限 | 待实测 | 待实测 | `-2..24` 可配，**实际可达受视口高度约束** | 不预设 0.0/-1.0；按 §2.3 公式与三端实测可达 zoom 反推球半径 |
| `pauseMap()` / `resumeMap()` | ✅ 停渲染循环 | ✅ 停渲染循环 | ⚠️ no-op | Web 依赖浏览器后台节流；地球 ticker 由 `WidgetsBindingObserver` 统一停 |
| MapLibre globe / sky 降级 | ❌ `setProjection` 抛 `UnsupportedError` | ❌ 同左 | ✅ 支持 | 只作 Web 专属降级，不得当三端方案 |
| 离线区域 | ✅ | ✅ | ❌ | 原生端现有能力不变；Web 预览本来就无持久化承诺 |
| 减少动态效果 | `MediaQuery.disableAnimationsOf` | 同左 | 同左，映射 `prefers-reduced-motion` | 三端统一关闭自动旋转/帘幕/尘粒/流星 |

**Web 专项风险与动作**：
1. **双 WebGL context + 首屏体积**：Web 同时跑 CanvasKit/Skwasm 与 MapLibre GL JS，需 B1 在 Chrome 与 Safari 实测内存与帧率，并对 globe 资产做分辨率分档 + 按需加载；Web 不做 4K 全量预加载。
2. **Shader 编译与打包**：本机 3.47.9 Web SDK 已具备 `CkFragmentProgram`，但 `flutter build web`（含 `--wasm`）对 `pubspec.yaml` 的 `shaders:` 编译结果、sampler 数量上限须在 B1 第一次构建即验证，不拖到 B5。
3. **Web 端验证顺序**：Web POC 无真机依赖、可自动化，应在 **B1 与 Android/iOS 并行**完成，而不是放到 B5 生产化阶段；这能把 Web 特有风险前置到最便宜的时点。
4. **Web 端降级**：Web 软件 WebGL / 无 WebGL2 时，参考项目自身有 `isSoftwareGl` 跳过 composer 的路径；本项目对应降级为「静态地球位图 → MapOnly」，必要时启用 `setProjection('globe')` + `setSky()`（仅 Web）。

---

## 6. 分批执行计划（每批独立 commit + 门禁）

> 每批结束：`node tool/run_gates.mjs --smoke`；提交前 `--skip-builds`；发布前全量。工作树有无关在途改动时不自动提交。**B1 起每批均需附 Web 构建/走查结果**（发布前门禁含 `flutter build web`，不等到 B5）。

| 批次 | 内容 | 挂接点 | 退出条件 / kill criterion |
|---|---|---|---|
| **B0 视觉真源与对拍基线**（0.5–1 天） | 运行参考项目，**等待 NE2 瓦片/NASA 加载完成**后截 3 张基准帧；导出 `cinematic_tokens.json`；核对色值/相机/6 条帘幕参数表；**并行做 2–3 天 `flutter_scene` C 路线 spike（同一基准帧 + 三端可运行）作为回路开关** | `tools/export_cinematic_globe.mjs`、`assets/globe/` | 3 张基准帧落盘并被确认；若「P1 近似不可接受」，按 C spike 结果决定升 C 或切 B 并停后续批次 |
| **B1 球体 POC**（3–5 天） | `earth_cinematic.frag` + 4K/2K 纹理 + 晨昏/城市灯/大气/云；旋转、惯性、反投影；**Android/iOS/Web 三端同批跑通，Web 验 `shaders:` 打包与 sampler 上限** | `shaders/`、`lib/features/explore/globe/`、pubspec | Android/iOS 真机可运行且中端机 ≥ 30 fps；Web Chrome/Safari 可运行；反经线/极点无接缝。**kill**：若 2K 纹理下仍 < 25 fps，暂停精修，转资产降档或路线复评 |
| **B2 极光与行星带**（3–5 天） | 球壳极光 shader（+ 必要时帘幕序列帧，按 §2.3 显存预算）、环远/近半遮挡、720 尘粒、发丝轨道 | `aurora_layer.dart`、`ring_belt_painter.dart` | 与 B0 基准帧对拍通过 P0 色值 + P1 动态走查；减少动态效果下全静止 |
| **B3 空间背景与近似泛光**（2–3 天） | 银河星云、4200 星场、4 流星、局部光晕、暗角 | `space_background_painter.dart` | 星场银道面聚集与星芒成立；无全屏模糊卡顿，静置 0 fps |
| **B4 交接与探索页集成**（3–4 天） | `ExploreMapShell`、**MapLibre 常驻底层 + 地球层在上淡出**、状态机、尺度匹配；放宽 explore min zoom；`resetToGlobal` 与 `focusTarget` 改道；**落地 §5.4.1 地球态路线点位与 `MapSession` 记忆优先级** | `explore_view.dart`、`trail_map.dart`、`explore_controller.dart` | 可反复缩放、反向打断不闪烁；GoMap 平面与其余 4 种模式无回归；焦点目标、搜索飞往、地球态筛选结果均正常；三端均验证交接 |
| **B5 生产化与验收**（3–5 天） | 资产分档与按需序列帧、预热与降级、特性开关 `explore_cinematic_v1`、新增状态机 golden（**注明 shader 视觉不由 golden 覆盖**）、无障碍与五语走查、署名清单、Web 首屏体积与双 WebGL 实测 | `globe_asset_warmer.dart`、`assets/globe/ATTRIBUTION.md`、`test/` | 全量门禁通过（含 `flutter build web`）；三端性能/内存/发热/下载体积报告；授权与署名归档；NE 50m 合规过滤核验 |

> **B1 拆分说明（2026-12-23 复核）**：B1 在 §11 中拆为 **B1a**（球体 POC + Web 实跑，已完成）与 **B1b**（Android/iOS 真机 ≥30 fps、反经线/极点走查、夜侧城市灯取色、锁定相机重截，待执行）。因此 B1a ✅ **不等于**本节 B1 的退出条件全部满足，B1 的 25 fps kill criterion 也尚无真机数据。
>
> **B3 泛光说明**：B3 已落地“外晕 + 暗角”近似；§5.2 的独立“局部光晕层”尚未实现，见 §11.1 #7，列为 B5 视觉收口项。

---

## 7. 合规、许可与隐私

| 来源 | 用途 | 许可 / 约束 |
|---|---|---|
| NASA Black Marble / SRTM / Dark Earth / Water Mask（`realMaps.ts:3-9`，CDN `three-globe/example/img`） | 夜灯、地形法线、陆海掩膜 | 注释称 NASA 公共领域，但四张图经 three-globe 示例包分发，**B0 逐张核实原始 credits 与许可**后再归档署名，不笼统套用「NASA 公共领域」 |
| Natural Earth II（klokantech tiles，CC0）/ Natural Earth 50m（`world-atlas/countries-50m.json`） | 日间底图、国界/海岸线 | CC0 公有领域；**NE 50m 将台湾作为独立 country feature，烘焙前必须把台湾并入中国边界，不单独描边/着色/标注为国家；香港、澳门同理不列为国家**（仅写「按中国规范表述」不足以落地） |
| OpenFreeMap / OpenStreetMap | 现有 GoMap 平面底图 | ODbL，保留 `© OpenFreeMap · OpenMapTiles · Data from OpenStreetMap`（与 `style_registry.dart:30` 一致） |
| Esri ArcGIS 参考图层 | **默认不启用** | 商业服务条款，启用前需单独评估 |
| 港澳台表述 | 地名与边界 | 按中国规范表述为「中国香港 / 中国澳门 / 中国台湾」，不列为国家 |
| 隐私 | 地球与装饰不携带用户位置原始数据；遥测不含经纬度 | 沿用现有隐私口径 |

软件不上架国内平台，审图号不作为阻塞项；但署名、许可与边界表述仍须落实。

---

## 8. 风险登记与「我无法评估的」

| 风险 | 应对 |
|---|---|
| 「一模一样」预期与原生实现边界不一致 | B0 先出对拍基线，确认 P0/P1/P2 分级后再投入 B1+；不把 P2 当验收项；`flutter_scene` spike 给客观升级判据 |
| 实时 3D fbm 拖垮中端机 | 全部高成本噪声离线烘焙；shader 仅采样 + 光照；B1 设 25 fps kill 线 |
| 纹理内存超限（含 64 帧帘幕序列帧） | 三档分辨率 + 序列帧 ≤512×256 且按需加载/淘汰；**不寄望压缩纹理**；B1/B5 真机内存实测 |
| 极光 3D 视差不足 | 球壳不足时切帘幕序列帧；仍不足则复评路线 C（`flutter_scene` 已具备顶点帘幕能力） |
| minZoom 下限平台差异 | B4 实测 `maplibre_gl 0.28.1` 三端可达下限（注意 Web 受视口高度约束），按实测值反推球半径与交接阈值 |
| 129 张 golden 回归 | 新增状态机 golden 而非全量替换；shader 视觉走对拍而非 golden；分层与 smoke 日常化 |
| Web 双 WebGL context / 首屏体积 | B1 即验 Web shader 打包与 sampler 上限；Web 默认中/低档、4K 与 8×8 帘幕按需；B5 报首屏体积 |
| 地球态搜索/筛选不可见 | B4 按 §5.4.1 实现球面路线标记与交接点击路径，作为 B4 退出条件 |
| 极光高纬视角丢失正面帘幕 | B2 为消除遮挡硬边把极光画在地球层之前，默认视角一致；B4/B5 复评改用 `occludedByEarth` 球面遮挡并在地球之后绘制 |
| 独立泛光层未实现 | 当前仅用大气外晕 + 暗角近似 bloom；B5 视觉收口再评估局部 `ImageFilter.blur`，避免全屏 blur 卡顿 |

**我无法评估的（不猜）**：
1. 当前环境未安装参考项目 `node_modules`、未启动 Vite，因此「外观一模一样」的像素级差异尚未量化；视觉判断基于源码与 `public/assets/aistudio/*.png` 静态图，B0 实跑截图后需重新校准。
2. `maplibre_gl 0.28.1` 在 Android/iOS 上允许的最小 zoom、以及 Flutter 3.47.9 Impeller 与 Web CanvasKit/Skwasm 下 `ui.FragmentProgram` 的 sampler / uniform 实机上限，需 B1/B4 实测。
3. 「中端机」具体机型清单与目标最低帧率未给出，预算按一般中端 Android 估算。
4. Web 端 Blender 式双 WebGL context 在低端集显/移动 Safari 上的内存与帧率，需 B1/B5 实测。
5. `flutter_scene 0.25.1` 与 MapLibre PlatformView 的合成顺序、golden 体系兼容性，需 B0 spike 实测。

---

## 9. 已确认决策与剩余开放项

**已确认（2026-12-23）**
1. 视觉方向：不沿用过往绘本规范与原型，重新来。
2. 视觉基准：参考项目默认态 `cinematic + fusion`（`App.tsx:62-78`，对拍锁定加载完成态）。
3. 2D 平面：~~沿用现有 GoMap，不改样式家族~~ → **2026-12-24 变更**：全 App 2D 统一为参考项目的亮色 Storybook（`storybook_light`），GoMap 仅作 `MAP_STYLE_FAMILY=gomap` 回退。
4. 实现路线：路线 A（Flutter 原生分层保真），不走 WebView，不在主线引入原生 3D 引擎；保留 B0 后 `flutter_scene` 回路 spike。
5. `refLabels`：用 NE 50m 矢量国界替代，不启用 Esri 商业服务；烘焙前做港澳台合规过滤。
6. 自动旋转：默认开启，减少动态效果时关闭。
7. 相机预设：不做 5 个预设，仅保留默认全球态与「回到全球」。

**剩余开放项（不阻塞 B0）**
- P1 近似升级触发器：若 B2 对拍显示极光帘幕明显不达标，优先把离线帘幕序列帧密度从 4×4 提到 8×8 并控制显存；若「旋转中 3D 帘幕绕球视差」成为硬指标，则启动 `flutter_scene` C 路线复评。
- B4 地球态路线点位的最小表达形式（圆点 vs 复刻 3D 标记）待产品确认，但「不能不可见」不是开放项。

---

## 10. 2026-12-23 准确性审查结论（本次修订摘要）

> 审查方法：逐条核对参考项目源码行号与参数、Flutter 项目现状与 `pubspec.yaml`、本机 Flutter 3.47.9 Web SDK 产物、官方文档与 `maplibre_gl 0.28.1` / `flutter_scene 0.25.1` 官方资料；复算等效 zoom 与纹理内存。以下只列结论，不改代码、不执行迁移。

### 10.1 误判（写下来了但不成立，已原地修正）

| # | 原文位置 | 问题 | 修正 |
|---|---|---|---|
| M1 | §5.2 / §4.2 / §5.4 | 地球层置于 MapLibre 之下并让 GoMap 淡入，要求 MapLibre 透明；但 `gomap_light.json:1` 是不透明 `background #EFF3ED`，`maplibre_gl` Android 默认 `surfaceView` 不支持背后 widget 透出（须 `translucentTextureView` + 改 GoMap 样式），**三端交接均不成立** | 反转为「MapLibre 常驻底层 + 地球全套层在上按新顺序淡出」，保持默认 `surfaceView` 与 GoMap 样式不动（§4.2、§5.2、§5.4） |
| M2 | §2.3 / §5.1 / §5.6 | 「压缩纹理（ASTC/ETC2/KTX2）降到约 1/4」不成立：`setImageSampler` 只收解码后的 `ui.Image` | 删除显存红利假设；WebP/KTX2 仅省包体；改用分辨率分档与序列帧按需加载（§2.3、§5.6） |
| M3 | §0.1 / §6 路线 C | 「`flutter_gpu`/`flutter_scene` 仅 main channel、与 3.47.9 冲突」已过时：`flutter_scene 0.25.1` 支持 3.47.6+ stable 与 Android/iOS/Web 全平台、顶点/片元材质、KTX2、HDR Bloom 全栈 | 撤销排除理由，保留 A 为主线（尊重已确认决策），B0 后设 2–3 天 C spike 回路开关（§0.1、§6） |
| M4 | §2.3 / §5.6 | 内存预算漏算 8×8 帘幕序列帧（64 张 ≈ 43 MiB@512×256 或 170 MiB@1024×512）；中端「全套 2K ≈ 43 MiB」与资产清单张数不符 | 重算三档预算（§2.3） |
| M5 | §5.6 | 首帧 ≤400ms / 冷启动 ≤800ms 未区分 Web，忽略 Web 资产网络下载 | 增 Web 首屏下载预算与分档加载（§5.6、§5.7） |
| M6 | §0 | 把「双 WebGL context」只算在路线 B 头上；路线 A 在 Web 端同样是 CanvasKit/Skwasm + MapLibre GL JS 双 context | 补入 Web 专项风险（§5.7） |
| M7 | §7 | 仅写「港澳台按中国规范表述」但未落到 NE 50m 数据处理；`world-atlas/countries-50m.json` 中台湾为独立 country feature | 明确烘焙前过滤/合并动作（§7） |

### 10.2 漏判（没写，已补齐）

| # | 内容 | 落点 |
|---|---|---|
| L1 | **Web 端整章缺失**：虽本机 3.47.9 Web SDK 已支持 `FragmentProgram`，但 Web 的 `ImageFilter.shader` 不可用、WebGL2/Safari 15+ 要求、双 context、`pauseMap` no-op、minZoom 受视口高度约束、MapLibre globe 仅 Web、B1 即验 Web shader 打包 | §0.1、§5.7 |
| L2 | 参考项目 NE2 是「2K 程序生成初态 → 异步 NE2 瓦片/NASA 终态」，B0 未锁定基准态 | §2.1、§4.1、§5.1 |
| L3 | 6 条极光帘幕的精确纬度/高度/波幅/seed 与地磁倾角未抄录 | §5.3 |
| L4 | 地球态搜索/筛选后的路线点位与气泡不可见、`MapSession` 记忆相机重进优先级未定义 | §5.4.1 |
| L5 | `flutter test` 无 GPU，golden 无法覆盖 `FragmentProgram` 视觉 | §5.6、§6 B5 |
| L6 | `MapLibreMap.preWarm()` 与 Android `androidView` 模式对交接首帧/性能的影响 | §5.4、§5.2 |
| L7 | Web 端 `prefers-reduced-motion` 与 `MediaQuery.disableAnimationsOf` 映射 | §1 #10、§5.7 |

### 10.3 明确正确、不用改的部分

- **等效缩放公式与三处数值**：$z_h=\log_2(\pi R_{px}\cos\varphi/256)$ 及手机 1.105 / 0.759、桌面 1.837 已按「球心局部尺度匹配」独立复算一致；分母 256 与 512px 瓦片不矛盾，仅补推导说明（§2.3）。
- **单张纹理内存算式**：4K 42.7 / 2K 10.7 / 1K 2.7 MiB（含 mipmap ×4/3）正确。
- **源码行号与数值引用**：`App.tsx:62-78`、`styles.ts:89-139`、`realMaps.ts:3-9`、`shaders.ts:93-350` 与 46 uniform、`auroraZone`(`shaders.ts:300-305`)、环高斯参数(`1241-1251`)、seed 419931 / 720 尘粒、4200 星 / 65 星芒 / 44% 银道面、`GlobeViewport.tsx:96-100,376,552-589,592,596`、`trail_map.dart:423`、`explore_view.dart:131-160`、`style_registry.dart:46` 均核对准确（仅总行数由 ~9,049 校正为 ~8,950）。
- **路线 A 主线选择、AGENTS.md WebView 红线遵守、离线烘焙 fbm 的大方向、`ImageFilter.shader` 仅 Impeller 的官方限制表述**：均成立，不动。

### 10.4 三端兼容结论

**兼容，但必须按 §5.7 执行 Web 专项**：Android / iOS 走 Impeller + MapLibre Native（默认 PlatformView 模式即可，无需透明 MapLibre），Web 走 CanvasKit/Skwasm `FragmentProgram` + MapLibre GL JS（需 WebGL2 / Safari 15+，双 WebGL context，资产分档与 B1 前置验证）。原稿的「交接合成方向」与「压缩纹理省显存」两处若不修，三端都会失败；修完后三端共用同一套地球层、同一套状态机与同一套 GoMap 底层。


---

## 11. 执行进度（2026-12-23）

| 批次 | 状态 | 交付 / 报告 | 备注 |
|---|---|---|---|
| B0 视觉真源与对拍基线 | ✅ 完成 | `docs/globe-baseline/b0-report.md`、6 张基准帧、`cinematic_tokens.json`（34/34 参数一致） | `flutter_scene` C 路线仅做兼容性核实，未执行 POC |
| B1a 球体 POC | ✅ 完成 | `docs/globe-baseline/b1a-report.md`、`earth_cinematic.frag`、7 sampler 三端编译 | Web 实跑通过；真机 fps 待 B1b |
| B1b 真机与 P0 收敛 | ⏳ 待执行 | — | Android/iOS 真机 ≥30 fps、反经线旋转走查、夜侧城市灯取色、锁定相机的同参重截 |
| B2 极光与行星带 | ✅ 完成 | `docs/globe-baseline/b2b3-report.md`、`aurora_layer.dart`、`ring_belt_painter.dart` | 6 帘幕 + 环远/近半 + 720 尘粒 + 3 发丝弧；P1 近似；极光绘制在地球层之前（高纬残差见 §11.1） |
| B3 空间背景与近似泛光 | ✅ 完成 | `docs/globe-baseline/b2b3-report.md`、`space_background_painter.dart`、`globe_halo_painter.dart` | 4200 星场（参考同种子重烘）、星云、4 流星、外晕 + 暗角；独立局部光晕层未实现（见 §11.1） |
| B4 交接与探索页集成 | ✅ 完成（2026-12-25，A7） | `docs/globe-baseline/a7-report.md`、`explore_map_shell.dart`、`globe_transition.dart`、`globe_dissolve.dart` | 首屏 3D、按需挂载 2D、就绪门槛、550/750ms 防抖、时间平滑溶解、分档修正、autoRotate 暂停、失败回退、Pin 卡（2D+3D） |
| B5 生产化与验收 | ⏳ 待执行 | — | NE 50m 国界叠层、资产分档/预热、特性开关、状态机 golden、Web 首屏预算 |

**B2/B3 实测结论**：`drawVertices` 必须用 `BlendMode.srcOver` 才能保留顶点色；云层极区需淡出；海岸线必须由 water mask 主导；极光不做逐顶点遮挡剔除，改为整体绘制在地球之前。以上均已回写到代码与报告，后续批次不要重复踩坑。

### 11.1 2026-12-23 复核：计划 vs 代码偏差与决策

复核方法：逐项读取 `lib/features/explore/globe/**`、`shaders/earth_cinematic.frag`、`assets/globe/**`、`tools/bake_globe_*.py` 与 `explore_view.dart` / `trail_map.dart`；复跑 `tools/export_cinematic_globe.mjs`（34/34 一致）与两个 globe 测试（12/12 通过）。结论：**文档未执行完成，B1b/B4/B5 仍未开始；已完成批次的核心渲染层已落地，但存在下列偏差。**

| # | 计划要求 | 代码现状 | 判定 | 处理 |
|---|---|---|---|---|
| 1 | B1b/B4/B5 | 未执行。`explore_view.dart` 仍直接挂 `TrailMap`；`trail_map.dart:423` 仍为 `MinMaxZoomPreference(2.0, 18.0)`；无 `ExploreMapShell` / 状态机 / 地球态路线点位 / `explore_cinematic_v1` 开关 | 文档如实（状态=执行中） | 不修，继续按 B1b→B4→B5 执行 |
| 2 | B0 并行 2–3 天 `flutter_scene` C spike | 仅完成兼容性核实，未跑 POC；§11 仍标 B0 ✅ | 文档表述不完整（B0 退出条件已满足，但 C spike 未执行） | 已改状态与备注；按已确认决策不补跑 |
| 3 | 烘焙 `nebula_2k.png` | 未烘焙；`space_background_painter.dart` 程序化绘制银河（150 软斑 + 26 暗裂 + 2 星云带，固定种子） | **代码更优**：省 ≈10.7 MiB，默认视角成立 | 已改 §5.1 / §5.5 资产清单 |
| 4 | `cloud_1k.png`、`borders_ne50m_4k.png`、`aurora_curtain_4x4/8x8` | 未产出（分别属 B5 分档、B5 合规叠层、极光后备） | 计划要求保留，属未到批次 | 已在 §5.5 标注“待产出/未触发” |
| 5 | `earth_day_4k.webp` = 4096×2048（42.7 MiB） | 实际为 8192×2048（85.3 MiB）；`bake_globe_assets.py` 注释与 `b1a-report.md` 均写 4096×2048，产物与记录不一致 | **文档预算更合理**：8K 单张即超高端预算，移动端不可接受 | 已重采样为 4096×2048、修正烘焙脚本与 `ATTRIBUTION.md` 校验和 |
| 6 | 中端纹理 ≈51 MiB | 渲染器固定 7 sampler = day/night/normal/data/dark/cloud 各 2K + noise 1K ≈ 69.3 MiB；预算表未计 `earth_dark_2k` 且假设 data 为 1K | 文档预算漏项，需按实际重算 | 已补 §2.3 / §5.6；B5 必须把 data/dark（可选 cloud）降至 1K 或按端分档 |
| 7 | 局部光晕 + 局部 `ImageFilter.blur` 近似 UnrealBloom | 未实现独立泛光层；仅 `AtmosphereHaloPainter` 之外晕与暗角，`moodBloomStrength*` 仅导出未消费 | **文档更接近参考**，但完整 bloom 会显著增加合成成本 | 不现在硬加；B3 备注 + 列为 B5 视觉收口项 |
| 8 | 极光几何 `segments=224`, `heightSegs=18` | 192 列 × 12 高度段 | **代码更合适**：每帧 6 帘幕逐顶点计算，降段数换主线程预算，默认视角差异小 | 已在 §5.3 注明，不回调 |
| 9 | 极光作为加色壳层覆盖球面 | 绘制在地球层之前，仅轮廓外可见；默认视角与基准一致，高纬视角会丢失球面正面帘幕 | **默认视角代码不差，高纬文档更对** | 记录残差；B4/B5 复评是否改用 `GlobeProjection.occludedByEarth` 做球面遮挡并在地球之后绘制 |
| 10 | 单一 Node + headless GL 烘焙管线 | 实际为 Python 程序化烘焙（`bake_globe_assets.py` + 专用 `bake_globe_cloud.py` / `bake_globe_starfield.py`）；旧脚本的云/星场段会覆盖调优后的权威产物 | **代码更轻**：无 headless GL 依赖，流程可复跑 | 已更新 §5.1 / §5.5；脚本加警告，权威产物以专用脚本为准 |

**复核结论**：已完成批次的球体、极光、行星带、星场、外晕与暗角均有可运行代码和 Web 对拍帧；文档未完成的部分是 B1b/B4/B5（真机性能、探索页交接、生产化）。本轮修正的是文档与资产的**可验证偏差**；极光遮挡与 bloom 近似属于有意取舍，保留现状并明确到 B5 复评，不在本轮改渲染。
