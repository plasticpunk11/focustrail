# B0 视觉真源与对拍基线 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-cinematic-globe-migration-plan.md` §6 B0 |
| 状态 | 基准帧 + Token 导出 + 参数核对**已完成**；`flutter_scene` C 路线 spike 仅完成兼容性核实，未执行 POC |
| 提交 | 未提交（工作树存在大量无关在途改动，按 §6 规则不自动提交） |

## 结论先行

- 参考项目已在本机实跑并锁定 **NE2 瓦片 + NASA 纹理加载完成态**，6 张基准帧落盘（3 预设 × 手机/桌面）。
- `cinematic_tokens.json` 从 `styles.ts` 等源码直接导出，计划文档 §2.1 / §2.3 / §5.3 抄录的 **34 项关键参数 34/34 一致**，无需修订。
- `flutter_scene 0.25.1` 官方要求 Flutter 3.47.6+，本机锁定 3.47.9，三端（含 Web WebGL2）支持；路线 C 作为回路开关可行，但 2–3 天 POC 尚未启动，需确认是否投入。
- `node tool/run_gates.mjs --smoke` 全通过（375.6s：pub-get / format-check / analyze / check-layers / fn-scan / tests）。

## 交付清单

| 文件 | 内容 |
|---|---|
| `docs/globe-baseline/global_mobile_390x844.png` | 默认态 `global`：lat 26 / lon 74 / dist 3.68 / FOV 40 / sun 34° / sunLat 16° |
| `docs/globe-baseline/aurora_mobile_390x844.png` | `aurora` 预设：lat 68 / lon 18 / dist 2.38 / sun −135° / sunLat −14° |
| `docs/globe-baseline/ringHorizon_mobile_390x844.png` | `ringHorizon` 预设：lat 14 / lon 58 / dist 4.35 / sun −32° / sunLat 12° |
| `docs/globe-baseline/global_desktop_1440x900.png` | 同上 `global`，桌面视口 |
| `docs/globe-baseline/aurora_desktop_1440x900.png` | 同上 `aurora`，桌面视口 |
| `docs/globe-baseline/ringHorizon_desktop_1440x900.png` | 同上 `ringHorizon`，桌面视口 |
| `focustrail_flutter/assets/globe/cinematic_tokens.json` | 从源码导出的 `MOOD_PRESETS.cinematic`、`GLOBE_STYLES.ne2`、默认态、相机、预设、6 条帘幕、环/尘粒、星场参数 |
| `tools/export_cinematic_globe.mjs` | Token 导出 + 34 项参数核对脚本（可复跑） |
| `tools/capture-globe-baseline.mjs` | 基准帧抓取脚本（B1 起可对拍复用） |

## 加载完成态判定与截取条件

- 判据：`performance.getEntriesByType('resource')` 中 NASA 4 张（`earth-night.jpg`、`earth-topology.png`、`earth-dark.jpg`、`earth-water.png`）全部出现 + NE2 瓦片 ≥ 8；实测每帧均加载 NASA 4 张、NE2 9 张、Esri 9 张。
- 每次导航前清空 `localStorage`，确保回到 `App.tsx:62-78` 的 `DEFAULT_PREFS`；按 `h` 折叠 HUD、按 `Space` 关闭自动旋转，随后按 `3` / `5` 切换预设并等待飞行结束。
- 对拍口径仍以文档 §4.1 为准：全图 SSIM 仅作参考，主要比对局部取色与构图。

## 参数核对：明确不用改的部分

`node tools/export_cinematic_globe.mjs` 输出 `34/34 项一致`，覆盖：
- 相机 `fov 40 / lat 26 / lon 74 / distance 3.68`
- 太阳 `sunAngle 34 / sunLat 16 / realtimeSun false`，图层 `aurora/clouds/orbits/refLabels=true, roads=false`，`autoRotate=true`
- `cinematic` 色值全组（深空 `#040811`、大气 `#63d6ff`/`#2d7cd6`、极光四色 `#9e54ff`/`#23f0ad`/`#2dc8ff`/`#e04878`、城市灯 `#f09a40`、晨昏三色 `#f29248`/`#c85b74`/`#2c4c9e`、行星环四色、bloom `0.08/0.17/0.18`、暗角 `0.18`）
- 6 条极光帘幕纬度/高度/波幅/seed、地磁倾角 `0.09,0,0.20`、环倾角 `0.26,0.14,-0.34`、环半径 `1.24–1.62`、720 尘粒与 seed `419931`、4200 星与 seed `88123`

以上数值与文档完全一致，**B1 直接以 `cinematic_tokens.json` 为真源，不要手抄**。

## 实测新发现（供 B1 / B4 校准）

1. **移动端竖屏球被左右裁切**：参考项目 FOV 40 为垂直 FOV、相机 dist 3.68，在 390×844 下球直径约 680px（半径约 340dp），左右超出视口；桌面 1440×900 下球直径约 700px。文档 §2.3 的 `R=195dp / 324dp` 是探索页交接半径假设，与参考项目默认相机不一致。B1 须先确认探索页地球半径沿用参考相机还是采用交接推导半径，B4 再按实测落地。
2. **参考项目默认加载 Esri 9 张瓦片**（`refLabels=true`）：本项目已确认用 NE 50m 矢量国界替代、不启用 Esri，因此 B1 对拍时「参考帧含 Esri 边界与地名、目标帧不含」属预期差异，不应计入 P0 色差。
3. **参考项目自带目的地卡片与地名标签**：不属于本次移植视觉层，对拍时按地球本体取色。
4. **像素级差异尚未量化**：B0 只完成基准帧落盘与参数核对，未做 SSIM/局部取色数值比对；该工作在 B1 POC 产出首帧后执行才有效。

## C 路线 spike 核实（回路开关）

- 权威来源 pub.dev `flutter_scene 0.25.1`（2026-12 发布）：要求 **Flutter 3.47.6 (stable)+**，本机 `.dart_tool/version` = **3.47.9**，满足；iOS / Android / Web 均支持（Web 内置 WebGL2 后端，CanvasKit/Skwasm 无需 flag）；提供 `.fmat` 顶点/片元自定义材质、KTX2、HDR 色调映射与 bloom 全栈。文档 §0.1 的撤销判断成立。
- **未执行**：2–3 天 POC（同一基准帧 + 三端可运行）尚未启动。按已确认决策，B0–B5 主线仍为路线 A；仅在「P1 近似不可接受」或「3D 极光绕球视差成为硬指标」时才启动 spike。

## 下一步

B1 球体 POC：以 `cinematic_tokens.json` 为唯一色值真源，落地 `earth_cinematic.frag` + 纹理分档，Android/iOS/Web 三端同批跑通，并用本目录基准帧做同参对拍。
