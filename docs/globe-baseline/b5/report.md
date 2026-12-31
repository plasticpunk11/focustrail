# B5 集成（交接 / 手势 / Pin / 生命周期）报告

> 批次：B5（计划 `docs/explore-globe-visual-parity-and-performance-plan.md` §3）
> 日期：2026-12-30；引擎：`flutter_scene 0.25.1`（路线 C，`EXPLORE_GLOBE_ENGINE=scene`）
> 环境：Windows 11 / Flutter 3.47.9 / Chrome（软件 WebGL2，swiftshader）；Android/iOS **未验证**

## 1. 结论

- **手势接通**：`flutter_scene` 路径此前只有壳层 `Listener`（pointer down/up + 滚轮），
  没有拖动与双指缩放；本批抽出 `GlobeGestureTracker`（`lib/features/explore/globe/globe_gesture.dart`），
  两种引擎共用同一套换算，Chrome 走查实测拖动把相机纬度从 12.1° 拉到 52.9°。
- **标签补齐**：`flutter_scene` 路径没有大洲/大洋文字；新增 `GlobeLabelLayer` 并接到
  `GlobeSceneEngineView`，层级固定为「场景 → 标签 → Pin 卡」，Chrome 截图可见
  「欧洲 / 亚洲 / 印度洋 / 大西洋」等。
- **首帧前不挂浮空覆盖层**：走查发现首屏在管线出图前是「纯黑 + Pin 卡/标签浮空」。
  新增 `GlobeSkeleton`（径向微光）并在 `onFirstFrame` 之前盖住场景，Pin/复位按钮
  门控到 `globePresented`；复测首屏为深色骨架、无 Pin/标签，首帧后正常出球。
- **生命周期门控函数化**：`globeShouldTick(active, paused, ready, opacity)` 成为唯一
  ticker 开关（后台/不可见/未就绪/整层淡出 → 0 fps）；交接淡出期间继续渲染，
  不再「定格最后一帧再消失」。后台 0 fps 由单测覆盖；浏览器内整体帧数读数
  未取到可信对照（headless 会话 rAF 节流 + 无交互时自动旋转未启，见 §5-6）。
- **3D↔2D 交接**：Chrome 走查 3D→2D 在 zoom 2.54（`handoffZoom`）完成，`03_flat`
  `fade=0`；反向缩回进入 `globe`（zoom 1.51）。过渡 screencast 三帧中心区平均亮度
  154.95 → 155.10 → 155.23，单调、无黑帧。
- **Pin 命中**：高纬拖动过程中点中 Pin 打开路线卡（`07_globe_lat60.png`），
  说明覆盖层命中/层级正确。

## 2. 改动

| 文件 | 改动 |
|---|---|
| `lib/features/explore/globe/globe_gesture.dart`（新增） | `GlobeGestureTracker`：单指按球面半径换算、双指按上次/本次累计比做增量缩放、手指数变化重锚、抬手交惯性；`globeDragDelta` 供测试 |
| `lib/features/explore/globe/globe_scene.dart` | 手势改走 tracker（行为不变）；标签改用 `GlobeLabelLayer`；骨架改用公共 `GlobeSkeleton` |
| `lib/features/explore/globe/globe_scene_engine_view.dart` | 新增 `interactive`（拖动/双指）、`showLabels`/`labels`、`EXPLORE_GLOBE_PRESENTATION` 呈现开关、首帧前骨架覆盖 + `onFirstFrame` 上抛、`GlobeGestureTracker` 接入 |
| `lib/features/explore/globe/globe_labels.dart` | 新增 `GlobeLabelLayer`（随控制器重投影，空文案/零透明度不占位） |
| `lib/features/explore/globe/globe_skeleton.dart`（新增） | `GlobeSkeleton` / `GlobeSkeletonPainter`（原 `GlobeScene` 私有骨架公开化） |
| `lib/features/explore/globe/globe_transition.dart` | 新增 `globeShouldTick`（生命周期唯一门控） |
| `lib/features/explore/globe/explore_map_shell.dart` | scene 路径传 `interactive`/`labels`、`onFirstFrame`；`_globePresented` 门控 Pin/复位按钮与探针字段；`animate` 改用 `globeShouldTick` |
| `test/features/explore/globe_b5_integration_test.dart`（新增） | 16 个用例：手势换算/增量缩放/手指数切换/惯性、ticker 门控、呈现开关、标签层、骨架 |

## 3. 浏览器走查（Chrome 1440×900，`A7_PROBE=true`）

命令（构建后静态服务 + 现有 A7 走查脚本）：

```bash
cd focustrail_flutter
tool\use-flutter.cmd build web --release --no-tree-shake-icons \
  --dart-define=EXPLORE_GLOBE_ENGINE=scene --dart-define=A7_PROBE=true
# 服务 build/web 后
node tools/a7-web-walkthrough.mjs http://127.0.0.1:<port>/ docs/globe-baseline/b5/web --only=desktop1440x900
```

| 探针 | 值 |
|---|---|
| `loadedMs`（资源就绪） | 24.6 s（软件 WebGL，非目标口径） |
| 3D→2D 交接 | step 4，zoom 2.5376，`stage=flat`，`fade` 1→0 |
| 2D→3D | `enterGlobe`，zoom 1.5126 |
| 拖动 | lat 26 → 12.08（回球后）→ 52.90（拖拽循环） |
| `globePresented` | 首图 false（骨架），首帧后 true |
| `handoffs` | 1（第二段高纬交接未在 web 触发，见 §5） |
| console 错误 | 仅 MapLibre 样式 `text-field` 报错（B4 已知，与 B5 无关） |

证据帧：`docs/globe-baseline/b5/web/desktop1440x900/`（`01_globe_initial`、`02_zoom_in_0*`、
`03_flat`、`04_back_globe`、`05_day`、`06_night`、`07_globe_lat60`、`08_flat_lat60`、
`transition/`）。

## 4. 验证

- `flutter analyze lib/features/explore/globe test/features/explore/globe_b5_integration_test.dart`：0 issue。
- `flutter test test/features/explore`：130 用例通过；B5 新文件 16 用例通过。
- `node tool/run_gates.mjs --changed`：lint / analyze / i18n / 295 用例全通过（见 §6）；
  未跑 `--skip-builds` 全量（本机 6.9 GB 内存，按项目降级路径交 CI）。
- Golden 未改（平面态 golden 与本次改动无交集，`--changed` 选中项覆盖）。

## 5. 未完成 / 已知限制

1. **Web 平台视图吞滚轮（既有，非本批）**：`maplibre_gl_web` 的 `buildView` 忽略
   `gestureRecognizers`，2D 地图挂载后滚轮事件被 MapLibre 消费（A7 报告 §风险已记录）。
   本批走查里表现为「回到地球后滚轮无法再把地球放大到交接点」，因此第二段高纬交接
   未在 web 完成；移动端平台视图走纹理层、触摸进 Flutter 手势竞技场，理论上不受影响
   （**真机未验证**）。要修需在插件层或改用自绘 2D，不属 B5 范围。
2. **交接透明度仍是单个 Flutter `Opacity` 层，未改成材质/场景参数**：`flutter_scene`
   的渲染目标是**不透明**的，场景内 alpha 只能让地球融入深空、无法透出下方 2D 地图，
   所以 3D→2D 必须有一次全屏合成。现状是：**稳态 opacity=1 时不包 `Opacity`（无
   saveLayer）**，只在 300 ms 交接窗口内存在唯一一层，且标签层不再各自叠加透明度。
   若 B6 判定这层成本显著，可在 `scene3d` 侧加全屏 alpha 输出再评估。
3. **`ScenePresentation.domCanvas` 只接了开关，未做走查对比**：`EXPLORE_GLOBE_PRESENTATION=dom`
   已能切换；按计划 §3 B6，CanvasKit/Skwasm 与 `domCanvas` 的对比放在性能批次统一测。
4. **移动端未验证**：无 Android/iOS 真机，手势/生命周期（后台 0 fps）结论仅来自
   Chrome 与本机单测。
5. **首帧前仍有约 1 个采样点的骨架态**（软件 GL 下 24.6 s）；真实硬件上仍是
   B6 的「首帧管线编译」问题，B5 只保证「不出黑屏、不浮空」。
6. **「后台 0 fps」未在浏览器取得可信读数**：headless Chrome 会话里 `window.__a7.frames`
   在无交互时停在同一值（前台 2 s 与“切后台”2.5 s 都是 0 增量），无法区分
   「已停帧」与「rAF 被节流/自动旋转未启」。该验收目前由 `globeShouldTick`
   单测（后台/不可见/未就绪/淡出四分支）覆盖；真机/前台 Chrome 复核留 B7。

## 6. 门禁

| 步骤 | 结果 |
|---|---|
| `flutter analyze`（globe + B5 测试） | 0 issue |
| `flutter test test/features/explore` | 130 passed |
| `node tool/run_gates.mjs --changed` | lint 57.1 s / analyze 104.5 s / i18n-freshness 10.7 s / tests 470.2 s；**295 用例通过，exit 0** |

耗时（本机）：release web 构建 293.6 s ×2（含一次复测），A7 走查单视口约 6 min。
