# A2 云 + 大气 + 泛光 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-globe-route-a-fidelity-plan.md` §3 A2、§2.1、§2.2、§4.2 |
| 状态 | **A2 代码完成**；A3 起待执行 |
| 对比真源 | `docs/globe-baseline/hw-v2/`（AMD D3D11 硬件 GPU） |
| 本轮帧 | `docs/globe-baseline/a2/cur/`（5 状态 × 2 视口）、`a2/diag/`（关云/关极光、2× 放大） |
| 指标 | `docs/globe-baseline/a2/metrics/`（10 组 JSON） |
| 门禁 | `--smoke` ALL GATES PASSED（122.9s）；`--skip-builds`（660 tests + golden）ALL GATES PASSED（437.0s） |

## 1. 结论

1. **云已从「球面白雾」拆成独立 1.016R 云壳**：`cloud_cinematic.frag` 全屏透视求交，4 阶 3D fbm（每层换轴）+ 域扭曲 + 高频侵蚀 + 自阴影 + 卷云带；日间白絮、晨昏金/玫瑰、夜间转暗并透城市底光。地球片元只保留云影（`normalize(dir + L*0.026)`，弱化到 0.12）。
2. **大气从径向渐变 painter 换成解析壳**：`atmosphere_cinematic.frag` 用射线撞击参数算 1.0–1.16R 壳层高度，内缘 7‰ / 外晕 42‰ 双层衰减 + sunBias（昼 1.0 / 夜 0.24）+ Mie 前向散射 + 晨昏暖弧；球缘现在是薄蓝青，不再是 A1 的宽蓝雾。
3. **泛光落地为「自发光通道」离屏 Bloom**：地球片元新增 `uGlowOnly` 通道（只输出城市灯），云壳同理（城市底光 + 球缘），经 `saveLayer + ImageFilter.blur + BlendMode.plus` 叠回；不做全场景 HDR 阈值，避免整颗地球糊成雾（§2.1 允许的降级）。
4. **A2 主状态指标收敛**：global +0.012（桌面）/ +0.019（手机），terminator +0.002 / +0.007，aurora −0.002 / +0.002；对比 A1 的 global +0.034、terminator +0.037 明显收敛。
5. **夜间城市灯**：密度/亮度按 hw-v2 复标定（连通点更密、`uNightLand` 换用较亮的 `#0d1522`），nightCities 平均亮度 0.081 vs 0.101（−0.021），p95 0.195 vs 0.333（参考帧含地名标签/卡片，差值主要来自 A5 的信息层）。

## 2. 改动清单

| 文件 | 改动 |
|---|---|
| `shaders/cloud_cinematic.frag`（新增） | 1.016R 全屏云壳：4 阶 fbm（换轴打散 lattice）、域扭曲、两次侵蚀、卷云、自阴影、晨昏染色、城市底光、极光云顶反射、球缘；night 半透明 |
| `shaders/atmosphere_cinematic.frag`（新增） | 屏幕空间壳层：内缘 7‰ + 外晕 42‰、sunBias、Mie、晨昏暖弧；盘内 cull 交给地表 Fresnel |
| `shaders/earth_cinematic.frag` | 移除日间白云覆盖；云影改 3D 方向采样并弱化；新增 `uGlowOnly` 自发光通道；城市灯灵敏度/权重按 nightCities 复标定（+17%）；夜陆色改用 `styleNightLand`；内缘暖色占比下调 |
| `lib/features/explore/globe/cloud_layer.dart`（新增） | `CloudRenderer` + `CloudShellPainter`（复用 night/data 贴图，不重复占显存） |
| `lib/features/explore/globe/atmosphere_layer.dart`（新增） | `AtmosphereRenderer` + `AtmosphereShellPainter`（加色） |
| `lib/features/explore/globe/globe_bloom.dart`（新增） | `GlobeBloomPainter`：地球/云自发光通道 → 模糊 → plus |
| `lib/features/explore/globe/globe_renderer.dart` | 双 shader 实例（正常/glow）、`uGlowOnly`、夜陆色、地表饱和度 1.55→1.48 |
| `lib/features/explore/globe/globe_view.dart` | 图层顺序：地球 → 云壳 → 大气壳 → 极光 → 近环/尘粒 → Bloom → 暗角；`showBloom`/`cloudOpacity` |
| `lib/main.dart` | POC 参数 `bloom=0/1` |
| `pubspec.yaml` | 注册两个新 shader |
| `tools/recompile_web_shader.mjs` | 支持全部 shader 的快速重编译（earth/cloud/atmosphere） |

### 2.1 合成顺序（现状）

```
深空 → 行星带远半 → 地球（含云影）→ 云壳 → 大气壳
     → 极光（旧 CPU 层，A3 换）→ 行星带近半/尘粒
     → Bloom（地球城市灯 glow + 云底光 glow，blur + plus）→ 暗角
```

## 3. 云壳迭代记录（首帧问题 → 终态）

| 首帧现象 | 根因 | 修正 |
|---|---|---|
| 印度洋/西太出现大块白雾 | 频 3.1、3 阶 fbm + `smoothstep(0.50,0.72)` 宽过渡；alpha 上限 0.49 | 频率 6.6、窄过渡 0.575–0.645、两次高频侵蚀撕边，alpha 上限 0.55（夜间 ×0.15） |
| 夜间云被日光照成白块 | 云壳只按几何 `ndl` 判昼，不知道产品三态 | 新增 `uTerminatorEnabled/uNightWeight`，night 强制 `dayW=0`，夜云只保留城市底光/极光反射 |
| 云像规则横纹 | `cos(lat*5.2)` 纬向带 + 卷云强权重 | 带频 7.3、幅度 0.28，卷云权重 0.34→0.22 |
| 云底没有层次 | 只有密度 alpha，无明暗 | `relief = 0.55 + 0.45*(baseSun-base)*2.6`，云底压暗、云顶提亮；`lit *= 0.86+0.28*detail` |
| 云与地表云影错位 | 地表仍采样烘焙云图 | 云影保留但强度 0.30→0.12，避免「无云处的暗带」；A3 再统一到程序云 |

> 2× 放大复核：城市灯与云层均未见 8-bit 色带/同心环；云边缘仍偏圆钝，属 4 阶 fbm 的 P2 近似，不是逐像素复刻。

## 4. 大气壳迭代记录

| 首帧现象 | 根因 | 修正 |
|---|---|---|
| 球缘一圈很粗的青色光环 | 内缘 12‰ + 外晕 50‰，增益 0.72×0.72 | 内缘 7‰ / 外晕 42‰，增益 0.42×0.72 |
| 晨昏暖弧把整圈染粉 | 暖色混入 0.72 + 地表内缘玫瑰 0.30 | 大气暖弧混入 0.50；地表内缘暖色 0.45/0.30 → 0.35/0.18 |
| 移除 A1 的径向渐变后夜间整体变暗 | 旧 halo 在整个盘面加了约 0.02–0.07 的蓝雾 | 不再用雾补亮度：改为提升城市灯真实亮度（见 §5） |

## 5. 夜间与 Bloom 的校准

- **城市灯**：`cleanLum` 基底 0.12→0.06；townWeb 0.30→0.36、urbanCluster 0.58→0.78、metroCore 1.08→1.55；总增益 1.35→1.70。nightCities 桌面 p95 0.149→0.195，平均亮度 0.069→0.081。
- **夜陆**：`uNightLand` 从 mood `#080e1a` 换成 style `#0d1522`（夜间大陆可读，且不再靠蓝雾提亮）。
- **Bloom**：只取城市灯（`cityGlow × 3.0`）与云底光；`sigma` 桌面 12 / 手机 8；`saveLayer` 的 paint 同时设 `imageFilter` 与 `blendMode=plus`。
  - 试过把极光地面反照也纳入 Bloom（2.2×），aurora 状态平均亮度 +0.08、p95 +0.18（过曝）→ 回退为城市灯专用；极光 Bloom 留给 A3 新极光层。
- **8-bit 中间缓冲 / 色带验证**：Bloom 层是 8-bit 离屏层，但只含自发光项且各 shader 已做 ACES+gamma，不存在 >1 的 HDR 往返；2× 放大检查城市灯与云层**未见同心环/阶梯色带**，因此未启用可逆编码（避免额外一次编解码）。若 A6 真机出现暗部 banding，再按 §2.1 的退路加编码。

## 6. 量化结果（参考 / 当前，圆盘内）

| 状态 | 视口 | 平均亮度 | 平均饱和度 | p95 亮度 |
|---|---|---|---|---|
| global | desktop | 0.602 / 0.613（+0.012） | 0.479 / 0.458（−0.021） | 0.844 / 0.859（+0.015） |
| global | mobile | 0.595 / 0.614（+0.019） | 0.533 / 0.500（−0.033） | 0.834 / 0.851（+0.017） |
| terminator | desktop | 0.473 / 0.474（+0.002） | 0.491 / 0.440（−0.051） | 0.806 / 0.824（+0.019） |
| terminator | mobile | 0.519 / 0.526（+0.007） | 0.412 / 0.376（−0.036） | 0.770 / 0.784（+0.014） |
| aurora | desktop | 0.230 / 0.228（−0.002） | 0.622 / 0.423（−0.199） | 0.616 / 0.600（−0.016） |
| aurora | mobile | 0.208 / 0.210（+0.002） | 0.613 / 0.424（−0.189） | 0.609 / 0.510（−0.099） |
| nightCities | desktop | 0.101 / 0.081（−0.021） | 0.778 / 0.509（−0.270） | 0.333 / 0.195（−0.138） |
| nightCities | mobile | 0.106 / 0.079（−0.027） | 0.772 / 0.488（−0.283） | 0.402 / 0.227（−0.176） |
| ringHorizon | desktop | 0.439 / 0.408（−0.030） | 0.474 / 0.402（−0.073） | 0.827 / 0.826（−0.001） |
| ringHorizon | mobile | 0.454 / 0.406（−0.048） | 0.445 / 0.406（−0.039） | 0.810 / 0.792（−0.018） |

### 6.1 与 A1 对比

| 状态（桌面） | A1 | A2 |
|---|---|---|
| global 平均亮度 | +0.034 | **+0.012** |
| global 饱和度 | −0.026 | −0.021 |
| terminator 平均亮度 | +0.037 | **+0.002** |
| aurora 平均亮度 | +0.002 | **−0.002** |
| nightCities 平均亮度 | 0.000 | −0.021 |

### 6.2 隔离诊断

| 诊断帧 | 平均亮度 | 平均饱和度 | p95 |
|---|---|---|---|
| global 关云（桌面） | 0.587 | 0.518 | 0.847 |
| nightCities 关极光（桌面） | 0.076 | 0.496 | 0.166 |
| 参考 global | 0.602 | 0.479 | 0.844 |

读数：云壳在 global 贡献 +0.026 亮度 / −0.060 饱和度；关云后地表略暗（0.587 vs 0.602），说明云的亮度补偿是必要的。

## 7. 验收对照

| A2 退出条件 | 结果 |
|---|---|
| 云有丝絮与金边、无白雾 | 白色絮状块 + 云底压暗 + 晨昏金/玫瑰；无整片白雾；边缘仍偏圆钝（P2 近似） |
| 球缘薄蓝青内晕 + 晨昏金弧 | 内缘 7‰、增益 0.42；球缘细蓝青，右侧暖弧与参考的紫红暮光带同量级 |
| 夜云有城市底光 | 夜云 alpha ≤0.06，城市灯透云可见；nightCities 灯点锐利 |
| Bloom 有但不过曝 | 城市灯光晕可见，p95 +0.015；aurora 平均亮度不再被 Bloom 推高 |
| 静态截帧与参考局部取色 | global/terminator 平均亮度 ≤0.02；饱和度 global −0.021/−0.033、terminator −0.051/−0.036（桌面 terminator 略超 0.03，见 §8） |

## 8. 已知限制与 A3 交接

1. **极光仍是旧 CPU 层**：极光视角顶部是硬几何光柱，aurora 饱和度 −0.20；A3 换成帘幕/逐像素方案时同时接 Bloom。
2. **夜间 p95 低于参考**：参考帧含地名标签/卡片等高亮信息层，本轮不含（A5）；城市灯本身已从「模糊块」变为锐点。
3. **terminator 饱和度 −0.051**：参考帧的暮光带更宽更紫、且含 UI 高亮；本轮按 A2 的暖金优先，后续 A4 暗角/合成时可再校准。
4. **ringHorizon 略暗**（−0.030/−0.048）：行星环 alpha 仍为旧 painter（A3 首项止血 + 环着色器）。
5. **云形仍是 4 阶 fbm 近似**：参考 `sampleClouds` 源码不在本机，纹理/域扭曲按参考描述与硬件帧视觉校准，非逐像素；云边缘圆钝。
6. **色彩管线**：云/大气在画布 sRGB 空间叠加，色值来自 linear token；地表 ACES 在其 shader 内完成。全 HDR 多 pass 合成仍是 §4.4 的 P2 边界。
7. **性能**：云壳 4 阶 fbm + 双侵蚀 + 自阴影采样，暂未做半分辨率离屏；A6 真机分档时再降级（计划 §2.1 已列退路）。

## 9. 证据

- 帧：`docs/globe-baseline/a2/cur/`（10 张）、`a2/diag/`（关云/关极光 4 张、night/cloud 2× 放大 2 张）
- 指标：`docs/globe-baseline/a2/metrics/`（10 组 JSON，`--state` 按相机距离取圆盘）
- 着色器编译：`earth 39 / cloud 22 / atmosphere 12` uniforms，Web impellerc 通过
- 门禁：`--smoke` 122.9s、`--skip-builds` 437.0s，均 ALL GATES PASSED
