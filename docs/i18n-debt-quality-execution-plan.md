# i18n 遗留项回填与门禁收尾执行计划

| 项 | 内容 |
| --- | --- |
| 日期 | 2026-12-14 |
| 起点 | `cbf83f0`（已推送 `origin/master`） |
| 状态 | 待评审 / 待执行 |
| 适用范围 | `focustrail_flutter/`，重点为 22 个仍有裸中文字面量的 Dart 文件 |
| 关联文档 | [FocusTrail 多语言执行计划 v2.0](./i18n-localization-execution-plan.md)（P0~P6-7 的基础设施与首轮迁移记录） |
| 实测基线 | `flutter test` **574/574 通过**；`i18n` 基线 **22 文件 / 355 处**；`check-content` **3738 个可翻译值、空值 0**；ARB **1077 键 × 5 个 locale 文件（含 zh_XA）** |

> 本计划只处理首轮 i18n 迁移和大重构之后的遗留债务，不重做语言基础设施。
> 估算工时为 1 人执行、含测试与翻译校对的参考值，可按批次独立暂停和交付。

---

## 1. 背景：355 处不等于 355 条待翻译文案

`tool/i18n.dart` 统计的是 **AST 字符串字面量 token**。带插值的一句话会被拆成多个 token，例如：

```dart
'还差 $left 分钟，夜深了，明天继续也好。'
```

可能被计为 2~3 处。因此实际需要新增的 ARB 文案条数会明显少于 355；其中还包括：

- 调试日志、`StateError` / `ArgumentError` 等内部异常；
- `lib/dev/**` 开发预览页与地图调试面板；
- 已无调用方的覆盖层标题；
- 应迁入内容层的首页策展数据；
- 应改用稳定 id 的国家/大区数据键。

**先分类，再迁移**，避免把日志和数据键也塞进 ARB。

### 1.1 本次实测发现的门禁问题

| # | 实测事实 | 影响 |
| --- | --- | --- |
| G1 | `.github/workflows/flutter-ci.yml` 只跑 `check_layers`，**没有跑 `tool/i18n.dart` 与 `check-content`** | 裸中文和内容覆盖层回归不会被 CI 拦截 |
| G2 | 本地 Flutter 3.50.2 下 `dart format --output=none --set-exit-if-changed .` 有 **84 个文件待格式化** | CI 的 Format 步骤固定 Flutter 3.47.9，需用同版本复核；若同样报告则 CI 为红 |
| G3 | 本地 `flutter analyze` 为 **30 条 info**：`directives_ordering` 12、`deprecated_member_use` 11、`prefer_const_constructors` 3、花括号 2、`use_build_context_synchronously` 1、`depend_on_referenced_packages` 1；默认 `--fatal-infos` 开启，退出码 1 | 需清零或给出明确的临时豁免策略 |
| G4 | 旧计划提到的 `tool/i18n.dart verify` 与现状不符：工具没有 `verify` 子命令，传入后只会执行默认检查，**不会校验生成物是否最新** | 无法防止手改或漏跑 `gen-l10n` |
| G5 | 仓库无 `.gitattributes`，Windows 提交时大量 `LF will be replaced by CRLF` 警告 | 格式化、金色图与跨平台 diff 存在不确定性 |
| G6 | 工作区仍有临时物 `_arb_delete.txt`、`.trae-html-share-packages/`，以及仅换行符差异的 `pubspec.lock` | 容易误提交，需清理/忽略 |

---

## 2. 目标与非目标

### 2.1 目标

1. `tool/i18n.dart` 基线文件只剩注释头，**全仓裸中文 UI 串归零**；之后任何新增都会直接失败。
2. en / ja / zh_Hant 不再因本次重构出现中文残留；繁中不出现简体回退。
3. 首页、专注、结伴三个重灾区在 1.3× / 2.0× 字号下无溢出，既有金色基线按真实视觉变化更新。
4. i18n、内容覆盖层、生成物幂等、格式化、analyze 全部进入 CI 阻断项。
5. 每一批都可独立提交、独立回滚，不把 355 处一次性混成一个大提交。

### 2.2 非目标

- 不新增 RTL、de/ko/es/th 等新语言；
- 不重做路线、叙事、成就等已有内容翻译；
- 不调整语言解析、字体注入、内容覆盖层合并机制；
- 不处理商店元数据、截图与应用商店文案；
- 不把 `lib/dev/**` 开发页翻译成多语言产品文案（只要求不污染基线）。

---

## 3. 分类决策（先定规则，再动手）

| 类别 | 判定 | 处置 | 是否进 ARB |
| --- | --- | --- | --- |
| A. 用户可见 UI | 会显示在页面、弹窗、按钮、Toast、海报、系统通知中 | 复用已有键；无键则新增，四语言同步 | 是 |
| B. 编辑级策划内容 | 首页时令策展、心境、诗句等可运营内容 | 迁入 `assets/data/home_editorial.json`，走内容覆盖层（L2） | 否，进 JSON |
| C. 数据键 / 比较值 | 国家名、大区名、模式名等参与分组、存储、switch 的中文 | 改用 `countryCode`、枚举或稳定 id；展示名单独解析 | 仅展示名进 ARB/JSON |
| D. 内部日志与异常 | `debugPrint`、`StateError`、参数校验、平台通道错误日志 | 保留中文并加行内 `// i18n-ignore`；若异常会直接展示给用户则归 A | 否 |
| E. 开发/调试界面 | `lib/dev/**`、地图镜头调试面板 | 加 `// i18n-ignore` 或统一抽到开发页常量；不阻塞发布 | 否 |
| F. 死代码 | 经全局引用确认无调用方的字段/方法 | 直接删除，而不是为其造键 | 否 |

### 3.1 必须遵守的既有架构约束

- `lib/domain/**`、`lib/data/**` **禁止 import `lib/l10n/**`**（`check_layers` 规则 10）。领域层只返回枚举、数值、id 或已本地化的 catalog 内容。
- `shared/painting` 的海报绘制需要文案时，由调用方传入 `AppLocalizations` 或已解析的文案快照，不在 painter 内读取系统 Locale。
- ARB 键继续使用小驼峰，命名 `<模块><区域><名称>`；优先检索并复用现有 1077 个键，尤其是 `home*`、`focus*`、`party*`、`map*`。
- 中文模板 `app_zh.arb` 是唯一事实源；新增占位符必须在四语言中保持名称与类型一致。

### 3.2 收缩基线的正确顺序

每一批必须：

1. 先跑 `dart run tool/i18n.dart`，确认**没有新增**（退出码 0）；
2. 再跑 `dart run tool/i18n.dart --update-baseline` 收缩计数；
3. 提交代码与基线文件。

**禁止在未跑第 1 步的情况下直接 `--update-baseline`**，否则会把本批意外新增的裸中文一并“合法化”。

---

## 4. 22 个文件的处置映射

> “预计抵消”为分类量级，不是最终键数；同一行可能同时含日志与用户可见串，需逐条判定。

| 文件 | token | 主类别 | 批次 | 具体动作 |
| --- | ---: | --- | --- | --- |
| `lib/features/home/ui/home_view.dart` | 78 | A+B | W3 | 先复用 `home*` 旧键；策展 4 组、心境 4 项、诗句 12 条迁内容层；其余约 50 个 UI token 进 ARB |
| `lib/features/focus_session/ui/focus_session_view.dart` | 72 | A+C | W4 | 音频名、阶段名等优先复用旧 `focus*` / `ambient*` 键；其余状态、按钮、提示进 ARB |
| `lib/features/party/ui/party_settle_view.dart` | 38 | A | W5 | 复用 B7 时期的 `party*` 键；海报/保存/分享/统计补齐 |
| `lib/features/party/ui/party_waiting_view.dart` | 33 | A | W5 | 邀请码、分享、房间失效、成员状态等进 ARB |
| `lib/shared/map/trail_layers.dart` | 34 | C | W2 | `_regionOf` 的中文国家键改为 `route.resolvedCountryCode`；大区用稳定 `MapRegion` id，展示名单独翻译 |
| `lib/features/party/ui/party_widgets.dart` | 2 | A | W5 | “N 人”改复数/占位符键，注意 en/ja 语序 |
| `lib/features/focus_session/controller/focus_session_controller.dart` | 6 | A+C | W2 | 里程碑 Toast、结算失败、休息/行军阶段、默认标签；controller 属 features，可读 l10n，但需用当前 `catalogLocaleProvider` |
| `lib/shared/painting/party_poster_painter.dart` | 5 | A | W5 | 海报标题、同行人数、里程、日期文案；由 `party_settle_view` 传入 l10n |
| `lib/shared/map/trail_map.dart` | 14 | D 为主 | W6 | 日志/异常 `i18n-ignore`；若有用户可见 chip/错误则迁入 ARB（离线横幅已迁移） |
| `lib/core/overlay/overlay_controller.dart` | 10 | F/A | W1 | 全局检索 `AppOverlay.title`：当前未发现读取方；确认后删除 `title` 及 10 处文案。若规划中的无障碍标题要用，则改为 `titleKey`，由 UI 层解析 |
| `lib/dev/theme_preview_page.dart` | 17 | E | W6 | 开发预览页统一 `i18n-ignore`，不新增正式 ARB 键 |
| `lib/dev/component_gallery_page.dart` | 13 | E | W6 | 同上 |
| `lib/dev/map_style_smoke_page.dart` | 7 | E | W6 | 同上 |
| `lib/shared/map/focus_extras.dart` | 7 | D | W6 | 地形/图层调试日志加忽略；用户可见提示除外 |
| `lib/shared/map/debug_camera_panel.dart` | 5 | E | W6 | 调试面板整体忽略 |
| `lib/core/services/notification_service_io.dart` | 2 | D | W1 | 排程/取消失败日志忽略；通知正文不在此文件则不动 |
| `lib/shared/map/focus_terrain_webview_io.dart` | 3 | A+D | W6 | 资源/主题加载失败日志忽略；“未知错误”等可见文案进 ARB |
| `lib/domain/models/catalog.dart` | 5 | D | W1 | 目录校验异常，加忽略；不得为通过门禁把校验信息 ARB 化 |
| `lib/app/plan_reminder_coordinator.dart` | 1 | D | W1 | 重排提醒失败日志忽略 |
| `lib/domain/models/route.dart` | 1 | D | W1 | 参数校验异常忽略 |
| `lib/domain/models/app_state_data.dart` | 1 | D | W1 | `StateError` 开发提示忽略 |
| `lib/shared/party/party_avatar.dart` | 1 | A | W2 | 头像语义标签“徒步小人”进 ARB（无障碍） |

合计：**355**。

---

## 5. 分批执行任务

### W0 · 先让 CI 与工作区达到可验证状态（0.5~1 人日）

- [ ] 在 CI 固定的 Flutter 3.47.9 环境复核 `dart format` 与 `flutter analyze`；若与本地 3.50.2 结果不同，先决定统一 SDK 版本还是按 3.47.9 修复。
- [ ] 格式化单独成一个提交，不与逻辑修改混合：`style: dart format 全量收口`。
- [ ] 修 12 处 `directives_ordering`、3 处 `prefer_const_constructors`、2 处花括号；`settings_view.dart:231` 的 `use_build_context_synchronously` 要确认 `mounted` 守卫是否真的覆盖 `State.context`，按实际逻辑修，不做静默忽略。
- [ ] 处理 11 条 `deprecated_member_use`：若 3.47.9 同样告警，按 SDK 迁移建议替换；若为 3.50 新增，则统一 SDK 固定版本，或在 `analysis_options.yaml` 中按规则临时排除并写明移除条件。
- [ ] 处理 `test/widget_test.dart` 的 `depend_on_referenced_packages`：补直接依赖或改回 SDK 推荐 import，不能只忽略。
- [ ] 新增 `.gitattributes`，至少固定 `*.dart text eol=lf`、`*.arb text eol=lf`、`*.json text eol=lf`、`*.png binary`、`*.ttf binary`。
- [ ] 删除/忽略 `_arb_delete.txt`、`.trae-html-share-packages/`；确认 `pubspec.lock` 是否仅换行符差异，避免提交空 diff。

**出口条件**：`dart format --set-exit-if-changed .` 与 `flutter analyze` 在目标 SDK 下均为 0；工作区只剩预期改动。

---

### W1 · 基线分类、复用工具与死代码（0.5 人日）

- [ ] 给 `tool/i18n.dart` 增加 `--suggest-reuse`：把每个完整中文字面量与 `app_zh.arb` 的值精确匹配，输出候选键；插值字符串先跳过。避免同一文案重复造键。
- [ ] 全局确认 `AppOverlay.title` 无读取方；若确认，删除该抽象 getter 与 10 个实现。
- [ ] 按类别 D/E 给内部日志、校验异常、开发页加最小范围 `// i18n-ignore`（优先行内，不做整文件忽略）。
- [ ] 跑一次 `--list`，把剩余项逐条标注为 A/B/C。
- [ ] 先跑默认检查，再 `--update-baseline`；记录本批减少数量。

**出口条件**：基线至少减少约 70~80 个 token；没有任何用户可见文案被 `i18n-ignore`。

---

### W2 · 数据键解耦与小型核心改造（1 人日）

- [ ] `trail_layers.dart`：删除以中文国家名为键的 `_regionOf`，改用 `route.resolvedCountryCode`（ISO alpha-2）映射到大区；**旧计划提到的 `MapRegion` 在当前代码中已不存在**，需重新落地一个稳定枚举（或等价 id 表），marker id 只使用稳定 id，禁止把中文拼进 id。
- [ ] 大区展示名新增 `mapRegion*` ARB 键或进入 `trail_landmarks.json` 的 `regionPresets`；二选一，保持与现有内容 schema 一致。
- [ ] `focus_session_controller.dart`：里程碑抵达、结算失败、 Pomodoro 阶段、默认标签等改为当前 locale 的 ARB 文案；通知/Toast 不要在引擎层拼接。
- [ ] `party_avatar.dart` 语义标签、`party_widgets.dart` 的人数后缀改为本地化/复数形式。
- [ ] 补充/调整对应单元测试：断言 stable id 不随 locale 改变，中文不再作为 map key。

**出口条件**：切换 locale 后地图聚合 id、选中态、缓存 key 不变；相关测试通过；基线再降约 40。

---

### W3 · 首页 home_view（1 人日）

- [ ] 逐条复用已有 `home*` 键（如 `homeScheduleSummary`、`homeViewSchedule` 已存在），先解决“同一文案两套写法”。
- [ ] 今日专注、连续天数、目标提示、日程摘要、快照恢复、丢弃确认等 UI 串进 ARB，所有数字/分钟/天数使用占位符与复数。
- [ ] 时令策展 4 组（kicker/title/desc）、4 个心境、12 条诗句迁入新建 `home_editorial.json`：
  - 在 `content_schema.dart` 声明可翻译路径与 `joinKey`；
  - 生成 en/ja/zh_Hant 覆盖层；
  - 首页改为从 catalog/content provider 读取，不再使用 `const` 中文列表；
  - 跑 `stamp` 更新 `contentVersion`，并确认历史旅记按既有快照策略不受影响。
- [ ] 卡片难度、里程等复用 `lib/core/utils/format.dart` 的既有函数与 `intl` 日期格式化，不要新写 `'km · 难度'` 拼接；当前**不存在** `AppFormatters` 类，无需为调用它额外造一层。
- [ ] 补一个 en/ja 首页快照或 widget 断言，防止再次硬编码。

**出口条件**：`home_view.dart` 基线归零；zh 视觉基本不变；en/ja 无中文策展残留。

---

### W4 · 专注页 focus_session_view（1 人日）

- [ ] 先对照 B3 时期已有 `focus*` 键，尤其是音频名、阶段、暂停/继续、结束确认、目标与里程单位。
- [ ] 音频类型若属于稳定枚举，名称由枚举 + l10n 解析，不在 UI 数组里写中文。
- [ ] 休息/行军/里程碑等与 controller 共用同一套键，避免两处文案漂移。
- [ ] 保留刚修复的 `focusSessionAwayNotice(seconds)` 行为，不改变宽限暂停逻辑。
- [ ] 对长按钮、底部状态条、结束确认弹窗做 en/ja 2.0× 字号检查。

**出口条件**：`focus_session_view.dart` 与 controller 基线归零；`focus_flow_test.dart` 全部通过。

---

### W5 · 结伴等待厅、结算与海报（1~1.5 人日）

- [ ] 等待厅：邀请码复制、分享链接、房间失效、返回、成员状态等复用/新增 `party*` 键。
- [ ] 结算页：统计、保存/分享 Toast、失败信息、同行人数、里程与日期全部参数化。
- [ ] 海报：`renderPartyPosterPng` 增加 l10n 入参（或传入预先解析的 `PartyPosterCopy`），由 `party_settle_view` 在生成时传入；保存到相册的图片与当前语言一致。
- [ ] 海报测试补充 en  smoke：至少验证不抛异常、关键文本由 l10n 提供；金色/快照如存在则按语言更新。
- [ ] 检查 `party_settle_view` 中异常日志与用户提示的边界，日志可忽略，Toast 必须翻译。

**出口条件**：`party_settle_view`、`party_waiting_view`、`party_widgets`、`party_poster_painter`、`party_avatar` 全部归零；组队全链路测试通过。

---

### W6 · 地图、WebView 与开发页收尾（0.5 人日）

- [ ] `trail_map.dart`、`focus_extras.dart`、`focus_terrain_webview_io.dart`：逐条区分日志与用户可见错误；日志加忽略，可见文案进 `map*` 键。
- [ ] `debug_camera_panel.dart` 与三个 `lib/dev/**` 页面按 E 类整文件或逐段忽略，并在文件头注明“仅开发预览，不面向终端用户”。
- [ ] 复核 `notification_service_io.dart`、`plan_reminder_coordinator.dart` 的忽略项确实不是通知正文。
- [ ] 最后扫描 `lib/domain` / `lib/data`，确认没有为了过门禁而引入 l10n 依赖。

**出口条件**：除明确忽略项外，业务 UI 无剩余裸中文；`check_layers` 仍绿。

---

### W7 · 三语翻译、字体与视觉回归（1~1.5 人日）

- [ ] 每批 ARB 新增键当批补齐 en/ja/zh_Hant，不攒到最后；用脚本校验四语言键集合与占位符集合一致。
- [ ] zh_Hant 使用 OpenCC `s2twp` 初转 + 台湾用语校订；注意 `Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')`，避免静默回落简体。
- [ ] 运行 `dart run tool/i18n.dart pseudo` 重新生成 `app_zh_XA.arb`，用伪语言压溢出。
- [ ] 重跑字体子集脚本：ARB 与内容新增字符进入 SC/JA/TC 字符集；否则会出现缺字。重新核对字体体积与日文“骨/直/画”等字形。
- [ ] 跑 `i18n_overflow_test.dart`（ja/zh × 1.3/2.0）与 `main_flow_i18n_test.dart` 四语言主链路。
- [ ] 更新受影响的 zh/en/ja golden；只接受可解释的文本/换行变化，像素 diff 必须先看图再批准。
- [ ] 按旧计划 DoD 补验：同一线路在中文、英文名、日文假名/日文汉字下均可搜索；若 `route_search_index.json` 未覆盖新增译名，执行 `dart run tool/i18n.dart index` 重建。

**出口条件**：无溢出、无截断、无缺字、无未翻译键；金色变更逐一确认。

---

### W8 · 基线清零并交给 CI（0.5 人日）

- [ ] 删除 `tool/i18n_baseline.txt` 中全部条目，只保留 3 行注释头；确认 `dart run tool/i18n.dart` 输出 `ok: 无新增裸中文字面量`。
- [ ] 由于基线已空，未来任何裸中文都会以“新增”失败，无需另写 `--require-zero`。
- [ ] 在 CI 增加 i18n 与内容校验、生成物幂等步骤（见 §7）。
- [ ] 更新旧 i18n 计划中已过时的描述：`verify` 并不存在；P3-10 搜索索引与 P4-5 混合语言验证需按当前模块现状重新标记（collection/cabin/cozyroom 已删除，相关验收可能已失效）。

**出口条件**：CI 全绿；基线为空；维护文档与实际命令一致。

**参考总工时：6~8 人日。**

---

## 6. 门禁与命令

### 6.1 每批必跑

```powershell
cd <repo>\focustrail_flutter

dart run tool/i18n.dart
dart run tool/i18n.dart check-content
dart run tool/check_layers.dart
flutter analyze
flutter test --reporter compact
```

涉及 ARB 时追加：

```powershell
flutter gen-l10n
git diff --exit-code -- lib/l10n/generated
```

涉及视觉时追加：

```powershell
flutter test --tags golden
flutter test test/features/i18n_overflow_test.dart
flutter test test/features/main_flow_i18n_test.dart
```

### 6.2 全部完成的 DoD

1. `tool/i18n_baseline.txt` 无任何 `<path> = <count>` 行。
2. `dart run tool/i18n.dart`、`check-content`、`check_layers` 均退出码 0。
3. 四语言 ARB 键集合、占位符集合一致；`untranslated.json` 为空。
4. `flutter analyze` 0 issue；`dart format --set-exit-if-changed .` 通过。
5. `flutter test` 全绿；golden 与四语言主链路通过。
6. 日文/繁中/英文下首页、专注、结伴三个模块无中文残留（专名与日文同形词除外）。
7. 新增内容层文案已 `stamp`，搜索索引已按需重建，字体子集已更新。

---

## 7. CI 补强片段

在 `.github/workflows/flutter-ci.yml` 的 `Analyze` 与 `Layer boundaries` 之间加入：

```yaml
      - name: i18n baseline
        run: dart run tool/i18n.dart
      - name: i18n content overlays
        run: dart run tool/i18n.dart check-content
      - name: Generated localizations up to date
        run: |
          flutter gen-l10n
          git diff --exit-code -- lib/l10n/generated
```

注意：

- `git diff --exit-code` 必须在干净 checkout 上执行，才能发现“ARB 改了但未重新生成”。
- 若 GitHub Actions 的 Windows golden job 也会重新生成文件，不要在该 job 复用同一 diff 检查。
- `flutter analyze` 当前因 info 级别问题退出码为 1，W0 未完成前不要通过关闭 `--fatal-infos` 掩盖问题；如确需临时豁免，必须在 `analysis_options.yaml` 写明规则、原因与移除批次。

---

## 8. 风险与回滚

| # | 风险 | 对策 |
| --- | --- | --- |
| R1 | 为降基线把用户可见文案错误 `i18n-ignore` | W1 强制逐条分类；评审时抽查每个 ignore 注释所在行 |
| R2 | 国家/大区改 stable id 后地图聚合或选中态丢失 | 先补“id 不随 locale 变化”的单元测试，再删中文映射；保留旧 `country` 展示字段 |
| R3 | 首页策展迁入内容层后 `contentVersion` 变化，影响历史旅记重建 | 这是既有设计的预期行为：历史 `render_ref` 记录旧版本即回退快照；发布说明中注明 |
| R4 | 海报 painter 拿不到 l10n 或 Context | 由 UI 层生成时传入；painter 不直接读 Locale；补 en smoke 测试 |
| R5 | 新增 ARB 字符未进入字体子集，日文出现豆腐块 | W7 必须重跑子集脚本，并在 2.0× 巡检后抽查字形 |
| R6 | 格式化 84 文件产生巨大 diff，掩盖逻辑评审 | 格式化独立提交；逻辑批次基于该提交之后开发 |
| R7 | SDK 3.47.9 与本地 3.50.2 的 format/analyze 结果不同 | W0 先固定并记录目标 SDK；不要用本地高版本结果直接推断 CI |
| R8 | 金色基线因文案变长大面积变化 | 每模块先跑 zh 对照；只更新可解释的 diff，失败图逐张查看 |

**回滚策略**：每个 W 批次一个独立提交；若某批导致回归，只 revert 对应批次。ARB 与生成代码必须在同一提交内，避免中间提交编译失败。

---

## 9. 提交建议

| 提交 | 内容 |
| --- | --- |
| `style: dart format 全量收口` | 纯格式化 |
| `chore(analyze): 清理静态检查告警` | directives/const/deprecation 等 |
| `chore(i18n): 基线分类与死代码清理` | W1，含基线收缩 |
| `refactor(i18n): 地图大区与核心状态改用稳定 id` | W2 |
| `feat(i18n): 首页/专注/结伴文案回填` | W3~W5，可按模块拆 3 个提交 |
| `chore(i18n): 开发页与内部日志豁免` | W6 |
| `chore(i18n): 三语译文、字体子集与金色更新` | W7 |
| `chore(i18n): 基线清零并接入 CI 门禁` | W8 |

推送前仍按既有方式确认 GitHub 网络可达；本机直连失败时使用已验证的本地代理：

```powershell
git -c http.proxy=http://127.0.0.1:7897 -c https.proxy=http://127.0.0.1:7897 push origin master
```

---

## 10. 可选后续（不阻塞基线清零）

1. **旅记字体瘦身**：`assets/journal/fonts` 当前约 **37 MB**（NotoSerifSC 全量 24 MB、ZCOOLXiaoWei 6 MB、MaShanZheng 5.6 MB、ZCOOLKuaiLe 1.4 MB）。可在文案稳定后用同一套子集化流程压缩，用户手写内容由系统字体兜底。
2. **搜索 DoD 复核**：旧计划要求“中文名/英文名/日文假名均可搜索”；当前 `route_search_index.json` 已存在，需补测试验证假名与新增译名，而不是只检查文件生成。
3. **旧验收项清理**：`P4-5 归档/相册/收藏混合语言验证` 涉及的 collection/cabin/cozyroom 已在本轮删除，应确认该验收项作废或迁移到 journal/archive。
4. **清理临时文件**：`_arb_delete.txt` 与 `.trae-html-share-packages/` 不入库；如确认无用可直接删除。
