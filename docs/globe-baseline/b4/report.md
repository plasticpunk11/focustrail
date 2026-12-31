# B4 报告：后处理（Bloom / ACES / 暗角 / 色彩管理）

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §3 B4。
> 日期：2026-12-30。状态：**B4 完成（有量化残余）**：暗角按参考公式复刻并 A/B 验证；ACES + exposure 1.06 与参考 `OutputPass` 同口径；深空黑位双曝 bug 已修并取色对齐；Bloom 参数/峰值对齐、算法差异（软膝）已量化并转 B6；国界亮度按 0.903 下调。
> **B6 后续**：自定义 `beforeTonemap` 暗角因全屏 pass 成本（profile 1.49 ms）改为 scene3d 内置 `ResolvePass`（intensity 0.04，角落 0.96 vs 参考 0.958）；Bloom 改 5 级 mip。当前实现与帧时间以 [b6/report.md](../b6/report.md) 为准。
> 环境：Windows 11 x64，Chrome headless（ANGLE / AMD Radeon Vega 8，D3D11），Flutter 3.47.9，`flutter_scene 0.25.1`，CanvasKit，2K 档；参考项目 Vite 3100，Three.js 0.188。
> Android/iOS 无真机，**未验证**。

## 0. 本批做法：把「有/没有」变成可复算的标量

B3 的教训是「整帧相关只回答不一样」。B4 起后处理按 §8.6 分层：

1. **L0/L1（秒级）**：源码逐项对拍 + 按参考 shader 复算冲激响应（`tools/bloom_halo_model.py`）；
2. **L2（构建后约 12–30 s/层）**：POC 同一会话里切 bloom/vignette 开关取 A/B 帧，用 `tools/bloom_halo_measure.py` 量溢出场；
3. **L3（只在本批收口跑一次）**：12 帧 + 10 秒序列 + 帧时间。

参考侧的 bloom 开关**不改参考磁盘源码**：`tools/capture-globe-reference-bloom.mjs` 用 puppeteer 只拦截该次会话的 `GlobeViewport.tsx` 响应，注入 `window.__bloomPass` / `window.__bloomEnabled`，并隐藏 DOM 覆盖层、冻结 `performance.now`，在同一相机/太阳/相位下拍 A/B/A/B 四帧，取「两对开/关的逐像素较小值」滤掉瓦片/动画噪声。

## 1. 源码对拍结论

| 项 | 参考（Three.js `EffectComposer`） | 本实现（scene3d `PostProcessSettings`） | 结论 |
|---|---|---|---|
| 色调映射 | `ACESFilmicToneMapping` + `toneMappingExposure = 1.06` | `ToneMappingMode.aces`，`exposure: 1.06` | 一致 |
| 暗角位置 | Bloom 之后、`OutputPass` 之前（线性 HDR、tone map 前） | 内置 `vignette` 在 tone map 后 | **已改为 `PostEffect(beforeTonemap)`** |
| 暗角公式 | `uv=(vUv-0.5)*1.06`；`vig=clamp(1-dot(uv,uv)*0.18,0,1)`；`rgb*=mix(0.66,1,vig)` | 同公式逐行移植（`shaders/vignette_post.frag`） | 一致 |
| Bloom 参数 | `UnrealBloomPass(半分辨率, strength 0.17, radius 0.58, threshold 0.90)` | `bloomIntensity 0.17`、`bloomScatter 0.58`、`bloomThreshold 0.90` | 参数逐一对应 |
| Bloom 阈值形状 | `LuminosityHighPassShader`，`smoothWidth = 0.01`（近似硬阈） | 软膝 `knee = threshold*0.5 = 0.45`，`brightness ∈ [0.45, 1.35]` 渐进 | **算法不同（本批实测的主因）** |
| Bloom mip 链 | 5 级：720→45，逐级高斯 σ=kernel/3，composite `3*strength*lerp(f,1.2-f,radius)` | 6 级：256→8，13-tap 下采样 + 3×3 tent 上采样，权重按 scatter 归一 | 算法不同（次因） |
| 深空穹顶 | `createCosmosBackdropMaterial` 直接输出线性 HDR，曝光只由 `OutputPass` 施加 | `space.fmat` 曾再乘 `exposure/0.6`（曝光算两遍） | **已修正**（见 §3.3） |

## 2. 本批落地

| 文件 | 内容 |
|---|---|
| `shaders/vignette_post.frag`、`shaders/vignette_post.shaderbundle.json`、`hook/build.dart` | 参考暗角公式的 `PostEffect`，编译进 shaderbundle（上一提交） |
| `globe_scene_engine.dart` | `_installVignette()` / `setVignette()`；内置暗角仅兜底；`setBloom()` 可运行时切换 |
| `assets/globe/materials/space.fmat` | 去掉 `col * (exposure / 0.6)` 预乘，与参考穹顶 shader 语义一致 |
| `globe_scene_engine.dart` | 国界/海岸不透明度 0.30/0.14 → 0.271/0.126（按 B3 实测亮度比 0.903 收敛） |
| `tools/bloom_halo_model.py` | 按两边源码复算单点高光冲激响应（参考 UnrealBloomPass vs scene3d bloom pass） |
| `tools/bloom_halo_measure.py` | 从 bloom 开/关帧量溢出场：均值、峰值、半宽、r50/r90、尾衰减；支持两对 A/B 取交集 |
| `tools/capture-globe-reference-bloom.mjs` | 参考侧 bloom 开关 A/B（请求拦截注入，不改参考源码） |
| `tools/globe_color_parity.py` | 深空/地球盘/晨昏带/城市灯/夜面底的同口径取色与 ΔE |
| `tools/benchmark-globe-scene.mjs` | 移动视口 reload 后等 `__globePoc` 重建，修复移动档基准直接抛错 |

## 3. 验证结果

### 3.1 暗角：形状与幅度与参考公式一致

单会话切 `vignette=0` 取 A/B，按参考 `vig` 分桶统计「开/关」亮度比（`docs/globe-baseline/b4/probe/`）：

| `vig` 区间 | 像素数 | 实测亮度比 | 参考公式期望 |
|---|---:|---:|---:|
| 0.995–1.0（中心） | 100 643 | 0.9995 | 0.9992 |
| 0.97–0.995 | 301 959 | 0.9976 | 0.9952 |
| 0.93–0.97 | 14 919 | 0.9912 | 0.9884 |
| 角落 40×40 | 1 600 | 0.9579 | ≈0.966（含 tone map/sRGB） |

### 3.2 Bloom：参数与峰值对齐，算法（软膝）不一致已量化

**L1 复算（单点高光冲激响应，1440×900）**：

| 标量 | 参考 UnrealBloomPass | 本实现 scene3d | 差异 |
|---|---:|---:|---|
| 半宽（峰值 50%） | 5.0 px | 3.0 px | 本实现核心更紧 |
| r50（50% 能量半径） | 40.2 px | 28.2 px | 本实现 −30% |
| r90（90% 能量半径） | 235.0 px | 220.2 px | 基本一致 |
| 30 px 处亮度/峰值 | 1.81% | 0.57% | 本实现远尾更弱 |
| 溢出总能量/源能量 | 1.42 | 1.00 | 本实现光晕搬得更少 |

390×844：参考 r50 25.3 / r90 121.7 / 尾 1.80%；本实现 r50 16.1 / r90 115.5 / 尾 0.17%。原始数据 `docs/globe-baseline/b4/bloom-halo-model.json`。

**L2 实测（bloom 开/关 A/B，显示亮度 0–1）**：

| 预设 | 视口 | 参考 bloom 均值 | 本实现 bloom 均值 | 参考峰值 | 本实现峰值 |
|---|---|---:|---:|---:|---:|
| default（白昼） | desktop | ≤1.03e-4（噪声底 ±1.4e-4） | 2.56e-3 | 0.110 | 0.102 |
| default（白昼） | mobile | —（未取参考） | 2.95e-3 | — | 0.108 |
| polarNight（夜） | desktop | 3.72e-3 | 3.0e-5 | 0.362 | 0.103 |
| polarNight（夜） | mobile | —（未取参考） | 3.0e-5 | — | 0.111 |

**结论与根因**：同一套参数产生两个相反方向的偏差——

- 白昼：本实现 bloom 总能量约为参考的 **25×**。参考地面 HDR 几乎全部 < 0.9（硬阈），bloom 只落在极少数高光/标记上；本实现 `knee = 0.45` 把 0.45–0.9 的地表中间调也纳入 bloom，形成整盘均匀薄雾（盘内平均 +1.1/255，局部海岸 +26/255）。肉眼 A/B（`probe/bloom_ab_crop.png`：上排参考、下排本实现，各左开右关）看是「轻微提亮」，不是雾。
- 夜晚：本实现 bloom 几乎为 0（参考的 1/124）。参考的城市灯/标记 HDR 越过 0.9 产生光晕；本实现城市灯 HDR（2K/4K 纹理实测一致，ΔE 15.1 vs 15.2）没有越过软膝上界，因此夜面完全没有城市灯光晕。

这不是「Bloom 开太强」或「参数错」，而是 **scene3d 软膝 vs 参考硬阈** 的结构差异；`threshold` 与 `knee` 在 scene3d 里绑定（`knee = threshold*0.5`），无法通过调参同时满足「白昼不泛雾」与「夜晚有城市灯光晕」。彻底对齐需要 patch scene3d 的 knee 或自建 bloom 链（计划 §4 风险表已列），归 **B6**（与首帧管线/KTX2 同批），验收标量沿用本节 r50/尾衰减/夜面 bloom 均值。

### 3.3 色彩管理：深空黑位修复后与参考一致

参考 default 帧的深空底亮（B3 未单独校）在本批暴露：本实现中位亮度 **0.0076**、参考 **0.0008**（约 9.5×）。根因是 `space.fmat` 在输出前乘了 `exposure/0.6`，而 scene3d 的 `Display()` 已施加一次曝光/ACES；参考穹顶 shader 只输出线性 HDR。去掉预乘后重建，深空底与参考一致：

| 指标（default / desktop） | 参考 | 修复前 | 修复后 |
|---|---:|---:|---:|
| 深空中位亮度 | 0.0008 | 0.0076 | **0.0008** |
| 深空 >2% 亮度像素占比 | 5.6% | 7.4% | 5.8% |

同口径取色（`tools/globe_color_parity.py`，参考帧无 UI；本实现帧无覆盖层）：

| 预设 | 区域 | 参考平均 RGB | 本实现平均 RGB | ΔE（CIE76） |
|---|---|---|---:|---:|
| default | 地球盘 | (0.471, 0.644, 0.614) | (0.520, 0.660, 0.627) | 3.4 |
| default | 晨昏带（0.30–0.55） | (0.153, 0.516, 0.624) | (0.188, 0.533, 0.643) | 1.8 |
| polarNight | 地球盘 | (0.131, 0.228, 0.229) | (0.121, 0.220, 0.222) | 0.9 |
| polarNight | 晨昏带 | (0.261, 0.436, 0.427) | (0.292, 0.434, 0.435) | 3.3 |
| polarNight | 城市灯亮斑 | (0.657, 0.612, 0.539) | (0.513, 0.522, 0.523) | 15.2 |
| polarNight | 深空 | 0.0045（中位亮度） | 0.0045 | — |

城市灯：参考 1 118 个亮斑、本实现 4 959 个但平均更暗更冷。参考帧是自由运行的相位（云/极光/瓦片与本次 `time=0` 不同），且 4K 档实测与 2K 几乎相同（ΔE 15.1），**不能归因到后处理或纹理分辨率**；按 §8.8「相位」规则，这项留 B7 在相位冻结后复核，不在 B4 盲调夜间材质。

### 3.4 国界亮度：按 0.903 下调，实测收敛约 4%

| 版本 | 线像素平均亮度 | 线像素对比度 | 亮背景（>0.45）上的对比度 |
|---|---:|---:|---:|
| B3（0.30 / 0.14） | 168.7 | 15.1 | 13.5 |
| B4（0.271 / 0.126） | 167.5 | 14.6 | 13.0 |

对比度降 3.7%（带宽四边形部分覆盖 + tone map 压缩使显示变化小于线性 α 的 −10%）。B3 报告的「96.9 vs 87.5」无法用当前素材复现（当时取了另一组线像素），因此「仍亮约 11%」只收敛了一部分；剩余差异的主因是**带宽四边形 vs 1px 硬件线**的覆盖差，留 B6/B7 决定是否改 1px 等效几何。

### 3.5 里程碑：12 帧 + 10 秒序列 + 帧时间

- **12 帧复跑**（6 预设 × 2 视口，`docs/globe-baseline/b4/cur/`）与 B3 同预设帧对比：亮度相关 **0.9924–0.9998**，平均亮度差 ≤0.008，平均 RGB 差 ≤0.008；即暗角/深空/国界改动没有引入结构回归（差异集中在深空底与国界线）。
- **10 秒序列**（auroraCloseup / desktop，1 s 间隔）：相邻帧平均 |Δ亮度| 最大 **0.00993**（B2 为 0.0096/0.0173），>0.2 亮度变化像素占比最大 **0.265%**；无闪烁/跳变。原始 JSON `docs/globe-baseline/b4/sequence/sequence_desktop_1440x900.json`。
- **帧时间**（release，Chrome，5 s rAF，同机）：

| 视口 | 变体 | avg | p50 | p95 | p99 | max | JS 堆 |
|---|---|---:|---:|---:|---:|---:|---:|
| desktop 1440×900 | default | 28.93 / 32.58 | 16.7 | 66.7 | 67.0 / 83.4 | 83.3 / 99.8 | 90 MB |
| desktop 1440×900 | noB3 | 28.71 / 27.25 | 16.8 | 66.7 | 83.6 / 83.5 | 100.1 / 166.7 | 96 MB |
| mobile 390×844 | default | 17.66 | 16.7 | 33.2 | 33.4 | 33.4 | 193 MB |
| mobile 390×844 | noB3 | 20.75 | 16.7 | 49.9 | 66.9 | 99.8 | 178 MB |

**桌面 p95 66.7 ms 明显高于 B2 记录的 avg 17.36 ms**（两次独立运行一致，p50 仍 16.7 ms）。本机同时开着用户 Chrome（同一 GPU），可能抬高尖峰，但「每 ~3–4 帧一次 66 ms」更像结构性掉帧；B3 新增的 4200 实例星场/尘粒/环带（大面积 additive 覆盖）与 B4 的暗角 pass 都是候选。首次加载：热会话 `ready` 2.6–3.4 s、首帧 1.3–2.4 s；新 profile 预热页首帧 92–94 s（与 V0 结论一致，B6 处理）。

## 4. 未完成 / 残余

| 项 | 现状 | 下一步 |
|---|---|---|
| Bloom 软膝 vs 参考硬阈 | 白昼 +25× 能量（薄雾），夜晚 −124×（无城市灯光晕） | B6：patch scene3d `knee` 或自建 bloom 链；验收用 §3.2 的 r50/尾衰减/夜面 bloom 均值 |
| 夜间城市灯偏暗偏冷 | ΔE 15.2，但与参考相位/云量不一致，4K 档无改善 | B7 相位冻结后复核；必要时调 night 材质/城市强度 |
| 桌面帧时间回归 | p95 66.7 ms（B2 17.36 ms avg） | B6 用 `FLUTTER_SCENE_PROFILE` 定位星场/环带/暗角 pass |
| 国界仍略亮 | 对比度仅降 3.7% | B6/B7 评估 1px 等效线几何 |
| 移动端真机 | 无真机 | 未验证 |
| 参考移动视口 bloom A/B | 未取（桌面已覆盖算法差异） | B7 如需要再补 |

## 5. 复现

```bash
# release 构建（含 shaderbundle / fmat 编译）
cd focustrail_flutter
tool\use-flutter.cmd build web --release --no-tree-shake-icons -t lib/dev/globe_scene_poc_main.dart

# 静态服务（build/web）
python -m http.server 8899 --bind 127.0.0.1

# 12 帧 + bloom/vignette A/B（同一 Chrome 会话）
node tools/capture-globe-batch.mjs --url http://127.0.0.1:8899/ \
  --out docs/globe-baseline/b4/cur \
  --states default,sunrise,sunset,noon,polarNight,auroraCloseup \
  --viewports desktop_1440x900,mobile_390x844 \
  --diag-state default,polarNight --diag-layers bloom,vignette \
  --profile D:/Temp/globe-chrome-profile --timings-out docs/globe-baseline/b4/timings.json

# 参考侧 bloom A/B（不改参考源码；Vite 3100 需先起）
node tools/capture-globe-reference-bloom.mjs --out docs/globe-baseline/b4/ref --state default
node tools/capture-globe-reference-bloom.mjs --out docs/globe-baseline/b4/ref --state polarNight

# 标量
python tools/bloom_halo_model.py --json-out docs/globe-baseline/b4/bloom-halo-model.json
python tools/bloom_halo_measure.py \
  --on docs/globe-baseline/b4/ref/bloomOn_default_desktop_1440x900.png \
  --off docs/globe-baseline/b4/ref/bloomOff_default_desktop_1440x900.png \
  --on2 docs/globe-baseline/b4/ref/bloomOn2_default_desktop_1440x900.png \
  --off2 docs/globe-baseline/b4/ref/bloomOff2_default_desktop_1440x900.png \
  --json-out docs/globe-baseline/b4/metrics/ref-bloom-default.json
python tools/globe_color_parity.py --ref ... --cur ... --state default --distance 3.68

# 10 秒序列 + 帧时间
node tools/capture-globe-sequence.mjs --url http://127.0.0.1:8899/ --out docs/globe-baseline/b4/sequence \
  --state auroraCloseup --viewport desktop_1440x900 --seconds 10 --interval 1000
node tools/benchmark-globe-scene.mjs --url http://127.0.0.1:8899/ --out docs/globe-baseline/b4/perf/chrome.json \
  --seconds 5 --viewports desktop_1440x900,mobile_390x844 --profile D:/Temp/globe-chrome-profile
```

## 6. 验证

- `flutter analyze lib/features/explore/globe lib/dev/globe_scene_poc_main.dart hook/build.dart`：0 issue。
- `node tool/run_gates.mjs --fast`：通过（见提交前记录）。
- `node --check`：`capture-globe-reference-bloom.mjs` / `benchmark-globe-scene.mjs` / `capture-globe-batch.mjs` / `globe-presets.mjs` / `globe_compare_metrics.mjs` 通过；新增 Python 工具 `py_compile` 通过。
- Web release 构建通过（204.6 s），`flutter_scene_generated/manifest.json` 含 `shaderBundle/vignette_post`。
- 暗角 A/B、bloom A/B、12 帧、10 秒序列、帧时间均有落盘数据（`docs/globe-baseline/b4/`）。
- Android/iOS 未验证。
