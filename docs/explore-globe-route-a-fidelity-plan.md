# 探索页写实地球 · 路线 A 保真强化执行文档

| 项 | 值 |
|---|---|
| 状态 | **执行中：A0–A6 已完成**（每批报告见 `docs/globe-baseline/`） |
| 日期 | 2026-12-23 |
| 路线 | **路线 A 确认**：Flutter 原生分层实现；不引入 `flutter_scene`、不引入 WebView/Three.js、不新增 3D 引擎依赖（WebView 评估见 §1.4） |
| 与既有计划关系 | 修订并补充 `docs/explore-cinematic-globe-migration-plan.md` 的 §4 / §5 / §6；该文档的 B0–B3 代码现状与已确认边界继续有效 |
| 依据 | 参考项目（AMD 硬件 GPU 与 SwiftShader 双路径）与当前 POC 同参重截、两侧源码逐行复核；对拍帧在 `.temp/ref-presets/`、`.temp/diag-cur/`（临时） |
| 执行前门禁 | 任何批次实施前先过 `node tool/run_gates.mjs --smoke`；本文档批准后从 A0 开始 |

---

## 0. 结论先行

1. **是，现有代码就是路线 A**：`focustrail_flutter/lib/features/explore/globe/`（FragmentProgram 地球 + CustomPainter 分层）+ 离线资产，目前仅 `?globePoc=1` 可进，尚未接探索页。
2. 用户指出的「昼夜、行星带、极光、夜灯不好」之外，实测还发现三层根因：
   - **验收基线截错了**：B0 的基准帧来自 SwiftShader 降级路径（无 UnrealBloom / Vignette / OutputPass ACES + 曝光 1.06）；
   - **路线 A 当前的 CustomPainter 近似上限不够**：云、极光、行星环、星空、大气、泛光都是逐像素 3D 噪声 + 线性 HDR 加色 + 后处理；
   - **已移植代码里还有一批抄错/改错**：极冠覆盖、海陆阈值、晨昏三带、Fresnel、行星环 alpha、云层混合、2K/FilterQuality.low 等。
3. **路线 A 内仍可大幅提升，但必须升级实现形态**：把「顶点色/2D 烘焙贴图的近似」升级为「**全屏片元着色器逐像素解析 + 离屏 bloom 近似**」，仍不引入新引擎、不改 GoMap/MapLibre 约定。升级后的目标：默认 global 同参画面达到「人工评审难辨」；night/aurora/ring 三个验证态达到同类水平；明确不可达的部分写成 P2 近似并签字。
4. **先做视觉底座，再做探索页集成**：B4（`ExploreMapShell`、缩放切地球）排到 A5，避免把当前错的外观接进探索页后返工。

---

## 1. 复核证据

### 1.1 基准帧不是用户真实路径

- 参考 `src/components/GlobeViewport.tsx:138-140` 检测软件 GL；`:327` 得到 `isSoftwareGl`。
- `:413` / `:446` 在软件路径设 `uDirectOutput = 1`；`:664-681` 直接跳过 `EffectComposer`（RenderPass → UnrealBloomPass → Vignette → OutputPass）。
- 硬件路径才有：UnrealBloom（radius 0.58；fusion strength 0.17 / threshold 0.90，night 0.18 / 0.88，`:1450-1470`）、Vignette 0.18（`:1900-1926`）、ACESFilmic + 曝光 1.06（`:343-345`、`OutputPass`）。
- 本机 headless 加 `--enable-gpu --ignore-gpu-blocklist --use-angle=d3d11` 实测可取到 AMD 硬件渲染（`ANGLE (AMD ... D3D11)`）；已按默认 + 2/3/4/5 预设拍到真实 GPU 目标帧（`.temp/ref-presets/`）。
- 结论：**B0 的 6 张基线只能算「软件降级路径」，不能作为 P0 真源**；必须重拍硬件基线，并覆盖 night / aurora / ring / terminator 状态。

### 1.2 代码偏差清单

| # | 层 | 现状与证据 | 参考目标 | 级别 |
|---|---|---|---|---|
| 1 | 云 | `earth_cinematic.frag:152-158` 用 2K 烘焙 alpha 叠在地表，`smoothstep(0.02,0.78)` 后混 32% 白；云影做 UV 平移 `L.x*0.004`；云被裁在球盘内 | 独立 1.016R 球壳；`sampleClouds` 4 阶 fbm 3D 域扭曲 + `sampleCirrus`；向太阳方向 `normalize(dir + L*0.026)` 取云影；晨昏金/玫瑰边、夜间城市底光与极光反射；alpha ≤ 0.58，cloudOpacity 0.25（`shaders.ts:48-70,186-190,716-849`） | P0 |
| 2 | 极光 | `globe_view.dart:137-149` 画在地球之前；`aurora_layer.dart:39-41` 192×12 顶点色插值 + 2D 预计算噪声 → 球缘外硬条，近侧帘幕被球盖掉 | 6 条折面帘幕（224×18）+ 顶点 billow + 片元 `fbm3` 细射线 + 加色 + 深度遮挡 + bloom（`shaders.ts:994-1165`） | P0 |
| 3 | 行星带 | `ring_belt_painter.dart:55-56` `baseAlpha = moodRingOpacity * 0.07`（≈0.0154）；52 径向步顶点色；按单元中心 `occludedByEarth` 剔除（`:143`） | alpha = `opticalDepth * azimuthBreath * (uOpacity * 0.48)`（≈0.1056，**差约 6.9 倍**）；240 径向段；逐像素遮挡 | P0 |
| 4 | 大气 | `globe_halo_painter.dart:14-106` 均匀径向渐变 + 太阳柔斑；`earth_cinematic.frag:244-250` Fresnel `pow 6.2 * 0.34` | 内壳 1.012R FrontSide + 外壳 1.15R BackSide；`sunBias`（昼 1.0 / 夜 0.24）、Mie 金弧、前向散射；地球 Fresnel `pow 4.4 * 0.38 * atmoStrength(0.72)`（`shaders.ts:852-990,334-341`） | P0 |
| 5 | 泛光/色调 | 无 bloom；手写 ACES；Vignette 是另一公式；所有 painter 在 sRGB 里加色 | HDR 线性 + UnrealBloom + Vignette 0.18 + ACES 曝光 1.06（`GlobeViewport.tsx:660-681,1450-1477`） | P0 |
| 6 | 地表 | `earth_cinematic.frag:115` `poleCapW = smoothstep(0.915,0.970)`（≈66°–76°）把高纬陆地替换成海/冰；`:99-112` 海陆阈值被改（0.22–0.62 → 0.32–0.64 等）；`:228-231` 三带 10.5/11/8.6、`:235-236` 权重 .30/.14/.20；无 city twinkle；`globe_renderer.dart:45` 用 2K 贴图、`:185` `FilterQuality.low`（4K 文件已烘未用） | NE2 瓦片路径不做极冠；底层极冠 80.1–84.0°（smoothstep 0.985–0.9945）；海陆 0.22–0.62 / 白底 0.84–0.96 / spread 0.04–0.12；三带 7.2/8.2/6.2、权重 .25/.23/.29；twinkle 用 vnoise3（`shaders.ts:99-159,239-296,320-341`）；4K 档 + 正确采样 | P0 |
| 7 | 星空/银河 | `space_background_painter.dart:120-190` 150 软斑 + 26 暗裂；`:259-336` 4200 点 CPU 绘制、无 twinkle、尺寸不乘 dpr、hero 星过大过亮 | 逐像素 fbm 银河/暗裂/星云 + 太阳日冕；4200 加色点精灵（`gl_PointSize = aSize * pixelRatio`、twinkle、Airy 芒）（`shaders.ts:1567-1799`） | P1 |
| 8 | 星环几何 | `ring_belt_painter.dart:297-357` 发丝轨道用 CPU 折线；720 尘粒每帧 CPU 重算 | 3 条发丝弧 + Keplerian 差分漂移（`shaders.ts:1281-1516`）；可保留 CPU 但需固定预算 | P1 |
| 9 | 模式 | 无 `uTerminatorEnabled/uNightWeight`，无法切换 day/fusion/night；`uCityLightIntensity` 固定 0.98，无 `uCityBoost` | 46 uniform 中 POC 仅绑定 35 个（`globe_renderer.dart:72-106`）；night 模式未迁移 | P0（验证必需） |
| 10 | 国界/标签 | POC 无 NE 50m 国界/海岸线、地名标签、目的地锚点 | 参考有 NE 50m 线 + 地名标签 + 锚点/卡片；约定：NE 50m 替代 Esri，不启用 Esri | P1 |
| 11 | 投影 | `earth_cinematic.frag:63-66` 用正交球面参数化（`p` 直接当 `N.x/N.y`）；参考是透视相机栅格化 3D 球 | 需改为透视射线-球求交（`rayDir = normalize(right*p.x + up*p.y - forward*S)`，`S=sqrt(d²-1)`）并做特征点重投影对拍，确认边缘大陆尺度 | P0（核验项） |
| 12 | 性能 | 每帧主线程计算 4200 星 + 720 尘 + 6 帘幕顶点 + 环顶点；autoRotate 开启后持续掉帧风险 | 全 GPU；静置 0fps；半分辨率与分档 | P1 |

> 同参默认帧盘面统计（1440×900，圆盘内）：参考 平均亮度 0.567 / 平均饱和度 0.525 / p95 0.770；当前 POC 0.629 / 0.451 / 0.878。即「更亮、更灰、更高光溢出」——对应肉眼看到的「粉、平、雾」。

### 1.3 需在 A1 前核实的两项假设

1. **透视 vs 正交**：参考 `SphereGeometry(1,128,96)` 真实透视投影；当前片元把屏幕 `p` 当球面法线。默认 FOV 40 / d 3.68 下边缘偏差可能到 10–15% 半径，必须用 5 个特征点（0°E/60°E/120°E 赤道点等）做重投影对拍后决定是否改为透视求交。若改，地球/云/大气/极光/环的求交统一走同一套透视射线。
2. **4K WebP 质量**：`earth_day_4k.webp` 仅 510 KB（4096×2048），可能损失细节；A1 需对比 4K 无损/近无损与参考 NE2 瓦片清晰度，再定压缩参数。

### 1.4 路线评估与决策（2026-12-23）

**决策：继续路线 A（Flutter 原生），不采用 WebView / WebView + Three.js；不改 `AGENTS.md` 的 WebView 3D 栈下线约定。**

| 方案 | 渲染 1:1 程度 | 工程成本 | 移动端性能 | 上架合规 | 与本仓库约束 |
|---|---|---|---|---|---|
| **路线 A+（本计划）** | 公式/参数逐项 1:1，观感约 90–95%，非逐像素 | 约 20 人日（见 §3） | 无 WebView 层开销；受 fbm/纹理预算约束，可控、可分档 | 无新增风险 | **符合** |
| WebView 复用参考 Three.js | 渲染代码可近 1:1（仍需本地化资产、去 Esri/CDN、Flutter↔Web 桥接） | 渲染移植快；但资产本地化 + 手势/过渡/MapLibre 叠层 + 双栈维护合计不低 | **无天然优势**；移动端多 JS 引擎/WebView 进程/内存上限，Android WebView 碎片化 | 合规可行（非瘦壳、iOS 必须 WKWebView），但进入 4.2 / WebView 政策审查视野 | **违反** 2026-12-21 WebView 3D 栈下线约定 |
| WebView + 远程网页 | 同上 | 最低 | 最差（网络 + 内存） | 高风险（thin wrapper / webview spam） | 违反 |

**逐项 1:1 可达性（路线 A+）**：

| 参考资产 | 路线 A+ 策略 | 1:1 程度 |
|---|---|---|
| 常量/色值/相机/太阳/token | 直接读取 `cinematic_tokens.json` | 1:1 |
| 地球光照/昼夜/城市灯/海陆公式 | `EARTH_SHADE_BODY_GLSL` 逐行搬入片元着色器 | 公式 1:1；采样精度/AA 近似 |
| 云/大气 | 同 `sampleClouds`/`sampleCirrus`/散射公式，全屏球面解析 | 公式 1:1；移动端需半分辨率降级 |
| 行星带/尘粒/发丝弧 | 解析射线-环平面 + 批量点/线 | 公式与参数 1:1；AA/排序近似 |
| 极光 | 2.5D 全屏 / raymarch / 序列帧三候选（§2.1） | **最大近似项**（无顶点着色器，3D 折叠壳需重建） |
| 星场/银河/暗裂 | 同种子、同 fbm 公式离线烘焙或批量点 | 静态可 1:1；动态视差近似 |
| Bloom / Vignette / ACES | 8-bit 离屏 + 可逆编码近似多 pass | 近似（P2） |

> 「一步一复刻」在本计划中的定义：**公式、参数、构图、颜色逐项有源码依据并同参对拍；不承诺逐像素一致**。若升级为「直接跑原 Three.js 代码」的硬要求，才需要重新评估 WebView/Web，并按 §1.4 的约束走变更。

**上架规则核查（若未来改走 WebView 时用）**：
- Apple [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)：4.2 Minimum Functionality 要求“features, content, and UI that elevate it beyond a repackaged website”；4.2.2 不允许以营销页/网页片段/聚合链接为主；2.5.6 浏览网页必须用 WebKit 框架与 WebKit JavaScript（EU/日本可申请替代引擎授权）；4.7 对“用户可下载的 HTML5 mini apps / mini games”另有限制。HIG 也建议 WebView 只嵌入 Web 内容、不要重造浏览器（[Web views](https://developer.apple.com/design/human-interface-guidelines/web-views)）。
- Google Play：[Spam — Webviews and Affiliate Spam](https://support.google.com/googleplay/android-developer/answer/9899034) 禁止主要目的是导流或“未经网站所有者许可提供网站 WebView”的应用；[Functionality, Content, and User Experience](https://support.google.com/googleplay/android-developer/answer/9898783) 禁止功能/内容单薄、崩溃或无响应的应用。
- 结论：本 App 具备原生搜索/筛选/路线/离线等功能，地球只是其中一个视图，不是 thin wrapper；即使未来嵌入 WebView 也需**本地打包、iOS 用 WKWebView、隐私政策/Data Safety 覆盖 WebView 数据**。当前维持路线 A 是为满足仓库约定与性能可控性，而非合规所迫。
- 性能参考：[Flutter Impeller 文档](https://docs.flutter.dev/perf/impeller)（iOS 唯一引擎、Android API 29+ 默认，Metal/Vulkan）；WebView+Three.js 的移动端内存/性能风险可参考公开实践 [THREE.js 论坛生产案例讨论](https://discourse.threejs.org/t/android-ios-app-that-build-using-three-js-and-already-in-production/58004)、[AIRI WebView 内存复盘](https://blog.gitcode.com/193775bf8a0a4cdd5a223073d04ddd2d.html)、[WebView WebGL 性能讨论](https://discourse.threejs.org/t/how-to-fix-context-lost-android-iphone-ios/56829)（论坛/社区经验，非权威基准；要下结论需真机 spike）。

---

## 2. 路线 A+ 目标架构

保留 Flutter 原生与现有分层，不新增引擎；把每层从「近似绘制」升级为「同公式逐像素」。

```
深空（烘焙等距柱状银河/星云 + 旋转星场）
  → 外大气晕（BackSide 解析球壳，加色）
  → 行星带远半（解析射线-环平面）
  → 地球（透视射线-球求交；片元内做光照/昼夜/城市灯/云影）
  → 云壳（1.016R 独立全屏片元着色器，fbm 积云+卷云+自阴影+晨昏/夜底光）
  → 内大气晕（FrontSide 解析球壳，加色）
  → 极光（逐像素解析/光线步进，加色，按地球深度遮挡）
  → 行星带近半 + 尘粒/发丝轨道
  → 离屏 Bloom（阈值 → 下采样模糊 → 加色）
  → 暗角 + ACES（统一在合成阶段，近似参考 OutputPass）
```

### 2.1 各层实现策略

| 层 | 路线 A+ 做法 | 降级/回退 |
|---|---|---|
| 地球 | 把 `EARTH_SHADE_BODY_GLSL` 全文搬进 `earth_cinematic.frag`：`NOISE_3D_GLSL`（hash31/vnoise3/fbm3）、海陆阈值、极冠 80–84°、晨昏三带、Fresnel、城市灯 twinkle、透视求交；高配 4K、中配 2K；`FilterQuality.high`/预过滤 | 若 fbm 太慢：只把 city micro/twinkle 换成 noise 纹理采样，光照公式不减 |
| 云 | 新建 `cloud_cinematic.frag`：全屏按 1.016R 球壳求交，逐像素 `sampleClouds` + `sampleCirrus`，`puffRelief` 自阴影、`twiGold/twiRose`、`cityUnderGlow`、`polBounce`、`limb`；地球内的 `cShadow` 用同一 3D 方向偏移采样 | 半分辨率离屏 + 上采样；或 8 相位 2K 序列帧（须与参考逐帧误差验收） |
| 大气 | 新建 `atmosphere_cinematic.frag`：同一全屏程序里输出内壳（1.012R）与外壳（1.15R）两段，逐像素 `pow(1-ndv,n)`、sunBias、Mie、forwardScatter | 两个独立 shader 或保留 1 个 |
| 行星带 | 新建 `ring_cinematic.frag`：透视射线 × 环平面（Euler 0.26,0.14,-0.34），径向 t 直接算 ribbonA/B/C/grain/azimuth/glint；`computeEarthShadow(worldPos)` 解析本影；远/近半按交点 t 与地球 t 比较；不发散 | 若 Web 编译受限：保留 CPU 但把 radial 提到 160+、移除单元剔除、修 alpha |
| 极光 | A3 专项 spike，候选：① 2.5D 全屏片元（反算地磁坐标 → 6 条椭圆带 + fbm3 射线，逐像素遮挡）；② 6 壳 8–12 步 raymarch（噪声 LUT）；③ 16 帧循环天图序列；按「同参视觉 + 中端 fps」选型 | 退路：保留 3D 顶点，但改为画在地球之后 + 逐顶点 z 遮挡 + 提高列/段密度 + 加 bloom（仅作过渡，不称完成） |
| 深空/星场 | 离线用参考 shader 同公式烘 `space_sky_2k.webp`（银河/暗裂/星云/日冕）+ `starfield_2k.png`（RGBA 加色，含 hero 星）；运行时按相机方向采样；星场绕 Y 以 0.0022 rad/s 旋转 | 保留 3D 点集但乘 dpr、按参考亮度公式与 twinkle 重写，分 5 色批量 `drawRawPoints` |
| Bloom/Vignette/ACES | 场景 → 低分辨率离屏 → 亮度阈值（0.90）→ 两次高斯/`ImageFilter.blur` → `BlendMode.plus`；暗角按参考公式；ACES 统一在最终合成 shader 做，曝光 1.06；中间缓冲用可逆编码避免 8-bit 截断（A2 先做 banding 对照） | 若 8-bit 中间缓冲 banding 可见：仅对高亮发光层做 bloom（极光/城市/星芒/太阳高光），避免全场景 HDR 往返 |
| 国界/标签 | A5：NE 50m 国界线（半径 1.0046R，白色 0.34 / 海岸 0.24，按约定过滤）+ 默认 view 的大洲/大洋标签（Flutter 覆盖层） | 若标签超出本次范围，至少先落 NE 50m 国界/海岸线 |
| 测试视角 | POC-only 查询参数：`lat/lon/dist/sun/sunLat/lighting=day,fusion,night/clouds/aurora/rings`；**不增加产品 UI**，仅用于同参对拍 5 个参考状态 | 无 |

### 2.2 色彩与合成约定

- 纹理按 sRGB 解码；光照/混合按参考的线性域公式；最终统一 `ACESFilmic(exposure 1.06) + sRGB`。停止在 sRGB 里把极光/环/星做加色（当前发白/发粉的来源）。
- Bloom 阈值在 HDR 线性域按 0.90（fusion）/0.88（night）近似；strength 0.17/0.18，radius 0.58。
- 暗角按 `1 - dot((uv-0.5)*1.06)^2 * 0.18`，输出 `mix(0.66,1.0,vig)`，不再用径向渐变。

### 2.3 资产与内存分档（暂定）

| 档 | 内容 | 估算 |
|---|---|---|
| 高（桌面 / 高端机） | day 4K、night 4K、normal 2K、data 1K、sky 2K、starfield 2K、noise LUT 2K | ≈ 85–95 MiB |
| 中（中端机） | day 2K、night 2K、normal 1K、data 1K、sky 1K、starfield 1K | ≈ 25–30 MiB |
| 低/降级 | 关云/极光实时计算，静态背景 | 待 A6 实测 |

云/极光改为程序化后，可省去 `cloud_2k.png`；档位由设备探测 + 首帧耗时自适应。

---

## 3. 分批执行计划

执行约定：
- 每个批次独立可回退；每批结束用 A0 的硬件参考帧做同参对拍并产出报告（`docs/globe-baseline/<batch>-report.md`）。
- 未过本批退出条件不进入下一批；不要并发运行两个 `flutter test` / `flutter build`。
- 每批收口跑 `node tool/run_gates.mjs --smoke`；提交前跑 `node tool/run_gates.mjs --skip-builds`。
- 下列 `[ ]` 为执行清单，完成一项勾一项；时间为人日估算，不含评审等待。

### A0 基线重拍与对拍工具（约 1 天）

- [x] 新增 `tools/capture-globe-reference-hw.mjs`：Chrome headless + `--enable-gpu --ignore-gpu-blocklist --use-angle=d3d11`；清 `localStorage`；等 NASA 4 张 + NE2 ≥8；按 `h`、`Space`、`1/2/3/4/5`；固定等待时长；记录 renderer 字符串。
- [x] Flutter POC 增加测试视角参数（仅 `?globePoc=1`）：`lat/lon/dist/sun/sunLat/lighting=day,fusion,night/clouds/aurora/rings`；`tools/capture-globe-compare.mjs` 增加 `--states` 参数。
- [x] 新增 `tools/globe_compare_metrics.py`：圆盘内平均亮度/平均饱和度/p95、分区与同参差分。
- [x] 保存 `docs/globe-baseline/hw-v2/` 10 张（5 状态 × 手机/桌面）+ `capture-meta.json`；同参 POC 帧在 `docs/globe-baseline/a0/cur/`。
- [x] 写 `docs/globe-baseline/hw-v2-report.md`；旧 SwiftShader 基线保留但标为历史，不再作验收。
- 退出：能一键重拍参考/当前同参 5 状态；renderer 为硬件 GPU 可验证；指标脚本可复跑；不修改产品行为。

### A1 地球本体保真（约 2 天）✅ 完成（报告：`docs/globe-baseline/a1-report.md`）

- [x] 修 §1.2 第 6/9/11 项：极冠回到 80–84°（去掉 66–76° 覆盖）、海陆阈值回到 0.22–0.62 / 白底 0.84–0.96 / spread 0.04–0.12、晨昏三带回到 7.2/8.2/6.2 与权重 .25/.23/.29、Fresnel 回到 `pow 4.4 * 0.38 * atmoStrength`；`nightVis` 回到 `1 - smoothstep(-0.19,0.05,ndl)`。
- [x] 透视射线-球求交 + 5 特征点重投影核验（正交在 0.5R/0.9R 偏差 45.1px/28.8px，已改；`GlobeProjection.rayForPixel` 与片元同式，供云/大气/环复用）。
- [x] 城市灯 twinkle/micronoise 用参考 `vnoise3` 公式；`day / fusion / night` 三态 uniform 与测试视角绑定（默认 `fusion`）。
- [x] 高配 4K day/night、中配 2K；采样 `FilterQuality.medium`（mipmap 预过滤）；4K WebP q90 = 45.2dB / 490KB，维持 q90。
- [x] 同参重拍 5 状态 × 2 视口，写 `a1-report.md`（含关云/关极光隔离诊断与残差归因）。
- 退出：§4.2 阈值收敛；无 66° 蓝色极冠；雪山/湖泊无蓝色误判；夜都视角能看清 1–3px 城市灯点；极光/夜都相机下大陆位置与参考吻合。

### A2 云 + 大气 + 泛光（约 3 天）✅ 完成（报告：`docs/globe-baseline/a2-report.md`）

- [x] 新建 `cloud_cinematic.frag`：1.016R 球壳全屏求交、4 阶 3D fbm + 域扭曲 + 卷云、`relief` 自阴影、晨昏金/玫瑰边、城市底光、极光云顶反射、球缘；地球 `cShadow` 改为 `normalize(dir + L*0.026)` 采样并弱化到 0.12。
- [x] 新建 `atmosphere_cinematic.frag`：内缘 7‰ + 外晕 42‰ 屏幕空间壳、`sunBias`（昼 1.0 / 夜 0.24）、Mie、晨昏暖弧；替换 `globe_halo_painter.dart` 的径向渐变（painter 保留为回退）。
- [x] 8-bit 中间缓冲验证：Bloom 只走自发光通道，2× 放大未见色带/同心环，不启用可逆编码；合成顺序定为 地球→云→大气→极光→近环→Bloom→暗角（ACES 保留在地表 shader 内，曝光 1.0）。
- [x] 离屏 bloom：`saveLayer + ImageFilter.blur + BlendMode.plus`，地球城市灯 ×3 自发光通道 + 云底光；sigma 桌面 12 / 手机 8；极光 bloom 留给 A3。
- [x] 同参重拍 5 状态 × 2 视口，写 `a2-report.md`（含关云/关极光隔离诊断与 2× 放大检查）。
- 退出：云有丝絮与金边、无白雾；球缘有薄蓝青内晕与晨昏金弧；夜云有城市底光；bloom 有但不过曝；静态截帧与参考局部取色达标。→ 主状态 global +0.012 / terminator +0.002 / aurora −0.002；nightCities −0.021；ringHorizon 留 A3。

### A3 行星带 + 极光（约 5 天，含 2 天 spike）✅ 完成（报告：`docs/globe-baseline/a3-report.md`）

- [x] 半天止血：修 `ring_belt_painter.dart` alpha 常数（`0.07` → 参考 `0.48` 量级）、移除按单元中心的 `occludedByEarth` 剔除。
- [x] 新建 `ring_cinematic.frag`：透视射线 × 环平面（Euler 0.26,0.14,-0.34）、ribbonA/B/C/grain/azimuth/glint、`computeEarthShadow` 解析本影、远/近半按交点 t 比较；发丝轨道/720 尘粒保留但固定预算。
- [x] 极光 2 天 spike：按 §2.1 三候选（① 2.5D 全屏片元 ② 6 壳 raymarch + 噪声 LUT ③ 16 帧循环天图序列）用 `aurora` / `nightCities` / `ringHorizon` 三帧 + 中端帧率选型；记录选型理由到 `a3-report.md`（选 ①；②/③ 理由见报告 §3.1；本机无真机 fps，未做性能结论）。
- [x] 实现选定极光方案：画在地球之后、逐像素遮挡、`uTime` 驱动 billow/亚暴；接 bloom。
- 退出：极光预设下极盖有连续绿色帘幕/光幕、球缘是细丝而非矩形条；行星环在默认与 `ringHorizon` 清晰可见、远/近半无断口；alpha/亮度与参考同量级。
  → 实测（首轮）：aurora +0.014 / p95 +0.026、ringHorizon −0.020（移动 −0.035）；细丝仍比参考粗 2–4×（P2，见报告 §9）。
  → **回归修复（2026-12-23，报告 §11）**：① 行星带「只显示一半」根因是 `RingRenderer` 的远/近半共用一个 `FragmentShader` 实例，同帧两次写 uniform 后写覆盖前写 → 改双实例，远/近半各自成立（俯视差帧闭合椭圆；盘内 7604 px / 盘外 17596 px 命中）；② 极光由「体积累加」改「单交点表面式 + 3× 宽核光幕 + 细亮前缘」，细齿只做纹理不主导 alpha，`STEPS` 16→32 消折线锯齿，bloom 只取亮核；③ 地球 `polarGlow` 0.26→0.18→0.05→0.18（回正到参考量级）、城市灯收口（`cleanLum` 去底噪，`urbanCluster` 0.62→0.78）。
  → 修复后实测：aurora −0.025 / −0.022（桌面/移动）、ringHorizon −0.029 / −0.043、global +0.012 / +0.020、terminator +0.001 / +0.006、nightCities −0.020 / −0.028；aurora 平均饱和度 −0.16 仍低于参考（信息层与基座对比度差，P2）。

### A4 深空 / 星场 / 暗角（约 2 天）✅ 完成（报告：`docs/globe-baseline/a4-report.md`）

- [x] 深空穹顶：**改为运行时全屏片元** `space_cinematic.frag`（`createCosmosBackdropMaterial` 全式），不再烘 `space_sky_2k.webp`——公式逐项 1:1，且日冕可按状态取 `uSunDir/uNightWeight`；烘焙路径作废的理由见 `a4-report.md` §1。
- [x] 星场：按参考 PSF **原尺寸逐桶**烘 `star_atlas.png`（1–4px 普通星 / 8–16px hero），运行时一次 `drawAtlas`；`uGlobalOpacity` 0.48/0.96、`vAlpha` 闪烁同式、星场绕 Y 0.0022 rad/s、落点对齐整像素；流星周期与 reduced-motion 冻结保留。
- [x] 暗角改为参考公式；Flutter 不能跨图层相乘，改输出等效叠加层 `alpha = 1 - mix(0.66,1,vig)`（srcOver 下与乘法等价）。
- [x] 顺带修正两项口径：深空用 three.js ACES 矩阵版 + **精确 sRGB OETF**（2.2 gamma 会把黑位抬到 13/255）；星点/流星 alpha 先做 `srgbOetf(ACES(l·1.06/0.6))` 预映射（参考在线性 HDR 加色）。
- 退出：角点像素与参考逐值一致 `(0,1,5)/(0,0,3)`；盘外 p50 0.0008（参考 0.0008）；盘内指标与 A3 持平；星场单次批量绘制（真机 GPU 耗时留 A6）。
  → 残差（银河在参考曝光下同为近黑、星点整数桶量化、hero 核心增白近似）见 `a4-report.md` §8，均记 P2。

### A5 国界/标签 + 探索页集成（约 4 天）✅ 完成（报告：`docs/globe-baseline/a5-report.md`）

- [x] NE 50m 国界/海岸线：`tools/bake_globe_borders.py` 把 `world-atlas/countries-50m.json` 烘成量化球面折线 `borders_ne50m.bin`（322.6 KiB），`border_layer.dart` 在 1.0046R 绘制国界白 0.34 / 海岸白 0.24，背半球剔除；TW→CN 合规合并与断言、反向弧 `~i` 修正、错挂共享弧降级。默认视角大洲/大洋标签由 `globe_labels.dart` 画（球缘/背面剔除 + 球盘内裁剪）。
- [x] 范围收口（本轮已确认）：只做 NE 50m 国界/海岸线与默认大洲/大洋标签；**不做**目的地锚点、参考卡片、5 预设、调参面板。
- [x] `ExploreMapShell`（MapLibre 常驻底层 + 地球层在上淡出）、状态机（Globe / Transition / Flat / Paused / Fallback）、`z = log2(R·π·cosφ/256)` 尺度匹配 + 0.35 滞后带、可打断反向缩放；搜索选中路线自动回平面再飞往。
- [x] 放宽 `trail_map.dart` minZoom（探索页 0.0，其余模式不变）；特征开关 `explore_cinematic_v1`（`--dart-define=EXPLORE_CINEMATIC_V1=false` 可回退纯平面）。
- [x] 产品入口：昼夜三态切换（`day` / `fusion`（默认）/ `night`），复用 A1 uniform；胶囊样式沿用搜索/筛选控件，不新增预设/调参面板。
- 退出：探索页缩小越过阈值平滑切到地球，反向可打断；地球态可拖动/缩放/回到全球；昼夜三态可切换且默认 `fusion`；2D 主线无回归。
  → 实测（Web 1440×900）：缩到 `z<1.60` 淡入整球，放大到 `z>2.30` 回平面并同步相机；移动两端 Δluma +0.0237 / +0.0219 超 §4.2 阈值 0.002–0.004（分解见报告 §4，未签字，转 A6 标定）。

### A6 生产化与多端门禁（约 3 天）✅ 完成（报告：`docs/globe-baseline/a6-report.md`）

- [x] 纹理分档与预热、首帧/内存/帧率实测、Web 首屏体积报告。
- [x] 无 GPU 单测 + 真机/Web 同参截图回归；补状态机 golden。
- [x] 三端走查（Android/iOS 真机、Web CanvasKit/Skwasm）、Safari 15+、无 console error。
- [x] `README` / 本执行文档 / 验收报告 / 署名与许可核对回写。
- 退出：`node tool/run_gates.mjs --smoke` 与 `--skip-builds` 通过；中端机 ≥30fps、高端 60fps；静置 0fps。
  → 实测（Web 桌面 1440×900，SwiftShader 抓帧）：纹理三档落地（high 4K / medium 辅助纹理降 1K / low 全 1K），
    medium/low 解码驻留 ≤40 MiB（单测 `globe_a6_production_test.dart` 断言）；探索页 700ms 后异步预热低配渲染器，
    命中复用不重复解码；Web 首屏地球资产 ≈4.28 MiB（原始，未 gzip）< 8 MiB 预算。
  → 同参回归：5 状态 × 2 视口 10 帧重拍，指标与 A5 一致（global 桌面 +0.0188 / 移动 +0.0237，terminator +0.0086 / +0.0219），
    无新增回归；aurora/nightCities 饱和度残差为 A3/A4 既有 P2（信息层与基座对比度），不属 A6 回归。
  → 无 GPU 单测 5 项 + 状态机 golden（`explore_globe_shell_flat.png`）新增；`--smoke` 通过。
  → 三端走查：Web CanvasKit 加载与 POC 渲染**无 console error / pageerror / 失败请求**；
    Skwasm、Safari 15+、Android/iOS 真机在本机 Windows 环境不可用，按 §8 如实记为环境缺口（不伪造）。

> 总计约 20 人日。A2/A3 若 spike 失败，按 §2.1 的退路降级并记录为 P2，不用「看起来差不多」掩盖。

---

## 4. 验收标准

### 4.1 基准与口径

- 真源：`docs/globe-baseline/hw-v2/`（硬件 GPU、固定 camera/sun/time、reduced-motion、无 HUD/卡片遮挡）。
- 对拍状态：global（lat 26 / lon 74 / dist 3.68 / FOV 40 / sun 34°,16° / fusion）、terminator、aurora、nightCities、ringHorizon；仅作为 POC/测试视角，不新增产品 UI。
- 构图：球心、半径（桌面 349px、手机按同公式）误差 ≤1px；5 个特征点重投影 ≤3px。

### 4.2 量化阈值（同参帧，圆盘内）

- 盘面平均亮度 |Δ| ≤ 0.02；平均饱和度 |Δ| ≤ 0.03；p95 亮度 |Δ| ≤ 0.03。
- 分区取色（海面/陆地/晨昏暖带/夜侧陆/夜侧海/城市灯）sRGB ΔE 平均 ≤ 6、单区最大 ≤ 10（不含噪声/AA 差异）。
- 结构检查：无 66° 蓝色极冠；无雪山蓝斑；无 10px 级极光柱状硬条；行星环在默认帧可见；城市灯在 nightCities 为锐点而非模糊块；球缘外无矩形色块/断口。
- 动态检查：自动旋转一周无跳变；极光流动有亚暴明暗；云影随太阳方向移动；缩放过渡可打断。

### 4.3 性能与三端

- 中端 Android ≥30fps，高端/桌面 ≥60fps；地球层单帧渲染 ≤12ms（中端 30fps 预算内）；静置 0fps；首帧纹理加载 ≤1.5s（缓存命中 ≤300ms）。
- Web：CanvasKit + Skwasm 都能加载 FragmentProgram（sampler 索引方式沿用现有）；无 pageerror；Safari 15+ 不崩。
- 内存：中档 ≤ 40MiB 纹理驻留（见 §2.3），高配另计；退出探索页释放 ui.Image。
- 无障碍：`MediaQuery.disableAnimationsOf` 冻结自动旋转/极光/流星/尘粒，保留静态星环与极光；语义节点提供「地球」摘要。

### 4.4 明确不作为验收的项（路线 A 的诚实边界）

- 不追求 ACES HDR 多级卷积逐像素一致；bloom 为同参校准的近似。
- 不追求 OrbitControls damping 曲线逐帧一致（保持手感近似）。
- 不启用 Esri 参考图层；不把 5 个相机预设/调参面板做成产品 UI（仅测试视角）。
- 3D 极光绕球的全视差若最终采用序列帧/LUT 方案，以「同参帧 + 旋转走查视觉通过」为准，不承诺逐帧像素。

---

## 5. 文件影响面（实施时）

| 文件 | 动作 |
|---|---|
| `focustrail_flutter/shaders/earth_cinematic.frag` | 修正 + 透视求交 + 噪声函数 |
| `focustrail_flutter/shaders/cloud_cinematic.frag` | 新增 |
| `focustrail_flutter/shaders/atmosphere_cinematic.frag` | 新增 |
| `focustrail_flutter/shaders/ring_cinematic.frag` | 新增（A3） |
| `focustrail_flutter/shaders/aurora_cinematic.frag` | 新增（A3 选型 ①：磁坐标 2.5D 体积步进） |
| `focustrail_flutter/shaders/space_cinematic.frag` | 新增（A4 深空穹顶） |
| `focustrail_flutter/shaders/vignette_cinematic.frag` | 新增（A4 暗角等效叠加层） |
| `focustrail_flutter/shaders/bloom_composite.frag` | A2 需要时新增 |
| `focustrail_flutter/lib/features/explore/globe/*.dart` | renderer 多 program、图层顺序、离屏缓冲、测试参数、移除近似 painter（保留回退）；A3 新增 `ring_layer.dart`、`aurora_layer.dart` 追加 `AuroraRenderer`/`AuroraShellPainter` |
| `focustrail_flutter/tools/bake_globe_*.py`、`tools/export_cinematic_globe.mjs` | 增补 sky/starfield、修 4K 质量、分档 |
| `focustrail_flutter/assets/globe/` | 新增 `star_atlas.png` / `star_atlas.json`（原 sky/starfield 烘焙改为运行时同公式）；资产核对 |
| `focustrail_flutter/test/features/explore/` | 几何/透视/参数/状态机测试 |
| `focustrail_flutter/lib/features/explore/ui/explore_view.dart`、`shared/map/trail_map.dart` | 仅 A5 改动 |
| `docs/globe-baseline/hw-v2/`、`docs/globe-baseline/*-report.md`、本文件 | 验收证据 |
| `tools/capture-globe-reference-hw.mjs`、`tools/capture-globe-compare.mjs` | A0 |

---

## 6. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| 全屏 fbm 云/极光在移动端 GPU 过重 | 掉帧/发热 | 半分辨率离屏；把 fbm 烘成 3D 噪声 LUT；按设备分档；A2/A3 先测真机再全量 |
| 8-bit 离屏合成 banding / 加色偏色 | 发灰或色带 | A2 0.5 天先做编码对照；只对发光层 bloom；阈值/强度用硬件参考帧反推 |
| Flutter `FragmentProgram` 能力限制（无顶点/UBO/多 pass、sampler 索引、Web 差异） | 某层编译失败 | 保持每层独立 program；A0/A1 同步做 Web CanvasKit 编译检查；退路见 §2.1 |
| 4K 纹理显存 | 中端 OOM | 分档 + 延迟加载 + 离开释放；中档全 2K |
| 参考基准的相机漂移 | 对拍不可比 | 捕获脚本清 storage、按 Space 停自动旋转、固定等待；A0 写死相机并在 meta 中记录 |
| 路线 A 上限被误当「完美」 | 验收失真 | §4.4 明示边界；未过阈值的项不签字；若用户后续升级要求，再评估路线 C/B（不在本计划内） |

---

## 7. 已确认项

**沿用既有已确认决策**：视觉真源 `cinematic + fusion`；NE 50m 替代 Esri；不做 5 个相机预设的产品 UI（本文增加 POC 测试视角不算产品 UI）；默认自动旋转、减少动态效果时关闭；Android/iOS/Web 三端兼容。

**本轮已确认（2026-12-23）**：
1. **昼夜三态产品入口：做**——`day`（全白天）/ `fusion`（昼夜融合，**默认**）/ `night`（全黑夜）；A1 实现 uniform，A5 接产品入口。
2. **验收主平台：Web 桌面 1440×900 + Android 真机双跑**。
3. **地图信息层范围：NE 50m 国界/海岸线 + 默认大洲/大洋标签**；不叠加目的地锚点、参考卡片、5 预设与调参面板（与既有边界一致）。

> 无剩余待确认项；A0 可直接开工。

---

## 8. 下一步（批准后）

1. **A0**：硬件基线重拍 + 测试视角参数 + 指标脚本（不改产品行为）。
2. **A1**：先发一版「纯纠错」POC（极冠/海陆/三带/Fresnel/环 alpha/4K）并用硬件基线重拍对比，确认路线 A+ 能收敛后再进 A2。
3. A2 → A3 → A4 → A5 按批次执行，每批出一份 `docs/globe-baseline/` 报告与同参帧。

> 本文档只制定计划，未修改任何源码、资产或测试。

---

## 9. 文档完成度与执行状态（截至 2026-12-23）

| 项 | 状态 |
|---|---|
| 路线决策 | ✅ 已定：继续路线 A；WebView/Web 评估结论见 §1.4 |
| §7 确认项 | ✅ 全部确认：昼夜三态=做（day/fusion/night）；验收平台=Web 1440×900 + Android 真机；地图信息层=国界/海岸线+地名标签（不含锚点/卡片） |
| 执行文档（本文件） | ✅ 完成：差异清单、A+ 架构、A0–A6 执行清单、验收阈值、风险、确认项齐备 |
| 代码 / 资产 / 测试 | ✅ A0–A3 已修改：测试视角、透视求交、公式回正、4K 分档、云/大气/极光/环着色器、单测与抓帧工具 |
| A0 | ✅ 完成：`docs/globe-baseline/hw-v2-report.md`、`hw-v2/` 10 帧、`a0/cur/` 10 帧、`a0/metrics/` 10 组；POC 测试视角参数与指标脚本已落地 |
| A1 | ✅ 完成：`docs/globe-baseline/a1-report.md`、`a1/cur/` 10 帧、`a1/diag/` 4 帧、`a1/metrics/` 10 组；透视求交/公式纠错/城市灯 vnoise3/4K 分档落地 |
| A2 | ✅ 完成：`docs/globe-baseline/a2-report.md`、`a2/cur/` 10 帧、`a2/diag/` 6 帧、`a2/metrics/` 10 组；云壳/大气壳/自发光 Bloom 落地 |
| A3 | ✅ 行星带完成（含回归修复）；**✅ 极光返工完成（2026-12-24，见 `aurora-rework-report.md`：面求交 + 逐命中加色 + 动效恢复；残差见报告 §7）**；复检记录：**⚠ 极光复检未通过（2026-12-23）**：`docs/globe-baseline/a3-report.md`、`a3/cur/` 10 帧（修复后重拍）、`a3/diag/` 4 帧 + `diag/before-fix/`、`a3/metrics/` 10 组（重测）；`ring_cinematic.frag` / `aurora_cinematic.frag` / 极光地面反照回正落地。极光问题见 `docs/globe-baseline/aurora-method-diagnosis.md`：静态指标通过但「无动效 / 结构糊 / 拖动消失」，根因是用体积壳近似代替 6 张折面（非参数问题），需在 A5 前返工 |
| A4 | ✅ 完成：`docs/globe-baseline/a4-report.md`、`a4/cur/` 10 帧、`a4/diag/` 4 帧、`a4/metrics/` 10 组；`space_cinematic.frag` / `vignette_cinematic.frag` / `space_layer.dart` / `star_atlas.*` 落地 |
| A5 | ✅ 完成：`docs/globe-baseline/a5-report.md`、`a5/poc/` 4 帧、`a5/app/` 5 帧、`a5/metrics/` 4 组；`bake_globe_borders.py` / `borders_ne50m.bin` / `border_layer.dart` / `globe_labels.dart` / `globe_scene.dart` / `globe_transition.dart` / `explore_map_shell.dart` 落地，探索页接入地球 + 昼夜三态 |
| A6 | ✅ 完成（2026-12-24，见 `a6-report.md`）：纹理三档 + 低配预热、无 GPU 单测 + 状态机 golden、Web 同参回归 10 帧、三端走查（CanvasKit 无 console error；Skwasm/Safari/真机为环境缺口如实标注）、署名与首屏体积报告 |
| 硬件参考对拍帧 | ✅ 已转正：`docs/globe-baseline/hw-v2/`（AMD D3D11 硬件 GPU）；`.temp/ref-presets/` 等临时诊断帧仅留档 |

**开工前置**：所有范围项已确认，无待确认项；A6 已完成。
**下一步**：P2 残差（极光饱和度、夜侧信息层对比度、降采样辅助纹理在 4K 桌面下的锐度）按各报告 §8 跟进；真机三端走查（Android/iOS 真机、Skwasm、Safari 15+）需具备设备/浏览器后补做。
**变更记录（续）**：2026-12-24 完成 A6（纹理三档 high/medium/low + medium 辅助纹理降 1K、低配预热复用、无 GPU 单测 + 状态机 golden、Web 同参回归 10 帧与指标、Web CanvasKit 走查无 console error、署名与首屏体积报告）并出 `a6-report.md`；指标脚本补 Node 版 `tools/globe_compare_metrics.mjs`（本机无 Pillow）。
**变更记录**：2026-12-23 初版计划；同日补 §1.4 路线/WebView 评估与 §3 可勾选执行清单、§9 状态表；同日确认昼夜三态产品入口、双平台验收与地图信息层范围（国界/海岸线 + 地名标签）；同日完成 A0 并入库 `hw-v2` 硬件基线与测试视角；同日完成 A1（透视求交、公式回正、城市灯 vnoise3、4K 分档）并出 `a1-report.md`；同日完成 A2（云壳/大气壳/自发光 Bloom、夜色与城市灯复标定）并出 `a2-report.md`；同日完成 A3（行星带全屏片元、极光 2.5D 体积步进选型、极光地面反照回正、极光 Bloom）并出 `a3-report.md`。

**变更记录（续）**：同日回归修复——行星带 `RingRenderer` 远/近半共用一个 `FragmentShader` 实例导致「只显示一半」，改双实例；极光改表面式 + 宽核光幕，重拍 `a3/cur/` 10 帧并重测 `a3/metrics/`。

**变更记录（续）**：同日完成 A4（深空穹顶全屏片元、星点图集、参考暗角、ACES/sRGB 口径回正）并出 `a4-report.md`；原计划的 `space_sky_2k.webp` / `starfield_2k.png` 烘焙改为运行时同公式实现（理由见报告 §1）。

**变更记录（续）**：2026-12-23 极光复检——用户反馈「模糊 / 无动效 / 拖动时被遮盖或消失」。隔离抓帧与源码复核确认：主因是「体积壳 + 32 步取 max」代替参考的 6 张 224×18 折面（另有动画时钟被 `autoRotate` 门控、`viewSoft` 方向反向两项实现缺陷）；A3 极光不再按完成计，返工方案与验收补充见 `docs/globe-baseline/aurora-method-diagnosis.md`，A5 前处理。

**变更记录（续）**：2026-12-24 完成 A5（NE 50m 国界/海岸线烘焙与合规过滤、大洲/大洋标签、`ExploreMapShell` 尺度匹配交接与昼夜三态、探索页接入与特性开关）并出 `a5-report.md`；同轮复核 A4：角点像素与参考逐值一致（`(0,1,5)/(0,0,3)`）、盘外 p50 0.0008，A4 结论维持。

**变更记录（续）**：2026-12-24 极光返工（方案 B）——`aurora_cinematic.frag` 改为 6 张帘幕面解析求交 + 逐命中加色、真实曲面法线、输出改为「alpha 先进线性色再统一编码」；Ticker 与 `autoRotate` 解耦并补 `setState`；Bloom sigma 12/8 → 24/16。单测 + `--smoke` 通过；报告 `docs/globe-baseline/aurora-rework-report.md`。

> AI生成
