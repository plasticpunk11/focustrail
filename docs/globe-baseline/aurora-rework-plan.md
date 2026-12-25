# 极光返工执行计划（方案 B：用「面」代替「体」）

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 上游 | `docs/globe-baseline/aurora-method-diagnosis.md`（复检结论：表示法问题） |
| 选择 | **方案 B**：解析求交 6 张帘幕面 + 逐命中加色 + 几何 billow；同时修时钟与 bloom 假光幕 |
| 范围 | 仅 `?globePoc=1` 的 POC（未接探索页）；`AuroraLayerPainter`（B2 回退）不动 |
| 回退 | 单文件回退 `git checkout -- shaders/aurora_cinematic.frag lib/features/explore/globe/globe_view.dart`（本轮不提交） |

## 0. 为什么选 B

| 方案 | 观感上限 | 成本 | 风险 | 结论 |
|---|---|---|---|---|
| A 止血（修时钟/viewSoft/去假光幕/多尺度 bloom） | 中：会动、有面，但视角依赖与叠层问题仍在 | 0.5–1 天 | 低 | 作为 B 的附带产物，不单独做 |
| **B 解析求交 + 逐命中加色** | 高：清晰轮廓、真实叠层、几何动效、视角无关 | 2–3 天 | 中：求根稳定性、移动端成本 | **采用** |
| C 序列帧 | 最高（直接烘参考） | 2 天 + 8×8 资产与显存 | 高：视差丢失、内存 | 不采用 |

选择依据（来自诊断报告 §2/§3）：
- 参考的「清晰」来自**面**（有边界、有真实遮挡、6 层可叠加），「动」来自**顶点形变**；这两件事都能用「隐式面 + 解析求交」在 FragmentProgram 内等价实现；
- 体积壳的两种形态（累加 → 绿雾；取 max → 塌层 + 视角依赖）都已被实测证明不可收敛；
- 求交成本低于现状（6 条 × 约 8 采样 vs 32 步 × 3 带）。

## 1. 目标 / 非目标

**目标**
1. 极光恢复成 6 张有边界的帘幕：正面成面、球缘立得住、交叉有叠压。
2. 有可观测动效：轮廓随 `uTime` 形变（billow）+ 亚暴行波 + 细丝流动。
3. 视角无关：lat 20 与 lat 68 都能看到极光（不再"拖一下就没了"）。
4. 去掉「把 bloom 烘进 alpha」的假光幕；前缘锐度回到参考量级。
5. 冻结语义不变：`frozen=1` 仍是 t=0 静态帧，`reducedMotion` 仍冻结。

**非目标**
- 不做序列帧、不引新引擎、不改 WebView 约定。
- 不做最终 HDR 合成（逐层 tone map 仍是 P2 边界，本轮只把极光层内部改成「一次编码」）。
- 不做真机 fps 结论（留给 A6）；本轮给成本估算与降级开关建议。

## 2. 技术设计

### 2.1 面方程（与参考 `createAuroraOvalGeometry` 同式）

帘幕 `c = (latC, h, wave, seed, poleSign)`，参数 `θ∈[0,2π)`、`v∈[0,1]`：

```
R(v)   = 1.018 + pow(v, 1.08) * h
wob    = sin(2θ+s)*wave + cos(4θ-1.4s)*(wave*0.58)
       + sin(7θ+2.3s)*(wave*0.34) + cos(11θ-0.9s)*(wave*0.16)
drift  = sin(3θ+0.45t+s)*0.032 + sin(8θ-0.34t+1.9s)*0.016
       + cos(14θ+0.24t-0.7s)*0.007                 // 参考顶点 billow
lat    = latC + poleSign * (wob + K * drift * (0.25 + 1.05v))
K      = 0.87   // 水平位移 → 纬度变化（|Δlat| ≈ sin(lat)/r * Δρ）
P      = R(v) * (cos(lat)cosθ, sin(lat), cos(lat)sinθ)  → tilt(0.09,0,0.20) → spin(t*0.02)
```

> `drift` 在参考里是沿水平径向外移；在隐式面里等价成「|lat| 减小」的纬度扰动（同振幅、同相位），保留轮廓起伏。这条差异写进报告，不假装逐顶点一致。

### 2.2 求交（每帘幕）

1. 视线与半径区间：解 `|eye+dir·t|² = Rb²` 与 `(Rb+h)²`，取 `t∈[tA,tB]`，再与 `t < tE`（地球近交点）求交；空则跳过。
2. 粗判：在 `tA/tB/最接近原点处` 取 3 点算纬度，若与 `latC ± (maxWob+maxDrift)` 不重叠则跳过（绝大多数像素在这里出局）。
3. 在可见段均匀取 `K=8` 点，算 `F(t)=lat(p(t)) − latTarget(θ(p(t)), v(p(t)), t)`；符号变化处二分 4 次。
4. 每个根：`v=((|p|−Rb)/h)^(1/1.08)`，按参考公式累加 `col·alpha` 与 `alpha`。

**加色是顺序无关的**：参考是 AdditiveBlending + `depthWrite=false` + `depthTest=true`，帘幕之间不做排序、只被不透明几何（地球）遮挡。因此这里逐命中累加即可，不需要排序数组，也不会出现「赢家切换」。

### 2.3 着色（与参考逐项对齐）

```
vGrad     = smoothstep(0,0.09,v) * pow(1-v,1.65)
viewSoft  = mix(0.32,1,smoothstep(0.05,0.58,|dot(nOrth, V)|))   // 正面亮
limbBoost = 0.78 + 0.65*(1-|dot(nOrth,V)|)
nightBoost= mix(mix(0.85, mix(1.30,0.16,smoothstep(-0.18,0.36,ndl)), uTerm), 1.25, uNightWeight)
streaks   = smoothstep(0.24,0.78,fbm3(cosθ*14,sinθ*14,t*0.18+warp*3.1))
          * (0.62 + 0.38*vnoise3(cosθ*32,sinθ*32,t*0.26))
alpha     = vGrad*(0.28+0.95*streaks)*arcMask*substorm*nightBoost*viewSoft*limbBoost*uOpacity*0.56
col       = 光谱(v) * (1 + baseBright*0.85*substorm)
```

- `streaks/warp/arcMask/substorm` 每像素算一次（用主命中的 θ），几何项逐命中累加；
- 删除 `wide veil`、删除 `faceFade`；
- 输出：累加后的**线性**色 `rgbLin` 与 `a`，最后统一 `sRGB(ACES(1.06*rgbLin))`，再按预乘 `min(disp, a)` 输出；去掉每层的 0.62 曝光与 1.45 饱和 hack（若抓帧偏暗，只用单一全局增益标定，不再改饱和）。

### 2.4 动效与时钟

- `globe_view.dart`：Ticker 条件从 `autoRotate && !reduceMotion` 改为 `frozenTime == null && !reduceMotion`；`reducedMotion` 时 `uAuroraSpin=0` 且 `uTime` 冻结（沿用现有语义）。
- 拖拽惯性随 Ticker 恢复（`GlobeController.tick` 已在，只是从未被调用）。
- 说明：POC 会持续重绘；A5 接产品时再加 `animate` 门控（计划 §4.3 的「静置 0fps」在 A6 验收）。

### 2.5 Bloom

- 本轮只把**主通道**的假光幕删掉（这是"糊"的主因），bloom 保持单档 `saveLayer + blur(σ=8/12)` + 预乘加色；
- 极光 glow 通道沿用几何求交，但命中第一条后 `break`（节省约一半）；
- 若抓帧显示光晕过硬，再加第二档；本轮不预先加倍成本。

## 3. 文件影响

| 文件 | 动作 |
|---|---|
| `focustrail_flutter/shaders/aurora_cinematic.frag` | 重写：6 帘幕面求交 + 逐命中加色 + 参考着色 + 单一输出编码 |
| `focustrail_flutter/lib/features/explore/globe/globe_view.dart` | Ticker 与 `autoRotate` 解耦 |
| `focustrail_flutter/lib/features/explore/globe/aurora_layer.dart` | 新增 `AuroraSurfaceMath`（与片元同式，供单测/文档）；`AuroraRenderer` 不变 |
| `focustrail_flutter/test/features/explore/globe_a3_geometry_test.dart` | 新增 3 个用例：面点可被同式求交复原、多折面多次命中、v 由半径反解 |
| `docs/globe-baseline/aurora-rework-report.md` | 新增：改动、同参帧、指标、残差 |
| `docs/globe-baseline/aurora-method-diagnosis.md`、`docs/explore-globe-route-a-fidelity-plan.md` | 回写执行状态 |

## 4. 执行步骤（每步可验证）

- [x] S1 时钟解耦：Ticker 条件改为 `frozen == null && !reduceMotion`；**并补 `_onTick` 的 `setState`**（只推进时间不会重绘）。`frozen=1` 仍 t=0。
- [x] S2 着色器重写 + Web 编译通过（`flutter build web` 成功）。
- [x] S3 Dart 同式镜像与单测通过（8 用例，含面点复原 / 壳内半径 / 折面多命中）。
- [x] S4 抓帧校准：
  - `frozen=1` 同参 aurora / global 及隔离开关帧；
  - aurora 状态 t=0/2/4（掩码内 4s 帧差 0.0797，掩码外 0.0038）；
  - lat 20 / lat 68（dist 3.68 完整球体，新增亮度 0.0118 / 0.0489）；
  - 前缘 10–90% 从 12px → 2px。
- [x] S5 指标与文档：`aurora-rework-report.md`（含对诊断报告 lat 20 取景错误的更正）。
- [x] S6 门禁：`--smoke` ALL GATES PASSED（176.8s）；`--skip-builds` ALL GATES PASSED（654.6s，678 tests + 17 golden）。

## 5. 验收（量化）

| 项 | 阈值 | 现状（基线） |
|---|---|---|
| 动效存在 | t=0/4 帧差 max>0 且差异像素占比 >1% | 0（像素完全相同） |
| 结构清晰 | 圆盘 `mean|grad|` ≥ 0.020；极光前缘 10–90% ≤ 8px | 0.0097；≈12px |
| 视角稳定 | lat 20 极光新增平均亮度 ≥ 0.008（盘内） | 0.0023 |
| 球缘 | 可见侧 1.02R 外有 >0.02 的贡献 | 0 像素 |
| 叠层 | 投影重叠区至少 2 条帘幕可分辨 | 无（max 塌层） |
| 亮度 | aurora 桌面盘内平均亮度 0.205–0.240（参考 0.230） | 0.205 |
| 饱和度 | 比现状 +0.05 以上 | 0.463（参考 0.622） |
| 冻结 | `frozen=1` 两帧完全一致；`reducedMotion` 无相位推进 | 保持 |

> 亮度/饱和度只作护栏，不用「加色硬拉」换指标；结构项优先。

## 6. 风险与对策

| 风险 | 对策 |
|---|---|
| 求根在掠射/折面切点处不收敛或漏根 | 8 采样 + 4 次二分；粗判用 ±(wobMax+driftMax) 外扩 20%；单测覆盖「面点复原」与「多命中」 |
| 移动端成本 | 逐帘幕早退 + 命中 1 次即 break（glow）；报告给每像素采样上限；A6 可再降 K |
| 颜色标定漂移 | 只允许一个全局增益；不改饱和度；5 状态同参复测 |
| Web shader 编译差异 | 重写不用动态数组索引、不用 UBO；只用已有 uniform；先 `flutter build web` 验证 |
| 时钟改动导致意外重绘 | 只影响 POC 入口；`frozen=1` 捕获路径不变；golden 不涉及该页 |

## 7. 完成定义

1. 上表 8 项全部有实测证据（帧/指标/单测）。
2. `--smoke` 与 `--skip-builds` 通过。
3. `aurora-rework-report.md` 写清「与参考仍存在的差异」（纬度扰动代替水平 drift、逐层 tone map、单档 bloom、真机 fps 未测），不把近似写成 1:1。
