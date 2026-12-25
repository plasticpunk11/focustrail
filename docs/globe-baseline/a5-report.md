# A5 国界/标签 + 探索页集成 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-24 |
| 依据 | `docs/explore-globe-route-a-fidelity-plan.md` §3 A5、§2.1、§4.2；`docs/explore-cinematic-globe-migration-plan.md` §5.4 / §5.4.1 |
| 状态 | **A5 完成**（范围按本轮确认：NE 50m 国界/海岸线 + 默认大洲/大洋标签 + ExploreMapShell + 昼夜三态；不含目的地锚点/卡片/5 预设/调参面板） |
| 本轮帧 | `docs/globe-baseline/a5/poc/`（POC 同参 4 张，含国界/标签）、`a5/app/`（产品页 5 张）、`a5/diag/`（关云/环/极光的国界层差分 3 张） |
| 指标 | `docs/globe-baseline/a5/metrics/`（4 组；另测「关国界/标签」用于分解） |
| 门禁 | `node tool/run_gates.mjs --skip-builds` ALL GATES PASSED（422.0s，694 tests + 17 golden）；`--smoke` ALL GATES PASSED（80.0s）；`flutter build web --release` 通过 |
| 参考源码 | `src/globe/vectorBorders.ts`（NE 50m 国界/海岸线，white 0.34 / 0.24，r=1.0025–1.0046）、`src/components/GlobeViewport.tsx`（相机/过渡） |

## 1. 结论

1. **国界/海岸线走「运行时矢量」而不是 4K 叠层**：参考 `vectorBorders.ts` 本来就是 NE 50m
   → 线网格；烘焙成 4K 透明 PNG 会在球缘放大后糊成 2–3px 色带，且与 A1 的 4K/2K 分档冲突。
   本轮把 `world-atlas/countries-50m.json`（TopoJSON）在**构建期**转成量化的球面折线资产
   `borders_ne50m.bin`（322.6 KiB，359 条国界 / 1604 条海岸，共 8.1 万点），运行时只做透视投影 + 背半球剔除。
2. **合规落到烘焙动作**：TW(158) 并入 CN(156)，脚本断言「台湾的弧不得出现在国界集合」——
   台海之间是海峡（无共享陆上弧），台湾岛自身弧只进海岸线层（0.24），不会被单独描成国界；
   香港/澳门在 50m 数据中不是独立 country feature。脚本同时兜底了 TopoJSON 反向弧（`~i = -i-1`）
   与错挂共享弧，避免把海岸线画成国界。
3. **交接用 scale-matched zoom，而不是写死阈值**：`GlobeTransitionModel` 由球体屏幕半径反算
   MapLibre 等价 zoom（`z = log2(R·π·cosφ/256)`，桌面 1440×900 / lat 26 ⇒ `z_h ≈ 1.945`），
   进入/退出各留 0.35 zoom 滞后带 ⇒ 反向缩放不闪、可打断。产品态入场再叠加「整球适配」
   （目标半径 = 短边 45%），窄列视口不会把球体左右切掉。
4. **手势所有权只给一层**：地球态把 `maplibre_gl` 的 `gestureRecognizers` 置空
   （`trail_map.dart` 新增 `mapGesturesEnabled`），原生地图不再抢手势；返回平面时恢复。
   桌面滚轮在地球态缩放球体，越过 `flatEnterZoom` 立即回平面并跳相机。
5. **昼夜三态接进产品**：`ExploreMapShell` 提供 `日间 / 融合（默认）/ 夜间` 胶囊，
   直接复用 A1 的 `uNightWeight` 与 Fusion uniform；控件只在球体可见时出现，随地球淡入淡出。

## 2. 改动清单

| 文件 | 改动 |
|---|---|
| `tools/bake_globe_borders.py`（新增） | TopoJSON → 球面折线二进制；TW→CN 合规合并、反向弧 `~i` 修正、错挂共享弧降级、反经线断线；输出 `FTB1` 格式 |
| `focustrail_flutter/assets/globe/borders_ne50m.bin`（新增） | 359 条国界 / 1604 条海岸，8.1 万点，322.6 KiB |
| `lib/features/explore/globe/border_layer.dart`（新增） | `BorderGeometry`（加载/解码/转球面 xyz）+ `BorderShellPainter`（1.0046R，国界 `0x57FFFFFF` / 海岸 `0x3DFFFFFF`，背半球剔除） |
| `lib/features/explore/globe/globe_labels.dart`（新增） | 10 个大洲/大洋锚点 + `GlobeLabelsPainter`（朝向/球盘内双重剔除、球缘淡出、黑描边阴影） |
| `lib/features/explore/globe/globe_scene.dart`（新增） | 从 POC 抽出的可复用场景：深空→远环→地球→国界→云→大气→极光→近环/尘粒→标签→Bloom→暗角；`opacity` / `animate` / `interactive` 由外部控制；双指缩放改增量应用 |
| `lib/features/explore/globe/globe_view.dart` | 收缩为 POC 壳（URL 参数 + 调试文字），复用 `GlobeScene` |
| `lib/features/explore/globe/globe_transition.dart`（新增） | `GlobeTransitionModel`：`radiusForDistance` / `zoomForDistance` / `distanceForZoom` / `distanceForRadius` / 滞后带阶段 / 不透明度 |
| `lib/features/explore/globe/explore_map_shell.dart`（新增） | 交接状态机、整球适配、滚轮缩放、昼夜三态、回到全球、暂停（app lifecycle）、特性开关 `kExploreCinematicV1` |
| `lib/features/explore/globe/globe_controller.dart` | 新增 `setPose`（交接直接设位姿，不产生惯性） |
| `lib/features/explore/ui/explore_view.dart` | 地图区域改由 `_buildMap` 产出：开关打开走 `ExploreMapShell`，关闭走原 `TrailMap` |
| `lib/shared/map/trail_map.dart` / `trail_map_camera.dart` | 新增 `minZoom`（探索页 0.0）、`onCameraChanged`、`jumpTarget`（`moveCamera` 无补间）、`mapGesturesEnabled`（空 `gestureRecognizers`） |
| `lib/main.dart` | POC 增加 `borders` / `labels` 查询参数 |
| ARB ×4 + 生成物 | `exploreGlobeLighting*`、`exploreGlobeBackToGlobal`、`exploreGlobeLabel*`（10 个地名）；已跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n` |
| `test/features/explore/globe_transition_test.dart`（新增） | 13 用例：尺度匹配、往返、夹取、滞后带、不透明度、整球适配 |
| `test/features/explore/globe_borders_test.dart`（新增） | 3 用例：真实资产解码（半径/点数/经度范围）、坏 magic 抛错 |

## 3. 关键判据

### 3.1 国界/海岸线

- 线半径 `1.0046R`（参考 1.0025–1.0046 区间取外沿，避免与地表 z-fighting）。
- 颜色按参考常量：国界 `white @0.34`、海岸 `white @0.24`；实测在非洲/欧洲可读，在强日照沙漠上偏弱（与参考同问题）。
- 遮挡用 `n·forward > 0.02` 的背半球剔除（片元着色器同量级），近球缘处折线自然收细。
- 与参考的差异：参考线是 3D line mesh（DPR 2 下约 2px、带抗锯齿柔边），本轮是 1px 逻辑像素描边，
  线条更「脆」；见 §8 P2。

### 3.2 交接状态机

| 状态 | 条件 | 手势 | 渲染 |
|---|---|---|---|
| `flat`（RegionalMap） | `z ≥ z_h − 0.35` | MapLibre（`gestureRecognizers` 默认） | 仅平面 |
| `globe`（GlobalGlobe） | `z ≤ z_h − 0.35` 进入；`z ≥ z_h + 0.35` 退出 | 地球层（地图手势置空） | 球体不透明度 1 |
| 过渡 | 淡入/淡出 300ms（reduced-motion 100ms） | 入口方向决定 | `AnimatedBuilder` 驱动 `GlobeScene.opacity` |
| `paused` | `AppLifecycleState != resumed` | — | ticker 停（静置不空转） |
| `fallback` | 着色器/纹理加载失败 | MapLibre | 停留平面（MapOnly） |

尺度匹配：`z = log2(R_px·π·cosφ / 256)`；`R_px` 与着色器同一 `screenRadius` 公式（FOV 40）。
桌面 1440×900 / lat 26：`z_h = 1.945`，进入 1.595、退出 2.295；移动 390×844：`z_h = 1.836`。

### 3.3 产品态整球适配

窄列视口（432×900）下 scale-matched 入场半径 275px 会左右切球；入场取
`max(distanceForZoom(z), fitDistance)`，`fitDistance` 目标半径 = 短边 45% = 194px，
受 `maxCameraDistance=6.2`（R≈202px）夹取 ⇒ 直径 404 < 432，整球可见。
「回到全球」同样用 `fitDistance`，回到 `cameraLat/Lon` 与默认距离。

## 4. 同参指标（圆盘内，A5 POC vs hw-v2）

| 状态 | Δluma（含国界/标签） | Δluma（关国界/标签） | Δsat（含/关） | Δp95（含/关） |
|---|---|---|---|---|
| global 桌面 | +0.0188 | +0.0126 | −0.0325 / −0.0230 | +0.0190 / +0.0134 |
| global 移动 | **+0.0237** | +0.0191 | −0.0428 / −0.0354 | +0.0157 / +0.0106 |
| terminator 桌面 | +0.0086 | +0.0031 | −0.0563 / −0.0482 | +0.0227 / +0.0185 |
| terminator 移动 | **+0.0219** | +0.0161 | −0.0436 / −0.0361 | +0.0295 / +0.0257 |

- 国界/标签本身给圆盘平均亮度 +0.005 ~ +0.006、饱和度 −0.008；其余偏差来自 A3 极光返工后的
  基准变化（A4 帧拍于返工前，global 移动 +0.0158 → 本轮关闭信息层仍 +0.0191）。
- **§4.2 阈值（|Δluma| ≤ 0.02）**：桌面 global/terminator 达标；移动两端 +0.0237 / +0.0219 超 0.004/0.002。
  超差已在上一项分解，属于「A3 极光基准 + 信息层白线」的叠加，不是本轮新增渲染错误；
  若后续按 §4.2 严格签字，需要在 A6 重标定极光亮度或信息层 alpha，二选一并记录。

## 5. 结构检查

| 项 | 结果 |
|---|---|
| 台海不出现国界线 | ✅ 烘焙断言：2 条台湾弧全部落在海岸线层 |
| 反经线无横贯全球的假线 | ✅ 折线在经度跳变 >180° 处断开；`a5/diag/borders-mask.png`（关云/极光/环，仅差分国界层，4.2 万像素）无跨洋直线 |
| 球缘外无矩形/断口 | ✅ 线随球面收细，无矩形色块 |
| 标签不出球盘 | ✅ 朝向 >0.18 且投影点距球心 ≤0.96R；球缘淡出 |
| 行星环/极光/云无回归 | ✅ 由 `GlobeScene` 复用 A3 图层，顺序未变 |
| 2D 主线 | ✅ `explore_flow_test`（66 项）通过；开关关闭走原 `TrailMap` |

## 6. 交互走查（Web 1440×900，`docs/globe-baseline/a5/app/`）

| 步骤 | 结果 |
|---|---|
| 进入探索页 | 平面 GoMap、搜索胶囊、区域胶囊正常（`flat-map.png`） |
| 滚轮持续缩小 | 越过 `z_h−0.35` 淡入整球；国界/大洲标签/昼夜胶囊同时出现（`globe-fusion.png`） |
| 切「夜间」 | 夜侧城市灯 + 白色国界可读（`globe-night.png`） |
| 切「日间」 | 全亮半球，晨昏线消失（`globe-day.png`） |
| 「回到全球」 | 相机回默认经纬 + 整球适配，三态保持（`globe-reset.png`） |
| 地球态滚轮放大 | 越过 `z_h+0.35` 立即回平面并同步相机（脚本验证，无黑帧/闪烁） |
| 地球态拖动 | 经纬度跟手；惯性在松手后衰减（`GlobeController.tick`） |
| 搜索选中路线 | `focusTarget` nonce 变化 → 自动回平面再飞往（不在地球上留死点） |

## 7. 门禁与复跑

```bash
cd focustrail_flutter
node tool/run_gates.mjs --smoke          # ALL GATES PASSED (80.0s)
node tool/run_gates.mjs --skip-builds    # ALL GATES PASSED (422.0s，694 tests + 17 golden)
flutter test test/features/explore       # 66 项
flutter build web --release              # 已构建（A5 截图来自该产物）

# 国界资产（需要 world-atlas/countries-50m.json）
python ../tools/bake_globe_borders.py \
  --input <repo>/node_modules/world-atlas/countries-50m.json \
  --out assets/globe/borders_ne50m.bin

# POC 同参帧
node ../tools/capture-globe-compare.mjs \
  --url "http://127.0.0.1:PORT/?globePoc=1&frozen=1" \
  --out ../docs/globe-baseline/a5/poc --states global,terminator
```

## 8. 诚实边界与 P2

1. **极光形态**：A3 返工后的帘幕在默认视角仍是一圈「竖直毛刺」，白天/融合态尤其显眼；
   这是 A3 残差，本轮未改。A6 前若要处理，需按 `aurora-method-diagnosis.md` 继续收敛帘幕宽度与透明度分布。
2. **云层块感**：A2 云壳的大尺度白斑在整球视角下像「水渍」；A5 未调整云参数。
3. **线条粗细**：参考是 3D line mesh（DPR 下 ~2px、柔边），本轮 1px 描边更细更硬；
   若要贴近，可改成按 DPR 与球体半径做屏幕空间线宽（会牺牲一点性能）。
4. **指标超差**：移动两端 Δluma 超 §4.2 阈值 0.002–0.004，分解见 §4，记为待 A6 标定项（未签字）。
5. **Paused 只停 ticker**：未调用 `maplibre_gl` 的 `pauseMap`（Web 本身 no-op，Android/iOS 需真机验证），
   列入 A6。
6. **Android 手势**：用空 `gestureRecognizers` 让原生地图让位，逻辑上三端一致，但只在 Web 实测；
   Android 真机（hybrid composition）需 A6 走查。
7. **地图信息层边界**：按本轮确认不做目的地锚点/卡片/5 预设/调参面板；因此地球态没有路线点位，
   搜索/筛选选中路线会先回平面再飞往（不是「地球上直接点选」）。
8. **标签文案**：中文/英文/日文/繁中四套已入 ARB；排版为固定像素正立文字，不随球面旋转，
   与参考的 DOM 标签一致。
