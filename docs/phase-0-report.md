# Phase 0 执行报告 — 工程地基

> 日期：2026-11-21 ｜ 执行范围：`docs/flutter-migration-plan.md` §5 Phase 0
> 结论：**本地验收通过（除「真机样式冒烟」需在移动设备复跑）**，可进入 Phase 1。

## 1. 环境与版本锁定

| 组件 | 锁定版本 | 决策说明 |
|---|---|---|
| Flutter | 3.41.9 stable | 本机既有 SDK；升级到 3.50.1 需约 1.8 GB 下载，Phase 0 不执行 |
| Dart | 3.11.5 | 随 SDK |
| flutter_riverpod | 2.6.1 | Riverpod 3 / riverpod_lint 3 要求 Dart 3.12+，当前不可用 |
| riverpod_lint | 2.6.5 | 配合 custom_lint 0.7.6 |
| maplibre_gl | 0.27.1 | 0.28 要求 Flutter 3.44+；0.27.1 已具备 Web、fill-extrusion、hillshade、getLayerIds、setLayerProperties |
| go_router | 17.5.0 | Phase 2 接入 |
| intl | 0.20.3 | — |

**升级门槛**：进入 Phase 5（专注页 3D）前评估升级 Flutter ≥ 3.44，并同步切换 maplibre_gl 0.28 + Riverpod 3；
升级后必须重跑本报告第 4 节全部验收。

## 2. 交付物

| 类别 | 路径 | 状态 |
|---|---|---|
| Flutter 工程 | `focustrail_flutter/`（android / ios / web） | 完成 |
| 目录骨架 | `lib/{app,core,domain,data,shared,features}` + 10 个 feature README | 完成 |
| 设计 token | `lib/app/theme/design_tokens.dart`（9 变量 × 明暗，`ThemeExtension`） | 完成 |
| 主题与字体 | `lib/app/theme/app_theme.dart` + `motion.dart` | 完成 |
| 字体 | `assets/fonts/`：Plus Jakarta Sans / Noto Sans SC / Playfair Display（含 Italic）/ Noto Serif SC / JetBrains Mono（变量字体 + OFL） | 完成 |
| 图片 | `assets/images/`：9 张 jpg，原样复制 | 完成 |
| 地图样式 | `assets/mapstyles/{soft,nav}_{dark,light}.json`，由 `tools/stylegen.mjs` 从 Liberty 派生 | 完成 |
| 工具脚本 | `tools/stylegen.mjs`、`tools/serve_web.mjs`、`tools/web_probe.mjs` | 完成 |
| Demo | `lib/dev/theme_preview_page.dart`、`lib/dev/map_style_smoke_page.dart`、`lib/dev/web_map_smoke_main.dart` | 完成 |
| 测试 | `test/theme/`、`test/data/`、`test/widget_test.dart`，共 11 条 | 全部通过 |
| CI | `.github/workflows/flutter-ci.yml`（format / analyze / custom_lint / test / web / apk） | 已配置，远端运行待首次 push |
| 基线截图 | `docs/baselines/phase-0/{soft_dark,nav_dark}_430x932.png` | 已归档 |

## 3. 地图样式生成规则（摘要）

- **soft_\***：隐藏 POI、道路名、次要地名与 shield；关闭 `building-3d`；道路圆角、低饱和；保留 2D building 低透明度填充。
- **nav_\***：保留 POI / 道路名 / 地名；开启 `building-3d`（`render_height` / `render_min_height`、opacity 0.9）；供运行期 `setLight`。
- 通用：`background / water / park / landcover / landuse / boundary / road / rail` 全部按明暗 palette 重着色；道路 `line-cap/line-join: round`；隐藏 aeroway、disputed boundary、单向箭头、shields。
- 构建期校验（`stylegen.mjs`）：JSON 结构、source 引用、图层 paint 属性与图层类型匹配、soft/nav 图层差异、道路圆角。
- 运行期只允许改 `trail-* / focus-* / hiker-*` 三类层（C.8）。

## 4. 验收结果

| 验收项 | 结果 | 证据 |
|---|---|---|
| `flutter analyze` 0 warning | ✅ 通过 | `No issues found!`（含 riverpod_lint / custom_lint） |
| `dart format` 全量 | ✅ 通过 | `dart format .` 无改动 |
| 9 个色值与 CSS 一一对应 | ✅ 通过（自动断言） | `test/theme/design_tokens_test.dart`，逐项断言 18 个色值 + alpha |
| 明暗主题 Demo 页 | ✅ 通过（Web） | `theme_preview_page.dart`；截图见基线 |
| 三族字体生效 + 等宽表格数字 | ✅ 通过（样式断言 + Web 渲染） | `test/widget_test.dart` 校验 family / fallback / tabular figures；字体资源加载测试 |
| 样式冒烟 soft_dark | ✅ 通过（Web） | `通过 · 96 层（water / park / road / building / place）` |
| 样式冒烟 nav_dark | ✅ 通过（Web，tilt 62 + 3D 建筑） | `通过 · 107 层`；截图可见上海人民广场建筑 extrusion |
| 4 份样式 JSON 结构 | ✅ 通过 | `test/data/map_styles_test.dart` |
| CI 配置 | ⏳ 待远端运行 | workflow 已就绪；本机无 JDK 21，未本地跑 APK 构建 |
| 真机样式冒烟（iOS/Android） | ⏳ 待补 | 需在 Phase 1 开始前用真机打开 `lib/dev/map_style_smoke_page.dart` 各验一次 |

### 复跑命令

```bash
cd focustrail_flutter
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
dart run custom_lint
flutter test
flutter build web --release
```

Web 地图冒烟：

```bash
node ../tools/serve_web.mjs focustrail_flutter/build/web_smoke 8090
# 浏览器打开 http://localhost:8090/?variant=nav_dark
```

## 5. 已知差异与后续动作

1. **Flutter / Riverpod / maplibre 版本**：低于计划目标（3.44+ / 3  / 0.28+），已登记附录 A；Phase 5 前升级并重跑验收。
2. **字体包体**：Noto CJK 为完整字符集，合计约 41 MB；Phase 9 视包体做子集化。
3. **soft 道路透明度**：C.8 建议 0.28，实际取 0.42 以保证暗色下可读；Phase 4 并排比对时再定稿。
4. **soft building**：保留 2D 填充（opacity 0.55）但关闭 extrusion，用于满足「building 层存活」冒烟与低缩放可读性。
5. **POI 图标缺失警告**：Liberty sprite 缺少 `office / climbing` 等图标，MapLibre 仅告警不阻断；Phase 4 可移除对应 `icon-image` 或补图。
6. **地图瓦片授权**：当前仅开发期使用 OpenFreeMap + OSM 数据；上架前按附录 D 完成 provider 门禁。
7. **Android/iOS 构建**：本机未安装 JDK，未执行 `flutter build apk`；CI 已包含该步骤。