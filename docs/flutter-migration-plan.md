# FocusTrail Web → Flutter 迁移执行计划

> 版本：v2.4 ｜ 日期：2026-11-23 ｜ 开发模式：AI Agent 全程开发
> 目标平台：iOS + Android ｜ 复刻标准：功能 1:1 + 视觉高度还原
> 本文档同时作为后续 AI Agent 逐阶段执行的工程规范与验收依据。

## 修订记录

| 版本 | 变更摘要 |
|---|---|
| v1.0 | 初版：feature-first 分层、Riverpod + drift、阶段计划、验收标准 |
| v1.1 | ① 2.5D 地图改为「flutter_map 底图 + 自绘斜投影」，移除 maplibre_gl；② 新增 demo seed 策略；③ 明确后台/分心计时语义（温和修正，登记偏差）；④ 补齐平台能力（通知、海报保存分享、屏幕常亮）；⑤ 瓦片源抽象为可切换 provider；⑥ 修正 6 处事实误判（CSS 变量 9 组、内置标签 5 个、海拔剖面为 SVG、分析图表为 Widget、覆盖层为全屏页、瓦片非单一来源）；⑦ 补 15 项关键漏判（叙事引擎、免费版搁置上限、暗色封面反相、BaseModals 三件套、轨迹回放、隐藏交互清单、移动端适配等）；⑧ 导航收敛为单一来源；⑨ 新增附录 C 核心行为契约；⑩ 工期修订为约 5 周 |
| v1.2 | ① 依据官方能力矩阵重新选型：地图统一 `maplibre_gl`，移除 `flutter_map`；② 专注页改为 tilt 62 + `hillshade`/`color relief` + `fill-extrusion` 的 3D 导航风格；③ 探索/详情/档案/回放保持扁平并定制为「圆润简洁」；④ **撤回 v1.1 的两处错误判断**（「插件无法读样式层」「必须自绘」）——`getStyle/getLayerIds/setLayerProperties` 与 fill-extrusion 在 Android/iOS 均可用；⑤ 新增构建期样式生成 `tools/stylegen.mjs` 与地图样式契约（附录 C.8）；⑥ 工程期 33.5 → 34.5 人日 |
| v1.3 | 新增**附录 D 数据源成本与授权**（逐项矩阵、A/B/C 三档方案、上线门槛、attribution、隐性成本）；§2.1 瓦片行、风险登记簿、Phase 9 与附录 B 同步引用 |
| v1.4 | Phase 1 事实修正：`ROUTE_NARRATIVES` 实际为 10 路线 × 4 段 = 40 段（原文档误记 41） |
| v1.5 | Phase 2 完成：go_router 4 Tab + `OverlayController` 单一导航源 + BottomNav（explore 浮动、cabin 不透明）、`fullscreen_page` / `bottom_sheet` / `primary_button` 骨架、Onboarding 3 页（新增 `permission_handler 11.4.0` 通知权限）、430dp 画框与 Android 返回键关闭覆盖层；新增 5 条 Widget/集成测试 |
| v1.6 | 环境修复：① 删除损坏的 NDK 28.2 并让 AGP 重新安装，Android Debug 构建恢复；② `app/providers.dart` 改为条件导出（IO=drift，Web=内存态），Web 主入口可构建（`flutter build web --release` 通过），Web 仅作视觉预览且不持久化；③ `permission_handler` 锁定 11.4.0（其 Android 端 14.x 依赖 AGP 9 / Kotlin 2.3，与 Flutter 3.41 模板的 AGP 8.11 不兼容）；④ C 盘空间耗尽导致构件下载失败 → Gradle 用户目录迁至 `D:\GradleHome`（用户级 `GRADLE_USER_HOME`），`JAVA_HOME` 修正为 `D:\anzhuo1\jbr`；最终 `flutter build apk --debug` 产出 213MB APK |

| v1.7 | **Phase 3 完成**：① 出发配置全屏页（标签 CRUD / 正倒计时 / 3 档换算并即时持久化 / 4 通道混音 UI / 防分心 / 1×/60× / 3×700ms 倒计时）；② `FocusTimerEngine` 控制器（500ms/250ms tick、墙钟校准、生命周期温和暂停、5s 快照、里程碑 toast、目标 prompt、自动结算）；③ 专注视图（地图占位、混音 popover、结束确认、滑动 ≥96% 放弃、海拔天气条、进度条）；④ 结算页（统计、随笔/照片、奇遇明信片、纪念品翻转、720×960 海报预览/相册保存/分享）；⑤ 首页快照恢复卡与当前旅程；⑥ 新增 `FocusStore`（IO=drift / Web=内存）、`SettlementRepository` 事务、`clockProvider` 注入；⑦ 通知（`flutter_local_notifications 17.2.4`）、常亮（`wakelock_plus`）、相册/分享（`gal` / `share_plus`）与 Android desugaring / iOS Podfile 权限宏；⑧ 新增 9 条测试（Phase 3 共 115 条全绿），Web/APK 构建通过 |
| v1.8 | **Phase 4 完成**：① `shared/map` 基础设施（`trail_map` 五模式、`style_registry` 6→4 样式映射、`map_session` 预热/相机记忆/单实例登记、`viewport_route_filter` 视野拟合与筛选、`trail_layers` 轨迹/里程碑/标签数据、`tile_source_config` 瓦片源抽象）；② 轨迹三层（描边 / 未走虚线 / 已走实线）+ 里程碑圆点 + Flutter 覆盖层图钉/地标/徒步者脉冲；③ `ElevationProfile` CustomPainter（SVG 算法直译）；④ 探索页（搜索 / 三组筛选 / 6 区域预设 / 速览卡 / 可折叠轮播 / 图例，`ExploreController`）；⑤ `RouteDetailSheet`（封面/参数/地图预览/剖面/进度/里程碑定位/简介/解锁与搁置上限/重走）；⑥ 档案 footprint + 旅程列表 + 轨迹回放；⑦ `FocusStore.selectOrResumeRoute/restartCompletedRoute` 下沉，`unlockedRouteIdsProvider`；⑧ 新增 21 条测试（共 136 条全绿）；⑨ 海拔剖面 40 组逐点对拍基准并入 `golden_expectations.json`；⑩ Web release / Android debug 构建通过。偏差见附录 A 第 24–34 条 |
| v1.9 | **Phase 5 完成**：① 新增 `shared/map/focus_extras.dart`（`tilt 62` / 按里程分档缩放 / `easeCamera(linear)` 跟随 / terrarium `raster-dem` + `hillshade` + `color-relief` + `setLight` / 地平线渐变带 / 专注蓝色信标与轨迹光晕）；② `TrailMap` 专注模式改用 `nav_*`，相机随 `walkedMeters` 跟随、暂停冻结、60× 用 in-flight 合并避免排队；③ `FocusSessionView` 用真实 `TrailMap` 替换 Phase 3 自绘占位；④ `AnimationQuality.low` 回退 `soft_*` + tilt + hillshade（关闭 extrusion/color relief/光晕/脉冲）；⑤ `stylegen.mjs` 将 `nav_*` 的 `building-3d` 下探到 zoom 12；⑥ 新增 9 条测试（共 145 条全绿）；Web release / Android debug 构建通过。真机并排与帧率并入 Phase 9；偏差见附录 A 第 35–41 条 |
| v2.0 | **Phase 6 完成**：① 新增 `features/cabin`（`controller` / `ui/scene` / `ui/painters` / `ui/interactions`）：固定逻辑画布 430×760 + 等比适配、等距角房间几何；② 7 层 `CustomPainter`：地板木纹+地毯 → 墙/踢脚/顶帽 → 全景窗（日/月、云/星、三层山脊、窗框窗台盆栽）→ 7 件家具（含陈列件/旗帜/明信片/火焰档位）→ 角色 idle → 5 类摆件 → 光效粒子；③ `CabinStats` 单点派生附录 C.7（`baseTier` / `fireLevel` / 柜 `min(7,max(2,s+1))` / 旗 `min(5,max(2,c+1))` / 明信片 `min(4,max(1,e))` / 已解锁摆件去重）；④ 7 对象 2D 多边形命中、「按下抬升」+ 7 个跟随标签（badge、显隐开关）、HUD（昵称·Lv·昼夜文案·标签·商店）、底部 Dock 7 项、7 个动作映射（3 件套 / 3 本图鉴 / 档案 Tab）；⑤ 昼夜双调色板 + 每分钟刷新；⑥ `animationQuality=low` 或系统减弱动效关闭粒子/闪烁/idle 并显示降级提示；⑦ 新增 10 条测试（共 155 条全绿）；⑧ 顺带修复首页 320dp 文案溢出；Web release / Android debug 构建通过。偏差见附录 A 第 42–48 条 |
| v2.1 | **Phase 7 完成**：① `FocusStore` 扩展 Phase 7 门面（日记/照片/奇遇流、单路线解锁、Pro Demo、恢复购买、重放引导、重置/清空），IO=drift / Web=内存双实现；② 新增 `app/derived_providers.dart`（完成旅程、累计时长/里程、每日分钟、6 条成就、路线可解锁判定），业务口径全部走 Engine；③ 档案页「统计洞察 / 旅程档案」双视图 + `FocusAnalyticsPanel` 4 张 Widget 图表（KPI 四宫格、趋势柱+目标线、16 周热力、标签占比、24 小时分布）；④ 旅程报告改为 `TrekReportOverlay`（回放地图 + 3 指标 + 分段明细，替代 Phase 4 页级回放）；⑤ 基地三件套真实 CRUD（日记 40/500 字校验、影集 4 张预设图 + 删除、手账昵称与物件索引跳转）；⑥ 三本图鉴（纪念品 10 条、成就 6 条、奇遇 29 条含 4 类筛选与未解锁占位）；⑦ `shared/painting/postcard_painter.dart` 直译 Web SVG 母题 + 720×900 PNG，保存相册/系统分享，结算页复用同一 painter；⑧ 商店（Pro Demo、单路线买断、恢复购买、3s toast）；⑨ 设置 12 项（主题并持久化并联动 carto 样式、4 项地图样式、动画质量、换算率、每日目标夹取、宽限秒、分心判定、屏幕常亮、云同步 demo、JSON 分享导出、重放引导、恢复购买、重置/清空）；⑩ 主题单源收敛到 `settings.theme`；⑪ 新增 19 条测试（共 174 条全绿），`flutter analyze` 0 issue、`dart format` 全绿、Web release / Android debug 构建通过。偏差见附录 A 第 49–57 条 |
| v2.2 | **Phase 8 完成**：① `AmbientAudioService` 改为 App 级真实音频（`flutter_soloud 4.1.7` + Dart 侧离线 PCM 合成）：4 通道 4s 循环（brown/white 噪声 + 带通/低通 + LFO + 营火 380ms 随机爆裂预烘焙）、60ms 循环接缝交叉淡化、16-bit/44.1kHz WAV；② 通道增益 `0..1 × 0.45`、主增益 `0.28` 折入声部，铃音直出（对齐 Web 净响度）；③ 结算铃（sine 528/792/1056）与里程碑铃（triangle 660/880）预烘焙；④ 配置页试听 → 会话沿用（修复 Phase 3 占位未在会话启动的问题），离开即 `stop()`；⑤ iOS `UIBackgroundModes: audio` + `AVAudioSession .playback + .mixWithOthers`；⑥ 测试环境与 Web 预览使用静默后端；⑦ 新增 12 条测试（共 186 条全绿）。偏差见附录 A 第 58–65 条 |
| v2.3 | **Phase 9 完成**：① 附录 D.3 栅格门禁落地：删除 `TileSourceConfig` 与 Esri/OSM 直连模板，`mapStyle` 收敛为「随主题」单一矢量底图，设置页改为只读说明；② 原生启动屏（`flutter_native_splash 2.4.7` + 程序化山脊/轨迹/日轮标志；应用图标按用户决策保持默认）；③ 6 组 CustomPainter/导出图 Golden 基准（剖面明暗、明信片 720×900、海报 720×960、基地昼夜），Windows 参考环境生成并新增独立 CI job；④ 图片降采样补齐（Onboarding / 结算卡片 / 照片 lightbox）；⑤ 海报字体回退修复（中文不再缺字）；⑥ `flutter analyze` 0 issue、`dart format` 全绿、测试 185 条 + Golden 6 条全绿；⑦ Web release 与 Android release APK（133MB）构建通过。真机矩阵/帧率/通知/相册权限仍待设备复验，见附录 B |
| v2.4 | **地图底图改为标准路网**（用户决策）：Flutter 端弃用 `soft_*` / `nav_*` 自制矢量风格，`MapStyleRegistry` 统一返回 OpenFreeMap Liberty 标准路网远程样式；`satellite` / `topo` / `osm` / `carto_*` 旧值全部落到同一底图；设置与图层菜单文案改为「标准路网」；离线示意层配色随浅色底图反转。`flutter analyze` 0 issue，地图 / 专注 / 设置 27 条测试通过 |

---

## 1. 项目概述

### 1.1 迁移对象

现有 Web 项目为 React 19 + Vite + TypeScript 移动端风格应用（`src/` 约 31 个文件、370KB 源码），主题为「徒步风专注训练」：

| 维度 | 现状（已核对代码） |
|---|---|
| 界面 | 4 个主 Tab（home / explore / archive / cabin）+ 8 类覆盖层（路线详情、出发配置、专注会话、结算、商店、设置、3 本图鉴、基地三件套）+ 3 类抽屉（Explore 筛选、专注 More Menu、结束确认） |
| 数据模型 | `src/types/focustrail.ts` 共 29 个导出类型；另有 `TrailLandmark / MapRegionPreset` 定义于 `data/trailLandmarks.ts` |
| 状态 | 自定义 Context store（17 个持久化字段 + 31 个 action + 6 个派生选择器），localStorage 持久化 |
| 数据内容 | `routes(10 条, free5/iap4/pro1) / encounters(29) / trailJournals(10 路线 40 段叙事 + 4 个生成函数) / trailLandmarks(21 + 6 区域预设) / achievements(6)` 合计约 92KB |
| 3D 场景 | Three.js 程序化基地（`BaseDiorama3D` + `baseSceneBuilder`，64KB）。**现状为正交等距固定相机**（非透视斜视角）→ 已决策弃用，改为扁平 2.5D 场景（投影需重新设计） |
| 地图 | Leaflet（主地图，5 种 mode）× 1 个组件复用；MapLibre GL JS v6（专注页：terrarium DEM + terrain + sky + hillshade + fill-extrusion + pitch 62°）。Flutter 侧统一为 **maplibre_gl**：专注页保留 3D 导航质感，其余页面扁平化并做「圆润简洁」定制 |
| 音频 | Web Audio 实时合成 4 通道噪声（brown/white + biquad + LFO）+ 2 种铃音 |
| 2D 绘图 | Canvas 2D 3 处（奇遇明信片 720×900、结算海报 720×960、上传照片压缩）+ 海拔剖面为 **SVG** + 分析图表为 **div 布局** |
| 首启数据 | `createInitialState()` 内置 demo seed（16 会话 / 4 trek / 5 奇遇 / 3 日记 / 4 照片 / streak 5） |
| AI 依赖 | `@google/genai` 仅存在于 package.json，源码未使用 → **不迁移** |

### 1.2 迁移目标

1. **功能 1:1**：所有用户可见行为、交互流程、结算逻辑、成就系统与 Web 版一致（**唯一例外见附录 A**）。
2. **视觉高度还原**：深色/浅色双主题、设计 token、动效节奏神似复刻；基地页按参考图改为扁平 2.5D。
3. **代码工整、模块化、可维护**：feature-first + 全局 domain/data 分层，边界可被 CI 检查。
4. **数据全新开始**：不兼容 Web 版 localStorage 存量数据，但**保留 demo seed 首启体验**。

### 1.3 总体结论

难度：**中高（⭐⭐⭐⭐）**。技术风险已通过决策化解：地图统一 maplibre_gl（专注页 3D 导航 / 其余扁平定制）、扁平基地场景、离线 PCM 音频。剩余最高风险为「视觉还原度对拍」与「后台计时语义一致性」，均在 Phase 3/5 前置验证。

工期：**约 34.5 人日 ≈ 5 周日历时间**（AI 单线程，含返工缓冲），见 §9。

---

## 2. 技术选型

### 2.1 核心选型

| 关注点 | 选型 | 理由与边界 |
|---|---|---|
| 框架 / 语言 | Flutter 3.x stable + Dart 3（sound null safety） | 单代码库双端 |
| 状态管理 | **Riverpod**（手写 Provider + `riverpod_lint`；**不使用 riverpod_generator**） | 编译期安全；减少 build_runner 生成链与 AI 迭代冲突 |
| 数据库 | **drift**（SQLite），schema 迁移 + 单测 | 类型安全、迁移成熟；**不使用 freezed/json_serializable**（drift 已出数据类，domain 手写 immutable class） |
| 地图引擎 | **maplibre_gl**（0.28+，单一地图栈） | 探索/详情/档案/回放用**扁平模式**（tilt 0）；专注页用 **tilt 62 导航模式**；一套样式体系与图层 API，移除 `flutter_map` |
| 底图与样式 | **OpenFreeMap Liberty 标准路网**（远程 `https://tiles.openfreemap.org/styles/liberty`） | 探索/详情/档案/回放与专注页共用同一底图；标准 OSM 彩色路网，不随明暗主题反转；专注页叠加 3D 建筑 + hillshade；无 API key |
| 样式定制 | **运行期仅 `focus-*` / `trail-*` / `hiker-*` 图层**；不再对底图做运行期改色。`tools/stylegen.mjs` 与 `assets/mapstyles/*.json` 保留为设计资产与冒烟页输入，地图不再引用 | 避免上百次跨平台调用；主题切换不重建底图 |
| 2.5D 轨迹地图 | **maplibre_gl 专注模式**：tilt 62、bearing 跟随前进方向、`hillshade` + `color relief`（terrarium DEM）、`fill-extrusion` 建筑、多层轨迹（光晕/虚线/已走） | **缺** `setTerrain` 真实地形几何与 `setSky`（官方 Android/iOS 抛 `UnsupportedError`，见附录 A） |
| 瓦片来源与授权 | 矢量：**OpenFreeMap**（免费、无请求上限、允许商用、无 SLA）；DEM：**AWS terrarium**（免费、允许商用）；**栅格底图已全部移除**（satellite/topo/osm，附录 D.3 / 附录 A 第 66 条） | `MapStyleRegistry` 单点解析，替换矢量 provider 不改业务代码；成本、条款与三档方案见附录 D |
| 扁平基地场景 | **CustomPainter 分层绘制**（无第三方依赖） | 固定逻辑画布 + 等比适配；7 个交互对象 + 5 类摆件；命中测试用 Path/多边形 |
| 图像与图表 | Widget 组合（分析图 4 张）+ CustomPainter（明信片、海报、基地、海拔剖面）+ `PictureRecorder` 离屏导出 | 海拔剖面源自 SVG path 算法；图表需点选交互，不用 Canvas |
| 环境音频 | **flutter_soloud + Dart 侧离线 PCM 合成** | Web Audio 的 biquad+LFO 无法在 soloud 实时复刻 → 预烘焙 4~8s 缓冲循环播放 |
| 计时与生命周期 | 前台计时 + `AppLifecycleListener` + 500ms tick + 墙钟校准 + 5s 快照 | 见附录 C.2 语义定义 |
| 路由 | **go_router 仅承载 4 Tab**（`StatefulShellRoute` + `NoTransitionPage`） | 覆盖层统一由 `OverlayController`（Riverpod）状态驱动 → 单一导航源（§3 规则 6） |
| 动画 | 隐式/显式动画 + `AnimationController` | Web 仅 Onboarding 3 页有转场，覆盖层为瞬时挂载；CSS keyframes 需等价实现（hiker pulse、flame flicker、flame 阻尼） |
| 字体 | **打包 5 款字体到 assets** | Web 依赖 Google Fonts CDN；运行时下载会导致首帧闪烁与 Golden 不稳定 |
| 数据资产 | TS 数据**一次性脚本导出为 JSON** + 启动校验 | 禁止手抄；注意 `ROUTE_NARRATIVES` 未 export，需先补导出 |
| 依赖注入 | Riverpod Provider | — |
| 代码生成 | 仅 `drift_dev` + `build_runner` | 生成链最小化 |

### 2.2 明确不迁移项

- `@google/genai`（未使用）、`express` / `dotenv`（Web 构建服务）
- Three.js 全部（`BaseDiorama3D`、`baseSceneBuilder` 由扁平场景替代）
- `flutter_map` / Leaflet 栅格瓦片栈（无法去标签、改圆角、做 3D；统一由 maplibre_gl 承担）
- 栅格底图（satellite / topo / osm）与 Esri / OSM 公共瓦片（附录 D.3 决策：全部移除，仅保留 OpenFreeMap 矢量）
- localStorage 兼容层（决策：全新数据）
- `settings.dailyReminderEnabled` / `dailyReminderTime` / `lockScreenCountsAsDistraction`：保留字段以对齐模型，**不实现行为**（Web 端亦为死字段，无 UI）
- 本地上传照片（移动端改为预设图选择，见附录 A）

### 2.3 依赖清单（Phase 0 锁定版本并记录）

```yaml
dependencies:
  flutter_riverpod: ^x
  go_router: ^x
  drift: ^x
  sqlite3_flutter_libs: ^x
  maplibre_gl: ^x               # 0.28+，单一地图栈
  flutter_soloud: ^x            # Phase 8 引入
  path_provider: ^x
  intl: ^x
  collection: ^x
  share_plus: ^x                # Phase 7 引入
  gal: ^x                       # 保存海报/明信片到相册
  flutter_local_notifications: ^x
  permission_handler: ^x
  wakelock_plus: ^x             # 专注时屏幕常亮（增强项）
dev_dependencies:
  build_runner / drift_dev
  flutter_lints: ^x             # 配合自定义 analysis_options.yaml
  riverpod_lint: ^x
  mocktail: ^x
  # Golden 使用 flutter_test 内置 matchesGoldenFile（Windows 参考 job），
  # 不引入 alchemist / golden_toolkit。
```

> 不引入：`flutter_map`、`google_fonts`、`flutter_svg`、`freezed`、`json_serializable`、`riverpod_generator`。

---

## 3. Feature-first 目录结构

```
focustrail_flutter/
├── analysis_options.yaml           # flutter_lints + riverpod_lint + 严格规则
├── pubspec.yaml
├── assets/
│   ├── data/                       # 由 Web TS 导出的 JSON（一次生成，带 schema 校验）
│   │   ├── routes.json
│   │   ├── encounters.json
│   │   ├── narrative_segments.json # ROUTE_NARRATIVES（10 路线 / 40 段）
│   │   ├── trail_landmarks.json    # 含 MAP_REGION_PRESETS
│   │   └── achievements.json
│   ├── fonts/                      # 5 款字体（Plus Jakarta Sans / Noto Sans SC /
│   │                               #   Playfair Display / Noto Serif SC / JetBrains Mono）
│   ├── mapstyles/                  # 由 tools/stylegen.mjs 生成（Liberty 派生）
│   │                               #   soft_dark / soft_light（扁平·圆润简洁）
│   │                               #   nav_dark / nav_light（专注·导航质感）
│   └── images/                     # 9 张 jpg（约 8.8MB，需解码降采样）
├── lib/
│   ├── main.dart                   # WidgetsFlutterBinding、DB 打开、ProviderScope
│   ├── app/
│   │   ├── app.dart                # MaterialApp / 主题装配 / 路由挂载
│   │   ├── router.dart             # go_router：仅 4 Tab
│   │   ├── overlay_controller.dart # 覆盖层单一来源（detail/config/focus/settlement/modal/books）
│   │   └── theme/
│   │       ├── design_tokens.dart  # index.css 的 9 个变量 × 明暗两套
│   │       └── app_theme.dart      # ThemeData + 字体 + 动效曲线常量
│   ├── core/
│   │   ├── utils/
│   │   │   ├── geo.dart            # 直译 utils/geo.ts（haversine、累计表、插值、格式化）
│   │   │   ├── date_key.dart       # 本地日期 key、昨日判定、跨午夜归属
│   │   │   └── format.dart         # 距离/时长/MMSS（HH:MM:SS 规则）
│   │   ├── constants.dart          # ConvertRate、grace 选项、检查点、上限 240 分钟
│   │   └── widgets/                # 跨 feature 通用组件
│   │       ├── fullscreen_page.dart    # 全屏页骨架（返回头 + maxWidth 430 约束）
│   │       ├── bottom_sheet.dart       # 真·底部抽屉（筛选 / More Menu）
│   │       ├── primary_button.dart
│   │       ├── stat_pill.dart
│   │       └── inverted_image.dart     # 暗色下封面反相（ColorFilter.matrix + 0.85 opacity）
│   ├── shared/                      # 跨 feature 的业务共享层（禁止放 UI 页面）
│   │   ├── map/
│   │   │   ├── trail_map.dart          # 5 种 mode 的统一 MapLibreMap 组件
│   │   │   ├── map_session.dart        # 控制器生命周期：preWarm / pauseMap / 单实例约束
│   │   │   ├── style_registry.dart     # 6 种 mapStyle → asset 样式或栅格样式；auto 跟主题
│   │   │   ├── runtime_theme.dart      # getLayerIds + setLayerProperties（热切换/动态层）
│   │   │   ├── trail_layers.dart       # 轨迹（光晕/虚线/已走）/里程碑/徒步者/标签
│   │   │   ├── focus_extras.dart       # hillshade / color relief / fill-extrusion / 地平线色带
│   │   │   └── viewport_route_filter.dart  # onCameraIdle → 可见路线（onVisibleRoutesChanged）
│   │   └── painting/
│   │       ├── elevation_profile_painter.dart  # 源自 SVG path 算法
│   │       ├── postcard_painter.dart           # 720×900
│   │       ├── share_poster_painter.dart       # 720×960
│   │       └── export.dart                     # PictureRecorder → PNG → 相册/分享
│   ├── data/
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   └── tables/                 # 每表一文件（见 §4.2）
│   │   ├── repositories/
│   │   │   ├── trek_repository.dart
│   │   │   ├── session_repository.dart
│   │   │   ├── journal_repository.dart
│   │   │   ├── encounter_repository.dart
│   │   │   ├── catalog_repository.dart     # assets JSON 加载 + 校验 + 叙事段落
│   │   │   └── settings_repository.dart
│   │   └── seed/
│   │       └── demo_seeder.dart        # createInitialState 的 Dart 等价物
│   ├── domain/                         # 纯 Dart：禁止 import Flutter/material
│   │   ├── models/                     # 29 个类型 + TrailLandmark/MapRegionPreset
│   │   │   ├── route.dart / trek.dart / focus_session.dart
│   │   │   ├── encounter.dart / souvenir.dart / milestone.dart
│   │   │   ├── journal_entry.dart / trip_photo.dart / pending_moment.dart
│   │   │   ├── user_settings.dart / departure_config.dart
│   │   │   ├── settlement_result.dart / active_focus_snapshot.dart
│   │   │   ├── achievement.dart / landmark.dart / focus_tag.dart
│   │   │   └── enums.dart
│   │   └── services/
│   │       ├── settlement_engine.dart     # 直译 settleFocusSession
│   │       ├── trek_progress_engine.dart  # 里程换算、里程碑命中、奇遇判定、搁置上限
│   │       ├── narrative_engine.dart      # 叙事/天气/段落/moment 触发与拼装
│   │       ├── analytics_engine.dart      # heatmap / trend / tag / hourly（直译 analytics.ts）
│   │       ├── achievement_engine.dart    # 5 个成就进度
│   │       ├── streak_engine.dart         # 连续天数
│   │       └── focus_timer_engine.dart    # 计时状态机（含生命周期语义）
│   └── features/                       # 只允许 ui/ + controller/
│       ├── onboarding/
│       ├── home/
│       ├── explore/
│       ├── focus_session/
│       │   ├── ui/                     # FocusSessionView、focus_map_view（调 shared/map 的 focus 模式）
│       │   └── controller/
│       ├── settlement/
│       ├── cabin/
│       │   ├── ui/
│       │   │   ├── cabin_view.dart      # 场景容器 + 手势层 + HUD + Dock
│       │   │   ├── scene/               # 房间布局、家具与摆件清单（数据驱动）
│       │   │   ├── painters/            # floor / wall / furniture / character / props / particles
│       │   │   └── interactions/        # 命中测试 → 动作映射
│       │   └── controller/
│       ├── archive/
│       ├── collection/
│       ├── store/
│       └── settings/
└── test/
    ├── domain/                       # 引擎单测 + 对拍（覆盖率最高）
    ├── data/                         # drift schema、catalog 校验、seed 断言
    ├── features/…/widget_test.dart
    └── golden/                       # 关键界面回归基准
tools/
├── export_web_data.mjs               # 一次性：TS → assets/data/*.json
├── stylegen.mjs                      # 拉取 Liberty + 调色/隐藏规则 → assets/mapstyles/*.json
└── golden_expectations.mjs           # 批量生成引擎期望值（对拍基准）
```

### 分层规则（工程约束，CI 可检查）

1. `domain/` 为纯 Dart：禁止 import `flutter/material`，保证 100% 可单测。
2. `features/*` 之间**禁止互相 import**；跨 feature 复用下沉到 `shared/` 或 `core/`。
3. `features/*` 只允许 `ui/` 与 `controller/`，**禁止** feature 内建 `data/`、`domain/`。
4. UI 只依赖 Provider 与 domain 模型；禁止直接操作 drift（必须经 repository）。
5. 数据单向：UI → Controller(Notifier) → Engine/Repository → Database。
6. **导航单一来源**：`router.dart` 只负责 4 个 Tab；所有覆盖层由 `OverlayController` 状态驱动（禁止同时用路由与状态表示同一层）。
7. 覆盖层转场：由 `docs/page-transition-motion-design.md` 定义（`OverlayStage` 按页面关系分六类语法）；不再默认无转场。仅 Onboarding 使用页面内动画。
8. 全屏页宽度约束：`maxWidth 430dp` 居中（平板/折叠屏不拉伸），全屏页用 `fullscreen_page.dart`。
9. 每个 feature 目录附 `README.md`，写明对应 Web 源文件与本 feature 边界。

---

## 4. 数据层设计

### 4.1 静态目录数据（assets JSON）

| 产物 | 源 | 备注 |
|---|---|---|
| `routes.json` | `data/routes.ts`（`ROUTES`） | 10 条，含 milestones / souvenir / coordinates |
| `encounters.json` | `data/encounters.ts`（`TRAIL_ENCOUNTERS`、`DEFAULT_FOCUS_TAGS`） | 29 条奇遇；内置标签 5 个 |
| `narrative_segments.json` | `data/trailJournals.ts` 的 `ROUTE_NARRATIVES` | **当前未 export**，脚本前需补 `export` 或加 `export function getNarrativeCatalog()` |
| `trail_landmarks.json` | `data/trailLandmarks.ts` | 21 个地标 + 6 个区域预设（`bounds/maxZoom/label`） |
| `achievements.json` | `data/achievements.ts` | 6 条 |

要求：
- `CatalogRepository` 启动时加载并**结构/取值域校验**：枚举合法、`routes.length==10`、每个 route 的 milestones 严格按 km 递增且末位 `isFinish`、coordinates 非空且 lat/lng 在范围内、每个 route 有 4 段叙事（或 fallback 到 wugongshan）、奇遇 `milestoneIndex` 存在于对应 route、`cabinPropKey` 属于 5 个枚举值。
- 校验失败 **fail-fast** 并输出明确错误；校验逻辑同时写成单测。
- 图片路径：Web 使用 `/src/assets/images/xxx.jpg`，导出时统一映射为 `assets/images/xxx.jpg`，Dart 侧不再拼字符串。

### 4.2 drift 表结构

| 表 | 对应 Web 数据 | 说明 |
|---|---|---|
| `treks` | `treks: Trek[]` | `status / walkedMeters / focusSecondsTotal / distractionCount / abandonCount / startedAt / updatedAt / finishedAt / hitMilestoneIndices(JSON)` |
| `focus_sessions` | `sessions: FocusSession[]` | 统计与档案数据源；`tagId` **不加 FK**（删标签后仍需保留原 id） |
| `journal_entries` | `journalEntries` | 含 `sessionId / isAutoGenerated / locationLabel / elevationM` |
| `trip_photos` | `tripPhotos` | `imageUrl` 指向 assets 或压缩后的本地文件 |
| `unlocked_encounters` | `unlockedEncounters` | 含 `focusSecondsAtUnlock` |
| `focus_tags` | `focusTags` | 内置 5 个 + 自定义；删除仅允许自定义 |
| `unlocked_routes` | `unlockedRouteIds` | 一行一路线 id |
| `souvenirs` | `obtainedSouvenirIds` | 一行一 souvenir id |
| `app_settings` | `settings: UserSettings` | 单行表 |
| `app_state` | `hasSeenOnboarding / isPro / streakDays / lastActiveDate / lastTagId / lastTimerMode / activeFocusSnapshot(JSON)` | 单行 KV/强类型列 |
| —（不建表） | `dailyMinutesByDate` | 由 `focus_sessions` 聚合派生：按**本地 `endedAt`** 的日期分组求和 `round(effectiveSeconds/60)`；跨午夜归结束日 |

### 4.3 Riverpod Provider 分层

```
catalogProvider              → 启动加载一次的只读目录（routes/encounters/narratives/landmarks/achievements）
repositoryProvider(各表)      → drift 之上薄封装
streamProvider               → treks / sessions / journals / photos / unlocks / appState
engineProvider               → settlement / trekProgress / narrative / analytics / achievement / streak
overlayControllerProvider    → 覆盖层单一来源（routeDetail / departureConfig / focus / settlement / store / settings / books / baseModals）
featureControllerProvider    → 各 feature 瞬态 UI 状态（筛选条件、轮播折叠、选中项…）
```

> 映射原则：Web store 的**持久化字段 → drift + stream**；**瞬态字段 → Overlay/Feature Controller**。

### 4.4 Seed 策略（新增）

- `DemoSeeder` 严格照抄 `createInitialState()`：
  - 16 条 session（`sess-demo-0..15`，daysAgo/hour/minutes/tagId/distractCount/timerMode 全部对齐；`metersEarned = minutes*100`；`distractSeconds = distractCount*24`；countdown 才有 `plannedSeconds`）；
  - 4 条 trek：`wugongshan-classic(active, 9800m, hit[0])`、`fuji-yoshida(paused, 4200m, hit[0])`、`xiangshan-loop(finished, 12000m, hit[0..3])`、`gedisi-canyon(finished, 10000m, hit[0..2])`；
  - 5 条奇遇（xiangshan 3 + gedisi 2，含 `focusSecondsAtUnlock`）；
  - 3 篇日记、4 张照片（对应 4 个 `routeId` 与固定文案）；
  - `focusTags = 内置 5 个`；`unlockedRouteIds = 全部 free 路线`；`streakDays=5`；`lastActiveDate=今天`；`lastTagId=tag-work`；`lastTimerMode=countdown`；
  - 日期一律用「相对今天」生成（`daysAgo` + 固定 hour/minute），禁止硬编码绝对日期。
- 首启事务：`hasSeenOnboarding=false` 时不落库；Onboarding 完成后写入 seed（与 Web 首屏一致）。
- `resetDemoData()`：重建 seed，并保持 `hasSeenOnboarding=true`。
- 另提供「清空全部数据」路径（设置页），用于验证空态；空态文案需独立设计（Web 无此路径）。
- seed 断言单测：各表条数、trek 状态分布、`dailyMinutesByDate` 派生结果、`achievementProgress` 初始值必须与 Web 一致。

### 4.5 叙事引擎契约（新增，最高优先级）

`narrative_engine.dart` 必须与 `data/trailJournals.ts` 逐字一致（**确定性、无随机**）：

1. `segmentIndexForProgress(walked, total)`：`<0.25→0`、`<0.55→1`、`<0.85→2`、否则 `3`。
2. `weatherForRouteElevation(routeId, ele, segIdx)`：优先 `narratives[segIdx].weatherPool[0]`；无叙事时按 `4500/3200/1800/800` 分档；**注意**与 FocusSessionView 内的 `getAltitudeWeather`（4500/3200/1800/800 文案不同）是两套逻辑，均需保留。
3. `pickPendingMomentIfDue`：
   - 检查点 `[180, 480, 900, 1380, 2100, 3000]` 秒，索引 = `existingMoments.length`；`>=6` 或未到点返回 null；
   - `kind = count % 2 == 0 ? photo : journal`；
   - `weather = seg.weatherPool[count % len]`；
   - `placeHint = seg.placeLabel`；`briefHint` 两种模板固定；
   - `elevationM = round(currentElevationM)`；`triggerMeters = currentWalkedMeters`。
4. `assembleMomentOutputs`：
   - `effectiveSeconds < 120` 或（`abandoned && < 180`）→ 返回空；
   - `pendingMoments` 为空且 `>= 300s` → 合成 1 条 journal（elevation 取 `coordinates[0].ele`）；
   - journal：标题取 `journalTitles[idx % len]`，重复则 `${placeLabel} · ${timeLabel}手记`；正文 = `sensory\n\n${tagSentence}${reflection}（海拔约 {ele}m · {weather}）`；
   - `tagSentence` 按标签名包含「读/研、写/创、学/备、探」分支，否则默认句；`timeLabel` 按 5/10/14/18/22 点分档，`mood` 取对应 `moodAdj`；
   - photo：`photoUrl = seg.photoUrl`，重复则改取未被使用的其他段落 URL；`locationLabel = ${route.country} · ${placeLabel}`；
   - 所有产出带 `sessionId`、`isAutoGenerated=true`。
5. 单测：对 10 条路线 × 6 个检查点 × abandoned 真假，与 Node 脚本输出逐字段比对。

### 4.6 时间与本地化约定

- 所有「今天/昨天/日期 key」使用设备本地时间（`DateTime.now().toLocal()`），格式 `YYYY-MM-DD`（月日补零）。
- 会话归属日 = `endedAt` 的本地日期（与 Web 一致，含跨午夜）。
- 展示格式：`formatDistance`（<1000 → `N m`，否则 `X.XX km`）；`formatTimerMMSS`（≥1 小时出 `HH:MM:SS`，否则 `MM:SS`）；`formatDurationCompact`（`Xh Ym` / `N min`）。
- 语言：`zh_CN`，日期文案 `M月D日`；首页欢迎语使用 `Intl.DateTimeFormat('zh-CN')` 等价格式（需 `intl`）。

---

## 5. 阶段计划与验收标准

> 每阶段完成即提交（commit 粒度 = 阶段内一个可验收单元），验收全部通过才算关闭。
> AI Agent 执行方式：按阶段串行推进；阶段内无依赖模块可并行。
> 任一「与 Web 不一致」的行为必须先登记附录 A，再实现。

### Phase 0 — 工程地基（0.5 天）

**内容**：`flutter create`；建立 §3 骨架；`analysis_options.yaml`（flutter_lints + riverpod_lint + 严格规则）；`design_tokens.dart` 逐项对照 `index.css` 的 **9 个变量**（bg-canvas / bg-surface / bg-elevated / ink-primary / ink-secondary / ink-muted / hairline / cta-bg / **cta-ink**）× 明暗两套；`app_theme.dart`（字体族映射：正文 Plus Jakarta Sans + Noto Sans SC，serif 用 Playfair Display + Noto Serif SC，等宽用 JetBrains Mono + tabular figures）；5 款字体、9 张 jpg 与 4 份 mapstyles（`stylegen.mjs` 产物：soft/nav × 明暗）入库；GitHub Actions 跑通空测试。

**验收**
- [ ] `flutter analyze` 0 warning；`dart format` 全量通过
- [ ] 明暗主题 Demo 页：9 个色值与 CSS 一一对应（人工比对 + 截图归档）
- [ ] 字体三族在 `TextStyle` 中生效，数字为等宽表格数字
- [ ] **样式冒烟（真机）**：分别加载 `soft_dark` / `nav_dark`，用 `getLayerIds` 核验 `water / park / road / building / place` 存在且可见（防 Native 与 GL JS 的表达式差异导致整层静默丢弃）
- [ ] CI 绿

### Phase 1 — 数据与引擎（3 天）

**内容**：
1. `tools/export_web_data.mjs`：导出 5 份 JSON；**先给 `trailJournals.ts` 的 `ROUTE_NARRATIVES` 加导出**，并校验 10 路线 / 40 段。
2. `domain/models` 29 类型 + landmark/region preset（手写 immutable class：`==`/`hashCode`/`copyWith`）。
3. drift 全部表 + schema 测试 + 全量 repository + `DemoSeeder`。
4. 七大 Engine 直译：settlement / trek_progress / narrative / analytics / achievement / streak / focus_timer。
5. `tools/golden_expectations.mjs`：Node 侧批量生成期望值 JSON（10 路线 × 6 检查点 × 边界组合）。

**验收**
- [ ] JSON 校验单测通过：routes=10、encounters=29、narrative 路线=10/段=40、landmarks=21、预设=6、achievements=6、内置标签=5
- [ ] drift schema 测试通过（CRUD + v1→v2 迁移预留）
- [ ] **对拍通过**：结算、叙事、分析、成就与 Node 期望值逐字段一致（≥ 200 组用例）
- [ ] `seed` 断言：16 会话 / 4 trek（1 active、1 paused、2 finished）/ 5 奇遇 / 3 日记 / 4 照片 / streak=5 / 免费路线全解锁 / `achievementProgress` 初值正确
- [ ] domain 零 Flutter import（CI 检查）

### Phase 2 — 应用骨架与导航（1.5 天）

**内容**：go_router 4 Tab + `OverlayController`（单一导航源）；BottomNav（含 explore 浮动态）；`fullscreen_page` / `bottom_sheet` 骨架；Onboarding 3 页（含页面内过渡、通知权限请求）；4 个 Tab 占位页；安全区与 430dp 宽度约束；Android 返回键关闭覆盖层。

**验收**
- [x] 4 Tab 切换、浮动导航样式与 Web 一致
- [x] Onboarding 全流程走完并写 `hasSeenOnboarding`（随后触发 seed）
- [x] 覆盖层打开/关闭不产生路由栈异常（Widget 测试）
- [x] 平板/折叠屏下正文不超 430dp，安全区无遮挡

### Phase 3 — 核心专注闭环（5 天）★最高优先级

**内容**：
1. `DepartureConfigSheet`（全屏页）：标签选择/新建（输入上限 10，store 侧截断 12 需统一为 10，见附录 A）、删除自定义标签回退首个、正倒计时、预设 25/45/60/90/120 + 滑杆 5~240 step5、换算率 3 档（选择即写全局 `settings.convertRate`）、4 通道混音（推子下限 0.1）+ 试听、防分心开关、**3 × 700ms 出发倒计时**、预计里程与里程碑文案。
2. `FocusTimerEngine` + UI：500ms tick、墙钟校准、暂停停表、生命周期语义（附录 C.2）、快照 5 秒保存/恢复、恢复时组件重建。
3. `FocusSessionView`：地图占位（Phase 5 接入 maplibre 专注模式）、顶部状态条（路线 + 下一站）、倍速切换、混音 popover（全部静音/完成）、更多菜单、暂停遮罩、海拔+天气条、底部进度条、**滑动放弃（≥96%）**、结束确认弹窗、里程碑实时 toast + 双音铃、**目标达成 prompt（继续心流 / 扎营结算）**、countup 240 分钟自动结算、到达终点自动结算；按设置「专注时屏幕常亮」保持唤醒。
4. `SettlementView`：里程/进度/溢出文案、里程碑列表、奇遇明信片、日记与照片卡片、souvenir 卡片翻转、照片 lightbox、海报 720×960 生成 → 预览 → 保存相册/分享、「再走一次 / 返回首页」。
5. 目标达成系统通知（权限在 Onboarding 请求）。（iOS 接入真实通知时需在 Podfile 配置 `PERMISSION_NOTIFICATIONS=1`，其余权限宏置 0，保持「零位置采集」）

**验收**
- [x] 1x 与 60x 全流程：出发 → 专注 → 切后台 → 回前台暂停提示 → 继续 → 结束 → 结算（60x 自动化；切后台 > 宽限由 Widget 测试覆盖，1x 走同一状态机）
- [x] 杀进程重启可从 `activeFocusSnapshot` 恢复（首页快照卡 → 恢复计时，进度/暂停时长/分心数/待定 moment 均保留；Widget 测试覆盖）
- [x] 结算每个数字与 Phase 1 对拍结果一致（`IoFocusStore` 直接复用 `SettlementEngine`，新增落库/终点/放弃测试）
- [x] 到达终点、countup 240 分钟、手动结束、滑动放弃 四种出口均正确落库（终点/手动/放弃由 store+widget 测试覆盖，240 分钟阈值由引擎单测覆盖）
- [ ] 通知在授权后可送达；未授权时静默降级（代码与 Android 13 权限声明已完成，真机送达待 Phase 9 复验）
- [x] Widget 测试覆盖出发配置全部交互（标签 CRUD、换算档位持久化、正倒计时切换、1×/60×、3 秒倒计时进入专注）

### Phase 4 — 主地图与路线流（4.5 天）

**内容**：
1. `shared/map/trail_map.dart` 五模式（explore/preview/focus/footprint/replay），统一 `MapLibreMap`；`map_session.dart` 约束**同一时刻仅挂载一个地图实例**（切 Tab / 打开全屏覆盖层时 `pauseMap()`，离开即 dispose），启动时 `MapLibreMap.preWarm()`。
2. `style_registry.dart`：6 种 `mapStyle` → `soft_dark` / `soft_light`（auto 随主题）、`satellite`、`topo`、`osm`；asset 样式由 `tools/stylegen.mjs` 生成。
3. **探索页「圆润简洁」定制**（相对 Web 的设计偏差，已登记）：隐藏 POI 与次要地名、去掉建筑 extrusion、道路 `line-cap/line-join: round`、降低饱和度与对比、地标标签密度减半；专注模式才启用完整导航元素。
4. 轨迹三层（光晕 / 未走虚线 `dasharray` / 已走实线）、里程碑 symbol + 名称、徒步者 marker + 脉冲环、起终点标识；`tilt 0`（扁平）。
5. 相机：`fitBounds` 参数对齐 Web（explore padding 28 / maxZoom 4；footprint 16 / 3；preview 36 / 13；focus 13）；`animateCamera` 做 `flyTo` 焦点跳转。
6. `viewport_route_filter.dart`：`onCameraIdle` 计算视野内路线 → 轮播联动。
7. 样式/瓦片加载失败 → 计数并显示降级提示（不崩溃、保留轨迹）。
8. `ExploreMapView`：搜索、地区/难度/价格三组筛选、区域预设跳转、选中速览卡、可折叠轮播（`此区域 N 条路线`）、图例、筛选抽屉。
9. `RouteDetailSheet`（全屏页）：路线信息、地图预览、`ElevationProfile`（SVG 算法 → CustomPainter）、里程碑时间线、解锁状态、**免费版 3 条搁置上限提示**、重走。
10. `Archive` 的 footprint 与 replay 仅在此阶段打通地图模式（页面本身 Phase 7 完成）。

**验收**
- [ ] 10 条路线 × 明暗 × 起点/中点/终点与 Web 并排比对；探索页「更简洁」的差异已记录为设计偏差
- [x] 6 种样式切换正常（注册表 + 资产解析单测通过；真机并排视觉待 Phase 9）
- [x] 断网有降级提示且轨迹仍可绘制（样式加载 9s 超时 → 离线示意图层，见附录 A 第 26 条）
- [x] 视野移动时轮播列表同步变化；焦点跳转不越界（`fitBoundsCamera` 夹取 maxZoom，单测覆盖）
- [x] 「选择路线 → 详情 → 出发配置」全流程 Widget 测试
- [x] 海拔剖面与 Web SVG 输出逐点比对（10 路线 × 4 进度 = 40 组，误差 < 1e-6）
- [ ] 切 Tab / 覆盖层后无地图在后台继续渲染（`pauseMap` 生效，内存无泄漏）

> **Phase 4 自检（2026-11-22）**：`flutter analyze` 0 issue；`dart format` 全绿；测试 136 条全绿（新增 21 条：地图注册/视野/图层/剖面 17 条、探索流程 2 条、足迹回放 2 条）；`flutter build web --release` 与 `flutter build apk --debug` 通过。**未完成**：真机并排截图比对、断网实测、平台视图内存/掉帧复验 → 统一并入 Phase 9；`soft_*` 视觉参数如需再调，只改 `tools/stylegen.mjs` 并重跑样式冒烟。

### Phase 5 — 专注页 3D 导航地图（2.5 天）

**内容**：
1. Day 1 spike（单条路线）：`nav_dark/nav_light` 样式 + `tilt 62` + `bearing = 前进方向`；`hillshade` + `color relief`（terrarium DEM 源）；`fill-extrusion`（`building` 源层，`min_height/height` 表达式，`setLight` 常量打光）；轨迹三层 + 里程碑 + 徒步者；与 Web 截图并排比对，锁定参数与性能档位。
2. Day 2 接入会话：`focus_extras.dart` 装配；相机 `easeCamera(interpolation: linear)` 跟随（60x 不抖）；暂停时不推进；`animationQuality=low` 回退 `soft_*` 底图，关闭 extrusion / color relief / 光晕 / 脉冲（保留 hillshade 与俯仰，见附录 A）。
3. 天空与大气用背景色 + 地平线渐变带模拟（`setSky` 移动端不可用）。
4. 若低端机在 extrusion 下掉帧：降级为 `soft` 样式 + tilt + hillshade（保留轨迹与俯仰），并在阶段记录中写明。

**交付**
- `shared/map/focus_extras.dart`：`FocusCamera`（tilt/缩放/位姿）、`installFocusExtras`（DEM/hillshade/color-relief/打光/建筑可见性）、`FocusHorizonBand`、专注轨迹与配色常量。
- `shared/map/trail_map.dart`：专注模式解析 `nav_*`、初始相机 tilt 62 + 前进 bearing、`easeCamera(linear)` 跟随（in-flight 合并 + 暂停冻结）、专注轨迹光晕/描边/蓝色信标、地平线渐变。
- `features/focus_session/ui/focus_session_view.dart`：真实 `TrailMap` 替换 Phase 3 自绘占位，透传 `settings.mapStyle/theme/animationQuality` 与暂停态。
- `tools/stylegen.mjs`：`nav_*` 的 `building-3d` 下探到 zoom 12（长路线低缩放仍可见 extrusion）。

**验收**
- [x] 参数与代码路径完成：`tilt 62` / bearing / hillshade / color relief / extrusion / 轨迹三层 / 徒步者；真机并排截图并入 Phase 9（无模拟器环境）
- [x] tilt / bearing 平滑；60x 下相机不抖动、不越界（`easeCamera` 线性 + 仅在飞行结束后接受下一帧；单测覆盖位姿/方位角/缩放分档）
- [ ] 低端机 ≥ 30fps（含 extrusion）；`low` 模式达标（真机性能复验 → Phase 9）
- [x] 已知差异仅两条并已登记：无真实地形几何（轨迹不贴地）、无 sky/大气（以地平线渐变模拟）

> **Phase 5 自检（2026-11-22）**：`flutter analyze` 0 issue；`dart format --set-exit-if-changed .` 全绿；测试 145 条全绿（新增 9 条：专注相机 5 条 + 画质/配色/样式解析 3 条 + 离线专注图 widget 1 条）；`flutter build web --release` 与 `flutter build apk --debug` 通过。**未完成**：真机并排截图、iOS/Android 帧率与地形/大气观感复验 → 统一并入 Phase 9。若真机出现 color-relief 不支持，`installFocusExtras` 会自动降级为仅 hillshade（附录 A 第 38 条）。

### Phase 6 — 基地扁平场景（4.5 天）

**内容**：固定逻辑画布 + 等比适配；分层 painter（地板木纹 → 墙/踢脚 → 窗景（山脉/云/星）→ 家具 → 角色 → 摆件 → 光效/粒子）；**7 个交互对象**（desk / cabinet / photos / sofa / fireplace / maptable / postcardrack）与动作映射（日记 / 陈列柜 / 影集 / 基地手账 / 成就 / 档案 Tab / 奇遇册）；**5 类摆件**（marmot_figurine / crane_totem / ibex_carving / alpine_cairn / star_lantern）按已解锁奇遇出现；数值映射：陈列柜 `max(2, souvenir+1)`、地图桌旗帜 `min(5, completed+1)`、明信片架 `max(1, encounter)`、火焰 `fireLevel`（10h/100h 分档）、`baseTier`（完成 0/2/5 条）；本地时间昼夜（18–6）双调色板；7 个跟随标签（含 badge：日记/纪念品/照片/足迹/奇遇）+ `showLabels` 开关；hover/选中抬升 0.12；角色 idle（浮动/呼吸/转身）；HUD（基地名 + Lv + 昼夜文案 + 标签开关 + 商店）；底部 Dock 7 项（BottomNav 上方 74dp）；降级提示（低配关闭粒子）。

**验收**
- [x] 分辨率适配无变形、无溢出、标签不出界（自动化覆盖 320×640 / 390×844 / 1024×768；折叠屏与平板竖向并入 Phase 9 真机）
- [x] 7 个对象命中区域与视觉轮廓一致，逐一触发正确动作（命中单测 + 6 个覆盖层 + 档案 Tab 跳转）
- [ ] 昼夜两套调色板 Golden 通过；切换（本地时间跨 18 点模拟）联动全部元素（调色板与夜间文案已由单测/widget 覆盖，Golden 基准并入 Phase 9）
- [x] 摆件随奇遇解锁增量出现；陈列/旗帜/明信片数量与数据一致
- [x] 与 Web 交互点清单逐项核对（7 个，不是「床/书架/盆栽」）

> **Phase 6 自检（2026-11-22）**：`flutter analyze` 0 issue；`dart format --set-exit-if-changed .` 全绿；测试 155 条全绿（新增 10 条：数值映射/命中/等比适配 6 条，HUD·7 标签·Dock·7 动作映射 1 条，夜间文案 1 条，低画质降级 1 条，多分辨率 1 条）；`flutter build web --release` 与 `flutter build apk --debug` 通过。离屏渲染昼夜双图人工目视通过（房间结构、7 件家具、窗景与摆件均可辨认，无穿模/割裂）。**未完成**：Golden 昼夜基准、折叠屏/平板竖向真机、低端机帧率与内存复验 → 统一并入 Phase 9。场景视觉参数如再调，只需改 `ui/painters/*` 与 `scene/cabin_palette.dart`，命中多边形同步改 `scene/cabin_layout.dart` 的单测即可。

### Phase 7 — 档案与外围界面（6 天）

**内容**：
1. `ArchiveView`：stats/treks 双视图；统计聚合（总时长/里程/国家/山脉/连续天数）；按路线分组的徒步记录、报告模态、**轨迹回放**（1s 步进，`replayMeters` 0→全程，可重播）；空态。
2. `FocusAnalyticsPanel`：范围（日/周/月/年）+ 标签筛选；**4 张 Widget 图表**：14 天趋势柱（含每日目标线）、16 周热力（阈值 120/60/30/>0，点击单元格显示详情）、标签占比、24 小时分布（峰值 2 小时窗口）。数据口径见附录 C.6。
3. **BaseModals 三件套**（放在 `features/cabin/ui/modals`）：日记本（筛选/新建/删除/校验）、影集（预设图选择/大图查看/删除，**不做本地上传**）、基地手账（统计 + 改昵称）。
4. 三本图鉴：纪念品（按路线 + 详情）、成就（6 条进度）、奇遇（全部/野生动物/风景/已解锁 + 明信片详情 + 720×900 导出/分享）。
5. `StoreModal`：Pro 激活（demo）、单路线解锁（写 `unlocked_routes`）、恢复购买（返回已解锁数量）、toast。
6. `SettingsModal`：主题、地图风格、动画质量、换算率、防分心开关、宽限秒（0/10/20/60）、专注时屏幕常亮（默认开）、每日目标 ±15、云同步 demo（登录/退出 + `lastSyncedAt`）、重放引导、重置 demo 数据、清空数据；**主题切换联动 mapStyle**。

**验收**
- [x] 档案数据全部来自 drift stream；增删日记/照片即时生效
- [x] 回放可完整重播且与真实进度一致
- [x] 4 张图表口径与 Web 一致（用 seed 数据对拍数值）
- [x] 图鉴解锁状态与 Engine 判定一致（枚举测试）
- [x] 设置全部项生效并持久化，重启保持
- [x] 明信片/海报导出尺寸为 720×900 / 720×960，保存与分享可用
- [x] 明暗主题下封面图反相效果正确（ColorFilter + 0.85）

> **Phase 7 自检（2026-11-22）**：`flutter analyze` 0 issue；`dart format --set-exit-if-changed .` 全绿；测试 **174 条全绿**（新增 19 条：分析 KPI 3 条、档案统计视图 1 条、三件套 CRUD 4 条、图鉴筛选/进度 3 条、商店 3 条、设置 4 条、明信片 720×900 1 条；并更新档案/基地/导航测试以对齐 Phase 7 真实覆盖层）；`flutter build web --release` 与 `flutter build apk --debug` 通过。明信片/海报的「保存到相册 + 系统分享」在单测中用 PNG 尺寸与纸面像素校验，**真机权限与分享面板并入 Phase 9**；「设置全部项重启保持」由持久化单测 + 重新读取 `SettingsRepository` 覆盖，跨进程重启仍随 Phase 9 真机走查。

### Phase 8 — 环境音频（3 天）

**内容**：`AmbientAudioService`（App 级单例）：Dart 侧离线合成 4 通道 PCM（4s 循环；brown/white 噪声 + 带通/低通 + LFO 预烘焙 + 营火随机爆裂 380ms 衰减），soloud 循环播放；通道增益 0..1 × 0.45，主增益 0.28，切换常数 ≈0.12；`playCompletionChime`（sine 528/792/1056，间隔 0.14s）、`playMilestoneChime`（triangle 660/880，间隔 0.09s）。生命周期：配置页试听 → 进入会话沿用 → 离开即 `stop()`；iOS 后台播放（`UIBackgroundModes: audio` + 会话类别）、系统打断恢复策略。

**交付（v2.2）**
- `audio/ambient_audio_synth.dart`：4 通道噪声/滤波/LFO/爆裂 + 双音铃 + 16-bit WAV 编码；固定种子、60ms 循环交叉淡化；纯 Dart 可单测。
- `audio/ambient_audio_synth_runner*.dart`：后台 isolate 合成（Web 预览同步合成）。
- `audio/ambient_audio_backend*.dart`：`AmbientAudioBackend` 抽象、Soloud 后端（4 循环声部 + 铃音一次性声部）、静默后端。
- `audio/ambient_audio_service.dart`：混音状态、串行队列、PCM 预热、`resume/stop/dispose`、测试环境自动静默。
- `main.dart` 启动空闲预热 PCM；`FocusSessionController` 会话启动沿用混音，回前台 `resume()`；配置页启动跳转时不再抢先 `stop()`。
- iOS `Info.plist` / `AppDelegate.swift`：后台音频与混音会话类别。

**验收**
- [x] 4 通道独立混音、滑杆实时生效（PCM 预烘焙 + 120ms 音量过渡；通道/接缝/铃音单测通过）
- [ ] 真机无爆音/断点（波形峰值与循环接缝单测通过；真机听感并入 Phase 9 设备走查）
- [x] iOS 锁屏与后台持续播放的代码路径：`UIBackgroundModes: audio` + `AVAudioSession .playback/.mixWithOthers`（真机待验）
- [x] Android 后台策略记录：无前台服务，进程存活时继续播放，被系统回收即停止（附录 A 第 64 条）
- [x] 耳机拔插/来电打断后的恢复语义：回前台与下一次混音调整时重放无效声部（附录 A 第 63 条）
- [x] 铃音与 Web 音高/时序一致（合成参数、时长与峰值单测；人耳/频谱归档待设备）

> **Phase 8 自检（2026-11-23）**：`flutter analyze` 0 issue；`dart format --set-exit-if-changed .` 全绿；测试 **186 条全绿**（新增 12 条：合成/WAV/确定性/接缝 4 条、增益映射 1 条、服务队列/停止/铃音/恢复/异常/静默 7 条）；`flutter build web --release` 与 `flutter build apk --release` 通过。**未完成**：真机听感、iOS 后台/打断、Android 设备切换与功耗 → 统一并入 Phase 9 设备走查。

### Phase 9 — 打磨与发布（4 天）

**内容**：视觉基准与 Golden 全量回归；真机矩阵（iOS/Android 各 ≥2）；性能（冷启、列表滚动、会话功耗、场景帧率）；空态/错误态/离线降级；App 图标与启动屏；`build ipa/apk`；按**附录 D.3** 完成数据源授权门禁（satellite 取舍、key 配置、attribution、降级预案）。

**交付（v2.3）**
- **数据源门禁**：按用户决策移除全部栅格底图（satellite/topo/osm），`MapStyleRegistry.layerOptions` 仅保留「随主题」；删除 `TileSourceConfig` 与 Esri / OSM 直连模板；设置页「地图底图」改为只读说明（12 → 11 项）。
- **Golden**：`test/golden/visual_baseline_test.dart` 覆盖海拔剖面明暗、明信片 720×900、海报 720×960、基地白天/夜间；`test/golden/goldens/` 归档 6 张基准；`dart_test.yaml` 声明 `golden` tag；CI 新增 Windows 参考 job（主 job `--exclude-tags golden`）。
- **启动屏**：`tools/generate_splash_art.ps1` 程序化生成山脊/轨迹/日轮标志；`flutter_native_splash 2.4.7` 输出 Android（含 Android 12）与 iOS 全套资源；应用图标按用户决策保持默认。
- **降级与资源**：离线示意层与「地图离线模式」提示复核；Onboarding、结算卡片与照片 lightbox 补齐 `cacheWidth`；海报 `fontFamilyFallback` 修复中文缺字。
- **构建**：`flutter build web --release` 与 `flutter build apk --release`（133MB，使用模板 debug 签名，未配置上架证书）；iOS `ipa` 需 macOS/Xcode，列为设备项。

**验收**
- [x] 自动化项：`flutter analyze` / `dart format` / 测试 185 条 / Golden 6 条 / Web release / Android release 全绿
- [x] 无 P0/P1；P2（真机听感、帧率、通知送达、相册权限、折叠屏）入 backlog
- [ ] 真机矩阵与性能（iOS/Android 各 ≥2、冷启/滚动/功耗/帧率）
- [ ] 产物安装启动，完成「新用户全流程」与「demo 满态」走查
- [x] 数据源授权门禁：无直连 Esri/OSM 公共瓦片，attribution 完整，栅格设置项已移除

> **Phase 9 自检（2026-11-23）**：`flutter analyze` 0 issue；`dart format --set-exit-if-changed .` 全绿；`flutter test --exclude-tags golden` **185 条全绿**；`flutter test --tags golden` **6 条全绿**（Windows 参考环境）；`flutter build web --release` 与 `flutter build apk --release` 通过（APK 133MB，NDK 27.0.12077973 由 flutter_soloud 引入）。**设备侧未完成**：真机矩阵、帧率/功耗、通知与相册权限、折叠屏 → 保留在附录 B，需在 macOS/真机环境补跑。

---

## 6. 模块映射清单（Web → Flutter）

| Web 源文件 | Flutter 归属 | 阶段 | 备注 |
|---|---|---|---|
| `types/focustrail.ts` | `domain/models/*` | 1 | 29 个导出类型，逐类型核对 |
| `store/useAppStore.tsx` | drift 表 + 七大 Engine + Controllers | 1/3 | 17 持久化字段 → 表/state；40 个方法逐个映射 |
| `data/routes.ts` | `assets/data/routes.json` | 1 | 10 条（free5/iap4/pro1） |
| `data/encounters.ts` | `assets/data/encounters.json` | 1 | 29 条 + 内置 5 标签 |
| `data/trailJournals.ts` | `assets/data/narrative_segments.json` + `domain/services/narrative_engine.dart` | 1 | **非纯数据**，需补导出 + 移植 4 个函数 |
| `data/trailLandmarks.ts` | `assets/data/trail_landmarks.json` + `models/landmark.dart` | 1/4 | 21 地标 + 6 区域预设 |
| `data/achievements.ts` | `assets/data/achievements.json` | 1 | 6 条 |
| `utils/geo.ts` | `core/utils/geo.dart` | 1/4 | 单测对照 |
| `utils/analytics.ts` | `domain/services/analytics_engine.dart` | 7 | 4 类统计口径 |
| `utils/ambientAudio.ts` | `features/focus_session/audio/ambient_audio_service.dart` | 8 | 离线 PCM |
| `utils/baseSceneBuilder.ts` | **废弃** → `features/cabin/scene`（数据驱动布局） | 6 | 家具/摆件清单化 |
| `components/BottomNav.tsx` | `app/router.dart` + `core/widgets` | 2 | 含 explore 浮动 |
| `components/OnboardingFlow.tsx` | `features/onboarding` | 2 | 3 页 + 通知权限 |
| `components/HomeView.tsx` | `features/home` | 2 | 目标环、继续徒步、快照恢复卡、推荐路线 |
| `components/ExploreMapView.tsx` | `features/explore` | 4 | 搜索/筛选/轮播/预设 |
| `components/TrailMap.tsx` | **`shared/map/trail_map.dart`**（maplibre_gl） | 4 | 5 种 mode，扁平；跨 feature 复用 |
| `components/RouteDetailSheet.tsx` | `features/explore/ui`（**全屏页**） | 4 | 非底部抽屉 |
| `components/ElevationProfile.tsx` | `shared/painting/elevation_profile_painter.dart` | 4 | 源自 SVG path |
| `components/DepartureConfigSheet.tsx` | `features/focus_session/ui`（**全屏页**） | 3 | 3×700ms 倒计时 |
| `components/FocusSessionView.tsx` | `features/focus_session/ui` | 3 | 见 §5 Phase 3 清单 |
| `components/FocusTrailMap25D.tsx` | `shared/map/focus_extras.dart` + `features/focus_session/ui/focus_map_view.dart` | 5 | maplibre 专注模式：tilt 62 + hillshade/color relief + extrusion；无 terrain/sky |
| `components/SettlementView.tsx` | `features/settlement` | 3 | 含海报与分享 |
| `components/HomeCabinView.tsx` | `features/cabin/ui/cabin_view.dart` | 6 | 7 对象 + 3 modals + Dock |
| `components/BaseDiorama3D.tsx` | **废弃** | 6 | 扁平场景替代 |
| `components/BaseModals.tsx` | `features/cabin/ui/modals`（3 件套） | 7 | 完整 CRUD，非骨架 |
| `components/ArchiveView.tsx` | `features/archive` | 7 | 含报告与轨迹回放 |
| `components/FocusAnalyticsPanel.tsx` | `features/archive/ui/widgets` | 7 | 4 张 Widget 图表 |
| `components/CollectionModals.tsx` | `features/collection` | 7 | 3 本图鉴 |
| `components/EncounterPostcard.tsx` | `features/collection/ui` + `shared/painting/postcard_painter.dart` | 7 | 卡片 + 720×900 导出 |
| `components/StoreModal.tsx` | `features/store` | 7 | demo IAP |
| `components/SettingsModal.tsx` | `features/settings` | 7 | 12 项设置（含 1 项移动端新增） |
| `index.css` 变量 | `app/theme/design_tokens.dart`（9 组 × 明暗） | 0 | 含 `--cta-ink` |
| `index.css` keyframes | `app/theme/motion.dart`（hikerPulse / flameFlicker 等价） | 4/6/9 | 另含 `duration-300/500` 曲线 |
| `index.html` 字体 | `assets/fonts` + `app_theme` | 0 | 打包，非运行时下载 |

---

## 7. 质量保障

### 7.1 测试策略

| 层 | 工具/方式 | 覆盖要求 |
|---|---|---|
| Engine 单测 | `flutter_test` + mocktail | 七大 Engine **全分支**；结算/叙事/分析以 Node 期望值对拍（≥200 组） |
| 数据层 | drift schema + JSON 校验 + seed 断言 | CRUD、迁移、资产 fail-fast、seed 与 Web 一致 |
| Widget 测试 | `flutter_test` | 每 feature ≥1 条主流程（出发→结算、路线选择、图鉴解锁、设置修改、日记 CRUD） |
| Golden 回归 | `flutter_test` 内置 `matchesGoldenFile` + 打包字体 + 固定 `TargetPlatform`/`textScaleFactor`（Windows 参考 job） | 主题 token、海拔剖面、明信片、海报、基地昼夜、关键界面 |
| 视觉基准 | **Playwright 截图（Web 侧）** | 430×932，明/暗 × 15 个关键状态，字体与瓦片固定，归档为设计基准（不进 CI，人工并排比对） |
| 真机验收 | Phase 9 手工清单 | 附录 B |

**覆盖率门槛**：`domain/` ≥ 90%，整体 ≥ 60%（CI 强制）。

### 7.2 CI 检查项（PR 必须全绿）

1. `dart format --set-exit-if-changed .`
2. `flutter analyze`（0 warning，含 riverpod_lint）
3. `flutter test --coverage` + 覆盖率门槛
4. `flutter build apk --debug`（编译健康）
5. 分层约束脚本：`domain/` 禁 import Flutter；`features/*` 禁互相 import；`features/*` 禁出现 `data/`/`domain/` 目录
6. 资产一致性：由 `test/data/` 下的 catalog 校验单测保证（条目数、枚举、递增、路径映射）
7. Golden 回归：`flutter test --tags golden`（Windows 参考 job）；基准变更必须 `--update-goldens` 并在 PR 说明

### 7.3 工程规范（AI Agent 协作约束）

- **提交粒度**：一个可验收单元一个 commit；message 格式 `phase(N): 模块 - 变更摘要`。
- **禁改清单**：
  - 不得绕过 Engine 在 UI 计算业务数值；
  - 不得在 feature 间私拉 import；
  - 不得手抄 Web 数据；
  - 不得同时用路由与状态表示同一覆盖层；
  - 不得引入 `maplibre_gl` / `freezed` / `riverpod_generator` / 运行时字体下载。
- **决策留痕**：任何「与 Web 不一致」的实现必须登记附录 A（原因 + 确认人 + 影响面）。
- **阶段自检**：阶段结束输出验收清单勾选结果 + 新增测试数，人工确认后进入下一阶段。
- **对拍优先**：涉及数值的改动，先跑 `golden_expectations.mjs` 再改 Dart。

---

## 8. 风险登记簿

| 风险 | 概率 | 影响 | 对策 |
|---|---|---|---|
| 专注页缺真实地形几何与天空（Android/iOS 的 `setTerrain/setSky` 抛 `UnsupportedError`） | 高 | 中 | `hillshade` + `color relief` + tilt 补偿；并排比对并登记差异；跟踪 MapLibre Native `feature/terrain3d` 进展 |
| 多地图实例性能（Android platform view） | 中 | 中 | 单实例约束 + `pauseMap()` + 及时 dispose；`MapLibreMap.preWarm()`；Phase 4 专项验收 |
| 栅格瓦片商用不合规（Esri / OSM 公共瓦片） | ~~高~~ | 高 | **已消除**：Phase 9 按 D.3 移除全部栅格底图，仓库无直连模板（附录 A 第 66 条） |
| OpenFreeMap 无 SLA / 服务波动 | 中 | 中 | 失败降级（保留轨迹）；在 `style_registry.dart` 单点替换矢量 provider；必要时自托管 |
| DEM 依赖直连 S3 | 低 | 低 | 按附录 D.4 准备 fallback；失败时关闭 hillshade / color relief |
| 探索页「圆润简洁」定制偏离 Web 视觉 | 低 | 低 | 已登记为设计偏差；以并排截图确认可接受 |
| 结算/叙事分支遗漏 | 中 | 高 | Node 批量期望值对拍 + 全分支覆盖 |
| 基地扁平场景观感不达预期 | 中 | 中 | Phase 6 先做单家具风格原型；家具/摆件清单数据驱动便于调整 |
| 后台计时语义与 Web 不一致 | 中 | 中 | 附录 C.2 明确「≤宽限计入 / >宽限不计」，净效果对齐；专项测试矩阵（前台↔后台、杀进程、跨日、60×） |
| iOS 后台音频审核 | 低 | 中 | Phase 8 真机专项；不依赖定位；`audio` 背景模式用途明确 |
| Web Audio → 离线 PCM 音色差异 | 中 | 低 | 允许微调并登记；不影响功能判定 |
| Golden 基准不稳定（字体/平台） | 中 | 中 | 字体打包 + 固定平台与缩放；只用 CI 单一平台回归 |
| 图片内存压力（9 张 ≈8.8MB） | 中 | 中 | `cacheWidth` 降采样 + 列表缩略图；Phase 9 真机压测 |
| 生成链拖慢迭代 | 中 | 低 | 仅 drift 一套生成器；锁定版本 |

---

## 9. 里程碑总览

| 里程碑 | 阶段 | 累计 |
|---|---|---|
| M1 骨架可跑 | Phase 0–2 | ~5 天 |
| M2 核心闭环（可完整专注一次并结算） | Phase 3 | ~10 天 |
| M3 地图完整（主地图 + 专注 3D） | Phase 4–5 | ~17 天 |
| M4 全功能对齐（基地/档案/图鉴/音频） | Phase 6–8 | ~30.5 天 |
| M5 可发布 | Phase 9 | ~34.5 人日 ≈ **5 周日历时间** |

---

## 附录 A — 偏差决策记录

| 日期 | 偏差内容 | 原因 | 净效果 / 状态 |
|---|---|---|---|
| 2026-11-21 | 基地页由 Three.js 正交等距场景改为扁平 2.5D 场景 | 降低最大技术风险，加速交付；参考图风格确认 | 视觉重构，交互语义保留 / 已确认 |
| 2026-11-21 | 不迁移 Web 版 localStorage 存量数据 | 用户决策：全新数据 | 保留 demo seed 以保证首启观感 / 已确认 |
| 2026-11-21 | 移除 `@google/genai` 依赖 | Web 源码未使用 | 无影响 / 已确认 |
| 2026-11-21 | **专注页 3D 地图改用 `maplibre_gl`**（tilt 62 + hillshade/color relief + fill-extrusion + 运行期改色），不引入 `flutter_map` | 官方能力矩阵：fill-extrusion / hillshade / color relief / getStyle / setLayerProperties 在 Android、iOS、Web 均可用；`setTerrain` / `setSky` 仅 Web（Android/iOS 抛 `UnsupportedError`） | **保留真实矢量底图、俯仰、3D 建筑、山体阴影与运行期配色**；缺真实地形几何与天空，轨迹不贴地；v1.1 的自绘斜投影方案作废 / 已确认 |
| 2026-11-21 | 探索/详情/档案/回放地图保持扁平（tilt 0），底图定制为「更圆润简洁」 | 用户决策：探索页需要更简洁的视觉，允许偏离 Web | 隐藏 POI 与次要地名、去建筑 extrusion、圆角道路、低饱和；功能不变，视觉差异已登记 / 已确认 |
| 2026-11-21 | 计时语义：离开 ≤ 宽限计入、> 宽限不计入并暂停 + 记分心 | 替代 Web 的「先累计再回滚」写法 | **净效果与 Web 一致（1x 与 60x 均一致）**，且消除 Web 的 `Math.max(0)` 边界扣减与 visibilitychange 竞态 / 已确认 |
| 2026-11-21 | 影集不做本地上传，仅预设图 | 移动端相册权限与压缩链路不在本期范围 | 功能收敛；入口保留预设图选择 / 已确认 |
| 2026-11-21 | 专注时屏幕常亮 | Web 无此能力，移动端增强 | 新增开关，默认开启 / 已确认 |
| 2026-11-21 | `overflowMeters` 文案照抄 Web | Web 文案称「已计入累计总里程」，但 `totalWalkedMeters` 为 treks 求和、`walkedMeters` 已 clamp，实际未计入 | **照抄实现与文案（1:1 优先）**；若后续产品决定修正，需同时改成就口径 / 已确认 |
| 2026-11-21 | `ach-zero-distract` 文案「连续 5 次」照抄，实现为「累计 5 次」 | 与 Web 行为一致 | 照抄，不改文案（1:1 优先） / 已确认 |
| 2026-11-21 | 标签名长度上限统一为 10 | Web 输入框 `maxLength=10`，store 截断 12 | 统一取 10，避免两处不一致 / 已确认 |
| 2026-11-21 | 矢量底图改用 OpenFreeMap（Liberty 派生），栅格底图沿用并在上架前替换 | 去除 CARTO 免费域名依赖；栅格授权风险需 key 管理 | `TileSourceConfig` 抽象，替换不改业务代码 / 已确认 |
| 2026-11-21 | **Phase 0 版本锁定为 Flutter 3.41.9 / Dart 3.11.5 / Riverpod 2.6.1 / maplibre_gl 0.27.1** | 本机 SDK 低于 maplibre_gl 0.28（需 Flutter 3.44+）与 Riverpod 3（需 Dart 3.12+）下限；升级需下载约 1.8 GB SDK | 功能不受影响（0.27.1 已含 Web / extrusion / hillshade / getLayerIds）；**Phase 5 前升级并重跑 Phase 0 冒烟** / 已确认 |
| 2026-11-21 | 启用 **Web 平台仅作预览与对拍目标**，不列入上架范围 | 便于在无模拟器环境验证地图与视觉；maplibre_gl Web 由 MapLibre GL JS 渲染 | 已用无头 Chrome 验证 soft_dark（96 层）与 nav_dark（107 层、tilt 62 + extrusion）通过；移动端仍需真机复验 / 已确认 |
| 2026-11-21 | Web 主入口使用内存态 Provider（`app/providers.dart` 条件导出，不持久化） | drift/sqlite3 依赖 `dart:ffi`，Web 无法直接打开 SQLite；条件导出避免复制 UI | Web 可预览 4 Tab 与 Onboarding（刷新重置），移动端行为不变；后续若需 Web 持久化再引入 drift wasm / 已确认 |
| 2026-11-21 | `soft_*` 保留 2D `building` 填充（opacity 0.55）、仅关闭 `building-3d` extrusion | C.8「关闭 building（不画 extrusion）」在实现上解释为不画 extrusion；保留填充可满足 building 层冒烟与低缩放可读性 | 视觉仍为简洁圆润；若 Phase 4 并排比对认为建筑干扰，可改为 `visibility:none` / 已确认 |
| 2026-11-21 | `soft_*` 道路 `line-opacity` 取 0.42（C.8 写 0.28） | 暗色底图下 0.28 几乎不可见，已用 Web 截图验证 | 保留圆润低饱和方向；Phase 4 与 Web 并排比对时定稿 / 已确认 |
| 2026-11-21 | 两套样式均隐藏 `highway-shield-*` / `road_shield_us` | 公路盾牌属于驾车语义，且 Liberty 的 shield filter 在 MapLibre GL JS 6 产生 null 警告 | 减少视觉噪声与控制台噪声，徒步场景无功能损失 / 已确认 |
| 2026-11-22 | Phase 3 的 4 通道混音与双音铃以 `AmbientAudioService` 占位实现（推子/静音/铃音调用点全部打通，**暂无声音**） | 音频合成属于 Phase 8（flutter_soloud + 离线 PCM），提前实现会跨阶段引入音频依赖 | 功能与状态语义完整；Phase 8 替换实现即可，不改业务代码 / 已确认 |
| 2026-11-22 | 结算页暂不渲染海拔剖面 | `ElevationProfile` 的 SVG 算法与 `shared/painting` 在 Phase 4 交付 | 结算核心数字与卡片完整；Phase 4 接入后补齐 / 已确认 |
| 2026-11-22 | 结算页奇遇明信片仅展示，720×900 导出暂缓 | 明信片导出与图鉴同属 Phase 7（`postcard_painter` + 分享） | Phase 3 交付明片视觉与内容；导出入口随 Phase 7 图鉴补齐 / 已确认 |
| 2026-11-22 | 专注页地图为自绘示意占位，非真实地图 | Phase 5 才接入 maplibre 专注模式（tilt 62 + hillshade / relief / extrusion） | 轨迹、徒步者、海拔与进度语义已就位；Phase 5 直接替换视图 / 已确认 |
| 2026-11-22 | 测试注入 `clockProvider` 控制墙钟；`ScreenAwake` 仅在 Android/iOS 实际调用 | Widget 测试无法依赖真实时间与平台通道 | 计时/结算/恢复可确定性测试；真机常亮行为不变 / 已确认 |
| 2026-11-22 | **栅格底图默认不启用**：`satellite` / `topo` / `osm` 回退为 `nav_dark` / `soft_light` / `nav_light`；保留 6 个设置项 | 附录 D.2 A 档：开发期不直连 Esri / OSM 公共瓦片 | 设置项与切换逻辑 1:1；视觉以矢量替代（图层菜单标注「替代」）；Phase 9 按 D.3 门禁启用 `--dart-define=FOCUSTRAIL_RASTER_TILES=true` 并换合规源 / 已确认 |
| 2026-11-22 | 路线起点图钉、地名标签、地标徽标、徒步者脉冲由 **Flutter 覆盖层**绘制，不用 GL symbol 层 | OpenFreeMap 的 `Noto Sans Regular` 字形不含 CJK 范围（`19968-20479.pbf` 404），symbol text 无法显示中文；覆盖层同时复刻 Web `divIcon` 与脉冲环 | 标签可读、像素样式与 Web 对齐；相机移动时标签经 `toScreenLocationBatch` 每 90ms 重投影（可感知轻微延迟） / 已确认 |
| 2026-11-22 | 地图降级判定改为「样式加载 9s 超时」并显示离线提示 | `maplibre_gl` 未暴露 tileerror 回调，无法按瓦片失败数判定 | 样式/瓦片整体失败均有提示；单瓦片失败不提示（Phase 9 真机复验） / 已确认 |
| 2026-11-22 | 无平台视图时（单测 / Windows 桌面）渲染 `CustomPainter` 离线示意图层 | Widget 测试无法渲染 AndroidView/UiKitView；桌面非目标平台 | 轨迹、已走比例、里程碑、徒步者仍可见；探索/详情/足迹流程可确定性测试 / 已确认 |
| 2026-11-22 | 地图单实例采用「`active` 条件 + `MapSession` 登记」的软约束（debug 仅告警） | 样式切换时新旧平台视图可能在同帧短暂共存；硬 assert 会误伤切换动画 | 业务层切 Tab / 全屏覆盖层必定卸载当前地图；测试断言活跃 `TrailMap` 恰好 1 个 / 已确认 |
| 2026-11-22 | 探索页筛选抽屉打开时**不暂停**地图，仅全屏覆盖层暂停 | Web 同样是底部抽屉盖在地图上；暂停会丢失视野并造成闪烁 | 单实例不变（仍只有一个地图）；返回后视野保留 / 已确认 |
| 2026-11-22 | 档案页 Phase 4 仅交付「世界足迹 + 旅程列表 + 回放页」；回放为**页级切换**而非模态（BottomNav 仍可见） | 统计洞察、报告模态、回放全量数据表属 Phase 7 | footprint/replay 两种地图模式已打通；Phase 7 补统计与模态后替换该入口 / 已确认 |
| 2026-11-22 | 专注页仍使用 Phase 3 自绘占位；`TrailMap` 已支持 `focus` 模式但未挂载 | 3D 导航（tilt 62 + `nav_*`）属 Phase 5 | Phase 5 直接替换占位视图，不改计时/结算 / 已确认 |
| 2026-11-22 | 路线选择 / 重走下沉到 `FocusStore.selectOrResumeRoute` / `restartCompletedRoute`，新增 `unlockedRouteIdsProvider` | Phase 4 详情页需要与 Web store 相同的搁置上限与解锁语义；避免 UI 直接读写 drift | 复用 `TrekProgressEngine`（已对拍）；Phase 7 商店/设置直接复用该 Provider / 已确认 |
| 2026-11-22 | 海拔剖面 40 组几何基准并入 `test/fixtures/golden_expectations.json` | Phase 4 验收要求与 Web SVG 逐点比对 | 10 路线 × 4 进度（0 / 37% / 72% / 100%）= 40 组，误差 < 1e-6；`tools/golden_expectations.mjs` 可重生成 / 已确认 |
| 2026-11-22 | 里程碑名称提示由 Web 的 **hover tooltip** 改为点击圆点后 3s 浮层提示 | 移动端无 hover 语义 | 信息仍可获取；桌面/Web 预览用点击替代 / 已确认 |
| 2026-11-22 | 专注页相机中心锚定当前位置，未实现 C.8 的「偏低 12% 屏高」 | Web `FocusTrailMap25D` 同样 `center = curPos`；下移需额外投影换算，且会破坏与 Web 并排一致性 | 顶部由半透明状态条 + 地平线渐变留白；视觉对齐 Web / 已确认 |
| 2026-11-22 | 专注页缩放按官方里程分档 `14 / 13.6 / 13 / 12.4`（Web 固定 13.8） | 170km / 110km 长路线在 13.8 会越界或看不清；短线需要更贴近 | `nav_*` 的 `building-3d` 下探到 zoom 12；相机距离差异已登记 / 已确认 |
| 2026-11-22 | `AnimationQuality.low` **保留 hillshade**，仅关闭 extrusion / color relief / 光晕 / 脉冲 | 阶段内容写「关闭 hillshade」，但低端降级条款要求「soft + tilt + hillshade」保留地形可读性；hillshade 为单层静态成本 | 低画质仍保留地形阴影与俯仰；3D 建筑的动态开销关闭 / 已确认 |
| 2026-11-22 | `color-relief` 作为运行时可选层，失败自动跳过 | MapLibre Native / 插件版本对 color-relief 支持存在差异（`addColorReliefLayer` 已暴露但尚未真机验证） | 失败时仅保留 hillshade + 轨迹 + 俯仰；不崩溃 / Phase 9 复验 |
| 2026-11-22 | 天空/大气改为**顶部 Flutter 渐变带**覆盖在地图上方 | Android/iOS `setSky` 抛 `UnsupportedError`，`setTerrain` 同样不可用 | 观感近似 Web 的 horizon fog；`IgnorePointer` 不遮挡交互 / 已确认 |
| 2026-11-22 | 专注页未复刻 Web 的「2.5D/俯视切换、风格菜单、回跟随」三个按钮 | 专注态需要更安静的界面；切换风格会重建地图并打断视觉连续性 | 3D 参数固定在导航档；设置页可改 `mapStyle` / `animationQuality` / 已确认 |
| 2026-11-22 | Phase 5 的真机并排截图、帧率与 color-relief 支持性复验延后到 Phase 9 | 当前环境无 iOS/Android 设备；与 Phase 4 同一处理 | 代码路径与降级保护已就绪；验收清单保留 / 待 Phase 9 |
| 2026-11-22 | **基地场景由 Three.js 正交等距 WebGL 改为 `CustomPainter` 扁平 2.5D 等距角房间**（地板菱形 + 两面墙 + 全景窗），保留 7 对象 / 5 类摆件 / 固定视角 / 数值映射 | v1.1 既定决策（弃用 Three.js）；零 3D 依赖、确定性单测、移动端无平台视图开销 | 无实时阴影贴图、环境光反射、PBR 材质与雾；以分层填充 + 明暗面 + 径向柔光模拟。摆件落点按扁平场景重排（窗台 3 / 壁炉台 1 / 地板 1），语义不变 / 已确认 |
| 2026-11-22 | 交互命中由 3D raycast 改为**逻辑画布 2D 多边形**（`CabinLayout` 单点来源）；抬升 `0.12` 单位折算为 `4.3px` | 无平台视图，无法做 3D 拾取；同一几何同时驱动绘制与命中，避免「看得到点不到」 | 点击热区与视觉轮廓一致；命中测试可纯 Dart 覆盖 / 已确认 |
| 2026-11-22 | 移动端无 hover：改为**按下抬升 + 标签点击**，7 个标签继续用 Flutter 覆盖层（对齐 Web DOM 标签），不做逐帧 3D 投影 | 触摸无悬停语义；2D 场景无需投影 | 交互等价；桌面/Web 预览不再有悬停高亮 / 已确认 |
| 2026-11-22 | 降级判定改为 `animationQuality=low` 或系统「减弱动效」：关闭粒子、火焰闪烁、云/星动态与角色 idle，并显示提示；**无 WebGL context lost 分支** | Flutter 无对应上下文丢失概念；低画质由设置与系统偏好表达 | 低端机保留完整静态场景与全部交互；动效可通过设置恢复 / 已确认 |
| 2026-11-22 | **Web 预览下基地计数为 0、无摆件** | Web 内存 store 不 seed、且不保留日记/照片/奇遇集合（Phase 3–5 既有边界） | 移动端数据完整；Web 仅用于 HUD/标签/Dock/场景视觉走查 / 已确认 |
| 2026-11-22 | 基地三件套（日记/影集/手账）、三本图鉴、商店仍为 **Phase 7** 内容；Phase 6 只打通 7 个动作到 `OverlayController` / 档案 Tab | 阶段边界；避免与 Phase 7 的 CRUD 重复实现 | 点击路径与 Web 一致，覆盖层暂显示骨架 / 已确认 |
| 2026-11-22 | 顺带修复：首页「今日专注」卡片 `1 分钟 = N 米行进` 在 320dp 溢出 | 多分辨率验收时发现（Phase 6 测试覆盖 320×640） | 改为 `Flexible + ellipsis`，桌面布局不变；无功能影响 / 已确认 |
| 2026-11-22 | 旅程报告由 Phase 4 的**页级回放**改为 `TrekReportOverlay`（OverlayController 驱动） | Web 为 `fixed inset-0` 模态并覆盖 BottomNav；Phase 4 偏差中已注明「Phase 7 补统计与模态后替换该入口」 | 回放地图、3 项指标与分段明细均在覆盖层内完成，返回键关闭栈顶；档案页只保留列表入口 / 已确认 |
| 2026-11-22 | 基地三件套 / 三本图鉴 / 商店 / 设置以**全屏页 + 430dp 约束**呈现（Web 为 `rounded-t-3xl` bottom sheet 88–90dvh） | 复用 Phase 2/3 已确立的 `FullscreenPage` 骨架与「返回键关闭栈顶」语义；避免再引入一套模态容器与手势 | 内容、信息层级与操作 1:1；差异仅为「无下拉拖拽关闭手势、贴满全屏」 / 已确认 |
| 2026-11-22 | 设置页「导出旅程记录 (JSON)」改为**系统分享**文本（`share_plus`） | 移动端无浏览器 `<a download>`；分享面板可保存到文件/发送 | 导出快照含 settings / appState / focusTags / treks / sessions / 日记 / 照片 / 奇遇 / 纪念品 / 解锁路线 id；不含派生的 `dailyMinutesByDate` / 已确认 |
| 2026-11-22 | 奇遇明信片导出改为**写入相册 + 系统分享**（Web 为浏览器下载 PNG） | 移动端文件系统与权限模型不同，`gal` + `share_plus` 已是 Phase 3 依赖 | 720×900 尺寸与纸面/天空/山脊/邮戳/正文排版 1:1；相册权限被拒时提示并静默降级 / 已确认 |
| 2026-11-22 | 设置页地图样式保留 Web 的 **4 项**（auto / satellite / topo / osm），`carto_dark/light` 仍显示为「随主题」；栅格三项继续走 A 档矢量替代并附说明 | 与 Web 设置面板一致；Phase 4 附录 A 第 26 条已确定开发期不直连 Esri/OSM | 设置项与 Web 1:1；视觉为矢量替代，Phase 9 按附录 D.3 门禁切换真实栅格 / 已确认 |
| 2026-11-22 | 新增「**清空全部数据**（空态走查）」路径与独立空态文案 | Web 无此路径；移动端需要验证空态与首启差异 | 清空后保持 `hasSeenOnboarding=true`；「重置 demo 数据」可恢复 16 会话 / 4 trek / 3 日记 / 4 照片 / 2 纪念品 / 5 奇遇的 seed / 已确认 |
| 2026-11-22 | 主题单一来源收敛到 **`settings.theme`**（`appThemeModeProvider`），移除运行时独立的 ThemeMode 状态 | Phase 0–6 的 `themeModeProvider` 仅服务 `lib/dev/theme_preview_page.dart`；设置页需要「修改即持久化并全局生效」 | 主题随 drift 流恢复；`themeModeProvider` 仍保留给开发预览页手动切换 / 已确认 |
| 2026-11-22 | Web 预览内存 store 补齐**日记 / 照片 / 奇遇 / 解锁 / 商店 CRUD**，但 `resetDemoData` / `clearAllData` 仅清空内存（无 seed） | Web 依旧不持久化、不 seed（附录 A 第 42 条）；补齐是为了完整走查 Phase 7 界面 | Web 预览可新增/删除日记与照片、解锁路线、切换 Pro；刷新即重置，重置后为空态而非 demo 满态 / 已确认 |
| 2026-11-22 | 日记/照片新增与明信片「采集者日期」使用设备本地 `DateTime.now()` | 与 Web `new Date()` / `toISOString()` 语义一致；测试不依赖真实时间 | UI 无差异；测试只断言数据字段（标题/地点/海拔/图片路径），不断言时间戳 / 已确认 |
| 2026-11-23 | **Audio 依赖锁定 `flutter_soloud 4.1.7`**（5.x 不可用） | 5.x 依赖 `code_assets` / `hooks` / `native_toolchain_c`，与 Flutter 3.41 / Dart 3.11 的构建链不兼容；4.1.7 已含 `loadMem`、循环、`fadeVolume`、`deinitAsync` | 功能完整；后续升级 Flutter ≥3.44 时可再评估 5.x / 已确认 |
| 2026-11-23 | 环境音由 Web Audio 实时滤波改为**离线 4s PCM 预烘焙** | 移动端 SoLoud 无 biquad + LFO 的等价实时链；离线合成可确定性测试、避免运行期 DSP 开销 | 噪声/滤波/LFO/爆裂参数对齐 Web；LFO 按 32 采样控制周期更新；循环接缝 60ms 交叉淡化防爆音；音色允许细微差异 / 已确认 |
| 2026-11-23 | 通道增益把主增益折入声部（`level × 0.45 × 0.28`），铃音按采样幅度直出 | Web 的 masterGain 只作用于循环通道，铃音直连 destination；若用 SoLoud 全局音量会同时压低铃音 | 净响度与 Web 一致（通道最大 0.126）；铃音峰值 0.09–0.14 / 已确认 |
| 2026-11-23 | **Web 预览与 `flutter test` 使用静默音频后端** | Web 预览不上架、且避免 WASM/自动播放策略；测试进程不加载原生动态库 | 移动端音频完整；Web 预览无声音（与 Web 不持久化同属预览边界）；测试可注入假后端 / 已确认 |
| 2026-11-23 | 修复「配置页试听 → 会话沿用」：配置页启动会话时不再在 `dispose` 抢先 `stop()`；`FocusSessionController.build` 调用 `setMix` | Widget 卸载晚于新会话构建，原实现会把刚启动的循环声部停掉 | 试听音无缝延续到会话；返回/关闭配置页仍停止 / 已确认 |
| 2026-11-23 | 系统打断恢复：**回前台与下一次混音调整时重放无效声部**；未接入事件级回调 | `flutter_soloud 4.1.7` 未暴露音频打断事件；iOS 来电/耳机拔出由系统暂停 | 回到前台即恢复；前台内打断需一次混音操作触发；记录为已知边界 / 已确认 |
| 2026-11-23 | Android 后台音频**不启用前台服务** | 避免常驻通知与额外权限；专注会话本身有屏幕常亮与通知 | 进程存活时继续播放；系统回收进程即停止（与 iOS 后台音频能力不对称）/ 已确认 |
| 2026-11-23 | 循环声部启动后**保持 0 音量播放**，不随混音归零销毁；App 启动空闲预热 PCM | 频繁 start/stop 会产生断点与初始化延迟；4 个 4s 单声道声部开销可忽略 | 滑杆无启动延迟；会话结束统一 `stop()`；PCM 约 1.4MB 常驻 / 已确认 |
| 2026-11-23 | **附录 D.3 决策：移除全部栅格底图（satellite / topo / osm）**，设置只保留「随主题」 | 用户决策：彻底规避 Esri/OSM 商业授权风险；与「圆润简洁」视觉方向一致 | 删除 `TileSourceConfig` 与直连模板；`mapStyle` 枚举保留兼容旧数据，全部解析到 `soft_*` / `nav_*`；设置项 12 → 11 / 已确认 |
| 2026-11-23 | 设置页「地图瓦片样式」四项网格改为**只读说明行** | 仅剩一个可选项，交互式网格无意义 | 显示「地图底图：矢量 · 随主题」+ 授权说明；`_StyleButton` 移除 / 已确认 |
| 2026-11-23 | **应用图标保持 Flutter 默认，仅配置启动屏** | 用户决策；本期不以商店上架为目标 | 启动屏为品牌色 + 山脊/轨迹/日轮标志；默认图标不可用于正式上架 / 待产品补图 |
| 2026-11-23 | Golden 基准在 **Windows 参考环境**生成，CI 独立 job 运行 | 字体/Skia 版本导致跨平台像素差异；主 CI 为 Linux | 主 job `--exclude-tags golden`；Windows job `--tags golden`；基准变更需 `--update-goldens` 并附说明 / 已确认 |
| 2026-11-23 | 海报文字增加 `fontFamilyFallback: NotoSansSC / NotoSerifSC` | 原 `TextStyle` 仅指定 PlusJakartaSans / PlayfairDisplay，测试与部分设备中文缺字 | 海报中英文均完整；明信片原本已显式使用中文字体 / 已确认 |
| 2026-11-23 | flutter_soloud 构建自动安装 **NDK 27.0.12077973** | 原生音频库 CMake 需求；此前环境为 NDK 28.2 | 首次 release 构建耗时约 25 分钟；后续增量构建正常 / 已确认 |
| 2026-11-23 | **地图风格改为 OpenFreeMap Liberty 标准路网**（用户决策） | 用户不喜欢 `soft_*` / `nav_*` 的低饱和圆角定制风格；Liberty 与现矢量底图同源，免授权、无 key | `MapStyleRegistry.layerOptions` 仅「标准路网」；6 个旧 `mapStyle` 均解析为 Liberty；专注页保留 3D 建筑 + hillshade；离线示意层改为浅色底图配色 / 已确认 |
| 2026-11-23 | Golden 改用 **`flutter_test` 内置 `matchesGoldenFile`**，移除 `alchemist` | 内置方案足够，避免额外 golden 框架配置；基准由固定 Windows 参考 job 保证一致性 | 少一个 dev 依赖；6 张基准与 CI job 不变 / 已确认 |

## 附录 B — 发布验收清单（Phase 9）

- [x] Onboarding → 出发 → 60x 演示专注 → 结算 → 图鉴解锁 全流程（Widget 测试）
- [x] 暂停/恢复/分心/宽限秒 边界：切后台 5s（计入）、切后台 40s（不计入 + 暂停 + 记分心）（Widget 测试）
- [x] 杀进程恢复会话；跨日快照处理正确（快照/恢复 Widget 测试 + 引擎单测）
- [ ] 明暗主题全界面走查（每屏截图归档），含**封面反相**与 9 个 token 色值（token 单测与 Golden 已覆盖核心绘制，整屏截图待设备）
- [ ] 真机：iPhone（最新 stable iOS）×1 + 安卓（API 30+）×1 最低通过
- [ ] 音频四通道混音 + iOS 后台播放 + 打断恢复（合成/服务单测通过，真机听感待验）
- [x] 地图样式切换（现仅「标准路网」）+ 断网降级提示 + 视野联动轮播（注册表/离线层/视野单测）
- [ ] 专注页 3D（tilt / bearing / extrusion / hillshade）3 个进度点 × 明暗 与基线截图一致；已知差异仅「无地形几何、无天空」
- [ ] 探索页标准路网走查：Liberty 彩色路网、POI 与地名完整，符合标准 OSM 预期
- [x] 同一时刻仅一个地图实例；切 Tab / 覆盖层无后台渲染（单实例登记 + Widget 断言）
- [ ] 保存海报（720×960）与明信片（720×900）到相册成功（PNG 尺寸/像素已测，权限与真机待验）
- [ ] 目标达成通知（授权/未授权两态）
- [x] `flutter analyze` / `format` / `test` / CI 全绿（本地全绿；CI 待推送验证）
- [x] store 结算/恢复购买 demo 流程
- [x] 数据源授权门禁通过（附录 D.3）：无直连 Esri/OSM 公共瓦片，栅格设置项已移除，attribution 完整
- [x] 空态（清空数据）与满态（demo seed）两套走查（设置页测试覆盖清空/重置）
- [x] 平板/折叠屏：正文 ≤430dp 居中，安全区无遮挡（320/390/1024 自动化；折叠屏真机待验）
- [ ] 日记/照片表单键盘不遮挡输入（真机键盘走查）

## 附录 C — 核心行为契约（对拍基准）

### C.1 结算（`settlement_engine`）

```
metersEarned      = effectiveSeconds / 60 * convertRate
rawNewMeters      = prevWalkedMeters + metersEarned
overflowMeters    = max(0, rawNewMeters - route.distanceKm*1000)
newWalkedMeters   = min(route.distanceKm*1000, rawNewMeters)
justFinished      = prevWalkedMeters < total && newWalkedMeters >= total
newlyHit[i]       = !prevHits.contains(i) && newWalkedMeters >= milestones[i].km*1000 - 1
encounter 判定    = i > 0 && newWalkedMeters >= milestones[i].km*1000 - 1 && 未拥有
souvenir          = justFinished && 未拥有 → 发放 route.souvenir.id
streak            = lastActiveDate==today ? 保持 : lastActiveDate==yesterday ? +1 : 1
daily[today]      = prev + round(effectiveSeconds/60)
完成后            = activeFocusSnapshot = null
```

- 目标 trek 选择：同 `routeId` 的 `active` 优先，其次 `paused`；均无则新建（`hitMilestoneIndices=[0]`）。
- 更新字段：`status`（justFinished → finished）、`walkedMeters`（clamp）、`focusSecondsTotal += effective`、`distractionCount += distractCount`、`abandonCount += abandoned?1:0`、`updatedAt`、`finishedAt`（仅 justFinished）、`hitMilestoneIndices` 并集。
- 结算前会话时长下限：正常结束 `max(effectiveSeconds,1)`；放弃按原值。
- 奇遇判定**基于 newWalkedMeters**（补结算会一次性补发所有已过里程碑奇遇）。

### C.2 计时与生命周期（`focus_timer_engine`）

- tick 500ms（60x 时 250ms）；每次用墙钟差值 × 倍速累加，小数余量保留。
- 暂停：不累计 effective，累加 `pauseSeconds`。
- 进入后台/离开页面记 `awayStartMs`；回前台：
  - `away ≤ graceSeconds`（且 grace>0 且 `focusModeSync=true`）→ `effective += away × speed`（视为未分心）；
  - `away > grace` → **不补**，`isPaused=true`、`distractCount++`、`distractSeconds += away`、顶部提示「离开 N 秒，已温和暂停」。
- `grace <= 0` 或 `focusModeSync=false` → 不做分心判定。
- countdown 达目标：铃音 + 通知 + `targetReachedPrompt`（继续 → `overtimeAccepted`；扎营 → 结算）。超时后显示 `+MM:SS`。
- countup：`effective >= 240*60` 自动结算。
- `currentWalkedMeters >= total` → 自动结算（abandoned=false）。
- 里程碑实时播报：`idx>0 && idx>lastAnnounced && current>=km*1000-1 && baseWalkedMeters<km*1000-1` → chime + toast 4.5s（恢复会话不重播已过里程碑）。
- 快照：每 5 秒（以 `floor(effective/5)` 触发）保存，含 routeId/config/startedAt/effective/pause/distract/二者计数/pendingMoments。

### C.3 里程与轨迹

- `buildCumulativeTrack`：haversine 逐段累计，再整体缩放到 `officialDistanceKm*1000`（保证里程碑 1:1 对齐）。
- `getPositionAtMeters`：二分 + 线性插值；`ele` 取整。
- `splitTrackAtMeters`：已走 = 起点至插值点，未走 = 插值点至终点。

### C.4 免费版与搁置

- `paused` 数量 ≥ 3 且当前有 active 且目标路线既非该 active 也无 paused 记录 → 拒绝并返回文案「免费版最多同时搁置 3 条路线…」。
- Pro：全部路线解锁；`activateProDemo` 同时把 `unlockedRouteIds` 设为全部。
- `restorePurchasesDemo` 返回已解锁路线数量（仅提示，不改变状态）。
- `restartCompletedRoute`：把现有 active 置 paused，新建一条 `walkedMeters=0` 的新 trek。
- 自定义标签删除：仅 `isCustom` 可删；删当前选中标签后回退首个标签。

### C.5 成就（6 条）

| id | 口径 |
|---|---|
| ach-first-step | `sessions.length` |
| ach-first-finish / ach-three-peaks | `completedTreks.length` |
| ach-ten-hours | `floor(totalFocusSeconds/3600)` |
| ach-hundred-km | `floor(totalWalkedMeters/1000)`（`totalWalkedMeters` = treks 求和，**不含 overflow**） |
| ach-zero-distract | `sessions.filter(distractCount==0).length`（累计） |

`current = min(target, value)`；`unlocked = value >= target`。

### C.6 分析口径（`analytics_engine`）

- 范围 cutoff：day = 13 天前 0 点；week = 55 天前 0 点；month = 5 个月前 1 号；year = 今年 1 月 1 日。按 `endedAt`（缺失用 `startedAt`）。
- 标签筛选：`sessions.tagId ?? 'tag-explore'`。
- 趋势：day 14 根、week 8 根（末根「本周」）、month 6 根、year 12 根；分钟 = `round(effective/60)` 求和；`tagFilter=all` 时日/周取 `max(会话合计, dailyMinutes)`。
- 热力：16 周 × 7 天，末尾对齐到本周周六；等级 120/60/30/>0；未来日期置 0；单元格 topTag 取当日分钟最多的标签。
- 标签占比：`minutes = max(1, round(effective/60))`，按分钟降序，`pct = round(minutes/total*100)`。
- 时段：24 桶（按 `startedAt` 小时），`minutes = max(1, round(...))`；峰值 = 0..22 起点中相邻两桶和最大者，全 0 显示「暂无足够记录」。
- 趋势图需绘制 `dailyGoalMinutes` 目标线（默认 60）。

### C.7 基地数值映射

`baseTier = completed>=5 ? 3 : completed>=2 ? 2 : 1`；`fireLevel = hours>=100 ? 3 : hours>=10 ? 2 : 1`；`isNight = hour>=18 || hour<6`（每分钟刷新）；陈列柜可见件数 `min(slots, max(2, souvenirCount+1))`；地图桌旗帜 `min(5, max(2, completedCount+1))`；明信片架 `min(cards, max(1, encounterCount))`；摆件集合 = 已解锁奇遇的 `cabinPropKey` 去重。

### C.8 地图样式与相机契约（`shared/map`）

**样式映射（UI 仅保留 1 项；6 个 `mapStyle` 旧值仍可解析）**

> v2.4 决策（用户）：统一采用 **OpenFreeMap Liberty 标准路网**，弃用 `soft_*` / `nav_*` 自制风格。设置只展示「标准路网 · Liberty」，旧数据中的 `satellite` / `topo` / `osm` / `carto_*` 全部落到同一底图。

| mapStyle | 底图 | 相机 | 说明 |
|---|---|---|---|
| `auto` | Liberty 标准路网（远程 style URL） | 扁平 tilt 0；专注页 tilt 62 | 唯一 UI 选项 |
| `carto_dark` / `carto_light` | Liberty（同一底图） | 同上 | 旧数据兼容，不再请求 CARTO 免费域名 |
| `satellite` / `topo` / `osm` | Liberty（同一底图） | 同上 | 栅格底图不提供（附录 D.3） |

**图层处理**

- 底图使用 Liberty 原始样式，不再运行 `stylegen` 的 `soft_*` / `nav_*` 定制；`tools/stylegen.mjs` 与 `assets/mapstyles/*.json` 仅保留为设计资产与 Web 冒烟页输入。
- **运行期**只允许改三类层：`trail-*`（轨迹三层）、`focus-*`（hillshade / color relief / extrusion 开关）、`hiker-*`（徒步者）；其余层一律使用 Liberty 原始定义，避免上百次跨平台调用。

**相机**

- 扁平模式：`tilt 0`、`bearing 0`；`fitBounds` padding/maxZoom 同 Phase 4。
- 专注模式：`tilt 62`、`bearing = computeForwardBearing(track, walkedMeters)`（随前进方向平滑变化，阻尼约 0.25s）；`zoom` 随路线长度取 12.4–14.0；相机中心锚定当前位置（与 Web 一致，顶部状态条以半透明覆盖层留白）。
- 60x 演示：相机更新与 `walkedMeters` 同步（`easeCamera` + `linear`），禁止 `animateCamera` 的默认飞行曲线。

**生命周期与降级**

- 全局单实例：同一时刻最多一个 `MapLibreMap`；切 Tab / 打开全屏覆盖层调用 `pauseMap()`，销毁时 dispose；`main()` 首屏非地图时**不** `preWarm`，探索页首次进入前预热。
- 样式加载失败：回退到纯色背景 + 轨迹层（保证功能可用）并显示一次降级提示；瓦片失败计数 ≥ 阈值同样提示。
- 已知差异（固定）：无 `setTerrain`（地形几何）、无 `setSky`（大气）；专注页轨迹不贴地；暗色主题下底图仍为浅色标准路网（`TrailPalette` 自动切深色描边）。

---

## 附录 D — 数据源成本与授权

> 核对日期：2026-11-21。条款与价格会变，上架前需按来源页复核。

### D.1 逐项矩阵

| 组件 | 费用 | 用量限制 | 商用 | 硬性要求 | 核对来源 |
|---|---|---|---|---|---|
| MapLibre / `maplibre_gl` | **免费** | 无（渲染在设备端） | 允许 | BSD 系开源许可；App 体积增加约 10–20MB | GitHub `maplibre/flutter-maplibre-gl` |
| OpenFreeMap（矢量底图） | **免费** | **无 views / requests 限制**；无需注册、无需 API key | **允许**（FAQ 明确 Yes） | attribution；离线单次 ≤3,000 tiles 或 50MB、≤4 并发、唯一 User-Agent；**无 SLA，可能停服** | `openfreemap.org` FAQ 与 ToS（2026-10-14 更新） |
| AWS terrarium DEM | **免费** | 无 | **允许**（维护者回复） | 全量列出来源署名（`joerd/docs/attribution.md`）；维护者建议不要直连 S3 作为唯一依赖，准备 fallback；无 SLA | `registry.opendata.aws/terrain-tiles`、`tilezen/joerd` issue #228 |
| Esri World_Imagery / World_Topo_Map（Web 现用） | **不合规** | — | **不允许** | Esri 官方：该服务非免费，须配合 ArcGIS Online/Enterprise 许可；不可抓取瓦片；不可隐藏 attribution | Esri Community 官方回复；`esri.com/.../tou_summary.pdf` |
| OSM 公共瓦片（`tile.openstreetmap.org`） | 数据免费；**服务器非免费** | best-effort，**无 SLA** | 不禁止，但**可随时切断** | 禁止离线/预取；必须唯一 User-Agent + 有效 Referer；attribution 不可折叠隐藏 | OSMF Tile Usage Policy |
| MapTiler Cloud | Free **$0**（**仅非商业**）；Flex **$30/月** | Free：100k requests + 5k sessions/月，到限暂停；Flex：500k requests，超出 $0.15/1k | Free 不允许商用；Flex 允许 | 需 API key；attribution；Custom 档提供 99.9% SLA | `maptiler.com/cloud/pricing`、`maptiler.com/terms/cloud` |
| Stadia Maps | 非商业免费；**$20/月起** | 100k tiles/月 | 商用需付费 | 需 key | 官方定价页 |
| Mapbox | 100k tiles 免费 | 超出按量（2M tiles ≈ $450/月），另有 MAU 计费模型 | 需商业条款 | token + attribution | 官方定价页 |
| Esri ArcGIS Location Platform | **2,000,000 tiles/月免费**，之后 $0.15/1k；或 1,000 sessions/月免费，之后 $4/1k | 见左 | 允许（付费授权） | 需账号与 access token；attribution（Powered by Esri + 数据提供方） | `esri.com/.../services/basemaps-mapping` |

### D.2 三档落地方案

| 方案 | 矢量 | DEM | 栅格（satellite/topo/osm） | 月成本 | 取舍 |
|---|---|---|---|---|---|
| **A. 全零成本（开发期默认）** | OpenFreeMap | AWS terrarium | 改为矢量派生样式，或暂时隐藏卫星 | **$0** | 失去「卫星实景」；登记视觉偏差 |
| **B. 低预算** | OpenFreeMap | AWS terrarium | MapTiler Flex（$30，含卫星/地形）或 Stadia（$20） | **$20–30** | 保留卫星；需 key 与用量监控 |
| **C. 按量保真** | OpenFreeMap | AWS terrarium | Esri Location Platform（2M tiles/月免费） | **$0 起**，超量 $0.15/1k | 与 Web 观感最一致；需申请账号与 token |

> 开发/内测阶段一律用 A 档：不产生任何费用，也不阻塞功能开发。

### D.3 上线门槛（Phase 9 已完成）

- [x] **明确 `satellite` 不保留**：连同 `topo` / `osm` 一并移除（用户决策），设置项由 4 项收敛为 1 项「随主题」，偏差见附录 A 第 66 条
- [x] 删除 `TileSourceConfig` 与 Esri / OSM 直连模板，仓库内不再出现待授权瓦片地址；无需 provider key
- [x] 剩余请求仅 OpenFreeMap 矢量（唯一 User-Agent 由 MapLibre 附加）与 AWS terrarium DEM，attribution 在 `MapStyleRegistry` / 样式 metadata 中完整保留
- [x] DEM 失效时降级：`installFocusExtras` 关闭 hillshade / color relief，保留轨迹与俯仰
- [x] OpenFreeMap 停服预案：`style_registry.dart` 单点替换矢量 provider / 自托管样式，业务代码不感知（原 `TileSourceConfig` 抽象已随栅格底图一并删除）
- [ ] 上架前复核 OpenFreeMap ToS 与 DEM 完整署名列表（文档项，不阻塞构建）

### D.4 attribution 文案

- 矢量：`OpenFreeMap © OpenMapTiles Data from OpenStreetMap`（MapLibre 默认自动附加）
- 高程：`Terrain data © Mapzen, OpenStreetMap, and others`（上架前补齐 `joerd` 的完整署名列表）
- 栅格：按 provider 要求显示（MapTiler / Stadia / Mapbox / Powered by Esri）

### D.5 隐性成本

- **包体积**：MapLibre Native 原生库使双端各增加约 10–20MB。
- **SLA**：OpenFreeMap 与 terrarium 均无 SLA；若地图是产品核心卖点，需准备自托管（成本以出口带宽为主）或商业 provider。
- **审核**：iOS 后台音频需在审核说明中明确用途（专注白噪音），与地图无关但同属上架成本。