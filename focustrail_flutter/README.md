# FocusTrail Flutter

FocusTrail 的 Flutter 移动端实现，也是产品的功能真源。工程规范与验收依据见
`../docs/flutter-migration-plan.md`。

## 两条 web 的关系（先读这个）

仓库里有两个 web，职责不同，不要混淆：

| 路径 | 角色 | 生命周期 |
|---|---|---|
| `focustrail_flutter/web/` | Flutter web 构建目标，**开发期预览通道**（W-1） | 持续使用 |
| `web/`（仓库根，Next.js 16） | **上线网页版**（SEO + 下载转化），Flutter v1 冻结后移植 | 已入库，移植期转正 |

- 预览一律走 Flutter web（`tool\use-flutter.cmd run -d chrome`），与移动端同一份 Dart、
  同一套动效；地图统一走原生 `TrailMap`（`lib/shared/map/trail_map.dart`），探索页首屏 3D 地球为
  Flutter 原生实现（`lib/features/explore/globe/`）。原 WebView 真 3D 栈（`assets/webview/`）
  已于 2026-12-21 整体下线，见 `../AGENTS.md`。
- **开发期 Web 预览地球**：Flutter Web debug 构建下，探索页地球默认用 iframe 嵌入参考地球
  （`../tools/globe-webview`，产物 `web/globe_webview/` 已 gitignore），方便预览真实观感；
  移动端/release 仍走原生 `flutter_scene` 地球，iframe 不可用时自动回退原生。
  推荐 `node tool/web_preview.mjs`（自动构建预览包 + 启动 Chrome 预览）；
  `--dart-define=EXPLORE_GLOBE_WEBVIEW=false` 回原生，`EXPLORE_GLOBE_WEBVIEW_URL=...` 指向
  `tools/globe-webview` 的 Vite dev server。决策见 `../docs/decisions/0014-dev-web-preview-globe-webview.md`。
- `web/` 在移植前**只跟随数据（`node web/scripts/sync-data.mjs`）并保持可构建，不新增功能**（W-4），
  避免同一需求写两遍。移植时以 `../docs/page-transition-motion-design.md` 为唯一动效真源做对拍（W-5）；
  3D 地球按 `../docs/explore-globe-route-a-fidelity-plan.md` 对拍。
- 预览盲区（已知、不影响开发效率）：`providers_web` 为内存态、不持久化，持久化/迁移类改动
  需在真机或集成测试验证。
- `../src`（旧 React 19 + Vite 版）已删除，历史副本在 `.box-agent-scratch/`，不是当前工程。

## 环境锁定（Phase 0，2026-11-21）

| 组件 | 版本 | 说明 |
|---|---|---|
| Flutter | 3.47.9 stable | 本机路径 `D:/flutter-3.47.9`，门禁脚本默认使用该工具链 |
| Dart | 3.13.7 | 随 SDK |
| flutter_riverpod | 2.6.1 | Riverpod 3.x / riverpod_lint 3.x 要求 Dart 3.12+，当前 SDK 不满足 |
| maplibre_gl | 0.28.1 | 需要 Flutter 3.44+，当前 3.47.9 满足；含 Web、fill-extrusion、hillshade、getLayerIds、setLayerProperties |
| go_router | 17.5.0 | Phase 2 使用 |
| intl | 0.20.3 | 日期/数字格式化 |

> 工具链升级需同步 `pubspec.yaml`、CI 与 `tool/run_gates.mjs`，并重跑样式冒烟、分层检查和全部测试。

### 项目内固定 SDK（推荐）

不要依赖 PATH 上的 `flutter`（本机默认可能解析到 3.50.2）。进入 `focustrail_flutter/` 后任选一种方式：

```powershell
# PowerShell：当前窗口生效（开头的点不能省）
. .\tool\use-flutter.ps1
flutter --version   # 应显示 3.47.9
```

```bat
rem cmd：打开一个已固定的新窗口
tool\use-flutter.cmd

rem 或直接执行命令，不改变当前窗口
tool\use-flutter.cmd analyze
tool\use-flutter.cmd test --exclude-tags golden
```

脚本会校验 SDK 版本必须为 3.47.9；其他机器可用 `FOCUSTRAIL_FLUTTER_SDK` 指定 SDK 根目录。
固定后 `flutter` 与 `dart` 都来自同一 SDK，避免引擎与 framework 版本混用。

## 目录

```
lib/
├── app/            # 应用装配、Router（Phase 2）、覆盖层单一来源（Phase 2）、主题
├── core/           # 跨 feature 工具与通用组件
├── domain/         # 纯 Dart 模型与引擎（禁止 import Flutter）
├── data/           # drift、repository、seed（Phase 1）
├── shared/         # 跨 feature 业务共享层（地图、绘制）
├── features/       # 仅 ui/ + controller/，每个 feature 附 README
└── dev/            # 地图样式冒烟工具 + 独立入口（web_map_smoke_main.dart）
```

> 测试专用实现（主题预览页、Web 统计对拍参照物、主题开关）已迁至 `test/support/`，
> `lib/` 下不再有测试基准代码（P1-4）。

## 运行

以下命令均在已固定 SDK 的窗口内执行（见上文）：

```bash
flutter pub get
node tool/web_preview.mjs           # W-1：自动构建地球 WebView 预览包 + 固定 3.47.9 的 Web 预览
tool\use-flutter.cmd run -d chrome   # W-1：固定 3.47.9 的 Web 预览（需 WebGL2；预览包已构建时）
flutter run -d <android-device>
flutter analyze
flutter test
node tool/run_gates.mjs          # 提交前全量门禁；--skip-builds 跳过 Web/APK 构建
node tool/run_gates.mjs --smoke  # 日常快速门禁；聚焦导航/主题冒烟，跳过 Golden 与构建
node tool/run_gates.mjs --skip-builds --skip-golden # 全量非 Golden 测试，不构建
```

**验证节奏（P0-4）**：日常改动只跑 `--smoke`（目标 <60s），提交前才跑全量门禁。
基线数据见 `../docs/dx-baseline.md`（`node tool/measure_dx.mjs` 可复测）。

**改文案（ARB）时**：`lib/l10n/arb/` 有 4 份真实语言 + 1 份伪语言。改完 ARB 必须在
**同一提交**里跑 `dart run tool/i18n.dart pseudo` 再 `flutter gen-l10n` 重新生成
`lib/l10n/generated/`；生成物已标记 `linguist-generated`，review 默认折叠。

Web 预览为验收辅助目标，不列入上架范围。Maplibre 在 Web 上由插件自动加载
MapLibre GL JS（无需修改 `web/index.html`）；瓦片与字体来自 OpenFreeMap，
需要联网。专注页地图走原生 `TrailMap`（`lib/shared/map/trail_map.dart`），不再使用 WebView。

## 资产

- 图标：业务代码 100% 使用 `kubai_icons 0.35.2`（原生 `CustomPaint` 绘制、无 SVG/字体打包）。功能控件与仅 Line 可用的对象图标用 Line，对象/叙事图标用 Two-tone；底栏 5 tab 用 Line + 选中墨点（选中 2.25 / 未选中 2.0 线宽，选中项图标下方 4dp 墨点，语义为 `compass` / `telescope` / `calendar-days` / `notebook-pen` / `route`）；参数（线宽、变体、token 派生配色）统一由 `lib/core/widgets/app_icon.dart` 收口，点击动效经 `KubaiMotionArea` 触发，详见 [ADR-0013](../docs/decisions/0013-kubai-icons-migration.md)。
- `assets/fonts/`：UI 字体已按语言子集化（Noto Sans/Serif 的 SC/TC/JP），配套 OFL 许可证；
  Noto Serif SC 只保留全量版（`assets/journal/fonts/`，子集码位被其完全包含，P1-1）。
  字体族命名、使用范围与回退链见 `pubspec.yaml` 注释与 `AppFonts.applyLocale`。
  journal 手写/活泼/复古三款装饰体随包，避免系统回退造成 iOS/Android 字形差异。
- `assets/images/`：46 张 jpg（路线封面、照片、启动图），由 `../tools/` 下的管线生成。
- `assets/mapstyles/`：由 `../tools/stylegen.mjs` 从 OpenFreeMap Liberty 派生：
  `soft_dark` / `soft_light`（探索等，扁平圆润）/ `nav_dark` / `nav_light`（专注页 3D 导航）。
  **运行底图默认是 `storybook_light`**（参考项目 43 层 Storybook 直移植，见
  `focustrail_flutter/assets/mapstyles/storybook_light.json`，由 `tools/storybook_style.mjs`
  生成、`tools/check_storybook_style.mjs` 校验）；2D 永远亮色。
  GoMap 家族 `gomap_light` / `gomap_dark`（由 `bake_gomap_styles.js` 基于 `soft_light.json`
  烘焙）仅作 `--dart-define=MAP_STYLE_FAMILY=gomap` 回退。

```bash
node ../tools/stylegen.mjs --refresh   # 重新拉取 Liberty 并生成 4 份样式
```

## 探索页写实地球（路线 A+，2026-12）

- 探索页**首屏即 3D 全球态**；2D `TrailMap` 按需挂载（接近交接阈值时按当前球体位姿预热），
  越过 `handoffZoom` 且 2D 就绪后同中心同尺度淡出地球，缩回 `handoffZoom − 0.35` 从 0 渐显空间层。
  昼夜光照固定为 `fusion` 融合形态（不提供日间/夜间切换）。特性开关
  `--dart-define=EXPLORE_CINEMATIC_V1=false` 退回纯平面。
- 纹理三档：桌面横向大视口 4K day（high）；移动默认 medium（辅助纹理降 1K，驻留 ≤40 MiB）；
  弱机 low（全 1K）。`GlobeRenderer.detectTier()` 按物理短边/长边 + 平台选档，**Web 不再一律当桌面**。
- Pin 卡：探索页 2D/3D 共用 Polaroid 卡（`lib/shared/map/map_pin_card.dart`），
  屏幕空间 68px 聚类，单击只选中不飞行。
- 计划与验收：`docs/explore-globe-route-a-fidelity-plan.md`；逐批报告与同参帧 `docs/globe-baseline/`。
  A7 交接/Pin 卡报告见 `docs/globe-baseline/a7-report.md`（Web 截图与真机指标仍为缺口）。
  Web 首屏地球资产 ≈4.3 MiB（原始）；shader 视觉由 Web 同参截图回归覆盖，`flutter test` 无 GPU 不覆盖。

## 主结构：五个 Tab

底部 5 个 Tab 由 `lib/core/navigation/app_tab.dart` 定义，与 Web 端 `TabKey` 对应
（`schedule` 为 Flutter 新增）：

| Tab | 路由 | 目录 |
|---|---|---|
| 旅程 | `/home` | `lib/features/home/` |
| 探索 | `/explore` | `lib/features/explore/` |
| 日程 | `/schedule` | `lib/features/schedule/` |
| 旅记 | `/journal` | `lib/features/journal/` |
| 足迹 | `/archive` | `lib/features/archive/` |

- 覆盖层（路线详情、出发配置、结伴创建/等待、专注会话、结算、商店、设置）**不进路由**，
  统一由 `lib/core/overlay/overlay_controller.dart` 的 `OverlayController` 单一来源管理，
  由 `OverlayHost` 渲染；Android 返回键按栈关闭。
- 第四个 Tab 原为 CozyRoom「基地」（`/cabin`），已由「旅记」体系取代。
  `features/cozyroom`、`features/cabin` 与 `assets/scene/{cozyroom,cabin,source}` 均已删除，
  旧 `cozyroom_preview_main.dart` 与 `cozyroom_performance_test.dart` 不再存在。

## Phase 0 验收补充

- 9 个 token 色值写在 `lib/core/theme/design_tokens.dart`，并由 `test/theme/design_tokens_test.dart`
  逐项断言；人工比对截图需在 Web/真机运行 `flutter run -d chrome` 后归档。
- 地图样式冒烟通过 `lib/dev/map_style_smoke_page.dart` 在运行期调用 `getLayerIds` 完成。
- 字体变量轴通过 `fontVariations` 表达；正文/衬线/等宽三族由 `AppTextStyles` 统一出口。

## Phase 1 — 数据与引擎（2026-11-21）

- 静态目录：`node ../tools/export_web_data.mjs` 导出 5 份 JSON 到 `assets/data/`，启动时由 `CatalogRepository` 做结构与取值域校验（fail-fast）。
- 对拍基准：`node ../tools/golden_expectations.mjs` 生成 `test/fixtures/golden_expectations.json`（结算 120 / 叙事 100 / 分析 16 / 成就与 streak，共 252 组）。
- 数据库：drift schema（当前 v11，12 张表；以 `lib/data/database/app_database.dart` 的 `schemaVersion` 与 `@DriftDatabase(tables:)` 为准；升级前自动备份 `focustrail.v{from}.bak`）。生成代码：`dart run build_runner build --delete-conflicting-outputs`。
- 分层检查：`dart run tool/check_layers.dart`（domain 零 Flutter import、feature 无交叉 import）。
- 测试基线（历史记录）：Phase 1 时 `flutter test` 100 项全绿；当前基线见 `../docs/architecture-audit-2026-12.md` §9（2026-12-25：745 非 Golden + 18 Golden 全绿）。

## Phase 8 — 环境音频（2026-11-23）

- `flutter_soloud 4.1.7` + 离线 PCM：4 通道 4s 循环（风 / 溪 / 营火 / 雨）与结算 / 里程碑双音铃，
  App 启动空闲时后台 isolate 预热；循环接缝 60ms 交叉淡化。
- 通道增益 `0..1 × 0.45 × 0.28`；配置页试听无缝沿用到会话；iOS 后台音频
  （`UIBackgroundModes: audio` + `AVAudioSession .playback/.mixWithOthers`）。
- Web 预览与 `flutter test` 使用静默后端。测试：`test/features/focus_session/ambient_audio_test.dart`。

## Phase 9 — 打磨与发布（2026-11-23）

- 栅格底图（satellite / topo / osm）已移除，地图固定「随主题」矢量；详见迁移计划附录 D.3。
- 启动屏：先运行 `powershell -ExecutionPolicy Bypass -File ../tools/generate_splash_art.ps1`
  生成标志，再执行 `dart run flutter_native_splash:create`。应用图标暂为 Flutter 默认（上架前需替换）。
- Golden：`flutter test --tags golden`；更新基准 `flutter test --tags golden --update-goldens`
  （Windows 参考环境；主 CI 用 `--exclude-tags golden`）。
- 构建：`flutter build web --release` / `flutter build apk --release`；iOS `ipa` 需在 macOS 执行。
  测试或集成测试后请先执行 `flutter pub get` 再构建 release，避免 `--no-pub` 复用测试阶段的 Android 插件注册信息。

> AI生成
