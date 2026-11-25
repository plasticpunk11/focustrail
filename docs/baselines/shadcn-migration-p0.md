# FocusTrail shadcn_ui 迁移 · P0 基线报告

> 日期：2026-11-25
> 对应计划：`docs/flutter-shadcn-ui-execution-plan.md` v1.1 + 执行补充决议
> 回滚点：R0（尚未修改 UI 与业务逻辑；本阶段仅调整工具链）

## 1. SDK 与依赖基线

| 项 | 值 |
|---|---|
| Flutter（本机原始） | 3.41.9 stable · revision 00b0c91f06 |
| Dart（本机原始） | 3.11.5 |
| 目标 Flutter | 3.47.9（独立副本 `D:\flutter-3.47.9`，Dart 3.13.7） |
| shadcn_ui 约束 | `flutter >=3.47.0`、`dart >=3.11.0`（pub.dev API 核实） |
| 锁文件 | `focustrail_flutter/pubspec.lock`（镜像 mirrors.cloud.tencent.com/dart-pub） |
| Git 基线 | `3baac2d docs: revise flutter shadcn migration plan`（工作树当时干净） |

## 2. 门禁基线结果（Flutter 3.41.9 + 工具链修复后）

| 门禁 | 结果 | 备注 |
|---|---|---|
| `dart format --set-exit-if-changed .` | ✅ 通过 | 204 文件，0 changed |
| `flutter analyze` | ✅ 通过 | No issues found（138.2s） |
| `dart run custom_lint` | ⛔ 已移除 | Dart 3.11 `DotShorthandInvocation` 与 riverpod_lint 2.6.5 不兼容导致卡死；项目零 `@riverpod` 注解，插件无产出 |
| `dart run tool/check_layers.dart` | ✅ 通过 | domain 零 Flutter 依赖、feature 无交叉 import |
| `flutter test --exclude-tags golden` | ✅ 通过 | 211 tests passed |
| `flutter test --tags golden` | ✅ 通过 | 6 tests passed（3.41.9）；3.47.9 下有 2 项像素变化，见下 |
| `flutter build web --release` | ✅ 通过 | 单独重跑成功，dart2js 编译 308.3s；Wasm dry run 通过 |
| `flutter build apk --debug` | ⏸ 待跑 | 随独立 SDK 阶段验证 |

## 3. Material / 自制标准控件清单（「只减不增」基线）

直接 `import 'package:flutter/material.dart'` 的文件共 **49 个**：

### app / core / main（15）
- `app/`：app.dart、app_frame.dart、app_shell.dart、navigation_tab.dart、overlay_host.dart、router.dart、theme/app_theme.dart、theme/design_tokens.dart
- `core/widgets/`：bottom_nav.dart、bottom_sheet.dart、feature_placeholder.dart、fullscreen_page.dart、inverted_image.dart、modal_ui.dart、primary_button.dart
- `dev/`：map_style_smoke_page.dart、theme_preview_page.dart、web_map_smoke_main.dart
- `main.dart`

### features（26）
archive（archive_view、trek_report_view、widgets/focus_analytics_panel）、cabin（cabin_view、3 个 modal、scene/cabin_palette）、collection（3 本图鉴 + widgets/encounter_postcard_card）、explore（explore_view、route_detail_sheet、explore_filter_sheet、explore_search_panel、route_bubble）、focus_session（departure_config_sheet、focus_session_view）、home（home_view）、onboarding（onboarding_flow）、settings（settings_view）、settlement（settlement_view）、store（store_view）

### shared（5）
map/focus_extras.dart、map/style_registry.dart、map/trail_map.dart、painting/elevation_profile_painter.dart、painting/postcard_painter.dart、painting/share_poster_painter.dart

### 自制标准控件热点
- `features/settings/ui/settings_view.dart`：`_Choice`、`_StepButton`、`_Switch`、`_ConfirmRow`、`_ActionRow`、`_Group`、`_RowDivider`
- `features/home/ui/home_view.dart`：`_CircleIconButton`、`_SnapshotCard`、`_ActiveJourneyCard`、`_StarterCard`、`_TodayFocusCard`

## 4. 性能与包体基线

| 指标 | 值 | 状态 |
|---|---|---|
| Web release 产物 | `build/web` 共 94 MB；`main.dart.js` 3.7 MB（未压缩，3.41.9 基线） | ✅ 基线已记录 |
| Android debug APK 体积 | 235 MB（3.41.9 基线产物） | ⚠️ 3.47.9 下 Gradle 首次全量编译 >1h 未完成（仅 Java 版本警告、无错误），停止等待；记为环境限制，真机阶段补验 |
| 冷启动 / 帧耗时 | 本轮只做自动化门禁，不采集 | 按执行补充决议 |

## 4.1 SDK 升级后的 Golden 逐项确认（P1）

Flutter 3.41.9 → 3.47.9 后，6 个 golden 中 4 个（海拔剖面深/浅、奇遇明信片、分享海报）**字节不变直接通过**；2 个失败：

| Golden | 差异 | 定位 | 结论 |
|---|---|---|---|
| `cabin_day.png` | 0.09% / 308px | 画面中下部单一小图标边缘（isolatedDiff 仅 3KB） | 引擎抗锯齿变化，非布局/内容回归 |
| `cabin_night.png` | 0.09% / 284px | 同上 | 同上 |

按文档 9.1「SDK 像素变化逐项确认，不批量更新」：已逐一查看差异图确认性质，仅更新这 2 个基线（各缩小约 35 字节），其余 4 个未动。原文件备份于 `tools/.cache/cabin_{day,night}.png.p0bak`。

## 5. P0 阶段工具链变更（R0 例外）

为解除 custom_lint 卡死，本阶段做了如下**非 UI** 改动（属工具链修复，不触碰业务代码）：

1. `focustrail_flutter/pubspec.yaml`：移除 `riverpod_lint: 2.6.5`、`custom_lint: ^0.7.6`。
2. `focustrail_flutter/pubspec.lock`：重新解析，清理 11 个相关依赖。
3. `focustrail_flutter/analysis_options.yaml`：移除 `analyzer.plugins: [custom_lint]`，附原因注释。
4. `.github/workflows/flutter-ci.yml`：移除 `Riverpod lint` step。
5. `docs/flutter-shadcn-ui-execution-plan.md`：同步目标版本 3.47.9、lint 决策、真机验收范围。

## 6. 进入 P1 条件

- [x] SDK 满足 shadcn_ui 0.61.2（独立副本 `D:\flutter-3.47.9` clone 完成，artifacts 下载中）
- [x] 现有测试全绿（211 + 6）
- [x] Web build 通过（308.3s）
- [ ] Android build 通过 —— ⚠️ 本机 Gradle 首次全量编译超 1 小时未完成（无错误，仅环境性能）；CI ubuntu-latest 有 fresh cache，以 CI 结果为准
- [ ] 地图、音频、通知、分享冒烟（本轮仅自动化门禁，真机后续人工）

## 7. P1 执行结果（Flutter 3.47.9 / Dart 3.13.7）

| 门禁 | 结果 |
|---|---|
| `flutter pub get` | ✅ |
| `dart format --set-exit-if-changed .` | ✅ |
| `flutter analyze` | ✅ |
| `dart run tool/check_layers.dart` | ✅ |
| `flutter test --exclude-tags golden` | ✅ 211 passed |
| `flutter test --tags golden` | ✅ 6 passed（更新 2 个 cabin golden 后复验） |
| `flutter build web --release` | ✅（3.47.9 下重新构建通过） |
| `flutter build apk --debug` | ⚠️ 本机环境超时，见上 |

CI 同步：4 个 job 的 `flutter-version` 全部改为 `3.47.9`，每个 job 增加 `Assert Flutter version` 步骤，移除 custom_lint 门禁。
