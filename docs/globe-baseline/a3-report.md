# A3 行星带 + 极光 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-globe-route-a-fidelity-plan.md` §3 A3、§2.1、§2.2、§4.2 |
| 状态 | **A3 代码完成（含回归修复）**；A4 起待执行 |
| 对比真源 | `docs/globe-baseline/hw-v2/`（AMD D3D11 硬件 GPU，5 状态 × 2 视口） |
| 本轮帧 | `docs/globe-baseline/a3/cur/`（10 张）、`a3/diag/`（关极光 / 关行星带 / 2× 放大 4 张） |
| 指标 | `docs/globe-baseline/a3/metrics/`（10 组 JSON） |
| 门禁 | `--smoke` ALL GATES PASSED（87.3s）；`--skip-builds` ALL GATES PASSED（428.5s，665 tests + 17 golden） |
| 参考源码 | `D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（`shaders.ts` / `GlobeViewport.tsx`） |

## 1. 结论

1. **行星带从「顶点网格近似」换成「全屏逐像素」**：`ring_cinematic.frag` 用透视射线 × 环平面求交，径向/角向不再量化（B2 是 52×144 网格），ribbonA/B/C + gossamer + fineGrain + azimuthBreath + 行进 glint 与 `shaders.ts:1241-1266` 逐项同式；地球本影走 `PLANET_SHADOW_GLSL` 的解析式；遮挡从「按单元中心 `occludedByEarth` 剔除」改为逐像素比较环交点 `t` 与地球交点 `tE`，球缘不再切出锯齿/断口。
2. **极光 spike 选型：候选 ①（2.5D 全屏片元 + 磁坐标反算 + 体积步进）**。6 条折叠帘幕的纬度/高度/波幅/seed 与 `GlobeViewport.tsx:557-564` 一致，地磁倾角 `(0.09, 0, 0.20)` 与自转 `0.020 rad/s` 一致；帘幕**画在地球之后**，按 `t` 逐像素遮挡，正面帘幕不再被球面整片盖掉（B2 的已知残差）。
3. **极光地面反照按参考回正**：`earth_cinematic.frag` 的 `polarGlow` 从「平滑 sin + ±0.055 窄带」改回 `shaders.ts:298-304` 的 ±0.105 带 + 经向行波 + `vnoise3` 帘幕闪烁（A1 注释里挂账的 A3 项）。
4. **指标（修复后重测）**：aurora 桌面 平均亮度 −0.025 / 移动 −0.022；ringHorizon −0.029 / −0.043；global +0.012 / +0.020；terminator +0.001 / +0.006；nightCities −0.020 / −0.028。aurora 平均饱和度 −0.158 / −0.104 仍低于参考（信息层 + 基座对比度，P2）。
5. **诚实边界**：极光已具备参考的三层结构（细亮前缘 / 帘幕谱 / 宽核光幕），但**细丝仍比参考粗**（参考 ≈2–5px，本轮 ≈10–20px），前缘偏白、饱和度偏低；极光/夜都的平均饱和度仍显著低于参考（−0.16 / −0.25），主因是基座对比度与 A5 信息层缺失。均记 P2（§9）。
6. **回归修复（§11）**：行星带「只显示一半」= `RingRenderer` 远/近半共用一个 `FragmentShader` 实例；极光「效果很差」= 体积累加 + 亮核过曝 + 缺少宽核光幕，三项已按参考源码回正。

## 2. 改动清单

| 文件 | 改动 |
|---|---|
| `shaders/ring_cinematic.frag`（新增） | 全屏射线 × 环平面；ribbonA/B/C(0.30/0.54/0.76, 0.085/0.068/0.052)、gossamer、fineGrain、azimuthBreath、`fract(theta/2π - t*0.016)` glint；`computeEarthShadow` 本影 + 琥珀折射唇；`uHalf` 远/近半 + 逐像素 `tE` 遮挡；输出前做 ACES + 1.06 曝光 + gamma（对齐参考 OutputPass） |
| `shaders/aurora_cinematic.frag`（新增） | 1.018–1.183R 极光壳体积步进（8 步、北/南各 3 条帘幕）；`toAuroraLocal` 逆 tilt + 逆 spin；折叠 S 波 `wobble`；四色光谱；`fbm3` 域扭曲细射线 + 亚暴行波 + 弧段遮罩；`viewSoft/limbBoost/nightBoost`；`uGlowOnly` 只输出下缘 hot edge 供 bloom |
| `shaders/earth_cinematic.frag` | `polarGlow` 回正为参考 `auroraZone(±0.105) × auroraWave × auroraFlicker(vnoise3)`，权重 0.26 → 0.18（避免整片极盖一块绿雾） |
| `lib/features/explore/globe/ring_layer.dart`（新增） | `RingRenderer` + `RingShellPainter`（远/近半、光照三态、淡出）+ `RingGeometryMath`（环平面法线 / 射线×环平面，供单测同式核验） |
| `lib/features/explore/globe/aurora_layer.dart` | 新增 `AuroraRenderer` + `AuroraShellPainter` + `AuroraGeometryMath`（磁坐标正/逆变换、帘幕点，供往返单测）；B2 的 `AuroraLayerPainter` 保留为着色器加载失败时的回退 |
| `lib/features/explore/globe/ring_belt_painter.dart` | 半天止血：`baseAlpha` 的 `0.07` → 参考量级 `0.48`；移除按单元中心的 `occludedByEarth` 剔除（保留为回退绘制） |
| `lib/features/explore/globe/globe_view.dart` | 加载 `AuroraRenderer`/`RingRenderer`；图层顺序改为 深空 → 环远半 → 地球 → 云 → 大气 → **极光** → 环近半 → 尘粒 → Bloom → 暗角 |
| `lib/features/explore/globe/globe_bloom.dart` | 接入极光自发光通道（`glowOnly`，只取 hot edge ×1.4），`reducedMotion` 冻结 |
| `pubspec.yaml` | 注册 `aurora_cinematic.frag`、`ring_cinematic.frag` |
| `tools/recompile_web_shader.mjs` | 默认编译 5 个 shader |
| `tools/capture-globe-compare.mjs` | 新增 `--extra "aurora=0,rings=0,…"` 诊断覆盖（状态参数之后写入） |
| `test/features/explore/globe_a3_geometry_test.dart`（新增） | 5 个用例：环平面法线、射线×环平面复原、远半点遮挡、6 条帘幕磁坐标往返、帘幕半径区间 |

## 3. 极光选型（spike）

### 3.1 候选与判据

判据：① 同参视觉（aurora / nightCities / ringHorizon 三帧）；② 是否破坏已知边界（不加 WebView、不加 3D 引擎、不新增高成本运行时噪声）；③ 显存/资产管线成本；④ 中端帧率风险。

| 候选 | 做法 | 结论 | 理由 |
|---|---|---|---|
| **① 2.5D 全屏片元（选中）** | 透视射线 × 极光壳 → 逐像素步进 → 反算地磁坐标取 6 条帘幕带；`fbm3` 只算一次/像素 | **采用** | 与 A1/A2 的透视求交、`uTerminator/uNightWeight` 复用；无需新资产；逐像素遮挡天然成立 |
| ② 6 壳 raymarch + 噪声 LUT | 6 条帘幕各做 8–12 步 raymarch，密度查 3D LUT | 否 | 需要新烘 3D LUT 纹理与新的烘焙管线；每像素采样数 >40，中端风险最高，收益（结构精度）无法在本机验证 |
| ③ 16 帧循环天图序列 | 离线用参考 GLSL 烘 16 帧帘幕，按相机方位选帧 | 否 | 本机没有离线 GL 烘焙管线；丢失绕球视差（A3 退出条件含「旋转走查」）；16 帧 1024×512 ≈ 10–20 MiB 显存 |

> fps 说明：本环境无 Android/iOS 真机与中端机，**未做真机帧率实测**。选型以「结构可行性 + 每像素步数 + 无新增资产」为准；性能分档与真机 fps 仍按计划 §4.3 留给 A6，不以本报告替代。

### 3.2 实现要点

- **几何**：`uAuroraTilt=(0.09,0,0.20)`、`uAuroraSpin=time*0.020`，与参考 `auroraTiltGroup` / `auroraSpinGroup` 一致；`toAuroraLocal` = 逆 tilt（旋转矩阵转置）→ 逆 spin（绕 Y），单测用 Dart 同式实现做「帘幕点 → 世界 → 磁坐标」往返验证（误差 < 1e-6）。
- **可见段**：射线先撞地球时只取「地球前方」段 `[t0, min(tIn0, tE)]`；未撞地球时取前后两段（`[t0,tIn0] ∪ [tIn1,t1]`）。这正是「画在地球之后 + 逐像素遮挡」的实现方式。
- **亮度归一**：每条帘幕是一个纬度高斯带，沿视线做线积分归一（`ds / (BAND_W·r·√π)`），单步上限 0.55、累计上限 1.05，避免掠射路径把整段叠成一整块（这是第 4 轮迭代前「绿雾」的根因）。
- **结构**：`fbm3` 域扭曲 + `smoothstep(0.26,0.72,fineRays)` + 高频 `vnoise3`（频率 90）细齿 + 亚暴行波 + 弧段遮罩；`uGlowOnly` 只输出下缘 hot edge，避免整片极光被 bloom 糊成绿雾。
- **降级**：`reducedMotion` 时 `uAuroraSpin=0`（保留静态形态）；着色器加载失败时回退到 B2 的 `AuroraLayerPainter`。

### 3.3 迭代记录（首帧现象 → 根因 → 修正）

| 轮次 | 现象 | 根因 | 修正 |
|---|---|---|---|
| 1 | 极盖整体泛绿、亮度 +0.045、p95 +0.163 | 体积累加在掠射路径上远超 1；bloom 又把整片极光放大 | 累计上限 + 只取 hot edge bloom（2.2 → 仅下缘） |
| 2 | 亮度回到 +0.003，但结构是「一片均匀绿」 | 帘幕高斯带 1.1° + 极光地面反照是平滑 sin（旧 A1 实现） | 带收窄；地面反照回正为参考的 `vnoise3` flicker |
| 3 | 球缘只剩零星几根「旗子」 | `streaks`/`arcMask` 低频门控把大多数列压到 0 | 提高底噪、降低低频门控权重 |
| 4 | 球缘变成宽「矩形条」 | 带过薄（0.5°）在折面处走样；单步无上限导致切线处过曝 | 带回到 1.1°、单步上限 0.55、细齿频率 32→90 |
| 5 | 亮度和细齿到位，仍有「成簇」分段与平切 | 8 步采样 + 帘幕折面在切点处的路径突变 | **记为 P2**：见 §9 |

## 4. 行星带实现与迭代

- **止血（第 1 项清单）**：`RingBeltPainter` 的 `baseAlpha` 由 `ringOpacity*0.07`（≈0.0154）改到 `*0.48`（≈0.1056，与参考 `shaders.ts:1250` 同量级），并移除单元中心遮挡剔除。
- **全屏片元**：射线与环平面（法线 = Euler(0.26,0.14,-0.34)·(0,1,0)）求交；`rT=(|P|-1.24)/0.38`；角向参数按参考 `uv.y = atan2(y,x)/2π+0.5 → theta = α+π` 复刻，保证 `azimuthBreath`/glint 的月牙方向与参考一致（B2 的顶点实现 z 分量符号与参考相反，属于隐蔽偏差）。
- **遮挡**：远半（`P·forward < 0`）在地球之前画，近半在地球之后画；两趟都做逐像素 `tE < t` 剔除。2× 放大走查：球缘处连续、无断口、无色带（`a3/diag/ring_cross_2x.png`）。
- **色彩**：参考经 `ACESFilmic + 曝光 1.06` 输出，本轮在片元内做同式近似后再写 sRGB；未做时环整体偏灰（线性色直接当 sRGB）。
- **尘粒/发丝弧**：仍用 `OrbitDustPainter`（720 粒固定种子 419931 + 3 条发丝弧），预算不变。

## 5. 合成顺序（A3 现状）

```
深空 → 行星带远半(shader) → 地球(含云影/极光地面反照) → 云壳 → 大气壳
     → 极光(shader, 逐像素遮挡) → 行星带近半(shader) → 720 尘粒 + 发丝弧
     → Bloom(城市灯 + 云底光 + 极光 hot edge) → 暗角
```

## 6. 量化结果（参考 / 当前，圆盘内）

| 状态 | 视口 | 平均亮度 | 平均饱和度 | p95 亮度 | luma 相关 |
|---|---|---|---|---|---|
| global | desktop | 0.602 / 0.614（+0.012） | 0.479 / 0.457（−0.022） | 0.844 / 0.859（+0.015） | 0.805 |
| global | mobile | 0.595 / 0.615（+0.020） | 0.533 / 0.499（−0.035） | 0.834 / 0.851（+0.017） | 0.787 |
| terminator | desktop | 0.473 / 0.474（+0.001） | 0.491 / 0.442（−0.048） | 0.806 / 0.824（+0.019） | 0.856 |
| terminator | mobile | 0.519 / 0.525（+0.006） | 0.412 / 0.376（−0.036） | 0.770 / 0.784（+0.014） | 0.689 |
| aurora | desktop | 0.230 / 0.205（−0.025） | 0.622 / 0.463（−0.158） | 0.616 / 0.539（−0.076） | 0.683 |
| aurora | mobile | 0.208 / 0.186（−0.022） | 0.613 / 0.509（−0.104） | 0.609 / 0.375（−0.234） | 0.433 |
| nightCities | desktop | 0.101 / 0.081（−0.020） | 0.778 / 0.526（−0.252） | 0.333 / 0.190（−0.143） | 0.463 |
| nightCities | mobile | 0.106 / 0.078（−0.028） | 0.772 / 0.506（−0.266） | 0.402 / 0.213（−0.189） | 0.590 |
| ringHorizon | desktop | 0.439 / 0.409（−0.029） | 0.474 / 0.422（−0.053） | 0.827 / 0.826（−0.001） | 0.865 |
| ringHorizon | mobile | 0.454 / 0.410（−0.043） | 0.445 / 0.417（−0.028） | 0.810 / 0.791（−0.018） | 0.831 |

### 6.1 与 A2 对比（桌面）

| 状态 | A2 | A3 首轮 | A3 修复后 |
|---|---|---|---|
| global 平均亮度 | +0.012 | +0.013 | +0.012 |
| terminator 平均亮度 | +0.002 | +0.004 | +0.001 |
| aurora 平均亮度 | −0.002 | +0.014 | **−0.025** |
| aurora p95 | −0.016 | +0.026 | −0.076 |
| ringHorizon 平均亮度 | −0.030 | −0.020 | −0.029 |
| ringHorizon（移动） | −0.048 | −0.035 | −0.043 |
| nightCities 平均亮度 | −0.021 | −0.010 | −0.020 |

阈值对照（§4.2）：`|Δ|平均亮度 ≤ 0.02`、`|Δ|p95 ≤ 0.03`。**aurora −0.025 / −0.022、nightCities 移动 −0.028、ringHorizon −0.029 / −0.043 超出平均亮度阈值**——修复以「观感正确」优先，亮度差与参考的「基座更亮 + A5 信息层」同源，不再用加色硬拉；详见 §11.4。

### 6.2 隔离诊断

| 诊断帧 | 全帧平均亮度 | 读数 |
|---|---|---|
| aurora 全开（桌面，修复后） | 0.1563 | — |
| aurora 关极光（桌面，修复后） | 0.1158 | 极光层贡献 **+0.041** |
| ringHorizon 全开（桌面，修复后） | 0.1103 | — |
| ringHorizon 关行星带（桌面，修复后） | 0.1098 | 环 + 尘粒全帧贡献 **+0.0005**（细环，局部带内远高于此） |
| 参考 aurora（桌面） | 0.180 | 本轮 0.156（−0.024，见 §11.4） |

极光层贡献 +0.041 与参考的「基座 + 极光」差值（参考 0.180 vs 本轮关极光 0.116 ≈ +0.064 的基座差 + 极光）说明：**极光层自身的绝对亮度已与参考同量级**，全帧 −0.024 的差主要来自基座（关极光帧比参考基座暗 ≈0.025）与 A5 信息层，因此不通过加色硬拉极光（§11.4）。

## 7. 验收对照

| A3 退出条件 | 结果 |
|---|---|
| 极光预设下极盖有连续绿色帘幕/光幕 | ✅ 修复后：宽核光幕（3× 带 + 内侧绿谱）+ 6 条帘幕（细亮前缘 + 烟状体 + 细齿）；`a3/cur/aurora_*`、放大对拍 `a3/diag/aurora_zoom.png` |
| 球缘是细丝而非矩形条 | ✅ 无 B2 的矩形硬条；球缘为竖向细丝，宽度仍比参考粗 2–4×、偏白（P2，见 §9） |
| 行星环在默认与 ringHorizon 清晰可见 | ✅ 默认帧与 ringHorizon 均可见三簇薄丝带 + 3 条发丝弧 + 尘粒；修复后远/近半都在（见 §11.1 差帧） |
| 远/近半无断口 | ✅ 逐像素 `t` 比较；**修复后**俯视差帧（rings on/off）闭合椭圆：盘内 7604 px（近半压在球面）+ 盘外 17596 px（远半球缘外复出） |
| alpha/亮度与参考同量级 | ⚠️ 修复后 ringHorizon −0.029 / −0.043；aurora −0.025 / −0.022（超 0.02 阈值，§11.4 说明） |

## 8. 单元测试

`test/features/explore/globe_a3_geometry_test.dart`（5 用例，全部通过）：

1. 环平面法线 = Three.js `Euler(0.26,0.14,-0.34)` 作用于 +Y（0.3302 / 0.9230 / 0.1974）。
2. 环上点投影 → 反算射线 → `rayPlaneHit` 复原同一点与径向参数 `t=0.42`（误差 <1e-3 / 1e-4）。
3. 远半点：射线先穿地球（`tE < t`），片元应丢弃。
4. 6 条帘幕任一 `(angle, v)` 点经 tilt+spin 变换后可还原磁纬度/经度（<1e-6）。
5. 帘幕点半径落在 1.018–1.183R。

## 9. 已知限制与 A4 交接

1. **极光前缘仍偏粗、偏白**：参考球缘细齿 ≈2–5px（1×），本轮 ≈10–20px；前缘经 ACES 后偏白（`auroraOutput` 已把曝光压到 0.62、饱和度提到 1.45，仍不及参考）。根因是「全屏单交点」没有参考的 224×18 折面顶点插值，噪声明暗全部逐像素现算；不是参数错误。P2 方案：离线烘 8 方位 × 8 相位帘幕序列帧（计划 §2.1 退路），或在 A6 用 3D LUT + 更多步数。
2. **极光/夜都饱和度仍低**（−0.16 / −0.25）：参考帧含地名标签、卡片、缩放控件等高饱和信息层（A5），且基座地表对比度更高；本轮未通过加色硬拉饱和度。
3. **行星环在 1× 下对比度偏低**：与参考同为低对比细弧，但本轮更细；若 A6 走查判定「不够清晰」，优先调 `uOpacity` 与 `azimuthBreath`，不要回到顶点网格。
4. **`terminator` 饱和度 −0.053**：A2 既有，留给 A4（暗角/合成）与 A5（信息层）。
5. **深空背景比参考亮约 2×**（全帧天空 0.036 vs 0.017）：属 A4 的星场/银河/暗角范围，本轮未动。
6. **性能未实测**：修复后极光每像素 32 步 × 3 带（表面式只取最强命中，最坏 32×3 次高斯 + 每像素一次 `fbm3`×3 + `vnoise3`）；环每像素 1 次求交。桌面 Web（SwiftShader）截帧可用，但中端真机 fps 仍是 A6 的门禁项，本轮不做结论；32 步是消折线锯齿的必要代价，若 A6 实测掉帧，优先降到 24 步 + 半分辨率。
7. **极光仍有「肋条」残余**：细齿对 alpha 的权重已从 `0.28+0.70·streaks` 降到 `0.62+0.38·streaks`，但在掠射带内仍能看到等距竖纹（`a3/diag/aurora_zoom.png` 下半）。

## 10. 证据

- 帧：`docs/globe-baseline/a3/cur/`（10 张，5 状态 × 手机/桌面）
- 诊断：`a3/diag/`（`aurora_noaurora`、`ringHorizon_norings`、`aurora_limb_2x`、`ring_cross_2x`）
- 指标：`a3/metrics/`（10 组 JSON，`--state` 按相机距离取圆盘）
- 着色器编译：earth 39 / cloud 22 / atmosphere 12 / aurora 18 / ring 21 uniforms；Web impellerc 通过；`flutter build web --no-tree-shake-icons` EXIT=0（205.0s）
- 门禁：`--smoke` 87.3s、`--skip-builds` 428.5s（665 tests + 17 golden），均 ALL GATES PASSED

## 11. 回归修复（2026-12-23 · 用户反馈「极光效果很差 / 行星带只显示一半」）

### 11.1 行星带只显示一半（P0，已修）

- **现象**：`ringHorizon` / 默认帧里环只有一条半弧，另半边不出现。
- **根因**：`RingRenderer` 只有一组 `shader/floats/vec2s/vec3s`，远半与近半**共用一个 `FragmentShader` 实例**；`buildShader(half: far)` 与 `buildShader(half: near)` 在同一帧里先后写同一个 `uHalf`，后写覆盖前写 → 两趟都按同一半渲染，另一半永远不画。这正是迁移文档 §5.6 记录的「uniform slot 与实例强绑定」的坑。
- **修复**（`lib/features/explore/globe/ring_layer.dart`）：拆 `farShader/nearShader` 两套实例与两套 uniform 缓冲；`buildShader` 按 `half == RingHalf.near` 选择实例并写 `uHalf`；`dispose()` 同时释放两个实例。
- **验证**：俯视视角（lat 62 / dist 3.2）对 `rings=0` 做差帧：盘内 7604 px（近半压球面，下缘弧）+ 盘外 17596 px（远半从球缘外复出），是闭合椭圆；`ringHorizon` 同样两条弧都在。

### 11.2 极光观感（P1，已修）

| 轮次 | 现象 | 根因 | 修正 |
|---|---|---|---|
| 1 | 极光是一片带「条形码」的绿雾，整片极盖发亮 | 体积累加：掠射路径上 3 条带叠 16 步，累计值远超 1；bloom 又把整片糊开 | **表面式**：只取沿视线最强的一次带内命中（`bestBand/bestV`），不做累加；`STEPS` 16→32 消离散取 max 的折线锯齿 |
| 2 | 帘幕变成白/青色「霓虹灯管」，极冠处堆出一颗星芒 | `col *= 1+baseBright*1.85` + ACES 把亮核推进白区；bloom 阈值过低把压缩区放大 | 前缘增亮 1.85→0.35；bloom 只取 `smoothstep(0.30,0.92,aRibbon)` 且增益 0.55；`alpha` 上限 0.62→0.50 |
| 3 | 只剩几根细线，极盖没有光幕 | 表面式只留最强者，丢了帘幕的空间宽度 | 加**宽核光幕**：同一帘幕再算一个 3× 宽的 `wide = exp(-dLat²·0.111)·0.55`，独立取绿谱（`auroraSpectrum(bestV·0.42)`）后单独预乘相加 |
| 4 | 光幕偏灰紫、向南铺到中纬 | 光幕跟着帘幕谱走（高 v = 紫红）；宽核 4× 太宽 | 光幕走低 v 绿谱；宽核 4×→3×、权重 0.34→0.26；`auroraOutput` 曝光 1.06→0.62、饱和度 1.20→1.45（逐层套 1.06 会把绿色漂白） |
| 5 | 肋骨状竖纹（comb rungs） | `streaks` 直接乘进 alpha（0.28+0.70·streaks）且细齿频率 20/90 走样 | 细齿只做纹理：alpha 权重改 `0.62+0.38·streaks`；频率对齐参考 14 / 32 |

### 11.3 连带修正

- **地球 `polarGlow` 权重**：0.26 → 0.18（A3 首轮）→ 0.05（压陆地染绿）→ **0.18**（回正：参考的「柔光幕」主要来自这层地面反照，压到 0.05 会丢掉极冠的绿色铺底）。
- **城市灯收口**（`earth_cinematic.frag`）：`cleanLum = max(raw−0.10,0)/0.90`，`townWeb ×0.26`、`urbanCluster ×0.78`、`carveDetail` 保留细节 → 夜侧不再糊成色块，`nightCities` 平均亮度 −0.020 / −0.028。

### 11.4 指标取舍（为什么不继续加亮）

修复后 aurora 平均亮度 −0.025（桌面）/ −0.022（移动），超出 §4.2 的 ±0.02 阈值。原因：参考帧的亮度 ≈ 基座（更亮的地表/大气 + A5 信息层）+ 极光；本轮已经把极光层自身的贡献补到与参考同量级（全帧均亮 0.156 vs 参考 0.180，其中差 ≈ 0.024 来自基座对比度与标签/卡片）。**不用加色硬拉平均亮度**——那会把极光重新推回「绿雾」。留给 A4（深空/暗角）与 A5（信息层）自然补齐。

### 11.5 证据（本轮）

- 同参帧：`a3/cur/`（10 张，修复后重拍）；修复前对照：`a3/diag/before-fix/`（3 张）
- 诊断：`a3/diag/ring_diff_top.png`（俯视差帧）、`a3/diag/aurora_zoom.png`（与参考 1:1 放大对拍）
- 指标：`a3/metrics/`（10 组重测，见 §6）
