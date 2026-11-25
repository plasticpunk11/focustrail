# FocusTrail Flutter

FocusTrail 的 Flutter 移动端实现，对应 Web 版 `../src`（React 19 + Vite + TypeScript）。
工程规范与验收依据见 `../docs/flutter-migration-plan.md`。

## 环境锁定（Phase 0，2026-11-21）

| 组件 | 版本 | 说明 |
|---|---|---|
| Flutter | 3.41.9 stable | 本机既有 SDK；`flutter upgrade` 需下载约 1.8 GB，Phase 0 不执行 |
| Dart | 3.11.5 | 随 SDK |
| flutter_riverpod | 2.6.1 | Riverpod 3.x / riverpod_lint 3.x 要求 Dart 3.12+，当前 SDK 不满足 |
| riverpod_lint | 2.6.5 | 与 Riverpod 2 配套，配合 custom_lint |
| maplibre_gl | 0.27.1 | 0.28 要求 Flutter 3.44+；0.27.1 已包含 Web、fill-extrusion、hillshade、getLayerIds、setLayerProperties |
| go_router | 17.5.0 | Phase 2 使用 |
| intl | 0.20.3 | 日期/数字格式化 |

> 升级门槛：进入 Phase 5（专注页 3D）前评估升级 Flutter ≥ 3.44 并切换到 maplibre_gl 0.28 + Riverpod 3；
> 若升级，需重跑 Phase 0 样式冒烟与全部测试。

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

```bash
flutter pub get
flutter run -d chrome          # Web 预览（需要浏览器支持 WebGL2）
flutter run -d <android-device>
flutter analyze
dart run custom_lint
flutter test
```

Web 预览为验收辅助目标，不列入上架范围。Maplibre 在 Web 上由插件自动加载
MapLibre GL JS（无需修改 `web/index.html`）；瓦片与字体来自 OpenFreeMap，
需要联网。

## 资产

- `assets/fonts/`：5 款字体（变量字体 TTF）及 OFL 许可证。Noto Sans SC / Noto Serif SC
  为完整字符集（16.9 MB / 24.0 MB），Phase 9 视包体需要做子集化。
- `assets/images/`：9 张 jpg，从 Web 版 `src/assets/images` 原样复制。
- `assets/mapstyles/`：由 `../tools/stylegen.mjs` 从 OpenFreeMap Liberty 派生：
  `soft_dark` / `soft_light`（探索等，扁平圆润）/ `nav_dark` / `nav_light`（专注页 3D 导航）。

```bash
node ../tools/stylegen.mjs --refresh   # 重新拉取 Liberty 并生成 4 份样式
```

## Phase 0 验收补充

- 9 个 token 色值写在 `lib/app/theme/design_tokens.dart`，并由 `test/theme/design_tokens_test.dart`
  逐项断言；人工比对截图需在 Web/真机运行 `flutter run -d chrome` 后归档。
- 地图样式冒烟通过 `lib/dev/map_style_smoke_page.dart` 在运行期调用 `getLayerIds` 完成。
- 字体变量轴通过 `fontVariations` 表达；正文/衬线/等宽三族由 `AppTextStyles` 统一出口。

## Phase 1 — 数据与引擎（2026-11-21）

- 静态目录：`node ../tools/export_web_data.mjs` 导出 5 份 JSON 到 `assets/data/`，启动时由 `CatalogRepository` 做结构与取值域校验（fail-fast）。
- 对拍基准：`node ../tools/golden_expectations.mjs` 生成 `test/fixtures/golden_expectations.json`（结算 120 / 叙事 100 / 分析 16 / 成就与 streak，共 252 组）。
- 数据库：drift schema v2（10 张表；v1→v2 迁移补 `screen_always_on` / `focus_tags.sort_order`）。生成代码：`dart run build_runner build --delete-conflicting-outputs`。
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
