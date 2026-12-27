# 配置与环境变量清单

> 基线：`1a341fa`（2026-12-25）；B10c 整理。仓库无 `.env` 文件、无明文密钥；密钥走 CI Secret / Worker Secret。
> 相关：[AGENTS.md](../AGENTS.md)、[contracts/route-proxy-api.md](contracts/route-proxy-api.md)、[runbook-release-rollback.md](runbook-release-rollback.md)。

## 1. Flutter 编译期开关（`--dart-define`）

| 变量 | 类型 | 默认 | 用途 | 位置 |
|---|---|---|---|---|
| `I18N_PSEUDO` | bool | `false` | 伪语言（zh_XA）构建，便于溢出巡检 | `lib/core/l10n/app_locale.dart` |
| `A7_PROBE` | bool | `false` | 地球 A7 探针 | `lib/features/explore/globe/a7_probe_web.dart` |
| `EXPLORE_CINEMATIC_V1` | bool | `true` | 探索页电影感 3D 地球；`false` 退回纯 2D 平面 | `lib/features/explore/globe/explore_map_shell.dart` |
| `ROAM_MODE_ENABLED` | bool | `true` | 漫游模式入口开关；`false` 隐藏探索页 2D 漫游地点高亮与搜索面板「漫游地点」分区 | `lib/domain/support/roam_policy.dart` |
| `MAP_STYLE_FAMILY` | String | `storybook` | 底图家族；`gomap` 回退 GoMap 家族 | `lib/shared/map/style_registry.dart` |
| `IAP_ENABLED` | bool | `false` | 付费路径开关；`false` = 明确免费策略（全部路线免费、隐藏购买/恢复入口，ADR-0011）；`true` 恢复商店 demo/付费判定 | `lib/domain/support/billing_policy.dart` |
| `FLUTTER_BUILD_NAME` | String | `dev` | 设置导出里的 `appVersion`（Flutter 构建自动注入） | `lib/features/settings/controller/settings_controller.dart` |
| `JOURNAL_PREVIEW` | bool | `false` | 手动截图工具门控（`manual` tag） | `test/features/journal/journal_visual_preview_test.dart` |
| `JOURNAL_SCREEN_PREVIEW` | bool | `false` | 手动截图工具门控（`manual` tag） | `test/features/journal/journal_screen_preview_test.dart` |
| `JOURNAL_EVIDENCE` | bool | `false` | 手动证据抓取门控（`manual` tag） | `test/features/journal/journal_evidence_capture_test.dart` |

用法示例：`flutter run -d chrome --dart-define=I18N_PSEUDO=true`；手动测试 `flutter test --tags manual --dart-define=JOURNAL_PREVIEW=true`。

## 2. 工具链环境变量

| 变量 | 默认 | 用途 |
|---|---|---|
| `FOCUSTRAIL_FLUTTER_SDK` | 未设置时回退 PATH 上的 flutter/dart（Windows 本机脚本默认 `D:/flutter-3.47.9`） | 固定 Flutter 3.47.9 SDK 根目录（`tool/use-flutter.*`、`tool/run_gates.mjs`，跨平台） |
| `FLUTTER_BIN` / `DART_BIN` | 由 SDK 推导 | 显式覆盖 flutter/dart 可执行文件（仍受版本预检约束） |

## 3. route_proxy（Cloudflare Worker）

| 变量 | 位置 | 默认 | 说明 |
|---|---|---|---|
| `FEATURE_ENABLED` | `server/route_proxy/wrangler.toml` `[vars]` | **`"false"`**（B10a 止损） | `"false"` 时 `/v1/*` 返回 503 `feature_disabled`；`/health` 仍可访问 |
| `ALLOWED_ORIGINS` | `wrangler.toml` `[vars]` | `https://focustrail-web.pages.dev`（+ 本地 localhost 预览） | CORS 白名单，逗号分隔 |
| `RATE_LIMIT_PER_MINUTE` | `wrangler.toml` `[vars]` | `30` | 单 IP 每分钟请求上限（单 isolate 内存限流） |
| `ORS_API_KEY` | Worker Secret（`npx wrangler secret put ORS_API_KEY`） | 无 | 上游 ORS/Pelias 密钥，不进仓库、不进日志 |

本地开发：`cd server/route_proxy && npx wrangler dev`（无需 Cloudflare 凭据）；测试：`npm test`。

## 4. web（Next.js / Cloudflare Pages）

| 变量 | 默认 | 用途 |
|---|---|---|
| `NEXT_PUBLIC_TRACK_ENDPOINT` | `/api/track` | 埋点接收端点 |
| `NEXT_PUBLIC_CF_ANALYTICS_TOKEN` | 未设置 | Cloudflare Web Analytics token（`web/app/layout.tsx`） |
| `TRACK_ALLOWED_ORIGINS` | 站点源 + `http://localhost:3000` / `http://localhost:4173` | `/api/track` CORS 白名单（逗号分隔，`web/functions/api/track.js`；B11c 埋点字段白名单、不记原始 UA/自由文本） |

部署：`cd web && npm run deploy`（`wrangler pages deploy out --project-name focustrail-web`，手动）。安全响应头（CSP / HSTS / X-Frame-Options 等）在 `web/public/_headers`，构建时复制到 `out/_headers`；测试：`cd web && npm test`。

## 5. CI Secret（GitHub Actions）

| Secret | 用途 | 状态 |
|---|---|---|
| `ANDROID_KEYSTORE_BASE64` | Android release keystore（base64，`release.yml` 解码到 `android/app/release.keystore`） | B9b 已接入；未配置时 release 构建回退 debug 签名并告警 |
| `ANDROID_KEYSTORE_PASSWORD` | keystore 密码 | B9b 已接入 |
| `ANDROID_KEY_ALIAS` | key alias | B9b 已接入 |
| `ANDROID_KEY_PASSWORD` | key 密码 | B9b 已接入 |

> 本地签名也可用 `android/key.properties`（已 gitignore，字段 `storeFile` / `storePassword` / `keyAlias` / `keyPassword`）；iOS 签名在 Xcode 配置，步骤见 [runbook-release-rollback.md](runbook-release-rollback.md) §3.1。

> 密钥只存 GitHub Secrets / Cloudflare Secret，不写进仓库或日志；泄露时轮换（见 [runbook-release-rollback.md](runbook-release-rollback.md)）。

## 6. 本地工具脚本环境变量

`tools/` 下一次性/按需脚本（地球烘焙、对拍、截图）可能读取 `HTTP_PROXY`/`HTTPS_PROXY`、`BOX_AGENT_PYTHON` 等本机变量；以各脚本头部注释为准，不构成应用运行配置。
