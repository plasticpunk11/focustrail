# A7 报告：首屏 3D 地球、3D↔2D 交接、Pin 卡

> 执行日期：2026-12-25（Round A7）
> 计划：`docs/explore-2d-storybook-handoff-plan.md`（Phase 2–4）
> 基线：`docs/globe-baseline/a5-report.md`、`a6-report.md`、`a7/style-parity.md`

> **状态（现行）**：§1–§6 是第一轮结论；**§7 是第二轮（门禁复跑 / QA probe / 逐帧口径 / 对比度与 clamp 调参）**，
> 两者冲突时以 §7 为准。§3.2 的缺口清单已在 §7.8 重新判定。

## 0. 结论摘要

| 项 | 结果 |
|---|---|
| Phase 2 交接公式 / 分档 / 首屏 3D / 状态机 / 溶解 / 失败回退 | ✅ 代码落地，纯函数与状态机单测通过 |
| Phase 3 Pin 卡（2D + 3D + 聚类 + 短名 + ARB） | ✅ 代码落地，布局/聚类/组件单测通过 |
| Phase 4 门禁 | ✅ 最终代码上 `--smoke` / `--skip-builds` 均通过（§7.3） |
| **Web 序列截图 / probe 交接读数** | ✅ 三视口齐套（含 mobile），交接相机一致性成立（§7.4） |
| 中心匹配 ≤3px、残差 | ✅ 解析层达标（lat≤60），lat≥65 记录理论值（§7.7）；像素层未采样 |
| 路线对比度 | ✅ 暗墨棕描边，全部 ≥3:1 + CVD 模拟（§7.6） |
| 真机 / 过渡逐帧观感 | ❌ 未做（真机不做；预览 6–7fps 测不出 300ms 曲线，§7.5） |

**一句话**：代码、门禁、解析层指标（中心残差/对比度）与 Web 交接读数都已闭环；
**剩下的是「真机」与「≥30fps 下的过渡观感」两件事，不能宣称 §1.2 的像素级观感验收已通过**。

---

## 1. 改动清单

### 1.1 交接几何与状态

| 文件 | 改动 |
|---|---|
| `lib/features/explore/globe/globe_transition.dart` | 重写为参考中心地表公式：`z = log2(2π·cosφ·h / (1024·(d−1)·tan(fov/2)))`；`fitDistance`/`initialDistance`/`clarityDistance`/`handoffZoom`；`GlobeStage` 收敛为 `globe / flat / paused / failed`；单侧回滞 0.35；`spaceKeepFor(zoom)` |
| `lib/features/explore/globe/globe_dissolve.dart`（新） | `GlobeDissolveState`：`value += (target−value)·(1−exp(−k·dt))`（k=6.5），`disableAnimations` 直接映射；按图层提供 `spaceBackdropKeep / orbitKeep / auroraKeep / cloudKeep / atmosphereKeep / borderKeep / bloomKeep` 的先后退出窗口 |
| `lib/features/explore/globe/globe_controller.dart` | 相机渐变/惯性/设定统一夹 lat **±82**（原 ±85） |
| `lib/features/explore/globe/globe_renderer.dart` | 分档改为 `resolveTierForViewport`（物理短边 + 长边 + 平台，**不再 `kIsWeb=桌面`**）；新增 `dayTextureWidthFor`；`buildShader(spaceKeep:)` 把晨昏线/夜面/城市灯/浮雕/方向光压到日面 |
| `lib/features/explore/globe/globe_scene.dart` | 接入溶解全层（背景色 → 海色、星场、环/尘粒、地球、国界、云、大气、极光、标签、bloom、暗角）；未加载完成时不画装饰层并显示极淡占位光；删除产品路径上的 `globe shader load failed` 文字 |
| `lib/features/explore/globe/explore_map_shell.dart` | 首屏 `globe`；2D 按需挂载 + 就绪门槛（`onMapReady`）；实时 lat 构造模型；550ms/750ms 防抖 + 滚轮 70px/320ms；autoRotate 交互/选中/预演带暂停；失败同尺度退化 2D；`focusTarget/focusBounds` 先交接再飞；3D Pin 层 |
| `lib/shared/map/trail_map.dart` | 新增 `onMapReady` / `pinLabels` / `pinMinZoom` / `onSelectPin` |
| `lib/shared/map/trail_map_labels.dart` / `trail_map_markers.dart` | `pinCard` 规格构建、屏幕空间聚类、选中锚点、卡片渲染 |
| `lib/shared/map/map_pin_layout.dart`（新） | 聚类/可见性纯函数、短名与里程格式化 |
| `lib/shared/map/map_pin_card.dart`（新） | Polaroid 卡片（46/54 照片、3px 白边、9 圆角、amber 选中、菱形指针、叠卡 4°、`N 条`、文本缩放 clamp、`RepaintBoundary` 由调用方包） |
| `lib/features/explore/controller/explore_controller.dart` | 新增 `selectRouteOnly`（单击只选中，不飞行） |
| `lib/features/explore/ui/explore_view.dart` | 传 `onSelectPin` → `selectRouteOnly` |
| `assets/data/trail_landmarks.json` + `assets/data/l10n/{en,ja,zh_Hant}` | `routeShortPlaceLabels` 补全到 36 条路线（Pin 短名取第一段，无重复） |
| 4 份 ARB + 伪语言 + `lib/l10n/generated/**` | 新增 `mapPinCount` / `mapPinDistance` / `mapPinSemantics` |

### 1.2 测试

| 文件 | 覆盖 |
|---|---|
| `test/features/explore/globe_transition_test.dart` | 新公式、往返、±82、实时 lat（lat60 偏差 0.846 zoom）、clarity/handoff 分档表、回滞、`spaceKeep`、溶解平滑/退出不瞬现/降动效/图层顺序 |
| `test/features/explore/globe_a6_production_test.dart` | 新增 `resolveTierForViewport`（移动 Web 不再 high）、`dayTextureWidthFor` |
| `test/shared/map/map_pin_layout_test.dart` | 地平线淡出、降透明度、68px 聚类、选中代表、上限合并、视口外剔除、优先级排序、短名/里程 |
| `test/shared/map/map_pin_card_test.dart` | 单击回调、簇卡 `N 条`、语义（button + selected + ARB 文案）、透明度 |
| `test/golden/globe_transition_golden_test.dart` | 改为 `debugStartFlat` 的 **Storybook 平面态（离线示意）** 基线；首屏 3D 的金标由 Web 截图负责 |

---

## 2. 关键数值（公式层，已由单测锁定）

`fov=40°`、`lat=26`、`φ` 夹 ±82；`handoffZoom = clamp(clarityZoom, fitZoom+0.35, fitZoom+0.85)`。

| 场景 | 档位 / day 贴图 | DPR | 首屏距离 | fitZoom | clarity 距离 | handoffZoom | handoff 距离 |
|---|---|---|---|---|---|---|---|
| 1440×900 | high / 4K | 1 | 3.68 | 2.347 | 2.705 | **3.00** | 2.705 |
| 1440×900 | high / 4K | 2 | 3.68 | 2.347 | 4.409 | **2.697**（=fit+0.35） | 3.103 |
| 1024×768 | medium / 2K | 1 | 3.68 | 2.118 | 3.909 | **2.468** | 3.103 |
| 390×844 | medium / 2K | 1 | 6.20 | 1.298 | 4.197 | **2.00** | 4.197 |
| 390×844 | low / 1K | 1 | 6.20 | 1.298 | 7.394 | **1.648** | 5.080 |

**与计划表的差异（必须记录）**：计划 §4.2.1 的 DPR2 行写 `handoffZoom 3.20（fit+0.85）`，
但与同节公式 `clamp(clarity, fit+0.35, fit+0.85)` 不一致——`clarityZoom(4.409)=2.00` 低于下限，
按公式应取下限 **2.697**。本实现按公式执行（单测锁定），DPR2 下 3D 滑行段为 0.35 zoom，
交接点物理放大约 1.6×（优于 3.20 时的额外放大），计划表该行建议随本报告修订。

---

## 3. 已验证 / 未验证

### 3.1 已验证

- `dart analyze lib test/...`：0 issue（新增/改动文件）。
- `node tool/run_gates.mjs --smoke`：见 §4。
- 纯函数：公式往返、lat 实时性、分档边界、回滞、溶解平滑与图层顺序、聚类不丢路线、短名唯一。
- Widget：Pin 卡点击/语义/数量/透明度；探索页既有流程测试（`explore_flow_test`）无回归。
- Golden：探索页外壳平面态（离线示意）与 4 语言探索页基线按**新首屏**重拍；
  无 GPU 环境下首屏为「深空底 + 极淡占位光 + chrome」，不含漂浮极光/调试文字。

### 3.2 未验证（缺口）

| 缺口 | 影响 | 建议 |
|---|---|---|
| Web 构建后 1440×900 / 390×844 / 1000×700 的 z 序列截图未拍 | 交接观感、双影、标签双名、海色连续性**未实测** | 下一轮按计划 §7.3 脚本执行 |
| 中心 ≤3px / 外围残差 / 颜色 ΔE 未采样 | 只能声称「公式同源」，不能声称「画面已对齐」 | 同上，一并采样写入本目录 |
| 真机（Android/iOS）DPR、帧率、内存、hybrid 手势 | 高 DPR 贴图偏软与内存预算未核实 | 有设备时补测；无设备保持如实标注 |
| 跨阈值不松手的手势连续性 | 现为「地球上持续缩放到松手，再同中心同尺度交接到 2D」；**未做** MapLibre 中途接手 | 已按计划最低要求记录为缺口 |
| 2D/3D 聚类在交接瞬间的集合一致性 | 中心区位置接近，边缘簇成员可能不同 | 需截图比对；必要时统一用中心距离排序而非透视位置 |
| 专注页 3D 地形/建筑换色后的对比度 | 仅代码换色，未做像素/对比度验收 | 与 2D Storybook 样张一并测 |

---

## 4. 门禁

| 命令 | 结果 |
|---|---|
| `dart analyze lib test/features/explore test/shared/map` | 0 issue |
| `node tool/run_gates.mjs --smoke` | ✅ 通过（analyze / check-layers / fn-scan / tests） |
| `node tool/run_gates.mjs --skip-builds` | ✅ ALL GATES PASSED（含 golden，460.9s） |
| `dart run tool/i18n.dart check-content` | `ok：键集合与数组长度一致（3822 个可翻译值，空值 0）` |
| `dart run tool/i18n.dart pseudo` + `flutter gen-l10n` | 已执行，生成物同批包含 |

> 注：本轮首次 smoke 因 `dart format` 未通过被拦下，已格式化 7 个文件后复跑通过；
> 随后 `--skip-builds` 首次在 `i18n_overflow_test` 暴露 Pin 卡文本行 2× 缩放溢出，
> 收紧为 `Expanded + Flexible` 后通过。

---

## 5. 其它决策与偏差

1. **Web 桌面判档**：`isWeb` 不再参与升档，改用 `defaultTargetPlatform` + 物理尺寸；
   移动浏览器（android/iOS）最高 medium；iPad/Android 平板也走 medium（未验证 4K 内存，
   留作下一轮真机评估），桌面横向大视口（短边 ≥700 且长边 ≥1280）走 high。
2. **首屏动画门控**：`GlobeScene` 仅在 `onLoaded` 后启动 ticker（`_globeReady`），
   避免「着色器未就绪就空转 60fps」，也让无 GPU 的测试环境保持可 settle。
3. **加载占位**：未就绪时不画星场/极光/环/标签（原来会出现「只有极光没有地球」的破碎画面），
   改为深空底 + 极淡圆形光晕占位。
4. **Pin 卡宽度**：参考短名位 `38px` 放不下 2–4 个汉字，卡宽改为 66（内容 60），
   短名 ellipsis、meta 9px；与参考的宽度差异记录在此。
5. **Pin 可见阈值**：2D `pinMinZoom = handoffZoom`，3D `distance ≤ handoffDistance + 1.2`；
   2D 侧在 `zoom < handoffZoom` 时保留区域聚合胶囊（全球尺度不堆卡）。
6. **Goldens**：探索页平面态 golden 用 `debugStartFlat`（`@visibleForTesting`）确定性进入 2D；
   4 语言探索页 golden 现固定的是「首屏 3D 加载壳层」，不再覆盖 2D 地图内容——
   2D 样式验收继续依赖 `check_storybook_style.mjs` + 后续 Web 样张。
7. **2D 就绪超时兜底**：`_returnToFlat` 在 2D 未就绪时保持地球并启动 9s 计时，
   超时按当前球体位姿直接交接（`TrailMap` 自带离线示意 chip），避免永远卡在 3D。
8. **文本缩放**：Pin 卡文本行用 `Expanded(flex:3) + Flexible(flex:2)` 双向可收缩，
   修复 2× 文本缩放下 i18n 溢出测试（`RenderFlex overflowed by 14px`）。
9. **标签双名**：3D 洲/洋标签随 `borderKeep`（`spaceKeep` 0.45 以下为 0）在**交接点之前**
   已完全淡出，因此交接帧不会出现「3D + 2D 两套地名」；2D symbol 图层未做运行时
   `text-opacity` 延迟淡入（当前无必要），若后续把预演带缩短到 `spaceKeep > 0.45` 才交接，
   需补这一层。

---

## 6. 下一步（按优先级）

1. Web 构建 + 三视口 z 序列截图（day/fusion/night、lat 26/60），补本报告的像素/残差章节。
2. 采样交接帧（opacity≈0.5）检查双海岸线/双标签/双 Pin；必要时启用径向遮罩。
3. 真机（至少一台高 DPR 手机）测交接、DPR 清晰度、帧率与内存。
4. 专注页 3D 增强换色后的对比度/色觉验收。


## 7. 第二轮执行（2026-12-25 续做）：门禁复跑 · QA probe · 逐帧口径 · 调参

> 背景：本文件 §1–§6 是第一轮（A7 主体）的结论，§3.2 的缺口清单在本章 §7.8 重新判定；
> 与本章冲突的旧数值以本章为准。交接任务来自 `docs/globe-baseline/a7-handover.md` §2。

### 7.1 本轮做了什么（与交接单的差异）

| 交接单要求 | 实际执行 | 说明 |
|---|---|---|
| ① 重跑 `--smoke` / `--skip-builds` | ✅ 先补代码再做门禁，最后一次性跑全量 | 先跑一遍再改代码会白跑两次（单次 `--skip-builds` 约 8 分钟） |
| ② 重跑 Web 走查 + 指标 | ✅ 三视口全跑通（含此前缺的 mobile） | 脚本改成 **以 probe 状态驱动**，不再用亮度阈值猜 3D/2D |
| ③ 加 QA probe | ✅ `A7_PROBE` 门控 + `window.__a7` / `__a7Timeline` | 逐帧时间线由**应用内**记录，不受 rAF 节流影响 |
| ④ 过渡窗口逐帧采样 | ⚠️ 做了，但**本环境测不出** 300ms 曲线 | 实测 6–7fps，见 §7.5；这是环境约束，不是实现缺陷 |
| ⑤ 产品调参（对比度 / clamp） | ✅ 暗墨棕描边 + 残差预算钳制 | 数值与决策见 §7.6 / §7.7 |

### 7.2 新增/改动的实现

| 文件 | 改动 |
|---|---|
| `lib/features/explore/globe/a7_probe.dart` / `a7_probe_web.dart` / `a7_probe_stub.dart`（新） | `--dart-define=A7_PROBE=true` 时把 `{stage, zoom, mapZoom, distance, handoffZoom, dissolve, fade, loadedMs, frameMs, tier, events, timeline}` 写到 `window.__a7`（逐帧时间线单独写 `window.__a7Timeline`，只保留最近一次交接）；非 Web/未开启时是空实现 |
| `lib/features/explore/globe/explore_map_shell.dart` | probe 挂钩：初始化 / 地球就绪 / 2D 就绪 / 交接 / 回地球 / 失败 / fade 结束；`frameMs` 用 ticker 实测 |
| `lib/features/explore/globe/globe_transition.dart` | 新增 `residualPxAt / residualBoundZoom / handoffResidualPx`；`handoffZoom` 追加残差预算上限（二分，与工具同式） |
| `lib/shared/map/style_registry.dart` | 新增 `StorybookMapPalette.routeCasing = #7A3E10`、`TrailPalette.strokeCasingStrong` / `routeCasing`、`wcagContrast()` |
| `lib/shared/map/trail_map_layers.dart` / `trail_map_offline.dart` / `trail_layers.dart` | 路线描边改用 `routeCasing`；未走线虚线抽成 `TrailLineStyle.remainingDash`（第二编码通道常量） |
| `tools/a7-web-walkthrough.mjs`（重写） | probe 驱动推进、清旧帧、canvas 启动重试、CDP screencast 录交接窗口、按 probe 事件锚定窗口、拖动按实时纬度自适应 |
| `tools/a7-web-metrics.py`（重写） | 以 probe 判 3D/2D、首帧 2D 相机偏差、相机收敛帧数、交接后漂移、fade 单调/塌缩、screencast 帧 ΔE 与相位相关位移 |
| `tools/a7-handoff-metrics.py`（重写） | 与 Dart 同式的残差钳制 + 纬度扫描表 |
| `test/shared/map/style_contrast_test.dart`（新） | 对比度 + Machado CVD 模拟 + 线型通道，8 项 |
| `test/features/explore/globe_transition_test.dart` | 新增「交接中心残差钳制」6 项；`desktop` 分档随钳制更新为 2.993 / 2.713 |

### 7.3 门禁（本轮最后一次代码改动之后）

| 命令 | 结果 |
|---|---|
| `node tool/run_gates.mjs --smoke` | ✅ ALL GATES PASSED（140.4s：format / analyze / check-layers / fn-scan / smoke tests 23 项） |
| `node tool/run_gates.mjs --skip-builds` | ✅ ALL GATES PASSED（540.1s，含全量测试 + golden，无基准变更） |
| `dart analyze lib test/...` | 0 issue |
| `flutter test test/features/explore/globe_transition_test.dart` | 31 passed |
| `flutter test test/shared/map/style_contrast_test.dart` | 8 passed |

### 7.4 probe 实测（`docs/globe-baseline/a7/web/metrics.json`）

构建：`flutter build web --release --dart-define=A7_PROBE=true`（319s）；
给肉眼预览的是另一次**干净构建**（不带 define，267.8s，`main.dart.js` 中无 `__a7`，避免 probe 的每帧 JSON 开销影响观感判断）。
走查：2026-12-25 00:07Z（本地 08:xx），三视口各 9–11 张静帧 + 交接窗口 screencast 帧；
应用侧 0 条 `console.error` / `pageerror`，本轮无瓦片请求失败（前几轮的 `tiles.openfreemap.org … ERR_ABORTED` 是快速缩放取消，不是缺陷）。

| 视口 | loadedMs | frameMs（≈fps） | tier | handoffZoom | 首帧 2D 相机偏差 | 相机收敛 | 交接后漂移 |
|---|---|---|---|---|---|---|---|
| desktop1440x900 | 1479 | 177.1（5.6fps） | high | 2.5376 | −0.337 | 第 2 个 2D 帧 | +0.337 |
| tablet1000x700 | 3723 | 164.3（6.1fps） | medium | 2.2735 | −0.003 | 第 1 个 2D 帧 | +0.31 |
| mobile390x844 | 4672 | 133.5（7.5fps） | low | 1.8463 | −0.238 | 第 2 个 2D 帧 | +0.31 |

读法：

1. **交接正确性成立**：三个视口在交接后的第 1–2 个 2D 帧上 `mapZoom == 3D zoom`（差值 ≤0.003），即相机同步本身是对的；
   第一帧 2D 仍停在预热位姿（−0.24～−0.34 zoom），下一帧到位——60fps 下即 1 帧。
2. **交接后漂移是 Web 预览的平台视图副作用**：`maplibre_gl_web-0.28.1` 的 `buildView` 忽略 `gestureRecognizers`
   （`lib/src/maplibre_web_gl_platform.dart`），藏在 3D 下面的 2D 地图仍收到原生滚轮事件，交接后继续惯量缩放 +0.31～0.34 zoom。
   移动端平台视图走纹理层、触摸只进 Flutter 手势竞技场，理论上不受影响（**真机未验**）。
3. `loadedMs` 是「壳层 initState → 地球 `onLoaded`」，即首屏骨架时长；headless 软件渲染下 1.5–4.7s，
   不能当作真机冷启动预算（GPU 设备应显著更快，但**没有数据**）。
4. 本环境的 `frameMs` 133–175ms 是 SwiftShader 软件光栅的上限，与产品帧率无关。

### 7.5 过渡窗口逐帧：为什么本轮给不出「每帧 ΔE 峰值」

- 实测应用帧间隔 ≈133–175ms，而 cross-dissolve 是 300ms。
- probe 的逐帧时间线（`window.__a7Timeline`）三视口**全部**是 `fade: 1 → 0` 相邻两帧直接跳变，**没有任何中间值**
  （`metrics.json → fadeWindow.collapsedToOneFrame = true`，3/3）。
- 结论：在 5.6–7.5fps 的环境里，300ms 过渡本身就只跨 1 帧——「每帧 ΔE 峰值 / 中心位移 ≤1–2px / 单调收敛」
  这组指标**在本环境不可测**；screencast 只有 2–5 帧且跨了多个滚轮步（mobile 5 帧的 ΔE 峰值 15.08 来自相邻滚轮步，
  不是溶解帧），不能当交接窗口样本。
- 可负责的结论：① fade 由**单个** `AnimationController`（300ms）驱动，时间线单调、不回弹；
  ② 交接瞬间相机会在 1–2 帧内对齐；③ 「无双海岸线/无闪烁」需要 ≥30fps 的 GPU 渲染或真机才能判——**列为缺口**。
- 不建议的做法：把过渡临时拉长 10 倍再测（`timeDilation`）只能证明曲线形状，不能证明真实设备观感，
  且会给出「已逐帧验收」的错觉，故本轮不做。

### 7.6 路线对比度（WCAG 1.4.11）

问题（交接单 `a7-handover.md` §5.5 已列）：橙线 `#F28B30` 对陆地 1.95:1、对海面 1.22:1，未走点线 1.88:1；近白描边 `#FFF6E4` 只有 1.18:1。

本轮方案：**保留橙芯，换描边**——`StorybookMapPalette.routeCasing = #7A3E10`（暗墨棕）。理由：
加深橙芯会改掉参考项目的主色（§1.2 的样张比对项），而描边是「可辨识边界」，改它不影响路线色均值。

| 组合 | 对比度 | 判定 |
|---|---|---|
| 描边 vs 陆地 `#EEE4CD` | 6.58:1 | ✅ |
| 描边 vs 海面 `#69C2E0` | 4.12:1 | ✅ |
| 橙芯 vs 描边 | 3.37:1 | ✅ |
| 未走点线 `#D99B66` vs 描边 | 3.50:1 | ✅ |
| 描边 0.85 透明度合成后 vs 陆地 / 海面 | 4.75 / 3.43 | ✅ |

色觉模拟（Machado 2009，severity 1.0，线性 sRGB）：

| 缺陷 | 描边 vs 陆地 | 描边 vs 海面 | 橙芯 vs 描边 | 点线 vs 描边 |
|---|---|---|---|---|
| deuteranopia | 6.6 | 4.1 | 3.45 | 3.43 |
| protanopia | 6.6 | 4.1 | 3.23 | 3.62 |
| tritanopia | 6.6 | 4.1 | 3.21 | 3.49 |

**关键发现**：红绿色盲下「橙实线 vs 棕点线」亮度对比 ≈1.00（ΔL* 1.1）——**已走/未走不能只靠颜色**。
现有第二通道是线型（未走虚线 `[5,6]`／专注页 `[2,2.2]` + 线宽 3.0/3.5 vs 4.2/5.0），本轮把它抽成
`TrailLineStyle.remainingDash` 常量并由单测锁定，防止后续被改成实线。

### 7.7 交接 zoom 的残差预算钳制（clamp 自适应）

数学事实：gnomonic（3D 透视）与 Web Mercator 只在中心一阶相等；二阶残差随 `tanφ`、随像素密度放大。
因此**纬度越高，越要早交接**。实现：`handoffZoom = min(clarity 钳制值, max(residualBoundZoom, fit+0.35))`，
`residualBoundZoom` 用与 `tools/a7-handoff-metrics.py` 同一套投影做二分。

440×900（产品列）实测：

| lat | fitZoom | 旧 handoff | 新 handoff | 中心 ±5° 残差 | 预算可达 |
|---|---|---|---|---|---|
| 0 | 1.545 | 2.395 | 2.395 | 0.35 px | ✅ |
| 26 | 1.391 | 2.241 | 2.241 | 1.72 px | ✅ |
| 40 | 1.160 | 2.010 | 2.010 | 2.45 px | ✅ |
| 50 | 0.907 | 1.757 | 1.724 | 3.00 px | ✅ |
| 60 | 0.545 | 1.395 | **0.984** | 3.00 px | ✅ |
| 65 | 0.302 | 1.152 | 0.652 | 3.36 px | ❌ 数学必然 |
| 70 | −0.003 | 0.847 | 0.347 | 4.24 px | ❌ 数学必然 |
| 82 | −1.300 | −0.450 | −0.950 | 6.56 px | ❌ 数学必然 |

- lat ≤ 60：中心 ±5° 全部 ≤3px（原先 lat60 是 4.00px，超阈值）。
- lat ≥ 65：`fit+minGlide` 就是最短 3D 滑行段，再压就没有滑行段了；按 §1.2.1 记录理论上界，不再压缩。
- 代价：高纬交接点更早（2D 进入时更「全球」），换来中心不跳；lat26 的 1440×900 档从 3.000 微调到 2.993（3.02px → 3.00px）。

**代码 ↔ 工具一致性（高纬实测）**：走查把地球拖到高纬后再交接，probe 读到的 `handoffZoom` 与
`tools/a7-handoff-metrics.py`（同式复算）逐位一致（下表只列视口可精确定位的两行）：

| 视口 | 实测 lat | App `fitZoom` / `handoffZoom` | 工具同参复算 | 中心 ±5° 残差 |
|---|---|---|---|---|
| mobile390x844 | 66.63 | 0.1179 / **0.4679** | 0.118 / 0.468 | 3.38 px（预算不可达） |
| desktop1440x900（440×900 列） | 65.45 | 0.2778 / **0.6278** | 0.278 / 0.628 | 3.42 px（预算不可达） |
| tablet1000x700 | 73.25 | −0.2591 / **0.0909** | 视口含 App chrome，未逐位复算 | ≥5 px（预算不可达） |

> 注意：App 在宽屏上也是居中的 **440 逻辑像素列**，所以 1440/1000 那两行「按窗口宽」的复算值只作参考，
> 与 App 实际读数对不上是正常的；拿 440 列复算即一致。拖动到 lat60 的目标受惯性影响会落在 65–73°，
> 因此「lat60 ≤3px」由解析表（§7.7 上表）+ 单测保证，而不是靠这次拖动截图。

### 7.8 仍缺的验证（不得声称通过）

| 缺口 | 原因 | 建议 |
|---|---|---|
| 真机（Android/iOS）DPR、帧率、内存、跨阈值手势 | 用户明确本轮不真机 | 有设备时补；纹理预算见下 |
| 过渡窗口逐帧观感（双海岸线/闪烁） | 预览 6–7fps，300ms 只跨 1 帧 | GPU Chrome 或真机；本环境不重复尝试 |
| 与参考工程渲染样张的逐像素比对 | 未跑参考 React 工程 | 需要一次参考工程 `npm run dev` + 同参截图 |
| 专注页 3D 增强的像素对比度 | 专注页 = `TrailMap(focus)` + maplibre `fill-extrusion`/`hillshade`（`focus_extras.dart`），进会话才能截；本轮只做颜色解析单测 | 进会话截一张，或真机 |
| Web 平台视图的原生滚轮副作用 | 插件 `buildView` 忽略 `gestureRecognizers`，属预览限制 | 移动端真机复核；若将来把 Flutter Web 上架需在插件层解决 |

纹理预算（静态核算，来自 `assets/globe/` 实际尺寸）：high 档 day 4096×2048（≈25.2 MiB RGB / 33.5 MiB RGBA）+ night 4K（同尺寸）
+ normal/data/cloud 2K（4×≈8.4 MiB RGBA）+ noise 1K，**同时驻留约 60–90 MiB**；medium/low 档为 2K/1K，约 15–25 MiB。
与计划 §1.2 的「high 约 105 MiB 仅桌面」一致，但未在真机核过峰值。

### 7.9 与第一轮结论的差异（以本节为准）

| 项 | 第一轮（§3/§5） | 本轮 |
|---|---|---|
| 门禁 | 「最后一次改动前通过」 | `--smoke` / `--skip-builds` 均在本轮最终代码上通过 |
| Web 走查 | mobile 缺帧、无 walkthrough.json | 三视口齐套，walkthrough.json + metrics.json 完整 |
| 交接判据 | 首末帧中心 ΔE（0.43/7.36/6.48） | 该方法不可靠：改用 probe 相机一致性 + fade 单调；ΔE 只作粗检 |
| 交接 zoom | 公式 + 清晰度钳制 | 追加中心 ±5° 残差预算钳制（lat≥50 生效） |
| 路线对比度 | 1.95:1，列为产品问题 | 暗描边方案落地，全部 ≥3:1，CVD 已模拟 |
| lat60 残差 | 4.00px（超阈值） | 2.82–3.00px（钳制后达标）；lat≥65 记录理论值 |
