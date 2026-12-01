# CozyRoom 替换 FocusTrail 基地页执行计划

> 状态：阶段 0–8 已实施；正式 CozyRoom 路由、旧场景清理、整体审计与最终全量门禁均通过（2026-11-28）。真机/iOS 外部验收仍待补。阶段 2/3 验收记录见 `docs/baselines/cozyroom-phase-0/stage-2-3-report.md`  
> 阶段 4/5 验证：`node tool/run_gates.mjs --skip-builds` 全通过（233 项非 Golden、4 项 Golden）；Flutter Web release build 通过。  
> 适用范围：`focustrail_flutter/`  
> 目标平台：Android、iOS 为主，Flutter Web 用于开发预览  
> 源项目：`C:\Users\<user>\Downloads\cozyroom`（只读参考，不直接修改）  
> 本版原则：场景与 HUD 忠于 CozyRoom，家具页面忠于 FocusTrail，旧基地能力完整保留，源逻辑缺陷先修复再移植

---

## 1. 结论

将 CozyRoom 移植为 FocusTrail 的新“基地”Tab 在技术上可行。

推荐方案：

1. 用 Flutter 重写 CozyRoom 的 2.5D 场景，不使用 `AndroidView` 嵌入 Compose。
2. 原样复用 CozyRoom 的 stage、家具、宝箱 PNG，按源项目公式完成投影、锚点、深度排序和热区。
3. 基地场景、角色、灯光、动画、反馈气泡和 HUD 保持 CozyRoom 视觉。
4. 衣柜、收集品、生活日记等家具页面使用 FocusTrail 的 `FullscreenPage`、主题 token 和 shadcn 薄封装。
5. 保留 FocusTrail 原有日记、照片、纪念品、奇遇、成就、基地档案、商店和足迹入口。
6. CozyRoom 金币、装修、服饰、收集品和生活日记优先交付；FocusTrail 山行日记与山行纪念以只读分组方式合并展示，写操作仍留在原页面。
7. 先完成场景视觉垂直切片并验收，再扩展数据层和完整功能；验收前不切换正式基地路由。
8. 新旧基地代码先并存，正式切换并完成回归后再删除旧场景代码。

### 1.1 这是否是最优解

在“Android + iOS + Web 共用一套 Flutter 代码”的约束下，本方案接近最优：

- CozyRoom 是贴图式 2.5D 场景，`CustomPainter` 足够，无需引入游戏引擎。
- 原始贴图复用比重绘更能保证视觉一致性。
- Flutter 重写比 Android 专属嵌入更适合 iOS/Web。
- 页面复用 FocusTrail 设计系统，避免形成第二套页面风格。

但最优性依赖以下边界：

- “场景一致”指 stage、家具、角色、灯光、动画、热区和 HUD 构图一致。
- FocusTrail 底部导航属于新增应用外壳，不计入 CozyRoom 原始截图。
- 源项目逻辑缺陷按本文修正，不要求逐 bug 复刻。
- FocusTrail 数据合并不属于本次必交付范围。

---

## 2. 已确认决策

| 决策项 | 结论 |
|---|---|
| 迁移范围 | 只替换 Flutter 应用第四个“基地”Tab；根目录 React Web 项目不改 |
| 目标平台 | Android、iOS 为主，Flutter Web 用于开发预览 |
| 场景策略 | Flutter `CustomPainter` 重写，原样复用 CozyRoom PNG |
| 场景背景 | 固定 CozyRoom 纯白背景，不随 FocusTrail 暗色主题变化 |
| HUD 策略 | 顶部菜单、金币胶囊、装修按钮、宝箱按钮、反馈气泡保持 CozyRoom 视觉 |
| 子页面策略 | 衣柜、收集品、生活日记等页面使用 FocusTrail 风格 |
| 旧能力 | 保留 FocusTrail 日记、照片、纪念品、奇遇、成就、基地档案、商店、足迹入口 |
| 数据范围 | CozyRoom 专属数据持久化；FocusTrail 山行日记与山行纪念只读合并展示，不合并写操作 |
| 源数据处理 | 不迁移 CozyRoom 的 `cozy_bedroom.db` 用户数据 |
| 行为策略 | 保持源视觉与主要交互，修复奖励、幂等、种子、边界和反馈等逻辑缺陷 |
| 旋转策略 | 保留源项目的左右镜像翻转，不伪装成四向 90° 旋转 |
| 旧代码处理 | 先并存；正式切换和回归通过后，仅删除旧场景视图、绘制器和旧 assets |
| 实施方式 | 先视觉垂直切片，再数据与功能，最后测试、切换和清理 |

---

## 3. 源项目事实与行为修正

### 3.1 源项目技术事实

CozyRoom 是 Android Kotlin + Jetpack Compose 应用：

- UI：Compose + Material 3。
- 导航：`navigation-compose`。
- 状态：`ViewModel + StateFlow`。
- 持久化：Room，数据库文件 `cozy_bedroom.db`。
- 场景：7×7 等距房间，stage sprite、家具 sprite 与 `Canvas` 绘制角色。
- 家具：衣柜、抽屉、书桌日记、床、台灯、盆栽、地毯。
- 页面：衣柜、收集品、生活日记。
- 交互：家具点击、角色点击、缩放/平移、装修模式、移动、镜像翻转、台灯开关。

主要源文件：

- `app/src/main/java/com/example/ui/BedroomBaseScreen.kt`
- `app/src/main/java/com/example/ui/BedroomViewModel.kt`
- `app/src/main/java/com/example/ui/WardrobeScreen.kt`
- `app/src/main/java/com/example/ui/CollectiblesScreen.kt`
- `app/src/main/java/com/example/ui/DiaryScreen.kt`
- `app/src/main/java/com/example/isometric/`
- `app/src/main/java/com/example/data/`
- `app/src/main/res/drawable/sprite_*.png`

### 3.2 必须固化的场景校准参数

以下参数来自 `IsometricRoomCanvas.kt` 与 `SpriteCatalog.kt`，迁移时不得只凭感觉重调。

#### 舞台与投影

```text
baseStageW = min(widthPx * 0.94, heightPx * 0.66)
stageW = baseStageW * zoom
stageH = stageW * (stageImage.height / stageImage.width)
stageLeft = widthPx * 0.5 - stageW * 0.5 + panOffset.x
stageTop = heightPx * 0.46 - stageH * 0.5 + panOffset.y

origin.x = stageLeft + stageW * 0.500
origin.y = stageTop + stageH * 0.445
tileW = (stageW * 0.750) / 7
tileH = (stageH * 0.410) / 7
elevScale = tileW * 0.58
```

投影与逆投影：

```text
project(gx, gy, gz):
x = origin.x + (gx - gy) * tileW * 0.5
y = origin.y + (gx + gy) * tileH * 0.5 - gz * elevScale

screenToGrid(screen):
dx = screen.x - origin.x
dy = screen.y - origin.y
gx = (dx / (tileW * 0.5) + dy / (tileH * 0.5)) * 0.5
gy = (dy / (tileH * 0.5) - dx / (tileW * 0.5)) * 0.5
```

角色位置固定为 `gx = 3.45f`、`gy = 3.55f`。

#### 相机范围

- 默认缩放：`1.0`。
- 缩放范围：`0.68 ~ 2.25`。
- 水平平移范围：`±widthPx * 0.45`。
- 垂直平移范围：`±heightPx * 0.38`。
- 重置视角：缩放回到 `1.0`，平移回到 `Offset.zero`。

#### 家具 placement

| 家具 | widthTiles | anchorYRatio | tooltipElevationTiles |
|---|---:|---:|---:|
| 衣柜 | 1.28 | 0.92 | 2.15 |
| 抽屉柜 | 1.24 | 0.91 | 1.55 |
| 书桌日记 | 1.56 | 0.90 | 1.50 |
| 床 | 1.85 | 0.89 | 1.35 |
| 台灯 | 0.96 | 0.92 | 1.50 |
| 盆栽 | 1.15 | 0.94 | 1.35 |
| 地毯 | 2.35 | 0.50 | 0.55 |

#### 默认布局

| id | type | gx | gy | 源 rotation | 迁移 orientation |
|---|---|---:|---:|---:|---:|
| `wardrobe_main` | wardrobe | 0 | 1 | 90 | 1 |
| `desk_diary` | desk_diary | 3 | 0 | 0 | 0 |
| `drawer_collect` | drawer | 5 | 1 | 0 | 0 |
| `bed_cozy` | bed | 0 | 4 | 90 | 1 |
| `lamp_warm` | lamp | 2 | 5 | 0 | 0 |
| `plant_monstera` | plant | 5 | 4 | 0 | 0 |
| `rug_center` | rug | 3 | 3 | 0 | 0 |

台灯默认开启。

### 3.3 源行为修正表

| 源行为 | 问题 | 迁移决策 |
|---|---|---|
| `rotation` 支持 0/90/180/270 | 实际只按 `rotation % 180` 做水平镜像 | 数据改为 `orientation = 0/1`；界面文案使用“切换朝向”，不声称四向旋转 |
| `furnitureFootprint()` 已定义 | 移动碰撞未使用 footprint | 本次保留源锚点碰撞，不引入 footprint 增强；在仓库层强制边界检查 |
| 宝箱为 0 仍增加 350 金币 | 可无限刷金币 | 无宝箱时不发奖励，UI 给出明确提示 |
| 每日补给无日期判断 | 可重复领取 | 使用本地日期 key；同日只允许一次 |
| 金币操作读改写 | 连点可能重复奖励或覆盖余额 | Drift 事务 + UI busy 状态 |
| 日记数量为 0 时重新 seed | 用户删光日记后示例日记复活 | seed 仅在首次初始化执行；手动删空不重新生成 |
| 编辑日记重置 `createdAt` | 创建时间被修改 | 保留 `createdAt`，新增 `updatedAt` |
| 移动失败仍提示成功 | 用户得到错误反馈 | 仓库返回移动结果，UI 区分成功、越界、占用失败 |
| 家具类型未知时回退第一张 sprite | 可能静默显示错误家具 | 新实现应显式报错或使用明确占位，不静默错图 |
| 家具与角色仅 Canvas 点击 | 缺少键盘和屏幕阅读器入口 | 增加 Semantics 节点和快捷菜单入口 |

### 3.4 源测试基线

CozyRoom 当前只有投影往返测试和基础示例测试，没有覆盖奖励、种子、碰撞、页面或视觉回归。因此源项目只能作为**视觉和交互参考**，不能作为“逻辑全部正确”的基线。

---

## 4. 目标架构

### 4.1 总体原则

1. 新建独立 feature：`lib/features/cozyroom/`。
2. 保留 FocusTrail 四 Tab 信息架构。
3. 场景使用 `CustomPainter`，不引入第二套 UI 组件库。
4. 基地 HUD 属于特色交互表面，可保留 CozyRoom 自定义视觉，但必须提供 Semantics、触摸尺寸和减少动画支持。
5. 子页面只使用 FocusTrail 现有主题、页面骨架和标准控件封装。
6. CozyRoom domain models、catalog 和纯规则放 `lib/domain/`；持久化实现放 `lib/data/`。
7. feature 只通过 `lib/data/providers.dart` 访问 Provider。
8. 全屏业务页面使用 `OverlayController + OverlayHost`，不新增 GoRouter 业务路由。
9. Web 使用内存实现，保持刷新重置。
10. 正式路由切换前，新基地只通过开发预览入口访问。

### 4.2 页面结构

```text
AppShell
├─ 旅程 Tab：HomeView（不变）
├─ 探索 Tab：ExploreView（不变）
├─ 足迹 Tab：ArchiveView（不变）
├─ 基地 Tab：CozyRoomBaseView（新）
│  ├─ 等距卧室场景
│  ├─ 顶部 HUD：菜单、金币
│  ├─ 底部操作栏：宝箱、装修、重置视角
│  ├─ 快捷菜单
│  └─ 反馈气泡 / 奖励弹窗
└─ OverlayHost（AppShell 兄弟层，位于 BottomNav 上方）
   ├─ CozyWardrobeOverlay
   ├─ CozyCollectiblesOverlay
   ├─ CozyDiaryOverlay
   ├─ CozyChestRewardOverlay
   ├─ BaseModalOverlay（FocusTrail 日记、照片、基地档案）
   ├─ BookOverlay（纪念品、奇遇、成就）
   ├─ StoreOverlay
   └─ 其他现有 Overlay
```

注意：`OverlayHost` 当前由 `AppShell` 挂载，不属于 `CozyRoomBaseView` 子树。

### 4.3 模块划分

```text
lib/domain/
├─ models/
│  ├─ cozy_profile.dart
│  ├─ cozy_furniture.dart
│  ├─ cozy_collectible.dart
│  ├─ cozy_outfit.dart
│  └─ cozy_diary_entry.dart
├─ catalog/
│  ├─ cozy_furniture_catalog.dart
│  ├─ cozy_collectible_catalog.dart
│  └─ cozy_outfit_catalog.dart
└─ services/
   ├─ cozy_room_rules.dart
   └─ cozy_room_store.dart

lib/data/
├─ database/tables/
│  ├─ cozy_profiles.dart
│  ├─ cozy_furniture.dart
│  ├─ cozy_unlocked_collectibles.dart
│  └─ cozy_diary_entries.dart
├─ store/
│  ├─ drift_cozy_room_store.dart
│  └─ web_memory_cozy_room_store.dart
└─ seed/
   └─ cozy_room_seeder.dart

lib/features/cozyroom/
├─ controller/
│  ├─ cozy_room_controller.dart
│  ├─ cozy_wardrobe_controller.dart
│  ├─ cozy_collectibles_controller.dart
│  └─ cozy_diary_controller.dart
├─ ui/
│  ├─ cozy_room_base_view.dart
│  ├─ wardrobe_view.dart
│  ├─ collectibles_view.dart
│  ├─ diary_view.dart
│  ├─ chest_reward_view.dart
│  └─ widgets/
└─ scene/
   ├─ iso_math.dart
   ├─ iso_room_canvas.dart
   ├─ iso_furniture_renderer.dart
   ├─ sprite_catalog.dart
   ├─ cozy_room_palette.dart
   └─ cozy_room_motion.dart
```

`lib/features/cozyroom/` 内不创建 `data/` 或 `domain/` 子目录。

### 4.4 覆盖层使用约定

- 全屏页面：通过 `overlayAPIProvider.openPage(...)` 打开。
- 宝箱奖励：使用 `CozyChestRewardOverlay`，按 `FullscreenPage` 形态展示 FocusTrail 风格内容。
- 确认框：本次直接使用 `showAppConfirm()`。
- 快捷菜单：使用 `showAppSheet()`。
- 确认框直接使用 `showAppConfirm()`；`OverlayAPI` 只管理全屏页面栈，不提供会挂起的确认框 API。
- 不在 feature 中直接调用 `showShadDialog()`、`showShadSheet()`、`showDialog()` 或 `showModalBottomSheet()`。
- Android 返回键关闭栈顶 Overlay；快捷菜单关闭后再执行页面跳转。

### 4.5 底部导航预留

当前 `BottomNav` 已自行处理底部安全区。新基地不得再次叠加同一安全区。

在 `BottomNav` 暴露统一方法：

```text
BottomNav.reservedHeight(context)
= 62 + max(MediaQuery.paddingOf(context).bottom, 10)
```

CozyRoom 底部操作栏位置：

```text
dockBottom = BottomNav.reservedHeight(context) + 12
```

旧 `CabinView` 同步改用该方法，避免两套魔法数字。

### 4.6 旧页面复用与 feature 边界

FocusTrail 现有页面已经符合 shadcn 风格，本次不重复实现：

- `JournalModal`
- `PhotoAlbumModal`
- `BaseStatsModal`
- `SouvenirBookView`
- `EncounterBookView`
- `AchievementBookView`
- `StoreView`

`cozyroom` feature 不直接 import `cabin` 或 `collection` feature，而是打开 core 中已有的 Overlay 类型，由 `OverlayHost` 负责组合渲染。

因此旧基地视图可以删除，但以下文件必须保留：

- `features/cabin/controller/cabin_controller.dart`
- `features/cabin/ui/modals/`
- `BaseModalOverlay`
- `BookOverlay`
- `StoreOverlay`

---

## 5. 视觉与交互契约

### 5.1 场景还原范围

必须还原：

- 纯白场景背景。
- 原始 `sprite_stage.png`。
- 七类家具 PNG 与 `sprite_chest.png`。
- 7×7 棋盘格投影和网格叠加。
- 家具底部中心锚点。
- 地面层先绘制， elevated 家具与角色按 `gx + gy` 排序。
- 角色的鞋、裤、上衣、手臂、头、眼睛、腮红、头发、帽子和阴影。
- 台灯关闭时的低饱和效果、开启时的灯罩光晕和地面暖光。
- 点击弹跳、idle 呼吸、反馈气泡。
- 双指缩放、单指平移、重置视角。
- 家具实际 sprite rect 热区和角色 `boxBounds` 热区。

允许差异：

- FocusTrail 底部导航占据额外空间。
- CozyRoom 底部操作栏需要上移以避开 BottomNav。
- 标准奖励弹窗、确认框和提示使用 FocusTrail 组件。
- 页面字体、颜色、圆角、图标族使用 FocusTrail 设计系统。

### 5.2 HUD 还原范围

保持 CozyRoom：

- 左上 48dp 圆形菜单按钮。
- 右上金币胶囊与金币图形。
- 左下宝箱按钮与未开启数量徽标。
- 中间珊瑚橙“装修”按钮和蓝色“完成”按钮。
- 右下指南针/重置视角按钮。
- 底部操作栏圆角、阴影和间距。
- 场景反馈气泡的形状、深色背景和位置。

实现约束：

- HUD 是自定义视觉，不使用 Material 组件。
- 图标优先使用等价 Lucide；若形状差异影响验收，则用 `CustomPainter` 复刻源图标。
- 所有 HUD 按钮必须有 `Semantics`、最小 48dp 触摸区和键盘入口。
- HUD 不读取 FocusTrail 暗色场景 token；使用 `CozyRoomPalette`。

### 5.3 子页面风格

以下区域使用 FocusTrail 风格：

- 页面背景、标题、返回头部。
- 字体、颜色、间距、圆角。
- 按钮、输入、选择、筛选、开关、卡片。
- Dialog、Sheet、Toast、危险操作确认。
- 空态、加载态、错误态。
- 暗色/亮色主题。
- `FullscreenPage` 内容底部单独处理底部安全区，避免 home indicator 遮挡。

推荐组件：

| CozyRoom 组件 | FocusTrail 目标 |
|---|---|
| Material Button / OutlinedButton | `AppButton` |
| Material IconButton | `AppIconButton` |
| Material Surface / Card | `AppSurface` |
| Material TextField | `AppInput` |
| Material FilterChip | `AppSegmentedControl` 或项目筛选组件 |
| Material AlertDialog | `showAppConfirm` 或全屏页面 |
| Material ModalBottomSheet | `showAppSheet` |
| Material Scaffold | `FullscreenPage` / `AppPage`，不嵌套 `AppScaffold` |
| Material SnackBar | `showAppToast` |
| Material Icons | Lucide Icons |

### 5.4 动画与无障碍

- 尊重 `MediaQuery.disableAnimationsOf(context)`。
- `settings.animationQuality == low` 时停止持续 idle 与反馈动画。
- 基地 Tab 不活跃或应用进入后台时暂停 idle ticker，恢复可见后再启动。
- 弹跳、反馈和页面切换使用固定时长，便于 Golden 测试。
- 家具、角色、HUD 和快捷菜单均有 Semantics 标签。
- 提供“家具列表”快捷入口，使键盘和屏幕阅读器用户无需依赖 Canvas 热区。
- 200% 文字缩放下子页面主要操作仍可完成。

### 5.5 旧 FocusTrail 能力映射

| 旧能力 | 新入口 | 承载页面 |
|---|---|---|
| 山行日记 | 快捷菜单“山行日记” | `BaseModalOverlay(journal)` |
| 旅途照片 | 快捷菜单“旅途照片” | `BaseModalOverlay(photo)` |
| 纪念品 | 快捷菜单“纪念品收藏册” | `BookOverlay(souvenir)` |
| 已解锁奇遇 | 快捷菜单“奇遇明信片册” | `BookOverlay(encounter)` |
| 成就 | 快捷菜单“成就图鉴” | `BookOverlay(achievement)` |
| 基地档案、昵称、累计专注/里程、基地等级、壁炉等级 | 快捷菜单“基地档案” | `BaseModalOverlay(handbook)` |
| 当前昼夜状态 | 基地档案中的状态信息 | 只保留状态，不改变 CozyRoom 固定场景 |
| 山野商店 | 快捷菜单“山野商店” | `StoreOverlay` |
| 足迹统计与旅程档案 | 快捷菜单“足迹档案” | 跳转 `AppTab.archive` |
| 设置 | 旅程页现有设置入口 | `SettingsOverlay` |
| 家具标签显隐 | 快捷菜单开关“显示家具标签” | CozyRoom 本地 UI 状态 |

快捷菜单分为两组：CozyRoom 组包含“我的衣柜、卧室收集品、生活日记、今日补给、恢复默认布局、家具列表”；FocusTrail 组包含上表各项入口与“显示家具标签”开关；两组均使用 `showAppSheet()`。

说明：

- CozyRoom 固定白天白色场景，因此旧木屋的昼夜场景变体不再存在；当前昼夜状态保留在基地档案中。
- 基地等级、壁炉等级和累计数据仍保留在“基地档案”页面，不强行映射到 CozyRoom 家具。
- 旧木屋摆件装饰不再映射到 CozyRoom 场景，避免破坏场景一致性。

---

## 6. 数据设计

### 6.1 静态目录与用户状态分离

以下内容属于静态 catalog，不存入业务表：

- 家具类型、显示名、sprite 路径、placement 参数。
- 默认家具布局。
- 收集品名称、分类、描述、价格、图标类型。
- 服饰 ID、名称和颜色；domain catalog 不依赖 Flutter，颜色使用 ARGB int 或语义 key，由 UI 层转换为 `Color`。

数据库只保存用户状态：

- 金币、当前服饰、宝箱数、每日补给日期。
- 家具位置、朝向、激活状态。
- 已解锁收集品 ID。
- 生活日记。

### 6.2 Drift schema v3

将 `AppDatabase.schemaVersion` 从 2 升级到 3。

#### `cozy_profiles`

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int PK | 固定为 1 |
| `coins` | int | 默认 2400，非负 |
| `hatId` | text | 当前帽子 |
| `hairId` | text | 当前发型 |
| `topColorId` | text | 当前上衣 |
| `bottomColorId` | text | 当前下装 |
| `unopenedChests` | int | 默认 3，范围 0~9 |
| `lastDailyBonusDate` | text nullable | 本地日期 `YYYY-MM-DD` |
| `seedVersion` | int | 当前 seed/catalog 版本 |

#### `cozy_furniture`

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | text PK | 家具 ID |
| `type` | text | 家具类型 |
| `gx` | int | 0~6 |
| `gy` | int | 0~6 |
| `orientation` | int | 0 或 1，对应源镜像状态 |
| `isActive` | bool | 台灯激活状态 |

#### `cozy_unlocked_collectibles`

| 字段 | 类型 | 说明 |
|---|---|---|
| `collectibleId` | text PK | 已解锁收集品 ID |

#### `cozy_diary_entries`

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | int PK auto | 自增主键 |
| `title` | text | 标题 |
| `content` | text | 正文 |
| `mood` | text | 心情 |
| `createdAt` | text | ISO-8601，编辑时不变 |
| `updatedAt` | text | ISO-8601，编辑时更新 |

### 6.3 业务规则

#### 金币初始值

- 初始金币：2400。
- 初始未开启宝箱：3。
- 默认服饰：`hatId = none`、`hairId = bob_brown`、`topColorId = coral`、`bottomColorId = denim`。
- 初始解锁收集品：`c_rocket`、`c_cat`、`c_vinyl`。
- 每日补给：+200 金币、+1 宝箱，宝箱上限 9。
- 开启宝箱：+350 金币；若存在未解锁收集品，按 catalog 顺序解锁第一个。
- 收集品价格和初始解锁状态由静态 catalog 定义。

#### 每日补给

- 使用 `clockProvider` 获取时间，再转本地日期。
- 日期 key 使用现有 `dateKey()`。
- `lastDailyBonusDate == today`：拒绝。
- `today < lastDailyBonusDate`：拒绝，避免回拨系统时间刷奖励。
- 其他情况：在同一个 Drift 事务中更新金币、宝箱和日期。
- Web 内存实现使用相同纯规则。

#### 开启宝箱

- `unopenedChests <= 0`：不发金币、不解锁收集品。
- 事务中同时减少宝箱、增加金币、解锁收集品。
- UI 点击期间进入 busy 状态。

#### 解锁收集品

- 已解锁：拒绝。
- 余额不足：拒绝。
- 事务中同时扣款和写入解锁 ID。

#### 家具移动

- `gx/gy` 必须在 0~6。
- 非地面家具不能与另一件非地面家具共用同一锚点。
- 地毯允许与家具重叠。
- 本次不使用 footprint 碰撞，保持源交互。
- 返回 `moved / outOfBounds / occupied / notFound`。

#### 日记

- 新建：设置 `createdAt` 和 `updatedAt`。
- 编辑：保留 `createdAt`，更新 `updatedAt`。
- 手动删除全部日记后不重新 seed。
- 标题为空时使用“无题随记”；正文为空时不保存。

### 6.4 Seed、迁移和清空数据

- 所有默认数据在一个事务中初始化。
- 仅当 `cozy_profiles` 不存在时执行首次 seed。
- 示例日记固定为源项目两条：“搬进新卧室的第一天”（开心，`now - 1 天`）和“夜晚的暖黄台灯”（平静，`now - 1 小时`），正文逐字取自源项目，属于首次 seed 内容；后续手动删空不会恢复。
- 若 `cozy_profiles` 已存在但 `seedVersion` 较旧，只补齐缺失的家具和初始解锁记录，不覆盖用户金币、服饰、位置、朝向或日记。
- `clearAllData()` 会删除新表；下次访问 CozyRoom 时按全新用户重新初始化，并 invalidate CozyRoom Provider。
- v2 → v3 使用 `m.createTable(...)` 逐个创建新表，不修改或删除现有 FocusTrail 表。
- 执行 `dart run build_runner build --delete-conflicting-outputs`，更新并提交 `app_database.g.dart`。
- 增加 v2 → v3 迁移测试和清空数据测试。

### 6.5 Provider 与 Web

新增：

- `cozyRoomStoreProvider`
- `cozyProfileProvider`
- `cozyFurnitureProvider`
- `cozyUnlockedCollectibleIdsProvider`
- `cozyDiaryEntriesProvider`

分别接入：

- `lib/data/providers_io.dart`
- `lib/data/providers_web.dart`

Web 使用 `WebMemoryCozyRoomStore`，刷新后重置。

### 6.6 FocusTrail 数据合并

阶段 6 已实施两类只读合并：

- 生活日记页按来源筛选并合并展示山行日记；山行日记仅显示路线、心境、天气和正文，不提供编辑或删除。
- 卧室收集品页按来源筛选并合并展示山行纪念；山行纪念仅展示获得状态和故事，不提供金币解锁或购买。
- 两类数据分别计数，不做跨来源去重，不复制或迁移 FocusTrail 原始数据。

旧能力仍通过第 5.5 节入口继续访问。后续若需跨来源写操作，应单独立项，先解决写入归属、删除影响、目录聚合和冲突规则。

---

## 7. 分阶段执行计划

### 阶段 0：基线保护与参考素材

**目标**：建立可恢复基线，锁定视觉参考。

执行项：

1. 检查 `git status`。
2. 将当前未提交改动提交到基线分支，或生成并验证可恢复的 patch/stash。
3. 记录 Flutter 3.47.9、Dart 3.13.7、schema v2 和当前门禁结果。
4. 在 `focustrail_flutter/` 下运行 `node tool/run_gates.mjs --skip-builds`。
5. 复制 CozyRoom 九张场景 PNG 到独立 assets 目录。
6. 记录每张 PNG 的尺寸、格式、透明通道和校验值。
7. 在相同逻辑视口采集 CozyRoom 参考截图；对比图裁切掉系统栏和目标 BottomNav，HUD 与场景区域分别验收。
8. 确认源项目保持只读。

**验收**：

- 当前 FocusTrail 构建、测试和分层检查通过。
- 工作区状态清晰，存在真实回滚点。
- 场景 assets 清单完整。
- 参考截图覆盖 320 / 390 / 430dp。

**回滚点 R0**：基线提交或已验证 patch。

### 阶段 1：场景视觉垂直切片

**目标**：在不引入数据库的情况下证明场景可以还原。

执行项：

1. 新增 `assets/scene/cozyroom/` 并在 `pubspec.yaml` 注册。
2. 实现 `IsoMath` 和源投影公式。
3. 实现 `SpriteCatalog` 与 placement 参数。
4. 实现静态 stage、默认家具和角色绘制。
5. 实现深度排序、地面层和阴影。
6. 异步加载并缓存 `ui.Image`，提供明确加载态和错误态；不静默显示错误 sprite。
7. 使用内存默认数据，不接正式 Provider。
8. 增加 `lib/dev/cozyroom_preview_page.dart` 和预览入口。
9. 与 CozyRoom 参考截图叠加对比。

**验收**：

- 320 / 390 / 430dp 下 stage 完整显示。
- 家具位置、层级、锚点与源项目一致，允许误差不超过 1dp。
- 场景区域截图差异不超过 1%，差异仅允许抗锯齿边缘。
- 纯白背景在 FocusTrail 暗色主题下仍保持纯白。
- Web 可加载全部 sprite。

**回滚点 R1**：仅新增场景代码、assets 和开发预览。

### 阶段 2：场景交互与 HUD

**目标**：完成不依赖持久化的场景交互。

执行项：

1. 实现家具点击、弹跳和反馈气泡。
2. 实现角色点击与 idle 动画。
3. 实现台灯开关、灯罩光晕和地面暖光。
4. 实现缩放、平移和重置视角。
5. 实现装修模式、家具选择、镜像切换和内存移动。
6. 实现 CozyRoom 顶部 HUD 和底部操作栏。
7. 使用 `BottomNav.reservedHeight(context)` 避开底部导航。
8. 增加 Semantics 和“家具列表”快捷入口。
9. 接入 `showAppSheet()` 快捷菜单骨架。

**验收**：

- 所有家具热区与视觉位置一致。
- 单指平移后不会误触家具点击；双指缩放与点击手势正确仲裁。
- 移动、镜像、台灯和相机操作正常。
- 与 BottomNav 无重叠。
- 安全区、返回键、键盘和屏幕阅读器可用。
- 减少动画设置下停止持续动画。
- 不直接使用 Material 组件。

**回滚点 R2**：新场景仍只从开发预览进入。

### 阶段 3：CozyRoom 数据层与规则

**目标**：建立可靠持久化，修复源逻辑缺陷。

执行项：

1. 新增 domain models、静态 catalog 和纯规则。
2. 新增四张 Drift 表和 schema v3 迁移。
3. 更新 `app_database.g.dart`。
4. 实现 `DriftCozyRoomStore`。
5. 实现 `WebMemoryCozyRoomStore`。
6. 实现首次 seed 和 seedVersion。
7. 实现金币、宝箱、每日补给、收集品、家具和日记事务。
8. 接入 IO/Web Provider。

**验收**：

- v2 → v3 升级后 FocusTrail 数据不丢失。
- 零宝箱不能获得金币。
- 每日补给快速连点只生效一次。
- 解锁收集品扣款与解锁原子完成。
- 手动删空日记后重启不恢复示例日记。
- Web 与 IO 使用同一套业务规则。

**回滚点 R3**：schema additive migration，不切换 UI。

### 阶段 4：CozyRoom 页面与完整功能

**目标**：用 FocusTrail 风格完成 CozyRoom 子页面。

执行项：

1. 新增 `CozyWardrobeOverlay`、`CozyCollectiblesOverlay`、`CozyDiaryOverlay`、`CozyChestRewardOverlay`。
2. 在 `OverlayHost` 注册渲染。
3. 实现衣柜：分类、角色预览、实时换装。
4. 实现收集品：目录网格、详情、余额、解锁。
5. 实现生活日记：列表、心情筛选、新建、编辑、删除。
6. 每日补给使用 `showAppToast()`；宝箱奖励使用 `CozyChestRewardOverlay`。
7. 所有标准控件使用 FocusTrail 封装。
8. 家具点击延迟与源项目一致：反馈约 240ms 后打开页面。

**验收**：

- 三个家具页面可通过家具和快捷菜单进入。
- 零宝箱点击只提示，不发奖励；有宝箱时奖励 Overlay 内容正确。
- 返回键、关闭按钮和 Overlay 栈行为正确。
- 数据修改立即反映到场景或列表。
- 无 Material 组件直接引用。
- 暗色/亮色主题、空态、加载态和错误态完整。

**回滚点 R4**：新 Overlay 已注册，但正式基地路由未切换。

### 阶段 5：保留 FocusTrail 旧能力

**目标**：确保替换基地后旧能力不丢失。

执行项：

1. 按第 5.5 节补齐快捷菜单入口。
2. 保留 `BaseModalOverlay`、`BookOverlay` 和 `StoreOverlay`。
3. 保留 `cabin_controller.dart` 和旧 base modals。
4. 为“足迹档案”实现关闭 Sheet 后跳转 `AppTab.archive`。
5. 增加家具标签显隐开关。
6. 审计旧页面文案，删除或改写“完成路线解锁室内陈设”等不再适用于 CozyRoom 场景的说明；基地档案副标题改为不依赖旧沙发物件的表述，并显示当前昼夜状态。
7. 更新导航测试，覆盖所有新旧入口。

**验收**：

- 山行日记、照片、纪念品、奇遇、成就、基地档案、商店、足迹均可访问。
- 昵称编辑、累计专注、里程、基地等级和壁炉等级仍可查看。
- 设置入口保持可用。
- 不出现 feature 交叉 import。

**回滚点 R5**：可单独回退快捷菜单新增项。

### 阶段 6：FocusTrail 数据只读合并（已实施）

已按确认范围完成：

- 生活日记合并展示山行日记，支持“全部 / 生活日记 / 山行日记”来源筛选；山行日记只读。
- 卧室收集品合并展示山行纪念，支持“全部 / 卧室收集品 / 山行纪念”来源筛选；山行纪念只读。
- 保留 CozyRoom 日记编辑/删除和收集品金币解锁；FocusTrail 原始数据不变。
- 两类计数分别展示，不做跨来源去重；页面仍位于 CozyRoom feature，无跨 feature import。

**回滚点 R6**：移除两个页面的来源筛选和 FocusTrail Provider 订阅即可恢复阶段 5 展示。

### 阶段 7：测试、性能与平台验证

> 本地可验项已通过：全量门禁、246 项非 Golden、9 项 Golden、Web release、Android debug APK、独立 CozyRoom Web 预览。iOS 已新增 macOS CI job；Android 真机、iOS 真机/模拟器和真机 60fps/内存基线仍需外部环境。  
> 本次产物绝对值：Web release 108,241,263 bytes；CozyRoom Web 预览 108,166,786 bytes；Android debug APK 308,123,436 bytes；CozyRoom 场景 assets 1,762,702 bytes。无历史构建基线，不计算虚构增幅。

**目标**：达到可正式切换质量。

执行项：

1. 单元测试：
   - 投影、逆投影、stage 尺寸和 placement。
   - 热区、深度排序、移动边界、镜像状态。
   - 金币、宝箱、每日补给、收集品事务。
   - seed-once、日记编辑时间、清空数据。
2. Widget 测试：
   - 场景、HUD、快捷菜单、装修模式。
   - 衣柜、收集品、日记 CRUD。
   - 所有旧能力入口。
   - Overlay 返回行为。
   - 明暗主题、320 / 390 / 430dp、200% 文字、减少动画。
   - Semantics 和键盘操作。
3. Golden：
   - CozyRoom 场景与源参考图对比。
   - 固定动画时间点的场景。
   - 三个子页面。
4. 数据库迁移：
   - v2 → v3。
   - 原有数据保留。
   - 新表初始化。
   - `clearAllData()`。
5. 平台：
   - Android 真机。
   - iOS 模拟器/真机，需 macOS 环境。
   - Flutter Web 预览和主要键盘流程。
6. 性能：
   - sprite 解码和首次显示时间。
   - 缩放、平移、idle 帧率。
   - 内存峰值。
   - APK/IPA/Web 体积增量。
7. CI：
   - 保留现有 Ubuntu/Windows 门禁。
   - 增加 macOS iOS build job，至少执行 `flutter build ios --no-codesign`。

**验收**：

- `node tool/run_gates.mjs` 全量通过。
- 新增测试全部通过。
- Android、Web 主流程通过；iOS 在 macOS CI 或真机环境通过。
- 无新增 analyze warning/error。
- 分层检查通过。
- Android 中端机缩放、平移和 idle 保持 60fps，无持续丢帧。
- 记录性能基线并确认无明显内存泄漏。

**回滚点 R7**：逐提交修复，不改变总体架构。

### 阶段 8：正式切换与旧场景清理

**目标**：在全部验收通过后切换生产基地并删除旧场景。

执行项：

1. 将 `router.dart` 中 `AppTab.cabin` 映射到 `CozyRoomBaseView`。
2. 旧 `CabinView` 已在阶段 0 按用户要求提前删除；本轮接受该现状，不恢复旧视图，使用 CozyRoom 正式路由回归与提交级回滚。
3. 回归四 Tab、覆盖层、设置、商店、足迹和结算返回基地流程。
4. 删除：
   - `features/cabin/ui/cabin_view.dart`
   - 仅旧木屋使用的 painters/scene/assets
   - 旧 CabinView 专属测试和 Golden
5. 不删除：
   - `cabin_controller.dart`
   - base modals
   - `BaseModalOverlay`、`BookOverlay`、`StoreOverlay`
6. 更新文档、README 和目录说明。
7. 重新运行全量门禁。

**验收**：

- 四 Tab 导航通过。
- 所有新旧基地能力通过。
- 无旧场景生产代码引用。
- 无无用旧 assets。
- 新基地功能无回归。

**回滚点 R8**：旧 `CabinView` 已不存在，不能通过改路由回退；使用阶段 8 变更前的提交或已验证 patch 回滚。数据 schema v3 保持向后兼容，无需回退数据库文件。

---

## 8. 预计文件变更

### 8.1 新增

- `lib/domain/models/cozy_*.dart`
- `lib/domain/catalog/cozy_*.dart`
- `lib/domain/services/cozy_room_rules.dart`
- `lib/domain/services/cozy_room_store.dart`
- `lib/data/database/tables/cozy_*.dart`
- `lib/data/store/*cozy*`
- `lib/data/seed/cozy_room_seeder.dart`
- `lib/features/cozyroom/**`
- `lib/dev/cozyroom_preview_page.dart`
- CozyRoom 单元、Widget、Golden 和迁移测试
- `assets/scene/cozyroom/`

### 8.2 修改

- `lib/data/database/app_database.dart`
- `lib/data/database/app_database.g.dart`
- `lib/data/providers_io.dart`
- `lib/data/providers_web.dart`
- `lib/app/router.dart`
- `lib/app/overlay_host.dart`
- `lib/core/overlay/overlay_controller.dart`
- `lib/core/widgets/bottom_nav.dart`
- `pubspec.yaml`
- `test/features/navigation_test.dart`
- `test/features/cabin/base_modals_test.dart`
- `lib/features/cabin/ui/modals/base_stats_modal.dart`
- `test/golden/visual_baseline_test.dart`
- `.github/workflows/flutter-ci.yml`

### 8.3 暂不修改

- 根目录 React Web 项目 `src/`
- FocusTrail 旅程、探索、足迹核心业务
- 专注计时、结算、叙事、地图和购买规则
- CozyRoom 源项目
- FocusTrail 日记/照片/纪念品/奇遇的跨来源写操作

---

## 9. 风险与应对

| 风险 | 等级 | 应对 |
|---|---|---|
| 场景坐标、锚点或热区还原不准 | 高 | 阶段 1 先做垂直切片，固化源公式并做截图对比 |
| HUD 被错误替换为 FocusTrail 风格 | 高 | 明确 HUD 使用 `CozyRoomPalette`，仅子页面使用 FocusTrail token |
| 暗色主题污染白色场景 | 高 | 场景背景和 HUD 不读取 FocusTrail 场景 token |
| 零宝箱刷金币、重复领取 | 高 | 事务、日期判断、零宝箱检查和 UI busy 状态 |
| 示例日记复活 | 高 | seed 仅首次初始化，手动删空不重新生成 |
| 旧基地能力丢失 | 高 | 第 5.5 节映射表逐项验收，保留旧 controller 和 modals |
| feature 交叉 import | 高 | 新 feature 只打开 core Overlay 类型，不 import cabin/collection UI |
| BottomNav 安全区重复计算 | 中 | 使用 `BottomNav.reservedHeight(context)` |
| Overlay 确认框挂起 | 中 | 本次使用 `showAppConfirm()`，不使用未挂载的 Presenter |
| 家具镜像被误写成四向旋转 | 中 | 数据使用 `orientation`，验收明确只有两种朝向 |
| sprite 内存峰值过高 | 中 | 预解码缓存、限制解码分辨率、静态层缓存 |
| Web sprite 加载失败 | 中 | 显式加载态和错误提示，不静默错图 |
| iOS 无法在当前 Windows 环境验证 | 高 | 增加 macOS CI，或列为 macOS 真机验收 |
| 正式路由切换过早 | 高 | 阶段 8 才切换，之前只走开发预览 |
| 旧场景删除后影响统计页 | 中 | 保留 `cabin_controller.dart` 和 base modals |

---

## 10. 回滚策略

1. **场景回滚**：删除开发预览入口，不影响生产基地。
2. **UI 回滚**：旧 `CabinView` 已删除，通过阶段 8 变更前的提交或 patch 恢复；不能仅修改路由映射。
3. **Overlay 回滚**：移除 CozyRoom Overlay 注册，保留旧 Overlay 不变。
4. **数据回滚**：v3 采用 additive migration；业务代码可停止访问新表，但不回退已有数据库文件。
5. **资源回滚**：CozyRoom assets 使用独立目录，可整体移除。
6. **完整回滚**：回到阶段 0 的基线提交或已验证 patch。

---

## 11. 验收清单

### 场景与 HUD

- [x] 原始 stage、家具和宝箱 PNG 已原样复用。
- [x] 7×7 投影、stage 尺寸、锚点、深度排序与源项目一致。
- [x] 角色、服饰、阴影、灯光和动画还原。
- [x] 家具热区与视觉位置一致。
- [x] 缩放、平移、重置视角正常。
- [x] 台灯开关与光晕正常。
- [x] 装修移动和镜像切换正常。
- [x] HUD 保持 CozyRoom 视觉。
- [x] 场景在暗色主题下仍为纯白。
- [x] BottomNav 与底部操作栏无重叠。

### 页面

- [x] 衣柜、收集品、生活日记使用 FocusTrail 风格。
- [x] 所有标准控件使用项目封装。
- [x] 无 Material 组件直接引用。
- [x] 返回键、关闭按钮和 Overlay 栈正确。
- [x] 空态、加载态、错误态完整。
- [x] 200% 文字和键盘操作可用。

### 数据与规则

- [x] v2 → v3 迁移不丢失 FocusTrail 数据。
- [x] 零宝箱不能获得金币。
- [x] 每日补给每天只生效一次。
- [x] 快速连点不会重复发奖。
- [x] 收集品扣款和解锁原子完成。
- [x] 手动删空日记后不会恢复示例日记。
- [x] 编辑日记保留创建时间。
- [x] Web 刷新重置，规则与 IO 一致。

### 旧能力

- [x] 山行日记可用。
- [x] 旅途照片可用。
- [x] 纪念品、奇遇、成就图鉴可用。
- [x] 基地档案、昵称和统计数据可用。
- [x] 商店可用。
- [x] 足迹 Tab 入口可用。
- [x] 设置入口可用。

### 平台与质量

- [ ] Android 真机通过。
- [ ] iOS 在 macOS 环境通过。
- [x] Flutter Web 主流程通过（独立 CozyRoom 预览，9 张 sprite 全部加载，无控制台错误或失败请求）。
- [x] `dart format` 通过。
- [x] `flutter analyze` 无 error/warning。
- [x] `tool/check_layers.dart` 通过。
- [x] 非 Golden 测试通过。
- [x] Golden 和源参考图对比通过。
- [x] Web release build 通过。
- [x] Android build 通过（debug APK）。
- [ ] iOS build 通过。
- [ ] 真机性能基线记录，缩放/平移/idle 无持续丢帧（`integration_test/cozyroom_performance_test.dart` 探针已添加）。

### 收口

- [x] 正式路由已切换到 CozyRoom。
- [x] 旧 CabinView、绘制器和 assets 已清理。
- [x] 旧 controller、modals 和共享 Overlay 仍保留。
- [x] 文档已更新。
- [x] 最终全量门禁通过。

### 11.1 阶段 8 与整体审计结论（2026-11-28）

审计以文档契约为意图、以源码和自动化测试为证据，区分真实缺陷、文档过时与风格偏好。

| 项 | 证据与影响 | 决策 |
|---|---|---|
| 旧 `CabinView` 已提前删除，但文档仍要求保留一个回归周期 | 旧视图、painters、测试和日/夜 Golden 均不存在，R8 无法通过改路由回滚 | **改文档**：接受用户已确认的现状，R8 改为提交级或 patch 回滚 |
| 仓库写入失败后可能显示成功 | `CozyRoomController` 的朝向切换、恢复布局和台灯操作会在异常反馈后覆盖成功提示 | **改代码**：持久化返回成败，失败只显示错误；移动异常也统一反馈，补失败路径测试 |
| 角色热区优先级与源项目不一致 | 源项目按家具与角色的统一深度从前往后命中；旧实现无条件先命中角色，前方家具会被遮挡 | **改代码**：使用与绘制相同的前后顺序命中，补重叠热区测试 |
| 未挂载的确认框 API 可能永久等待 | `OverlayAPI.confirm()` 会打开 `ConfirmOverlay`，但 `OverlayPresenter` 未挂载，且当前业务没有调用方 | **改代码**：删除死 API、`ConfirmOverlay` 与 `OverlayPresenter`，确认框统一直调 `showAppConfirm()` |
| 正式路由仍指向占位页 | `router.dart` 的 `AppTab.cabin` 使用 `FeaturePlaceholder`，与阶段 8 目标冲突 | **改代码**：切换到 `CozyRoomBaseView`，删除无人引用的占位组件 |
| 旧木屋素材与目录说明残留 | `assets/scene/source/furniture-bits/` 无引用；cabin README 仍描述已删除场景 | **改代码/文档**：删除旧素材，重写 cabin README |
| 基地视图职责过多 | 菜单、HUD 与页面动作混在同一大文件，后续新增入口容易互相影响 | **改代码**：抽出 `cozy_room_menu.dart` 与 `cozy_room_hud.dart`，菜单只返回动作，页面层执行导航和持久化 |
| 日记与收集品页面仍超过 500 行 | 文件较大，但状态、CRUD 与只读合并逻辑属于同一页面职责，没有跨层或跨 feature 耦合 | **暂不改**：不为行数盲目拆分；后续新增复杂编辑或筛选能力时再按组件/控制器拆分 |
| 数据规则与 IO/Web 一致性 | 奖励、补给、解锁、移动、seed-once、日记时间戳、v2→v3 与清空数据均有实现和测试，未发现新的规则偏差 | **保留现状** |
| 架构边界 | CozyRoom 不直接 import data 实现或其他 feature，只通过 `data/providers.dart`；domain 无 Flutter 依赖 | **保留现状**：`CustomPainter` + 共享纯规则 + Drift/Web 双 store + Overlay 组合根仍是当前约束下的合理方案 |
| release 构建复用测试插件注册信息 | 测试后直接 `--no-pub` 构建会保留 `integration_test` / `flutter_native_splash` 注册项，导致 release Java 编译失败 | **修正构建流程**：标准 `flutter pub get` 后构建 release 已通过，无需改业务配置 |

最终验证结果：

- `node tool/run_gates.mjs` 全量通过：格式、分析、分层、251 项非 Golden、9 项 Golden、Web release、Android debug APK。
- Flutter Web release 产物 108,353,781 bytes；Android debug APK 308,179,726 bytes；Android release APK 149,678,179 bytes。
- release APK 首次使用 `--no-pub` 复用了测试阶段插件注册信息而失败；执行标准 `flutter pub get` 后重新构建通过。Gradle/AGP/Kotlin 仍有 Flutter 未来版本兼容警告，不属于本次功能回归。
- 正式 Web 应用浏览器验收通过：四 Tab、衣柜、收集品、生活日记、山行日记、照片、纪念品、奇遇、成就、基地档案、商店、设置、宝箱、每日补给、家具列表、足迹跳转与返回基地；9 张 sprite 均返回 HTTP 200，无控制台错误或未处理异常。
- Android/iOS 真机性能、内存与 iOS 构建仍属于外部验收，不以本地结果替代。

---

## 12. 非目标

本次迁移明确不做：

- 不修改根目录 React Web 项目。
- 不直接接入 CozyRoom 的 Room 数据库。
- 不迁移 CozyRoom 已有 `cozy_bedroom.db` 用户数据。
- 不使用 `AndroidView` 嵌入 Compose。
- 不引入第二套 Flutter UI 组件库。
- 不把家具镜像升级为四向旋转。
- 不改变 FocusTrail 的计时、地图、结算、叙事和购买规则。
- 不在本次合并 FocusTrail 日记、照片、纪念品和奇遇的写操作；仅山行日记与山行纪念提供只读展示。
- 不重做整个 FocusTrail 信息架构。
