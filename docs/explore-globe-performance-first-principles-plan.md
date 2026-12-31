# 探索页 3D 地球性能提升计划（第一性原理版）

> 状态：v1.7（2026-12-31；**Phase 0（仅剩 0.2 GPU 真实时间戳）、Phase 1、Phase 2（2.1–2.6）、Phase 3（3.1–3.5）与 Phase 4（收口与回归：全矩阵复跑、B7 最终对拍、基准门禁、文档同步）已完成**；Phase 4 暴露的两项壳层未达标/回归见 §12.9（壳层 DPR1 稳态 33 ms p95；自适应质量在壳层误降级并退 2D，需下一批修）；执行记录见 §12，数据见 `docs/globe-baseline/b7/report.md`）
> 关联：[explore-globe-visual-parity-and-performance-plan.md](explore-globe-visual-parity-and-performance-plan.md)（B0–B6 已完成；B7 已与本计划 Phase 4 合并执行；本计划是 B6 之后面向「Web 体感」的第二轮，不重复其视觉契约与验收流程）
> 触发症状（Web）：① 进入探索页加载很久才出现地球；② 拖动地球卡顿。
> 约束：视觉不牺牲或尽量不牺牲；不默认降级（DPR 上限 2 属参考口径）；Android/iOS 暂无真机，结论标注未验证。
> 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（Three.js 0.188 / WebGL2 / EffectComposer）。

---

## 0. 结论摘要

| 症状 | 真正的瓶颈（第一性原因） | 主要对策 |
|---|---|---|
| 进探索页很久才出地球 | **不是资源下载**（B6 实测静态资源 + 材质 + 场景构建 < 1 s），是 **12 个 `.fmat` 程序 + 引擎后处理的首次管线编译**；`SceneView(warmUp: true)` 又把全部编译压在揭幕之前（新 Chrome 进程首帧 94.7 s，只开地球 12.4 s） | ① 降低 shader 规模（程序化噪声 → 查表/烘焙）② core-first 渐进揭幕，其余层首帧后分帧准备 ③ 并行化加载 ④ 启动空闲预热 |
| 拖动卡顿 | 稳态已在预算边缘（B6 release 1440×900 DPR1：avg 17.39 / p95 17.2 / p99 33.4 ms），再叠加 **GPU 逐帧重算大量 fbm 噪声**（地球 + 云层重复算同一份云噪声，深空全屏算 3 层 fbm）、**覆盖层每帧重建**（Pin 卡整棵 widget 树 + `TextPainter` 测量 + `Opacity` saveLayer；标签 10 个 `TextPainter` 每帧重排）、**搜索胶囊 BackdropFilter 叠在动态 3D 上**；高 DPR/大窗口会把像素成本放大 2.25–4×；debug 构建会再放大数倍 | ① 去掉无效合成/blur ② 覆盖层渲染与状态解耦（Flow/预排版/缓存）③ 深空烘焙为纹理 ④ 云噪声查表 + 地球/云共享 ⑤ 过绘与早深度治理 ⑥ 像素预算与交互期动态分辨率 ⑦ 静止/减少动效时按需渲染 |

**对上一轮建议的自我复盘（详见 §4）**：去掉 `BackdropFilter`、缓存 `TextPainter`、停止 Pin 层每帧重建这三条方向对，但只有第一条是完整最优解；后两条还应再下层到「状态通知与渲染解耦」，否则只是减轻重建而非消除。「渐进加载」是延迟隐藏（有效但不是根因修复）；真正的根因修复是 **shader 编译规模与 GPU 逐帧程序化计算**，这一点上一轮只说了一半，本计划把它升为主线。

---

## 1. 第一性原理：把地球的成本写成账本

### 1.1 每帧账本

```
T_frame ≈ max(T_ui, T_raster+合成, T_gpu)
T_gpu   ≈ Σ_pass [ 像素数 × overdraw × ALU/pixel(shader) + 纹理带宽 ] + 顶点/实例 + 后处理
```

- **像素数是第一变量**：`物理像素 = 逻辑尺寸 × DPR²`。基准机 1440×900 DPR1 ≈ 1.30 MP；1440×900 @DPR2 或 4K 屏 ≈ 5.2 MP，**成本 4×**。现在只做 `min(devicePixelRatio, 2)` 上限，没有物理像素预算（`globe_scene_engine_view.dart:224-225`）。
- **overdraw 是第二变量**：不透明球先画再被透明层覆盖、全屏深空先画再被地球覆盖，都会为不可见像素付费。
- **ALU/pixel 是第三变量**：`hash31` 的 fbm 噪声链是当前最重的计算，静态/慢变内容每帧重算没有道理。
- **合成与 UI 线程是并行的第四本账**：Flutter 覆盖层的每帧重建、`saveLayer`、`BackdropFilter` 不占 GPU 着色器预算，但占用 UI/raster 线程与额外全帧 pass，会把 17 ms 推过 16.7 ms。

### 1.2 现状的像素级成本估算（源码静态统计，待 Phase 0 用 GPU 计时验证）

噪声结构：`vnoise3` = 8 次 `hash31`；`fbm3` = 4 次 `vnoise3` = **32 次 `hash31`**（每次约 6–8 条标量 ALU）。

| 层（`.fmat`） | 屏幕覆盖 | 每 fragment 的噪声代价 | 是否必须每帧重算 |
|---|---|---|---|
| 深空 `space.fmat` | **全屏**（半径 68 球） | 3×`fbm3` = **96 次 hash31** + 若干 `pow` | **否，静态**：只随相机旋转/太阳参数变 |
| 地球 `earth.fmat` | 球盘（约占屏 30%） | 2×`sampleClouds` = 8×`fbm3` = **256 次 hash31** + 5 次纹理采样 + 极冠 `fbm3`（32） | 云影慢变；且与云层**重复计算同一份云** |
| 云 `cloud.fmat` | 略大于球盘 | `sampleClouds`×2 + `sampleCirrus` = **6–10 次 `fbm3` = 192–320 次 hash31** | 同上；慢漂移（`time * 0.011`） |
| 极光 `aurora.fmat` | 6 条帘幕，小面积 | 3×`fbm3` + 1×`vnoise3` ≈ **104 次 hash31**；`culling: none` 双面 + additive | 有动画，可降频/分层 |
| 大气 ×2 / 环 / 星 / 尘 / 流星 / 国界 | 小面积或少量 ALU | 无/少噪声 | 保持 |

粗估（未计编译器优化）：地球盘内每像素 ≈ 450–576 次 `hash31`，即每帧约 **2 亿次（DPR1）到 8 亿次（DPR2）** 噪声格点哈希，量级在每帧数十亿 ALU 操作。B6 的 `ScenePass 2.885 ms` 是 **CPU 编码计时**，不是 GPU 执行时间；GPU 真实开销目前没有被测过，这是测量缺口而非结论。

### 1.3 加载账本（B6/V0 实测）

| 阶段 | 耗时 |
|---|---:|
| nav → Dart main | 2.97 s |
| static resources | 0.17 s |
| materials + assets | 0.49 s |
| scene build | 0.76 s |
| **first frame** | **94.7 s** |
| 同进程再加载首帧 | 1.1–1.8 s |
| 只开地球首帧（V0） | **12.4 s** |

结论：**94% 以上的等待是首次管线编译**；同进程第二次快是因为 `scene3d` 的 `_pipelineCache`（`scene_encoder.dart:410`，按 shader 身份缓存）与材质 registry（Expando per bundle）已热。管线编译成本随 shader 的指令规模、循环展开（fbm 4 层 × 8 格点哈希）与分支数量增长，Web 侧还要再经 Skia→GLSL→ANGLE/HLSL 翻译。12 个 `.fmat` 程序里，`earth`（345 行）、`cloud`（160 行）、`aurora`（132 行）、`space`（102 行）是最重的四个。

### 1.4 视觉保真的第一性原理

**视觉等价 = 最终像素等价，不是每帧重跑同一段公式。** 保持视觉的优化只有四个杠杆：

1. **把「每帧算」变成「算一次」**：静态内容烘焙（深空）；慢变内容查表/低频更新（云）；同帧内复用（地球与云层共享云密度）。
2. **把「高成本等价实现」换掉**：程序化 `hash` 噪声 → 同值域的纹理查表（voxel/equirect LUT），像素值可做到接近逐位一致。
3. **不给看不见的像素付费**：早深度（先画地球再画深空，让 hidden fragment 被 early-Z 剔除）、层可见性裁剪、过绘排序。
4. **消除无效工作**：重复云采样、每帧 widget 重建、每帧 `TextPainter` 排版、每帧 `saveLayer`、`BackdropFilter`、每帧无意义的 uniform 写入、静止时仍 60 fps 的 ticker。
5. **时序调度**：先出核心画面再补细节（感知延迟）；交互期临时降分辨率、松手恢复（稳态视觉不变）。

### 1.5 涉及领域与各领域专家的第一反应

| 领域 | 专家会先做什么 | 在本项目的落点 |
|---|---|---|
| 实时渲染 / GPU 性能 | 先拿 GPU 时间戳与 pass 分解，看过绘/带宽/ALU 的 roofline；不先改 UI 代码 | Phase 0 GPU 计时；§5 轨道 A（烘焙/查表/早 Z/分辨率） |
| 技术美术 / 着色器工程 | 静态内容烘焙成贴图；噪声改 LUT；合并同帧重复采样；用对拍标量保证像素等价 | §5 轨道 A 的 space/cloud/earth/aurora |
| Flutter 框架 / Flutter Web 引擎 | 区分 UI/raster/GPU 三线程；先确认 release；查 `saveLayer`/`BackdropFilter`/`RepaintBoundary`/`Flow`；确认 CanvasKit 呈现路径与全帧拷贝 | §5 轨道 C（覆盖层 / 合成 / 呈现） |
| 浏览器与 Web 平台 | DPR 与物理像素预算、ANGLE 管线编译特征、软件渲染检测、包体传输 | §5 轨道 D（像素预算 / 回退）与 Phase 0 场景矩阵 |
| 测量与性能工程 | 场景化基准（冷启动/静置/拖动/缩放/交接）、分位数、可复现机器、CI 门禁 | Phase 0 与 Phase 4 |

---

## 2. 现状盘点（已核实的事实）

### 2.1 渲染与加载

- `SceneView(..., warmUp: true)`（`globe_scene_engine_view.dart:253`）：`flutter_scene` 会等 `Scene.warmUp` 把场景用到的全部 pipeline 编完才揭示画面；`warmUp` 支持 `sliceBudget`/`onProgress`（`scene3d/scene.dart:2886`），当前未利用。
- 场景一次性加载并构建全部层（`globe_scene_engine.dart:152-606`）：17 次材质加载 + 5 张纹理 + 星场 JSON + 国界 bin；**极光 6 条帘幕在循环里串行 `await loadFmatMaterial('aurora.fmat')`**（`:500-502`）。
- 12 个 `.fmat` 程序（earth/cloud/atmosphere/atmosphere_inner/aurora/ring/space/stars/dust/guide/meteor/border；coast 与 border 共用），外加引擎 Bloom/FXAA/Resolve/ACES。管线缓存按 shader 身份共享，所以 6 条极光不是一个 6 倍管线数，但程序编译本身很贵。
- 纹理管线本身健康：`buildTextures` 产出带完整 mip 链的压缩 `.fstex`（`scene3d/texture/build_textures.dart`），不需要把 mipmap/KTX2 当作主问题。
- 深空 `space.fmat` 每像素 3×`fbm3`，`space` 是 `opaque` 但 `depth_write: false`、默认 `render_order: 0`；不透明排序规则是 `render_order → pipelineKey → materialKey → geometryKey → … → depth`（`scene3d/scene_encoder.dart:2289`），space 与 earth 同为 0 时**是否先画深空由 pipelineKey 决定**，存在「先画全屏深空再被地球覆盖」的过绘风险（需 Phase 0 实证）。
- 地球 `earth.fmat:206-208` 始终调用两次 `sampleClouds`（云覆盖 + 云影），`uCloudsEnabled` 只是乘法，没做分支跳过；云层 `cloud.fmat` 再算 6–10 个 `fbm3`。**同一份云噪声每帧算两遍**。
- 极光 `culling: none` + additive，正反两面都画。

### 2.2 逐帧 CPU 与合成

- `GlobeController.tick()` 在自动旋转/惯性时**每帧 `notifyListeners()`**（`globe_controller.dart:227-243`）；拖动时每次指针移动也会 `notifyListeners()`（`:174-189`）。
- Pin 层 `_GlobePinLayer`（`explore_map_shell_widgets.dart:56-131`）用 `AnimatedBuilder(animation: controller)`：每帧重投影全部路线、重聚类、重建最多 8 张 `MapPinCard`。每张卡每次 build 调用 `_measure()` 新建并 layout `TextPainter`（2–3 次/卡，`map_pin_card.dart:281-291`），`Opacity` 随朝向透明度每帧新建 saveLayer（`map_pin_card.dart:66`），令外层 `RepaintBoundary` 失效。
- 标签层 `GlobeLabelLayer`（`globe_labels.dart:156-168`）同样 `AnimatedBuilder(controller)`，每次 paint 为 10 个锚点各新建 `TextPainter` 并 layout + 阴影模糊（`:87-111`）；`labels` 每次壳层 build 都是新 Map（`explore_map_shell.dart:684-696, 807`），`shouldRepaint` 恒为真。
- 搜索胶囊 `ExploreSearchCapsule`（`explore_search_capsule.dart:33-35`）：`ImageFilter.blur(sigma 14)` 的 `BackdropFilter` 叠在每帧变化的 3D 上，下层容器本身已 0.9 不透明。
- `globeTimelineStart/Finish`（`globe_timeline.dart:11-19`）每帧调用 `developer.Timeline.startSync/finishSync`，未开探针时也照调（由标签 paint 触发）。
- 引擎每帧：`updateTime` 对 14 个材质写 `time`、为星场/极光/流星新建若干 `Matrix4`/`Vector3`（`globe_scene_engine.dart:792-831`）；`cameraFor` 每帧新建 `PerspectiveCamera` 与向量（`:833-843`）。
- 呈现：默认 `ScenePresentation.flutterCanvas` 比 `domCanvas` 多一次全帧拷贝（B6：17.39/17.2 vs 17.09/16.9 ms）。
- 拖动超过 6 px 时 `ExploreView` 调 `controller.setChromeHidden(true)`（`explore_view.dart:214-228`），触发 `ExploreView` + 壳层一次整树重建（起手一次性 hitch，非每帧）。

### 2.3 生命周期、像素与测量

- `globeShouldTick`（`globe_transition.dart:276-281`）只看 `active && !paused && ready && opacity > 0.001`：只要地球可见就 **60 fps 连续渲染**，即使 `autoRotate=false`（选中路线/减少动效/用户停转）——场景内还有时间驱动的云/极光/星闪动画，所以仍在出帧。`flutter_scene` 已提供 `SceneRenderMode.onDemand` + `requestFrame()`（`scene_view.dart:145-148, 352-357`）未用。
- `GlobeTextureTiers.detectTier()` 只在 `ExploreShell.initState` 取一次（`explore_map_shell.dart:215`），窗口尺寸/DPR/换屏后不重算；tier 不按物理像素预算，只按「平台 + 短边阈值」。
- 无软件渲染（SwiftShader/llvmpipe）探测；无自适应帧时间治理。
- 测量现状：B6 的通过结论来自 headless Chrome、DPR1、1440×900、单机 AMD Vega 8、rAF 间隔；**没有 GPU 执行时间、没有拖动场景、没有高 DPR/4K、没有冷启动逐程序耗时**；JS 堆 95–112 MB 高于 80 MB 预算。
- 已知但本轮不主攻的缺口（沿用主计划）：Bloom 软膝导致白昼泛雾、夜晚无城市灯光晕；4K/2K 同时打包导致移动端资产超 10 MB；Android/iOS 未验证。

### 2.4 已经做对、不要推翻的部分

DPR 上限 2（参考口径）、纹理压缩 + mip 链、实例化广告牌（星/尘）、尘粒轨道移至顶点阶段、Bloom 5 级 mip、暗角并入 `ResolvePass`（省整条全屏 pass）、单引擎实例（切 Tab 不重建）、后台/交接淡出停帧、3D→2D 交接与状态机、L0/L1 契约与数值黄金测试。

---

## 3. 问题清单（含用户未提到的）

| ID | 问题 | 根因 | 对症状的影响 | 优先级 |
|---|---|---|---|---|
| P01 | 深空全屏 3×`fbm3` 每帧重算 | 静态程序化内容未烘焙 | GPU + 编译 + 过绘 | P0 |
| P02 | 地球 + 云层重复算同一份云噪声（每像素 12–18 个 `fbm3`） | 两层 shader 各自实现 `sampleClouds` | GPU 最大单项 + 编译 | P0 |
| P03 | 冷启动 94.7 s 管线编译，`warmUp: true` 阻塞揭幕 | 12 个重 shader 程序一次性编译 | **加载久**（主因） | P0 |
| P04 | 所有层一次性进首帧，无 core-first | 加载/构建串成一条链 | 加载久 | P0 |
| P05 | 未确认实际绘制顺序与 early-Z；`space` `depth_write:false` 且与 earth 同 `render_order` | 排序先按 pipelineKey 再按深度 | hidden overdraw | P0（先测） |
| P06 | 高 DPR/大窗口无物理像素预算（DPR2 即 4× 像素） | 只有 DPR 上限，无像素预算 | **拖动卡**（很可能是你本机卡顿的放大器） | P0 |
| P07 | Pin 层每帧重建 widget 树 + `_measure` 每个 pin + `Opacity` saveLayer | 状态通知直接驱动 widget build | 拖动/旋转卡（UI 线程） | P0 |
| P08 | 标签层每帧 10 个 `TextPainter` layout + 模糊阴影；`labels` Map 每 build 新建 | 同上，且未预排版 | 拖动/旋转卡 | P0 |
| P09 | 搜索胶囊 `BackdropFilter(blur 14)` 叠在动态 3D 上 | 合成层每帧 backdrop 采样 | 拖动卡 | P0 |
| P10 | 极光 6 材质串行 `await` | 循环内 await | 加载（小） | P1 |
| P11 | 极光双面 additive 6 帘幕、大气外球壳覆盖盘外大环 → 透明层填充率高 | 每层都是全盘级半透明 | GPU | P1 |
| P12 | 每帧 `developer.Timeline` 调用、每帧新 `Matrix4`/`Vector3`/`PerspectiveCamera`、14 次 `setFloat` | 热路径未做零分配/门控 | UI/GC | P1 |
| P13 | 拖动起手 `chromeHidden` 触发整页重建 | Provider 状态驱动整页 build | 起手一次性 hitch | P1 |
| P14 | 静止/减少动效仍 60 fps；无 `onDemand` | ticker 门控只看可见性 | 能效/发热/后台 Tab 边缘 | P1 |
| P15 | 窗口/DPR 变化后 tier 不重算 | `detectTier` 仅 `initState` | 换屏/缩放后选错档 | P2 |
| P16 | 无 GPU 计时/拖动场景/高 DPR/软件渲染基准；无 CI 性能门禁 | 测量体系缺位 | 无法判定优化收益与回归 | **P0（先做）** |
| P17 | 无软件渲染/弱 GPU 探测与回退 | 缺环境探测 | 弱机直接卡死 | P2 |
| P18 | JS 堆 95–112 MB 超 80 目标；4K+2K 贴图同打包 | 纹理/对象常驻与打包策略 | 内存/移动包体 | P2 |
| P19 | Web 用 `flutterCanvas` 全帧拷贝（`domCanvas` 略优） | 呈现路径默认值 | GPU/合成（小） | P2 |
| P20 | 调试期可能用 `flutter run -d chrome`（debug）对比参考的 Vite dev | 构建模式不可比 | 观感放大数倍 | 先确认 |

---

## 4. 对上一轮建议的复盘：是不是底层最优解

| 上一轮建议 | 是否底层最优 | 更下层的做法 |
|---|---|---|
| 去掉搜索胶囊 `BackdropFilter` | **是（局部最优）** | 直接删/换实色，零成本，无视觉可感知差异（容器已 0.9 不透明） |
| 标签 `TextPainter` 缓存 | 部分对 | 除了缓存排版结果，更要**切断 `controller` 通知 → widget build**：标签层改为自绘 `CustomPainter`/`Picture`，按相机位姿只重算投影，`RepaintBoundary` 隔离，`labels` Map 稳定化 |
| Pin 层停止每帧重建 | 部分对 | 底层解是 **卡片子树稳定 + 每帧只更新几何**：`Flow` / `FlowDelegate` 或自绘 `RenderObject` 画卡片位置；文本宽度按 label 缓存；透明度不新建 `Opacity`（在 paint 层乘 alpha 或按阈值显隐） |
| `load()` 渐进式揭幕 | **不是根因解，但是必要 UX 解** | 根因是 shader 编译规模（§1.3）。只做渐进不做 shader 简化，会把 95 s 从「骨架等待」变成「后台逐层编译卡顿」；两者必须一起做。另有 `Scene.warmUp(sliceBudget/onProgress)` 可用于分帧编译 |
| 极光 6 材质并行加载 | 正确但**收益小** | 管线按 shader 身份缓存，不是 6 条管线；串行 await 只是省了排队延迟。真正贵的是单条 program 编译 |
| 默认 `domCanvas` | 小优化 | B6 实测仅约 0.3 ms/帧；可作候选默认，但要先回归截图/兼容，不作为主线 |
| 交互期降分辨率 | **兜底，不是首选** | 先消除无效工作（P01/P02/P05/P07/P08/P09）和高 DPR 像素预算；交互期降采样只作为最后一道可开关的保险，且松手即恢复，不改变稳态视觉 |
| 简化最贵 shader | 方向对但不完整 | 不是靠"砍画质"，而是把噪声从每帧 ALU **搬到纹理/烘焙**（等价像素、低成本），并用逐层对拍证明等价 |

**上一轮遗漏的三件更底层的事**：① 没有 GPU 执行时间与过绘证据（只看了 rAF 与 CPU 编码计时）；② 没把深空/云这类静态/慢变内容烘焙或查表；③ 没把高 DPR 的物理像素预算当作一等公民。

---

## 5. 目标方案与批次

> 每批独立可回退、独立验收；每批前后都跑 L0/L1 契约与相关测试，视觉改动批加 L2/全帧 ROI 对拍。括号内为涉及文件。

### Phase 0 — 先测量（1–2 天，所有后续结论的前提）

- **0.1 构建口径确认**：所有基准使用 `flutter build web --release`（或 `flutter run -d chrome --release`），记录浏览器版本、GPU、DPR、窗口物理像素。
- **0.2 GPU 真实分解**：Chrome tracing / DevTools Performance 的 GPU 段或 `FLUTTER_SCENE_PROFILE` + pass 级 GPU 计时；同时抓 rAF、`FrameTiming` build/raster、JS heap。
- **0.3 逐程序编译耗时**：用 `Scene.warmUp(onProgress:)` 或按层开关二分（`?clouds=0…` POC 参数）测每条 `.fmat` 首次编译耗时与首帧时间，验证「earth/cloud/space/aurora 谁是编译大头」。
- **0.4 场景矩阵基准**（新增 `tools/benchmark-globe-scene.mjs` 场景，或新脚本）：
  - 冷启动（全新 Chrome profile）→ 分段：资源 / 场景 / 首帧（core 与全量分开记）
  - 静置自动旋转 10 s
  - 持续拖动 5 s（合成 pointer 事件，记录每帧时长、p50/p95/p99、长任务）
  - 双指/滚轮缩放 + 3D→2D 交接
  - 1440×900@DPR1、1440×900@DPR2、1920×1080@DPR1.5、390×844@DPR3（仿真）
  - 过绘/绘制顺序确认（P05）：确认 space 与 earth 的绘制次序和实际覆盖。
- **0.5 记录模板**：统一表头（日期/构建/机器/DPR/视口/指标/命令），落 `docs/globe-baseline/` 新目录或 `b7/perf-*.md`；本文只引用，不做结论替代。

### Phase 1 — 无视觉风险修复（2–3 天，直接改善拖动与起手）

- **1.1 搜索胶囊去 `BackdropFilter`**（`explore_search_capsule.dart`）：改 `tokens.bgSurface.withValues(alpha: 0.94)` 实色/静态阴影；截图对拍确认无可见差。
- **1.2 覆盖层重构**：
  - `GlobeController` 通知分级：相机位姿用独立 `ValueNotifier`/`Listenable`；引擎 `cameraBuilder` 直接读；**停止让每帧 tick 驱动 widget build**。
  - `_GlobePinLayer` → `Flow`（或自绘 `RenderObject`）：卡片子树按 routeId 稳定，每帧只更新 delegate 位置/可见性；`_measure()` 结果按 `(label, style, scaler)` 缓存；去掉逐帧新 `Opacity`（改为仅在阈值内绘制 alpha，或用固定透明色/裁剪）。
  - `GlobeLabelLayer`：按文本缓存 `TextPainter`/预烘 `ui.Picture`；每帧只投影与画 alpha；`labels` Map 在壳层按 l10n 缓存（`_labelTexts` memo）；外置 `RepaintBoundary`。
  - `globeTimelineStart/Finish`：未开 `GlobeTimingProbe` 且非 debug 时短路。
- **1.3 加载管线并行化**（`globe_scene_engine.dart`）：极光 6 材质 `Future.wait`；材质/纹理/星场/国界全部并发（当前已是两批并发，合并为一批）。
- **1.4 拖动起手 hitch**（`explore_view.dart`）：`setChromeHidden` 不再驱动整个 `ExploreView` build（把控件层拆成独立 `Consumer`/`ValueListenableBuilder`，或 `chromeHidden` 只通知控件子树）。
- **1.5 热路径零分配**（`globe_scene_engine.dart`）：复用 `PerspectiveCamera`/`Matrix4`/`Vector3`；`updateTime` 只在时间变化时写；`_eulerXyz` 预计算极光静态倾斜；避免每帧 `Vec3` 临时对象。
- **1.6 交互期/静止能效（与产品确认后）**：`animate` 门控接入 `SceneRenderMode.onDemand`：`autoRotate=false` 且无手势时停帧、交互 `requestFrame()`；`reduceMotion` 时冻结时间（`frozenTime`）并停帧。需要确认「减少动效下云/极光是否允许静止」。

**验收**：拖动场景 p95 ≤ 16.7 ms（1440×900 DPR1）；UI build 时间可测下降；L0/L1 与相关测试通过；截图无视觉差。

### Phase 2 — 根因治理：着色器与 GPU（3–5 天，直接改善加载与 GPU 宽容度）

- **2.1 深空烘焙（P01）**：把 `space.fmat` 的程序化结果烘焙为 cubemap/equirect 纹理（离线资产或首次加载时离屏烘一次，之后每帧 1 次采样）；保留太阳日冕/圆盘的少量动态项在轻量 shader 中叠加。视觉判据：对 default/sunrise/sunset/polarNight 四预设逐层 L2 标量 + 全帧 ROI 对比，ΔE/亮度在既有容差内。收益：删掉全屏 96 hash/px + 最重程序之一的编译。
- **2.2 噪声纹理化 + 共享云密度（P02）**：
  - 方案 A（低风险）：用 3D/2D LUT 纹理存 `hash31` 格点值，shader 内做光滑插值（同值域、可逐位近等）；`fbm3` 每层从 8 次哈希降为 1 次采样。
  - 方案 B（更彻底）：把 `sampleClouds`/`sampleCirrus` 烘焙成高分辨率 equirect 云图（离线或启动时），运行期只做漂移 UV + 少量细节；地球云影与云层共享同一张图（消除重复 8×`fbm3`）。
  - 无论 A/B：给 `earth.fmat` 的 `sampleClouds` 加 `if (uCloudsEnabled > 0.5)` 分支，关云时不再白算；去掉重复采样（云影复用云层结果/低阶近似，对拍确认）。
  - 预期：这是**同时降低 GPU 时间与编译时间**的最大单项（云 + 地球合计占地球盘内绝大多数噪声）。
- **2.3 过绘与早深度（P05/P11）**：
  - 依据 Phase 0 结论调整不透明顺序（earth 先画、space 后画且无 discard，靠 early-Z 剔除地球覆盖区）；确认 `depth_write`/`depth_test` 语义符合预期。
  - 极光 `culling` 评估背面剔除（先确认参考是否 DoubleSide 视觉一致）；不可见帘幕按视角/光照裁剪；外大气球壳是否需要全盘覆盖评估。
- **2.4 core-first 渐进揭幕（P04，已实现，见 §12.4）**：`load()` 拆两段：先构建 earth/cloud/atmo/space + Bloom/ACES → 揭幕（`onFirstFrame`）；aurora/ring/dust/stars/meteor/borders 在后续空闲帧加载与屏幕外预热帧分片编译（`sliceBudget`），避免长任务。目标：可见地球时间从 ~95 s 降到接近「只开地球」档（基准机 12.4 s，经 2.1/2.2 简化后应更低）。
- **2.5 呈现路径（P19）**：评估 Web 默认 `EXPLORE_GLOBE_PRESENTATION=dom`；跑截图/golden/交接回归后再切默认。
- **2.6 加载 UX 与预热**：壳层骨架态显示进度/阶段；评估应用启动后空闲预热（注意不增加首屏加载、不违反单实例）。

**验收**：同环境新进程 core 首帧目标 ≤ 5 s（底线 ≤ 10 s）；全层就绪 ≤ 20 s；稳态拖动 p95 ≤ 16.7 ms（DPR1）；视觉对拍无回归；`--skip-builds` 与 globe 测试通过。

### Phase 3 — 像素预算、自适应与回退（2–3 天）

- **3.1 物理像素预算（P06）**：`renderScale = min(1, sqrt(pixelBudget / physicalPixels))`，`pixelRatio = min(dpr, 2) * renderScale`；预算默认按现有基准机可承受的像素量（Phase 0 定），超预算才降采样（4K/高 DPR 屏收益 2–4×），普通 1440×900@1 不降。
- **3.2 交互期动态分辨率**：开始拖动/缩放时把内部比例降到 0.75（或关闭 FXAA），停手 150–250 ms 恢复原分辨率；稳态视觉不变。需产品/设计确认该瞬时降级可接受。
- **3.3 自适应质量控制器**：滑动窗口帧时间 + 迟滞，降级顺序固定（FXAA → renderScale → 非核心层降频/隐藏 → 纹理 tier），禁止来回抖动；记录降级事件便于排查。
- **3.4 环境探测与回退（P17）**：探测无 WebGL2/软件渲染/极低帧率 → DPR1 + low tier，或直接退 2D（复用现有 `_handleGlobeError` 退化路径）；不新增视觉分支。
- **3.5 tier 随视口更新（P15）**：窗口/DPR 变化时重算 `resolveTierForViewport`（注意重建引擎会重新编译管线——借助 `_pipelineCache` 同进程复用，先验证）。

**验收**：1440×900@DPR2 场景 p95 回到 16.7 ms 或按预算命中；DPR1 无画质变化；降级事件可观测。

### Phase 4 — 收口与回归（1–2 天）

- 全矩阵基准复跑（Phase 0 的场景表）；更新 `docs/globe-baseline/` 报告；更新 `lib/features/explore/globe/README.md`、`explore/README.md`、`docs/explore-globe-style-spec.md`（如有视觉近似项）、`docs/globe-assets.md`（如新增烘焙资产）、本文件状态。
- 把基准脚本接入可重复执行（nightly/手动门禁），避免再退化。
- 与主计划 B7 合并做最终对拍。

---

## 6. 预期收益/代价表（估算，Phase 0 校准）

| 方案 | 症状 | 预期收益 | 视觉影响 | 工作量 | 风险 |
|---|---|---|---|---|---|
| 0 测量基建 | 全部 | 让后续每项可验证 | 无 | S | 低 |
| 1.1 去 BackdropFilter | 拖动 | UI/合成线程减负 | 无（可截图确认） | S | 低 |
| 1.2 覆盖层解耦（Flow/预排版） | 拖动 | UI build 每帧从「重建整树+排版」降到「只改位置」 | 无 | M | 中（命中/语义/可访问性回归） |
| 1.3 并行加载 | 加载 | 小（百 ms 级） | 无 | S | 低 |
| 1.5 零分配/门控 | 拖动/UI | 中（GC 抖动下降） | 无 | S | 低 |
| 2.1 深空烘焙 | 拖动+加载 | 大：删全屏重 ALU + 一个重程序编译 | 近似（同参烘焙，ΔE 可控） | M | 中 |
| 2.2 噪声 LUT + 共享云 | 拖动+加载 | **最大**：GPU 峰值与编译同时大降 | 近似（对拍证明） | L | 中高（需逐层对拍） |
| 2.3 早 Z/过绘 | 拖动 | 中（取决于当前顺序，可能立省全屏深空 70%） | 无 | S | 低 |
| 2.4 core-first | 加载 | **大**：感知首帧从 95 s 到个位数/十几秒 | 无（只是时序） | M | 中（后台编译卡顿） |
| 2.5 domCanvas | 拖动 | 小（~0.3 ms） | 无 | S | 低（兼容回归） |
| 3.1 像素预算 | 拖动（高 DPR） | 大（2–4× 像素） | 仅超预算时轻微降采样 | M | 中 |
| 3.2 交互期动态分辨率 | 拖动 | 中 | 交互瞬时轻微（松手恢复） | M | 中（需确认） |
| 3.3 自适应/3.4 回退 | 全场景 | 兜底可用性 | 极端设备才触发 | M | 中 |

---

## 7. 验收口径（量化）

> 口径沿用主计划 §2 的分层方法；下列为 Phase 目标，最终数值以 Phase 0 同环境复测为准。

| 指标 | 现状（B6，headless Chrome/DPR1/Vega 8） | 目标 |
|---|---|---|
| 冷启动新进程 · core 可见 | 94.7 s（全量） | ≤ 5 s（底线 ≤ 10 s） |
| 冷启动新进程 · 全层就绪 | 94.7 s | ≤ 20 s（分帧背景补齐） |
| 同进程热启动首帧 | 1.1–1.8 s | 保持 ≤ 1 s |
| 稳态自动旋转 p95 | 17.2 ms | ≤ 16.7 ms |
| 持续拖动 p95 / p99 | 未测（预计 >17.2） | ≤ 16.7 / ≤ 33 ms |
| 1440×900@DPR2 拖动 p95 | 未测（成本约 4×） | ≤ 16.7 ms（含像素预算） |
| UI 线程 build（拖动帧） | 未测 | ≤ 2 ms/帧 |
| 静止（无自动旋转且非减少动效） | 60 fps 连续 | 按需渲染：0～低帧率（按确认口径） |
| JS 堆 | 95–112 MB | ≤ 80 MB（或记录原因） |
| 视觉 | L0/L1 通过；L2 既有标量 | 不新增放宽；近似项逐层给出 ΔE/亮度/ROI 证据 |
| 移动端 | 未验证 | 沿用实现；真机到位后补测（不阻塞 Web 批次） |

> **Phase 4 复跑口径（2026-12-31，同机同浏览器；见 §12.9）**：冷启动首帧 5 827 ms（底线内、目标 5 s 未到）；
> POC 4 视口 × idle/drag/wheel 全部 p95 ≤ 17.02 ms / p99 ≤ 33.44 ms；**产品壳层** DPR1 稳态 33 ms p95（未达 16.7）、
> DPR2 因自适应质量误降级最终退 2D（回归，待修）；JS 堆 93–197 MB（未达 80 MB）；视觉对拍无回归（vs B6 整帧 mean|Δ| ≤0.14/255）。

---

## 8. 风险、回滚与边界

- **视觉风险**：烘焙/查表/半分辨率每一项都可能引入细微差异；逐项以 L2 标量 + 里程碑全帧 ROI 验证；不达标不合并；每项可用开关（`EXPLORE_GLOBE_*`）回退。
- **后台编译卡顿**：core-first 后台编译非核心层可能造成首帧后一次性卡顿；用 `sliceBudget`/空闲帧 + 逐层 `prepare`，并记录相邻帧最大耗时。
- **依赖风险**：`flutter_scene 0.25.1` / `scene3d 0.25.0` pre-1.0，锁定版本，仍经适配层 `globe_scene_engine.dart` 隔离；不 fork，除非 Phase 0 证明必须（届时立 ADR）。
- **测量偏差**：headless 与真实有头 Chrome、不同 GPU/显示器 DPR 差异大；必须用用户机器口径复测（至少：实际窗口物理像素 + release）。
- **范围外**：不重开路线 A；不改 Web `web/`（只跟随数据）；不默认关闭 Bloom/降纹理；不给地球加新功能。

---

## 9. 待确认决策（按推荐默认写，未回复前按默认推进）

1. **视觉近似容差**：允许「同参烘焙/纹理查表」的像素级近似（在既有 L2 容差内）吗？默认：允许，逐层提供对拍证据。
2. **交互期动态分辨率**：拖动时临时降内部比例、松手恢复，可接受吗？默认：允许（仅交互期，不改稳态视觉）。
3. **静止减帧**：`reduceMotion`/手动停转时冻结时间动画并停帧，可接受吗？默认：允许，按系统「减少动效」设置触发。
4. **是否允许 fork/patch `scene3d`**（如 Bloom 软膝）？默认：不 fork，仅应用层；必要时单独立 ADR。
5. **范围**：本轮以 Web 验收为主，移动端同实现后补真机，是否同意？默认：同意。

---

## 10. 文件地图（预计改动）

| 文件 | 批次 | 变更 |
|---|---|---|
| `focustrail_flutter/lib/features/explore/globe/globe_scene_engine.dart` | 1.3/1.5/2.1–2.4 | 并发加载、core-first 拆分、零分配、深空/云材质切换 |
| `focustrail_flutter/lib/features/explore/globe/globe_scene_engine_view.dart` | 1.6/2.4/3.1 | `warmUp`/渐进、`onDemand`、像素预算 renderScale |
| `focustrail_flutter/assets/globe/materials/{space,earth,cloud,aurora}.fmat` | 2.1–2.3 | 烘焙采样/查表/分支跳过/剔除/顺序 |
| `focustrail_flutter/lib/features/explore/globe/explore_map_shell_widgets.dart`、`lib/shared/map/map_pin_card.dart` | 1.2 | Pin 层 Flow/缓存/去逐帧 Opacity |
| `focustrail_flutter/lib/features/explore/globe/globe_labels.dart`、`explore_map_shell.dart` | 1.2 | 标签预排版/Map 缓存/通知解耦 |
| `focustrail_flutter/lib/features/explore/ui/widgets/explore_search_capsule.dart` | 1.1 | 去 BackdropFilter |
| `focustrail_flutter/lib/features/explore/ui/explore_view.dart` | 1.4 | chromeHidden 局部重建 |
| `focustrail_flutter/lib/features/explore/globe/globe_controller.dart`、`globe_transition.dart`、`globe_timeline.dart`、`globe_texture_tier.dart` | 1.2/1.6/3.5 | 通知分级、tick 门控、timeline 短路、视口重算 tier |
| `focustrail_flutter/hook/build.dart`、`assets/globe/*`、`tools/bake_*` | 2.1/2.2 | 烘焙资产/构建（如需） |
| `tools/benchmark-globe-scene.mjs`、`tools/measure-globe-coldstart.mjs` 及新基准脚本 | Phase 0/4 | 场景矩阵、GPU 计时、门禁 |
| `focustrail_flutter/test/features/explore/globe_*` | 各批 | 契约/黄金/单元测试更新 |
| `docs/globe-baseline/*`、`docs/globe-assets.md`、`lib/features/explore/globe/README.md` | Phase 4 | 基线与文档同步 |

---

## 11. 参考资料

- [explore-globe-visual-parity-and-performance-plan.md](explore-globe-visual-parity-and-performance-plan.md)（主计划 B0–B7、性能预算与视觉契约）
- [globe-baseline/b6/report.md](globe-baseline/b6/report.md)（当前性能基线、呈现方式对比、冷启动）
- [globe-baseline/v0/report.md](globe-baseline/v0/report.md)（验证契约、首帧分段、只开地球 12.4 s）
- [globe-baseline/b5/report.md](globe-baseline/b5/report.md)（手势/标签/首帧门控）
- [globe-assets.md](globe-assets.md)（纹理/星场/国界资产与许可）
- [explore-globe-style-spec.md](explore-globe-style-spec.md)（视觉规范）
- `focustrail_flutter/lib/features/explore/globe/README.md`（模块职责与开关）
- 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（`src/components/GlobeViewport.tsx`、`src/globe/shaders.ts`）

---

## 12. 执行记录（2026-12-31）

> 详细数据与复现命令见 [globe-baseline/b7/report.md](globe-baseline/b7/report.md)。

### 12.1 Phase 0（部分完成）

- **口径确认（0.1）**：全部基准走 `flutter build web --release`（POC 入口 `lib/dev/globe_scene_poc_main.dart`）；环境 HeadlessChrome **159** / ANGLE D3D11 / Vega 8。**注意 Chrome 已从 B6 的 143 升级**，B6 的绝对帧时间不可直接相减，归因一律用同进程同页的变体对比。
- **交互矩阵（0.4，新脚本）**：`tools/benchmark-globe-interaction.mjs` 支持 `idle` / `drag` / `wheel` × 视口×DPR。已跑 1440×900@1、@2：拖动与静置同档（avg 17.6–18.7 ms），@DPR2 未出现 4× 成本（瓶颈是每帧固定成本，不是像素填充）。
- **逐层稳态归因**：`noClouds` 与 `noSpace` **各自**都能把 p99 从 33.5 ms 拉回 17.1 ms；`noAurora`/`noBloom` 只把 p95 拉回 17.0。⇒ 云层与深空是 GPU 的两个同等量级元凶。
- **逐层编译归因（0.3，用 POC 查询参数）**：冷启动首帧 default 98.4 s；`?clouds=0` **14.2 s**（云 ≈ 84 s）；`?aurora=0` 92.2 s（极光 ≈ 6 s）；`?space=0` 98.9 s（深空 ≈ 0）。资源/材质/场景构建仍 < 1 s；同进程二次加载首帧 1.26 s。
- **修正**：§1.3 推测「earth/cloud/aurora/space 四个都重」不成立——**冷启动编译几乎全是 `cloud.fmat`**。
- **未完成**：GPU 真实时间戳分解（0.2）、产品壳层（带覆盖层）拖动测量、1440×900@DPR2 以外的视口矩阵。

### 12.2 Phase 1（已完成，无视觉风险项）

1.1 搜索胶囊去 `BackdropFilter`；1.2 `GlobeController.pose` 通知分级 + 标签 `TextPainter` 缓存 + Pin 卡子树按 routeId 复用 + `globeTimeline` 非 debug 短路 + `_labelTexts` memo；1.3 材质/纹理/星场/国界/极光一次并发；1.4 `chromeHidden` 改独立 `ValueNotifier`（底栏与地图 section 各自监听）；1.5 `cameraFor`/`updateTime` 复用对象、太阳只在变化时写入；1.6 产品壳层接 `SceneRenderMode.onDemand`（`EXPLORE_GLOBE_ON_DEMAND=false` 可回退）+ 减少动效 `frozenTime: 0`。

验证：`globe_perf_phase1_test.dart`（新增 13 例）+ 既有 globe/explore 共 73 例通过；`flutter analyze` 0 issue；POC release 构建通过。

### 12.3 Phase 2 优先级按证据调整

| 原顺序 | 证据 | 调整后 |
|---|---|---|
| 2.1 深空烘焙 → 2.2 云噪声 | 深空：GPU 大、编译≈0；云：**GPU 大 + 编译 85%** | **2.2 云层先行**（分支跳过 + 云影复用 + 查表/降阶；同时拆掉冷启动大头），再 2.1 深空烘焙 |
| 2.3 早 Z | 未测（P05 仍待 Phase 0 实证） | 保留，先补绘制顺序实证 |
| 2.4 core-first | 编译 85% 在云层 | 与 2.2 联动：云简化后 core-first 的目标（≤5 s）才可达 |

### 12.4 Phase 2.4 — core-first 渐进揭幕（已实现，默认开）

- **引擎两段**（`globe_scene_engine.dart`）：`loadCore` 只加载并构建核心层（earth/cloud/atmosphere/atmosphere_inner/space + 5 张地球贴图；`SceneView.warmUp` 只编译这批管线即揭幕）；`loadDeferred` 加载其余层（aurora×6/ring/stars/dust/guide×3/meteor×4/border×2 + 星场 JSON + 国界 bin）。资源清单为公开常量 `kGlobeCoreMaterialAssets` / `kGlobeDeferredMaterialAssets`；一次性 `load()` 保留（核心 + 延后全量，回退路径）。
- **延后层不摊进可见帧**：先 `scene.warmUp(<RenderView>[RenderView(camera: …)], includeOffscreen: true, extraNodes: [deferredRoot], sliceBudget: 8ms)` 在屏幕外预热帧分片编译（`includeOffscreen` 避免高纬极光等视锥外几何被剔除而漏编译），再 `scene.add(deferredRoot)`。
- **时序**（`globe_scene_engine_view.dart`）：核心层就绪（`onLoaded`）→ `SceneView(warmUp: true)` 揭幕 → 首个 `onTick`（`onFirstFrame`）→ post-frame 启动 `loadDeferred` → 完成或失败都回调 `onLayersReady`（失败只记日志、不拖垮核心画面）。`dispose`/换档后的旧任务由 `_loadGeneration` 与引擎 `_disposed` 拦截。
- **回退开关**：`--dart-define=EXPLORE_GLOBE_PROGRESSIVE=false` 走原全量 `load()`；POC 增加 `?progressive=0` 对照。
- **POC 口径**：`"ready":true` 改在 `onLayersReady` 打印（全层就绪才置 `window.__globePoc.ready`），避免截图/基准在其余层补齐前抓帧；`first-frame` 仍是核心揭幕时刻。`tools/measure-globe-coldstart.mjs` 增加阶段 `deferred-materials` / `deferred-assets` / `deferred-ready` / `layers-ready`。
- **验证**：`test/features/explore/globe_perf_phase2_test.dart`（13 例）+ 既有 globe 相关 55 例通过；`dart analyze` 0 issue。
- **未完成/待验证**：按 §12.3 证据，`cloud.fmat` 仍属核心层（约占冷启动编译 85%），所以 2.4 单独落地不会显著降低核心首帧，「≤ 5 s」目标仍要等 2.2 云层简化（**2.2 已落地，见 §12.5；实测首帧 7.4 s**）；加载态阶段进度 UI（`onWarmUpProgress`/`onProgress`）未做，仍是骨架屏。

### 12.5 Phase 2.2 — 云层着色器简化 / 烘焙查表（已完成并验证，默认开）

- **做法（方案 B + 分支跳过）**：把 `cloud.fmat` / `earth.fmat` 里的 `sampleClouds`（4×`fbm3`）与 `sampleCirrus`（2×`fbm3`）离线烘成一张 2048×1024 等距柱状云图 `assets/globe/cloud_field_2k.png`（R=cumulus、G=cirrus，`TextureContent.data` 线性数据，403 KB），烘焙脚本 `tools/bake_globe_cloud_field.py`（numpy 逐项复算 GLSL `hash31`/`vnoise3`/`fbm3` 的 float32 结果，坐标系同 earth 的 `eqUv`）。运行期每层 1 次纹理采样：`cloud.fmat` 3 次（cumulus/cirrus/towardSun），`earth.fmat` 2 次（云影 + 云层覆盖，共用同一张图），并加 `if (uCloudsEnabled > 0.5)` 分支让关云时整段跳过。
- **漂移**：原 3D 噪声域平移（cumulus `(0.011,0,0.0042)`、cirrus `(0.018,0,-0.006)`）折算为等距柱状图经度滚动（`CUMULUS_UV_DRIFT=0.00070`、`CIRRUS_UV_DRIFT=0.00069`，按 `|drift|/noiseScale` 换算 rad/s）；`earth.fmat` 与 `cloud.fmat` 用同一常数，云影与云层不撕裂。冻结时刻 `t=0`（6 组预设的时间）与程序化逐位同源。
- **回退**：`assets/globe/materials/earth_procedural.fmat` / `cloud_procedural.fmat` 保留原程序化噪声；`--dart-define=EXPLORE_GLOBE_CLOUD_MAP=false` 或 POC `?cloudmap=0` 切回（同构建 A/B 对照已做）。
- **数值等价（离线）**：2048×1024 + 8bit + 双线性 vs 程序化精确值，2 万随机方向：cumulus |Δ| mean 0.00016 / p95 0.00112 / max 0.00596；cirrus 0.00020 / 0.00133 / 0.00904（`python tools/bake_globe_cloud_field.py --no-write` 可复现）。
- **视觉对拍（同构建、同机、HeadlessChrome 159 / ANGLE D3D11 / Vega 8）**：`?cloudmap=1` vs `?cloudmap=0`，`docs/globe-baseline/b7/cloudmap-ab/{map,procedural}/`：
  - `default_desktop_1440x900`：整帧 mean |Δ| 0.065/255，变化像素 6.67%（变化处均值 2.06，最大 58 出现在 1 个云边缘像素）；`polarNight`：变化像素 0.55%，最大 24。
  - 放大 8× 差分图只剩云边界细线（烘焙图双线性过滤 vs 逐像素程序化），云的位置/形态/颜色无可见偏移，无缺层。
- **性能（同构建 A/B）**：
  - 冷启动首帧：程序化 **108 198 ms** → 云图 **7 375 ms**（`docs/globe-baseline/b7/coldstart-cloudmap.json`，全新 profile、`measure-globe-coldstart.mjs`）；同次 `layers-ready` 7 798 ms（程序化 111 376 ms）。2.4 core-first 已同时生效（`first-frame` 后 `deferred-ready` ≈ 2.2 s 补齐其余层）。
  - 稳态 rAF（POC，1440×900@DPR1，5 s）：idle avg 17.18 / p95 17.10 / p99 33.40 ms（§12.1 旧构建 default 18.02 / 33.30 / 33.50）；drag avg 18.05 / p95 33.20 / p99 50.00 ms（单次 5 s，p99 有抖动）。idle p95 回到无云档位，与 `noClouds` 归因一致。
- **验证**：`test/features/explore/globe_cloud_map_test.dart`（9 例）+ 既有 globe 相关测试通过；`dart analyze` 0 issue；`flutter build web --release -t lib/dev/globe_scene_poc_main.dart` 通过（174 s）。
- **未完成/注意**：核心首帧 7.4 s 已进 §7 底线（≤10 s）但未到目标（≤5 s）；拖动的 p99 仍未达标（33→50 ms 单次波动，需多轮取中位）；2.1 深空烘焙、2.3 早 Z/过绘未做；移动端真机未验证；动画里的云漂移是「经度滚动」近似（`t≠0` 时与程序化 3D 漂移不是逐像素一致，预设 `t=0` 已对拍）。

### 12.6 Phase 2 收尾（2026-12-31，2.3 / 2.1 / 2.5 / 2.6）

- **2.3 过绘与早深度（已完成）**：`space.fmat` / `space_procedural.fmat` 加 `render_order: 1`，地球保持默认 `0`；两者都留在 opaque 队列（先于所有透明层），地球先画并写深度，深空片元由 early-Z 剔除（`depth_test: less_equal`，无 `discard`）。
  - 极光 `culling: none` **保留评估结论**：`aurora.fmat` 用 `abs(dot(GetWorldNormal(), V))` 做两面一致的观感（对照参考为 DoubleSide），背面在球体边缘可见，无 A/B 证据前不删；外大气球壳的全盘覆盖同样保留（属大气径向渐变的一部分）。
  - 效果（同构建同机 POC，1440×900@DPR1，`benchmark-globe-interaction.mjs`）：idle avg 16.72 / p95 16.80 / p99 17.10 ms；drag avg 16.72 / p95 16.80 / p99 17.00 ms（§12.5：idle 17.18/17.10/33.40，drag 18.05/33.20/50.00）。`spacemap=0` 对照（程序化深空 + 同 `render_order` + dom）同样是 idle 16.72/16.80/17.10、drag 16.72/16.90/17.00 ⇒ 收益来自 **2.3 早 Z 顺序**。数据 `b7/perf/interaction-spacemap*.json`。drag p95 16.80 仍略高于 16.7（约 1 帧内抖动）。
- **2.1 深空烘焙（已完成并验证，默认开）**：`tools/bake_globe_space_field.py` 把静态部分（星云带 + 银河 + 核球，3×`fbm3`）烘成 `assets/globe/space_field_1k.png`（1024×512 RGB，sRGB 编码的线性色 ×16，`TextureContent.color`，184 KB）；`space.fmat` 运行期 1 次采样 + sRGB 解码 /16，太阳日冕/圆盘仍按 `sun_dir` 解析叠加。原程序化材质保留为 `space_procedural.fmat`（材质名 `SpaceCinematicProcedural`），`--dart-define=EXPLORE_GLOBE_SPACE_MAP=false` 或 POC `?spacemap=0` 回退。
  - 离线数值等价（2 万随机方向 vs 程序化）：8bit + 双线性 |Δ| mean 0.000027 / p95 0.000068 / max 0.000463（静态色最大 0.0594）。
  - 视觉 A/B（同构建、同机、HeadlessChrome 159 / ANGLE D3D11 / Vega 8）：`b7/spacemap-ab/{map,procedural}/` + `diff_*_x8.png`；default 整帧 mean|Δ| 0.071/255、>1/255 像素 0.019%、max 34（单像素）；sunrise 0.092 / 0.313% / 45；polarNight 0.060 / 0.022% / 22；画面无缺层/错位。
  - 性能：稳态 `?spacemap=1` 与 `?spacemap=0` 帧时间相同（见上）——2.3 early-Z 已把全屏深空成本剔除，深空冷启动编译本就 ≈0（§12.1）；收益变为可见天空区域 96 次 hash → 1 次采样（高 DPR/大屏余量）与程序更短，不再改变首帧指标。
  - 验证：`test/features/explore/globe_space_map_test.dart`（新增）+ 既有 2.2/2.4/Phase 1 测试通过；`dart analyze lib test/features/explore` 0 issue；POC release 构建通过（232.5 s）。
- **2.5 呈现路径（已完成）**：`EXPLORE_GLOBE_PRESENTATION` 默认改为 `dom`（`ScenePresentation.domCanvas`），`=flutter` 可回退；上述 POC 截图与基准均在默认 dom 下跑通、画面正常。`globe_b5_integration_test.dart` 契约已同步。
- **2.6 加载 UX 与预热（部分完成）**：
  - 骨架态显示阶段文案 + 确定进度：`GlobeSkeleton(progress, label)`；`GlobeSceneEngineView` 接 `SceneView.onWarmUpProgress`（`WarmUpProgress.fraction`）与 `loadingLabelBuilder`；产品壳层按 l10n 传「正在准备地球… / 正在编译场景…」（4 语言 ARB + 伪语言 + `gen-l10n`）。
  - 「应用启动后空闲预热」**评估后不做**：预热需常驻独立 WebGL 上下文与 3D 资源（JS 堆已 95–110 MB 高于 80 MB 目标），并与首屏抢 GPU/内存；当前核心首帧 6.2–7.4 s，收益不抵成本。留到 Phase 3 像素预算/内存治理后再评估。

### 12.7 Phase 0 补测：P05 绘制顺序实证 + 产品壳层基线（2026-12-31）

- **P05 绘制顺序 / early-Z 实证（已完成）**：新增 POC 诊断参数 `?spacefirst=1`（`GlobeSceneEngine.setSpaceRenderOrder(-1)`，只改 `FmatMaterial.renderOrder`，默认 `space.fmat` 的 `render_order: 1` 仍为地球先画）。同为 1440×900@DPR2（像素受限区，5 s，`benchmark-globe-interaction.mjs`）：

| 变体（spacemap / 顺序） | idle avg / p95 / p99 | drag avg / p95 / p99 | 数据 |
|---|---|---|---:|
| 烘焙 + 地球先（默认） | 21.62 / 49.90 / 50.20 | 20.56 / 49.90 / 50.30 | `b7/perf/default-dpr2.json` |
| 程序化 + 地球先 | 27.47 / 50.70 / 66.80 | 27.03 / 66.50 / 67.00 | `b7/perf/proc-order-dpr2.json` |
| 程序化 + 深空先（旧顺序） | 30.40 / 67.70 / 83.50 | 28.88 / 66.70 / 67.10 | `b7/perf/p05-proc-first-dpr2.json` |
| 烘焙 + 深空先 | 21.53 / 49.90 / 50.30 | 20.24 / 49.90 / 50.10 | `b7/perf/map-first-dpr2.json` |

  - 结论：① 顺序翻转只影响程序化路径（p95 50.7→67.7、p99 66.8→83.5），证明 opaque 排序确实按 `render_order` 升序、地球先画后 early-Z 剔除了深空被遮挡片元；② 烘焙后两条顺序都没差别（p95 49.9），说明 2.1 把「顺序不对」的退化也兜住了；③ 1440×900@DPR1 所有变体都 ~16.7 ms（vsync 之内），所以 DPR1 不能用帧时间区分顺序（`b7/perf/p05-space-first.json`、`p05-procedural-space-first.json` 为 DPR1 对照）。
- **产品壳层基线（已完成，补齐 0.4）**：新增 `tools/benchmark-globe-shell.mjs`，进 `lib/main.dart` release 构建 → 引导页「跳过」→ 底栏进探索 → 确认 3D 地球 + Pin/标签/搜索胶囊（截图 `b7/shell-baseline/*_entry.png`）后测 idle/drag/wheel。口径：**干净 release 包、`--no-probe`**（A7_PROBE 包会因每帧写 `window.__a7` 放大帧时间：同机 @DPR1 drag p95 50.1 → 干净包 33.4，探针版数据仅存 `shell-interaction-probe.json` 作对照），HeadlessChrome 159 / ANGLE D3D11 / Vega 8，5 s/场景。

| 视口 | idle avg/p95/p99 | drag avg/p95/p99 | wheel avg/p95/p99 | JS 堆（场景后） |
|---|---:|---:|---:|---:|
| 1440×900@1 | 23.23 / 33.40 / 33.50 | 22.80 / 33.40 / 33.50（max 83.3） | 22.47 / 33.40 / 50.00 | 126–180 MB |
| 1440×900@2 | 26.08 / 33.50 / 33.50 | 33.12 / 50.20 / 66.80 | 27.87 / 49.80 / 50.10 | 154–175 MB |
| 1920×1080@1.5 | 25.34 / 33.40 / 33.50 | 38.89 / 66.70 / 83.30 | 29.96 / 50.10 / 50.80 | 146–169 MB |
| 390×844@3 | 30.78 / 49.90 / 50.30 | 40.46 / 80.80 / 100.10 | 32.37 / 50.10 / 50.40 | 149–165 MB |

  - 数据 `b7/perf/shell-interaction.json`。与 POC（@DPR1 drag 16.72/16.80/17.00）对比：**真实壳层 @DPR1 仍在 33.4 ms（约 2 帧）档**，覆盖层（Pin/标签/搜索胶囊）+ 完整 App UI 线程是 POC 没覆盖的部分；DPR2/大屏/移动 DPR3 更差（p95 50–81 ms）。→ Phase 3 的 3.1 像素预算与 3.2/3.3 需要按此基线定预算，且 UI 线程/覆盖层仍有优化空间（Phase 1 的 POC 收益未在壳层兑现）。
  - 视口与 DPR 矩阵同时补齐（0.4 的剩余视口）；`benchmark-globe-shell.mjs` 每个视口用独立浏览器上下文（干净 localStorage，固定走一次引导页，避免重复点「跳过」进设置页）。

### 12.8 Phase 3 — 像素预算、自适应与回退（已完成并验证，默认开）

- **3.1 物理像素预算（P06）**：新增 `globe_pixel_budget.dart`：`globeRenderPixelRatio = min(dpr, dprCap) × min(1, sqrt(pixelBudget / (w·h·pr²))) × qualityScale × interactionScale`，只缩放 3D 内部渲染目标（标签/Pin 仍按设备 DPR 绘制）。默认预算 `kExploreGlobePixelBudget = 2.6 MP`（1440×900@DPR1 1.30 MP 的 2 倍，Phase 0 基线）；`--dart-define=EXPLORE_GLOBE_PIXEL_BUDGET=0` 关闭。结果：1440×900@DPR1 与 390×844@DPR3（DPR 上限 2 后 1.32 MP）不降；1440×900@DPR2（5.18 MP）→ 0.708；1920×1080@1.5（4.67 MP）→ 0.747；4K@1（8.29 MP）→ 0.560。
- **3.2 交互期动态分辨率**：`GlobeController.interaction`（拖动/缩放/滚轮 +1；`tick`/`setPose`/`setSun` 不触发）→ 视图 `GlobeInteractionScale`（`kGlobeInteractionRenderScale = 0.75`，停手 `kGlobeInteractionRestoreDelay = 200 ms` 恢复 1.0，仅进入/退出交互期各通知一次）；`--dart-define=EXPLORE_GLOBE_INTERACTION_SCALE=false` 回退。
- **3.3 自适应质量控制器**：新增 `globe_adaptive_quality.dart`（纯输入「帧时间 + 单调时钟」，无内部定时器）：降级窗口 1.5 s、慢帧 >22 ms 占比 ≥60%、≥12 样本；恢复窗口 4 s、快帧 ≤15 ms 占比 ≥85%；任意两次变化间隔 ≥2 s（防抖/迟滞）；离群帧（≤0/非有限/>250 ms）不计入。降级顺序固定 `full → noFxaa（AntiAliasingMode.none）→ scaled（×0.75）→ reducedLayers（隐藏极光/行星带/尘粒/星场/流星/国界）→ lowTier（壳层落 low 纹理档并重建引擎，本次会话钉住不回升）`；最低档仍持续慢 → 一次性 `fallback` 回调壳层 `_degradeToFlat()`（复用加载失败的同尺度退化 2D 形态）。全层就绪（`_layersReady`）后才开始观察，避开延后层分片编译的一次性慢帧。事件经 `developer.log(name: 'globe-quality')`、`onQualityEvent` 与 A7 probe `qualityStage` 可观测。`--dart-define=EXPLORE_GLOBE_ADAPTIVE_QUALITY=false` 回退；POC 默认关、`?adapt=1` 开。
- **3.4 环境探测与回退（P17）**：`globe_env_profile.dart`（`GlobeEnvironmentProfile`、`looksLikeSoftwareRenderer`：swiftshader/llvmpipe/softpipe/software/basic render、`resolveGlobeEnvFallback`）+ `globe_env_probe*.dart`（Web 用 `dart:js_interop` 建 canvas 取 `webgl2` 与 `WEBGL_debug_renderer_info` 渲染器；异常按正常环境处理；非 Web 为空实现）。无 WebGL2 → 壳层跳过 3D 直接 2D（不挂载 `GlobeSceneEngineView`，走既有退化形态）；软件渲染 → `dprCap = 1` + 钉住 low 纹理档；不新增视觉分支。`--dart-define=EXPLORE_GLOBE_ENV_PROBE=false` 回退；POC `?dprcap=1` 模拟。
- **3.5 tier 随视口更新（P15）**：`GlobeTextureTiers.nextTierForViewport` + `tierRecheckDelay = 350 ms`；壳层 `_trackViewportForTier` 在视口/DPR 变化后防抖重算、值变化才换档（换档后 `_globePresented=false` 等新首帧）；换档重建引擎复用 `scene3d` 进程级 `_pipelineCache`（`scene_encoder.dart:410` 顶层 Map，已核对）。环境/自适应钉住的 `_tierOverride` 阻止回升。
- **验证**：新增 `test/features/explore/globe_perf_phase3_test.dart`（29 例：预算公式/交互计时/自适应顺序与迟滞/防抖/兜底/环境识别/换档/源码契约）；`flutter test --no-pub test/features/explore` 197 例通过；`dart analyze lib/features/explore/globe lib/dev/globe_scene_poc_main.dart test/features/explore/globe_perf_phase3_test.dart` 0 issue；`node tool/run_gates.mjs --smoke`（format/check-layers/fn-scan/i18n + 冒烟测试）通过；POC web release 构建通过（267.6 s）。
- **实测（POC release、HeadlessChrome 159 / ANGLE D3D11 / Vega 8、1440×900@DPR2、5 s、`benchmark-globe-interaction.mjs`）**：`?pixelbudget=0`（旧口径）idle avg 25.13 / p95 50.09 / p99 66.87、drag 23.71 / 50.03 / 50.21；默认预算（2.6 MP）idle 16.89 / **16.90** / 33.33、drag 16.89 / **17.02** / 33.40（数据 `b7/perf/phase3-dpr2-budget*.json`）⇒ DPR2 p95 从 50 ms 回到 17 ms 档（≈目标 16.7）；DPR1 由公式恒为 1.0（单测锁定，无画质变化）。
- **未完成/注意**：真实壳层（Pin/标签/搜索胶囊）在 DPR2/DPR1 的复测与 `?adapt=1` 降级事件实测留 Phase 4 矩阵复跑（本地内存受限只跑了 POC）；Android/iOS 真机未验证；交互期降分辨率按 §9 默认允许（已给开关）。

### 12.9 Phase 4 — 收口与回归（已完成，含两项壳层未达标）

详细数据与表格见 [globe-baseline/b7/report.md](globe-baseline/b7/report.md) §11。

- **全矩阵复跑（POC，最终构建）**：冷启动首帧 **5 827 ms**（目标 ≤5 s 未到、底线 ≤10 s 内；§12.5 为 7 375 ms）；4 视口 × `idle/drag/wheel` 共 12 格 **p95 16.79–17.02 ms、p99 ≤33.44 ms**（DPR2 / 1.5 / DPR3 由像素预算 + 交互期 0.75 全部落回 16.7 ms 档）；JS 堆 93–116 MB（仍 >80 MB 目标）。
- **产品壳层矩阵（干净 release、`--no-probe`、settle 12 s）**：入口截图 4 视口均为 3D 地球 + Pin/标签/搜索胶囊；但 ① **DPR1 稳态仍 33 ms p95（约 45 fps）**——完整 App 的 UI/覆盖层固定成本，Phase 1–3 未改变这一档（§7「持续拖动 p95 ≤16.7」在壳层未达标，POC 达标）；② **自适应质量在壳层误降级**：壳层稳态 22–33 ms avg 持续超过 `slowFrameMs=22` 的 60% 判据，DPR2 实测 +22.9 s 降纹理档（重建引擎）、+29.9 s `持续低帧率，退化 2D` → **3D 被换成 2D**（DPR1 三次里一次降到 low 档、两次 30 s 内未降）。这是 3.3/3.4 引入的回归（与「不默认降级」冲突），临时回退 `--dart-define=EXPLORE_GLOBE_ADAPTIVE_QUALITY=false`；根治方案（「降级无效即停」或抬高判据）留下一批并需同步 3.3 契约测试。壳层矩阵数字也因此不稳定（降级/重建过渡落在测量窗内），未纳入自动阈值。
- **与主计划 B7 合并的最终对拍（POC）**：12 帧里程碑（6 预设 × 桌面/移动）+ 逐层 A/B（borders/stars/meteors/rings/dust + meteor-on + `meteorQa`/`dustQa` 验证流星/尘粒仍在）+ 10 秒序列（desktop 0.00933 / mobile 0.01704 maxMeanAbsLumaDiff，与 b2 持平）→ `b7/final-parity/`。vs B6（性能计划前）default mean|Δ| 0.136/255、polarNight 0.065/255 ⇒ Phase 1–3 的视觉近似总影响极小；逐层近似证据沿用 §12.5/§12.6（云图 0.065、深空图 0.060–0.092 /255）。
- **基准门禁**：新增 `tools/globe-perf-gate.mjs` + `docs/globe-baseline/b7/perf/perf-gate-baseline.json` + `npm run perf:globe` + `.github/workflows/globe-perf.yml`（nightly 03:23 UTC + 手动；托管 runner 无 GPU 默认 `--advisory`，有 GPU runner 勾选 strict 才按阈值失败）。本次评估 `perf-gate-report.json`：**PASS 25/25，1 WARN**（首帧 5 827 ms 在目标 5 s 之上、底线内）。`tools/benchmark-globe-shell.mjs` 的 `--no-probe` 改为按截图字节数等「地球出图」再 settle（修掉首视口冷编译时在骨架屏上测帧时间的口径问题）；`tools/serve-static.mjs --port 0` 改为打印实际端口。
- **文档**：`docs/globe-baseline/b7/report.md` §11、本文件、`focustrail_flutter/lib/features/explore/{globe/,}README.md`、`docs/explore-globe-style-spec.md`（视觉近似项）、`docs/globe-assets.md`、`docs/README.md`、`tools/README.md`、主计划 B7 状态。
- **仍未完成**：0.2 GPU 真实时间戳；壳层 UI 线程/覆盖层成本（DPR1 33 ms）；自适应质量误降级/2D 兜底；JS 堆；Android/iOS 真机。
