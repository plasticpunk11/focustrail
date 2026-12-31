# tools/ 索引

> 仓库根 `tools/` 存放跨子项目脚本（数据、样式、地球、路线、截图、度量、门禁）；Flutter 侧工具在 `focustrail_flutter/tool/` 与 `focustrail_flutter/tools/`。
> 标注：**现行** = 仍在使用/门禁依赖；**按需** = 特定任务时使用；**一次性** = 历史迁移/对拍产物，保留仅供追溯。
> 临时缓存写 `tools/.cache/`（已 gitignore）；不要提交缓存与截图产物。

## 1. 数据与跨端契约

| 脚本 | 状态 | 用途 |
|---|---|---|
| `check_routes.mjs` | 现行 | 路线数据离线自检（坐标/里程碑/几何） |
| `check_narrative.mjs` | 现行 | 叙事内容数据校验 |
| `check_web_data.mjs` | 现行（CI） | Flutter `assets/data` ↔ `web/lib/data` 跨端数据契约（`web-ci.yml`） |
| `route-check.mjs` | 现行 | 路线核对一键入口（L1 几何硬校验 + 贴合度） |
| `route-quality.mjs` | 现行（CI） | 离线几何质量门禁（段长/跳跃/里程比/高程/里程碑/预算/契约 v2；`tools-ci.yml`） |
| `route-geo.mjs` | 现行 | 路线几何公共库（距离、拓扑拼接、双约束简化、统计） |
| `dem-terrarium.mjs` | 现行 | Mapzen Terrarium DEM 瓦片采样与 5m 迟滞爬升 |
| `route-ingest.mjs` | 现行（B1） | 入库管线：relation 拓扑拼接 / GPX → 断点拒绝 → 双约束简化 → DEM → provenance/quality；`--check` 复核全库 |
| `import-gpx.mjs` | 现行（B1） | GPX `trkseg`/`rtept` 解析与段间断点检测 |
| `route-ingest.test.mjs` | 现行（CI） | 合成 fixture 单测（反向/重复 way、断点、环线、回头弯、GCJ-02 偏移守卫；`tools-ci.yml`） |
| `verify_routes.mjs` | 按需 | 路线贴合度核查（BRouter 真值对比） |
| `export_web_data.mjs` | 一次性 | 从旧 Web 源导出静态目录数据到 Flutter `assets/data` |
| `golden_expectations.mjs` | 一次性 | 生成 Phase 1 对拍基准 `test/fixtures/golden_expectations.json` |
| `apply_routes.mjs` | 一次性 | 把 `tools/.cache/rebuild/result/*.json` 写回路线数据 |
| `rebuild_routes.mjs` | 一次性 | 用 BRouter 轨迹重建 routes 坐标 |
| `apply-new-routes.mjs` | 一次性 | 把 30 条文档路线草案写入 `routes.json` |
| `new-route-pipeline.mjs` | 按需 | 新路线样例流水线（输出草案到 `tools/.cache/new-routes/`） |
| `new-routes-data.mjs` | 按需 | 30 条路线草案数据（被 `apply-new-routes` / `gen-camino` 引用） |
| `gen-camino.mjs` | 一次性 | Camino Francés 分段拼接生成 |
| `gen-route-preview.mjs` | 一次性 | 生成新路线草案预览页 |

## 2. 地图样式与着色器

| 脚本 | 状态 | 用途 |
|---|---|---|
| `stylegen.mjs` | 现行 | 构建期地图样式生成器（`soft_*` / `gomap_*` / `nav_*`） |
| `bake_gomap_styles.js` | 按需 | 烘焙 GoMap 家族底图样式（`gomap_{light,dark}.json`） |
| `focustrail_flutter/tools/storybook_style.mjs` | 现行 | Storybook 亮色样式 43 层直移植真源 |
| `focustrail_flutter/tools/port_storybook_style.mjs` | 现行 | 由真源生成 `assets/mapstyles/storybook_light.json` |
| `focustrail_flutter/tools/check_storybook_style.mjs` | 现行 | Storybook 样式结构 parity 校验（`--reference` 比对参考源码） |

> 注：`bake_atlas_styles.js` 仅出现在设计稿（`docs/explore-globe-style-spec.md`、`docs/explore-map-illustrated-globe-design.md`），**未落地**；现行样式生成走 `stylegen.mjs` / `bake_gomap_styles.js` / `focustrail_flutter/tools/storybook_style.mjs`。

## 3. 地球（烘焙 / 对拍 / 度量）

| 脚本 | 状态 | 用途 |
|---|---|---|
| `bake_globe_assets.py` | 一次性 | 离线烘焙地球资产（NASA 纹理 / NE2 瓦片 / SRTM 法线 / 云 / 噪声 / 星场） |
| `bake_globe_borders.py` | 一次性 | 烘焙 Natural Earth 50m 国界/海岸线球面线资产 |
| `bake_globe_cloud.py` | 一次性 | 单独重烘 2K 云层 |
| `bake_globe_cloud_field.py` | 一次性 | 烘焙云场查表贴图 `cloud_field_2k.png`（2.2：复算 `cloud.fmat`/`earth.fmat` 的程序化云噪声为等距柱状图 R=cumulus / G=cirrus，并输出 8bit+双线性误差自检） |
| `bake_globe_space_field.py` | 一次性 | 烘焙深空静态色场 `space_field_1k.png`（2.1：复算 `space.fmat` 的星云带/银河/核球为等距柱状图，sRGB 编码 ×16；太阳日冕/圆盘仍由 shader 叠加） |
| `bake_globe_starfield.py` | 一次性 | 重烘 4200 星场 `starfield.json` |
| `downsample_globe_aux.py` | 一次性 | 由 2K normal/data/dark 生成 1K 辅助贴图（B6 中低档） |
| `export_cinematic_globe.mjs` | 一次性 | 从参考项目导出 cinematic 视觉真源 |
| `capture-globe-baseline.mjs` | 一次性 | 抓取参考项目基准帧到 `docs/globe-baseline/` |
| `capture-globe-compare.mjs` | 一次性 | Flutter Web POC 同参对拍截图 |
| `capture-globe-reference-hw.mjs` | 一次性 | 硬件 GPU 参考基准帧抓取 |
| `globe_compare_metrics.mjs` / `.py` | 一次性 | 同参帧指标（亮度/饱和度/p95/对拍差） |
| `a6-web-walkthrough.mjs` | 一次性 | A6 Web 走查（探索页/昼夜/平面切换） |
| `a7-web-walkthrough.mjs` / `a7-web-metrics.py` / `a7-handoff-metrics.py` | 一次性 | A7 交接走查与投影残差度量 |
| `benchmark-globe-interaction.mjs` | 按需 | 性能计划 Phase 0：`idle`/`drag`/`wheel` × 视口×DPR 的 rAF 与 JS 堆（`docs/globe-baseline/b7/report.md`） |
| `benchmark-globe-shell.mjs` | 按需 | 产品壳层（`lib/main.dart` release，带 Pin/标签/搜索胶囊）`idle`/`drag`/`wheel` × 视口×DPR；`--no-probe` 配干净包（按截图字节数等「地球出图」再 settle，`--globe-wait-ms`/`--min-shot-bytes` 可调），`--shot-dir` 存进入地球截图 |
| `globe-perf-gate.mjs` | 现行（手动/nightly） | 地球性能门禁（Phase 4）：评估冷启动 / POC 交互结果 JSON 对比 `docs/globe-baseline/b7/perf/perf-gate-baseline.json`（超阈值退出 1，`--advisory` 只报告）；`--run` 自起静态服务器跑 `measure-globe-coldstart` + `benchmark-globe-interaction`。`npm run perf:globe`；CI `.github/workflows/globe-perf.yml` |
| `benchmark-globe-scene.mjs` | 按需 | 逐层关层变体帧时间（`--variants default,noClouds,noSpace,...`） |
| `measure-globe-coldstart.mjs` | 按需 | 全新 profile 冷启动分段（配合 POC `?clouds=0` 等做逐层编译归因） |

## 4. 路线 / route_proxy

| 脚本 | 状态 | 用途 |
|---|---|---|
| `route-spike.mjs` | 按需 | 路线选点 Phase 0 样本验证（`docs/地图选点.md` §11） |

> route_proxy 自身单测在 `server/route_proxy/src/*.test.ts`（`npm test`），不在此目录。

## 5. 截图 / 视觉自查 / 诊断

| 脚本 | 状态 | 用途 |
|---|---|---|
| `shot.mjs` | 按需 | 视觉自查截图（ego-browser / Chrome headless） |
| `web_probe.mjs` | 按需 | CDP 打开 URL 截图并输出控制台/网络错误 |
| `serve_web.mjs` | 按需 | 本地预览 Flutter Web 产物 |
| `contact_sheet.ps1` | 按需 | 封面拼图 |
| `crop45.ps1` | 按需 | 4:5 裁图 |
| `generate_splash_art.ps1` | 按需 | 生成启动图素材 |
| `diagnose_flutter_build.ps1` | 按需 | Flutter 构建内存/耗时诊断 |
| `analyze_deps.ps1` | 一次性 | 依赖统计（硬编码旧路径，仅追溯） |
| `focus-zoom-tuner.html` | 按需 | 专注相机缩放调参工具 |

## 6. 文档与门禁

| 脚本 | 状态 | 用途 |
|---|---|---|
| `check_docs_links.mjs` | 现行（CI/本地） | 检查现行文档相对链接（历史/已知断链走 allowlist） |
| `check_web_data.mjs` | 现行（CI） | 见 §1 |
| `check_licenses.mjs` | 现行（CI） | 校验直接依赖已登记到 `THIRD_PARTY_NOTICES.md`、字体 OFL 文本齐全 |
| `generate_app_icon.ps1` | 按需 | 生成应用图标（1024 母版 → Android mipmap-* + iOS AppIcon） |

## 7. 子项目与 Flutter 侧工具

- `tools/globe-webview/`：开发期 Flutter Web 预览用的参考地球 iframe 包（参考项目地球子集 vendored，`npm run build` 输出到 `focustrail_flutter/web/globe_webview/`，已 gitignore；见其 README 与 ADR-0014）。
- `tools/scene-renderer/`：**占位子项目**（仅保留 `package.json` 与依赖声明，暂无源码与测试；见其 README）。
- `focustrail_flutter/tool/`：`run_gates.mjs`（门禁）、`check_layers.dart`（分层）、`check_coverage.mjs`（覆盖率 ratchet）、`fn_scan.dart`（函数规模扫描）、`i18n.dart`（i18n 校验/伪语言）、`measure_dx.mjs`（DX 基线）。
- `focustrail_flutter/tools/`：`storybook_style.mjs` / `port_storybook_style.mjs` / `check_storybook_style.mjs`（样式）、`bake_journal_stickers.mjs`、`bake_globe_stars.py`、`gen_journal_golden.mjs`、`journal_trip_sample.dart`。

## 8. 新增脚本约定

1. 先在本文件登记（分组 + 状态 + 用途），一次性脚本注明「一次性」。
2. 临时产物写 `tools/.cache/` 或 `output/`（已 gitignore），不要入库。
3. 脚本必须通过 `node --check tools/*.mjs tools/*.js`（tools CI）。
