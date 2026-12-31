# V0 报告：验证契约与测量工具

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §3 V0。
> 日期：2026-12-30。状态：**完成**（L2 结论为“测试内不可用”，走浏览器单层替代）。
> 环境：Windows 11 x64，Chrome headless（ANGLE / AMD Radeon Vega 8，D3D11），Flutter 3.47.9，`flutter_scene 0.25.1`，CanvasKit，2K 纹理档，1440×900。

## 0. 结论

- **L0 材质契约**：`.fmat` 解析 + 角色参数校验 + 引擎运行时缺参防护落地；B3 的“材质参数名不匹配导致整场景加载失败”现在会先被测试拦住，运行时也只告警不拖垮场景。
- **L1 数值黄金**：地球盘半径、星点像素尺寸不变式、暗角公式固化为常量测试；不依赖 GPU，9 个测试约 1 秒。
- **L2 探针**：`flutter test` 没有 Impeller，`FlutterScene.ensureInitialized()` 后仍报 `Flutter GPU requires the Impeller rendering backend`，**纯 Dart 测试内离屏渲染不可用**；光栅检查继续走浏览器单层小视口。
- **冷启动分段**：引擎资源/场景构建 <1 秒，**首帧却要 91.6–104.2 秒**；profile 复用无效；只开地球时首帧降到 12.4 秒——瓶颈是**首帧管线/着色器编译，且随材质数量线性增长**，不是资源加载。
- **ROI 指标**：`globe_compare_metrics.mjs` 支持 `--roi x,y,w,h`，可只统计某一层所在区域。

## 1. L0 静态契约

### 1.1 落地

| 文件 | 作用 |
|---|---|
| `focustrail_flutter/lib/features/explore/globe/globe_material_contract.dart` | 解析 `.fmat` 的 `parameters`/`instance_attributes`/`name`/`render_order`；括号匹配跳过 `default: [..]` 数组与注释 |
| `focustrail_flutter/test/features/explore/globe_parity_contract_test.dart` | 5 个测试：解析完整性、角色参数、源码参数名、render_order |
| `globe_scene_engine.dart` | `_setFloatIfDeclared`/`_setVec3IfDeclared`：按 `hasParameter` 设置，缺失只 `developer.log` 一次并跳过 |

角色契约（与 `_timeMaterials`/`_sunMaterials`/`_lightingMaterials` 对应）：

| 角色 | 材质 | 必需参数 |
|---|---|---|
| time | earth/cloud/ring/guide/dust/stars/aurora | `time` |
| sun | earth/cloud/atmosphere/atmosphere_inner/ring/space/guide/dust/aurora | `sun_dir` |
| lighting | earth/cloud/atmosphere/atmosphere_inner/ring/guide/aurora | `terminator_enabled`、`night_weight` |

### 1.2 能抓到的 B3 问题

- `terminator_enabled` 从 dust 移除但仍在 `_lightingMaterials`：角色测试会报 `lighting/dust missing terminator_enabled`；运行时也只跳过该参数，不再整场景加载失败。
- 引擎里写了 `.fmat` 不存在的参数名：源码扫描测试会列出“未在任何 `.fmat` 声明”的名字。
- `.fmat` 参数表被改坏/漏写：解析测试与角色测试同时失败。

## 2. L1 数值黄金

`globe_parity_vectors_test.dart`：

| 断言 | 期望 |
|---|---|
| 地球盘屏幕半径（1440×900/844，dist 3.68/3.05/2.38） | 349.105 / 429.084 / 572.465；327.383 / 402.385 / 536.845 px（与 `globe_compare_metrics.mjs` 公式独立复算） |
| 星点世界尺寸 → 投影像素 | 对 depth 1/3.68/30、height 900/844 恒等于 `quadPx`（B3 亚像素修复的前提） |
| 暗角公式 | 中心 1.0；角落 0.965618；与 B4 实测 0.9579 差 <0.01 |

## 3. L2 能力探针

`test/features/explore/globe_l2_probe_test.dart`（tag `manual`）：

```
FlutterScene.ensureInitialized();
await Scene.initializeStaticResources();
→ ready=false
→ error=Exception: Flutter GPU requires the Impeller rendering backend,
   but Impeller is not enabled.
```

结论：**不能在 `flutter test` 内离屏渲染/读回像素**。替代路径：

1. 浏览器单层小视口（512×512、只开目标层、同会话多状态）；
2. 可选后续探针：运行页内 `RenderTexture` + `Texture.asHostImage()` 读回（`scene3d` 提供 `RenderTexture` 与 `Texture.asHostImage`，但需 `RenderView(target:)` 接线，V0 未实现）。

## 4. 冷启动分段

### 4.1 全场景（`coldstart.json`）

| 阶段 | 相对引擎 load 起点 | 相对页面起点 | 说明 |
|---|---:|---:|---|
| nav-to-main | — | 2 295 ms | navigationStart → Dart `main` |
| static-resources | 155 ms | 230 ms | `Scene.initializeStaticResources()` |
| materials | 590 ms | 666 ms | 17 个 `.fmat` 并行加载 |
| assets | 591 ms | 667 ms | 纹理/星场/国界二进制并行加载 |
| vignette | 936 ms | 1 012 ms | 自定义 `PostEffect` shaderbundle |
| scene-build | 939 ms | 1 014 ms | 场景图与节点构建完成 |
| **first-frame** | — | **104 192 ms** | 首个 `onTick`（实际呈现） |

`scene-build → first-frame` 间隔 **103.2 秒**，占冷启动 99%。

### 4.2 对照实验

| 实验 | first-frame | 结论 |
|---|---:|---|
| 全新临时 profile（全场景） | 104.2 s | 基线 |
| 持久 profile 第 1 次 | 91.6 s | — |
| 持久 profile 第 2 次 | 95.7 s | **profile/着色器缓存无效** |
| 只开地球（其余图层关） | **12.4 s** | 首帧成本随材质/管线数量增长，约 80 s 来自其余 8 类材质 |

### 4.3 解释与下一步

- 资源与 Dart 侧都不是问题；`SceneView` 的 `warmUp` 没有把这段编译成本移出首帧路径。
- B6 应先查：首帧编译的管线数量、Chrome headed vs headless、`Scene.preload`/预热顺序、材质变体与 shader 复杂度；不要先动 KTX2/资源格式。
- 对 B3/B4 的直接收益：像素探针只开目标层，冷启动从约 100 s 降到约 12 s（地球）或更低（单层）。

## 5. ROI 指标

用法：

```bash
node tools/globe_compare_metrics.mjs \
  --ref docs/globe-baseline/b0/ref/default_desktop_1440x900.png \
  --cur docs/globe-baseline/b3/cur/default_desktop_1440x900.png \
  --viewport desktop --state default --dist 3.68 \
  --roi 620,350,200,200
```

样例外（default 桌面，200×200 中心区域）：`disc_pixels=40000`、`radius=349.105`、`luma_corr=0.861`。不传 `--roi` 时保持旧整盘口径；`state` 不在预设表时回退 `DEFAULT_DIST=3.68`。

## 6. 验证

- `flutter analyze lib/features/explore/globe lib/dev/globe_scene_poc_main.dart test/features/explore/globe_parity_contract_test.dart test/features/explore/globe_parity_vectors_test.dart test/features/explore/globe_l2_probe_test.dart`：0 issue。
- `flutter test` 三个文件：9/9 通过，约 1 s。
- `node --check tools/measure-globe-coldstart.mjs`、`node --check tools/globe_compare_metrics.mjs`：通过。
- POC Web release 构建：203.6 s。
- 冷启动实测：`docs/globe-baseline/v0/coldstart*.json`。

## 7. 未完成 / 风险

- L2 仅做了能力探针，尚未把浏览器单层小视口固化成脚本（B4 收口时用 `--states` + 图层开关即可）。
- 冷启动仅本机 headless / Vega 8 一轮数据；真机与 headed Chrome 未测。
- 运行时缺参防护只记日志，没有 UI 提示；若参数长期缺失，需要看日志。
- L0 角色表是手工镜像引擎列表，改列表时要同步测试（测试注释已标注）。
