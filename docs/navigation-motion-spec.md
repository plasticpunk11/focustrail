# FocusTrail 页面切换动效方案

> 范围：`focustrail_flutter`（iOS / Android，Flutter 3.50）
> 依据：`emilkowalski/skills`（`emil-design-eng` / `choreograph` / `animate` / `apple-design` / `mobile-native`）
> 状态：v3 已实施 P0–P2（P3 部分），实现记录见 §12
> 日期：2026-12-14

---

## 0. 结论先行

**动效不是"页面出现的方式"，而是"页面之间是什么关系"的可视化。**

FocusTrail 只有四种真实关系，对应四种运动语法：

| 关系 | 场景 | 运动语法 | 总时长 |
| --- | --- | --- | --- |
| **同级** | 5 个 Tab 之间 | 原地交叉淡入，**没有位移**；只有底栏胶囊在动 | 180ms |
| **层级** | 列表 → 详情、返回 | iOS 横推 / 拉出；Android 跟系统预测性返回 | 320 / 260ms（iOS） |
| **任务** | 创作台、Sheet | 纵向升起，背景不动 | 340 / 320ms（进场） |
| **同容器换内容** | 分段、筛选、空态、引用轮换、**全屏课表展开** | 短距位移 / 几何展开 | 160–260ms |

四条会**推翻现状**的判断：

1. **Tab 切换不应有横向位移。** 现在旧页反向 4dp、新页 8dp（`lib/app/tab_branch_container.dart:100-101, 162-163`）在表达"页面在横向排队"，但 Tab 是平级跳转：用户会从第 1 个直接点到第 5 个，方向没有语义；地图页被平移还会读成"地图滑走了"。位移删掉，只留淡入淡出。
2. **Tab 切换的尾巴太长。** 旧页 140ms 淡出、新页 220ms 淡入、重叠 140ms（`:127-140`），意味着约 0.14 秒内两页文字同时可见，密集文字会"重影"。改为旧 90ms / 新 180ms，180ms 结束。
3. **创作台不该用淡入。** 现在是 220ms 纯淡入（`lib/features/journal/ui/studio/journal_studio_page.dart:27-40`）。它是一个独立任务层，应改为从底部升起；淡入是"覆盖层"的语言，不是"进入任务"的语言。
4. **全屏课表不该 push 一个新页面。** 现在是 push `_FullscreenSchedule` + 220ms 淡入（`lib/features/schedule/ui/schedule_view.dart:135-154`）。同一份课表只是需要更多空间，应就地展开：容器 260ms 长大、底栏让位、滚动位置不变，路由栈不增长。

---

## 1. 现状盘点

| 场景 | 现状 | 位置 | 判断 |
| --- | --- | --- | --- |
| Tab 内容 | 旧 140ms 淡出 + 反向 4dp，新 220ms 淡入 + 8dp | `tab_branch_container.dart:127-179` | 方向无意义、重影、超出 200ms 预算 |
| Tab 透明度 | `_presence` 用 `easeOutStrong`，opacity 再乘 `easeOutCubic` | `tab_branch_container.dart:174` | 双重缓动，实际 30ms 内就接近全亮，220ms 名不副实 |
| 底栏 | 单控制器驱动胶囊 / 槽宽 / 文字，按压 0.97 已有 | `core/widgets/bottom_nav.dart:24-33, 476` | 保留，补触觉 |
| 页面隐藏 | `Offstage` + `TickerMode(false)` | `tab_branch_container.dart:165-171` | 正确，保留 |
| 分段控件 | 每段各自 150ms 变底色；手记段切换是硬切 | `core/widgets/app_segmented_control.dart:320`、`features/journal/ui/journal_page.dart:343` | 没有"一个指示块在移动"，三处实现还不一致 |
| 页内引用轮换 | 320ms 淡入 + 8% 上移 | `features/home/ui/home_view.dart:1503-1518` | 时长超预算；位移实际只有 ~2dp |
| 撤销条 | 180ms + 35% 位移 | `features/schedule/ui/widgets/schedule_undo_bar.dart:20-38` | 节奏对，位移略大 |
| 创作台 | 220ms 纯淡入 | `journal_studio_page.dart:27-40` | 模态用了覆盖层的语言 |
| 全屏课表 | push 一个 `_FullscreenSchedule`，220ms 淡入 | `schedule_view.dart:135-154` | 同一份课表新建页面，状态要绕共享控制器走 |
| 默认路由转场 | iOS Cupertino 500ms；Android（Flutter Material 默认）PredictiveBack，普通 push 回退 FadeForwards 450ms | 未设 `PageTransitionsTheme` | iOS 偏慢；Android 已是系统规范，保留 |
| Sheet | shadcn 默认 | `core/widgets/app_sheet.dart` | 未统一曲线与速度接管 |
| Onboarding | 300ms 淡入 + 位移 | `onboarding_flow.dart:226-228` | 一次性场景，可保留 |
| 减少动效 | Tab 容器与底栏已处理 | `tab_branch_container.dart:52`、`bottom_nav.dart:66` | 需覆盖新增的模态与页内切换 |

---

## 2. 决策框架：先过三道门，再谈曲线

### 门 1：频率

Emil 的频率表直接决定预算：

| 频率 | 场景 | 允许的动效 |
| --- | --- | --- |
| 一天几十次 | Tab 切换、分段切换、返回 | 近乎无感：≤200ms，只动透明度；不做 stagger |
| 一天几次 | Sheet、筛选面板、撤销条、全屏课表展开 | 标准转场：200–320ms |
| 一周几次 | 创作台 | 可以有"进入任务"的仪式感：340ms |
| 一次 | Onboarding、成就解锁 | 唯一可以叙事的区域 |

**第 50 次使用测试**：如果第 50 次点击 Tab 时你会想跳过这段动画，它就太长。

### 门 2：目的

每个转场只能回答以下之一，答不出就不做：

- **反馈**：点下去立刻有回执（胶囊移动、按压、触觉）
- **空间一致**：东西从哪来、回哪去（详情右进右出、Sheet 下进下出）
- **状态指示**：新页面已就位（淡入完成）
- **防跳变**：两屏内容硬切会像闪断（交叉淡入）

"好看"不是理由；"品牌感"只能放在低频场景。

### 门 3：角色

一次事件只能有一个 Lead：

| 场景 | Lead（用户必须注意到的） | Support | Static |
| --- | --- | --- | --- |
| Tab 切换 | 底栏胶囊（唯一发生空间位移的东西） | 新页淡入、旧页淡出 | 页面内容、底栏托盘 |
| 进入详情 | 新页 | 旧页视差后退 | 底栏（被覆盖） |
| 打开 Sheet | Sheet 面板 | scrim | 背后的页面 |
| 页内换视图 | 新内容块 | 旧内容块淡出 | 容器、标题 |

Tab 切换里，页面内容**不是** Lead。它不需要"飞进来"，只需要"已经在那里"。

### 这套判断对应 emil 的哪几条

| 本文决定 | 方法论来源 | 原文要点 |
| --- | --- | --- |
| Tab 只淡不滑 | `emil-design-eng` 的空间一致性 + `choreograph` 的角色分配 | 位移必须表达真实的空间关系；平级页面没有 |
| Tab 180ms、页内 160ms | `animate` 的频率门 | 一天几十次的界面只允许"近乎无感"的过渡 |
| 旧页 90ms、新页 180ms | `choreograph` 的退出规则 | 用户已经决定离开，退出同时、更短、更简单 |
| 不在 Tab 内容里 stagger | `choreograph` 硬规则 2 | 高频界面不做逐项入场；stagger 只在低频叙事里 |
| 创作台纵向升起 | `apple-design` 的空间一致性 + 材质层级 | 模态是一层任务，用纵向；层级下钻才用横向 |
| 透明度不用强曲线 | `animate` 的"不要凭感觉造曲线" + 双重缓动问题 | 曲线要匹配属性；强 ease-out 只适合位移 |
| 转场从当前值重定向 | `apple-design` 的可打断性 | 动画必须能在任意时刻被抓住并反向 |
| Sheet 才用弹簧 | `emil-design-eng` 的弹簧适用场景 | 只有手势驱动、可带速度的交互才需要弹簧 |

---

## 3. 动效规范

### 3.1 Tab 切换（同级）

**主张：位移归底栏，内容只做透明度。**

底栏胶囊是唯一承载"你从哪里来、到哪里去"的元素；页面内容瞬时替换会闪断，所以补一层 180ms 的淡入。两者同时开始，谁也不等谁。

#### Timeline

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 胶囊（位置 + 宽度） | Lead | 0ms | 180ms | 位移 + 宽度插值，`easeOutStrong` | — |
| 选中项文字揭示 | Support | 0ms | 180ms | 裁剪揭示，不重排 | 与胶囊同控制器 |
| 旧页 | Support | 0ms | 90ms | opacity 1→0，线性 | 与新页交叉 |
| 新页 | Support | 0ms | 180ms | opacity 0→1，线性 | 与旧页交叉 |
| 触觉 | Support | 0ms | — | `selectionClick()` | 与胶囊同帧 |

总时长 **180ms**；任意时刻只有一页接收指针与语义。

#### 为什么这样定

- **不位移**：Tab 的顺序不是空间顺序。给平级页面加方向，等于教用户"第 5 页在第 1 页右边很远"，而底栏胶囊已经准确表达了位置。
- **旧页更快**：用户已经决定离开，退出不该拖住进入（`choreograph`：exits are simultaneous, shorter and simpler）。
- **新页不是等旧页走完**：两者同帧开始，180ms vs 90ms 只是让重叠更短，不是排队。
- **透明度不要用 `easeOutStrong`**：这条曲线在 20% 时间点已经走完 68%，180ms 的淡入会在 30ms 内"啪"地亮起，等于硬切。透明度用线性（或极弱 ease-out），强曲线只留给位移。
- **不做 stagger / hero / 3D 翻页**：Tab 内容一天看几十次，任何"逐项入场"都会在第 3 次使用时变成等待。

#### 首次进入与快速连点

- **首次进入某个 Tab**：同一动效，不额外加"首次入场"。首次构建地图/3D 的耗时属于加载问题，不能用动画掩盖。
- **快速连点 5 个 Tab**：每层从**当前 opacity** 重定向；非活动层一律向 0，活动层向 1；不得 `forward(from: 0)`。最坏情况只允许"当前页 + 一个正在退出的旧页"。
- **重按当前 Tab**：不播放页面转场。若有滚动容器，240ms 滚回顶部；若分支栈更深，走 pop 转场回根。

#### 平台视图的硬约束（地图 / 3D WebView）

Explore 的 MapLibre 和专注页的 WebView 都是 platform view。Flutter 对 platform view 的透明度合成在 Android/iOS 上并不总是生效，可能出现"地图不淡出、直接硬切"或一帧黑。

- **必须真机验证**，不能只看模拟器。验证方法：在地图上盖一层 50% 黑，停留 1 秒；地图不变暗，就说明该 platform view 不参与 opacity 合成。
- 若地图不参与淡出：不要对地图做 opacity。改用整块**纸色盖层**——点击后 80ms 用 `bgCanvas` 把内容区盖满，在完全遮住时切换页面，再 100ms 淡出盖层（总 180ms）。观感是"翻过一页纸"，而不是坏掉的淡入。只在含 platform view 的分支启用，其余 Tab 仍用普通交叉淡入。
- 任何情况下都不要对地图做 `Transform.scale`。

#### 底栏细节

- 胶囊用 180ms `easeOutStrong`，不要弹簧：这是每天几十次的定位反馈，回弹会显得轻浮。
- 按压 0.97 已经实现（`bottom_nav.dart:476`），保留；只缩内容，不缩托盘。
- 选中图标 1.03 的微放大已经实现，它是状态指示，不需要再加动效。
- 触觉用 `selectionClick`，一次点击一次，不重复。

---

### 3.2 页内界面切换（同容器）

页内切换分四类，**只有"有左右顺序"的那一类才给方向**。

#### A. 分段控件 / 筛选（有顺序）

例：课表日/周、手记「手账本 / 成就护照」、档案时间范围。

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 分段指示块 | Lead | 0ms | 160ms | 位移 + 宽度，`easeOutStrong` | — |
| 旧内容 | Support | 0ms | 100ms | opacity→0，反向 4dp | 与新内容交叉 |
| 新内容 | Support | 0ms | 160ms | opacity→1，同向 12dp→0 | 与旧内容交叉 |

- 方向 = 新索引 − 旧索引；从右往左选，内容向左推。
- **例外：joined toggle 不做滑动胶囊**。`AppSegmentedControl` 是首尾圆角、中间直角的拼接组（`core/widgets/app_segmented_control.dart`），单个胶囊滑过会破坏拼接；保留逐段底色，但把过渡收紧到 `MotionTokens.segment`（120ms）。手记 `_SectionSwitch` 仍是硬切，后续若统一组件再一起处理。
- 总时长 **160ms**，不 stagger。
- 旧内容在开始时就退出布局占位（同尺寸容器里用 `Stack` 叠放即可）。
- 快速连点：最多保留两层；第 3 次点击必须取消尚未完成的第一层。

#### B. 就地替换（无方向）

例：首页引用轮换、统计数字、空态 ↔ 有数据、撤销条。

| 元素 | 角色 | 开始 | 时长 | 动作 |
| --- | --- | --- | --- | --- |
| 旧内容 | Support | 0ms | 100ms | opacity→0 |
| 新内容 | Support | 0ms | 160ms | opacity→1，向上 6dp→0 |

- **总时长 160ms**，位移 6dp（阅读方向向上，不左右）。
- 不缩放、不做 3D 翻转。
- 空态 ↔ 有数据只淡换整块，不对列表项逐个 stagger。

#### C. 展开 / 折叠

例：详情页"更多"、设置分组、课表空档折叠、**全屏课表**。

普通折叠：

- 高度 + 透明度 **220ms**，`easeInOutStrong`。
- 只动容器，内容跟着容器走，不做第二层入场（`choreograph`：one entrance per container）。
- 内容在裁剪边缘用 60ms 透明度收尾，避免文字"从线里长出来"。

**全屏课表：就地展开，不走路由。**

"直接"指不新建页面、不做淡入，不是 0ms 硬跳；几何仍然要 260ms，让眼睛跟得上。同一份 `ScheduleView` 从"底栏上方"长到全屏，滚动位置不变，只是多显示几个小时。

| 元素 | 角色 | 开始 | 时长 | 动作 | 关系 |
| --- | --- | --- | --- | --- | --- |
| 底栏 | Lead | 0ms | 200ms | 下滑 + 淡出，让出底部 | — |
| 头部 | Support | 0ms | — | 切换为紧凑栏（返回 + 标题），不做交叉淡入 | 与底栏同时 |
| 周条 | Support | 0ms | — | 非日视图也固定显示周条 | 与头部同时 |
| 撤销条 | Support | 0ms | 260ms | 从底栏上方移到系统安全区上方 | 与底栏同时 |
| 时间轴内容 | Static | — | — | 不重建、不二次入场；可见区域随底栏让位扩大 | — |
| 返回 | — | — | — | 系统返回先收起展开，再退出 Tab | — |

- 页面本来就是全屏绘制、底栏是浮层，所以"展开"是 chrome 退场，不是容器长高：底栏 200ms 让位、撤销条 260ms 归位；不做透明度转场，不做缩放。
- 展开状态复用已有的 `ScheduleViewState.fullscreen`，不是路由；`AppShell` 监听它隐藏 `BottomNav`，与 Explore 的 chrome 让位复用同一机制。
- 头部不做 180ms 交叉淡入：切换的是同位置、同高度的栏，硬切比淡入更干净；要动画需先把两栏高度统一。
- 展开 / 收起时保持 `scrollController` 的 offset；如果当前 offset 会让底部空出，按最小位移夹一下，不做滚动动画。
- 这是"同一视图获得更多空间"，所以纵向位移为 0、没有新页面。

#### D. 列表数据更新

例：完成一个任务后列表重排。

- 不整页动。被改变的行 120ms 高亮/淡入；其余行位置变化用 200ms 隐式动画。
- 1–2 项变化不做 stagger；超过 5 项变化只动容器，不动每一行。

---

### 3.3 层级推进（列表 → 详情）

目前没有真正意义上的详情路由（路线详情是 Sheet），但规范要先立住，避免以后每加一个页面就自定义一次。

| 方向 | 平台 | 转场 | 时长 |
| --- | --- | --- | --- |
| 进入 | iOS | 横向推入，旧页视差后退 30%（带投影，不压暗） | 320ms |
| 进入 | Android | 系统 `PredictiveBackPageTransitionsBuilder`；普通 push 回退 `FadeForwards`（旧页视差 25%） | 450ms（Flutter 近似值） |
| 返回 | iOS | 反向 | 260ms |
| 返回 | Android | 系统手势驱动 | 系统决定 |

- **不要直接用 Flutter 的 `CupertinoPageTransitionsBuilder`**：它在这套 SDK 里是 500ms，比原生 iOS 慢，日常下钻会显得拖。用 `CupertinoPageRoute` 子类把 `transitionDuration` 覆写为 320ms，保留边缘返回手势与视差。
- Android 保留 Flutter 3.50 的默认 `PredictiveBackPageTransitionsBuilder`：返回手势有系统预览，普通 push 自动走 `FadeForwards`。**不要**为了对齐 300ms 自定义转场，那会丢掉系统返回预览；450ms 是 Flutter 对原生 800ms 弹簧的近似，已经是当前最优。
- 手势 1:1 跟手；松手按"已过 30% 或速度 > 500dp/s"决定完成/取消；取消时从当前位置回弹，不跳回起点。
- **Tab 之间永远不 push**。跨 Tab 用切换，不用转场。

---

### 3.4 任务模态（创作台 / Sheet）

模态的核心不是"从哪边进来"，而是"这是一层任务，不是下一页"。

#### 创作台（纵向模态）

选择理由：它是独立任务（自有画布、工具 dock、隐藏底栏），一周几次，够低频，允许 340ms 的"进入任务"仪式；横向 push 会把它读成"手记列表的下一页"，但它不是从列表里长出来的。

| 元素 | 开始 | 时长 | 动作 |
| --- | --- | --- | --- |
| 创作台页 | 0ms | 340ms | 从底部升起（Offset 0,1 → 0），`easeDrawer` |
| 背景页 | — | — | 不动、不缩放（被不透明页覆盖） |
| 顶部投影 | 0ms | 340ms | 随升起淡入，分离层级 |
| 状态栏 | 0ms | 150ms | 图标明暗切换 |

- 退出 260ms，原路向下；退出时背景页不做"恢复动画"，它本来就没动。
- **不做下拉关闭**：画布可能有未保存内容，纵向手势只用于进场/退场，关闭走明确的按钮或系统返回，避免误触丢稿。
- 若未来需要"卡片堆叠"效果（背景缩到 0.96），只在 iOS 上做，且缩放幅度 ≤4%；Android 保持不缩放。

#### Sheet

| 元素 | 开始 | 时长 | 动作 |
| --- | --- | --- | --- |
| 面板 | 0ms | 320ms | 底部升起，`easeDrawer` |
| Scrim | 0ms | 200ms | 0 → 0.7 |
| 内容 | 0ms | 随面板 | 不单独入场 |

- 拖拽 1:1，scrim 透明度 = 1 − 拖拽进度。
- 松手：位移超过 30% 或速度 > 800dp/s 关闭；否则回弹。回弹用临界阻尼（damping 1.0，response 0.3），**不弹跳**；只有"甩出"才允许 0.8 阻尼。
- 关闭 220ms，scrim 同步；关闭过程中可以再次抓住并反向，不锁输入。

#### 轻覆盖层（搜索面板 / 气泡 / 确认框）

- **搜索面板**：从顶部 −8dp + 淡入，180ms；同时地图 chrome 让位。
- **气泡/浮层**：从触发点方向进入，`scale 0.96 → 1` + 淡入，160ms；`transform-origin` 对齐触发元素。
- **确认框**：居中，`scale 0.96 → 1` + 淡入 160ms；不从触点弹出（模态不锚定）。
- 同一事件只动一个容器，内容不二次入场。

---

### 3.5 地图页 chrome 让位

现状：拖动地图时底栏与控件 260ms 让位，1.2s 后恢复（`features/explore/ui/explore_view.dart:232`）。

- 收紧到 **200ms**，与 chrome 隐藏同帧开始；底栏位移略慢 40ms 收尾即可，不要各自为政。
- **不跟手指**：拖动是直接操作，chrome 跟手会像"界面在抖"。让位是状态变化，不是手势映射。
- 恢复时不做延迟动画，直接 200ms 回位；1.2s 的静止计时保留。

---

## 4. 不动的清单

专业动效的一半是"删掉什么"。以下五项明确不动：

1. **Tab 页面内容**：不做位移、缩放、hero、3D 翻转。页面内容在 Tab 切换里只改变透明度。
2. **底栏托盘**：除了胶囊、选中文字和隐藏/显示，托盘本身不缩放、不变形、不改模糊半径。
3. **Tab 内的列表与卡片**：进入 Tab 不逐项 stagger。内容随页面一次性出现。
4. **地图相机与 3D 场景**：不因切 Tab、收起 chrome、打开面板而移动镜头。
5. **模糊与材质**：不对外层 `BackdropFilter` 的 blur 半径做动画；底栏玻璃在页面交叉淡入期间保持静态。

另外：**冷启动不做整页淡入**。应用直接落在目标 Tab，闪屏之后不要再来一次"渐显"。

---

## 5. 打断、连续操作与减弱动效

### 打断

- 所有转场从**当前呈现值**重定向；禁止 `forward(from: 0)`、禁止先归零再播放。
- Tab：每层维护自己的 presence（0–1）；反向时从当前值继续，不重置。
- 路由：返回手势全程 1:1；中途反向不跳变。
- Sheet：拖拽可随时接管正在进行的入场/退场。
- 页内：分段切换最多两层，第三次点击取消最旧的一层。

### 连续操作

必须通过的三个用例：

1. 100ms 内连点 5 个 Tab：不出现两页同时全亮，不出现空白帧。
2. 打开 Sheet 到一半点关闭：面板从当前位置向下，不回弹到顶再关。
3. 详情页返回手势拉到一半松手取消：页面回到 1.0，不闪。

### 减弱动效（Reduce Motion）

| 场景 | 处理 |
| --- | --- |
| Tab 切换 | 120ms 交叉淡入，**位移为 0**（底栏胶囊也不滑动，直接落位） |
| 页内切换 | 100ms 淡入，位移为 0 |
| 创作台 | 150ms 淡入，不做升起 |
| 全屏课表 | 直接落位（0ms），不做高度动画；底栏同时消失 |
| Sheet | 150ms 淡入；拖拽仍 1:1（直接操作不属于装饰） |
| 详情 | 系统"减弱动态效果"下用淡入替代横移 |

`MediaQuery.disableAnimationsOf(context)` 为 true 时，所有 `Duration` 归零或走上表；不允许"缩短但保留位移"。

---

## 6. Token 与实现

### 6.0 要不要引入动画库：第一性原理

页面转场可以拆成三件事：**时间函数**（补间）、**状态所有权**（谁在动、何时反向）、**合成**（最终落到哪个 layer）。动画库主要改善第一件，对第二件几乎无能为力——而本项目的难点恰好在第二件。

先把需求拆成能力，而不是先看库的功能表：

| 需要的能力 | 具体场景 | Flutter 内置 | 库能多给什么 |
| --- | --- | --- | --- |
| 单属性过渡 | 淡入、位移、高度 | `AnimationController` / `Tween` / `Curve` / `AnimatedContainer` | 更短的声明式写法 |
| 多元素编排 | Tab 内容 + 胶囊 + 文字 | 一个 controller 驱动多个 tween | stagger 语法糖 |
| 手势驱动 + 速度接管 | Sheet 拖拽、返回手势 | `GestureDetector` + `SpringSimulation` + 当前值重定向 | 更顺的 API |
| 可打断 | 连点 Tab、反向拖 | `animateTo` 从当前值；每层 presence | 多数库仍要自己写状态机 |
| 路由转场 | 创作台、详情 | `PageRouteBuilder` / `CustomTransitionPage` | 预制转场 |
| 测试与可控 | widget test 逐帧采样 | `pump` + 直接读 opacity | 黑盒，采样更难 |

候选并不缺：`flutter_animate`、`animate_do` 这类声明式库都能把 200ms 淡入写成一行。问题在于它们的强项是"一次性入场"，而本项目的难点是"中途反向"和"谁该退"。

**结论：不引入。**

理由不是"已经有代码"（沉没成本），而是：

1. 本项目最难的不是补间，是**状态机**：快速连点、反向、分支保活。库不会替我们决定"哪一页该退、从哪个值重定向"；这部分仍然要手写。
2. 需求面很窄：四种转场、一个共享 `ViewSwap`、一个 Sheet 速度接管。引入库换来的是语法糖，付出的是依赖、版本耦合（Flutter 3.50 / shadcn 0.61）和一层不可控抽象。
3. 可验证性：内置动画可以在 widget test 里按毫秒 `pump` 并直接断言 opacity；库的封装会让逐帧验收变难。
4. 性能：`FadeTransition` / `SlideTransition` 已经走 compositing；库最终还是落到同一套 layer，没有额外收益。

什么时候重新评估：

- 需要跨路由的共享元素（先用内置 `Hero`；Hero 不够再考虑）。
- 需要复杂弹簧编排（多元素、速度继承）且内置 `SpringSimulation` 写起来明显失控。
- 需要 designer-authored 时间线（Rive / Lottie），但那是插画/图标动效，不是页面转场。

不引入库，但引入一个共享原语：`ViewSwap`（§6.3），把"方向 + 时长 + 旧层退出"收在一处。

### 6.1 动效 token（扩展 `core/theme/motion_tokens.dart`）

现有 token 的问题：`base = 220ms` 同时承担 Tab 淡入、胶囊、文字三件事，语义不清；`exit = 140ms` 对 Tab 太慢。建议改为按事件命名：

| Token | 值 | 用途 |
| --- | --- | --- |
| `press` | 100ms | 图标/按钮按压 |
| `tabOut` | 90ms | 旧页淡出 |
| `tabIn` | 180ms | 新页淡入 |
| `tabTotal` | 180ms | Tab 转场总时长（控制器） |
| `capsule` | 180ms | 底栏胶囊/槽宽 |
| `viewOut` | 100ms | 页内旧内容 |
| `viewIn` | 160ms | 页内新内容 |
| `viewShift` | 12dp | 分段切换位移 |
| `chrome` | 200ms | 地图 chrome 让位 |
| `segment` | 120ms | 分段控件选中底色（joined 形态） |
| `sheetIn` / `sheetOut` | 320 / 220ms | Sheet |
| `modalIn` / `modalOut` | 340 / 260ms | 创作台 |
| `expandIn` / `expandOut` | 260 / 220ms | 全屏课表就地展开 |
| `scrim` | 200ms | 遮罩 |
| `pagePush` / `pagePop` | 320 / 260ms | 详情 |

曲线沿用现有两条，新增一条：

```dart
static const Curve easeOutStrong = Cubic(0.23, 1, 0.32, 1);   // 位移：胶囊、模态
static const Curve easeInOutStrong = Cubic(0.77, 0, 0.175, 1); // 屏内位移/展开
static const Curve easeDrawer = Cubic(0.32, 0.72, 0, 1);       // 模态/Sheet 升起
// 透明度不用上面三条：线性即可（强曲线会把 180ms 淡入压成 30ms 的硬切）
```

### 6.2 Tab 容器改法（最小 diff）

删掉 `_enterOffset` / `_exitOffset` 与 `Transform.translate`，把 220ms 控制器拆成两段：

```dart
// _BranchLayerState
static const Duration _out = MotionTokens.tabOut;   // 90ms
static const Duration _in = MotionTokens.tabIn;     // 180ms

void _animateTo(bool active) {
  if (widget.reduceMotion) {
    _presence.value = active ? 1 : 0;
    return;
  }
  // 线性：透明度只控制可见性，不再叠第二层缓动
  _presence.animateTo(
    active ? 1 : 0,
    duration: active ? _in : _out,
  );
}

// build
return Offstage(
  offstage: !visible,
  child: TickerMode(
    enabled: visible,
    child: IgnorePointer(
      ignoring: !widget.active,
      child: ExcludeSemantics(
        excluding: !widget.active,
        child: FadeTransition(
          opacity: _presence,
          child: child, // 不再包 Transform
        ),
      ),
    ),
  ),
);
```

注意两点：

1. `TabBranchContainer` 最底层要有一层不透明的 `bgCanvas`。交叉淡入时新页还没画满，没有这层底会露出 scaffold 的黑/白，形成一帧闪白。
2. `Offstage` 在 value 归零后必须生效，否则后台 Tab 的地图/3D ticker 会继续跑。若真机上地图 platform view 不参与透明度，按 §3.1 的纸色盖层方案处理。

### 6.3 统一页内切换组件

新增 `core/widgets/view_swap.dart`，收敛现有 `AnimatedSwitcher` 用法：

```dart
ViewSwap(
  child: content,
  direction: switchDirection, // -1 / 0 / 1
  duration: MotionTokens.viewIn,
  shift: MotionTokens.viewShift,
)
```

- `direction == 0`：6dp 向上淡入（就地替换）。
- `direction != 0`：12dp 横向 + 淡入；旧内容 4dp 反向淡出。
- 内部只保留最多两层；`layoutBuilder` 叠放，旧层立即退出布局占位。
- 替换点：`home_view.dart:1503`（320ms → 160ms）、`schedule_undo_bar.dart:20`（位移 0.35 → 0.25）、`departure_config_sheet.dart:308`。

### 6.4 路由转场

不依赖 `ShadApp` 是否暴露 `PageTransitionsTheme`，用一个 `Page<T>` 把 iOS 详情包成自定义 Cupertino 路由：

```dart
// core/navigation/app_transitions.dart
// 仅 iOS：保留边缘返回手势，只把默认 500ms 压到 320ms。
class AppCupertinoRoute<T> extends CupertinoPageRoute<T> {
  AppCupertinoRoute({required super.builder, super.settings});

  @override
  Duration get transitionDuration => MotionTokens.pagePush;

  @override
  Duration get reverseTransitionDuration => MotionTokens.pagePop;
}
```

要点：**不要用 `CustomTransitionPage` 做 iOS 详情**——它没有边缘返回手势；也不要直接套 500ms 的 `CupertinoPageTransitionsBuilder`。Android 完全不套这层，保留系统 `PredictiveBackPageTransitionsBuilder`。

- iOS 详情：`AppCupertinoRoute` 在 go_router 里包成 `Page<T>`，320ms 推入 / 260ms 返回，旧页 30% 视差由 Cupertino 自带。
- 创作台：用 `modalPage()`，`Offset(0, 1) → 0`，340ms `easeDrawer`；只替换 `journal_studio_page.dart` 的 `PageRouteBuilder`。
- **全屏课表不新增路由**：已删除 `_openFullscreen` 与 `_FullscreenSchedule`，复用已有的 `ScheduleViewState.fullscreen`；`ScheduleHeader` 增加返回键并隐藏分段/新建，`AppShell` 监听 `fullscreen` 隐藏底栏，系统返回先收起。
- Android：不自定义 `PageTransitionsTheme`，保留默认 `PredictiveBackPageTransitionsBuilder`；详情页若未来新增，走系统 450ms fade-forward + 预测性返回。

### 6.5 Sheet 与触觉

- `app_sheet.dart` 统一传入曲线/时长；若当前 shadcn 版本不支持自定义曲线，先包一层 `ShadSheet` 的 `transitionBuilder`（或自建容器），再在 P2 补速度接管。
- 触觉只在"选择"发生：Tab 切换、Sheet 吸附、分段切换。滚动、拖动过程不持续震动。

---

## 7. 落地顺序

| 阶段 | 内容 | 影响面 | 预估 |
| --- | --- | --- | --- |
| **P0** | 扩展 token；Tab 容器去位移、改 90/180；底栏胶囊 180ms + 触觉 | `motion_tokens.dart`、`tab_branch_container.dart`、`bottom_nav.dart` | 0.5 天 |
| **P1** | `ViewSwap`；替换首页引用、撤销条；分段控件收紧到 120ms（joined 形态不做滑动胶囊） | `core/widgets/view_swap.dart` + 2 处调用 | 0.5 天 |
| **P2** | iOS 详情转场 helper；创作台改纵向模态；全屏课表改就地展开；Android 保留系统 predictive back | `app_transitions.dart`、`journal_studio_page.dart`、`schedule_view.dart`、`app_shell.dart` | 1 天 |
| **P3** | Sheet 入场/退场曲线（速度接管待库支持）；Reduce Motion 覆盖；地图 platform view 真机验证 | `app_sheet.dart`、`explore_view.dart` | 1 天 |

**P0 就能拿到 80% 的收益**：Tab 是最高频的切换，去位移 + 180ms 是最直接的手感提升。

---

## 8. 验收标准

### 可自动化的

| 检查 | 方法 | 通过线 |
| --- | --- | --- |
| Tab 首帧响应 | widget test，tap 后 `pump()` 一帧 | 胶囊开始移动、新页 opacity > 0 |
| Tab 总时长 | `pump(180ms)` | 新页 opacity = 1，旧页 offstage |
| 无重影叠加 | 90ms 时采样 | 旧页 opacity ≤ 0.05，新页 ≥ 0.45（线性） |
| 快速连点 | 连点 5 个 Tab，逐帧采样 | 同时 opacity=1 的页面 ≤ 1 |
| 减弱动效 | `MediaQuery(disableAnimations: true)` | 无位移，≤120ms |
| 页内切换 | 分段控件切换 | 旧内容 100ms 退场，新内容 160ms 完成 |
| 路由时长 | 打开/关闭创作台 | 340 / 260ms，无中间黑帧 |
| 全屏课表展开 | tap 全屏 / 系统返回 | 260 / 220ms；无新增路由；scroll offset 不变 |

### 必须真机看的

1. **240fps 录屏逐帧**：Tab 切换 0–200ms，确认没有任何横向位移；旧页消失前新页已可见（无空白帧）。
2. **地图 Tab**：切走/切回，确认 platform view 不黑帧、不硬切、不重启相机。
3. **返回手势**：拉到一半反向，确认不跳变。
4. **全屏课表**：展开/收起无白闪、底栏让位不重叠、返回键先收起；展开前后滚动位置一致。
5. **Android 返回**：预测性返回出现系统预览，拉到一半取消不跳变。
6. **第 50 次测试**：连续切换 50 次，主观判断是否仍"无感"；如果开始烦，继续减时长而不是加曲线。
7. **帧时间**：DevTools profile 模式，切换期间 p95 < 16.7ms，掉帧 < 1%。

---

## 9. 已确定的决策

| # | 决策 | 选择 | 理由 |
| --- | --- | --- | --- |
| 1 | 创作台呈现 | **纵向模态**，340 / 260ms | 独立任务层、隐藏底栏、一周几次；纵向是"任务"的语法，横向会被误读成列表下一页 |
| 2 | 全屏课表 | **就地展开**，260 / 220ms，不新建路由 | 同一份课表需要更多空间；保留滚动与控制器状态，避免共享模式闪切 |
| 3 | Android 转场 | **跟系统**：`PredictiveBackPageTransitionsBuilder`（普通 push 回退 FadeForwards 450ms） | 系统返回预览优先；为 300ms 自定义会丢掉预测性返回 |
| 4 | Tab 横滑 | **不做** | 与地图拖动、手记画布、翻页书冲突；Tab 无空间顺序 |
| 5 | 动画库 | **不引入** | 难点是状态机与打断，不是补间；内置能力已覆盖（§6.0） |
| 6 | 全屏课表返回 | 系统返回先收起展开，再退 Tab | 与就地展开一致，不产生路由栈 |

这六条已经写进 §3、§6、§7。若后续要改第 1、2 条，会连带调整 §3.2 C、§3.4、§6.4 和 §8 的验收项。

---

## 10. 方案边界

- 本文只定义"页面之间怎么切换"，不覆盖：卡片按压、列表滚动、加载骨架、成就庆祝、Onboarding 内部叙事。这些按同一频率框架单独定。
- 未改任何代码；P0 可独立落地，不依赖 P1–P3。
- 所有时长以 60fps 为基准；高刷设备上按毫秒执行，不按帧数换算。

---

## 11. 变更记录

| 版本 | 变更 |
| --- | --- |
| v1 | 提出四类关系与 180 / 160 / 320 / 340ms 预算；创作台与全屏课表都按"任务模态"处理；Android 建议自定义 300ms fade-through；动画库待定 |
| v2 | 创作台定为**纵向模态**（340 / 260ms）；全屏课表改为**就地展开**（260 / 220ms，不新建路由）；Android 改为**保留系统 PredictiveBack**（不再自定义 300ms）；Tab 横滑确认不做；动画库经第一性原理分析后确认**不引入**；新增 §6.0 与全屏课表 Timeline |
| v3 | 落地 P0–P2：Tab 无位移 90/180ms、底栏胶囊 180ms + 触觉、`ViewSwap`、创作台纵向模态、全屏课表复用 `fullscreen` 就地展开、Sheet 320/220ms；分段控件保留 joined 形态收紧到 120ms；iOS 详情 helper 暂缓（无调用点） |

---

## 12. 实施记录（v3）

| 项 | 状态 | 位置 |
| --- | --- | --- |
| P0 token / Tab 去位移 / 底栏胶囊 180ms + 触觉 | 已完成 | `core/theme/motion_tokens.dart`、`app/tab_branch_container.dart`、`core/widgets/bottom_nav.dart` |
| P1 `ViewSwap` + 首页引用 + 撤销条 | 已完成 | `core/widgets/view_swap.dart`、`home_view.dart`、`schedule_undo_bar.dart` |
| P1 分段控件 | 部分完成：保留 joined 形态，过渡收紧到 120ms | `core/widgets/app_segmented_control.dart` |
| P2 创作台纵向模态 340 / 260ms | 已完成 | `features/journal/ui/studio/journal_studio_page.dart` |
| P2 全屏课表就地展开 | 已完成：复用 `fullscreen`，底栏 200ms 让位，返回先收起 | `schedule_view.dart`、`schedule_header.dart`、`app/app_shell.dart` |
| P2 iOS 详情转场 helper | 未落地：当前没有详情路由，避免死代码 | — |
| P3 Sheet 入场 320 / 退场 220ms | 已完成曲线与时长 | `core/widgets/app_sheet.dart` |
| P3 Sheet 速度接管 / 地图 platform view | 未实施 / 未真机验证 | — |

验证：

- `flutter analyze`：0 error；仅 3 条既有 deprecated info（`app.dart` 两条、`home_i18n_test.dart` 一条）。
- 通过：`test/app`、`test/core/widgets`、`test/features/home`、`test/features/schedule`（drag / sheets / editor / fullscreen）、`test/features/journal/journal_studio_flow_test.dart`、`journal_page_lifecycle_test.dart`。
- 新增测试：`tab_branch_container_test.dart`（无位移 + 90/180ms）、`view_swap_test.dart`、`schedule_fullscreen_test.dart`（底栏、返回、周条）。
