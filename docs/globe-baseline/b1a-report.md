# B1a 球体 POC 执行报告（路线 A）

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-cinematic-globe-migration-plan.md` §6 B1（球体 POC 前半） |
| 状态 | 资产烘焙 + shader + Flutter/Web POC **已完成并跑通**；Android/iOS 真机与 fps 待 B1b |
| 提交 | 未提交（工作树有大量无关在途改动） |

## 结论先行

- `earth_cinematic.frag` 用 Flutter 官方 `FragmentProgram` 管线在 **GLES / Metal / Vulkan 三后端编译通过**，`flutter build web` 打包通过，7 个 sampler 在 Web CanvasKit 下构建成功。
- Web 实跑与 B0 基准帧同参（390×844、1440×900，lat 26 / lon 74 / dist 3.68 / sun 34°/16°）对拍：**球心、半径、大陆位置、晨昏线走向、海陆主色系吻合**；极点放射状条纹已通过烘焙期噪声极点收敛消除。
- 首次对拍暴露并修复 3 个实质性兼容/几何问题（见下），已同步更新计划文档 §5.6 / §5.7。
- **未完成**：Android/iOS 真机运行与 ≥30 fps 实测、P0 精确色差收敛（参考帧含 Esri 覆盖/卡片/极光/星环/泛光，B2–B3 后才能做全层对拍）。

## 交付清单

| 文件 | 内容 |
|---|---|
| `tools/bake_globe_assets.py` | 离线烘焙：NASA 4 张 + NE2 z4 全 256 张 512×512 瓦片拼接 → Mercator→Equirect 4096×2048 → 2K/4K WebP；按 `realMaps.ts:77-119` 计算 SRTM 法线与 dataMap；云/噪声/4200 星场 |
| `focustrail_flutter/assets/globe/` | 12 个资产（总计 4.7 MiB）：`earth_day_4k/2k.webp`、`earth_night_4k/2k.jpg`、`earth_normal_2k.png`、`earth_data_2k.png`、`earth_dark_2k.jpg`、`cloud_2k.png`、`noise_1k.png`、`starfield.json`、`cinematic_tokens.json`、`ATTRIBUTION.md` |
| `tools/export_cinematic_globe.mjs` | 增补生成 `cinematic_tokens.dart`（34/34 参数核对 + dart format 幂等） |
| `shaders/earth_cinematic.frag` | 移植 `EARTH_SHADE_BODY_GLSL` 核心光照、白海替换、极冠、晨昏三带、城市灯、Fresnel 内缘、ACES；7 sampler |
| `lib/features/explore/globe/` | `cinematic_tokens.dart`、`globe_controller.dart`（旋转/惯性/反投影）、`globe_renderer.dart`、`globe_view.dart`（POC 视图） |
| `lib/main.dart` | 仅 Web 且 URL 带 `?globePoc=1` 时启用 POC 入口，正式 App 零影响 |
| `pubspec.yaml` | 增加 `assets/globe/` 与 `shaders/earth_cinematic.frag` |
| `test/features/explore/globe_camera_test.dart` | 6 项几何/交互单测 |
| `tools/recompile_web_shader.mjs` | 用 impellerc 官方参数秒级重编译 Web shader（与 `flutter build web` 产物逐字节一致） |
| `tools/capture-globe-compare.mjs` | Web POC 同参对拍截图 |
| `docs/globe-baseline/b1a/` | 2 张对拍帧（mobile 390×844 / desktop 1440×900） |

## 实测发现与修正（已回写计划文档）

1. **Web 不支持 `getImageSampler(name)`**：CanvasKit 与 Skwasm 均抛 `UnsupportedError('getImageSampler is not supported on the web.')`。改为按 shader 中 `sampler2D` 声明顺序 `setImageSampler(index, image)`（0..6），三端统一。
2. **uniform slot 与 `FragmentShader` 实例强绑定**：在临时 `program.fragmentShader()` 上取 slot、却用另一个实例绘制，不会报错，所有 uniform 静默为 0（球全黑）。改为 `GlobeRenderer` 持有唯一 `shader` 实例，slots 与该实例同生共死。
3. **`ui.Image` 采样已是 sRGB**：Three.js 的 `SRGBColorSpace` 贴图在 shader 内是 linear，而 Flutter `ui.Image` 采样直接是 sRGB。初版多做了 `pow(1/2.2)` 造成陆地泛白；去掉双重 gamma 并把 `SEA_*` 常量改为 linear 后，海陆主色系与 B0 基准帧对齐。
4. **NE2 瓦片是 512×512 @2x、z4 共 16×16=256 张**：最初按 256 步长拼 16×8 导致错位色块；修正为 8192×8192 Mercator 拼接后重投影到等距柱状 4096×2048；海洋留白由 shader 按 `tileLayer.ts:232-243` 替换成蔚蓝+奶油陆架。
5. **极点放射条纹根因是程序噪声经度不收敛**：`periodic_noise` 在 v=0/1 极点仍随 u 变化，等距柱状极区汇聚成放射线。加入 `sin(pi*v)^0.55` 极点衰减 + 日图极区经度平滑 + 提前 `poleNormalFade` 后条纹完全消失。
6. **Material ratchet 约束**：`check_layers.dart` 禁止 feature 内新增 Material import；`globe_view.dart` 改为纯 `flutter/widgets.dart`（去掉 `CircularProgressIndicator` 与 `Colors.white70`）。

## 对拍评估

- 构图：球心 `(720, 450)`、桌面半径 ≈ 349px、手机半径 ≈ 327px（左右裁切），与 B0 基准帧一致；`latLonToVec3` 与 `unproject` 往返由单测覆盖。
- 主色系：深空 `#040811`、蔚蓝海面、NE2 绿/黄陆地、右侧金橙→玫瑰晨昏带位置一致。
- 仍有差异（预期，非本批收口项）：参考帧含 Esri 国界/地名、目的地卡片、星场、极光、行星环与 UnrealBloom；本批仅球体层，城市灯在夜侧显露程度与云的形态待 B1b/B2/B3 对齐。

## 门禁与验证

- `impellerc --sksl --runtime-stage-gles/metal/vulkan`：三后端均通过。
- `flutter analyze lib/features/explore/globe lib/main.dart`：No issues found。
- `flutter build web --no-tree-shake-icons`：EXIT=0，`assets/shaders/earth_cinematic.frag` 已打包（35 uniforms）。
- Web Chrome headless（SwiftShader）：7 张纹理全部加载、无 pageerror/console error，两视口对拍帧落盘。
- `node tool/run_gates.mjs --smoke`：**ALL GATES PASSED (132.5s)**（pub-get / format-check / analyze / check-layers / fn-scan / tests 全部通过，含新增 6 项几何单测）。
- 最终一致性 `flutter build web --no-tree-shake-icons`：**EXIT=0**（282.9s，Wasm dry run 通过），对拍复验两视口无回归、北极无放射条纹。

## 明确不用改

- B0 基准帧与 `cinematic_tokens.json` 全部 34 项数值；相机/太阳/色值真源保持不动。
- 探索页 2D 主线、MapLibre 样式、其余 4 种地图模式均未触及（POC 仅在 `?globePoc=1` 下启用）。

## 下一步

- **B1b**：Android/iOS 真机运行与中端机 ≥30 fps 验证、反经线/旋转动态走查、Web `--wasm` 与 Safari 验证、P0 纯地表取色 mask 量化。
- **B2**：球壳极光（6 条帘幕参数已导出）+ 行星环远/近半遮挡。
