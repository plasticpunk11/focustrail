# B7 阶段报告：第一性原理性能计划 Phase 0（部分）+ Phase 1 + Phase 2

> 计划：[explore-globe-performance-first-principles-plan.md](../explore-globe-performance-first-principles-plan.md)
> 日期：2026-12-31；构建：`flutter build web --release --no-tree-shake-icons -t lib/dev/globe_scene_poc_main.dart`（189 s）
> 环境：Windows 11 / Flutter 3.47.9 / HeadlessChrome **159** / ANGLE D3D11 / AMD Radeon Vega 8 / 8 线程
> 口径：`benchmark-globe-scene.mjs`、`benchmark-globe-interaction.mjs`（新）、`measure-globe-coldstart.mjs`；headless、release、medium 档。Android/iOS 未验证。

## 1. 结论（先看这五条）

1. **冷启动编译的大头是 `cloud.fmat`，不是 earth/space/aurora**：全新 profile 首帧
   98.4 s；只关云层（`?clouds=0`）首帧 **14.2 s**（−84 s，约 85%）；关极光 92.2 s
   （极光 ≈ 6 s）；关深空 98.9 s（深空编译≈0）。计划 §1.3 的「earth/cloud/aurora/space
   都重」需要按此修正：**云层单条就是几乎全部冷启动成本**。
2. **稳态帧时间有两个同等量级的 GPU 元凶：云层与深空**。1440×900@DPR1（8 s rAF）：
   default avg 18.02 / p95 33.3 / p99 33.5 ms；`noClouds` **16.70 / 16.9 / 17.1**；
   `noSpace` **16.70 / 16.9 / 17.1**；`noAurora` 17.17 / 17.0 / 33.4；`noBloom`
   17.17 / 16.9 / 33.4。单独去掉云或深空都能把 p99 拉回 17.1 ms——计划 2.1/2.2 的
   方向被证实，且**云层的「GPU + 编译」双收益使其优先级应高于深空烘焙**。
3. **本机 Chrome 从 B6 的 143 升到 159**：同一构建、同一机器，default 的 p95 从 B6 的
   17.2 ms 变为 33.3 ms（p50 仍 16.7）。B6 与本次不是同一浏览器版本，绝对值不可直接
   相减；归因一律用本次同进程同页的变体对比。
4. **Phase 1（无视觉风险修复）已落地**：通知分级、标签预排版缓存、Pin 卡子树按
   routeId 复用、搜索胶囊去 `BackdropFilter`、`chromeHidden` 脱离 Riverpod 状态、
   加载并发、热路径零分配、按需渲染（`onDemand`）。L0/L1 测试 13 例新增通过；
   既有 globe/explore 测试全部通过（`globe_b5_integration_test` 等 73 例）。
5. **Phase 0 仍缺**：GPU 真实时间戳分解（Chrome tracing / `FLUTTER_SCENE_PROFILE`
  pass 级 GPU 计时）、产品壳层（带 Pin/标签/搜索胶囊）拖动场景的 release 构建测量、
  1440×900@DPR2 / 4K 的拖动与冷启动。本轮 POC 没有覆盖层，Phase 1 的 UI 线程收益
  需在产品壳层构建后补测（§5）。

## 2. 新测量工具

| 工具 | 用途 |
|---|---|
| `tools/benchmark-globe-interaction.mjs`（新） | 场景矩阵：`idle` / `drag`（CDP 鼠标按下→圆弧拖动→抬起）/ `wheel`（CDP 滚轮），视口 × DPR（`desktop_1440x900@1`、`@2`、`desktop_1920x1080@1.5`、`mobile_390x844@3`），输出 rAF p50/p95/p99/max、JS 堆、POC 场景帧数 |
| `tools/benchmark-globe-scene.mjs`（既有） | 逐层关层变体（`default/noClouds/noAurora/noSpace/noBloom`）静置 rAF |
| `tools/measure-globe-coldstart.mjs`（既有） | 全新 profile 冷启动分段；配合 POC `?clouds=0` 等查询做逐层编译归因 |

## 3. 数据：稳态帧时间（POC，8 s rAF，1440×900@DPR1）

| 变体 | avg | p50 | p95 | p99 | max |
|---|---:|---:|---:|---:|---:|
| default | 18.02 | 16.70 | 33.30 | 33.50 | 50.20 |
| noClouds | **16.70** | 16.70 | **16.90** | **17.10** | 33.60 |
| noSpace | **16.70** | 16.70 | **16.90** | **17.10** | 33.30 |
| noAurora | 17.17 | 16.70 | 17.00 | 33.40 | 33.50 |
| noBloom | 17.17 | 16.70 | 16.90 | 33.40 | 33.70 |

数据：`b7/perf/poc-scene-variants.json`（本页默认值 = POC 默认参数，含 stars/meteors/borders/dust/space）。

## 4. 数据：交互场景矩阵（POC，5 s/场景）

| 视口 | 场景 | avg | p50 | p95 | p99 | JS 堆 |
|---|---|---:|---:|---:|---:|---:|
| 1440×900@1 | idle | 17.98 | 16.70 | 33.30 | 33.50 | 90.8 MB |
| 1440×900@1 | drag | 18.65 | 16.70 | 33.30 | 33.50 | 105.7 MB |
| 1440×900@1 | wheel | 17.36 | 16.70 | 17.10 | 33.50 | 102.6 MB |
| 1440×900@2 | idle | 17.86 | 16.70 | 33.30 | 33.60 | 107.2 MB |
| 1440×900@2 | drag | 17.67 | 16.70 | 33.00 | 33.70 | 109.9 MB |
| 1440×900@2 | wheel | 17.24 | 16.70 | 17.10 | 33.50 | 102.3 MB |

观察：
- **@DPR2 与 @DPR1 帧时间几乎相同**（17.67/17.86 vs 18.65/17.98），说明当前瓶颈不是
  像素填充而是每帧固定成本（编码/提交/合成）；P06「高 DPR 像素预算」在 POC 上未体现
  为 4× 成本，需在产品壳层（带覆盖层与全屏 backdrop）上复测后再决定 3.1 的预算值。
- 拖动与静置同档（POC 无 Pin/标签/胶囊覆盖层）；产品侧的拖动成本必须用真实壳层测。
- POC 场景帧数（`sceneFrames`）在 5 s 内为 294–317，即 ~60 fps 连续出帧（POC 默认
  `renderOnDemand=false`，与 B6 可比）。

## 5. 数据：冷启动逐层归因（全新 profile，medium）

| 变体 | nav→main | static | materials | assets | scene-build | **first-frame** |
|---|---:|---:|---:|---:|---:|---:|
| default | 2474 | 231 | 604 | 606 | 920 | **98 372 ms** |
| `?clouds=0` | 2867 | 199 | 574 | 576 | 863 | **14 227 ms** |
| `?space=0` | 3743 | 203 | 559 | 560 | 854 | 98 871 ms |
| `?aurora=0` | 2509 | 201 | 557 | 558 | 852 | 92 222 ms |

（单位 ms；数据：`b7/coldstart-*.json`。）
- 资源/材质/场景构建仍 < 1 s（688 ms 量级），与 B6 一致。
- 同进程第二次加载首帧 1.26 s（`perf/poc-scene-variants.json` 的 `firstFrameMs`）。
- 归因：云层 ≈ 84 s、极光 ≈ 6 s、深空 ≈ 0 s；其余（earth/大气/星/尘/流星/国界 +
  Bloom/FXAA/Resolve）≈ 14 s。**2.2 的云层简化同时是冷启动第一杠杆。**

## 6. Phase 1 改动清单（已实施）

| 条目 | 文件 | 做法 |
|---|---|---|
| 1.1 去 `BackdropFilter` | `features/explore/ui/widgets/explore_search_capsule.dart` | 0.94 不透明实色 + 静态阴影，去掉 `ClipRRect`+`ImageFilter.blur(14)` |
| 1.2 通知分级 | `features/explore/globe/globe_controller.dart` | 新增 `pose`（`ValueListenable<GlobeCamera>`）；拖动/惯性/自转/缩放只发 `pose`；`ChangeNotifier` 仅剩 `setSun` 等语义切换；新增 `isAnimating` |
| 1.2 标签层 | `globe_labels.dart` | `GlobeLabelTextCache` 按 (文案, 字号, 字重, 1/32 透明度档) 缓存 `TextPainter`；`ValueListenableBuilder(pose)` + `RepaintBoundary` |
| 1.2 Pin 层 | `explore_map_shell_widgets.dart`、`shared/map/map_pin_card.dart` | `_GlobePinLayer` 改 Stateful：卡片按版式键缓存同一 widget 实例（Flutter 对 identical 子树跳过重建）；每帧只算聚类/位置；路线中点 `Vec3` 缓存；透明度 1/64 量化且 `Opacity` 在 `RepaintBoundary` 之外；`MapPinCard._measure` 文本宽度缓存 |
| 1.2 时间线 | `globe_timeline.dart` | 非 debug 且未开 `GLOBE_TIMELINE` 时短路 `developer.Timeline.*` |
| 1.2 文案 Map | `explore_map_shell.dart` | `_labelTexts` 按 l10n 实例 memo |
| 1.3 并发加载 | `globe_scene_engine.dart` | 18 材质（含 6 条极光）+ 5 纹理 + 星场 + 国界一次并发；极光不再循环内 `await` |
| 1.4 chromeHidden | `controller/explore_controller.dart`、`app/app_shell.dart`、`ui/widgets/explore_map_section.dart` | 脱离 `ExploreState`，改 `ExploreController.chromeHidden`（`ValueNotifier<bool>`）；底栏与地图 section 各自 `ValueListenableBuilder` |
| 1.5 零分配 | `globe_scene_engine.dart`、`globe_scene_engine_view.dart` | `cameraFor` 复用 `PerspectiveCamera`；星场/极光/流星复用变换矩阵与向量；`updateTime` 时间未变直接返回；太阳只在 `sunLat/sunAngle` 变化时写入 |
| 1.6 按需渲染 | `globe_scene_engine_view.dart`、`explore_map_shell.dart` | `SceneRenderMode.onDemand` + `settleFrames: 2`；`pose` 变化 → `SceneViewController.requestFrame()`；减少动效时 `frozenTime: 0`；开关 `EXPLORE_GLOBE_ON_DEMAND=false` 可回退；POC 维持连续出帧 |

## 7. 验证

- `flutter analyze --no-pub lib/features/explore lib/app lib/shared/map`：0 issue。
- `node tool/run_gates.mjs --smoke`：lint（format-check / check-layers / fn-scan / i18n）与冒烟测试全部通过。
  （顺带修复：工作区把 `GlobeSceneEngine.load()` 的调试 `StateError` 换成中文后触发 i18n 扫描，已加 `// i18n-ignore`。）
- `flutter test --no-pub test/app test/shared/map test/features/explore`：**226 例通过，0 失败**
  （含新增 `globe_perf_phase1_test.dart` 13 例：通知分级 / 标签缓存 / chromeHidden 脱离状态 / 源码契约 / Pin 版式纯函数）。
- 视觉：本轮只改了搜索胶囊的合成方式（0.9 模糊 → 0.94 实色）。`locale_golden_test`
  的 explore 基线（en/ja）当前整体漂移且**与本次改动无关**：基准图是暗色骨架态，而工作区
  路线 C 的 `flutter_scene` 在 widget 测试环境无 GPU 后端→`_handleGlobeError` 退化 2D
  `TrailMap`（整屏像素都不同，389 855 / 390 000 px）。B6 时该基线也只有指南针 1310 px
  差异；本轮不刷新该基准，留待路线 C 合入后统一重录。
- Web release 构建（POC 入口）通过（189 s）。

## 8. 未完成 / 下一步（按证据排序）

1. **2.2 云层优先于 2.1 深空**：`cloud.fmat` 同时吃掉 84 s 冷启动编译与稳态 GPU
   （`noClouds` 即回 17.1 ms）。建议先做云：`sampleClouds/sampleCirrus` 降阶/查表 +
   `earth.fmat` 的 `if (uCloudsEnabled > 0.5)` 分支 + 云影复用云层结果；再评估深空烘焙。
2. **2.4 core-first**：冷启动 98 s 里 ~84 s 是云层，若 2.2 把云层降下来，core-first 的
   收益会从「先出 earth 再补云」变成「全层就绪本身就快」；`warmUp(sliceBudget)` 与
   分阶段 `onLoadStage` 进度已有接口。
3. **产品壳层测量**：用 `lib/main.dart` 的 release 构建（含 Pin/标签/搜索胶囊）跑
   `benchmark-globe-interaction.mjs`，验证 1.1/1.2/1.4/1.6 的 UI 线程与棋点收益
   （当前 POC 无覆盖层，测不到）。
4. **GPU 真实时间戳**：Chrome tracing 或 `FLUTTER_SCENE_PROFILE` 的 pass 级 GPU 计时
   （B6 的 `ScenePass 2.885 ms` 是 CPU 编码计时，不能当 GPU 时间）。
5. 高 DPR 拖动/冷启动（1440×900@DPR2、1920×1080@1.5、390×844@DPR3）在本机尚未跑完
   （本轮跑了 @1/@2 的 idle/drag/wheel，@2 未见 4× 成本，需产品壳层复核）。

## 9. 追加：Phase 2.4 core-first + Phase 2.2 云层查表（2026-12-31）

同一口径（HeadlessChrome 159 / ANGLE D3D11 / Vega 8，POC release 174 s）：

| 指标 | 旧（§3/§5 程序化云） | 新（`core-first` + 云图） | 数据 |
|---|---:|---:|---|
| 冷启动首帧（全新 profile） | 98 372 ms | **7 375 ms** | `coldstart-cloudmap.json` |
| 全部层就绪（layers-ready） | — | 7 798 ms | 同上（`?cloudmap=0` 对照 111 376 ms） |
| 静置 5 s rAF @DPR1 | 18.02 / p95 33.30 / p99 33.50 | 17.18 / **17.10** / 33.40 | `perf/interaction-cloudmap.json` |
| 拖动 5 s rAF @DPR1 | 18.65 / p95 33.30 / p99 33.50 | 18.05 / 33.20 / 50.00 | 同上（单次 5 s，p99 有抖动） |

- 视觉 A/B（同构建 `?cloudmap=1` vs `?cloudmap=0`）：`cloudmap-ab/{map,procedural}/` +
  `diff_*.png`（×8 放大）。default 整帧 mean |Δ| 0.065/255，diff 只在云边界细线；polarNight
  变化像素 0.55%、最大 24；无云层错位/缺失。
- 离线烘焙误差：cumulus mean 0.00016 / p95 0.00112 / max 0.00596；cirrus 0.00020 / 0.00133 / 0.00904。

## 10. 追加：Phase 2 收尾（2.3 早 Z / 2.1 深空 / 2.5 domCanvas / 2.6 进度 UI，2026-12-31）

同一口径（HeadlessChrome 159 / ANGLE D3D11 / Vega 8，POC release 232.5 s，`?spacemap=1` 默认）：

| 指标（1440×900@DPR1） | §9 之前（云图 + flutterCanvas） | 本次（+ 2.3 render_order + 2.5 dom + 2.1 深空图） | 对照 `?spacemap=0`（程序化深空 + 同顺序） |
|---|---:|---:|---:|
| idle avg / p95 / p99 | 17.18 / 17.10 / 33.40 | **16.72 / 16.80 / 17.10** | 16.72 / 16.80 / 17.10 |
| drag avg / p95 / p99 | 18.05 / 33.20 / 50.00 | **16.72 / 16.80 / 17.00** | 16.72 / 16.90 / 17.10 |
| JS 堆（idle / drag） | — | 97.5 / 95.8 MB | 99.5 / 101.5 MB |

- 数据：`b7/perf/interaction-spacemap.json`、`b7/perf/interaction-spacemap-procedural.json`（drag 5 s 单次）。`spacemap=0` 与默认几乎相同 ⇒ 帧时间收益来自 **2.3 `render_order` 让地球先画、深空被 early-Z 剔除**，不是深空烘焙；2.1 的收益回到「可见天空 96 hash → 1 次采样 + 更短程序」，视觉等价。
- 2.1 视觉 A/B：`b7/spacemap-ab/{map,procedural}/`（`default/sunrise/polarNight`）+ `diff_*_x8.png`。整帧 mean |Δ| 0.060–0.092/255；>1/255 像素 0.019%–0.313%；max 34/45/22（零散单像素）。离线 8bit+双线性 |Δ| mean 0.000027 / p95 0.000068 / max 0.000463。
- 2.5：`EXPLORE_GLOBE_PRESENTATION` 默认改为 `dom`，上述截图/基准均在默认 dom 下取得；`=flutter` 可回退。
- 2.6：骨架态阶段文案（`GlobeSkeleton(progress, label)` + `onWarmUpProgress`）已接；启动空闲预热评估为不做（内存/首屏竞争，见主计划 §12.6）。
- 2.3 极光 `culling: none` 与外大气全盘覆盖：评估后保留（`abs(dot(N,V))` 依赖双面；无 A/B 证据前不改）。
- 测试：`globe_space_map_test.dart`（新增）、`globe_perf_phase2_test.dart`（清单调用同步 `spaceMap`）、`globe_b5_integration_test.dart`（2.5 默认 dom）通过；`dart analyze lib test/features/explore` 0 issue。

## 11. 追加：Phase 0 P05 实证 + 产品壳层基线（2026-12-31）

**P05（1440×900@DPR2，5 s，POC，`benchmark-globe-interaction.mjs`）**

| 变体 | idle avg / p95 / p99 | drag avg / p95 / p99 |
|---|---|---:|
| 烘焙深空 + 地球先（默认） | 21.62 / 49.90 / 50.20 | 20.56 / 49.90 / 50.30 |
| 程序化深空 + 地球先 | 27.47 / 50.70 / 66.80 | 27.03 / 66.50 / 67.00 |
| 程序化深空 + 深空先（`?spacemap=0&spacefirst=1`） | 30.40 / 67.70 / 83.50 | 28.88 / 66.70 / 67.10 |
| 烘焙深空 + 深空先（`?spacefirst=1`） | 21.53 / 49.90 / 50.30 | 20.24 / 49.90 / 50.10 |

- `spacefirst` 只把 `FmatMaterial.renderOrder` 置 -1；数据 `b7/perf/{default,proc-order,p05-proc-first,map-first}-dpr2.json`。DPR2 下顺序只在程序化路径有差异（p95 +17 / p99 +17–33 ms）→ early-Z 生效实证；烘焙后顺序不敏感。DPR1 全部 ~16.7 ms（vsync 掩蔽，数据 `p05-*.json`）。

**产品壳层基线（`lib/main.dart` 干净 release，`--no-probe`，`tools/benchmark-globe-shell.mjs`，5 s）**

| 视口 | idle avg/p95/p99 | drag avg/p95/p99 | wheel avg/p95/p99 |
|---|---:|---:|---:|
| 1440×900@1 | 23.23 / 33.40 / 33.50 | 22.80 / 33.40 / 33.50 | 22.47 / 33.40 / 50.00 |
| 1440×900@2 | 26.08 / 33.50 / 33.50 | 33.12 / 50.20 / 66.80 | 27.87 / 49.80 / 50.10 |
| 1920×1080@1.5 | 25.34 / 33.40 / 33.50 | 38.89 / 66.70 / 83.30 | 29.96 / 50.10 / 50.80 |
| 390×844@3 | 30.78 / 49.90 / 50.30 | 40.46 / 80.80 / 100.10 | 32.37 / 50.10 / 50.40 |

- 数据 `b7/perf/shell-interaction.json`；进入 3D 地球后的截图 `b7/shell-baseline/*_entry.png`（含 Pin 卡/标签/搜索胶囊）。
- 探针版 A7_PROBE 构建开销显著（@DPR1 drag p95 50.1 vs 干净包 33.4 → `shell-interaction-probe.json`），基线一律用干净包。
- 真实壳层 @DPR1 仍 33.4 ms（POC 为 16.8 ms）→ 覆盖层/完整 App UI 线程是主要剩余成本；@DPR2/@1.5/@3 为 50–81 ms。作为 Phase 3 像素预算与 3.2/3.3 的输入。
- 工具：新增 `tools/benchmark-globe-shell.mjs`；POC 诊断 `?spacefirst=1`。

## 10. Phase 3（像素预算 / 自适应 / 回退，2026-12-31）

实现与契约详见计划 §12.8；本节只记数据与验证。

**1440×900@DPR2 同构建 A/B（POC release、HeadlessChrome 159 / ANGLE D3D11 / Vega 8、5 s、`benchmark-globe-interaction.mjs`）**

| 变体（`pixelbudget`） | 场景 | avg | p50 | p95 | p99 | 数据 |
|---|---|---:|---:|---:|---:|---|
| `0`（关闭预算，旧口径 5.18 MP） | idle | 25.13 | 16.78 | 50.09 | 66.87 | `perf/phase3-dpr2-budget0.json` |
| `0` | drag | 23.71 | 16.73 | 50.03 | 50.21 | 同上 |
| 默认 2.6 MP（pixelRatio 0.708×2 = 1.416） | idle | **16.89** | 16.67 | **16.90** | 33.33 | `perf/phase3-dpr2-budget.json` |
| 默认 2.6 MP | drag | **16.89** | 16.67 | **17.02** | 33.40 | 同上 |

- 结论：1440×900@DPR2 的 p95 从 50.0 ms 回到 16.9–17.0 ms（≈目标 16.7 ms 档），命中 2.6 MP 预算（5.18 MP → 2.60 MP）；POC 首帧仍 6.9–7.0 s（像素预算只改渲染目标大小，不重新编译管线）。
- 1440×900@DPR1 的 pixelRatio 恒为 1.0（预算不触发；`globe_perf_phase3_test.dart` 锁定），无画质变化。
- 交互期动态分辨率（0.75 / 200 ms 恢复）、自适应质量（FXAA → renderScale → 非核心层 → low 档 → 2D 兜底）、环境探测（WebGL2 / 软件渲染）本轮只在单测与源码契约覆盖；真实壳层 DPR2/DPR1 复测留 Phase 4 矩阵。
- 验证：`globe_perf_phase3_test.dart` 29 例通过；`test/features/explore` 197 例通过；`dart analyze` 0 issue；`node tool/run_gates.mjs --smoke` 通过；POC web release 构建通过（267.6 s）。

## 11. Phase 4：收口与回归（2026-12-31）

> 同一口径：Windows 11 / Flutter 3.47.9 / HeadlessChrome **159** / ANGLE D3D11 / AMD Radeon Vega 8 / 8 线程；release 构建；
> POC 入口 `lib/dev/globe_scene_poc_main.dart`（`--no-tree-shake-icons`），产品壳层入口 `lib/main.dart`（干净 release，`--no-probe`）。
> 数据：`b7/coldstart-phase4.json`、`b7/perf/phase4-poc-interaction.json`、`b7/perf/phase4-shell-interaction.json`、
> `b7/final-parity/`（`cur/` `qa/` `sequence/` `metrics/` `shell-shots/`）、`b7/perf/perf-gate-report.json`。

### 11.1 冷启动（POC，全新 profile）

| 阶段 | ms |
|---|---:|
| nav→main | 3 102 |
| static-resources | 211 |
| materials | 515 |
| assets | 516 |
| scene-build | 560 |
| deferred-materials（首帧后） | 14（累计 5 850） |
| deferred-assets（首帧后） | 27（累计 5 862） |
| **first-frame** | **5 827** |

- 相对 §9（7 375 ms）同口径略快；同口径 `globe-perf-gate.mjs --run` 另一次实测 7 662 ms（冷启动逐次波动
  5.8–7.7 s，与机器负载有关）；目标 ≤5 s 仍未到（底线 ≤10 s 内）。
- `measure-globe-coldstart.mjs` 在 `first-frame` 处结束，冷启动的 `layers-ready` 未单独记；热加载抓取日志里
  `first-frame` 0.83–0.91 s、`layers-ready` 1.50–1.53 s（延后层 ≈0.6–0.7 s；冷启动按 §9 口径约 +1.5–2.2 s）。

### 11.2 POC 交互矩阵（5 s/场景，`benchmark-globe-interaction.mjs`）

| 视口 | 场景 | avg | p50 | p95 | p99 | max | JS 堆 |
|---|---|---:|---:|---:|---:|---:|---:|
| 1440×900@1 | idle | 16.67 | 16.66 | 16.81 | 17.13 | 17.4 | 97 MB |
| 1440×900@1 | drag | 16.67 | 16.66 | 16.81 | 17.08 | 18.1 | 93 MB |
| 1440×900@1 | wheel | 16.67 | 16.67 | 16.80 | 17.24 | 17.3 | 103 MB |
| 1440×900@2 | idle | 16.67 | 16.67 | 16.83 | 17.12 | 17.4 | 108 MB |
| 1440×900@2 | drag | 16.67 | 16.67 | 16.80 | 17.16 | 17.3 | 102 MB |
| 1440×900@2 | wheel | 16.67 | 16.67 | 16.79 | 17.19 | 17.4 | 107 MB |
| 1920×1080@1.5 | idle | 16.72 | 16.67 | 16.89 | 17.29 | 33.9 | 94 MB |
| 1920×1080@1.5 | drag | 16.67 | 16.67 | 16.88 | 17.17 | 17.2 | 99 MB |
| 1920×1080@1.5 | wheel | 16.72 | 16.67 | 17.02 | 17.48 | 33.7 | 103 MB |
| 390×844@3 | idle | 16.67 | 16.66 | 16.89 | 16.97 | 17.0 | 108 MB |
| 390×844@3 | drag | 17.01 | 16.66 | 16.97 | 33.44 | 33.5 | 107 MB |
| 390×844@3 | wheel | 16.67 | 16.67 | 16.90 | 17.03 | 17.2 | 116 MB |

- 全部 12 格 p95 ≤ 17.02 ms、p99 ≤ 33.44 ms（单格 1 帧抖动）；像素预算（3.1）+ 交互期 0.75（3.2）让 DPR2 / 1.5 / DPR3 全部落在 16.7 ms 档。JS 堆 93–116 MB（仍高于 80 MB 目标，未处理）。

### 11.3 产品壳层矩阵（干净 release，`--no-probe`，`benchmark-globe-shell.mjs`，settle 12 s）

| 视口 | 场景 | avg | p50 | p95 | p99 | max | JS 堆 |
|---|---|---:|---:|---:|---:|---:|---:|
| 1440×900@1 | idle | 22.10 | 16.69 | 33.37 | 33.44 | 83.3 | 120 MB |
| 1440×900@1 | drag | 27.12 | 33.25 | 33.46 | 83.28 | 83.5 | 146 MB |
| 1440×900@1 | wheel | 22.60 | 16.70 | 33.38 | 33.47 | 50.0 | 158 MB |
| 1440×900@2 | idle | 39.19 | 33.21 | 116.58 | 233.65 | 284.0 | 143 MB |
| 1440×900@2 | drag | 29.86 | 33.28 | 50.02 | 99.95 | 133.2 | 165 MB |
| 1440×900@2 | wheel | 16.67 | 16.67 | 16.87 | 17.47 | 17.7 | 112 MB |
| 1920×1080@1.5 | idle | 29.17 | 16.76 | 83.86 | 133.06 | 166.6 | 176 MB |
| 1920×1080@1.5 | drag | 25.38 | 16.79 | 49.97 | 66.64 | 149.8 | 112 MB |
| 1920×1080@1.5 | wheel | 16.67 | 16.67 | 16.93 | 17.43 | 17.5 | 129 MB |
| 390×844@3 | idle | 23.78 | 16.73 | 33.63 | 67.03 | 99.7 | 160 MB |
| 390×844@3 | drag | 29.00 | 16.81 | 66.62 | 150.12 | 216.7 | 197 MB |
| 390×844@3 | wheel | 24.32 | 16.81 | 33.57 | 49.98 | 83.0 | 196 MB |

入口截图 `b7/final-parity/shell-shots/*_entry.png`（4 视口均为 3D 地球 + Pin 卡/标签/搜索胶囊，无骨架屏/无 2D）。
脚本修正：`--no-probe` 原先固定 sleep 7 s，首视口冷编译时会落在骨架屏上测帧时间（Phase 4 实测到一次）；
现改为轮询截图字节数判定「地球已出图」（骨架 ≈ 50–60 KB，出图 > 200 KB），出图后再 settle，`--globe-wait-ms`/`--min-shot-bytes` 可调。

**真实壳层的两个未达标/回归（必须记录）**

1. **壳层 DPR1 稳态仍是 ~33 ms p95（约 45 fps）**：POC 同机同视口 16.8 ms，差 ~5–10 ms/帧是完整 App 的
   UI/覆盖层固定成本（Pin 卡/标签/壳层 UI 线程）；Phase 0 壳层基线也是 33.4 ms（§11），Phase 1–3 没有改变
   这一档（Phase 3 的像素预算在 DPR1 恒为 1.0，设计如此）。→ §7「持续拖动 p95 ≤ 16.7 ms」在**产品壳层**
   仍未达标（POC 达标）。
2. **自适应质量在真实壳层会过度降级**：进入探索页后，壳层稳态帧时间（22–33 ms avg）持续超过 `slowFrameMs = 22`
   的 60% 判据，控制器按固定阶梯一路降级并重建引擎（每次重建本身是 1–3 帧 hitch）：
   - 1440×900@DPR2（基线机）实测：+22.9 s 打印 `[explore-globe] 自适应降级：纹理档 → low`（重建引擎），
     +29.9 s 打印 `[explore-globe] 持续低帧率，退化 2D` → **3D 地球被换成 2D 地图**；
   - 1440×900@DPR1：3 次运行里 1 次在进入后 ~7 s 内降到 low 档、2 次 30 s 内未降级（帧时间在 22 ms 阈值上下抖动）。
   - 结论：降级判据（>22 ms 占比 ≥60%）把「壳层 UI 线程成本」误判为「3D 过重」，而降级并不能降低 UI 线程成本
     → 阶梯走到 2D 兜底，与计划约束「不默认降级」冲突。**这是 Phase 3.3/3.4 引入的回归**；当前可用的回退开关是
     `--dart-define=EXPLORE_GLOBE_ADAPTIVE_QUALITY=false`，根治留后续批次（见 §11.6）。
   - 这也是壳层矩阵数字不稳定的原因（降级/重建过渡落在 5 s 测量窗内：同一视口两次运行 p95 可从 17 跳到 116 ms）。

### 11.4 与主计划 B7 合并的最终对拍（POC，同构建）

- **12 帧里程碑**（`b7/final-parity/cur/`）：default / sunrise / sunset / noon / polarNight / auroraCloseup ×
  desktop_1440x900 / mobile_390x844，全部非空白（mean luma 0.149–0.546，std 0.134–0.308，288–974 KB）。
- **逐层 A/B**（auroraCloseup，`*_no{borders,stars,meteors,rings,dust}` + `meteor-on`）：
  - desktop：borders 6.28% 像素变化、rings 7.68%、stars 0.028%、dust 0.056%；mobile 仅 borders 11.18%（其余在特写视口外，与 b3 一致）。
  - 流星：`meteor-on` 取 `time=10` 时第 0 条流星 `phase=(10+1.5)%11.5=0`、alpha=0 → 与 `nometeors` 无差（b3 亦同口径偏差）；改看 QA 态 `meteorQa`（t=10.518）：final vs b3 的 `nometeors` 变化 0.0925% 像素、max 70.9；final `meteorQa` vs b3 `meteorQa` mean|Δ| 0.0069/255 → 流星层仍在。
  - 尘粒：`dustQa` vs b3 `nodust` 7.18% 像素变化 → 尘粒层仍在。
- **10 秒实时序列**（auroraCloseup，1 s 间隔）：desktop `maxMeanAbsLumaDiff 0.00933` / `maxPixelsOver02Frac 0.00237`（b2：0.00956 / 0.00204）；mobile 0.01704 / 0.00547（b2：0.01734 / 0.00581）→ 无新增闪烁/漏帘。
- **整帧指标**（`b7/final-parity/metrics/`，全圆盘原始值，参考帧含 HUD/相位，只作冒烟）：
  - vs 参考（b0/ref）：luma corr 0.27–0.84（夜间/极光态最低，参考含 HUD/云相位）；mean|Δluma| 0.055–0.143。
  - vs B6（性能计划前，`b6/cur` 只有 default/polarNight 桌面）：default mean|Δ| 0.136/255（>1/255 像素 2.25%，max 58），polarNight 0.065/255（0.15%，max 73）→ **Phase 1–3 的视觉近似（云图/深空图/early-Z/domCanvas/像素预算）总影响极小**；更大的差来自 B3–B6 本身的视觉批次（vs b2 corr 0.82–0.99）。
  - 近似项逐层 A/B 证据沿用 §9（云图：default 整帧 mean|Δ| 0.065/255）与 §10（深空图：0.060–0.092/255）。

### 11.5 基准门禁（可重复执行）

- `tools/globe-perf-gate.mjs`（新）：评估冷启动 / POC 交互结果 JSON，与 `b7/perf/perf-gate-baseline.json` 逐项比较（冷启动首帧 ≤10 s（目标 5 s 记 WARN）；POC 4 视口 × 3 场景 p95 ≤20 ms、p99 ≤40 ms），超阈值退出 1；`--advisory` 只报告不失败；`--run` 自起静态服务器（`serve-static --port 0`，已修打印实际端口）并跑 `measure-globe-coldstart` + `benchmark-globe-interaction`。
- 基线阈值：`docs/globe-baseline/b7/perf/perf-gate-baseline.json`；本次评估：`perf-gate-report.json`（**PASS 25/25，1 WARN**：冷启动 5 827 ms 在目标 5 s 之上、底线之内）。
  `--run` 端到端验证一次（POC release、`--seconds 3`、输出到临时目录）：自动起服 → 冷启动 7 662 ms（WARN）→ 4 视口交互 p95 16.78–16.93 / p99 ≤33.23 → **PASS 25/25**；注入 p95=50 的失败样例 strict 退出 1、`--advisory` 退出 0。
- 入口：`npm run perf:globe`（= `node tools/globe-perf-gate.mjs --run`）；只评估已有结果：`node tools/globe-perf-gate.mjs --coldstart <json> --interaction <json>`。
- Nightly / 手动：`.github/workflows/globe-perf.yml`（`schedule` 03:23 UTC + `workflow_dispatch`，windows-latest 构建 POC release 后跑 `--run --advisory`，上传报告；托管 runner 无真实 GPU，数字不可比，默认只记录趋势与硬错误；有 GPU 的 runner 手动触发勾选 `strict` 才按阈值失败）。
- 壳层矩阵未纳入自动阈值（受 §11.3 的自适应降级过渡影响不稳定），保留为手动诊断。

### 11.6 未达标 / 后续

- 壳层 DPR1 稳态 33 ms p95（§11.3-1）：需继续拆 UI 线程/覆盖层成本（Pin 层每帧布局、标签层、壳层其余动画）。
- 自适应质量误降级 / 退 2D（§11.3-2）：建议下一批（Phase 5）改为「降级无效即停」——每次降级后比较窗口平均帧时间，
  无显著改善就钉住当前档且不触发 2D 兜底；或把降级判据抬到明显不可用（如 >40 ms 占比）。需同步更新
  `globe_perf_phase3_test.dart` 的 3.3 契约与计划 §12.8。
- JS 堆 93–116 MB（POC）/ 112–197 MB（壳层）仍高于 80 MB 目标；启动空闲预热仍不做（§12.6）。
- 冷启动首帧 5.8 s 未到 ≤5 s 目标（底线内）；GPU 真实时间戳（Phase 0.2）仍未做；Android/iOS 真机未验证。
