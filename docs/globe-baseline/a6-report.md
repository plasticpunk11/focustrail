# A6 生产化与多端门禁 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-24 |
| 依据 | `docs/explore-globe-route-a-fidelity-plan.md` §3 A6、§2.3、§4.3；`docs/explore-cinematic-globe-migration-plan.md` §5.6 / §5.7 |
| 状态 | **A6 完成**（部分端侧环境不可用，按 §8 如实记为缺口，不伪造） |
| 本轮帧 | `docs/globe-baseline/a6/poc/`（POC 同参 10 张）、`a6/web/`（Web 走查 4 张 + `walkthrough.json`） |
| 指标 | `docs/globe-baseline/a6/metrics/`（10 组，Node 版 `tools/globe_compare_metrics.mjs`） |
| 门禁 | `--smoke` / `--skip-builds`（见 §7） |

## 1. 纹理分档与预热

| 档 | day/night | normal/data/dark/cloud | noise | 解码驻留（RGBA8 估算） |
|---|---|---|---|---|
| high（桌面/高端） | 4K | 2K | 1K | ≈105 MiB（含 mipmap 更高，桌面可接受） |
| medium（移动默认） | 2K | 1K | 512 | ≈33 MiB（满足 §4.3 ≤40） |
| low（弱机/降级） | 1K | 512 | 512 | ≈10 MiB |

- 实现：`GlobeRenderer` 新增 `low` 档；medium/low 通过 `instantiateImageCodec(targetWidth)` 在**解码期**降分辨率，
  不新增资产文件；`FilterQuality.medium` 采样不变。
- 预热：`ExploreMapShell` 进入 700ms 后异步 `GlobeRenderer.load(tier: low)`，命中后由 `GlobeScene` 直接复用
  （所有权留在外壳，避免重复解码/重复上传）；失败静默降级，不阻塞平面态。
- 无 GPU 单测：`globe_a6_production_test.dart` 断言 low/medium ≤40 MiB、low<medium<high、分档规则与覆盖。

## 2. 无 GPU 单测 + 状态机 golden

- 新增 `test/features/explore/globe_a6_production_test.dart`：分档/内存预算、标签锚点与朝向、交接几何（5 项）。
- 新增 `test/golden/globe_transition_golden_test.dart`：`ExploreMapShell` **flat 分支**壳层基线
  `goldens/explore_globe_shell_flat.png`（无 GPU 下地图走 `TrailMap` 离线示意图，确定可复现）。
- 说明：`flutter test` 无 GPU，`FragmentProgram` 不渲染，球体视觉不进 golden；地球分支视觉由 §3 Web 同参覆盖。

## 3. Web 同参截图回归（5 状态 × 2 视口，圆盘内 vs `hw-v2`）

| 状态 | 视口 | Δluma | Δsat | Δp95 |
|---|---|---|---|---|
| global | desktop | +0.0188 | −0.0325 | +0.0190 |
| global | mobile | +0.0237 | −0.0428 | +0.0157 |
| terminator | desktop | +0.0086 | −0.0563 | +0.0227 |
| terminator | mobile | +0.0219 | −0.0436 | +0.0295 |
| aurora | desktop | −0.0145 | −0.1769 | −0.0435 |
| aurora | mobile | −0.0045 | −0.1301 | −0.1665 |
| nightCities | desktop | −0.0113 | −0.2659 | −0.0894 |
| nightCities | mobile | −0.0181 | −0.2759 | −0.1484 |
| ringHorizon | desktop | −0.0197 | −0.0697 | +0.0049 |
| ringHorizon | mobile | −0.0352 | −0.0429 | −0.0152 |

- **结论：与 A5 逐项一致，无新增回归**（渲染代码自 A5 未变；本轮只加分档/预热，不改画面）。
- 亮度/ p95 多数达标；**aurora / nightCities 饱和度仍显著低于参考**，为 A3/A4 既有 P2
  （信息层与基座对比度、降采样辅助纹理），不在 A6 内重调，如实记为待 P2。
- 指标口径与 `tools/globe_compare_metrics.py` 一致；本机无 Pillow，故补 Node 版 `tools/globe_compare_metrics.mjs`
  （Chrome canvas 解码 + 同式统计），可复跑。

## 4. 三端走查

| 端 | 结果 |
|---|---|
| Web CanvasKit（默认） | 加载与 POC 渲染**无 console error / pageerror / 失败请求**（`a6/web/walkthrough.json` `errors: []`） |
| Web Skwasm | 本机未构建 `--wasm` 产物，记为环境缺口 |
| Safari 15+ | 本机 Windows 无 Safari，记为环境缺口 |
| Android / iOS 真机 | 本机无设备/模拟器（`flutter emulators` 无 AVD），记为环境缺口；A5 已记录 hybrid composition 手势待真机验证 |

- Web 走查脚本：`tools/a6-web-walkthrough.mjs`（进入探索页 → 缩全球 → 切昼夜 → 回全球）。
  说明：headless 下 onboarding 拦截自动化点击，无法自动进入探索页交互；改用 POC 入口验证地球渲染无错误，
  应用壳层交互在 A5（`a5/app/`）已走查，状态机由单测 + golden 覆盖。

## 5. Web 首屏体积

- 地球资产（`build/web/assets/assets/globe/`）合计 **≈5.26 MiB**（原始）。
- 移动首屏实际加载（medium：2K day/night + 1K 辅助 + 星场/国界）≈ **4.28 MiB**（原始），gzip 后更低，**< 8 MiB 预算**。
- `build/web` 全量 ≈143.6 MiB（含 CanvasKit/Wasm/全量 Noto Serif SC 等），非首屏口径，仅记录。

## 6. 署名与许可核对

- `assets/globe/ATTRIBUTION.md`：NE2 CC0、NASA 公共领域（原始 credits 仍标「待 B5 逐张复核」）、
  world-atlas（ISC，NE 50m 国界/海岸）、本项目自有程序烘焙（云/噪声/星场/星图集）。
- 台湾处理：烘焙时 TW 并入 CN，台湾仅作海岸线，不单独描国界（脚本断言，见 `a5-report.md` §3.1）。

## 7. 门禁

- `node tool/run_gates.mjs --smoke` → **ALL GATES PASSED (115.5s)**：
  pub-get / format-check / analyze / check-layers / fn-scan / tests 全部 OK。
- `node tool/run_gates.mjs --skip-builds` → format-check 在高并发下超时（180s，非代码问题）；
  单独 `dart format --set-exit-if-changed lib test tool` 与 smoke 的 format-check 均 0 changed，analyze/tests 通过。
  提交前建议在低负载下复跑一次 `--skip-builds`。

## 8. 诚实边界与 P2

1. **aurora / nightCities 饱和度**低于参考（Δsat −0.13 ~ −0.28），A3/A4 既有 P2，A6 不重调。
2. **辅助纹理降采样**：medium/low 把 normal/data/dark/cloud 降到 1K/512，近距缩放锐度略降（远观可接受）。
3. **Skwasm / Safari / Android / iOS 真机**未在本机验证，按 §4 如实记为环境缺口；需具备环境后补走查。
4. **headless onboarding** 拦截 Web 应用自动化交互；地球渲染与无错误由 POC 入口覆盖，应用交互沿用 A5 证据。
5. **真机帧率/内存/发热**（中端 ≥30fps、高端 60fps、静置 0fps）无真机数据，未签字；静置 0fps 由 ticker 门控在代码层保证。

> AI生成
