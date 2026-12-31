# Third-party notices

> 本文件登记 FocusTrail 直接依赖与随包分发的第三方资产（字体、音频、地图数据、图标）。
> 版本以 `pubspec.lock` / `package-lock.json` 为准；新增直接依赖或资产时同步更新本文件，并运行 `node tools/check_licenses.mjs`（CI 已接入）。
> 间接依赖（传递依赖）的许可证随各自包分发，完整清单可通过 `flutter pub deps` / `npm ls` 查看。

## 1. Flutter 运行时依赖（`focustrail_flutter/pubspec.yaml`）

| 包 | 锁定版本 | 许可证 | 版权 / 来源 |
|---|---|---|---|
| `flutter` / `flutter_localizations` | SDK 3.47.9 | BSD-3-Clause | Copyright 2014 The Flutter Authors（https://flutter.dev） |
| `cupertino_icons` | 1.0.9 | MIT | Copyright (c) 2016 Vladimir Kharlampidi |
| `flutter_riverpod` | 2.6.1 | MIT | Copyright (c) 2020 Remi Rousselet |
| `go_router` | 17.5.0 | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| `maplibre_gl` | 0.28.1 | BSD-3-Clause | Copyright (c) 2023 MapLibre contributors；fork 自 flutter-mapbox-gl（Copyright (c) 2021 m0nac0 / 2018 Mapbox） |
| `intl` | 0.20.3 | BSD-3-Clause | Copyright 2013, the Dart project authors |
| `timezone` | 0.9.4 | BSD-2-Clause | Copyright (c) 2014, timezone project authors |
| `collection` | 1.19.1 | BSD-3-Clause | Copyright 2015, the Dart project authors |
| `characters` | 1.4.1 | BSD-3-Clause | Copyright 2019, the Dart project authors |
| `drift` | 2.29.0 | MIT | Copyright (c) 2021 Simon Binder |
| `sqlite3_flutter_libs` | 0.5.39 | MIT | Copyright (c) 2020 Simon Binder |
| `path_provider` | 2.1.6 | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| `path` | 1.9.1 | BSD-3-Clause | Copyright 2014, the Dart project authors |
| `permission_handler` | 11.4.0 | MIT | Copyright (c) 2018 Baseflow |
| `flutter_local_notifications` | 17.2.4 | BSD-3-Clause | Copyright 2018 Michael Bui |
| `wakelock_plus` | 1.7.0 | BSD-3-Clause | Copyright (c) 2020-2023 creativecreatorormaybenot |
| `share_plus` | 13.3.1 | BSD-3-Clause | Copyright 2017, the Flutter project authors |
| `gal` | 3.0.1 | BSD-3-Clause | Copyright (c) 2023 Midori Design Studio by @natsuk4ze |
| `flutter_soloud` | 4.1.7 | MIT | Copyright (c) 2024 The flutter_soloud Authors |
| `shadcn_ui` | 0.61.2 | MIT | Copyright (c) 2023 Alexandru Mariuti（nank1ro） |
| `kubai_icons` | 0.35.2 | MIT（图标与 Flutter 包）；线条图标名部分沿用 Lucide（ISC）/ Feather（MIT），包内附 `THIRD-PARTY-NOTICES.txt` | Copyright (c) 2026 Kubai087 and the Kubai Icons contributors；https://icons.kubai.design |
| `material_ui` | 1.13.0 | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| `flutter_scene` | 0.25.1 | MIT | Copyright (c) 2023 Brandon DeRosier（https://pub.dev/packages/flutter_scene） |
| `vector_math` | 2.4.4 | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| `hooks` | 2.2.0 | BSD-3-Clause | Copyright 2025, the Dart project authors |

> 图标迁移说明（2026-12-28，见 [ADR-0013](../docs/decisions/0013-kubai-icons-migration.md)）：业务代码已移除 `lucide_icons_flutter` 与 `flutter_svg` 直接依赖及 `assets/icons/tabbar/` 5 个 SVG；`pubspec.lock` 中仍可能作为 `shadcn_ui` 的**传递依赖**出现，其 MIT / Lucide ISC 许可随各自包分发。开发期安装的 `kubai-icons` 官方 skill 为 Kubai Icons License（source-available），仅本地用于图标绘制/自检，不随应用分发。`kubai_icons` 包本身与图标定义均为 MIT，不得把官方 style engine / skill 作为通用图标库再发布。
| `flutter_timezone` | 5.1.1 | Apache-2.0 | flutter_timezone contributors |
| `sensors_plus` | 7.1.1 | BSD-3-Clause | Copyright 2017 The Chromium Authors |

> 开发依赖（`analyzer`、`flutter_lints`、`mocktail`、`drift_dev`、`build_runner`、`sqlite3`、`flutter_native_splash`、`integration_test`）仅参与构建/测试，不随应用分发。

## 2. web（`web/package.json`）

| 包 | 版本 | 许可证 | 来源 |
|---|---|---|---|
| `next` | 16.5.0 | MIT | Vercel |
| `react` / `react-dom` | 19.3.1 | MIT | Meta |
| `zustand` | 5.1.0 | MIT | pmndrs |
| `maplibre-gl` | 6.21.0 | BSD-3-Clause | MapLibre |
| `typescript`（dev） | ^5.7.0 | Apache-2.0 | Microsoft |
| `puppeteer-core`（dev） | ^26.0.0 | Apache-2.0 | Chrome DevTools |
| `wrangler`（dev） | ^4.0.0 | MIT / Apache-2.0 | Cloudflare |
| `@types/node` / `@types/react` / `@types/react-dom`（dev） | ^22 / ^19 | MIT | DefinitelyTyped |

## 3. server/route_proxy（`server/route_proxy/package.json`）

| 包 | 版本 | 许可证 | 来源 |
|---|---|---|---|
| `@cloudflare/workers-types`（dev） | ^4.20251101.0 | BSD-3-Clause / MIT | Cloudflare |
| `typescript`（dev） | ^5.7.0 | Apache-2.0 | Microsoft |
| `wrangler`（dev） | ^4.0.0 | MIT / Apache-2.0 | Cloudflare |
| `@types/node`（dev） | ^22.10.0 | MIT | DefinitelyTyped |

## 4. 字体（SIL Open Font License 1.1）

- `focustrail_flutter/assets/fonts/`：JetBrainsMono、NotoSansSC（覆盖 Noto Sans JP/TC 子集）、NotoSerifSC（覆盖 Noto Serif JP/TC 子集）、PlayfairDisplay、PlusJakartaSans；许可证全文见同目录 `OFL-*.txt`。
- `focustrail_flutter/assets/journal/fonts/`：NotoSerifSC（Copyright 2012 Google Inc.）、MaShanZheng（Copyright 2018 The Ma Shan Zheng Project Authors）、ZCOOLKuaiLe（Copyright 2018 The ZCOOL KuaiLe Project Authors）、ZCOOLXiaoWei（Copyright 2018 The ZCOOL XiaoWei Project Authors）；许可证全文见同目录 `OFL-*.txt`。

## 5. 音频素材

本项目的环境音与铃音素材来自以下开源项目，遵循其各自许可证（逐文件记录见 `assets/audio/CREDITS.md`）：

### Blanket

- 仓库：`rafaelmardojai/blanket`
- 用途：wind / stream / campfire / rain / birds / snowwind / crickets 循环环境音
- 素材许可：逐条见 Blanket `SOUNDS_LICENSING.md`（CC0 / Public Domain / CC BY）
- 其中 **Rain**（alex36917）、**Storm**（Digifish music）为 CC BY，需署名；编辑者 Porrumentzio（来源 freesound）

### Moodist

- 仓库：`remvze/moodist`（MIT License）
- 用途：footsteps / leaves 环境音，milestone / completion 铃音
- 素材许可：项目声明为 Pixabay Content License 或 CC0（可商用）

> 已完成统一转 OGG（q5）与响度归一（−23 LUFS）；循环接缝试听检查待做。

## 6. 地图与地球数据

- 矢量瓦片：OpenFreeMap（OpenMapTiles schema）· 数据来自 OpenStreetMap contributors（ODbL）。
- 地形/浮雕：Natural Earth II（CC0）。
- 地球纹理/星场/国界：见 `assets/globe/ATTRIBUTION.md`。
- 路线与叙事内容：项目自有整理；封面图来源与署名见 `web/lib/credits.ts` 与 `assets/` 内说明。

以上依赖与资产仅作为第三方库/素材引入，本项目未修改其源码（除按许可证允许的格式转换/压缩外）。
