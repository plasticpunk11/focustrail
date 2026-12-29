# B4 报告：后处理（Bloom / ACES / 暗角）

> 计划：`docs/explore-globe-visual-parity-and-performance-plan.md` §3 B4。
> 日期：2026-12-30。状态：**暗角已按参考口径复刻并验证；ACES/曝光参数核对一致；Bloom 只有参数对齐，算法差异（光晕宽度）未收口**。
> 环境：Windows 11 x64，Chrome headless（ANGLE / Vega 8），Flutter 3.47.9，`flutter_scene 0.25.1`，CanvasKit，2K 档。

## 1. 源码对拍结论

| 项 | 参考（Three.js `EffectComposer`） | 本实现（scene3d `PostProcessSettings`） | 结论 |
|---|---|---|---|
| 色调映射 | `ACESFilmicToneMapping` + `toneMappingExposure = 1.06`（`OutputPass`） | `ToneMappingMode.aces`，`exposure: 1.06` | 一致（B1 已对齐） |
| 暗角位置 | Bloom 之后、`OutputPass` 之前，即**线性 HDR、tone map 之前** | 内置 `vignette` 在 **tone map 之后** | **不一致 → 本批替换** |
| 暗角公式 | `uv=(vUv-0.5)*1.06`；`vig=clamp(1-dot(uv,uv)*0.18,0,1)`；`rgb*=mix(0.66,1.0,vig)` | `radius/smoothness` 模型 | **已替换为参考公式** |
| Bloom 参数 | `UnrealBloomPass((w/2,h/2), strength 0.17, radius 0.58, threshold 0.90)`（cinematic fusion） | `bloomIntensity 0.17`、`bloomScatter 0.58`、`bloomThreshold 0.90` | 参数逐一对应 |
| Bloom 算法 | UnrealBloomPass：1/2 分辨率基座 + 5 级 mip 高斯链 + 合成 | scene3d：13-tap 模糊 + 3×3 tent + soft-knee，基座最大边 256px | **算法不同**，光晕宽度/软硬需实测 |

参考中三个 mood 的 Bloom 取值：cinematic day 0.08/0.96、fusion 0.17/0.90、night 0.18/0.88（strength/threshold），radius 固定 0.58。产品只用 cinematic，因此本批固定 fusion 参数（与 B2 一致）。

## 2. 本批落地

- `focustrail_flutter/shaders/vignette_post.frag`：参考公式逐行移植的 `PostEffect` 片元着色器，读 `input_color`/`v_uv`，输出线性 HDR。
- `focustrail_flutter/shaders/vignette_post.shaderbundle.json`：shader bundle 清单（`VignettePost` 单入口）。
- `hook/build.dart`：新增 `buildTargetShaderBundleJson(..., glesLanguageVersion: 300)`，产物登记到 `flutter_scene_generated/`（构建后可在 `manifest.json` 看到 `shaderBundle/vignette_post`）。
- `globe_scene_engine.dart`：`_installVignette()` 用 `resolveShaderBundleKey('vignette_post')` + `loadShaderLibraryAsync` 加载，注册 `PostEffect(insertion: beforeTonemap)`；内置暗角仅在自定义效果加载失败时兜底；新增 `setVignette(bool)`。
- `globe_scene_engine_view.dart` / `lib/dev/globe_scene_poc_main.dart`：新增 `vignette` 开关（查询参数与 `window.__globePoc.apply({vignette:0})` 都支持），用于 A/B。

## 3. 验证：暗角确实生效且形状与参考一致

单会话内切 `vignette=0` 取 A/B 帧（`docs/globe-baseline/b4/probe/`），按参考公式的 `vig` 分桶统计「开/关」亮度比：

| `vig` 区间 | 像素数 | 实测亮度比 | 参考公式期望 `mix(0.66,1,vig)` |
|---|---:|---:|---:|
| 0.995–1.0（画面中心） | 100 643 | 0.9995 | 0.9992 |
| 0.97–0.995 | 301 959 | 0.9976 | 0.9952 |
| 0.93–0.97 | 14 919 | 0.9912 | 0.9884 |
| 角落采样（左上 40×40） | 1 600 | 0.9579 | ≈0.966（含 tone map/sRGB） |

中心几乎不变、越靠边越暗，且幅度与参考公式同量级（参考最角处压暗约 3–4%）；不再是 scene3d 内置暗角那种偏强的边缘压暗。

## 4. 未完成

| 项 | 现状 | 下一步 |
|---|---|---|
| Bloom 光晕宽度/软硬 | 参数与参考一致，但算法不同（13-tap/256px vs 5 级 mip/半分辨率） | 用「bloom 开/关」A/B 测照度衰减半宽，与参考同位置光晕比较；差距明显时自定义后处理链或 patch scene3d |
| 深空黑位/城市灯/晨昏线亮度对拍 | 未单独取色核验 | B4 收口时按 §2 视觉指标做 ROI 取色与直方图 |
| 全量 12 帧 + 10 秒序列（含新暗角） | 未重跑 | B4 收口时一次跑完，同时记录帧时间（对比 B2 的 17.36ms） |
| 移动端 | 无真机 | 未验证 |

## 5. 复现

```bash
# 构建（含 shaderbundle 编译）
tool\use-flutter.cmd build web --release --no-tree-shake-icons -t lib/dev/globe_scene_poc_main.dart

# 暗角 A/B（同一 Chrome 会话）
node tools/capture-globe-batch.mjs --url http://127.0.0.1:8899/ \
  --out docs/globe-baseline/b4/probe --states default --viewports desktop_1440x900 \
  --diag-state default --diag-layers vignette --profile D:/Temp/globe-chrome-profile
```

## 6. 验证

- `flutter analyze lib/features/explore/globe lib/dev/globe_scene_poc_main.dart hook/build.dart`：0 issue。
- Web release 构建通过，`flutter_scene_generated/manifest.json` 含 `shaderBundle/vignette_post`（161.5s）。
- 暗角 A/B 帧非空、形状与参考公式一致（§3）。
- Android/iOS 未验证。
