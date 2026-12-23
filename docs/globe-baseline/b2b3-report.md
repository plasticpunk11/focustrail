# B2 极光/行星带 + B3 空间背景与近似泛光 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-cinematic-globe-migration-plan.md` §6 B2 / B3 |
| 状态 | B2、B3 **已实现并在 Web POC 同参对拍中跑通**；Android/iOS 真机与 fps、NE 50m 国界叠层仍待后续批次 |
| 提交 | 未提交（工作树存在大量无关在途改动，按 §6 规则不自动提交） |

## 结论先行

- 极光、行星带（环带 + 720 尘粒 + 3 条发丝轨道弧）、4200 星场、银河星云、4 条流星、双层大气外晕近似、暗角全部落地，绘制顺序与计划 §5.2 一致（星云 → 远半环 → 地球 → 外晕 → 极光 → 近半环 → 尘粒/轨道 → 暗角）。
- 同参对拍（Web Chrome headless，390×844 / 1440×900，lat 26 / lon 74 / dist 3.68 / sun 34°/16°）已落盘 `docs/globe-baseline/b2b3/`：构图、球心/半径、昼夜主色系、极光南北 fringe、星场与暗角与基线同向，无黑屏/块状色带/明显穿帮。
- 实测修复 5 个实质问题（见下），其中 2 个是"不修就整层不可见"的渲染错误。
- 仍存差距：参考帧含 Esri 国界地名与目的地卡片、NE 50m 国界叠层尚未实现；极光射线边缘比参考更硬；默认视角夜侧太薄，城市灯未做独立取色核验；headless SwiftShader 帧率不代表真机。

## 交付清单

| 文件 | 内容 |
|---|---|
| `lib/features/explore/globe/globe_projection.dart` | 透视投影、球体遮挡判定、`computeEarthShadow` 解析式、确定性噪声 |
| `lib/features/explore/globe/aurora_layer.dart` | 6 条折叠偶极帘幕（192 列 × 12 高度段），四色光谱、细射线、亚暴行波、夜半球/球缘增强 |
| `lib/features/explore/globe/ring_belt_painter.dart` | 行星带远/近半分绘、三条高斯丝带 + Cassini 缝 + 本影/琥珀折射唇、720 尘粒、3 条发丝轨道弧 |
| `lib/features/explore/globe/space_background_painter.dart` | 银河星云软斑 + 暗裂、4200 星场（含 65 颗四芒 hero 星）、4 条流星、太阳角辉 |
| `lib/features/explore/globe/globe_halo_painter.dart` | 大气外晕（内缘蓝青 + 外晕钴蓝 + 晨昏暖边）与 0.18 暗角 |
| `lib/features/explore/globe/globe_view.dart` | 完整分层合成；极光/环/星场可独立开关，减少动态效果时冻结 |
| `lib/features/explore/globe/globe_controller.dart` | `Vec3` 增加减法/点积与 Three.js `Euler XYZ` 旋转矩阵（极光/环朝向共用） |
| `shaders/earth_cinematic.frag` | 海岸线改为 water mask 主导的平滑海陆过渡；云层极点淡出；晨昏带与 Fresnel 边缘收敛 |
| `tools/bake_globe_starfield.py` | 按参考 `shaders.ts:1650-1799` 同种子 88123 重烘星场（银道面基向量、hero 星为最后 65 颗、尺寸/色温/相位入库） |
| `tools/bake_globe_cloud.py` | 单独重烘云层：alpha 均值 0.015 → 0.08，覆盖率 1.2% → 12%，多尺度丝絮 |
| `test/features/explore/globe_b2b3_geometry_test.dart` | 6 项：Euler 旋转矩阵、球心/轮廓投影、遮挡、地球阴影 |
| `docs/globe-baseline/b2b3/*.png` | 2 张同参对拍帧 |

## 实测发现与修正

1. **`drawVertices` 用 `BlendMode.dst` 时顶点色被丢弃**：极光/环带网格整层不可见，只剩 `drawLine` 的发丝弧。改为 `BlendMode.srcOver` + `Paint().blendMode = plus`（极光）/ `srcOver`（环带）。
2. **北极放射状条纹的第二来源是云层**：B1a 只修了日图，2K 云纹理在极区仍随经度汇聚。着色器对 `abs(Ngeom.y) > 0.94` 的云量做平滑淡出后消失。
3. **B1a 烘焙云层几乎全透明**：alpha 均值 0.015、仅 1.2% 像素 >0.25，云层实际不存在。重烘到均值 0.08、覆盖率 12%（多尺度噪声），默认视角可见丝絮状云而非白雾。
4. **海岸线 1px 蓝色锯齿**：仅靠"白底检测"替换 NE2 海洋会在 2K 海岸线上产生描边。改为 `water mask` 主导（land 0.32–0.64 平滑过渡），白底只兜底。
5. **极光被遮挡剔除切成矩形刀片**：逐格丢弃被球体挡住的单元会在遮挡边界留下直线硬切。改为极光整体绘制在地球之前、由不透明球面自然遮挡，不再做逐顶点剔除。
6. **精确 ACESFilmic 拟合反而偏离基线**：按 Three.js 矩阵实现后白天整体压暗约 20%，与 B0 基线亮度不符；已回退到原近似公式并在注释中记录原因，避免后续再次误改。

## 对拍评估

- 同参帧落盘：`global_mobile_390x844.png`、`global_desktop_1440x900.png`。
- 构图：球心 `(720, 450)`、桌面半径 ≈ 349 px，与 B1a/B0 一致；极光出现在南北磁纬带、只在夜侧增强；行星环按远/近半正确分绘，强度压到参考的低调水平；星场含银道面聚集与四芒星芒。
- 已知差异（不计入 P0 色差）：
  - 参考帧含 Esri 国界/地名与目的地卡片，本项目按已确认决策 ⑤ 不启用 Esri，NE 50m 国界叠层待 B5 前落地。
  - B0 截帧时参考项目自动旋转已漂移一段经度，两帧相机经度不完全一致；昼夜分界位置只能做结构对比，不能逐像素比对。
  - 极光射线边缘比参考更硬（参考为实时顶点 billow + fbm3），属 P1 近似；旋转中的 3D 绕球视差仍是 P2。
  - Web headless 使用 SwiftShader，帧率与真机不可比；城市灯未在默认视角形成可核验的夜侧区域。

## 门禁与验证

- `flutter analyze lib/features/explore/globe`：No issues found。
- `flutter build web --no-tree-shake-icons`：EXIT=0（每次视觉迭代均重新打包验证）。
- `flutter test test/features/explore/globe_b2b3_geometry_test.dart`：6/6 通过。
- `node tool/run_gates.mjs --smoke`：**ALL GATES PASSED (185.5s)**（pub-get / format-check / analyze / check-layers / fn-scan / tests 全部通过）。
- 同参对拍：Chrome headless 390×844 / 1440×900，纹理与 shader 资源全部命中，无 pageerror。

## 下一步

- **B1b 收口**：Android/iOS 真机 ≥30 fps、反经线旋转动态走查、夜侧城市灯取色核验、与 B0 基线的同参重截（锁定相机经度）。
- **B4**：`ExploreMapShell` + MapLibre 常驻底层 + 状态机 + 尺度匹配 + 地球态路线点位（§5.4.1）。
- **B5**：NE 50m 国界叠层（港澳台合规过滤）、资产分档与预热、特性开关、状态机 golden、署名与 Web 首屏体积报告。
