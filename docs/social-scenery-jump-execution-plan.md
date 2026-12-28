# 社交平台实景跳转执行计划（徒步路线 / 漫游城市）

> 状态：B1–B3 已实现，B4 文档已更新；真机验证待执行（2026-12-27 修订 v2）
> 范围：仅 `focustrail_flutter/`；不改 `web/`、不改 `routes.json` / `places.json` 既有字段。
> 关联：[architecture.md](architecture.md)、[contracts/data-schema.md](contracts/data-schema.md)、[explore README](../focustrail_flutter/lib/features/explore/README.md)。

## 1. 背景与目标

徒步路线详情页与漫游城市卡目前只有「开始」类动作，用户想先看看当地实景时只能自己切到社交平台搜索。目标是在两处各加一个「看实景」入口：点击后弹出平台面板，选择平台后**一键带着当前路线/城市的关键词跳到对应平台的搜索结果页**（App 优先，失败降级网页），让用户直接浏览当地景色内容。

已确认的产品决策：

| # | 决策 | 结论 |
|---|---|---|
| 1 | 交互形态 | 单个「看实景」入口 + 底部平台面板（不并排堆按钮） |
| 2 | 跳转方式 | App 优先，尽量直达搜索结果页；失败自动降级网页；Web 端直接开新标签页 |
| 3 | 关键词策略 | 数据驱动：新增 Flutter 专用 `social_keywords.json`，全部路线/地点手工配置，缺失回退名称 |
| 4 | 平台排序 | 按地区排序，全部平台保留（国内路线国内平台在前，海外路线海外平台在前） |
| 5 | 入口位置 | 路线详情页：标题块下方、指标行上方（首屏可见）；漫游城市卡：「开始漫游」按钮上方 |
| 6 | 平台范围 | 海外：Instagram、TikTok、YouTube；国内：抖音、小红书、哔哩哔哩（共 6 个） |

## 2. 平台矩阵与跳转协议

> 除 Instagram / YouTube 的官方 Universal Link、小红书的官方 Deeplink 文档外，其余搜索深链均属社区实测的非官方协议，可能随 App 版本变化；因此每个平台都必须有 HTTPS 网页兜底，并在真机验证清单中逐项确认。

| 平台 | 地区 | 主路径 | 兜底路径 | 关键词类型 | 置信度 / 备注 |
|---|---|---|---|---|---|
| 小红书 | 国内 | `xhsdiscover://search/result?keyword={kw}` | `https://www.xiaohongshu.com/search_result?keyword={kw}` | 搜索词（中文） | 高：小红书官方 deeplink 文档列出搜索结果页（4.14+） |
| 抖音 | 国内 | `snssdk1128://search?keyword={kw}` | `https://www.douyin.com/search/{kw}` | 搜索词（中文） | 中高：社区实测可到搜索结果；备选 `snssdk1128://search/tabs?keyword={kw}`，需真机确认 |
| 哔哩哔哩 | 国内 | `bilibili://search?keyword={kw}` | `https://search.bilibili.com/all?keyword={kw}` | 搜索词（中文） | 中高：多个 scheme 合集一致 |
| Instagram | 海外 | `https://www.instagram.com/explore/tags/{tag}/`（官方 Universal Link，已安装则唤起 App 并加载话题页，未安装则网页） | 同左（HTTPS 本身即兜底） | 话题标签 | 中高：**无公开搜索深链**，话题页是最接近结果页的入口；Meta 官方文档确认该 Universal Link 会唤起 App；Android 需真机确认是否直接进 App |
| TikTok | 海外 | 待真机对比：`snssdk1233://search?keyword={kw}`（Android）/ `tiktok://search?keyword={kw}`（iOS）或 `https://www.tiktok.com/search?q={kw}`（Universal Link） | `https://www.tiktok.com/search?q={kw}` | 搜索词（英文/日文） | **最低**：搜索深链无官方文档，社区来源质量参差；可能只打开搜索页而非结果页；失败自动降级 web |
| YouTube | 海外 | `https://www.youtube.com/results?search_query={kw}`（官方 Universal Link，已安装则唤起 App，未安装则网页） | 同左（HTTPS 本身即兜底） | 搜索词（英文/日文） | 高：YouTube 官方文档说明任意 youtube.com 链接在 iOS 会打开 App；Android 需真机确认；若 Android 不进 App 可加 `vnd.youtube://results?search_query={kw}` 前置尝试 |

**不纳入 v1**：快手、微博（用户确认范围收窄为 6 个平台，后续可作为扩展）；Facebook、Threads、Pinterest（无稳定搜索深链或收益低）；AllTrails / Komoot / Wikiloc 等户外平台（不是社交内容平台，后续可作为独立扩展）。

**平台排序**（`countryCode == 'CN'` 判定为国内；`countryCode` 为空按海外处理）：

- 国内：小红书 → 抖音 → 哔哩哔哩 → Instagram → TikTok → YouTube
- 海外：Instagram → TikTok → YouTube → 小红书 → 抖音 → 哔哩哔哩

## 3. 交互设计

### 3.1 入口

- **路线详情页**：`RouteDetailScrollContent` 中，`RouteDetailTitleBlock` 之后、`RouteDetailMetricsRow` 之前，插入全宽 secondary 按钮「看看当地实景」（`Key('route-detail-scenery')`，图标 `LucideIcons.globe` 或 `camera`）。位置在首屏内，不占用底部固定 CTA，避免和「开始/解锁」抢主操作。
- **漫游城市卡**：`RoamPlaceSheet` 中，目标里程行之后、「开始漫游」主按钮之前，插入全宽 secondary 按钮「看看当地实景」（`Key('roam-place-scenery')`）。先看实景再开始漫游，动线自然。

### 3.2 平台面板

- 复用 `showAppSheet`（与 `RoamPlaceSheet` 一致），新组件 `SocialScenerySheet`。
- 头部：标题「看看当地实景」+ 副标题（当前目标名 + 关键词，例如「武功山经典穿越 · 搜索“武功山 徒步”」）。
- 列表：按地区排序的平台行；每行 = 品牌色圆角徽标（首字/通用 Lucide 图标）+ 平台名 + 动作说明（`搜索“xxx”` 或 `话题 #xxx`）+ 右侧箭头。
- 底部常驻次要操作「复制关键词」：即使 App 打开了但没落到结果页，用户也能一键复制后手动粘贴搜索。
- 点击行为：
  1. Web 端：直接打开 Web 兜底 URL（新标签页）。
  2. 移动端：按平台策略尝试 App 深链 / Universal Link；成功即结束。
  3. App 不可用或抛异常：打开 Web 兜底 URL。
  4. Web 也失败：把当前关键词复制到剪贴板，并 toast 提示「已复制关键词，可粘贴到 App 搜索」。
- 面板内不请求网络、不内嵌 WebView，只做外跳。

### 3.3 品牌图标

不引入第三方品牌图标资产（商标与许可风险）。用品牌色圆角徽标 + 首字（红/抖/B）或 Lucide 通用图标（Instagram/YouTube 可用 `LucideIcons.instagram` / `LucideIcons.youtube`，若无则同样用徽标）。

## 4. 关键词数据设计

新增 Flutter 专用资产 `focustrail_flutter/assets/data/social_keywords.json`（`assets/data/` 已在 `pubspec.yaml` 声明，无需新增 assets 条目）。**不改 `routes.json` / `places.json`**，因此不触发 `tools/check_web_data.mjs` 的跨端字段对比，符合「只改 Flutter」。

```json
{
  "version": 1,
  "routes": {
    "wugongshan-classic": {
      "zh": "武功山 徒步",
      "en": "Wugongshan hiking",
      "hashtag": "wugongshan"
    },
    "kumano-nakahechi": {
      "zh": "熊野古道 中边路",
      "en": "Kumano Kodo Nakahechi",
      "ja": "熊野古道 中辺路",
      "hashtag": "kumanokodo"
    }
  },
  "places": {
    "paris": {
      "zh": "巴黎 街景 漫步",
      "en": "Paris walking tour",
      "hashtag": "paris"
    }
  }
}
```

字段与选择规则（**按平台受众 + 目标国家，而不是 UI 语言**，更符合「看当地景色」）：

- 国内平台（小红书 / 抖音 / 哔哩哔哩）：使用 `zh`；`zh_Hant` 用户同样用 `zh`（中文内容互通）。
- 海外平台（Instagram / TikTok / YouTube）：目标国家为日本且配置了 `ja` 时用 `ja`，否则用 `en`。
- `hashtag`：Instagram / TikTok 话题使用；单 token、无空格；手工选择该地点在 Instagram 上内容更丰富的话题（中文、拼音或英文均可，URL 编码处理）；缺失时由 `englishName` 生成 slug，再缺失用 `id`。
- 条目缺失时：中文回退 `Route.name` / `RoamPlace.name`，英文回退 `englishName`，日文回退 `en`。
- 覆盖要求：当前全部路线与漫游地点（2026-12-29 实测 54 条路线、3 个地点；测量命令：`node -e "const r=require('./focustrail_flutter/assets/data/routes.json'); console.log(r.length)"` 与 `places.json` 同法）逐条手工配置；单测断言全覆盖，防止新增路线漏配。

## 5. 技术方案与分层

### 5.1 依赖

- 新增 `url_launcher: ^6.3.3`（2026-12-27 查 pub.dev：要求 Dart `^3.11.0`、Flutter `>=3.41.0`，与项目固定 Flutter 3.47.9 / Dart 3.13.7 兼容）。
- 不引入 `deeplink_x`（见 §6 调研结论）。

### 5.2 文件清单

| 文件 | 职责 |
|---|---|
| `lib/domain/models/social_platform.dart` | `SocialPlatform` 枚举 + 元数据（id、scheme 模板、web/universal link 模板、关键词类型、地区倾向、启动策略） |
| `lib/domain/models/social_keywords.dart` | `SocialKeywordSet` 模型与 JSON 解析（纯 Dart） |
| `lib/domain/services/social_link_builder.dart` | 纯函数：关键词选择、App/Web URI 构造、按 `countryCode` 排序、hashtag 清洗、URL 编码 |
| `lib/shared/social/social_launcher.dart` | `url_launcher` 薄封装：按平台策略执行 App/Universal Link → Web → 失败结果枚举；可注入 launcher 便于测试 |
| `lib/shared/social/social_keywords_loader.dart` | `rootBundle` 加载 `social_keywords.json` + 内存缓存；加载失败回退空表（走名称回退） |
| `lib/features/explore/ui/widgets/social_scenery_button.dart` | 入口按钮（路线详情 / 漫游卡共用） |
| `lib/features/explore/ui/widgets/social_scenery_sheet.dart` | 平台面板 + 点击跳转 + 底部复制关键词 + 失败 toast |
| 修改 `route_detail_scroll_content.dart` | 插入路线详情入口 |
| 修改 `roam_place_sheet.dart` | 插入漫游卡入口 |
| 修改 `pubspec.yaml` | 新增 `url_launcher` |
| 修改 `android/app/src/main/AndroidManifest.xml` | `<queries>` 声明 scheme 与 https VIEW |
| 修改 `ios/Runner/Info.plist` | `LSApplicationQueriesSchemes` 声明 scheme |
| 修改 `lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb` | 新增文案 key；随后 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n` |

分层合规：`domain` 保持零 Flutter 依赖；`shared/social` 只依赖 `core` / `domain`；`features/explore` 只 import `core` / `domain` / `shared` / `l10n/generated`，不直接碰 `data/`。

### 5.3 平台配置

- Android（`<queries>`）：为 `snssdk1128`、`snssdk1233`、`xhsdiscover`、`bilibili`、`instagram`、`tiktok`、`vnd.youtube`、`youtube` 各声明一个 `VIEW` intent，并保留 `https` VIEW intent 作为 web 兜底。
- iOS（`LSApplicationQueriesSchemes`）：声明上述 scheme（不含 `https`）。
- 说明：缺少声明时 `canLaunchUrl` 会返回 false，行为会安全地退到 Web 兜底，但无法唤起 App；因此声明必须随 B2 一起提交。iOS 白名单上限 50 条，本方案 8 条无压力。
- 无新增系统权限；不涉及隐私弹窗。

### 5.4 文案 key（草案）

- `exploreSceneryButton`：看实景 / See it live / 実景を見る / 看實景
- `exploreScenerySheetTitle`：看看当地实景
- `exploreScenerySheetSubtitle`：带目标名与关键词的说明
- `exploreScenerySearchHint(keyword)`：搜索“{keyword}”
- `exploreSceneryHashtagHint(tag)`：话题 #{tag}
- `exploreSceneryCopyAction`：复制关键词
- `exploreSceneryKeywordCopied`：已复制关键词
- `exploreSceneryLaunchFailed`：已复制关键词，可粘贴到 App 搜索
- 平台名：Instagram / TikTok / YouTube 保持品牌名；小红书 / 抖音 / 哔哩哔哩 在英文/日文下可保留中文品牌名或按语言本地化（执行时按现有 ARB 风格统一）。

## 6. 开源项目与资料调研

| 项目 / 资料 | 结论 |
|---|---|
| [DeepLinkX/DeeplinkX](https://github.com/DeepLinkX/DeeplinkX)（pub `deeplink_x`） | Flutter 类型安全外跳库，42 个 App、支持 web/store 兜底与配置生成。但 2.2.0 要求 Dart `^3.14.0` / Flutter `>=3.50.0`，与项目固定 Flutter 3.47.9 / Dart 3.13.7 **不兼容**；且覆盖平台不含小红书、抖音、B站，Instagram/TikTok 也只有 profile/tag/video，没有搜索。**不引入**，借鉴其「App → store/web 兜底 + 结果枚举」的设计。 |
| [flutter/packages url_launcher](https://pub.dev/packages/url_launcher) | Flutter 官方维护，支持 `LaunchMode.externalApplication` 与 Web 新标签页，6.3.3 与当前 SDK 兼容。**采用**。 |
| [tofrankie/url-scheme-collection](https://github.com/tofrankie/url-scheme-collection) | 国内 App scheme 合集（小红书搜索结果、抖音搜索等），作为协议参考。 |
| [WengYuehTing/url-scheme-collection](https://github.com/WengYuehTing/url-scheme-collection) | 应用内搜索 scheme 表（小红书/B站等），作为协议参考。 |
| [Oct1a/TikTok-Scheme](https://github.com/Oct1a/TikTok-Scheme) | 抖音/TikTok scheme 合集；TikTok 国际版 `snssdk1233` 与 iOS `aweme` 差异说明。 |
| [crasowas/scheme_go](https://github.com/crasowas/scheme_go) | 国内 App scheme 唤起参考。 |
| [JamesHopbourn/Apple-Automation URL Scheme Collect](https://github.com/JamesHopbourn/Apple-Automation/blob/master/URL%20Scheme%20Collect.md) | iOS 含参数 scheme 合集（B站搜索、小红书搜索等）。 |
| [Loggy/instagram-deeplink](https://github.com/Loggy/instagram-deeplink) | Instagram 网页链接 ↔ `instagram://` 深链映射参考。 |
| [小红书官方 Deeplink 文档](https://pages.xiaohongshu.com/activity/deeplink) | 官方列出搜索结果页 `xhsdiscover://search/result`（4.14+）。 |
| [Meta 官方 Instagram Universal Links](https://developers.facebook.com/documentation/instagram-platform/sharing-to-feed) | 官方确认 `https://www.instagram.com/explore/tags/{tag_name}` 会唤起 Instagram App 并加载话题页。 |
| [YouTube Universal Links 官方说明](https://support.google.com/youtube/answer/7174035?hl=en) | 官方说明任意 youtube.com 链接在 iOS 会打开 YouTube App。 |
| [TikTok Ads Deeplink 格式说明](https://ads.tiktok.com/resources/help/article/list-of-supported-deeplink-formats) | 官方只说明支持 Universal Links / App Links / Scheme，未公开搜索深链格式。 |
| [TikTok URL Scheme 汇总（DSLink）](https://dslink.me/url-schemes/tiktok-url-scheme.html) | 说明 TikTok scheme 非官方、易变，必须保留 web 兜底。 |

**结论**：不引入第三方跳转插件，采用 `url_launcher` + 自建薄封装（约 200 行纯 Dart/Flutter 代码），覆盖 6 个平台、可单测、可注入 mock，并统一处理 App → Web → 复制关键词三级降级。

## 7. 分批执行计划

每批独立提交、独立验收、可单独回滚。

### B1：关键词数据 + 领域层（纯 Dart）

- 新增 `assets/data/social_keywords.json`，为全部路线与漫游地点配置 `zh` / `en` / `hashtag`（日本路线补 `ja`）。
- 新增 `social_platform.dart`、`social_keywords.dart`、`social_link_builder.dart`。
- 单测：URI 构造与编码（中文、空格、特殊字符）、地区排序、平台受众关键词选择、hashtag 清洗、关键词资产全覆盖校验。
- 验收：`node tool/run_gates.mjs --changed` 通过；`dart run tool/check_layers.dart` 通过。
- 预估：0.5 人日。

### B2：启动器 + 平台配置

- `pubspec.yaml` 加 `url_launcher: ^6.3.3` 并 `flutter pub get`。
- 新增 `social_launcher.dart`（按平台策略执行 App/Universal Link → Web → 失败枚举，可注入 launcher）与 `social_keywords_loader.dart`。
- Android `<queries>` 与 iOS `LSApplicationQueriesSchemes` 声明。
- 单测：App 成功、App 失败降级 Web、Web 失败、Web 平台跳过 App 深链、Universal Link 平台直接走 HTTPS。
- 验收：`--changed` 通过；Android/iOS 构建配置无报错（本机不跑构建时由 CI/真机兜底）。
- 预估：0.5 人日。

### B3：UI 入口 + 平台面板 + i18n

- 新增 `social_scenery_button.dart`、`social_scenery_sheet.dart`。
- 接入 `RouteDetailScrollContent` 与 `RoamPlaceSheet`。
- 4 份 ARB 新增 key → `dart run tool/i18n.dart pseudo` → `flutter gen-l10n`。
- Widget 测试：入口按钮打开面板、平台顺序（国内/海外）、点击调用 launcher、底部复制关键词、失败 toast；更新受影响的 `roam_place_sheet_test.dart`。
- 验收：`node tool/run_gates.mjs --changed`；如 golden 受影响，按 `docs/testing.md` 政策确认后更新基准。
- 预估：0.5–1 人日。

### B4：真机验证 + 文档收口

- 按 §9 清单在 Android / iOS 真机逐平台验证；Web 端验证新标签页；根据真机结果确定 TikTok 主路径与 YouTube Android 是否需要前置 scheme。
- 更新 `docs/architecture.md`（shared/social 模块）、`docs/contracts/data-schema.md`（新增 Flutter 专用资产）、`focustrail_flutter/lib/features/explore/README.md`、`docs/README.md` 索引；新增 ADR-0014（社交平台外跳采用 url_launcher + 自建薄封装）。
- 验收：`node tool/run_gates.mjs --skip-builds`、`node tools/check_web_data.mjs`、`node tools/check_docs_links.mjs` 全绿。
- 预估：0.5–1 人日（取决于真机可用性）。

**总预估**：2–3 人日；纯编码（B1–B3）约 1.5–2 人日，真机验证与文档收口 0.5–1 人日。

## 8. 验收标准

1. 路线详情页与漫游城市卡都能看到「看实景」入口，点击弹出平台面板。
2. 面板平台顺序随目标 `countryCode` 变化：国内目标国内平台在前，海外目标海外平台在前。
3. 已安装对应 App 时，点击平台能跳到该 App 的搜索结果页（Instagram 为话题页）；未安装时自动打开对应 Web 搜索页。
4. Web 构建下点击直接在新标签页打开 Web 搜索页。
5. App 与 Web 都失败时，关键词进入剪贴板并出现 toast 提示；面板底部始终可手动复制关键词。
6. 新增文案在 zh / en / ja / zh_Hant 四语言完整，伪语言生成物同步。
7. `tools/check_web_data.mjs` 保持通过（未改 `routes.json` / `places.json`）。
8. 领域层单测覆盖 URI 构造、排序、关键词选择、回退与关键词全覆盖。

## 9. 真机验证清单

| 场景 | Android | iOS | Web |
|---|---|---|---|
| 小红书：已安装 → 搜索结果页 | ☐ | ☐ | — |
| 抖音：已安装 → 搜索结果页 | ☐ | ☐ | — |
| 哔哩哔哩：已安装 → 搜索结果页 | ☐ | ☐ | — |
| Instagram：已安装 → 话题页 | ☐ | ☐ | — |
| TikTok：已安装 → 搜索结果页（记录实际落点） | ☐ | ☐ | — |
| YouTube：已安装 → 搜索结果页 | ☐ | ☐ | — |
| 未安装 App → 自动打开 Web 搜索页 | ☐ | ☐ | — |
| 断网/跳转失败 → 复制关键词 + toast | ☐ | ☐ | ☐ |
| 面板底部「复制关键词」可用 | ☐ | ☐ | ☐ |
| Web 端 → 新标签页打开搜索页 | — | — | ☐ |
| 国内路线排序 / 海外路线排序 | ☐ | ☐ | ☐ |

## 10. 能否保证「完美跳转」？

**不能保证 100% 完美**，原因：

1. 除 Instagram / YouTube 的官方 Universal Link、小红书的官方 Deeplink 文档外，抖音、B站、TikTok 的搜索深链属于社区实测的非官方协议，平台更新可能失效。
2. `launchUrl` 返回成功只代表系统接受了跳转，不代表一定落在「搜索结果页」；App 可能打开首页或只打开搜索框（尤其 TikTok）。
3. Instagram 没有公开的搜索深链，只能到话题页。
4. 设备、系统版本、App 版本、地区版本（国内版 vs 国际版）都会影响实际落点。

**可以保证**：

1. **永不卡死**：App 失败 → 网页搜索 → 复制关键词 + toast；面板底部始终有「复制关键词」。
2. **高成功率**：官方/高置信度路径优先；真机矩阵逐项验证；scheme 表集中在一处，某个平台失效时改一行即可发版修复。
3. **体验分层**：Instagram / YouTube（官方 Universal Link）和小红书（官方 deeplink）接近「完美」；抖音 / B站较高；TikTok 最不确定，可能落到搜索页而非结果页。

如果要求 TikTok 也 100% 直达结果页，需要后端调用第三方分享链接 API 生成 `tiktok.com/t/...` 短链（有成本、ToS 与稳定性风险），不建议 v1 引入，可作为后续增强。

## 11. 风险与缓解

| 风险 | 影响 | 缓解 |
|---|---|---|
| App scheme 非官方、随版本失效 | 点击后无法唤起 App 或落到首页 | 每个平台都有 HTTPS 兜底；失败再降级复制关键词；真机清单逐项验证；scheme 表集中配置 |
| Instagram 无搜索深链 | 只能到话题页，内容可能较少 | 手工配置高质量 hashtag；面板文案明确显示「话题 #xxx」 |
| TikTok scheme 不稳定 | 唤起失败或落到搜索页 | 真机对比 scheme 与 HTTPS Universal Link 后定主路径；失败自动降级 Web |
| Android 11+ 包可见性 / iOS 查询白名单缺失 | `canLaunchUrl` 恒 false，只走 Web | B2 同步声明 `<queries>` 与 `LSApplicationQueriesSchemes` |
| 国内网络无法访问 Instagram/TikTok/YouTube | 海外平台打不开 | 按地区排序把可用平台放前面；仍保留全部平台（用户已确认） |
| 品牌图标/商标 | 许可与审核风险 | 不使用第三方品牌图标资产，用品牌色徽标 + 首字/通用图标 |
| 新增路线漏配关键词 | 回退到路线名，质量下降 | 单测断言关键词资产覆盖全部路线与地点 |
| 改动影响既有 golden | CI golden 失败 | B3 跑 `--changed`，按 `docs/testing.md` 政策确认后更新基准 |

## 12. 后续可扩展

- 快手、微博等更多国内平台（复用同一平台表与面板）。
- 户外平台深链：AllTrails、Komoot、Wikiloc（按路线名/坐标搜索）。
- 用户自定义关键词或收藏平台偏好（需持久化，涉及 data 层与 web 同步，另立批次）。
- 面板内展示平台可用状态（已安装/未安装）与最近使用排序。

## 13. 执行记录（2026-12-27）

- B1：新增 `assets/data/social_keywords.json`（全部路线 + 3 个漫游地点，日本路线/京都含 `ja`）、`domain/models/social_platform.dart`、`domain/models/social_keywords.dart`、`domain/services/social_link_builder.dart`；单测 `test/domain/social_link_builder_test.dart`。
- B2：`pubspec.yaml` 新增 `url_launcher ^6.3.3`；新增 `shared/social/social_launcher.dart`、`shared/social/social_keywords_loader.dart`；Android `<queries>` 与 iOS `LSApplicationQueriesSchemes` 已声明；单测 `test/shared/social_launcher_test.dart`。
- B3：新增 `features/explore/ui/widgets/social_scenery_button.dart`、`social_scenery_sheet.dart`、`controller/social_keywords_provider.dart`；接入 `route_detail_scroll_content.dart` 与 `roam_place_sheet.dart`；4 份 ARB + 伪语言 + `gen-l10n` 已更新；Widget 测试 `test/features/explore/social_scenery_sheet_test.dart`。
- B4：已更新 `docs/architecture.md`、`docs/contracts/data-schema.md`、`docs/contracts/web-data-sync.md`、`focustrail_flutter/lib/features/explore/README.md`、`focustrail_flutter/lib/shared/README.md`、`docs/decisions/0014-social-scenery-deeplink.md` 与索引；真机验证清单（§9）待执行。
- 本地已跑：新增 3 个测试文件（29 项）通过；`roam_place_sheet_test` / `explore_roam_flow_test` / `explore_flow_test`（5 项）通过；`dart run tool/check_layers.dart` 通过；`node tools/check_docs_links.mjs` 通过。其余全量门禁交给 GitHub Actions。
