# 探索页改造方案：Map-First（地图优先）

> 范围：仅 Flutter（`focustrail_flutter`）。Web 端 `src/components/ExploreMapView.tsx` 暂不动，本文末尾记录两端差异。
> 状态：方案 + 设计稿，未改业务代码。设计稿：`docs/design/explore-map-first.html`。

---

## 1. 目标

探索页的默认状态应当是**一张可以拖动的地图**，而不是"叠在地图上的控制台"。

用户已确认的方向：

| 决策项 | 结论 |
| --- | --- |
| 首屏保留 | 只有搜索胶囊（底部路线数入口也收起） |
| 选中路线 | 标记旁的内联气泡（信息最少） |
| 底栏 | 改为悬浮 tab bar，拖动地图时自动收起 |
| 改造范围 | 仅 Flutter，先出方案与设计稿 |

量化目标（390×844 基准，含 SafeArea）：

- 首屏被非地图浮层覆盖的纵向空间 **≤ 25%**（现状约 50%）。
- 首屏可见文本元素 **≤ 12 个**（不含底图自带地名；现状约 40 个）。
- 任意时刻 **≤ 1 个**路线气泡；地图标记永不重叠。
- 底栏收起 / 恢复各一次拖拽内完成，不影响"回旅程/足迹"的导航。

---

## 2. 现状核算（问题不止"看起来多"）

### 2.1 纵向空间账（默认态）

| 区域 | 尺寸 | 绝对位置（y） |
| --- | --- | --- |
| 状态栏 SafeArea | 47 | 0 – 47 |
| 搜索胶囊 + 筛选按钮 | 44，top 16 | 63 – 107 |
| 区域快捷标签条 | 34，top 68 | 115 – 149 |
| 地图可交互带 | — | **149 – 570（421px，50%）** |
| "此区域 7 条路线"胶囊 | 32 | 570 – 602 |
| 路线轮播卡片 | 156 | 610 – 766 |
| 底栏（64 + 34 安全区） | 98 | 746 – 844 |

两个硬伤：

1. **轮播卡片被底栏切掉 20px**：轮播 `bottom: 78`（`explore_view.dart:329`），但底栏实际占用 64 + 34 = 98px。卡片下沿与星级被压住，正是截图里"文字不完整"的原因。
2. **选中路线时更糟**：顶部速览卡从 `top: 70` 起、约 108px 高，地图可交互带压缩到 **345px（41%）**；同时右侧控件被迫下移到 `top: 176`（`explore_view.dart:165`）。

### 2.2 元素与容器清单

同一屏内同时存在 **4 层浮层**：顶栏 / 区域标签条 / 地图控件组 / 底部卡片区。可交互或可读元素约 40 个：

- 顶栏 2 个（搜索、筛选）
- 区域预设 6 个（全球全览、中国山野、喜马拉雅、富士山、阿尔卑斯、朝圣之路…）
- 地图气泡 6 个 + 起点图钉 6 个（**同一坐标 `route.coordinates.first`，两层叠加**，见 `trail_layers.dart:163-216`）
- 底图国家/地名标注 10+
- 右侧控件 4 个（"标准路网"文字按钮、+、−、全球）
- 底部：区域数胶囊 1 + 路线卡 2（横向可滚）
- 底栏 4 项 + 版权文字

容器语言有 **5 套**：`_GlassBar`（85% + blur 14 + 阴影）、速览卡（94%）、轮播卡（86% / 选中 96% + 黑描边）、区域标签（`bgSurface` + hairline）、底栏（85% + blur 24）。彼此之间没有形成"越大越实、越临时越虚"的规律，视觉噪声主要来自这里。

### 2.3 功能重复（比视觉更值得先修）

| 能力 | 现有入口 | 说明 |
| --- | --- | --- |
| 找路线 | 顶部搜索、底部轮播、地图气泡 | **3 套并行** |
| 看选中路线 | 顶部速览卡、底部卡片（选中态） | 同时存在，信息几乎一样 |
| 限定区域 | 区域标签条、筛选抽屉里的"地区"、地图视口 | **3 套**，语义还不一致（预设是行政/山脉，视口是几何） |
| 路线数量 | "此区域 N 条路线"、底栏徽标（无）、卡片数量 | 数字散落，且胶囊与卡片指向同一列表 |

结论：界面不是"元素太多"，而是**同一件事被表达了三次**。所以修改不该是"把卡片做小"，而是**给每件事指定唯一归属**。

---

## 3. 设计原则

1. **地图是画布，不是背景。** 任何浮层都要回答"它凭什么长期占像素"；回答不了的进抽屉。
2. **一个区域只做一件事。** 搜索层 = 发现与筛选；地图 = 空间与选择；底栏 = 导航。三者不互相代劳。
3. **渐进披露。** 默认只给搜索胶囊；筛选、区域灵感、路线列表、样式切换都在用户表达意图之后出现。
4. **空间信息不做列表复述。** 选中路线用气泡回答"这是哪条、多长、多难"，详情页承担其余信息。
5. **一套容器语言。** 白 85% + 1px hairline + 单层阴影，半径按"层"分级：胶囊 999 / 气泡 12 / 面板 20。

---

## 4. 目标信息架构

```
探索页（默认：纯地图）
├─ 搜索胶囊（唯一常驻浮层）
│   ├─ 点击 → 搜索面板（全屏层）
│   │   ├─ 输入框（自动聚焦）
│   │   ├─ 区域灵感 chips（原区域标签条迁移）
│   │   ├─ "此区域 7 条路线" + 筛选入口
│   │   └─ 结果行列表（原轮播卡片迁移为 64px 行）
│   └─ 右侧筛选圆钮（有筛选时显示灰点）
├─ 地图
│   ├─ 路线标记（LOD：簇 → 点 → 点+标签）
│   ├─ 内联气泡（单选，信息最少）
│   ├─ 右下角：图层圆钮、全球全览圆钮
│   └─ 左下角：版权小字
└─ 悬浮底栏（旅程/探索/足迹/基地；拖图时收起）
```

首屏只剩 3 类元素：**搜索、标记、底栏**。区域数、筛选、列表、样式全部按需出现。

---

## 5. 四态设计稿说明

设计稿文件：`docs/design/explore-map-first.html`（用浏览器打开，四块 390×844 画板并排）。

### 态 A · 默认首屏

- 地图全屏，无顶部/底部实色条。
- 搜索胶囊：左右 16，距状态栏 8，高 44，圆角 999；左放大镜；占位文字 12px；右端 28px 透明圆钮放"筛选"（有筛选时右上角 5px 灰点或 `筛选(1)` 数字）。
- 标记：全球视图下中国区域 6 条路线合并为 **数字簇 "6"**；远处单点只显示 10px 圆点，不带文字。
- 右下角：2 个 40px 圆钮（图层、全球全览），纵向间距 8，距底栏上方 12；**移除 ± 缩放**（手势承担，避免 4 个按钮抢地图）。
- 悬浮底栏：左右 16，距安全区 8，高 56，圆角 24，半透明白 + blur；选中项 36×30 黑底圆角 10。
- 版权：底栏上方 6px，左 16，10px、inkMuted 60%，单行不换行。

实测首屏地图可交互带：99 → 746 = **647px（77%）**，比现状 +226px。

### 态 B · 点标记

- 点簇/点 → 相机聚焦（`zoom 9`，原 `selectRoute` 写死 11，对区域级路线过近）。
- 仅被选中的标记显示气泡，其余标记 40% 淡出，避免与气泡抢视线。
- 气泡：宽 ≤ 240，padding 10×12，圆角 12，白 96%，指针 8×8 旋转 45°；内容 3 行内：名称（13/600）/ `region · 12.8 km · ★★`（10 mono）/ 右侧"详情 ›"。气泡整体可点，点击进原有 `RouteDetailOverlay`。
- 气泡水平居中于标记，并 clamp 在屏幕 16px 边距内；靠近顶部时翻转到标记下方。

### 态 C · 拖动地图

- `Listener` 捕获指针按下/移动 → 底栏与右下控件 220ms 内 `translateY(+72)` + `opacity 0`；停手 1.2s 后 260ms 恢复。
- 搜索胶囊不收起（它是唯一导航入口），只降低阴影强度，避免"整屏都在动"。
- 选中态拖动时气泡保持，跟随标记投影（不重新弹入）。
- 无障碍：底栏 `Semantics` 保持可见性语义；隐藏期间不可点击。

### 态 D · 搜索面板

- 覆盖地图：地图层 `opacity 0.55` + `blur 8`（不是纯黑遮罩，保留空间记忆）。
- 顶部输入自动聚焦，左侧返回/清除，右侧"取消"文字按钮；键盘弹出时面板从顶部展开至键盘上沿。
- 区域 chips 一行（原 6 个预设原样迁移，含 `jumpToPreset`）：选中黑底白字。
- 结果头：`此区域 7 条路线`（11px inkMuted）+ 右侧"筛选"文字按钮（打开原 `ExploreFilterSheet`）。
- 结果行 64px：44×44 缩略图（圆角 10）、名称 13、`地区 · 里程 · ★` 10、右 chevron；点击 → 关闭面板 → 相机飞到路线 → 弹气泡（不直接进详情，保留"先看再决定"）。
- 空态沿用原文案："没有符合条件的路线，试试调整筛选或搜索词。"
- 搜索面板 z 高于底栏，因此底栏不显示。

---

## 6. 组件规格

| 组件 | 尺寸 | 颜色 / 效果 | 备注 |
| --- | --- | --- | --- |
| 搜索胶囊 | h44, r999, inset 16 | `bgSurface` 85% + blur14 + hairline + shadow(0,4,14,12%) | top = safeTop + 8 |
| 筛选圆钮 | 28×28, r999 | 透明底，icon `tune` 15，inkPrimary | 命中区扩到 44 |
| 标记点 | 10（选中 14 + 1.5 外环） | 已完成实心 `inkPrimary`，未完成白底黑描边 | 命中区 44×44 |
| 聚合簇 | 30×30, r999 | 白 96% + 1px 描边 + `7`（11 mono） | 合并阈值：屏幕距离 < 72 |
| 内联气泡 | maxW 240, r12 | 白 96% + shadow(0,6,18,18%) | 指针 8；距标记 14 |
| 图层/全球 | 40×40, r999 | 白 88% + hairline | icon 16；菜单向上弹出 |
| 悬浮底栏 | h56, r24, inset 16 | 白 88% + blur24 + shadow(0,8,24,12%) | 距安全区 8；选中 36×30 r10 |
| 版权 | 10px | inkMuted 60% | 底栏上方 6，不随底栏收起 |

字体沿用 `AppTextStyles`：名称 `editorial`，数据 `mono`，控件 `sans`。所有字号不低于 10px（户外可读下限）。

---

## 7. 地图标记：LOD + 防重叠（解决截图中"气泡叠成一团"）

现状 `trail_map.dart:895-932` 在 `zoom < 8` 时**同时**渲染 6 个路线名称胶囊和 6 个起点图钉，坐标相同，必然重叠；`zoom ≥ 8` 又换成地标徽标。这不是样式问题，是缺 LOD 策略。

目标规则（`explore` 模式）：

| zoom | 渲染 |
| --- | --- |
| 2.0 – 4.9 | 区域聚合簇（72px 网格，≥2 条合并，显示数字） |
| 5.0 – 7.9 | 10px 单点，无文字 |
| ≥ 8.0 | 单点 + 短标签；碰撞剔除（任意两标签矩形间距 < 44px 时，保留 zIndex 高者） |
| 任意 zoom | 选中路线强制显示（最高 zIndex），并优先获得气泡空间 |

纯函数化，放到 `trail_layers.dart`（便于单测）：

```dart
// 伪代码
List<TrailMarkerSpec> clusterRouteMarkers({
  required List<Route> routes,
  required Set<String> completedRouteIds,
  required String? selectedRouteId,
  required Offset Function(LatLngPoint) project, // 屏幕投影
  double cellSize = 72,
});
List<TrailMarkerSpec> dedupeMarkers(List<TrailMarkerSpec> specs, {double minGap = 44, Rect screen});
```

注意：投影依赖相机，现实现已在 `_refreshLabels()` 里做批量 `toScreenLocationBatch`，聚类应在投影之后、构建 Widget 之前完成，避免重复调用原生接口。

配套：`TrailMarkerKind` 增加 `cluster`，`_buildMarker` 增加数字簇样式；点击簇 → `fitBounds` 到簇内路线 + zoom 6。

---

## 8. 代码落点与改动清单

| 文件 | 改动 |
| --- | --- |
| `lib/features/explore/ui/explore_view.dart` | 删除区域标签条（260–304）、速览卡（306–323）、轮播（325–399）；新增搜索胶囊（含筛选入口）、手势收起 `Listener`、气泡层、右下双圆钮；`controlsInsets` 从 116/176 降为 72 |
| `lib/features/explore/ui/widgets/explore_search_sheet.dart`（新） | 搜索面板：输入、区域 chips、结果头 + 筛选、结果行；复用 `ExploreFilterSheet` |
| `lib/features/explore/ui/widgets/route_bubble.dart`（新） | 内联气泡（含指针、clamp、翻转） |
| `lib/features/explore/ui/widgets/route_result_row.dart`（新） | 搜索面板结果行（承接原 `_RouteCarouselCard` 的信息） |
| `lib/features/explore/controller/explore_controller.dart` | 新增 `searchOpen`、`chromeHidden`；移除 `carouselCollapsed` / `toggleCarousel`（仅本文件与 `explore_view.dart` 引用，已确认）；`selectRoute` 的 `zoom` 11 → 9 |
| `lib/core/widgets/bottom_nav.dart` | 探索分支改为悬浮胶囊（margin 16 / bottom safe+8 / r24 / shadow），新增 `hidden` 参数：`AnimatedSlide` + `AnimatedOpacity` |
| `lib/app/app_shell.dart` | `ref.watch(exploreControllerProvider.select((s) => s.chromeHidden))` 传给 `BottomNav`（select 避免搜索输入导致 shell 重建） |
| `lib/shared/map/trail_map.dart` | explore 模式 LOD；`_buildToolbar` 精简为图层圆钮 + 全球圆钮（explore 传 `showZoomControls: false`）；`TrailMarkerKind.cluster` 渲染；版权下移/自绘 |
| `lib/shared/map/trail_layers.dart` | 新增 `clusterRouteMarkers` / `dedupeMarkers` 纯函数；`TrailMarkerKind.cluster` |
| `test/features/explore/explore_flow_test.dart` | 断言更新：`此区域` → 搜索面板结果头；`route-card-*` → `route-row-*`；筛选按钮 key `explore-filter-button` 保留 |
| `test/shared/map/trail_layers_test.dart`（新） | 聚类合并、碰撞剔除、选中优先级三条用例 |

保留不动的契约：`RouteDetailOverlay` / `DepartureConfigSheet` 流程、`ExploreFilterSheet` 内部逻辑、`MapSession` 相机记忆、`mapInteractionAllowed` 单活跃地图约束。

版权注意：MapLibre 原生 attribution 默认在右下，与新的底栏冲突。实施时优先用地图库的 attribution 边距参数；若不可控，则隐藏原生按钮、用 `StyleRegistry` 已有的 `attribution` 字符串在左下角自绘（OSM 要求保留署名，不能删）。**实施前需在 0.27.1 的 API 上验证一次**，本文不预设参数名。

---

## 9. 动效参数

| 元素 | 时长 / 曲线 | 说明 |
| --- | --- | --- |
| 底栏收起 | 220ms `easeOut` | `translateY 0→+72`，opacity 1→0 |
| 底栏恢复 | 260ms `easeOutCubic` | 停手 1200ms 后触发 |
| 气泡出现 | 160ms `easeOutBack`（scale .92→1 + fade） | 关闭 120ms fade |
| 搜索面板 | 320ms `easeOutCubic` | 地图 blur 0→8，opacity 1→0.55 |
| 标记选中 | 200ms | 圆点 10→14 + 外环 |
| 相机 | 750ms | 与现有 `jumpToPreset` / `_animateGlobalOverview` 一致 |

---

## 10. 验收标准

1. 390×844 首屏，地图可交互纵向空间 ≥ 70%（目标 77%）。
2. 默认态可见文本元素 ≤ 12；非地图浮层容器 ≤ 4 个。
3. 任意视口下无标记重叠：两标记可见中心距 ≥ 44px，或已被聚类。
4. 同屏最多 1 个气泡；空白点击可关闭。
5. 拖动地图 100ms 内底栏开始让位，停手 1.2s 内恢复；隐藏时不可点击。
6. 搜索 2 步内命中任意路线（输入 → 点结果）；筛选状态在搜索胶囊上有可见指示。
7. 原流程可走通：探索 → 搜索/筛选 → 详情 → 出发配置；`explore_flow_test.dart` 更新后全绿。
8. 深色主题、户外高亮环境下，搜索占位、气泡 meta、底栏未选中项对比度 ≥ 4.5:1（当前 `inkMuted` 在深色底上需复核）。

---

## 11. 分期实施

- **P1 结构减法（约 0.5–1 天）**：删三层多余浮层；搜索胶囊 + 筛选圆钮；右下双圆钮；悬浮底栏；修 20px 遮挡。可独立上线，风险最低。
- **P2 能力迁移（1 天）**：搜索面板（chips + 结果行 + 计数）、内联气泡、`selectRoute` 缩放到 9。
- **P3 地图降噪（1 天）**：LOD / 聚类 / 碰撞剔除 + 单测；拖图收起联动。
- **P4 打磨（0.5 天）**：动效、对比度、首次进入一次性提示（"点击地图上的点查看路线"，2.4s 淡出，仅一次）。

风险与对策：

| 风险 | 对策 |
| --- | --- |
| 去掉标签后"不知道点是路线" | 标记图形用路线/山峰语义；首次进入一次性提示；簇上直接显示数字 |
| 底栏收起让用户以为丢导航 | 停手即恢复；仅 explore tab 生效；隐藏时禁止命中 |
| 户外手套操作 | 所有命中区 ≥ 44；保留双指缩放 + 图层/全球共 3 个实体按钮 |
| Flutter 与 Web 结构分叉 | 本文作为 Flutter 基线，Web 后续按同一 IA 迁移；差异记录在 §12 |

---

## 12. 与 Web 的差异（暂不同步）

`src/components/ExploreMapView.tsx` 目前是同一套 4 层结构（`absolute top-4` 搜索、`top-[68px]` 标签条、`top-[70px]` 速览卡、`bottom-[74px]` 轮播）。Flutter 改造后，两端会出现：

- Web 仍有区域标签条 / 速览卡 / 轮播；
- Flutter 改为搜索面板 + 气泡；
- 底栏形态不同（Web 通栏，Flutter 悬浮）。

建议两端共享的"产品规则"（LOD 阈值、气泡信息字段、筛选状态指示）先在 Flutter 验证，再回灌 Web，避免两端同时返工。

---

## 13. 待确认（实施前）

1. **是否保留缩放按钮**：方案默认移除，靠手势；如户外单手场景需要，可把 ± 收进图层菜单旁的"展开"。
2. **区域 chips 的位置**：方案放进搜索面板；若希望"一眼看到喜马拉雅/阿尔卑斯"，可改为搜索未聚焦时在胶囊下方保留一条 24px 高的极简文字行（会回退约 30px 地图空间）。
3. **版权落点**：左下自绘 vs 保留原生右下（需先验证 maplibre_gl 0.27.1 的边距参数）。

---

## 14. 实现落地记录（Flutter）

已按 P1–P3 完成，未改 Web。

**落地清单**

- `explore_controller.dart`：新增 `searchOpen` / `chromeHidden`，移除 `carouselCollapsed`；`selectRoute` 缩放 11 → 9，并在选中时关闭搜索面板。
- `explore_view.dart`：删除区域标签条 / 顶部速览卡 / 底部轮播；新增搜索胶囊（含筛选圆钮）、拖动让位手势（`Listener` + 6px 阈值 + 1.2s 恢复）、内联气泡层。
- `widgets/explore_search_panel.dart`（新）：chips、结果计数、筛选入口、结果行；输入时标题变为「找到 N 条路线」。
- `widgets/route_bubble.dart`（新）：236px 气泡、指针、近顶部翻转。
- `bottom_nav.dart`：探索页改为悬浮胶囊（inset 16 / r24 / bottom 8 / h56），新增 `hidden` 动画；`app_shell.dart` 以 `searchOpen || chromeHidden` 驱动。
- `trail_layers.dart`：新增 `cluster` 类型与 `buildRouteStartMarkersLod`（<5 按 72px 网格聚合、选中单独成点）。
- `trail_map.dart`：探索 LOD（<5 聚合 / 5–7.9 单点 / ≥8 标签 + 碰撞剔除）、聚合簇点击放大、紧凑双圆钮工具栏、`controlsHidden` 淡出、原生版权移至左下并避让底栏。

**与设计稿的差异（有意）**

| 项 | 设计稿 | 实现 | 原因 |
| --- | --- | --- | --- |
| 版权 | 左下自绘小字 | 原生 attribution 按钮（`bottomLeft` + 边距） | 保留可点击的完整署名，合规优先；真机需确认边距单位 |
| 气泡初始位置 | 贴标记 | 标记投影未就绪时兜底在底部中央（`maxHeight - 210`），投影到达后跳至标记旁 | 避免离线 / 首帧选中后约 1 秒无反馈 |
| 筛选入口 | 胶囊内圆钮 | 保留；面板结果头另有一个文字入口 | 覆盖「未开面板」与「已开面板」两种情境 |
| 结果标题 | 固定「此区域 N 条」 | 有搜索词时「找到 N 条路线」 | 搜索结果可能跨出当前视野 |

**验证**

- `flutter analyze`：0 issue。
- `test/shared/map/trail_layers_test.dart`（新）：3/3 通过（聚合覆盖、选中单独、高缩放不聚合）。
- `test/features/explore/explore_flow_test.dart`：2/2 通过（搜索 → 筛选 → 结果 → 气泡 → 详情 → 出发配置）。
- `test/features/navigation_test.dart`：3/3 通过（含悬浮底栏 BackdropFilter 断言）。
- 全量 `flutter test`：190 通过、4 失败，失败全部集中在 `test/shared/map_registry_test.dart`（期望 Liberty 单一样式 / 1 个图层项，实际仓库 `style_registry.dart` 已提供 5 套样式与 topo/carto 解析）。与探索页改动无交集，属既有不一致，本次未修改。

**真机待确认**

1. `attributionButtonMargins` 的边距单位（dp / px）与悬浮底栏的实际间距。
2. 低缩放聚合阈值在 430dp 宽设备上的观感（当前固定 72px 网格）。
3. 拖动让位与 MapLibre 原生手势的协同（`Listener` 不参与手势竞争，理论上不影响地图拖动）。