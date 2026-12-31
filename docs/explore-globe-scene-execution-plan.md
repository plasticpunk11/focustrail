# 探索页 3D 地球：flutter_scene 执行计划

> 状态：v1（2026-12-30）。**决策：探索页 3D 地球采用 `flutter_scene 0.25.1`（路线 C）；WebView / iframe 方案作废，原 `explore-globe-webview-execution-plan.md` 已删除。**
> 关系：B0–B6 的逐批记录、逐层对拍细节与基线数据见 [explore-globe-visual-parity-and-performance-plan.md](explore-globe-visual-parity-and-performance-plan.md) 和 `docs/globe-baseline/`；本文件记录决策依据，并重排剩余执行批次（C0–C5）。
> 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（React + Vite + three 0.188 / WebGL2）。
> 范围：`focustrail_flutter/lib/features/explore/globe/**`、`assets/globe/**`、`hook/build.dart`、`pubspec.yaml`、平台工程配置、`tools/*globe*`、`docs/globe-baseline/**`。

## 0. 决策摘要

| 项 | 决定 |
|---|---|
| 3D 地球引擎 | `flutter_scene 0.25.1`（锁定版本）+ `scene3d`，探索页唯一 3D 引擎 |
| 2D 地图 | 保持原生 `TrailMap`，不引入 WebView / iframe / 第二套 JS 运行时 |
| 标签 / Pin | 继续 Flutter 覆盖层（`GlobeLabelLayer`、`_GlobePinLayer`），不放进 3D 场景 |
| 视觉目标 | 与参考**视觉一致**（非逐像素），逐层移植参考的几何、材质、后处理与参数 |
| 验收方式 | 以代码化分层验收 L0–L3 为主（契约 / 数值 / 单层光栅 / 里程碑全帧），人工只在里程碑抽检（L4）；日常不依赖人工看截图 |
| 默认引擎 | 已是 `flutter_scene`（2026-12-30 v2：按用户要求直接切换并删除 FragmentProgram 路径；C0–C1 门禁中的冷启动等待观察项见 §3.2/§8） |
| 失败回退 | scene 加载/运行失败 → 退化 2D（`_handleGlobeError`）；FragmentProgram 回退路径已删除，回退方式为 2D 离线示意 |
| 文档 | 旧 WebView 计划已删除；本文件为现行执行计划；批次历史仍以 v12 计划与 `docs/globe-baseline/*/report.md` 为准 |

## 1. 为什么是 flutter_scene

### 1.1 视觉一致需要同层级的 3D 管线

参考是一个 three.js 实时场景：网格几何 + 顶点/片元 GLSL + 硬件深度缓冲 + additive 透明混合 + EffectComposer 后处理（UnrealBloomPass → 暗角 → ACES 1.06 → sRGB）。要做到视觉一致，需要同层级的引擎能力：顶点着色器（极光 billow、尘粒轨道）、片元着色器（逐项移植参考材质）、深度测试（极光/云/地球遮挡关系）、后处理链。`flutter_scene` 的 `.fmat` 材质（vertex/fragment 两段）、场景图、深度缓冲、混合模式、Bloom/ACES/暗角都能直接对上参考的实现方式，因此可以**逐项移植**而不是近似模拟。

### 1.2 为什么不再用 FragmentProgram（路线 A）

`FragmentProgram` 没有顶点着色器、没有真实深度缓冲，只能把 3D 画面写成二维全屏着色器叠加：

- **极光只能 raymarch**：`shaders/aurora_cinematic.frag` 用 6 条帘幕的隐式曲面逐像素求交（每条帘幕 10 点粗采样 + 6 次二分，切线还要 18 次三分）。掠射/切线视角下帘幕会在一个采样间隔内进出两次而被漏检（拖动到某些视角极光消失）；参考的径向 billow 被等效成纬度扰动（`K_DRIFT = 0.87`），高 `v` 段与参考有偏移（不贴地球）；遮挡用解析近交点 `tE` 代替深度缓冲。
- **城市灯与参考有系统性偏差**：`shaders/earth_cinematic.frag:235-300` 是单频 `vnoise3(Ngeom*240)`（参考是 `vLocalDir*240` / `*520` 双频 0.62/0.38）、整片 ±20% 的 `cityTwinkle`（参考是每点 0.04–0.16 的慢正弦）、缺 `cloudAtten` 与 `cloudCityDiffuse`、阈值/增益重调并叠加 `*1.70`、bloom 预通道 `*3.0` + 单次 `sigma 12` 模糊；夜景纹理为 164 KB（2K）/ 613 KB（4K）重压缩 JPEG。
- **性能结构差**：每层一个全屏 shader pass（太空/星空/地球/云/大气/极光/环带/暗角……），`Opacity` 触发 `saveLayer`，bloom 另起预通道与 `ImageFilter.blur`，ticker 每帧 `setState` 重建 widget 树。极光单层每像素最多 6×10 次求值。

### 1.3 为什么不是 WebView

WebView 能直接复用参考 JS 核心，但代价是引入第二套运行时与渲染栈：平台视图合成（Android hybrid composition、iOS WKWebView 内存上限与进程终止、Web iframe 指针事件与跨域）、JS 桥接与状态同步、两套代码与资产许可、性能受 WebView 合成与 JS 线程影响，且无法与 2D 原生地图共享手势/渲染状态。既然 `flutter_scene` 能在同一套 Dart/Flutter 管线里逐项移植参考材质，就不需要第二套运行时。

### 1.4 代价与已知风险

- `flutter_scene` / `scene3d` 为 pre-1.0：锁定 `0.25.1`，由 `globe_scene_engine.dart` 适配层隔离 API；
- **冷启动管线编译未解**：新 Chrome 进程首帧约 95 s（资源/场景构建 <1 s；同进程再加载 1.1–1.8 s；V0 只开地球 12.4 s）；
- **Bloom 算法差异**：`scene3d` 软膝 vs 参考 `UnrealBloomPass` 硬阈，白昼能量约参考 20×、夜晚城市灯光晕约 1/186；
- **性能尾项**：桌面 p99 33.4 ms 擦线、JS 堆 95–112 MB（预算 80 MB）、4K/2K fstex 同时打包导致移动端资产超 10 MB；
- **移动端未验证**：无 Android/iOS 真机，所有移动端结论标注“未验证”。

## 2. 范围与约束

| 项 | 约束 |
|---|---|
| 平台 | Android / iOS 为主；Web（Chrome）为开发预览与发布端，必须可用 |
| 视觉 | 完全复刻参考 3D 地球形式：同相机/太阳/时间/视口/DPR 对拍 + 逐层 A/B + 分层量化指标 |
| 日照 UI | 不加日照滑杆、不改初始视角；只保留 QA 太阳预设 |
| 性能 | Web 与手机端都要优于参考/当前实现；桌面 1440×900 p50/p95 ≤16.7 ms、p99 ≤33 ms；移动视口 390×844 p95 ≤16.7 ms；移动真机 60fps（未验证前标注） |
| 降级 | 不默认关 Bloom/降分辨率/降纹理；DPR 上限 2 是参考自身口径，不算降级；仅极端设备/软件渲染安全回退 |
| 不纳入 3D 对拍 | 参考的 NE2 动态瓦片、道路/参考标注、3D 路线/标记（由产品 2D MapLibre 与 Flutter 覆盖层承载） |
| 真机 | 当前无 Android/iOS 真机；C3/C5 需真机或云真机补测，未测前明确写“未验证” |

## 3. 现状（2026-12-30）

### 3.1 已完成（路线 C，见 [v12 计划](explore-globe-visual-parity-and-performance-plan.md)）

- B0 / B0.5：参考基线、对拍工具、spike，结论 GO 路线 C；
- B1：场景骨架、地球/太阳/晨昏线、参考 earth shader、ACES 1.06、DPR ≤2；
- B2：极光（真网格）、云、大气；
- B3：行星带、尘粒、星场、流星、国界/海岸；
- B4：暗角、ACES、深空黑位；Bloom 差异量化；
- B5：手势、标签、首帧门控、生命周期、Chrome 交接走查；
- B6：尘粒 GPU 轨道、Bloom 5 级 mip、内置暗角、Web 分档（封顶 medium）、辅助贴图 1K、CanvasKit/domCanvas/Skwasm 对比；
- V0 验证契约：L0 材质契约测试、L1 数值黄金向量（`globe_parity_contract_test.dart`、`globe_parity_vectors_test.dart`）。

### 3.2 B6 实测与缺口

- 帧时间：桌面 1440×900 **avg 17.39 ms / p95 17.2 ms / p99 33.4 ms**；移动视口 390×844 **16.74 / 16.9 / 17.1 ms**；
- `FLUTTER_SCENE_PROFILE`：ScenePass 2.89 ms、BloomPass 1.29 ms、PostEffectPass 1.49 ms（随后暗角改为内置 `ResolvePass`，省掉整条全屏 pass；细节以 [b6 报告](globe-baseline/b6/report.md) 为准）；
- Web 体积：medium 首屏新增 **3.98 MB**、总首屏 ≈6.85 MB（达标）；
- 呈现方式：`domCanvas` 桌面 avg 17.09 / p95 16.9；`Skwasm` avg 21.35 / p95 49.9（更差）；默认 `flutterCanvas`；
- **未达标**：新进程首帧约 95 s（管线编译）；Bloom 软膝；p99 33.4 ms；JS 堆 95–112 MB；4K+2K 同时打包（移动端 >10 MB）；Android/iOS 未验证；夜间城市灯偏暗偏冷（相位未冻结，ΔE 15.2）；
- **两个用户可见缺陷**（当前默认 `fragment` 路径）：极光 raymarch 在部分视角消失/不贴地；城市灯生硬、模糊（见 §1.2）。

### 3.3 scene 路径已有实现（本次切换的基础）

- 极光：`globe_scene_engine.dart` 的 `_buildAuroraGeometry` 为 224×18 真网格、6 条帘幕（lat/height/wave/seed 与参考一致，tilt `(0.09, 0, 0.20)`）；`assets/globe/materials/aurora.fmat` 为顶点 billow + additive + `cull: none` + `depth_write: false` + `depth_test: less_equal` + `render_order: 4`，与参考 `createAuroraOvalGeometry` / `createAuroraMaterial` 同构；
- 城市灯：`assets/globe/materials/earth.fmat:252-288` 已按参考逐行移植（双频 micro 240/520、`carveDetail` 0.20–1.52、`twinkleAmp` 0.04–0.16、`cloudAtten` / `cloudCityDiffuse`、`limbAtten`、色彩分层）；
- 引擎接入：`explore_map_shell.dart` 直接使用 `GlobeSceneEngineView`（无引擎开关）；`globe_scene_engine_view.dart:22-26` 的 `globeScenePresentation()` 默认 `flutterCanvas`，`EXPLORE_GLOBE_PRESENTATION=dom` 可切 `domCanvas`。

## 4. 剩余批次（C0–C5）

> 原则：每批独立可回滚；先加开关/基线，再改行为；每批按 v12 §8.7 选择检查层级（L0/L1 秒级必跑，L2 仅光栅变更，L3 仅里程碑），并记录耗时。

### C0 — 基线复现与测量工具（0.5 天）

- 复跑 `tools/benchmark-globe-scene.mjs` 与 `tools/measure-globe-coldstart.mjs`，核对 B6 报告数字与本机当前结果；
- 同一机位/太阳/时间/视口下，出 `flutter_scene` 路径的一组帧与帧时间（独立会话，一次只跑一个 Chrome GPU 会话；历史 fragment 基线见 B6 报告）；
- 输出：桌面/移动视口帧时间（avg/p50/p95/p99）、首帧分段（HTML → wasm → main → 资源 → 管线编译 → 首帧）、两引擎同机位差异摘要。
- **验收**：基线 JSON 落盘（`docs/globe-baseline/` 下新目录或 `c0/`），后续每批可对比。

### C1 — 默认引擎切换门禁（1–2 天）

目标：让所有构建默认走 flutter_scene（v2 已直接切换并删除 FragmentProgram 路径；下列门禁中的未验证项继续跟踪）。

门禁（全部通过才翻默认值）：

1. **冷启动可用**：新浏览器进程首帧不能是约 95 s 的黑屏——要么解决管线编译（简化/拆分着色器、预编译缓存、按需加载、分阶段 warmUp），要么在首帧前给出明确骨架/加载态且首帧在可接受时间内完成（目标 ≤2 s，至少不劣于当前 fragment 路径的体验）；
2. **视觉对拍通过**：C2 的极光/城市灯/整体帧在 scene 路径与参考一致（L0–L2 数值通过；L3 里程碑帧无回归）；
3. **交互回归**：拖动/双指/滚轮/惯性/自动旋转/重置视角/Pin 命中/3D↔2D 交接/标签层与 fragment 路径一致（`run -d chrome` 走查 + 现有单测）；
4. **失败回退**：scene 加载失败时保留“退化 2D”并记录日志；FragmentProgram 路径已删除，回退只到 2D；
5. **平台构建**：Web release 构建通过；Android/iOS 构建通过（真机未验证需标注）。

产出：默认值改动 + 门禁报告；v2 记录未通过/未验证项（冷启动、真机、视觉残余差异），后续在 C2–C4 收口。

### C2 — 视觉缺陷收口：极光 / 城市灯 / 纹理 / Bloom（1–2 天）

**极光（scene 路径）**

- 确认 `aurora.fmat` 的 `Vertex()` billow 与参考逐项一致（3 个频率、相位、`0.25 + uv.y*1.05`、径向外移）；片元 `curtainStreaks`、`substorm`、`arcMask`、`vGrad`、`viewSoft`、`limbBoost`、`nightBoost`、`0.56` 系数逐项核对；
- 用相机扫描（经度 × 纬度 × 距离 1.11–6.2 × 时间）验证：极光在参考网格可见的位姿下覆盖率不塌陷、底边与地球轮廓间隙在容差内（“拖动到某些视角消失”“不贴紧地球”必须不再出现）；
- 检查 `render_order: 4`、additive、`depth_write: false` 与地球/云/大气的遮挡顺序。

**城市灯（scene 路径）**

- 逐项核对 `earth.fmat:252-288` 与参考 `shaders.ts:240-300`：`cleanLum`（0.12/0.88）、`townWeb`（0.02–0.36, pow 1.65, 0.30）、`urbanCluster`（0.16–0.68, pow 1.45, 0.58）、`metroCore`（0.48–0.96, pow 1.85, 1.08）、`microSpark`（240/520, 0.62/0.38, 0.28–0.84）、`carveDetail`（0.20–1.52）、`twinkleSeed`（135）、`twinkleAmp`（0.16→0.04）、`cloudAtten`（0.08–0.88, 0.72）、`cloudCityDiffuse`（0.18）、`limbAtten`、`cityGroundBounce`（0.055）、`darkBaseRaw` 权重（0.18/0.86）；
- 验证 `Ngeom` 与参考 `vLocalDir` 在单位球上等价（L1 测试）；
- **夜景纹理**：把 4K 夜景替换为参考同源的高质量 NASA Black Marble（当前 4K 仅 613 KB 重压缩）；核对各档（4K/2K/1K）解码宽度与包体；
- **Bloom**：处理 `scene3d` 软膝与参考硬阈的差异（白昼泛雾 20×、夜晚城市灯光晕 1/186）——优先用自定义后处理链/patch 对齐阈值与 knee，或按 mood 调参并记录残余差异；核对曝光 1.06、暗角、ACES；
- 验收标量：城市灯裁剪区亮度分位数、边缘能量（Laplacian 方差）、时间抖动 RMS 落在参考邻域；极光覆盖率/贴地间隙通过阈值（阈值由 C2 的参考基线标定后写死）。

### C3 — 性能与冷启动（2–4 天）

- **冷启动管线编译**（首要）：定位哪些 `.fmat`/纹理导致 95 s；拆分/精简着色器变体、减少材质数量或合批、按需加载、warmUp 预热策略；记录新进程首帧与只开地球首帧；
- 帧时间尾项：桌面 p99 33.4 ms、JS 堆 95–112 MB；按 `FLUTTER_SCENE_PROFILE` 定位 ScenePass/BloomPass/后处理；
- 包体：4K/2K fstex 同时打包导致移动端超 10 MB；改为按档打包或按需下载（KTX2/ASTC/ETC2 优先）；
- Web 呈现：默认 `flutterCanvas` 与 `domCanvas` 对比复测（B6：domCanvas 桌面 17.09/16.9 略优；注意 CanvasKit/WebGL2 成本，实测后再选）；
- 移动端：真机或云真机跑 profile（60fps/120Hz、发热、内存、首帧）；无真机则标注“未验证”并给出待测清单。

### C4 — 代码化验收体系（1–2 天）

把“视觉一致”做成不需要人工看截图的数值门禁：

1. **参考侧向量导出**：在参考项目写 Node 脚本，直接导入 `src/globe/shaders.ts` / `GlobeViewport.tsx` 的纯函数与常量（`createAuroraOvalGeometry` 顶点、wobble/drift、6 条帘幕配置、配色、城市灯阈值），导出 JSON 存入 `docs/globe-baseline/parity/`；
2. **L0 契约**：扩展现有 `globe_parity_contract_test.dart`——`aurora.fmat`/`earth.fmat` 的参数名、混合、深度写、`render_order`、6 条帘幕配置与参考向量一致；
3. **L1 数值**：Dart 复算参考公式（wobble/drift/帘幕顶点/城市灯 `cityMask` 采样点），与参考 JSON 逐项断言（顶点容差 1e-5）；验证 `Ngeom` 与 `vLocalDir` 等价；
4. **L2 性质测试**：相机扫描断言极光覆盖率下限与贴地间隙上限；城市灯裁剪区亮度分位/边缘能量/时间抖动在参考邻域；这些断言用纯函数或离屏渲染后的数值，不需要人眼；
5. **L3 里程碑全帧**：整帧 SSIM/ΔE/直方图只在里程碑跑一次，必须带 ROI 掩码并冻结动画相位（当前 `tools/globe_compare_metrics.mjs` 尚未实现 SSIM/ΔE，C4 补齐后才能作为门禁；在此之前只作冒烟）；
6. **规则**：日常验收不产出/不依赖截图；截图只作为失败诊断产物，不入库；L4 人工评审只在里程碑抽检。

### C5 — 清理与文档（1 天）

- 路线 A（fragment 路径：`shaders/*.frag`、`*_layer.dart`、`GlobeScene`、`globe_renderer.dart`、旧 POC 入口与对应测试）已于 2026-12-30 v2 删除；纹理分档留在 `globe_texture_tier.dart`；
- 更新 [architecture.md](architecture.md)（若边界变化）、`focustrail_flutter/lib/features/explore/globe/README.md`、[explore-globe-style-spec.md](explore-globe-style-spec.md)、[globe-assets.md](globe-assets.md)、[docs/README.md](README.md)；
- 记录性能前后对比、未达标项、回滚方式；
- 提交前 `node tool/run_gates.mjs --skip-builds`；CI 全量兜底。

## 5. 验收清单（最终）

- [ ] C0 基线复现：scene 帧/帧时间/首帧分段落盘
- [ ] C1 默认引擎切换门禁全部通过：新进程首帧可用、对拍通过、交互回归、失败回退、Web release 构建通过
- [x] C1 探索页默认引擎为 `flutter_scene`（v2 已删除 FragmentProgram 路径，不再保留开关回退）
- [ ] C2 极光：任意相机扫描位姿下不消失、贴地间隙在容差内；`aurora.fmat` 与参考逐项一致
- [ ] C2 城市灯：`earth.fmat` 与参考逐项一致；4K 夜景纹理为高质量同源；清晰度/抖动标量在参考邻域
- [ ] C2 Bloom/ACES/暗角：白昼与夜晚能量差进入容差；不再泛雾/无城市灯光晕
- [ ] C3 冷启动：新进程首帧达标（目标 ≤2 s，至少无黑屏且不劣于 fragment 现状）
- [ ] C3 帧时间：桌面 p95 ≤16.7 ms、p99 ≤33 ms；移动视口 p95 ≤16.7 ms；JS 堆 ≤80 MB
- [ ] C3 包体：移动端新增资产 ≤10 MB；Web 首屏新增 ≤4 MB（gzip/br 后）、总首屏 ≤8 MB
- [ ] C3 移动端真机/云真机验证（无真机则明确“未验证”）
- [ ] C4 参考向量导出 + L0/L1/L2 测试进入 `flutter test`；L3 里程碑门禁带 ROI 掩码与相位冻结
- [x] C5 FragmentProgram 路径与 `shaders/` 清理、文档同步（v2）；`node tools/check_docs_links.mjs` 0 断链；`--skip-builds` 通过

## 6. 文件地图

| 文件/目录 | 用途 |
|---|---|
| `focustrail_flutter/lib/features/explore/globe/globe_scene_engine.dart` | flutter_scene 适配层：场景构建、材质参数、资源生命周期；`_buildAuroraGeometry` 极光网格 |
| `focustrail_flutter/lib/features/explore/globe/globe_scene_engine_view.dart` | `SceneView` 包装、加载/错误态、DPR 上限 2、warmUp、`globeScenePresentation()` |
| `focustrail_flutter/lib/features/explore/globe/explore_map_shell.dart` | 交接、手势、Pin、错误退化 2D（3D 走 `GlobeSceneEngineView`） |
| `focustrail_flutter/lib/features/explore/globe/globe_controller.dart` / `globe_gesture.dart` / `globe_texture_tier.dart` | 相机/太阳参数、手势换算、纹理分档 |
| `focustrail_flutter/assets/globe/materials/*.fmat` | 地球/极光/云/大气/环/深空/星场/流星/国界材质（`aurora.fmat`、`earth.fmat` 为 C2 重点） |
| `focustrail_flutter/hook/build.dart` | 纹理/材质/场景资产管线 |
| `focustrail_flutter/lib/features/explore/globe/globe_scene_engine_view.dart`、`lib/dev/globe_scene_poc_main.dart` | 场景视图与 POC 对拍入口 |
| `focustrail_flutter/test/features/explore/globe_parity_contract_test.dart`、`globe_parity_vectors_test.dart` | L0/L1 契约与数值黄金（V0） |
| `tools/benchmark-globe-scene.mjs`、`tools/globe_compare_metrics.mjs`、`tools/capture-globe-batch.mjs`、`tools/measure-globe-coldstart.mjs`、`tools/globe-presets.mjs` | 性能基准、分层标量、批量对拍、冷启动分段、预设 |
| `docs/explore-globe-visual-parity-and-performance-plan.md`、`docs/globe-baseline/` | 批次历史与基线报告（B0–B6、V0） |
| `docs/globe-assets.md`、`docs/explore-globe-style-spec.md`、`docs/architecture.md` | 资产、视觉规范、架构边界 |

## 7. 常用命令

```bash
# Flutter 工程
cd focustrail_flutter
tool\use-flutter.cmd pub get
tool\use-flutter.cmd analyze
node tool/run_gates.mjs --fast
node tool/run_gates.mjs --smoke
node tool/run_gates.mjs --skip-builds

# Web 构建（默认即 flutter_scene）
tool\use-flutter.cmd build web --release --no-tree-shake-icons

# 冷启动分段
node tools/measure-globe-coldstart.mjs --url http://127.0.0.1:8899/ --runs 1 \
  --json-out docs/globe-baseline/c0/coldstart.json

# 文档链接检查
node tools/check_docs_links.mjs
```

## 8. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| 新进程首帧管线编译约 95 s | Web 首屏不可用 | C1/C3 首要项：拆材质/简化 shader/预热/骨架与加载态；未解决前不翻默认引擎 |
| `flutter_scene` pre-1.0 API 变化 | 升级成本 | 锁 0.25.1；适配层隔离；保留 fragment 开关一个版本 |
| Bloom 软膝与参考硬阈不同 | 白昼泛雾、夜晚无城市灯光晕 | C2 自定义后处理链/patch 或按 mood 标定，记录残余差异 |
| 夜景纹理重压缩/包体 | 城市灯模糊；移动端 >10 MB | C2 换高质量 4K 源；C3 按档打包/KTX2 |
| 性能尾项（p99、堆） | 不达预算 | C3 按 profile 定位；不默认降级 |
| 移动端无真机 | 结论偏差 | C3 云真机或标注“未验证” |
| 验收依赖人眼截图 | 回归慢、不可持续 | C4 代码化 L0–L3；截图只作失败诊断 |
| 并行改动冲突（共享文件） | 返工 | 按 `docs/agent-workflow.md` §2 处理共享文件 |

## 9. 变更记录

- v1（2026-12-30）：建立本计划；决策改用 `flutter_scene`（路线 C）；删除 `explore-globe-webview-execution-plan.md` 并更新 `docs/README.md` 索引；承接 v12 的 B0–B6 结论，重排剩余批次 C0–C5（默认引擎切换门禁、极光/城市灯收口、冷启动与性能、代码化验收、清理与文档）。
- v2（2026-12-30）：探索页默认切到 `flutter_scene` 并删除 FragmentProgram 路径（`shaders/*.frag`、`*_layer.dart`、`GlobeScene`、`globe_renderer.dart`、旧 POC/测试与 `recompile_web_shader.mjs`）；纹理分档拆至 `globe_texture_tier.dart`；冷启动等未验证项继续在 C1/C3 跟踪。
