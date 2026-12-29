# B2 报告：极光 / 云 / 大气

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §3 B2。
> 日期：2026-12-29。状态：**B2 已完成（有已知缺口，见 §6）**。
> 环境：Windows 11 x64，Chrome headless（ANGLE / AMD Radeon Vega 8，D3D11），Flutter 3.47.9，`flutter_scene 0.25.1`，CanvasKit，2K 纹理档。
> Android/iOS 无真机，**未验证**。

## 0. 关于 B0.6 的复核结论

B2 不需要先单独执行 B0.6：B2 所需的 `.fmat` 能力（顶点位移、additive/alpha 混合、深度测试/写入、sampler/uniform、多材质实例、`warmUp`）均已在 B0.5/B1 验证。B0.6 剩余探针（InstancedMesh/GPU 粒子/点精灵、3 条 hairline 引导线、NE 国界 GPU 线/网格、`PostEffect(beforeTonemap)`、KTX2、冷启动 118.9s 定位）分别属于 B3/B4/B6，不阻塞 B2。本报告 §4 已按“每批记录首帧/冷启动/内存/包体”的要求记录基线；B0.6 能力矩阵并入 B3/B4/B6 执行。

## 1. 本批落地内容

按参考 `src/globe/shaders.ts` 逐项移植：

- **大气双壳**（替换 B1 的单壳近似）：
  - 新增 `assets/globe/materials/atmosphere_inner.fmat`：1.012R 前向球壳（84×60），`limb = pow(1 - ndv, 3.6)`、`mieWarm`/`mieRose`、`dayBias`、`mieGold`/`mieRose`，additive、`render_order: 3`，对应参考 `createInnerAtmosphereMaterial`。
  - 重写 `assets/globe/materials/atmosphere.fmat`：1.15R 背向球壳（76×52），`rim/glow/tightRim`、`sunriseW`、`forwardScatter`、`sunBias`、`mieTwi`，additive、`render_order: 0`，对应参考 `createAtmosphereMaterial`。
  - 背向壳使用 `normalize(GetWorldPosition())` 作为朝外法线：`scene3d` 的 `GetWorldNormal()` 会对背面取反，而参考 Three.js 的 BackSide 材质仍用朝外法线；这样 `rim = clamp(0.62 + dot(N, V), 0, 1)` 与参考一致。
- **云**（`cloud.fmat`）：
  - `render_order: 2`；移除未使用的 `data_map` 绑定；`N = normalize(P)` 对齐参考球面法线。
  - **修正夜间纹理采样**：参考的 `uNightMap` 经 Three.js sRGB 解码为线性后再 `pow(1/2.2)` 回到感知空间；`.fstex` 按原始 sRGB 采样，因此直接取 `texture(night_map, uv).rgb` 即等价（与 `earth.fmat` 城市灯口径一致），移除原先多余的 `pow(1/2.2)`，避免城市底光双重提亮。
  - `sampleClouds`/`sampleCirrus`、自阴影、晨昏金/玫瑰、夜间城市底光、极区极光反照、opacity 0.25 与参考逐项一致。
- **极光**（`aurora.fmat`）：
  - `render_order: 4`；补齐 `aurora_boost`/`layer_fade` uniform 并纳入 alpha 公式（默认 1.0）；`opacity` 1.12、四色光谱、`NOISE_3D_GLSL` fbm3/细丝/亚暴/`Vertex()` billow、6 条 224×18 帘幕、`auroraTiltGroup`（0.09, 0, 0.20）与自转 0.020 与参考一致。
- **适配层**（`globe_scene_engine.dart`）：
  - 加载 `atmosphere_inner.fmat`，新增内层大气节点/参数；外层大气补齐 `terminator_enabled`/`atmo_twilight`；云/极光参数与参考 mood/palette 对齐（cinematic）。
  - 通过 `.fmat` 的 `render_order` 对齐参考 `renderOrder`：外大气 0 → 云 2 → 内大气 3 → 极光 4。
- **对拍工具**：
  - `tools/capture-globe-spike.mjs`：新 Chrome 配置下首个页面可能长时间黑屏（B0.5/B1 已记录的冷启动问题）；现在先开预热页，并在截图仍为空白帧时重载重试，避免交付黑图。
  - 新增 `tools/capture-globe-sequence.mjs`：单次加载实时连拍 10 秒，输出逐帧与相邻帧亮度差指标，用于闪烁/漏帘检查。

## 2. 对拍帧与逐层 A/B

`docs/globe-baseline/b2/cur/`（6 组预设 × 桌面 1440×900 / 移动 390×844，共 12 张）：

- `default`、`sunrise`、`sunset`、`noon`、`polarNight`、`auroraCloseup`。
- 12 帧全部非空白（文件 216–836 KB），`[globe-timing] {"ready":true,"engine":"flutter_scene","tier":"medium"}` 正常；无黑屏。

逐层 A/B 诊断帧（`docs/globe-baseline/b2/diag/`，`auroraCloseup` 桌面/移动）：

- `*_noaurora.png`：关闭极光（`aurora=0`），用于观察云 + 双壳大气 + 地球夜侧；
- `*_noclouds.png`：关闭云（`clouds=0`），用于观察 6 条极光帘幕及加色叠加；
- `*_noaurora_noclouds.png`：同时关闭极光/云，作为地球 + 大气基线。

人工对照结论：

- 默认/朝阳/日落/正午/极夜/极光特写的地球、晨昏线、云层晨昏金/玫瑰、双壳大气外晕方向与参考一致；
- 极光 6 条帘幕均可见，形态/四色光谱/重叠亮度方向与参考一致；`noclouds` 可确认绿色大面积叠加来自极光帘幕而非云层；
- 云夜间纹理采样修正后，城市底光不再双重提亮；`noaurora` 可单独检查云 + 大气；
- 剩余差异主要来自：参考帧含 HUD/Pin/标签/国界/道路（Flutter 3D 层不含）、参考实时动画相位与 Flutter 冻结 `time=0` 不同、Bloom/暗角仍为引擎近似（B4）、星场/流星/环/尘粒/国界未迁移（B3）。

自动指标（全圆盘原始对比，未做 ROI 掩码，仅供参考；B7 再做 SSIM/ΔE2000/ROI 评分），原始 JSON 在 `docs/globe-baseline/b2/metrics/`：

| 预设 | 视口 | 参考均值亮度 | Flutter 均值亮度 | 参考均值饱和度 | Flutter 均值饱和度 | 亮度相关系数 | 平均 RGB 差 |
|---|---|---:|---:|---:|---:|---:|---:|
| default | desktop | 0.607 | 0.631 | 0.474 | 0.411 | 0.828 | 0.066 |
| default | mobile | 0.594 | 0.620 | 0.532 | 0.463 | 0.808 | 0.067 |
| sunrise | desktop | 0.474 | 0.520 | 0.524 | 0.433 | 0.655 | 0.109 |
| sunrise | mobile | 0.463 | 0.573 | 0.477 | 0.358 | 0.504 | 0.165 |
| sunset | desktop | 0.498 | 0.528 | 0.486 | 0.418 | 0.860 | 0.073 |
| sunset | mobile | 0.521 | 0.569 | 0.449 | 0.347 | 0.628 | 0.101 |
| noon | desktop | 0.627 | 0.659 | 0.511 | 0.427 | 0.796 | 0.071 |
| noon | mobile | 0.568 | 0.646 | 0.483 | 0.451 | 0.736 | 0.113 |
| polarNight | desktop | 0.231 | 0.186 | 0.623 | 0.685 | 0.656 | 0.085 |
| polarNight | mobile | 0.225 | 0.147 | 0.580 | 0.689 | 0.396 | 0.112 |
| auroraCloseup | desktop | 0.248 | 0.202 | 0.607 | 0.661 | 0.738 | 0.070 |
| auroraCloseup | mobile | 0.212 | 0.146 | 0.611 | 0.693 | 0.559 | 0.086 |

说明：参考帧包含参考项目自身的 HUD/Pin/标签/国界/道路与实时动画相位；`auroraCloseup` 序列帧（约 10 秒）与参考的亮度相关为 0.746，接近冻结帧的 0.738。B2 以逐层 A/B + 人工对照 + 10 秒稳定性为验收口径，不把全圆盘原始指标当作逐像素达标结论。

## 3. 10 秒实时序列（闪烁/漏帘）

`docs/globe-baseline/b2/sequence/`：`auroraCloseup` 桌面/移动各 11 帧（1 秒间隔，实时动画），JSON 见 `sequence_desktop_1440x900.json`、`sequence_mobile_390x844.json`。

| 视口 | 帧数 | 相邻帧最大平均亮度差 | 相邻帧最大 >0.2 亮度差像素占比 |
|---|---:|---:|---:|
| desktop 1440×900 | 11 | 0.00956 | 0.204% |
| mobile 390×844 | 11 | 0.01734 | 0.581% |

逐帧变化平稳，无整屏闪烁、无明显跳变、无漏帘；极光帘幕随时间连续漂移/变形，云层缓慢漂移。

## 4. 性能、冷启动与包体基线

原始数据：`docs/globe-baseline/b2/perf/chrome.json`（Chrome headless 硬件 GPU，5 秒稳态，默认视角，2K 档）。

| 指标 | B0 桌面 | B1 桌面 | B2 桌面 | B0 移动视口 | B1 移动视口 | B2 移动视口 |
|---|---:|---:|---:|---:|---:|---:|
| 资源就绪（含首帧） | 5645 ms | 5597 ms | 5874 ms | 4236 ms | 4300 ms | 4221 ms |
| `flutter-first-frame` | 2262 ms | 2673 ms | 2692 ms | 1281 ms | 1220 ms | 1355 ms |
| rAF avg | 40.85 ms | 17.79 ms | 17.36 ms | 24.39 ms | 16.72 ms | 16.67 ms |
| rAF p50 | 33.75 ms | 16.67 ms | 16.67 ms | 17.16 ms | 16.67 ms | 16.67 ms |
| rAF p95 | 50.31 ms | 16.81 ms | 16.82 ms | 33.49 ms | 16.75 ms | 16.76 ms |
| rAF p99 | 50.46 ms | 33.32 ms | 33.38 ms | 34.00 ms | 17.10 ms | 17.02 ms |
| rAF max | 83.35 ms | 150.02 ms | 133.26 ms | 49.99 ms | 33.36 ms | 17.66 ms |
| rAF >16.7ms 帧数 / 总数 | 121/122 | 52/282 | 69/289 | 126/205 | 53/299 | 67/300 |
| JS 堆 used / total | 70.8 / 80.8 MB | 126.9 / 143.2 MB | 78.2 / 104.6 MB | 123.5 / 137.4 MB | 154.1 / 166.9 MB | 152.6 / 167.9 MB |

- 帧时间明显优于 B0（桌面 avg 17.36ms vs 40.85ms；移动视口 p95 16.76ms vs 33.49ms），与 B1 基本持平/略优；B2 的双壳大气/云采样没有引入帧时间回退。
- 桌面仍有 p99 33.4ms 与 max 133ms 尖峰（B6 用 `FLUTTER_SCENE_PROFILE`/Impeller timeline 定位）；移动视口 max 17.7ms，无 33ms 尖峰。
- 冷启动/首帧未达标：资源就绪 5.87s/4.22s、首帧 2.69s/1.36s（目标热启动 ≤1s、冷启动 ≤2s）；瓶颈仍是 Flutter 启动 + 字体/纹理加载，B6 用 KTX2/按需加载/字体裁剪处理。
- **新发现（冷启动黑屏复现）**：全新 Chrome 配置下首个页面可能长时间保持纯背景色（截图约 3–6 KB，`ready:true` 后等待 15s 仍黑屏），新开页面/重载后恢复正常；与 B0.5 记录的 118.9s `loadMs`/首帧黑屏一致。已让 `capture-globe-spike.mjs`/`capture-globe-sequence.mjs` 先预热页面并对空白帧重载重试；根因定位与彻底修复留给 B6。

包体基线（Web release，2K 档构建；构建 hook 会同时产出 2K+4K 纹理）：

| 项 | 原始 | gzip | brotli |
|---|---:|---:|---:|
| `flutter_scene_generated/` 总计 | 13.89 MB | — | — |
| 其中 2K `.fstex`（5 张） | 5.28 MB | — | — |
| 其中 4K `.fstex`（2 张） | 8.40 MB | — | — |
| 全部 `.fstex` 合计 | 13.68 MB | 11.59 MB | — |
| 材质 shaderbundle（7 张 `.fmat`） | 185.2 KB | 32.3 KB | 20.9 KB |
| `main.dart.js` | 2.49 MB | 782 KB | 611 KB |

- 相对 B1（shaderbundle 约 175 KB），新增内层大气材质使 shaderbundle +10 KB（gzip +约 1.5 KB）。
- Web 首屏新增 ≤4 MB（gzip/br 后）目标仍未达成；4K 纹理与全部字体（NotoSerifSC 24.5 MB 等）仍在首屏传输列表里，留给 B6 的按需加载/KTX2/字体裁剪。

## 5. 验证

- `flutter analyze lib/features/explore/globe/globe_scene_engine.dart lib/features/explore/globe/globe_scene_engine_view.dart`：0 issue。
- `flutter build web --release --no-tree-shake-icons -t lib/dev/globe_scene_poc_main.dart`：通过（234.3s），7 张 `.fmat` 由构建 hook 编译通过。
- `node tool/run_gates.mjs --fast`：通过（223.0s，3 个冒烟测试全过）。
- `node --check tools/capture-globe-spike.mjs tools/capture-globe-sequence.mjs`：通过。
- `node tools/check_docs_links.mjs`：通过（0 断链）。
- 未跑全量 `--skip-builds`/golden（B7 前补）；Android/iOS 未验证。

## 6. 已知缺口与下一步

> 本批耗时复盘与 B3 起的分层验证/工具链改造策略见计划 §8（`docs/explore-globe-visual-parity-and-performance-plan.md`）。

| 缺口 | 现状 | 下一步 |
|---|---|---|
| 冷启动/首帧/黑屏 | 资源就绪 5.9s/4.2s、首帧 2.7s/1.4s；新配置首页面可长时间黑屏 | B6：KTX2、按需加载、字体裁剪、预热/首帧根因定位 |
| 桌面 p99/max 尖峰 | p99 33.4ms、max 133ms | B6：`FLUTTER_SCENE_PROFILE`/Impeller timeline 定位 |
| Bloom/暗角 | 仍为引擎内置近似（暗角在 tone map 后） | B4：参考 `PostEffect(beforeTonemap)` 暗角 + Bloom 对齐 |
| 星场/流星/尘粒/行星带/国界 | 未迁移（B1 仅程序星点；环仍为 spike 级） | B3；B0.6 的实例化/粒子/线能力探针并入 |
| 自动评分 | 仅全圆盘原始指标 + 人工对照 | B7：ROI 掩码、SSIM/ΔE2000/亮度直方图、10 秒序列复跑 |
| 主 App 集成 | POC 入口对拍；`ExploreMapShell` 默认仍走 fragment | B5：交接/手势/Pin/生命周期 |
| 移动端真机 | 无真机 | B6/B7：真机或云真机补测，未测前标注“未验证” |

## 7. 复现命令

```bash
# 构建路线 C POC（在 focustrail_flutter/ 下）
tool\use-flutter.cmd build web --release --no-tree-shake-icons -t lib/dev/globe_scene_poc_main.dart

# 静态服务（仓库根）
node tools/serve-static.mjs --root focustrail_flutter/build/web --port 8765

# 6 组对拍帧（12 张）
node tools/capture-globe-spike.mjs --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b2/cur \
  --states default,sunrise,sunset,noon,polarNight,auroraCloseup --wait 8000

# 逐层 A/B 诊断
node tools/capture-globe-spike.mjs --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b2/diag --states auroraCloseup --extra "aurora=0" --tag-suffix noaurora --wait 6000
node tools/capture-globe-spike.mjs --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b2/diag --states auroraCloseup --extra "clouds=0" --tag-suffix noclouds --wait 6000
node tools/capture-globe-spike.mjs --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b2/diag --states auroraCloseup --extra "aurora=0,clouds=0" --tag-suffix noaurora_noclouds --wait 6000

# 10 秒实时序列
node tools/capture-globe-sequence.mjs --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b2/sequence --state auroraCloseup --viewport desktop_1440x900 --seconds 10 --interval 1000 --wait 4000
node tools/capture-globe-sequence.mjs --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b2/sequence --state auroraCloseup --viewport mobile_390x844 --seconds 10 --interval 1000 --wait 4000

# 性能基线
node tools/benchmark-globe-b0.mjs --url http://127.0.0.1:8765/ \
  --out docs/globe-baseline/b2/perf --seconds 5 \
  --query "lat=26&lon=74&dist=3.68&sun=34&sunLat=16&lighting=fusion&clouds=1&aurora=1&rings=1&bloom=1&space=1" \
  --needed "earth_day_,earth_night_,earth_normal_2k,earth_data_2k,earth_dark_2k"

# 全圆盘原始指标
node tools/globe_compare_metrics.mjs --ref docs/globe-baseline/b0/ref/default_desktop_1440x900.png \
  --cur docs/globe-baseline/b2/cur/default_desktop_1440x900.png --viewport desktop --state default --dist 3.68 \
  --json-out docs/globe-baseline/b2/metrics/default_desktop.json
```
