# A1 地球本体保真 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-globe-route-a-fidelity-plan.md` §3 A1、§4 验收、§1.2 第 6/9/11 项 |
| 状态 | **A1 代码完成**；A2 起待执行 |
| 对比真源 | `docs/globe-baseline/hw-v2/`（AMD D3D11 硬件 GPU，5 状态 × 2 视口） |
| 本轮帧 | `docs/globe-baseline/a1/cur/`（10 张）、`docs/globe-baseline/a1/diag/`（4 张诊断） |
| 指标 | `docs/globe-baseline/a1/metrics/`（10 组 JSON，`--state` 按状态取相机距离） |
| 门禁 | `--smoke` ALL GATES PASSED（149.1s）；`--skip-builds`（全量测试 660 + golden）ALL GATES PASSED（351.5s） |

## 1. 结论

1. **§1.2 第 6/9/11 项的公式偏差已逐项改回**：极冠 80.1–84.0°、海陆阈值 0.22–0.62 / 白底 0.84–0.96 / spread 0.04–0.12、晨昏三带 7.2/8.2/6.2 与权重 .25/.23/.29、Fresnel `pow 4.4 × 0.38 × 0.72`、`nightVis` `1 − smoothstep(−0.19, 0.05, ndl)`。
2. **投影由正交改为透视射线-球求交**。旧实现把屏幕 `p` 直接当球面法线，桌面 1440×900 下 0.5R 处重投影偏差 **45.1px**、0.9R 处 **28.8px**；改后像素→射线→球面→重投影闭合 <0.01px，5 个特征点经纬度往返 ≤0.01°（单测 `test/features/explore/globe_a1_perspective_test.dart`）。
3. **城市灯改用参考 `hash31/vnoise3` 微观闪点 + 缓慢 twinkle**；4K 档下 nightCities 城市灯实测 662 个暖色连通块，**中位 1×1px，85.6% ≤3px，p90 3×4px**，符合「1–3px 锐点」。
4. **纹理分档落地**：桌面/大屏加载 4K day/night（抓帧资源清单已核对），移动与低配仍 2K；采样由 `FilterQuality.low` 升到 `medium`（mipmap 预过滤，抑制海岸线与星点缩小闪烁）。
5. **地球本体（关云诊断帧）已收敛**：global 盘面 亮度 +0.018、饱和度 +0.024、p95 +0.037；加入当前过渡烘焙云后为 +0.034 / −0.026 / +0.037。剩余差异可归因到 A2（云/大气/泛光）与 A3（极光），见 §5。
6. **夜色明显变黑**：nightCities 平均亮度 0.101 vs 参考 0.101（桌面，Δ0.000）；深海夜面由 (0.036, 0.085, 0.123) 压到 (0.028, 0.056, 0.072) sRGB（参考 (0, 0.012, 0.036)）。

## 2. 改动清单

| 文件 | 改动 |
|---|---|
| `focustrail_flutter/shaders/earth_cinematic.frag` | 透视求交（新增 `uDistance`）、`hash31/vnoise3`、城市灯 twinkle、极冠 80–84°、海陆阈值、晨昏三带、Fresnel、nightVis、海面基色校准、夜间海面压黑、极光地面反照收窄、云过渡上限 0.15 |
| `focustrail_flutter/lib/features/explore/globe/globe_renderer.dart` | `GlobeTextureTier {high, medium}` + `resolveTier/detectTier`；4K/2K 资产表；`uDistance` 绑定；采样 `FilterQuality.medium` |
| `focustrail_flutter/lib/features/explore/globe/globe_controller.dart` | `unproject` 改为透视射线求交（B4 命中/标注前置） |
| `focustrail_flutter/lib/features/explore/globe/globe_projection.dart` | 新增 `rayForPixel`（与片元同式，供环/极光/标注共用） |
| `focustrail_flutter/lib/main.dart`、`globe_view.dart` | POC 测试参数 `tier=high|mid`；`GlobePocView.textureTier` |
| `tools/capture-globe-compare.mjs` | 等待条件兼容 4K/2K 资产前缀 |
| `tools/globe_compare_metrics.py` | 新增 `--state`/`--dist`，圆盘遮罩按状态相机距离计算（旧版 nightCities/aurora/ringHorizon 用 3.68 的遮罩偏小） |
| `test/features/explore/globe_a1_perspective_test.dart` | 新增：像素闭合、5 特征点、正交误差>3px 依据、纹理分档 |

### 2.1 关键公式（现状）

```glsl
// 透视射线-球求交
float camDist = max(uDistance, 1.001);
float tanEdge = inversesqrt(camDist * camDist - 1.0);   // tan(asin(1/d))
vec3 rayDir = normalize(uCamRight * (p.x * tanEdge) + uCamUp * (p.y * tanEdge) - uCamForward);
float tHit = camDist * cosAxis - sqrt(camDist * camDist * cosAxis * cosAxis - (camDist * camDist - 1.0));
vec3 Ngeom = normalize(uCamForward * camDist + rayDir * tHit);
vec3 V = normalize(uCamForward * camDist - Ngeom);
```

- 极冠：`poleCapW = smoothstep(0.985, 0.9945, abs(Ngeom.y))`（80.1–84.0°），不再覆盖 66–76°。
- 海陆：`waterMask = 1 − smoothstep(0.22, 0.62, land)`；白底 `smoothstep(0.84, 0.96, rawMin) × (1 − smoothstep(0.04, 0.12, rawSpread))`。
- 晨昏三带：`7.2 / 8.2 / 6.2`，权重 `0.25 / 0.23 / 0.29`。
- Fresnel：`pow(1 − ndv, 4.4) × 0.38 × 0.72`。
- 城市灯：`vnoise3(Ngeom × 240 + t·0.18)` 生成 1–3px 闪点；`vnoise3(Ngeom × 55 + t)` 做 ±20% 缓慢 twinkle。

## 3. 海面与夜间底色校准（对参考帧反推）

排查发现：地球本体的主要残差集中在**海面**，陆地色差 ≤0.05。

| 区域（桌面 global） | 参考 sRGB | 改前 sRGB | 改后 sRGB（关云） | 改后（过渡云开） |
|---|---|---|---|---|
| 印度洋（620–780, 600–720） | (0.010, 0.549, 0.708) | (0.289, 0.681, 0.809) | (0.034, 0.546, 0.689) | (0.164, 0.578, 0.704) |
| 南大洋（600–850, 700–780） | (0.053, 0.515, 0.671) | (0.194, 0.620, 0.777) | (0.068, 0.529, 0.669) | (0.119, 0.541, 0.674) |
| 阿拉伯半岛（陆地对照） | (0.766, 0.769, 0.703) | (0.778, 0.806, 0.723) | 不变 | 不变 |

> 关云后海面 G/B 与参考差 ≤0.03，红通道 +0.02；带过渡云时红/绿被云的白底拉高，属 A2 的云壳替换范围。

导出 tokens 的 `#4aa8d1 / #69c2e0` 直接使用会让深海红通道高 0.28、整体亮约 0.15 luma。以 hw-v2 深海目标 (0.010, 0.549, 0.708)、高纬 (0.053, 0.515, 0.671) 反解 ACES + 2.2 gamma（含 shader 内 0.95 海面系数）得到：

| 常量 | 改前（linear-as-sRGB） | 改后 | 说明 |
|---|---|---|---|
| `SEA_DEEP` | (0.0666, 0.4017, 0.6458) | (0.006, 0.404, 0.524) | 高纬深海 |
| `SEA_MID` | (0.1443, 0.5497, 0.7523) | (0.021, 0.472, 0.620) | 赤道海面 |
| `SEA_SHELF` | (0.7755, 0.9153, 0.9315) | 不变 | 陆架奶油色 |

> 这是 A1 唯一一处「以硬件参考帧反推、而非 tokens 直接给出」的常量；`cinematic_tokens` 保留原值不动，偏差与推导记录在本节。

夜间海面：`uNightOcean × 0.22`、日间反照项 `dayCol × 0.014 × mix(0.20, 1.0, nightLandW)`，陆地夜面不变。nightCities 深海由 (0.036, 0.085, 0.123) → (0.028, 0.056, 0.072)，参考 (0, 0.012, 0.036)。

极光地面反照：`auroraZone = exp(−((|N.y| − 0.918)/0.055)²)`（约 63–70° 磁纬带）。改前 0.90/0.105 的宽带在欧洲上空形成整片绿雾（aurora 视图 europe 区 G 0.383 vs 参考 0.154），收窄后 0.248，且 aurora 盘面平均亮度回到 0.231 vs 0.230。

## 4. 4K WebP 质量对照

用 NE2 z4 全 256 张瓦片按 `tools/bake_globe_assets.py` 同步重投影到 4096×2048 作为无损源，比较 WebP 编码：

| 质量 | 体积 | PSNR（vs 4096 源） |
|---|---|---|
| q88 | 431 KB | 44.04 dB |
| **q90（现值）** | **490 KB** | **45.19 dB** |
| q92 | 558 KB | 46.24 dB |
| q95 | 715 KB | 47.76 dB |
| q98 | 889 KB | 49.21 dB |
| lossless | 2697 KB | — |

结论：q90 已达 45.2dB，远高于「近无损」经验阈值（≈42dB），体积仅 490KB；**维持 q90**，不重烘资产。2K 派生（q88，120KB，42.7dB）同样保留。

## 5. 同参指标（参考 / 当前）

圆盘内统计；`--state` 使用对应相机距离（global 3.68、terminator 3.05、aurora 2.38、nightCities 2.22、ringHorizon 4.35）。

| 状态 | 视口 | 平均亮度 | 平均饱和度 | p95 亮度 |
|---|---|---|---|---|
| global | desktop | 0.602 / 0.635（+0.034） | 0.479 / 0.453（−0.026） | 0.844 / 0.881（+0.037） |
| global | mobile | 0.595 / 0.630（+0.035） | 0.533 / 0.499（−0.035） | 0.834 / 0.857（+0.024） |
| terminator | desktop | 0.473 / 0.510（+0.037） | 0.491 / 0.429（−0.062） | 0.806 / 0.844（+0.038） |
| terminator | mobile | 0.519 / 0.554（+0.035） | 0.412 / 0.364（−0.048） | 0.770 / 0.793（+0.022） |
| aurora | desktop | 0.230 / 0.231（+0.002） | 0.622 / 0.467（−0.155） | 0.616 / 0.587（−0.029） |
| aurora | mobile | 0.208 / 0.201（−0.007） | 0.613 / 0.504（−0.109） | 0.609 / 0.459（−0.150） |
| nightCities | desktop | 0.101 / 0.101（0.000） | 0.778 / 0.516（−0.262） | 0.333 / 0.194（−0.140） |
| nightCities | mobile | 0.106 / 0.086（−0.020） | 0.772 / 0.486（−0.286） | 0.402 / 0.203（−0.200） |
| ringHorizon | desktop | 0.439 / 0.448（+0.009） | 0.474 / 0.427（−0.048） | 0.827 / 0.851（+0.024） |
| ringHorizon | mobile | 0.454 / 0.453（−0.001） | 0.445 / 0.411（−0.034） | 0.810 / 0.813（+0.003） |

### 5.1 地球本体隔离诊断（关键）

| 诊断帧 | 平均亮度 | 平均饱和度 | p95 | 对应参考 |
|---|---|---|---|---|
| global，关云（`clouds=0`，桌面） | 0.620（+0.018） | 0.503（+0.024） | 0.881（+0.037） | 0.602 / 0.479 / 0.844 |
| nightCities，关极光（`aurora=0`） | 0.096（−0.005） | 0.506 | 0.172 | 0.101 |

读数：
- **global 的 ±0.02 亮度/±0.03 饱和度门槛在地球本体层面已达到**（+0.018 / +0.024）；带上过渡云后 +0.034 / −0.026。
- p95 仍 +0.037：高光略热，属 ACES + 缺失 Bloom（参考硬件路径有 UnrealBloom 0.17/阈值 0.90）的合成差异，A2 处理。
- nightCities 平均亮度已对齐；饱和度指标在夜空场景不可直接比（参考 49% 圆盘像素近黑，saturation 公式在近黑像素上趋 1）。视觉检查：城市灯为锐点、夜面近黑，符合 A1 目标。

### 5.2 残差归因

| 残差 | 归因 | 批次 |
|---|---|---|
| global/terminator 平均亮度 +0.034~+0.037，饱和度 −0.026~−0.062 | 过渡烘焙云（大块软白）+ CPU 大气外晕（蓝青渐变过强）+ 无 Bloom | A2 |
| p95 +0.037 | 无 Bloom/OutputPass；球缘 Fresnel 由 painter 叠加 | A2 |
| aurora 饱和度 −0.155、p95 −0.15（mobile） | 极光仍是 192×12 顶点色硬条，无 fbm 细射线/亚暴 | A3 |
| nightCities p95 −0.14~−0.20 | 参考帧含地名标签/卡片等高亮 UI；本轮不含 | A5 |
| ringHorizon 饱和度 −0.048 | 行星环 alpha 仍为旧 painter（A3 首项止血） | A3 |

## 6. 检查与证据

- 单测：`globe_a1_perspective_test.dart`（4 项）、`globe_camera_test.dart`、`globe_b2b3_geometry_test.dart` 全通过（16 tests）。
- 门禁：`node tool/run_gates.mjs --smoke` → ALL GATES PASSED（format / analyze / check-layers / fn-scan / smoke tests）；`node tool/run_gates.mjs --skip-builds` → ALL GATES PASSED（全量 660 tests + golden 17 tests）。
- 抓帧资源清单（`capture-globe-compare.mjs` 输出）：桌面命中 `earth_day_4k.webp` + `earth_night_4k.jpg`；手机命中 2K。分档按预期生效。
- 城市灯：nightCities 桌面暖色连通块 662 个，中位 1×1px，85.6% ≤3px，p90 3×4px；最亮像素 0.90。
- 极区：`poleCapW` 只在 |N.y| ≥0.985（≥80°）生效；aurora 视图 70°N 陆地为陆地色，无整片蓝盖。

## 7. 已知限制

1. **抓帧渲染器**：POC 帧仍走 SwiftShader（`capture-globe-compare.mjs` 默认），参考帧为 AMD D3D11。CanvasKit 软件光栅与硬件在 AA/采样上有差异，指标用于趋势与结构验收，不等同逐像素。
2. **海面基色是反推值**：参考项目的 `tileLayer` 海面推导源码已不在本机，`SEA_DEEP/SEA_MID` 由 hw-v2 帧反解得到；若后续拿回参考源码，应以源码复核本节的 0.22 海面压黑与基色。
3. **云/大气/极光/环仍是过渡实现**：global/terminator 的亮度残差与 aurora 饱和度残差分别留给 A2/A3，不在 A1 内「调参掩盖」。
4. **4K 显存**：桌面高配 day+night 4K 解码约 67MiB（另有 2K 辅助贴图），移动端仍 2K；A6 做真机内存与首帧实测。
5. **采样质量取 medium 而非 high**：`high`（bicubic）在 Impeller/Web 上开销与行为不一致；`medium` 提供 mipmap 预过滤，已满足 4K→349px 缩小的抗闪烁需求。若 A2 实测边缘仍闪，再试离线预过滤。
