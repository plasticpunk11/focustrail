# B3 报告：行星带 / 尘粒 / 星场 / 流星 / 国界

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §3 B3。
> 日期：2026-12-29/30。状态：**B3 完成**（尘粒改为实例化四边形 + 顶点广告牌后出像素；环补 `render_order: 4`；流星补 QA 位姿与帧；国界亮度仍差约 11%，留 B4/B6）。
> 环境：Windows 11 x64，Chrome headless（ANGLE / AMD Radeon Vega 8，D3D11），Flutter 3.47.9，`flutter_scene 0.25.1`，CanvasKit，2K 纹理档。
> Android/iOS 无真机，**未验证**。

## 0. 本批做法调整：源码级对拍优先

上一批（B2）逐帧「改 → release 构建 → 冷启动 → 像素差」的循环成本过高：单次 Web release 构建 157–248s，全新 Chrome 进程首帧 105s，一次全量截图 + 分析约 4–6 分钟。B3 改为：

1. **先做源码对拍**：逐层把参考 `src/globe/shaders.ts` / `vectorBorders.ts` / `GlobeViewport.tsx` 与我们的 `.fmat` + `globe_scene_engine.dart` 按「图元类型 / 实例属性 / 尺寸公式 / 混合与深度 / render order / 参数值」逐项对照，先消除结构性差异；
2. **像素只做确认**：每轮改动只在需要验证时构建一次，配合 POC 的 `window.__globePoc.apply()` 在**同一个 Chrome 会话**里切换预设/图层，不重载页面；
3. **逐层开关**用 `--diag-layers` 生成「关该层」帧，用像素差证明该层确实产生了像素（比肉眼看图可靠）。

这条路径在 B3 上直接定位了两个肉眼看不出的问题（星场/尘粒的亚像素丢弃、尘粒实例数据全零），见 §4。

## 1. 本批落地内容

| 层 | 文件 | 内容 |
|---|---|---|
| 行星带 | `assets/globe/materials/ring.fmat`、`globe_scene_engine.dart` | `RingGeometry(1.24, 1.62, 240, 2)` 等价网格；三段高斯 ribbon + Cassini 缝 + 尘埃/颗粒调制 + 本影/半影 + 琥珀折射唇；`orbitGroup` XYZ(0.26, 0.14, -0.34) 与参考一致 |
| 引导线 | `guide.fmat` × 3 实例 | 1.23 / 1.66 / 1.80 三条 hairline，宽度 0.0030 / 0.0026 / 0.0022，opacity 0.08 / 0.0624 / 0.0336，虚线相位 0 / 40 / 0 |
| 星场 | `stars.fmat`、`starfield.json` | 4200 星（44% 银道聚集、65 颗 hero）+ Airy core/halo/四芒；`uGlobalOpacity` 0.48（昼）/0.96（夜）、`uSpikeBoost` 0.92 与参考 mood 一致 |
| 流星 | `meteor.fmat`、`globe_scene_engine.dart` | 4 条 `PlaneGeometry(2.8, 0.032)` 等价四边形，周期 11.5/15/18.5/21s、时长 1.15s、尾部 `pow(uv.x, 3.4)` |
| 国界/海岸 | `border.fmat`、`assets/globe/borders_ne50m.bin` | NE 50m 线段带（台湾仅海岸线），borders 0.30 / coasts 0.14，宽度 0.0022 / 0.0018 |
| POC 对拍 | `lib/dev/globe_scene_poc_main.dart`、`globe_poc_bridge*.dart`、`tools/capture-globe-batch.mjs` | dev-only `window.__globePoc.apply()` 状态切换、首帧信号、单会话批量截图（预设 + 逐层 A/B + 流星时间点） |
| 测试 | `test/features/explore/globe_b3_layers_test.dart` | 6 项：星场 4200/65 hero、单位化、色温/相位有界；四个材质契约；`setSun` |

## 2. 源码对拍结果（逐层）

| 项 | 参考（Three.js） | 本实现（scene3d） | 判定 |
|---|---|---|---|
| 星场图元 | `THREE.Points` + `gl_PointSize = aSize * min(dpr,2)`，`gl_PointCoord` 圆形遮罩 | 实例化朝相机四边形，`pixel_scale` 把 px 换算成世界尺寸 | **图元不同**，尺寸语义等价；亚像素差异见 §4.1 |
| 星场尺寸分布 | hero 8.5–16；银道 0.7–3.0；普通 0.8–3.9 | `starfield.json` 同种子重烘（0.7–15.9，hero 最后 65 颗） | 一致 |
| 星场颜色/闪烁 | 5 色温表 + `vAlpha = mix(0.36,0.85,spike) + …sin(time*speed+phase)` | 同公式，色温来自 `bake_globe_starfield.py` 同种子 | 一致 |
| 尘粒图元 | `THREE.Points`，`gl_PointSize = aSize * dpr * 4.6 / depth` | 实例化四边形 + `dust.fmat` 顶点广告牌（`instance_center/size`），像素尺寸按 `max(aSize*4.6/depth,1)` | 已出图（1113 px 差异，见 §3.1） |
| 尘粒分布 | 720 颗，半径 1.24–1.66，Cassini 空隙重采样，height ±(0.012+0.022t)·0.6，size 0.72+rand^4.2·1.85 | 同种子同公式（`_DustSeed`） | 参数一致 |
| 尘粒着色 | 开普勒 `omega=0.032/r^1.5`、本影/半影、闪烁、`alpha 0.26` | 同公式（闪烁相位走顶点色） | 一致 |
| 行星环 | `RingGeometry(1.24,1.62,240,2)`，三段高斯 + 细grain + glint + 本影，`opacity 0.22`，`renderOrder 4` | 同网格/同 shader 公式，`render_order: 4` | 亮度与顺序均对齐 |
| 引导线 | 3 条 hairline，`renderOrder 4` | 同参数，`render_order 4` | 一致 |
| 流星 | `createMeteorSystem(4)`，位置半径 ~30，`renderOrder` 默认 | 同预设/同 shader/同 `quaternion.setFromUnitVectors` | 实现一致；QA 位姿可见（§3.4） |
| 国界 | `THREE.LineSegments`，1px 硬件线，#fff 0.32 / #dff2ff 0.14 | `LineSegmentsGeometry` 带宽四边形，#fff 0.30 / #dff2ff 0.14，宽 0.0022/0.0018 | 已按参考口径收敛 |
| 渲染顺序 | 星云 → 远半环 → 地球 → 外晕 → 极光 → 近半环 → 尘粒/轨道 → 暗角 | 外大气 0 / 云 2 / 国界 3 / 内大气 3 / 极光 4 / 环+引导+尘粒 4 | 一致 |

## 3. 像素确认（实测）

对拍帧：`docs/globe-baseline/b3/cur/`（6 组预设 × 桌面 1440×900 / 移动 390×844，共 12 张）+ 逐层 A/B 帧（`default`、`auroraCloseup` 各 4 层）。

### 3.1 各层是否真的画出像素（逐层 A/B，桌面 `auroraCloseup`）

| 关掉的层 | 与基准帧差异像素数 | 结论 |
|---|---:|---|
| 行星环 rings | 96 910 | 正常 |
| 国界/海岸 borders | 62 927 | 正常 |
| 星场 stars | 302（近景天空占比小） | 正常（默认视角 1 608） |
| 尘粒 dust（`dustQa` 默认视角，仅地球+尘粒） | **1 113**（bbox 184,221–1317,831） | 已出图（原 0） |

> 收口复测：`dustQa` 下 `dust=1/0` 差异 1113 px、最大差分 168；`meteorQa` 下 `meteors=1/0` 差异 115 px（见 §3.4）。

### 3.2 行星环亮度与参考一致

在「本实现环带覆盖」的像素集合上取平均亮度（`auroraCloseup` 桌面）：

| 项 | 本实现 | 参考 |
|---|---:|---:|
| 环带像素平均亮度 | 26.1 | 27.7 |
| 明显亮于背景的环带像素 | 6 239 | 6 993 |

同一网格、同一 shader 公式、同一 opacity，偏差 <7%，**环已对齐**。

### 3.3 国界线亮度已收敛

| 版本 | 线像素平均亮度 | 相对无国界帧的对比度 |
|---|---:|---:|
| 调整前（0.34 / 0.24，宽 0.0030 / 0.0026） | 118.9 | 67.4 |
| 调整后（0.30 / 0.14，宽 0.0022 / 0.0018） | 96.9 | 47.6 |
| 参考（同位置像素） | 87.5 | — |

仍比参考亮约 11%（带宽四边形与 1px 硬件线的覆盖差异），观感同向。

### 3.4 流星：实现正确，但在 6 组预设视锥内不可见

按参考世界坐标 + 默认相机（fov 40°、dist 3.68/3.05/2.38）逐时间步计算，4 条流星在整个周期内与视轴夹角全部 >32°，即 **6 组预设中任何时刻都不在画面内**；参考项目在同参数下同样不可见（同一套坐标与相机）。因此「流星不可见」不是本实现缺陷，QA 需要专用相机位姿另外出帧。

QA 位姿（`meteorQa`，`tools/globe-presets.mjs`）：相机放在流星 #0 对侧、距轴 17°、`dist=6.2`（产品上限），`lat=-7.7506, lon=278.1629`，`time=10.518`（u≈0.45，`env²≈0.99`）。实测 `meteors=1` 与 `meteors=0` 差异 **115 px**、最大差分 215、bbox 447,274–504,302，整帧可见一条斜向细拖尾（宽约 1 px，与参考四边形 0.032 宽一致）。

### 3.5 全圆盘原始指标（未做 ROI 掩码，仅供参考）

原始 JSON：`docs/globe-baseline/b3/metrics/`。参考帧含 HUD/Pin/标签/国界/道路与实时动画相位，指标只用于同批对比。

| 预设 | 视口 | 参考均值亮度 | 本实现均值亮度 | 参考饱和度 | 本实现饱和度 | 亮度相关 | 平均 RGB 差 |
|---|---|---:|---:|---:|---:|---:|---:|
| default | desktop | 0.607 | 0.633 | 0.474 | 0.406 | 0.840 | 0.063 |
| default | mobile | 0.594 | 0.621 | 0.532 | 0.460 | 0.818 | 0.065 |
| sunrise | desktop | 0.474 | 0.524 | 0.524 | 0.426 | 0.673 | 0.107 |
| sunrise | mobile | 0.463 | 0.576 | 0.477 | 0.352 | 0.519 | 0.164 |
| sunset | desktop | 0.498 | 0.531 | 0.486 | 0.413 | 0.868 | 0.071 |
| sunset | mobile | 0.521 | 0.572 | 0.449 | 0.342 | 0.644 | 0.099 |
| noon | desktop | 0.627 | 0.661 | 0.511 | 0.421 | 0.809 | 0.069 |
| noon | mobile | 0.568 | 0.647 | 0.483 | 0.448 | 0.746 | 0.111 |
| polarNight | desktop | 0.231 | 0.199 | 0.623 | 0.660 | 0.687 | 0.080 |
| polarNight | mobile | 0.225 | 0.163 | 0.580 | 0.652 | 0.457 | 0.104 |
| auroraCloseup | desktop | 0.248 | 0.215 | 0.607 | 0.636 | 0.747 | 0.068 |
| auroraCloseup | mobile | 0.212 | 0.162 | 0.611 | 0.657 | 0.559 | 0.083 |

与 B2 相比整体持平（default desktop 0.828 → 0.840，auroraCloseup 0.738 → 0.747）；饱和度普遍低 0.05–0.12、晨昏（sunrise）最好但仍是弱项，属 B2 地球调色/B4 后处理范围。

## 4. 本批修复的实质问题

### 4.1 星场：亚像素四边形被圆形遮罩整颗丢弃

参考用 `gl_PointSize`，GL 会把点尺寸钳到最小 1px 并且**整像素覆盖**；我们用实例化四边形模拟，`aSize≈1` 时四边形不足 1px，片元中心落到 `d>0.5` 的遮罩外被 `discard`，4200 颗星只剩 446 个像素（只有 hero 星）。

修复：四边形尺寸加 `max(size, 2.0)` 下限；非 hero 星改用 `smoothstep(0.52, 0.14, d)` 的实心软边圆盘（等价 1px 亮点观感）。实测星场像素 446 → 1 608（默认视角）。

### 4.2 尘粒：实例数据全零 → 全部缩到球心被地球遮挡

`InstancedMesh` + `setInstanceAttributes`（6 个 float）填了 720 条实例，`instanceCount=720` 正常，但「关尘粒」帧与基准帧**逐字节相同**。把点放大到 30px、alpha 强行置 1 仍是 0 像素，说明不是尺寸/透明度问题，而是实例数据没有生效（中心全为 0 → 全部落在球心，被不透明地球完全遮挡）。改挂场景根节点同样为 0，排除父节点变换。

随后改用 scene3d 的原生点语义图元 `BillboardGeometry`（参考里就是 `THREE.Points`），仍然 0 像素，见 §5。

### 4.3 对拍工具：移动视口切换会重载页面

`page.setViewport({isMobile:true})` 会触发 Chrome 重载，`window.__globePoc` 重建，批量脚本直接报 `Cannot read properties of undefined`。修复：视口循环移到外层（6 状态共用一次加载）、切换后等待 POC 重新就绪；预设状态下 12 帧从 12 次加载降为 2 次。

### 4.4 两个运行时参数契约错误

- `Unknown material parameter "terminator_enabled"`：`dust.fmat` 重写后移除了该参数，但引擎仍把 `dustMat` 放进 `_lightingMaterials` 批量设置；
- `Unknown material parameter "pixel_scale"`：`setViewport` 仍对 dust 材质设 `pixel_scale`。

两次都导致整场景加载失败（首帧永不到来）。已修，并把“材质参数名必须与 `.fmat` 声明一致”记为后续改材质的检查项。

## 5. B3 收口结果

| 项 | 结果 |
|---|---|
| 尘粒不出图 | **已修**：改用星场同款 `InstancedMesh` + `dust.fmat` 的 `instance_attributes`（`center`/`size`）+ 顶点阶段相机广告牌；`pixel_scale` 由 `setViewport` 同步给 dust。`dustQa` 开关差异 1113 px，720 实例正常绘制 |
| 流星无 QA 帧 | **已补**：新增 `meteorQa` 预设（见 §3.4）；开关差异 115 px，形态为细长拖尾。6 组产品预设中仍不可见（与参考一致） |
| 行星环 `render_order` | **已补**：`ring.fmat` 声明 `render_order: 4`；L0 契约测试断言环=4、国界=3 |
| 冷启动首帧 | V0 已定位：资源/场景构建 <1 s，全场景首帧 91.6–104.2 s 在管线编译；`dustQa`/`meteorQa` 只开少量层，持久 profile 下首帧约 1.3–1.6 s。B6 再攻编译 |
| 国界仍亮 11% | **未改**：带宽四边形 vs 1px 硬件线，留 B4/B6 视觉微调或改 1px 等效 |

## 6. 性能与耗时（本批）

| 项 | 数值 |
|---|---|
| Web release 构建 | 157–248s（4 次） |
| 收口构建（含尘粒新路径） | 182.7s |
| 预热页首帧（新 Chrome 进程） | 105 244 / 111 503 / 115 348 ms |
| 同进程第二页加载 → 首帧 | 3 419 ms → 1 629–2 294 ms |
| 32 帧批量截图（2 视口 × 6 预设 + 16 张逐层帧） | 32.8s |
| `dustQa` 首帧（全新临时 profile / 持久 profile） | 12 577 ms / 1 592 ms；3 帧截图约 3.0s |
| `meteorQa` 首帧/1 帧截图（持久 profile） | 1 272–1 579 ms / 0.6s |
| 帧时间 | 本批未重测（B2 桌面 rAF avg 17.36ms / 移动视口 p95 16.76ms）；B3 新增环/星/国界线均为单 draw call，待 B4 一并复测 |

## 7. 复现命令

```bash
# 构建 POC（在 focustrail_flutter/ 下）
tool\use-flutter.cmd build web --release --no-tree-shake-icons -t lib/dev/globe_scene_poc_main.dart

# 静态服务（仓库根）
node tools/serve-static.mjs --root focustrail_flutter/build/web --port 8899

# 12 帧 + 两组逐层 A/B（单会话，不重载页面）
node tools/capture-globe-batch.mjs --url http://127.0.0.1:8899/ \
  --out docs/globe-baseline/b3/cur \
  --states default,sunrise,sunset,noon,polarNight,auroraCloseup \
  --viewports desktop_1440x900,mobile_390x844 \
  --diag-state default,auroraCloseup --diag-layers borders,stars,rings,dust \
  --meteor-time 10.5 --profile D:/Temp/globe-chrome-profile \
  --timings-out docs/globe-baseline/b3/timings.json

# 全圆盘原始指标（12 组）
node tools/globe_compare_metrics.mjs --ref docs/globe-baseline/b0/ref/default_desktop_1440x900.png \
  --cur docs/globe-baseline/b3/cur/default_desktop_1440x900.png \
  --viewport desktop --state default --dist 3.68 \
  --json-out docs/globe-baseline/b3/metrics/default_desktop.json

# B3 收口：尘粒 A/B（只开地球+尘粒）
node tools/capture-globe-batch.mjs --url http://127.0.0.1:8899/ \
  --out docs/globe-baseline/b3/cur --states dustQa \
  --viewports desktop_1440x900 --diag-state dustQa --diag-layers dust \
  --no-warmup --profile D:/Temp/globe-chrome-profile

# B3 收口：流星 QA（只开地球+流星）
node tools/capture-globe-batch.mjs --url http://127.0.0.1:8899/ \
  --out docs/globe-baseline/b3/cur --states meteorQa \
  --viewports desktop_1440x900 --diag-state meteorQa --diag-layers meteors \
  --meteor-time 10.518 --no-warmup --profile D:/Temp/globe-chrome-profile
```

## 8. 验证

- `flutter analyze lib/features/explore/globe test/features/explore/globe_parity_contract_test.dart`：0 issue。
- `flutter test test/features/explore/globe_parity_contract_test.dart test/features/explore/globe_b3_layers_test.dart test/features/explore/globe_camera_test.dart test/features/explore/globe_borders_test.dart`：19/19 通过。
- `node --check tools/capture-globe-batch.mjs`：通过。
- 12 帧全部非空（295 KB–1.05 MB），`[globe-timing] ready:true` 正常，无黑屏（预热后）。
- 收口帧：`dustQa` 开关差异 1113 px；`meteorQa` 开关差异 115 px；环 `render_order=4` 契约通过。
- 全量 `--skip-builds`/golden 交给 GitHub Actions（本机低内存）。
- Android/iOS 未验证。
