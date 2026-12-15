# FocusTrail Flutter

FocusTrail 的 Flutter 移动端实现，对应 Web 版 `../src`（React 19 + Vite + TypeScript）。
工程规范与验收依据见 `../docs/flutter-migration-plan.md`。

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
└── dev/            # Phase 0 验收页（主题基线、地图冒烟），后续可删除
```

## 运行

以下命令均在已固定 SDK 的窗口内执行（见上文）：

```bash
flutter pub get
flutter run -d chrome          # Web 预览（需要浏览器支持 WebGL2）
flutter run -d <android-device>
flutter analyze
flutter test
node tool/run_gates.mjs          # 全量门禁；--skip-builds 跳过 Web/APK 构建
node tool/run_gates.mjs --smoke  # 日常快速门禁；聚焦导航/主题冒烟，跳过 Golden 与构建
node tool/run_gates.mjs --skip-builds --skip-golden # 全量非 Golden 测试，不构建
```

Web 预览为验收辅助目标，不列入上架范围。Maplibre 在 Web 上由插件自动加载
MapLibre GL JS（无需修改 `web/index.html`）；瓦片与字体来自 OpenFreeMap，
需要联网。

## 资产

- `assets/fonts/`：5 款字体（变量字体 TTF）及 OFL 许可证。Noto Sans SC / Noto Serif SC
  为完整字符集（16.9 MB / 24.0 MB），Phase 9 视包体需要做子集化。
- `assets/images/`：46 张 jpg（路线封面、照片、启动图），从 Web 版 `src/assets/images` 复制，
  新增路线封面由 `../tools/` 下的管线生成。
- `assets/mapstyles/`：由 `../tools/stylegen.mjs` 从 OpenFreeMap Liberty 派生：
  `soft_dark` / `soft_light`（探索等，扁平圆润）/ `nav_dark` / `nav_light`（专注页 3D 导航）。
  运行底图为 GoMap 家族 `gomap_light` / `gomap_dark`（唯一样式，随主题深浅切换），
  由 `node ../tools/bake_gomap_styles.js` 基于 `soft_light.json` 调色烘焙。

```bash
node ../tools/stylegen.mjs --refresh   # 重新拉取 Liberty 并生成 4 份样式
```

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
- 数据库：drift schema v3（14 张表；v1→v2 补 `screen_always_on` / `focus_tags.sort_order`，v2→v3 增量新增四张 CozyRoom 表）。生成代码：`dart run build_runner build --delete-conflicting-outputs`。
- 分层检查：`dart run tool/check_layers.dart`（domain 零 Flutter import、feature 无交叉 import）。
- 测试基线：`flutter test` 100 项全绿；`flutter test --coverage` 的 domain 行覆盖率 94.5%。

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
