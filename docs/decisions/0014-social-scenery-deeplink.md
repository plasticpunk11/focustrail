# ADR-0014：社交平台实景跳转采用 url_launcher + 自建薄封装

- 状态：已接受
- 日期：2026-12-27
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md)、[social-scenery-jump-execution-plan.md](../social-scenery-jump-execution-plan.md)、[contracts/data-schema.md](../contracts/data-schema.md)

## 背景

路线详情页与漫游城市卡需要「看实景」入口：一键带着路线/城市关键词跳到社交平台搜索结果页（App 优先，失败降级网页）。目标平台为海外 Instagram、TikTok、YouTube 与国内抖音、小红书、哔哩哔哩。第三方 App 的 URL Scheme 多数没有官方稳定契约，且各平台对搜索/话题的深链支持差异大；项目固定 Flutter 3.47.9 / Dart 3.13.7，不能随意引入要求更高 SDK 的插件。

## 决策

采用 `url_launcher ^6.3.3` + 自建薄封装，不引入第三方跳转插件：

- 领域层纯 Dart：`domain/models/social_platform.dart`（平台元数据）、`domain/models/social_keywords.dart`（关键词模型）、`domain/services/social_link_builder.dart`（关键词选择、URI 构造、地区排序、hashtag 清洗）。
- 共享层：`shared/social/social_launcher.dart` 按平台策略执行 `schemeThenWeb` 或 `universalLink`，统一返回 `opened/failed`，可注入 mock；`shared/social/social_keywords_loader.dart` 加载 Flutter 专用 `assets/data/social_keywords.json`，失败回退空表。
- 平台策略：Instagram / YouTube 使用官方 HTTPS Universal Link（已安装则唤起 App，未安装则网页）；小红书 / 抖音 / 哔哩哔哩 / TikTok 先尝试 App scheme，失败或不可用则打开 HTTPS 搜索页；全部失败时复制关键词并 toast。
- 关键词按平台受众 + 目标国家选择（国内平台中文；海外平台日本路线用 `ja`，其余用 `en`），不跟随 UI 语言；Instagram 使用手工配置的话题标签。
- 不修改 `routes.json` / `places.json`，关键词放 Flutter 专用资产，避免触发 web 数据同步；不新增系统权限；品牌图标用品牌色徽标而非第三方图标资产。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| DeepLinkX / `deeplink_x` | 类型安全、42 个 App、web/store 兜底 | 2.2.0 要求 Dart `^3.14.0` / Flutter `>=3.50.0`，与项目固定 SDK 不兼容；不含小红书/抖音/B站，Instagram/TikTok 无搜索 | 不兼容且覆盖不足 |
| 直接调用 `launchUrl` 散落各 UI | 实现最快 | 无统一降级、难测试、scheme 表分散 | 违反分层与可维护性 |
| 后端生成 TikTok 搜索短链 | 可能直达结果页 | 需第三方 API、成本、ToS 与稳定性风险 | v1 不引入，列为后续增强 |
| 内嵌 WebView 展示平台搜索 | 不离开 App | 平台反爬/登录墙/合规风险，体验差 | 不做 |

## 后果

- 正面：6 个平台统一入口与降级；领域层可单测；scheme 表集中一处，平台变更时改一行即可发版修复；Web 端直接开新标签页。
- 负面/代价：抖音/B站/TikTok 的搜索深链属社区实测协议，可能随 App 版本失效；Instagram 无搜索深链只能到话题页；TikTok 可能落到搜索页而非结果页；真机落点需人工验证。
- 后续动作：按执行计划 §9 真机验证清单逐项确认；若 TikTok 需 100% 直达结果页，再评估后端短链方案。
- 验证方式：`flutter test test/domain/social_link_builder_test.dart test/shared/social_launcher_test.dart test/features/explore/social_scenery_sheet_test.dart`、`dart run tool/check_layers.dart`、`node tools/check_web_data.mjs`、`node tools/check_docs_links.mjs`。

## 状态变更记录

| 日期 | 变更 | 说明 |
|---|---|---|
| 2026-12-27 | 创建 | 社交平台实景跳转方案定稿并实现 |
