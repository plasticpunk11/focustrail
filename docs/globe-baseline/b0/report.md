# B0 基线与对拍报告

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §6 B0。
> 日期：2026-12-29。环境：Windows 11 x64，Chrome headless（ANGLE / AMD Radeon Vega 8，D3D11），Flutter 3.47.9 Web release POC。
> 结论：B0 基线/对拍工具已跑通；6 组预设 × 2 视口共 12 张参考帧与 12 张 Flutter 帧已落盘；Chrome 帧时间、内存、首帧与每层 CPU paint 耗时已记录。未改产品行为。

## 1. 产物

| 目录 | 内容 |
|---|---|
| `docs/globe-baseline/b0/ref/` | 参考项目同参帧 12 张 + `capture-meta.json`（renderer/GPU、canvas、瓦片统计） |
| `docs/globe-baseline/b0/cur/` | Flutter Web POC 同参帧 12 张（`globe_poc_main.dart`，`frozen=1`） |
| `docs/globe-baseline/b0/perf/chrome.json` | Chrome 基准原始数据（桌面 1440×900 / 移动 390×844） |

对拍预设（`tools/globe-presets.mjs`）：`default`、`sunrise`、`sunset`、`noon`、`polarNight`、`auroraCloseup`。
视口：`desktop_1440x900`、`mobile_390x844`（DPR=1，固定视口）。

## 2. 参考项目采集

- 启动：`npx vite --port 3100 --host 127.0.0.1`（参考项目 `D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`）。
- 采集：`node tools/capture-globe-reference-b0.mjs --url http://127.0.0.1:3100/ --out docs/globe-baseline/b0/ref`。
- 12 帧全部成功；`capture-meta.json` 记录 renderer 为 `ANGLE (AMD, AMD Radeon(TM) Vega 8 Graphics ... Direct3D11 vs_5_0 ps_5_0, D3D11)`，`sliderOk=true`。
- 参考帧包含 NASA 纹理（`earth-night.jpg` / `earth-dark.jpg` / `earth-topology.png` / `earth-water.png`）与 NE2/Esri 瓦片；极夜/极光特写帧出现第二个 canvas（参考的 Bloom/后处理链）。
- 参考帧包含参考项目自身的 HUD/Pin/标签；对拍时只比较地球/云/大气/极光/环/深空层，UI 不参与对比。

## 3. Flutter POC 采集

- 构建：`cd focustrail_flutter && tool/use-flutter.cmd build web --release --no-tree-shake-icons -t lib/dev/globe_poc_main.dart`。
- 采集：`node tools/capture-globe-compare.mjs --url http://127.0.0.1:8765/ --out docs/globe-baseline/b0/cur --states default,sunrise,sunset,noon,polarNight,auroraCloseup`。
- 12 帧全部成功；每帧 URL 带 `globePoc=1&frozen=1&lat=...&lon=...&dist=...&sun=...&sunLat=...&lighting=...&clouds=1&aurora=1&rings=1&borders=1&labels=1&bloom=1&time=0`。
- 桌面档加载 4K 日/夜纹理，移动档加载 2K 日/夜纹理；其余纹理 2K/1K。

## 4. 性能基线（Chrome headless，5 秒稳态）

采集：`node tools/benchmark-globe-b0.mjs --url http://127.0.0.1:8765/ --out docs/globe-baseline/b0/perf --seconds 5`。

| 指标 | 桌面 1440×900 | 移动 390×844 |
|---|---:|---:|
| 资源就绪（含首帧） | 5645 ms | 4236 ms |
| `flutter-first-frame` | 2262 ms | 1281 ms |
| rAF 帧间隔 avg | 40.85 ms | 24.39 ms |
| rAF p50 | 33.75 ms | 17.16 ms |
| rAF p95 | 50.31 ms | 33.49 ms |
| rAF p99 | 50.46 ms | 34.00 ms |
| rAF >16.7ms 帧数 / 总数 | 121 / 122 | 126 / 205 |
| FrameTiming build avg / p95 | 11.94 / 15.42 ms | 8.54 / 10.91 ms |
| FrameTiming raster avg / p95 | 702.13 / 22.52 ms | 12.05 / 15.17 ms |
| FrameTiming total avg / p95 | 714.86 / 35.78 ms | 20.88 / 25.28 ms |
| JS 堆 used / total | 70.8 / 80.8 MB | 123.5 / 137.4 MB |
| 资源传输 / 解码 | 59.07 / 59.05 MB | 58.16 / 58.21 MB |

说明：

- 桌面 `rasterAvg` 被首帧（shader/纹理首次上传）拉高到 702 ms；`rasterP95=22.52 ms` 更能代表稳态。移动档的 `frameTimings` 有两段（120 + 124 帧），表中取稳态段（124 帧）。
- 桌面 1440×900 稳态 rAF p50 33.75 ms（约 30fps），p95 50.31 ms；移动 390×844 p50 17.16 ms（约 58fps），p95 33.49 ms。两档都未稳定 60fps，桌面填充率压力明显。
- 资源体积中字体占大头（`NotoSerifSC.ttf` 25.1 MB、`ZCOOLXiaoWei.ttf` 6.3 MB、`MaShanZheng.ttf` 5.9 MB 等）；地球纹理/着色器本身约 5–6 MB。字体是 POC 入口带入的，不是地球渲染必需，但会影响首屏。
- 无 Android/iOS 真机，移动端结论仅代表 Chrome 390×844 视口，**真机未验证**。

## 5. 每层 CPU paint 耗时（Timeline 事件）

`GlobeTimeline` 用 `Timeline.timeSync` 包住各 painter；下表为稳态帧的 CPU paint 耗时（不是 GPU 时间）。桌面取 120 帧段，移动取 240 帧段。

### 桌面 1440×900

| 层 | 调用次数 | 平均 (µs) | 合计 (ms) | 占比 |
|---|---:|---:|---:|---:|
| `globe.paint.orbit_dust` | 93 | 5780.1 | 537.6 | 50.6% |
| `globe.paint.stars` | 93 | 1735.6 | 161.4 | 15.2% |
| `globe.paint.borders` | 1 | 99610.0 | 99.6 | 9.4% |
| `globe.paint.labels` | 1 | 84761.0 | 84.8 | 8.0% |
| `globe.paint.bloom` | 93 | 555.9 | 51.7 | 4.9% |
| `globe.paint.ring` | 186 | 182.6 | 34.0 | 3.2% |
| `globe.paint.space_sky` | 93 | 313.5 | 29.2 | 2.7% |
| `globe.paint.earth` | 93 | 267.2 | 24.9 | 2.3% |
| `globe.paint.aurora` | 93 | 171.4 | 15.9 | 1.5% |
| `globe.paint.clouds` | 93 | 119.5 | 11.1 | 1.0% |
| `globe.paint.vignette_shader` | 93 | 78.8 | 7.3 | 0.7% |
| `globe.paint.vignette` | 1 | 3921.0 | 3.9 | 0.4% |
| `globe.paint.skeleton` | 1 | 1760.0 | 1.8 | 0.2% |
| `globe.paint.atmosphere` | 1 | 325.0 | 0.3 | 0.0% |

### 移动 390×844

| 层 | 调用次数 | 平均 (µs) | 合计 (ms) | 占比 |
|---|---:|---:|---:|---:|
| `globe.paint.orbit_dust` | 214 | 4095.0 | 876.3 | 55.4% |
| `globe.paint.stars` | 214 | 1256.4 | 268.9 | 17.0% |
| `globe.paint.bloom` | 214 | 486.8 | 104.2 | 6.6% |
| `globe.paint.borders` | 1 | 65330.0 | 65.3 | 4.1% |
| `globe.paint.ring` | 428 | 139.3 | 59.6 | 3.8% |
| `globe.paint.space_sky` | 214 | 246.0 | 52.6 | 3.3% |
| `globe.paint.earth` | 214 | 229.5 | 49.1 | 3.1% |
| `globe.paint.labels` | 1 | 36480.0 | 36.5 | 2.3% |
| `globe.paint.aurora` | 214 | 122.0 | 26.1 | 1.7% |
| `globe.paint.clouds` | 214 | 111.5 | 23.9 | 1.5% |
| `globe.paint.vignette_shader` | 214 | 69.0 | 14.8 | 0.9% |
| `globe.paint.vignette` | 2 | 1142.5 | 2.3 | 0.1% |
| `globe.paint.skeleton` | 2 | 602.5 | 1.2 | 0.1% |
| `globe.paint.atmosphere` | 1 | 650.0 | 0.7 | 0.0% |

### 结论

- **CPU paint 主瓶颈是 `orbit_dust`（50–55%）和 `stars`（15–17%）**，两者合计约 65–72%；它们每帧在 CPU 上逐点投影/绘制，是路线 A B3A 的首要优化对象。
- `bloom` 占 5–7%（约 0.5 ms/帧），`ring` 约 3–4%，`earth`/`clouds`/`aurora` 的 CPU paint 各约 1–3%；GPU 侧成本需结合 raster p95 看，不能只看 CPU paint。
- `borders`/`labels` 是一次性构建（约 65–100 ms），不参与每帧稳态；但首次进入会有明显卡顿，B3A 需缓存/预热。
- 桌面 1440×900 的 raster p95 22.5 ms 与 rAF p95 50.3 ms 表明填充率/后处理是桌面 60fps 的主要障碍；移动 390×844 的 raster p95 15.2 ms 已接近 16.7 ms 预算，但 rAF p95 33.5 ms 仍有掉帧。

## 6. 验收与回滚

- 验收：基线表、6 组对拍图（每组分桌面/移动）、每层耗时占比均已产出；改动仅在 `lib/dev/globe_poc_main.dart`、`lib/features/explore/globe/*` 的 Timeline 探针与 `tools/*`，无产品路径行为变化。
- 回滚：删除 `docs/globe-baseline/b0/` 与 `tools/{globe-presets,serve-static,capture-globe-reference-b0,benchmark-globe-b0}.mjs`，还原 `globe_poc_main.dart`/`globe_timeline.dart`/各 painter 的 Timeline 包装即可。
