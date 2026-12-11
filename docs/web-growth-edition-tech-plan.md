# FocusTrail Web 引流版 · 技术方案（v1.1）

> **v1.1（定稿）**：新增「官网 / 软件分层」——官网（宣传 + SEO）与真正的 Web App 彻底分开，软件统一收进 `/app/*` 并套独立应用外壳。完整规格见 **§18**，§0 / §2 / §7 / §11 / §12 / §17 已同步。
> **v1.0（定稿）**：5 项产品决策已拍板 —— ① V1 暂不做转化归因（只看下载点击）② 微信内自定义分享后置 ③ 仅服务海外/港澳台（大陆后置）④ 资源前置（字体/图片/OG 脚本）接受 ⑤ 仅做浅色主题。文档据此定稿，待另开对话窗口按 §12 的 P0 执行。
> 历史：v0.3 将部署定为 Cloudflare Pages（Next.js 纯静态导出）+ CDN 并附官方依据；v0.2→v0.3 以「专家查漏」补齐字体自托管、境外依赖缓存、墙钟计时、WebGL 降级、视觉回归、合规等，带 ★ 为专家补充项。

---

## 0. 一句话结论

**Flutter App 不动（完整产品）；另起 `web/` 一套 React + Next.js（`output:'export'` 纯静态导出）→ Cloudflare Pages + CDN。V1 只「完整复刻」探索(explore)+专注(focus_session·单人)+结算(settlement) 三模块 + 一个 Web 专属营销落地页；其余整块不做、引导下载。真 3D 复用 focus_map.html 的 MapLibre GL JS。**V1 仅服务海外/港澳台、仅做浅色主题**；先跑通闭环验证下载转化，再按 ROI 扩展。**
>
> **官网与软件分层（v1.1）**：`/` 与 `/routes/[id]` 属官网（宣传 + SEO，官网壳）；探索 / 专注 / 结算全部收进 `/app/*`（应用壳，工具化界面），两边外壳与页面排版互不复用。详见 §18。

---

## 1. 背景与目标（第一性原理）

### 现状（已核实）
- 无可上线独立 Web 产品：Flutter Web 真 3D 走空桩只能伪 3D、首屏大、SEO 弱；`design-demo/index.html` 是 2938 行多手机框静态设计原型（视觉真源）；`src/` 空废弃。

### 目标函数
让未装 App 的人以最低成本（点击即开、秒开、免下载）体验核心差异化价值（真 3D 徒步专注）→ 种草 → 下载 App。第一优先级：① 首屏速度 ② SEO/分享 ③ 核心亮点体验 ④ 维护成本可控。

### 非目标（V1）
账号、云端同步后端、PWA、以及 explore/focus/settlement 之外的所有功能模块。

---

## 2. 功能范围与原则

### 两条硬原则（用户拍板）
1. **页面必须与 App 一致**（视觉/交互/文案逐屏对拍）。
2. **单个功能要么不做，要么做完整**（不交付阉割版）。

### 官网 / 软件分层（v1.1，用户拍板）
3. **宣传页与软件分开**：页面必须让人一眼分清「这是官网」还是「我在用产品」。
   - **官网（Marketing）**：`/` 营销落地页 + `/routes/[id]` 供 SEO 的路线详情；套官网壳（站点导航 + 页脚 + 大图叙事 + CTA 区）。
   - **Web App（软件）**：`/app/explore`、`/app/routes/[id]`、`/app/focus/[id]`、`/app/settlement`；套应用壳（48px 极简顶栏 + 全屏内容区），工具化排版、无页脚、无营销区块、无两侧大留白。
   - 硬原则 1「页面与 App 一致」只约束 **Web App 内的复刻页**；官网营销页不受此约束。
   - 完整路由表、双壳规格、迁移清单见 §18。

### V1 完整复刻（做就做全）
| 模块 | Flutter 对应 | V1 完整要求 |
|---|---|---|
| 探索 | `explore` | MapLibre 地图 + 路线列表 + 筛选 + 路线详情（SSG，按 routes.json 全量预渲染）+ 起终点/途经点/虚线线路，完整交互 |
| 专注（单人） | `focus_session` | 三种计时模式、开始/暂停/继续/结束、速度倍率、真 3D 地图跟随、地标、进度、白噪音/声景、画质降级（完整单人，不含结伴）|
| 结算 | `settlement` | 成绩卡、里程/时长统计、可分享图 + 下载引导 |

### Web 专属新增（非复刻，不受「页面一致」约束）
- 营销落地页（SSG，黑白灰清透 + 真 3D 片段 + 强 CTA）。

### V1 不做（整块砍掉，引导下载）
home 旅程页、collection 图鉴、party 组队、schedule 课表、cabin/cozyroom 基地、archive 足迹、settings 设置页、onboarding。

### 为什么先这仨
探索→专注→结算是「体验一次徒步」的最小完整闭环，直接承载引流价值；home/collection/party/schedule/cabin/archive 是长期留存养成，正是下载理由，搬 Web 反降下载动机且依赖账号/联机/存储/素材。下一批候选：collection 图鉴（数据现成，按 ROI 再议）。

---

## 3. 技术选型

| 维度 | 选择 | 理由 |
|---|---|---|
| 框架 | React 18 + Next.js（App Router）+ TypeScript | SSG 解决 SEO/首屏；生态最大；Vibe Coding 语料最多、AI 生成与排错最优 |
| 输出模式 | **`output: 'export'` 纯静态** | 无后端、数据静态 → 全 SSG，直配 Cloudflare Pages（见 §4）|
| 样式 | 自建组件 + 少量 headless 库 | 对齐 design-demo 黑白灰清透 token（不引重型 UI 体系）|
| 地图 | **maplibre-gl（GL JS）直接集成** | 真 3D `setTerrain`；复用 focus_map.html 逻辑/参数（Web 直接跑 GL JS，非 WebView、非 iframe）|
| 状态 | Zustand | 轻量 |
| 数据 | 构建期 copy 自 `assets/data/*.json` | 单一真源（见 §5）|
| 托管 | **Cloudflare Pages + Cloudflare CDN** | 免费额度大、全球边缘、抗量、成本低 |

---

## 4. 部署架构（Cloudflare Pages · 纯静态）★

### 方案
- Next.js `output:'export'` → 构建产出 `out/`（每路由一个 HTML）→ **Cloudflare Pages 纯静态托管 + Cloudflare CDN**。
- 依据（官方核查，2026-12）：Next.js 文档明确静态导出生成 `out/` 可托管任意静态服务器；Cloudflare 文档：全栈 Next.js 推荐 `vinext on Workers`，而**静态导出走 Pages Static site**。→ 我们无 SSR/Server Actions/ISR 需求，**纯静态导出是最优路径，避开 Workers 适配与 Next 版本滞后风险**。
- 静态导出**不支持**且我们**不需要**的：ISR、运行时动态路由（我们用 `generateStaticParams` 全量预渲染 36 条路线）、cookies/headers/rewrites/redirects、Server Actions、默认 `next/image` 优化（改用构建期图片管线，见 §8）。

### Pages Functions 仅做「境外依赖代理缓存」
- 静态站点可共存 Pages Functions（Workers）。仅用于：**反向代理 + 缓存 OpenFreeMap 瓦片与 AWS DEM 瓦片**（同域子路径 `/tiles/*`、`/dem/*`），降低对境外源直连的延迟/抖动，并统一走 Cloudflare Cache（见 §9）。不承担任何业务 SSR。

### 升级路径（未来）
- 若 P4 要做「全功能 Web（账号/云端同步/服务端逻辑）」，平滑迁移到 **Cloudflare Workers + vinext**（Cloudflare 官方全栈方案）或引入独立 API 后端；静态版与全功能版可共存不同路由。

### 现实提醒（中国大陆）
- Cloudflare 免费版对**中国大陆**直连走海外节点、速度一般；大陆加速需企业版+备案。若主打大陆大流量，正式上线建议**自有域名 + 国内合规 CDN（阿里云/腾讯云，需 ICP 备案）**。V1 先 Cloudflare 全球（港澳台/海外体验好），大陆策略见 §9/§14。

---

## 5. 一致性与单一真源

1. **数据唯一真源** = `focustrail_flutter/assets/data/*.json`（routes/achievements/encounters/narrative_segments/trail_landmarks）。Web 构建期由 `scripts/sync-data.mjs` copy + **schema 校验**（复用 route-check 思路：L1 结构不变量），禁止手改两份，脚本进 CI。
2. **视觉唯一真源** = `design-demo/index.html`（黑白灰清透）→ 抽 design token + 自建组件；**用截图回归对拍**保证一致（见 §10）。
3. **真 3D 唯一真源** = `assets/webview/focus_map.html` 的逻辑与参数：AWS terrarium 256px、pitch 55°、exaggeration 1.2、hillshade（shadow `#8da399`/accent `#b7cbbd`）、浅色 Liberty / 深色 GoMap dark。Web 端直接集成 GL JS 复用，不重写参数。

---

## 6. 真 3D 与地图工程 ★

- **集成方式**：React 页面内初始化 `maplibregl.Map`，直接集成（非 iframe/WebView）；地图之上用 React DOM 覆盖层复刻 App 的顶部状态条/底部浮层卡（App 是 Flutter overlay，Web 用 CSS overlay）。
- **DEM/瓦片缓存**：DEM 与底图瓦片经 Pages Functions 同域代理 + Cloudflare Cache（降延迟、抗抖动、可设长缓存）。DEM 用 AWS terrarium 256px（全球兜底，无空洞）。
- **性能降级**：低端机/低画质关闭 terrain、降 exaggeration、减少图层；`prefers-reduced-motion` 降级。
- **WebGL 不可用 fallback**：检测 WebGL 失败 → 退 2D 地图（无地形）+ 计时仍可用，绝不留白屏。
- **触屏与安全区**：`touch-action` 调优、地图页 `body` 锁滚动、`env(safe-area-inset-*)` 适配刘海/底部；explore 开放拖拽缩放，focus 锁交互只留点击暂停。
- **主题范围**：**V1 仅浅色**（浅色底图 Liberty + 浅色 UI 覆盖层）；深色（GoMap dark）后置。

---

## 7. SEO / 首屏 / 分享 / 转化归因 ★

- **SSG**：落地页 + 每条路线详情静态生成（`generateStaticParams` 全量）；输出 `sitemap.xml`、`robots.txt`、canonical、**JSON-LD（TouristAttraction/Article）** 提升搜索富摘要。
- **分层后的 SEO 边界**：搜索引擎只应索引**官网** `/` 与 `/routes/[id]`；`/app/*`（真正的软件页）不进 `sitemap.xml` 并加 `noindex`，避免产品页与营销页重复收录、分散权重。官网路线详情的 CTA 指向 `/app/*`。
- **首屏**：官网落地页**不加载地图**（MapLibre 只在 `/app/*` 的地图页按路由懒加载，官网页面不引入），确保落地页极轻、LCP < 2.5s（4G）。
- **分享**：
  - **OG 卡片构建期预生成**（每路线一张静态 OG 图，用 satori/canvas 脚本生成）；分享链接携带路线/成绩参数。
  - **成绩分享图**：结算页用客户端 canvas 现场生成 PNG → 支持保存到相册/分享（无需服务端）。
  - **微信内自定义分享**（标题/图/描述）需**微信 JS-SDK + 服务端签名（公众号）**——V1 无后端，先只保证「OG 卡 + 保存分享图 + 复制链接」；微信内完整自定义分享列入后续（需后端），在 §14 标注。
- **转化归因**：**V1 暂不做归因体系**（用户定：先不考虑怎么转换）。仅埋点「下载按钮点击」并带来源参数，保留后续接入口子（渠道参数/邀请码方案后置再议）。
- **微信内下载引导** ★：微信内置浏览器**无法直接跳转应用商店**，必须做「点击右上角 → 在浏览器打开」遮罩引导页，否则最关键的下载转化会在微信内流失。

---

## 8. 前端工程与体验细节 ★

- **计时正确性**：计时用**墙钟时间戳（`Date.now()` 差值）**而非 rAF 累加；监听 `visibilitychange` 处理后台/锁屏回来；（App 的 focus_map 是 dt 累加，Web 版必须改墙钟）。
- **进度存档**：专注中刷新/关页 → localStorage 存草稿，回来可续（V1 无账号，本地存）。
- **字体自托管** ★：`design-demo` 引 Google Fonts（`fonts.googleapis.com`）——**中国大陆被墙会阻塞首屏，必须改为本地 woff2 自托管**；中文（Noto Sans SC）体积大 → 用 `unicode-range` 子集或中文回退系统字体（PingFang/微软雅黑），英文/等宽字体子集内联。
- **图片管线** ★：路线封面 1080×1350 原图 → 构建期生成 480/960 多尺寸 AVIF/WebP（sharp 脚本），`<img loading=lazy>` + 响应式 `srcset`；静态导出无默认 `next/image` 优化，故用自定义 loader/预生成。
- **图标**：kubai.design 图标导出 SVG 复用。

---

## 9. 中国大陆可达性与合规 ★

- **境外依赖清单与缓解**：Google Fonts（→自托管）、OpenFreeMap 瓦片与 AWS DEM（→ Pages Functions 同域代理 + Cloudflare Cache；弱网/失败降级）、CDN 字体。
- **大陆策略**：**V1 明确只服务海外 / 港澳台，不面向中国大陆开放**（规避备案与访问速度问题）；日后若开放大陆，再处理 ICP 备案 + 国内合规 CDN / Cloudflare 企业加速。
- **版权/署名**：OpenFreeMap/OSM attribution 常驻；AWS DEM 使用条款；封面图来自 Wikimedia Commons 需按授权署名；字体授权（OFL）。
- **隐私合规**：埋点需告知（详见 §10 分析工具选无 cookie 方案）；提供隐私政策/用户协议页。

---

## 10. 质量保障 ★

- **E2E**：Playwright 覆盖「落地→探索→选线→专注→结算→分享→下载点击」全链路。
- **视觉回归**：Playwright 截图 vs `design-demo` 真源/Flutter golden 定期对拍，防视觉漂移。
- **性能预算**：Lighthouse CI 设 FCP/LCP/CLS/TBT 阈值，超出即红灯。
- **数据校验**：`sync-data.mjs` + schema 断言，CI 防坏数据。
- **分析埋点**：**Cloudflare Web Analytics（免费、无 cookie、隐私友好）** 做 PV/UV；自定义事件（体验开始/完成/分享/下载点击）用自建 beacon。避免重型第三方 SDK。
- **错误监控** ★：前端异常/白屏上报（Sentry 云端/自托管或自建 beacon + Cloudflare Logs），线上可快速定位，不靠用户截图。

---

## 11. 工程结构（建议）

```
web/                          # 新增，独立于 focustrail_flutter
  app/
    layout.tsx                # 全局字体 / meta
    page.tsx                  # 官网：营销落地页（SSG，极轻，无地图）
    routes/[id]/page.tsx      # 官网：路线详情（SSG，SEO 落地，带「打开 Web 版」）
    privacy/ terms/           # 官网：隐私 / 协议
    app/                      # ↓↓↓ Web App（应用壳，工具化）
      layout.tsx              #   应用壳 AppShell（48px 顶栏 + 全屏内容）
      explore/page.tsx        #   探索（全屏地图 + 一体化搜索顶栏）
      routes/[id]/page.tsx    #   应用内路线详情（紧凑版，进入出发）
      focus/[id]/page.tsx     #   专注（P2，沉浸，懒加载真 3D 地图）
      settlement/page.tsx     #   结算（P2）
    sitemap.ts  robots.ts     # 只收录官网与 /routes/[id]
  components/
    MarketingShell.tsx        # 官网壳（站点导航 + 页脚）
    AppShell.tsx              # 应用壳（极简顶栏）
    ExploreShell.tsx  RouteInteractive.tsx  RouteMiniMap.tsx  ...
  lib/
    maplibre/  data/  theme/  map-style.ts  geo.ts  catalog.ts
  public/fonts/  public/img/  public/data/   # 自托管字体 / 多尺寸封面 / 精简地图数据
  functions/                  # Pages Functions：/tiles/* /dem/* 代理缓存
  scripts/sync-data.mjs  gen-assets.mjs  gen-fonts.mjs  copy-worker.mjs
  next.config.js              # output:'export'
```

---

## 12. 分阶段路线（务实、可验证 ROI）

| 阶段 | 内容 | 交付/验证 |
|---|---|---|
| **P0** 技术验证 | Next.js 静态导出骨架 + maplibre 真 3D 单页（复用 focus_map.html）+ Cloudflare Pages 部署跑通 | 真 3D 渲染正常、Pages 可访问 |
| **P1** 探索完整复刻 | 官网（营销页 + `/routes/[id]` SEO）+ 探索地图+列表+筛选+路线详情 + **官网/软件分层与应用外壳**（`/app/explore`、`/app/routes/[id]`，字体自托管/图片管线） | 可浏览选线、SEO/首屏达标、官网与软件边界清晰 |
| **P2** 专注+结算完整复刻 | 应用壳内单人专注全流程（`/app/focus/[id]`：墙钟计时/白噪音/真3D降级）+ 结算成绩卡（`/app/settlement`） | 「体验一次徒步」闭环打通 |
| **P3** 分享 + 转化 | OG 预生成 + 成绩分享图 + 下载引导 + 归因埋点 + 分析 | 度量：访问→完成率→分享率→下载率 |
| **P4**（后置，视 ROI） | 下一批功能（候选 collection 图鉴）/ 或全功能 Web（Workers+vinext） | 数据达标再议 |

---

## 13. 风险与取舍

| 风险 | 应对 |
|---|---|
| 「功能完整」工作量大 | 严格只做三模块，逐屏对拍分阶段验收 |
| 专注完整含白噪音/声景 | 复用 `assets/audio/*` 开源声景 |
| 双维护（Web 与 App） | 三模块可控；后续功能按 ROI 后扩 |
| 真 3D 低端机性能 | 画质降级 + WebGL fallback 2D |
| 境外瓦片/DEM/字体大陆慢 | 自托管字体 + Pages Functions 代理缓存 + 降级 |
| 微信内自定义分享受限 | V1 只做 OG+保存图；完整需 JS-SDK+后端，后置 |
| 下载无法归因则 ROI 失真 | 落地带渠道参数/邀请码，先埋下载点击 |
| 无后端 | V1 无账号/云同步；成绩本地存+分享链接 |
| 视觉漂移 | token 单一真源 + 截图回归 |
| 大陆访问 | V1 仅服务海外/港澳台、不面向大陆；日后开放再备案+国内 CDN |

---

## 14. 决策记录

### 已定案（本轮）
- 功能：完整复刻 explore + focus(单人) + settlement；其余不做、引导下载。✔
- 原则：页面与 App 一致；单功能要么不做要么完整。✔
- PWA：不加。✔
- 节奏：P3 转化数据达标后再投下一批（P4）。✔
- **部署：Cloudflare Pages（Next.js `output:'export'` 纯静态）+ Cloudflare CDN；Pages Functions 仅做瓦片/DEM 代理缓存；未来全功能再上 Workers+vinext。** ✔
- 数据：构建期 copy + schema 校验。✔
- **官网 / 软件分层（v1.1）**：官网（`/`、`/routes/[id]`，官网壳）与 Web App（`/app/*`，应用壳 = 48px 极简顶栏 + 全屏内容、工具化）彻底分开；先完成分层改造并验收，再进 P2。详见 §18。✔

### 已定案（产品决策，v1.0）
1. **转化归因**：V1 暂不做，仅埋下载点击 + 来源参数（归因体系后置）。
2. **微信内自定义分享**：V1 不做，只 OG + 保存分享图（完整需 JS-SDK+后端，后置）。
3. **大陆上线**：V1 仅服务海外/港澳台，不面向中国大陆；大陆备案+加速后置。
4. **资源前置**：接受，字体子集 / 封面多尺寸 / OG 生成脚本在 P1 前置产出。
5. **深浅色**：V1 仅浅色，不跟随系统深色。

> 文档 v1.1 定稿。进度：P0、P1 已完成待验收；官网 / 软件分层（§18）已完成待验收；P2 专注 + 结算（§19）已完成待验收；P3 分享 + 转化（§20）已完成待验收；P4 暂缓。下一步：整体验收，并处理上线项（Pages Functions 瓦片/DEM 代理缓存与 `/api/track` 部署、音频 MP3 转码、CF Web Analytics token 配置）。

---

## 15. 边界声明

V1 不做：账号、云同步后端、PWA、完整收集/组队/课表/基地/足迹、home 旅程页、settings、onboarding、微信 JS-SDK 自定义分享。以上一律「引导下载 App」。
---

## 16. P0 执行记录（技术验证 · 已完成）

> 交付时间：2026-12-07。对应 §12 P0「Next.js 静态导出骨架 + maplibre 真 3D 单页 + Cloudflare Pages 部署跑通」。

### 已落地
- **独立 `web/` 工程**：Next.js `16.5.0`（App Router）+ React `19.3.1` + TypeScript + `output:'export'` 纯静态导出（`trailingSlash: true`，产出 `out/` 每路由一个 HTML）。相比文档 §3 记录的 React 18，采用最新稳定版以兼容本机 Node 24（React 主版本差异，功能与文档一致）。
- **真 3D 单页** `/experience/`：`components/FocusMap.tsx` 移植 `assets/webview/focus_map.html` 的逻辑与参数——AWS terrarium 256px DEM、`setTerrain` exaggeration `1.2`、pitch `55°`、hillshade（shadow `#8da399` / accent `#b7cbbd`）、OpenFreeMap Liberty 浅色底图、walked/remaining 双线、起终点/地标/徒步者标记、里程平滑跟随。UI 覆盖层为黑白灰清透玻璃（与整体视觉方向一致）。
- **首页 `/`**：极轻营销占位页（不加载地图），入口指向 `/experience/`。
- **数据单一真源**：`scripts/sync-data.mjs` 构建期从 `focustrail_flutter/assets/data/*.json` copy 到 `web/lib/data/` 并做 L1 结构校验（36 条路线通过）；`prebuild` 自动执行。
- **WebGL 降级**：检测不到 WebGL 时展示降级提示（正式版在此退 2D 地图，符合 §6）。
- **Cloudflare Pages 脚手架**：`wrangler.toml`（`pages_build_output_dir = "out"`）+ `npm run deploy`（`wrangler pages deploy out --project-name focustrail-web`）；wrangler `4.171.0` 已随 devDependencies 安装。

### 关键坑与修复
1. **MapLibre v6 worker 404**：Turbopack 打包后按 `import.meta.url` 拼 worker 路径导致 404。修复：`scripts/copy-worker.mjs` 在 prebuild 把自包含的 `maplibre-gl-worker.mjs` 拷到 `public/maplibre/`，运行期 `maplibregl.setWorkerUrl('/maplibre/maplibre-gl-worker.mjs')`。
2. **地图容器高度塌陷为 0**：`.maplibregl-map{position:relative}` 覆盖了 `.ft-map{position:absolute}`，容器塌成 0 高度（canvas 退化 300px、白屏）。修复：给 `.ft-map` 显式 `width/height:100%`。

### 验证结果（本机真实 Chrome）
- `npm run build` 成功，`out/` 预渲染 `/`、`/experience`。
- 本地静态预览 `http://localhost:4173`：`/`、`/experience/`、`/maplibre/maplibre-gl-worker.mjs` 均 200，MIME 正确。
- **真实 Chrome 截图**：真 3D 地形（倾斜 55°、山体起伏 + hillshade）渲染正常，路线/地标/进度覆盖层正常。无头 Chrome 无法渲染 MapLibre WebGL（已知限制），验证须用真实 Chrome。
- 截图证据：`web/.shots/exp-debug.png`、`web/.shots/home.png`。

### Cloudflare 实际上线（已完成）
- **生产地址：https://focustrail-web.pages.dev/** （本次部署：https://9bcb8a5d.focustrail-web.pages.dev）。`/`、`/experience/` 线上均 200，真实 Chrome 打开线上页确认真 3D 正常渲染。
- 账号：`dev@example.com`（Account ID `<account-id>`），wrangler 已用 OAuth 登录、Token 含 `pages (write)`；项目 `focustrail-web`（production branch `main`）。
- **本机网络注意**：直连 Cloudflare API 被墙，wrangler 必须走本地代理。命令：
  ```
  cd web
  npm run build
  export HTTPS_PROXY=http://127.0.0.1:7897 HTTP_PROXY=http://127.0.0.1:7897
  npx wrangler pages deploy out --project-name focustrail-web --branch main --commit-dirty=true
  ```
- **wrangler 4.171 坑**：`pages` 命令默认委派到新版 Workers 实现并失败；首次「创建项目」须加 `--force` 走旧版 Pages（仅创建那一次需要，之后 deploy 正常）。CLI 随 devDependencies 装在 `web/node_modules`（非全局）。

### 未纳入 P0（按 §12 留待后续阶段）
字体自托管、封面多尺寸图片管线、OG 预生成、SSG 路线详情页、探索/结算完整复刻、Pages Functions 瓦片/DEM 代理缓存、深色主题——均属 P1/P2/P3 范围。
---

## 17. P1 执行记录（探索完整复刻 · 已完成，待验收）

> 交付时间：2026-12-07。对应 §12 P1「探索地图+列表+筛选+路线详情 SSG + 营销落地页（字体自托管/图片管线）」。
>
> **状态更新（v1.1）**：本节记录的 `/explore/`、`/routes/[id]/` 页面将在 §18 分层改造中迁入 `/app/*`（探索/应用内详情），官网保留 `/` 与 SEO 用的 `/routes/[id]/`。分层改造已定案、**待实施**；实施后本节路径描述以 §18 为准。

### 已落地

- **设计系统**：design-demo 的 token（黑白灰、清透、大圆角、玻璃层）全量迁入 `web/app/globals.css`；英文字体自托管（Plus Jakarta Sans / JetBrains Mono latin 子集 woff2 + 中文回退系统字体），构建期 `scripts/gen-fonts.mjs` 生成 `public/fonts/fonts.css`，网络不可用时保留已有文件并回退系统字体。
- **资源管线**：`scripts/gen-assets.mjs` 将 36 张封面生成 480/960 两档 WebP（`public/img/routes/`）；真 3D 主视觉由真实 Chrome 截取并隐藏 P0 覆盖层后生成 `public/img/hero-3d.webp`；地图精简数据 `public/data/routes-map.json`、`public/data/map-meta.json`；**瓦片源版本在构建期从 OpenFreeMap TileJSON 锁定**并写入 `lib/data/planet-tiles.json`（拉取失败回退固定版本）。
- **探索页 `/explore/`**：内联 Paper 轻量底图（单 vector 源、12 图层、浅灰米白）；36 条路线（未完成虚线 / 已完成实线 / 选中白描边 + ink 线）、起终点、选中路线地标、视野内短地名标签；搜索面板（搜索、6 个区域预设、结果计数、路线列表）；筛选抽屉（地区、难度、图例）；内联气泡（桌面左下 / 移动底部）；拖动缩放；WebGL 不可用降级为列表模式；`ResizeObserver` 适配窗口/DPR 变化；底图未到时的「底图加载中」非阻塞提示。
- **路线详情 `/routes/[id]/`**：36 条全量 SSG（`generateStaticParams`）；metadata/canonical/OG、JSON-LD `TouristAttraction`；封面 hero + 三项指标（全程累计专注 / 真实长度 / 难度星）；真实轨迹迷你地图（Paper 底图 + 白描边轨迹）；**里程碑可点击定位**迷你地图（按里程在轨迹上插值坐标）；行前提示与封面 CC 署名。
- **营销落地页 `/`**：极轻、不加载地图；真 3D 主视觉（去饱和贴合黑白灰）、三段价值、6 条精选路线卡、深色 CTA 带、页脚署名；另有 `/privacy/`、`/terms/`、404 页、`sitemap.xml`（含 36 条路线）、`robots.txt`。
- **一致性与合规**：仅浅色；无 Google Fonts 运行时请求；OSM/OpenFreeMap 署名常驻；封面图授权链保留。

### 与 §2 / §5 的差异（如实记录）

1. **底图由 Liberty 改为内联 Paper 样式**。实测 Liberty（116 图层 + `ne2_shaded` 自然地球栅格）在真实 Chrome、尤其移动端 DPR 2 下出现大量 `ERR_ABORTED`、`isStyleLoaded()` 长期为 false、缩放后整屏只剩背景色。Paper 仅一个 vector 源、12 个浅灰图层，加载稳定，也更符合「黑白灰清透」的产品视觉。参数口径（浅色、OSM 署名、真实矢量瓦片）不变。
2. **移除「解锁方式」筛选组**。用户定案 Web 全部路线免费直通；保留价格筛选只会产生 0 结果的伪功能，故删除该组，保留地区 / 难度 / 图例。
3. **选中定位改 `jumpTo`，地图就绪提前到 `style.load`**。地图样式未完全加载时 `fitBounds` 动画可能被忽略或中断；现在 `style.load` 即挂载路线图层并开放交互，底图瓦片随后到达，选中用无动画 `jumpTo` 到路线中点（zoom 11.4）。
4. **详情页 CTA（v1.1 起调整）**：P1 当时的 `/experience/` 占位已废止；按 §18，官网详情 CTA 指向 `/app/routes/[id]/`，应用内详情底部「出发」进入 `/app/focus/[id]/`。

### 验证结果

- `npm run build` 通过：静态导出 46 页（`/`、`/explore/`、36 条 `/routes/[id]/`、`/experience`、`/privacy`、`/terms`、404、`sitemap.xml`、`robots.txt`）。
- `npx tsc --noEmit` 0 error。
- 真实 Chrome（非 headless）1280×900 与 430×920（DPR 2）：全球视图、搜索面板、筛选、选中路线、气泡跳详情、迷你地图、里程碑定位、移动端布局均正常；无 console error / HTTP 4xx。
- SEO：`sitemap.xml` 含 36 条 route；`robots.txt` 正确；详情 HTML 含 JSON-LD 与 SSG 文案。
- 截图证据：`web/.shots/p1/{home-full3,explore-d-selected,explore-m-proxy,explore-d-filter,explore-m-filter,detail-d3,detail-m2}.png`。

### 已知限制 / 上线前待办

- **本机直连 OpenFreeMap 瓦片慢**（首屏底图约 5–15s；代理下正常）。生产须按 §4 落地 Pages Functions 瓦片代理 + Cloudflare Cache；本地静态预览无法验证该层。瓦片到达前地图已可交互并显示「底图加载中」。
- 瓦片版本在构建期锁定，OpenFreeMap 轮换旧版本后需重新 build（`prebuild` 会自动拉取新版 TileJSON）。
- 详情页桌面 sticky CTA 会遮住地图底部（与 App 同模式）；若验收不接受可改为非 sticky。
- 微信内下载引导、OG 卡、成绩分享图、Pages Functions 属 P2 / P3。

---

## 18. 官网 / 软件分层规格（v1.1 定稿）

> 目标：官网归官网、软件归软件。`/` 只负责宣传与 SEO；真正的 Web App 统一收进 `/app/*`，套独立应用外壳、界面工具化。本节为实施依据，与 §2 的「官网 / 软件分层」原则、§7 的 SEO 边界、§11 的目录、§12 的阶段一致。

### 18.1 路由分层

| 路径 | 外壳 | 说明 |
|---|---|---|
| `/` | 官网壳 | 营销落地页（大图叙事、精选路线、打开/下载 CTA） |
| `/routes/[id]` | 官网壳 | 供 SEO 的路线详情（可索引，带「在 Web 版打开」） |
| `/app/explore` | 应用壳 | 探索（全屏地图 + 一体化搜索顶栏） |
| `/app/routes/[id]` | 应用壳 | 应用内路线详情（工具化紧凑版，底部固定出发） |
| `/app/focus/[id]` | 应用壳（沉浸） | 专注（P2） |
| `/app/settlement` | 应用壳（沉浸） | 结算（P2，会话数据本地传递，无 id） |

- 旧 `/explore/` 重定向到 `/app/explore/`；`/experience/`（P0 真 3D 验证页）移出所有导航、保留内部地址，不重定向。
- `sitemap.xml` 只收录官网与 `/routes/[id]/`，不收录 `/app/*`；`/app/*` 页面加 `noindex`。

### 18.2 两套外壳（互不复用页面级排版）

- **官网壳 `MarketingShell`**：站点导航（品牌 / 探索指南 / App）+ 页脚署名；大标题、大留白、精选内容、CTA 区。
- **应用壳 `AppShell`**：高约 48px 的极简顶栏——左「返回 / 关闭」、中「当前模块或路线名」、右「下载 App」图标；下方全屏内容区；**无页脚、无营销区块、无两侧大留白**，内容贴边或全宽。

### 18.3 探索页顶栏一体化

废弃现在浮在地图上的官网式「搜索胶囊」，把搜索并入应用顶栏：左返回官网、中间可点搜索条（点开搜索面板）、右端筛选与下载。地图铺满顶栏以下，去掉 demo 浮层感。

### 18.4 视觉分工（工具化）

- 软件内删营销口号与叙述文案（如「36 条真实徒步路线」「Why / CTA band」）。
- 控件变小变实：按钮 36–40 高、圆角 10–12、边线更清晰；信息面板密度提高。
- 应用内详情页：封面更矮、指标横排、轨迹与里程碑默认展开、底部固定「出发」条；封面署名折叠为一行小字，取消整页页尾 CTA。
- 官网详情页保持现有叙事（大图 + 指标 + 里程碑 + 打开 Web 版）。

### 18.5 迁移清单（先 P1 页面，随后接 P2）

1. 新增 `components/MarketingShell.tsx`、`components/AppShell.tsx`、`app/app/layout.tsx`（应用壳布局）。
2. 新增 `/app/explore/`：复用 `ExploreShell`，顶栏换成应用顶栏 + 内联搜索条。
3. 新增 `/app/routes/[id]/`：复用 `RouteInteractive`，套应用壳的紧凑详情。
4. 官网 `/`、`/routes/[id]/` 保留，CTA 改指 `/app/*`。
5. 样式拆分：官网与应用的页面级排版分区，互不影响。
6. 旧 `/explore/` 重定向到 `/app/explore/`。
7. `sitemap` / `robots` 调整。

### 18.6 验收点

- 从 `/` 点「打开 Web 版」进入 `/app/explore/`，界面明显是另一个产品形态（有应用顶栏、无官网导航与页脚）。
- 应用内 探索 → 详情 →（P2）专注 → 结算 全流程都在 `/app/*`，随时可回官网。
- 官网 `/routes/[id]/` 仍被搜索引擎收录，带下载引导。

### 18.7 两个默认决策

- **P0 的 `/experience/`**：移出所有导航，作为内部真 3D 验证地址保留，不做重定向。
- **下载 App 图标**：App 暂未上架，点击先弹轻提示「App 即将上架，先用 Web 版体验」，留后续接真实商店链接的口子。

### 18.8 与阶段的关系

按用户定案，**先完成本节分层改造（含 P1 页面迁移与外壳）并验收，再进入 P2**（专注 + 结算），避免 P2 页面在旧外壳下做完再返工。

### 18.9 执行结果（v1.1 分层改造 · 已完成待验收）

> 2026-12-07 完成。

**已落地**

- **官网壳 `MarketingShell`**：站点导航（为什么 / 精选路线 / 打开 Web 版 / App 即将上架）+ 页脚；`/` 与 `/routes/[id]/` 已接入。官网详情为静态顶栏、左上返回官网、主 CTA 改「在 Web 版打开」。
- **应用壳 `AppShell`**：52px 极简顶栏（返回 / 标题 / 下载），`/app/routes/[id]/` 使用；探索页改为一体化应用顶栏（返回官网 + 搜索条 + 筛选 + 下载），底部地图全屏。
- **新增路由**：`/app/explore`、`/app/routes/[id]`（36 条 SSG，紧凑版：矮封面 + 横排指标 + 轨迹/里程碑 + 底部固定「从这里出发」）；应用页统一 `noindex`。
- **迁移**：旧 `/explore/` 客户端重定向到 `/app/explore/`；`/experience/` 移出导航、保留内部地址。
- **SEO**：`sitemap.xml` 只收录官网 `/`、`/routes/[id]`、`/privacy`、`/terms`；`robots.txt` 增加 `Disallow: /app/`。
- **样式分区**：官网壳补充（`site-header--static`、`site-nav-cta`）与应用样式（`app-bar`、`app-route`、`app-cta-bar` 等），官网与应用互不复用页面级排版。
- **出发按钮（P2 前）**：点击弹出「专注体验将在 P2 交付」提示，不跳转、不产生 404；P2 落地后接 `/app/focus/[id]`。

**验证**

- `npm run build` 通过：`/`、`/app/explore`、36 条 `/app/routes/[id]`、36 条 `/routes/[id]`、privacy/terms/404/sitemap/robots。
- `npx tsc --noEmit` 0 error。
- 真实 Chrome：官网首页/详情（官网壳）、`/app/explore`（应用顶栏 + 全屏地图）、`/app/routes/[id]`（紧凑应用详情）、移动端（430）布局均正常；`/explore` → `/app/explore` 重定向生效；robots/sitemap 符合预期。
- 截图证据：`web/.shots/p1/v2-home.png`、`v2-home-m.png`、`v2-route-site.png`、`v2-app-explore-d.png`、`v2-app-explore-m.png`、`v2-app-route-m.png`。

**已知限制**

- 瓦片首屏仍慢（同 §17），生产走 Pages Functions 代理缓存解决；应用内详情底部固定 CTA 在长页滚动时会覆盖内容底部（与 App 同模式）。

---

## 19. P2 执行记录（专注 + 结算 · 已完成待验收）

> 交付时间：2026-12-07。对应 §12 P2「单人专注全流程 + 结算成绩卡」，在 §18 应用壳内实现。

### 已落地

- **出发配置 `/app/focus/[id]/`（配置阶段）**：三种计时模式（倒计时 / 正计时 / 番茄）、时长滑杆 + 预设刻度（15/25/45/60/90）、番茄周期（15/25/50 含短歇映射）、5 个内置标签 + 自定义标签、专注守护开关；有本地草稿时顶部显示「继续上次专注」入口。
- **专注会话**：真 3D 地图（MapLibre GL JS `setTerrain` + AWS terrarium DEM + hillshade，pitch 55）、墙钟计时（`Date.now()` 差值，暂停累加、离开超 1 分钟按守护设置暂停）、暂停/继续/结束、1×/60× 演示倍速、里程碑实时提示 + 铃音、倒计时达成目标提示（继续心流 / 扎营结算）、番茄「行军 / 歇脚 / 长歇」阶段推进、每 5 秒与离开时保存草稿、WebGL 不可用降级（无地图但计时与进度可用）。
- **环境音**：手动混音台（9 声部：山风/溪流/营火/细雨/鸟鸣/脚步/林叶/风雪/夜虫），按路线地形给出 2–3 个**地形预设**（如「山脊长风」「林间清晨」「营地夜晚」），Web Audio 循环播放、单声部音量与全部静音；音频由 `scripts/copy-audio.mjs` 从 App 资源复制到 `public/audio`。
- **结算 `/app/settlement`**：有效专注 / 本次行进 / 累计进度 / 已走·全程 / 断点保存提示 / 超额里程、解锁里程碑、今日累计专注与连续天数、**canvas 生成分享卡（可下载 PNG）**、再来一次、回到探索；结算时写入路线进度、完成状态与历史记录。

### 与 App 的差异 / 取舍（如实记录）

1. **声景**：按用户定案，Web 做「手动混音台 + 地形预设」，不移植 App 的逐段自动声景切换。
2. **不做模块**：纪念卡 / 奇遇明信片 / 「今日一页」拾光 / 图鉴 依赖账号与影像素材，Web V1 不做（§2 的整块砍掉范围）。
3. **计时倍速**：保留 App 的 1×/60×（非 1.5×/2×）。
4. **结算存储**：不写 App 的 Trek，改用 localStorage 保存路线进度、完成集与历史；「超额里程」额外记入累计总里程。
5. **降级**：App 移动端可退 native 2D 地图；Web 无 WebGL 时无地图，仅保留计时与进度（MapLibre 依赖 WebGL）。

### 关键修复（复刻过程中发现）

- **`.focus-map` 必须显式 `width/height:100%`**：MapLibre 的 `.maplibregl-map{position:relative}` 会覆盖绝对定位，容器高度塌陷导致画布空白——这是专注页最初整屏空白的直接原因。
- **底图由 Liberty 改为 PAPER 轻量样式 + DEM**：Liberty 在本机/移动端高 zoom 下大量 `ERR_ABORTED`、长时间 not loaded；PAPER 单矢vector 源加载稳定，配合 DEM 仍呈现真 3D 地形，且更贴合黑白灰。
- **rAF 空闲不重绘**：仅在已走里程变化时更新相机与轨迹，避免持续 `jumpTo` 反复取消瓦片请求。

### 验证

- `npm run build` 通过：新增 `/app/focus/[id]`（36 条 SSG）与 `/app/settlement`。
- `npx tsc --noEmit` 0 error。
- 真实 Chrome 全链路（430 移动 + 代理）：出发配置 → 出发 → 真 3D 地形 + 计时（倒计时 44:45）→ 切 60× 前进（+797 m / 3%）→ 结束确认 → 结算 → 生成分享卡，均正常，无 console error。
- 截图：`web/.shots/p1/p2-depart-m.png`、`p2-focus-m-long.png`、`p2-mixer-m.png`、`p2-settlement-m.png`、`p2-poster-m.png`。

### 已知限制 / 上线前待办

- **本机直连瓦片与 DEM 首屏慢**（专注真 3D 约 15–30s；代理下正常）。生产须按 §4 落地 Pages Functions 瓦片 / DEM 代理缓存；瓦片到达前 UI 与计时已可用。
- **Safari 不支持 OGG**：当前环境音为 App 同款 OGG（18MB），Safari/iOS 无法播放；上线前需转码 MP3/M4A 或按浏览器提供双格式。
- 分享卡在长页中底部固定按钮会遮住卡片下半部（滚动可看全，App 同模式）。
---

## 20. P3 执行记录（分享 + 转化 · 已完成待验收）

> 交付时间：2026-12-07。对应 §12 P3「OG 预生成 + 成绩分享图 + 下载引导 + 归因埋点 + 分析」。P4 按用户决定暂缓（等真实转化数据再定方向）。

### 已落地

- **OG 预生成** `scripts/gen-og.mjs`：用本机 Chrome（puppeteer-core）渲染 1200×630 品牌卡，36 条路线各一张 + 一张 `default`，产出 `public/og/*.png`，接入 `prebuild`。封面取 `public/img/routes/{id}-960.webp`，左深右透渐变叠标题 / 地区 / 里程 / 难度 / 域名。Chrome 不可用时整段跳过（不阻断构建）。
- **OG / Twitter 元数据**：官网首页与 `/routes/[id]/` 的 `openGraph.images` 改为 `/og/default.png` 与 `/og/{id}.png`（1200×630），并补 `twitter:card=summary_large_image`。`lib/og.ts` 在构建期用 `fs.existsSync` 判断 OG 卡是否存在，缺失则回退封面 webp，避免坏链。
- **归因埋点** `lib/analytics.ts`：首屏捕获 `utm_*` / `ref` / `src` / `channel` 存 localStorage；`track()` 统一附带来源参数 + path / referrer / lang / screen，经 `navigator.sendBeacon` 发到 `/api/track`（不支持则 fetch keepalive），永不阻断 UI；`<AnalyticsInit>` 挂根布局做首屏捕获。已埋事件：`download_click` / `focus_start` / `focus_complete` / `share_card` / `web_share`，对应「访问 → 完成率 → 分享率 → 下载率」漏斗。
- **自建 beacon** `functions/api/track.js`：Cloudflare Pages Function，POST `/api/track` 把事件（含 `cf.country` / `colo`）写入 Workers Logs，返回 204，无持久化。
- **下载引导** `components/DownloadButton.tsx`：点击先上报 `download_click`；**微信内**（UA 含 MicroMessenger）弹全屏「点击右上角 · 在浏览器中打开」遮罩（右上虚线箭头 + 说明 + 我知道了），**非微信**弹「App 即将上架，先用 Web 版体验」toast。已接入 `AppShell`、`MarketingShell`（导航「App 即将上架」）、`ExploreShell`（探索顶栏下载图标），统一入口。
- **成绩分享增强** `SettlementView`：生成成绩卡时上报 `share_card`；新增「系统分享」按钮，走 Web Share API 分享 PNG 并上报 `web_share`，不支持则回退下载。
- **Cloudflare Web Analytics 占位**：`layout.tsx` 读 `NEXT_PUBLIC_CF_ANALYTICS_TOKEN`，有值才注入官方 beacon 脚本；当前未配置 token（占位）。

### 与方案的差异 / 取舍

1. **OG 用 puppeteer 渲染而非 satori/canvas**：复用本机 Chrome + 系统字体（中文微软雅黑），零新增依赖、样式可控；satori 需额外 font/resvg 依赖且中文字体处理更繁琐。
2. **beacon 仅写 Workers Logs 不持久化**：纯静态无业务后端，V1 先打通「可观测 + 埋点」；接持久化存储 / 正式分析后置（可挂 R2 / D1 或第三方）。
3. **成绩分享以 PNG 系统分享为主**：沿用 P2 客户端 canvas 分享卡，不依赖服务端，符合无后端约束。

### 验证

- `npm run build` 通过：120 页静态导出；`public/og/` 37 张（36 路线 + default）。
- `npx tsc --noEmit` 0 error。
- 导出 HTML：首页 `og:image=/og/default.png`、详情页 `og:image=/og/{id}.png`，均带 `twitter:card=summary_large_image`。
- 真实 Chrome：官网导航下载按钮点击 → toast「App 即将上架…」且发出 `/api/track` 请求；微信 UA 打开应用详情 → 点下载 → 弹出「点击右上角·在浏览器中打开」遮罩；探索页顶栏下载按钮存在。截图：`web/.shots/p3/home-download-toast.png`、`wechat-guide.png`。

### 已知限制 / 上线前待办

- **`/api/track` 需 `wrangler pages deploy` 一并部署 `web/functions`**（Cloudflare Pages 约定读取项目根 `functions`）；本地静态预览 `scripts/preview.mjs` 不跑 Functions，本地埋点请求会 404（已静默）。
- **Cloudflare Web Analytics token 待填**：在 CF 面板建 Web Analytics 站点后把 token 注入 `NEXT_PUBLIC_CF_ANALYTICS_TOKEN` 重新构建。
- **Web Share 需 HTTPS**：线上 `pages.dev` 可用；本地 HTTP 下 `navigator.share` 不可用，自动回退下载。
- **OG 生成依赖本机 Chrome**：无 Chrome 时跳过，metadata 自动回退封面 webp。
- 埋点未持久化，仅部署期实时日志可见；正式分析接存储后置。

### P4

按用户 2026-12-07 决定**暂缓**：先验收 P3 分享 + 转化闭环，等真实转化数据（访问 → 完成 → 分享 → 下载）出来后再定 P4 方向（候选 collection 图鉴 或 全功能 Web Workers+vinext）。
