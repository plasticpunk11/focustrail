# 日程页（时间网格）重做 · Flutter 执行计划

> 版本 v1 · 2026-12-09 · 状态：待确认（本文件只出计划，不改代码）
>
> 目标一句话：用参考项目 `untitled (1)` 的「日 / 三日 / 周时间网格 + 弹性待办 + 冲突分栏 + 拖拽调时」取代现有课表页，并把「开始专注」接到真实徒步链路；数据层按最优模型重建，不留兼容包袱。

---

## 0. 结论先行（TL;DR）

1. **复刻对象是参考项目的真实代码，不是它的 `.aistudio` 设计稿。** 设计稿描述的「左侧待排清单 + 三向拖拽」在实际代码里已被砍掉；真实结构是「时间网格 + 每日弹性待办 + 冲突分栏」。
2. **移动端优先。** 做 日 / 三日 / 周 三种视图，移除月视图；不做桌面 7 列宽屏、五日视图、桌面顶部弹性行。
3. **视觉走 FocusTrail 现有 tokens。** 结构、密度、交互照搬，但不用毛玻璃、渐变画布和独立字体；日程页必须和首页是一套语言。
4. **数据层不做兼容。** 项目还没用户，直接删除 `kind / groupId / done / weekday` 等历史字段，把重复规则重建成值对象；`PlanBlock` 更名为 `PlanItem`，语义从「时间块」变成「可重复的日程条目」。
5. **分类与专注标签合并为一套。** 给 `FocusTag` 增加颜色，日程的「分类」就是专注标签，不再维护第二套分类体系。
6. **专注复用真实链路。** 点「专注」→ 预填标签 / 时长 / occurrenceId → 探索页选路线 → 专注会话 → 结算回写实际时长与完成态。不实现参考项目里的 `FocusTimerSheet`。
7. **默认折叠空闲时段。** 与参考项目一致；「完整时间轴」作为显式开关，展开时保证 00:00–24:00 全部可见、首尾刻度不被裁切。此前「必须完整展示」的约束由本次决策取代。

---

## 1. 参考项目拆解（以代码为准）

### 1.1 真实功能面

| 参考文件 | 真实职责 | 关键参数 / 行为 |
|---|---|---|
| `src/App.tsx` | 页面状态编排：锚点日期、视图、筛选、搜索、折叠、浮层、专注入口 | 视图 `week / workweek / threeday / day`；可见日期随视图生成 |
| `src/hooks/useScheduleStore.ts` | 条目、分类、视图偏好、撤销、增删改 | 撤销是整表快照；重复条目改期可 `single / all` |
| `src/utils/scheduleEngine.ts` | 重复展开、冲突分栏、集群、空闲档期 | 区间图贪心分列；移动端重叠退化为整宽集群卡 |
| `src/utils/timelineLayout.ts` | 24h 分段线性布局与像素换算 | `HOUR_HEIGHT = 64`；折叠条 `40`；连续空闲 ≥ 2h 才折叠 |
| `src/hooks/usePointerDrag.ts` | 统一指针拖拽状态机 | 吸附 15 分钟；最短 15 分钟；触屏长按 260ms；移动 5px 才算拖拽 |
| `src/components/TimetableGrid.tsx` | 网格、表头、弹性区、卡片、当前线、幽灵槽、集群卡 | 单日手机隐藏表头；单日手机有「进行中/即将开始」焦点卡；重叠 >1 显示 `+N` |
| `src/components/TopBar.tsx` | 周期导航、视图切换、折叠、筛选、统计 | 桌面/手机/全屏三套密度 |
| `src/components/MobileWeekStrip.tsx` | 单日模式的 7 天条 | 有安排的日期显示圆点 |
| `src/components/MobileBottomBar.tsx` | 手机底部：日/三日/周、专注、全屏、新建 | 与全局底栏冲突，本项目不照搬（见 D6） |
| `src/components/TaskEditorModal.tsx` | 新建/编辑弹窗 | 安排方式、日期/重复、时间标尺、时长预设、备注、作用域、快捷动作 |
| `src/components/editor/ScheduleDateRecurrencePicker.tsx` | 单次日期 + 重复周期两层 | 单次与重复互斥；每周 7 选；结束日期可选 |
| `src/components/editor/TimeBlockPicker.tsx` | 开始时间步进、时钟矩阵、当日占用标尺、推荐空档、时长 | 时长预设 30/45/60/90/120；上限 480；结束时间即时回显 |
| `src/components/MobileFlexDrawer.tsx` | 当日弹性待办抽屉 | 完成、智能排空档、自选时段、顺延明天、新增 |
| `src/components/SlotOverlapSheet.tsx` | 重叠时段详情 | 逐项完成/编辑；同时段再添一项 |
| `src/components/RecurrenceScopeModal.tsx` | 重复条目操作范围 | 仅这一次 / 全部系列 |
| `src/components/CategoryManagerModal.tsx` | 分类管理 | 改名、6 色、增删；删除后条目回退到其他分类 |
| `src/components/FilterMenuPopover.tsx` | 搜索、分类筛选、周期统计、数据操作 | 搜索标题与备注 |
| `src/utils/smartParse.ts` | 标题里的自然语言时间识别 | 「明天 14:30 周会 45 分钟」 |
| `src/components/FocusTimerSheet.tsx` | 独立倒计时 | **不移植**，改为真实专注链路 |

### 1.2 与旧设计稿的差异（避免被文档误导）

- `.aistudio` 设计稿里的「左侧待排清单（Backlog）」在当前代码中**不存在**；无日期条目在 store 初始化时会被迁移成「今天 + 无时间」。
- 弹性待办不是独立侧栏，而是**每日顶部弹性区**（桌面）或**单日焦点卡下方的弹性托盘 / 各列表头的弹性入口**（手机）。
- 手机端没有顶部弹性行，因此**手机端不支持把时间块拖回弹性区**；转换通过编辑器的「安排方式」完成。
- 手机端新建不是拖拽框选，而是**点空白格出现 1 小时幽灵槽，再点幽灵槽进编辑器**。

> 结论：本期复刻的核心是四个词——**时间网格、弹性待办、冲突布局、重复/编辑**。其余（桌面宽屏、毛玻璃、独立计时器）都是可裁掉的壳。

---

## 2. 决策清单

| # | 决策 | 结论 | 理由 |
|---|---|---|---|
| D1 | 视觉口径 | 沿用 `DesignTokens`，不用毛玻璃/渐变/独立字体 | 页面必须与首页统一；用户已确认 |
| D2 | 平台与视图 | 移动端优先；日 / 三日 / 周；移除月视图 | 用户已确认；避免为不存在的桌面场景付成本 |
| D3 | 数据兼容 | 不做兼容，按最优模型重建 | 项目无用户；历史字段本身是冗余 |
| D4 | 专注接入 | 复用真实出发链路 | 不制造第二套计时心智；结算逻辑已具备 |
| D5 | 时间轴范围 | 默认折叠连续 ≥2h 的空白；可切到完整 00:00–24:00 | 与参考一致；折叠只压缩空白，不做裁剪 |
| D6 | 底部操作栏 | 不新增第二条底栏；视图切换进页头，新建沿用 FAB，全屏进页头 | App 已有全局 BottomNav，再加一条会拥挤且重复 |
| D7 | 分类体系 | `FocusTag` 即分类，新增 `colorKey` | 避免「标签 / 分类」两套概念与两份管理 UI |
| D8 | 独立计时器 | 不做 `FocusTimerSheet` | 与徒步专注功能重复 |
| D9 | 手机拖入弹性区 | 不做；用编辑器切换 + 「排入空档」 | 手机没有弹性行落点；长按拖拽跨区会与滚动冲突 |
| D10 | 跨午夜块 | v1 不支持；结束时间最晚 24:00 | 参考项目网格本身也不表达次日段，避免半吊子 |
| D11 | 条目命名 | `PlanBlock` → `PlanItem`；表 `plan_blocks` → `plan_items` | 去掉 `kind` 后「block」对无时间条目不再准确 |
| D12 | 重复作用域 | 三档：仅本次 / 本次及以后 / 全部系列 | 习惯类应用不应让「全部系列」改动历史；模型有起止日期，拆分成本可控 |
| D13 | 跳过能力 | 保留「跳过本次」，放在编辑器「更多」 | 现有能力不丢；参考项目没有但它是真实需求 |
| D14 | 标签删除 | 所有标签可改名/改色/删除；删除为软删除，历史会话仍可解析，条目回退到剩余第一个标签 | 不锁死用户，也不破坏历史统计 |
| D15 | 导航文案 | 底部 Tab「课表」改为「日程」 | 功能已从课程表演进为通用时间块日程 |

---

## 3. 专业视角：这类功能最容易忽视的 10 件事

1. **手势冲突，而不是拖拽算法。** 纵向滚动、横向滚动、长按拖动、底边缩放会抢同一个手势竞技场。必须把「长按 260ms 进入拖动」和「底边 handle 的垂直拖动」分开，并写纯函数的落点换算，手势层只做接线。
2. **重复条目的「编辑作用域」会制造脏例外。** 用户把系列时间从 09:00 改到 10:00 后，旧的分身覆盖（改期、改时长）必须清理，否则会出现「主系列改了、某天还停在旧时间」的鬼影。
3. **完成态是三种来源，不是布尔值。** 手动勾选、手动取消、实际专注达标会打架。必须显式定义优先级，否则「取消勾选后仍显示完成」必然出现。
4. **删除标签是数据迁移，不是 UI 操作。** 条目、单次例外、当前筛选集合、上次出发标签都要一起回退。
5. **窄屏冲突分栏会退化成不可读的细条。** 手机三日/周必须用「整宽集群卡 + `+N` 角标 + 详情浮层」，而不是继续等分列宽。
6. **24 小时 × 7 天不要用 168 个 Widget 铺。** 网格线用 `CustomPainter`，卡片用 `Stack + Positioned`，当前线单独订阅 30 秒 tick，避免整页刷新。
7. **双轴滚动的表头与时间轴必须同步。** 周视图是「固定时间轴 + 横向滚动日期列 + 固定表头」，需要两个滚动控制器联动，否则表头与内容错位。
8. **时区、夏令时、跨天。** 全部用「本地日期 + 当日分钟数」，不要用 UTC 时间戳算日程位置；跨午夜明确不支持。
9. **通知重排要跟着系列变更走。** 改重复规则、删标签、单次删除后，旧通知必须取消并重排，否则会收到已经改过的提醒。
10. **颜色不是唯一信息载体。** 分类色只做辅助；完成态同时用对勾、删除线、文字，保证色弱与深色模式可读。

---

## 4. 信息架构与视觉

### 4.1 页面结构（移动端）

```
SafeArea
└─ Column
   ├─ 页头（44）：周期标题 / 上一天(周) / 下一天(周) / 回今天 / 视图段控 / 折叠 / 筛选
   ├─ 周条（仅单日视图，52）
   └─ Expanded：时间网格
      ├─ 单日：焦点卡（进度环 + 进行中/即将开始 + 专注）
      │       弹性托盘（前 3 条 + 查看全部 + 添弹性）
      │       时间轴（00:00–24:00，可纵向滚动）
      ├─ 三日：固定表头（时段 + 3 列）
      │       时间轴（时间轴固定，3 列等分）
      └─ 周：  固定表头（时段 + 7 列，横向滚动同步）
              时间轴（时间轴固定，7 列最小 152，横向滚动）
   + FAB（新建）
   + 撤销条（悬浮在 BottomNav 之上）
```

说明：
- 页面本身不滚动，只有网格滚动；这与参考项目的 App Shell 行为一致。
- 底部安全区按现有 `BottomNav.reservedHeight(context)` 预留，不新增页内底栏。
- 单日视图不显示列头（参考行为），由焦点卡承担日期与进度信息。

### 4.2 Token 映射

| 参考视觉 | FocusTrail 落点 |
|---|---|
| 渐变画布 `#F4F5F7` | `tokens.bgCanvas`（#F6F6F4） |
| 毛玻璃面板 | `tokens.bgSurface` / `tokens.bgElevated`，不使用 blur |
| 极细分割线 | `tokens.hairline` |
| 主按钮纯黑 | `tokens.ctaBg` / `tokens.ctaInk` |
| 正文黑 / 次级灰 | `tokens.inkPrimary` / `inkSecondary` / `inkMuted` |
| Plus Jakarta Sans | `AppTextStyles.sans`（现有字体体系） |
| JetBrains Mono | `AppTextStyles.mono`（时间、统计用等宽数字） |

### 4.3 分类色板（新增，低饱和）

`TagColorKey` 共 6 个，每个给出「点色 / 浅底 / 描边」；浅底与描边由点色加透明度派生，避免维护三套常量。

| key | 浅色点 | 深色点 | 语义 |
|---|---|---|---|
| `obsidian` | `inkPrimary` | `inkPrimary` | 默认 / 深度工作 |
| `cobalt` | `#4F6D8C` | `#9CB6D2` | 学习 / 课程 |
| `moss` | `#5C7355` | `#A6BFA0` | 习惯 / 运动 |
| `amber` | `warning` (#806037) | `warning` (#D6B783) | 沟通 / 会议 |
| `rose` | `danger` (#9B463D) | `danger` (#E0A198) | 生活事务 |
| `violet` | `#6E6579` | `#BDB2C9` | 其他 |

规则：
- 卡片默认 `surface = 白/深底 + 点色 6–8% 叠加`，描边 `点色 18%`；不画 4px 左边框。
- 选中态用 `ctaBg` 实底；分类点反白。
- 深色模式按上表切换点色，浅底用白色低透明度叠加。

### 4.4 密度与字体

| 项 | 值 |
|---|---|
| 每小时高度 | 64 |
| 15 分钟 | 16 |
| 折叠空闲条 | 40 |
| 时间轴宽 | 单日 44 / 三日 40 / 周 40（全屏紧凑 36） |
| 周最小列宽 | 152（不足则横向滚动） |
| 卡片最小高 | 24；内容多时按高度截断 |
| 时间数字 | mono，`tabular-nums` |
| 圆角 | 卡片 10–12；面板 14–16；与现有页面一致 |
| 动效 | 150–180ms，仅 opacity / transform；拖拽无动画 |

### 4.5 24 小时完整展示

- 时间轴始终表达完整的一天：折叠模式用「空闲条」压缩空白，完整模式逐小时展示 00:00–24:00。
- **默认开启折叠**：连续 ≥2 小时的空白段折成 40px 条，条上显示 `HH:00–HH:00 空闲`，点击展开该段。
- 完整模式下首刻度标签顶部对齐、末刻度标签底部对齐，轴容器上下各留 8px，且 `clipBehavior: Clip.none`，避免首尾被裁。
- 折叠只是压缩，不是裁剪：任何有安排的时段永远展开；折叠条可点开；切到完整模式后可看到全天。

---

## 5. 交互规格（逐条可验收）

### 5.1 视图与导航

- 段控：`日 / 三日 / 周`；默认 `日`。
- 单日：上/下切 1 天；三日：切 3 天；周：切 7 天。
- 「回今天」只在当前可视范围不含今天时出现。
- 单日模式顶部显示 7 天条；点日期切换；左右滑动周条切上下周（横向位移 >44 且明显大于纵向）。
- 全屏：页头图标进入沉浸式周网格；退出恢复原视图。全屏强制 `周` 视图（参考行为）。
- 周期标题：单日 `M月D日 周X`；三日/周按范围合并显示，跨月/跨年分别带月份年份。

### 5.2 时间网格

- 每天一列；列内按 `TimelineLayout` 定位。
- 当前时间线：仅今天显示；展开小时段内显示 1.5px 线 + 圆点；单日模式在线尾显示 `HH:mm` 胶囊。
- 自动滚动：折叠模式从顶部开始；完整模式滚到「最早安排 - 48px」，无安排滚到 07:30。
- 表头：日期 + 今天高亮 + 完成比 `done/total` + 2px 进度条；三日/周在表头右侧显示「弹性 N」按钮。
- 今天列背景轻微加深，非今天更透。

### 5.3 卡片与状态

- 卡片内容：标题（1 行截断）、时间范围（单日）、时长、分类点、重复图标。
- 完成态：对勾 + 删除线 + 降低不透明度；「部分完成」显示实际分钟数角标（如 `32/45m`）。
- 进行中：卡片描边加深 + 左侧 2px 实线；不改变布局。
- 冲突列：单日模式并排等宽；列数 > 3 时不再继续变窄，改为集群卡（见 5.7）。
- 点卡片：打开编辑器；长按：进入拖动。

### 5.4 手势

| 手势 | 行为 | 细节 |
|---|---|---|
| 单击卡片 | 打开编辑 | 拖拽结束后 320ms 内忽略点击，避免误开 |
| 长按卡片 260ms | 进入移动 | 触觉反馈；松手才提交 |
| 长按后拖动 | 移动日期与时间 | 吸附 15 分钟；手指抓取偏移保留；跨列换日期 |
| 拖底边手柄 | 改时长 | 吸附 15 分钟；最短 15；最晚 24:00 |
| 单击空白格（手机） | 显示 1h 幽灵槽 | 30 分钟吸附；再点幽灵槽打开新建 |
| 拖动中 | 目标列显示虚线预览 | 显示标题 + 起止时间；不显示浮空跟手卡（减少遮挡） |
| 拖动到边缘 | 暂不做自动滚动 | v1 明确不做，避免与滚动冲突 |

提交规则：
- 非重复条目：直接写入。
- 重复条目：先弹「仅这一次 / 全部系列」；取消则不改。
- 移动后时间未变：不写入、不提示。

### 5.5 新建

- 入口：FAB、页头 +、空白幽灵槽、弹性托盘「添弹性」、抽屉底部按钮。
- 默认值：日期=当前可视锚点；固定时段 09:00 / 60 分钟；弹性任务无时间 / 45 分钟。
- 标题为空时保存：回退到所选标签名；标签也为空则「专注安排」。
- 保存后回到原视图并保持滚动位置。

### 5.6 弹性待办

- 单日：焦点卡下方托盘，展示前 3 条；超过 3 条显示「查看全部 N 项」。
- 每条：勾选、标题、分类、时长、「排入空档」（未完成时）。
- 三日/周：表头「弹性 N」打开当日抽屉。
- 抽屉：完成、智能排入空档、自选时段（打开编辑器并预填 09:00）、顺延明天、新增弹性任务。
- 「智能排空档」：在 08:00–22:30 找第一个能容纳时长的空档；今天从「当前时间向上取整到 15 分钟」与 08:00 的较大者开始；找不到则打开编辑器让用户手选。
- 弹性任务完成：只标记完成，不折算专注分钟。

### 5.7 冲突布局

- 单日：区间图分列，重叠块并排；同一连通簇共享列数。
- 三日/周：重叠块合并为「集群卡」占据整列宽，显示主条目 + `+N`；主条目优先选未完成项。
- 点集群卡：打开重叠详情浮层，逐项完成/编辑，并可「同时段再添一项」。
- 编辑器中实时提示重叠对象与「将并排展示」，不阻止保存。

### 5.8 编辑器

结构自上而下：

1. 标题行：标题输入 + 分类点 + 清空；编辑态右上角「专注 / 明天 / 复制」快捷动作。
2. 标签选择：横向可换行 chips；选中 `ctaBg` 实底。
3. 安排方式：`固定时段 / 弹性任务` 两段控。
4. 日期与重复：
   - 单次日期层：今天 / 明天 / 后天 / 日历；选中单次时重复层变暗。
   - 重复周期层：每天 / 工作日 / 每周 / 每月；每周展开 7 选；「切回单次」。
   - 生效范围：`开始日期起 · 长期有效` 或自定义结束日期。
5. 时间与时长（仅固定时段）：
   - 开始时间：`-15 / HH:mm / +15`；点时间展开时钟矩阵（5 个快捷时刻、24 小时、4 个整刻钟、±5 分钟）。
   - 当日占用标尺：展示已排块，黑块可拖动、右缘可拉伸；点击空白直接放置。
   - 推荐空档：最多 4 个，一键选择。
   - 结束时间实时回显；超过 24:00 显示「次日 HH:mm」但保存时截断到 24:00（D10）。
6. 时长：步进器 + 5 个预设（30/45/60/90/120），范围 15–480。
7. 重叠提示 + 同时段再添一项。
8. 备注（可选）。
9. 提醒（收起在「更多」）：开始时 / 提前 5/10/15 分钟 / 关闭。
10. 作用域（仅编辑重复条目）：仅本次 / 本次及以后 / 全部系列；默认仅本次。
11. 底部：删除（仅编辑态） / 取消 / 保存；编辑态另有「跳过本次」。

**对参考项目的一个修正**：参考项目在「仅本次」作用域下只保存日期/时间/标题，用户改分类或备注会被静默丢弃。本实现中，选择「仅本次」时分类与备注置灰，并提示「分类与备注属于整个系列」；或选择「全部系列」才能改。

### 5.9 重复与作用域

| 操作 | 仅本次 | 本次及以后 | 全部系列 |
|---|---|---|---|
| 拖动改期 | 写 `scheduledDate` 覆盖 | 拆分系列，新系列从该实例原日期起改期 | `weekly` 时把旧星期映射为新星期；其他频率改锚点日期 |
| 拉伸时长 | 写 `durationMinutes` 覆盖 | 拆分系列，新系列使用新时长 | 改系列时长 |
| 删除 | 写 `deletedAt` | 拆分后删除新系列 | 删除整个系列 |
| 完成勾选 | 永远只影响本次 | 同左 | 同左 |
| 编辑器保存 | 日期/时间/标题写入覆盖 | 拆分系列并应用新值 | 改系列；必要时清理失效覆盖 |

「本次及以后」的拆分规则见 6.8。

重复规则编辑后的清理规则：
- 系列时间或重复规则变化时，删除「日期/时间/时长/标题」类覆盖，保留 `completed / skipped / deleted`。
- 新的重复规则不再命中的日期，其覆盖直接删除。
- 系列结束日期早于某覆盖日期时，该覆盖删除。

### 5.10 专注接入

- 卡片或焦点卡的「专注」→ 写入 `PendingScheduleDeparture(blockId, occurrenceId, durationMinutes, tagId)` → 标记当天已出发 → 跳探索页。
- 探索页选路线后，出发配置自动预填标签、时长、倒计时模式。
- 结算时 `focus_sessions.plan_occurrence_id` 关联实例；展开器按 occurrenceId 聚合 `effectiveSeconds`。
- 完成判定：
  - 有手动完成覆盖 → 以覆盖为准；
  - 否则实际专注 ≥ 计划时长 → 完成；
  - 实际 > 0 但不足 → 部分完成，卡片显示实际/计划；
  - 都没有 → 待执行。
- 已出发的条目当天不再收到到点提醒（沿用现有 `markPlanBlockStarted`）。

### 5.11 完成态优先级（修复现有矛盾）

```
skipped        → 跳过（最高）
completionOverride == true  → 完成
completionOverride == false → 未完成（即使实际专注已达标也不翻转为完成）
actualSeconds >= 计划秒数   → 完成
actualSeconds > 0           → 部分完成
否则                        → 待执行
```

- 勾选/取消勾选写入 `completionOverride`，不再只写 `manualCompletedAt`。
- 编辑器提供「恢复自动判定」（清空覆盖），供用户纠错。

### 5.12 筛选、搜索、标签管理

- 筛选浮层：搜索标题与备注；标签多选（交集内 OR）；周期统计（完成数/总数 + 已排时长 + 进度条）。
- 搜索或筛选生效时：
  - 网格与弹性托盘同时过滤；
  - 新建条目不会自动清除筛选，但保存后若不属于筛选集合会提示「已保存，当前筛选下不可见」。
- 标签管理：所有标签可改名、改色、删除。删除为软删除：从选择器与筛选器消失，历史专注会话仍能解析名称与颜色；日程条目与单次例外回退到剩余第一个标签。若标签从未被任何会话/条目/覆盖引用，直接硬删除。
- 标签顺序按 `sortOrder`（内置 0–4，新建递增）。

### 5.13 撤销

- 撤销条 5 秒，悬浮在 BottomNav 上方，文案描述具体动作。
- 撤销以「命令 + 反向操作」实现，不做整表快照：
  - 新建 → 删除新条目；
  - 移动/改时长 → 写回旧值；
  - 删除 → 恢复系列与覆盖；
  - 完成/跳过 → 清空对应覆盖；
  - 系列编辑 → 恢复旧系列与旧覆盖集合。
- 重复操作只保留最近一次撤销。

### 5.14 空态与异常

- 当天无安排：网格正常显示 + 时间轴中部提示「点空白处开始安排」。
- 全部完成：焦点卡显示「当日日程已全部完成」。
- 数据加载失败：保持上次缓存，顶部轻提示，不阻塞页面。
- 无标签：自动创建「专注」默认标签，避免分类为空。

---

## 6. 数据模型（重建，不兼容）

### 6.1 `PlanItem`（替代 `PlanBlock`）

```dart
class PlanItem {
  final String id;
  final String? title;          // 空时回退标签名
  final String? notes;
  final String? tagId;
  final String startDate;       // yyyy-MM-dd，重复规则的锚点
  final int? startMinute;       // null = 弹性待办
  final int durationMinutes;    // 15..480
  final RecurrenceRule recurrence;
  final int? reminderMinutesBefore; // null=按类型回退；-1=关闭
  final bool enabled;
  final String createdAt;       // ISO

  bool get isFlexible => startMinute == null;
  int? get endMinute => startMinute == null ? null : startMinute! + durationMinutes;
}
```

删除字段及理由：

| 字段 | 处理 | 理由 |
|---|---|---|
| `kind` | 删除 | 由 `startMinute == null` 推导，冗余 |
| `weekday` | 删除 | 由 `startDate.weekday` 与 `recurrence.weekdays` 表达 |
| `groupId` | 删除 | 多天重复由一条规则的 `weekdays` 表达 |
| `done` | 删除 | 旧版自由条目完成位，已被单次覆盖取代 |
| `enabled` | 保留 | 仍用于临时停用系列（暂不在 UI 暴露） |

### 6.2 `RecurrenceRule`（新值对象）

```dart
enum RecurrenceFrequency { none, daily, weekdays, weekly, monthly }

class RecurrenceRule {
  final RecurrenceFrequency frequency;
  final List<int> weekdays; // ISO 1=周一..7=周日，仅 weekly 使用，升序去重
  final String? endDate;    // yyyy-MM-dd，含当天

  bool occursOn(DateTime date, DateTime startDate);
  String describe();        // 不重复 / 每天 / 工作日 / 每周一·三·五 / 每月 12 日
}
```

语义：
- `none`：仅 `startDate` 当天。
- `daily`：从 `startDate` 起每天，直到 `endDate`。
- `weekdays`：周一至周五。
- `weekly`：`weekdays` 包含当天；为空时回退 `startDate.weekday`。
- `monthly`：与 `startDate` 同「日」；当月没有该日则当月不出现（与参考一致，显式记录）。

### 6.3 `PlanOccurrence` 与单次覆盖

`PlanOccurrence` 保留现有结构（block/item + originalDate + date + override + actualSeconds），新增/调整：

- `status` 按 5.11 优先级计算。
- `actualMinutes` 用于卡片展示。
- `titleFor(tagName)` 保留。

`PlanOccurrenceOverride` 字段调整：

```dart
class PlanOccurrenceOverride {
  final String itemId;          // 原 blockId
  final String originalDate;
  final String? scheduledDate;
  final int? startMinute;       // -1 = 改成弹性
  final int? durationMinutes;
  final String? title;
  final String? tagId;          // 空字符串 = 显式清空
  final int? reminderMinutesBefore;
  final String? skippedAt;
  final bool? completionOverride; // 新增：null=自动，true/false=手动
  final String? completionChangedAt;
  final String? deletedAt;
  final String updatedAt;
}
```

### 6.4 `FocusTag`（增加颜色、排序与软删除）

```dart
class FocusTag {
  final String id;
  final String name;
  final FocusTagIcon iconKey;
  final TagColorKey colorKey; // 新增
  final int sortOrder;        // 新增
  final String? archivedAt;   // 新增：非空 = 已归档（软删除）
  final bool isCustom;

  bool get isArchived => archivedAt != null;
}
```

- `focusTagsProvider` 返回**全部**标签（含归档），用于历史会话/统计的名称与颜色解析。
- `selectableFocusTagsProvider` 只返回未归档标签，供编辑器、筛选器、出发配置使用。
- `TagColorKey` 放在 `domain/models/enums.dart`，与现有 wire enum 风格一致。

### 6.5 表结构变更

`plan_items`（原 `plan_blocks`）：

| 列 | 类型 | 说明 |
|---|---|---|
| `id` | text PK | |
| `title` | text? | |
| `notes` | text? | 新增 |
| `tag_id` | text? | |
| `start_date` | text | yyyy-MM-dd |
| `start_minute` | int? | null=弹性 |
| `duration_minutes` | int | |
| `repeat_frequency` | text | none/daily/weekdays/weekly/monthly |
| `repeat_weekdays` | text | 逗号分隔，如 `1,3,5` |
| `end_date` | text? | |
| `reminder_minutes_before` | int? | |
| `enabled` | bool | 默认 true |
| `created_at` | text | |

`plan_occurrence_overrides`：`block_id` → `item_id`；新增 `completion_override`（bool?）、`completion_changed_at`；删除 `manual_completed_at`。

`focus_tags`：新增 `color_key`（text，默认 `obsidian`）、`sort_order`（int，默认 0）、`archived_at`（text?，软删除标记）。

**Schema 策略（无用户，按重置处理）**：
- `schemaVersion + 1`。
- `onUpgrade`：`DROP TABLE plan_blocks`、`DROP TABLE plan_occurrence_overrides`、重建；`focus_tags` 加列并回填颜色。
- `onCreate`/demo seeder 写入新示例数据。
- 不做旧数据转换；开发机升级后课表为空，符合「无兼容」决策。

### 6.6 `FocusStore` 接口调整

```dart
Stream<List<PlanItem>> watchPlanItems();
Future<void> upsertPlanItem(PlanItem item);
Future<void> deletePlanItem(String id);

/// 原子保存系列 + 需要写入/删除的单次覆盖。
Future<void> savePlanItem(
  PlanItem item, {
  List<PlanOccurrenceOverride> upsertOverrides = const [],
  List<String> deleteOverrideIds = const [],
});

/// 「本次及以后」：同一事务内保存旧系列、新系列并迁移覆盖。
Future<void> splitPlanItem({
  required PlanItem updatedOld,
  required PlanItem newItem,
  List<PlanOccurrenceOverride> upsertOverrides = const [],
  List<String> deleteOverrideIds = const [],
});

Future<void> markPlanItemStarted(String itemId, {DateTime? now});
Future<void> clearPlanItemTag(String tagId);

Future<FocusTag> addFocusTag(String name, {TagColorKey? colorKey});
Future<void> updateFocusTag(FocusTag tag);

/// 被历史数据引用时写 archivedAt 软删除；完全未引用时硬删除。
Future<void> deleteFocusTag(String id);
```

- IO：`IoFocusStore` 委托 `PlanItemRepository` / `PlanOccurrenceOverrideRepository`，事务内完成 `savePlanItem`。
- Web：`WebFocusStore` 内存实现，同样保证一次通知只发一次。
- 删除 `deletePlanBlockGroup / replacePlanBlockGroup`（groupId 概念消失）。

### 6.7 数据一致性规则

1. 系列保存与覆盖清理必须在同一事务。
2. 删除标签：若被历史会话、日程条目或单次例外引用，写 `archivedAt` 软删除并从选择器/筛选器隐藏；条目与覆盖回退到剩余第一个标签；当前筛选集合移除该标签；若 `lastTagId` 命中则改为回退标签；完全未被引用则硬删除。
3. 保存后触发提醒重排（现有 coordinator 监听数据流）。
4. 删除条目：删除其全部覆盖；进行中的感知快照不受影响（专注快照独立）。

### 6.8 「本次及以后」的系列拆分

1. 分割日取该实例的 `originalDate`（不是被拖动后的 `scheduledDate`）。
2. 分割日 ≤ 系列开始日：退化为「全部系列」；分割日 > 结束日：无操作。
3. 旧系列：`endDate = 分割日前一天`；若原结束日更早则保持不变。
4. 新系列：复制旧系列并生成新 `id`；`startDate = 分割日`；应用新的时间/时长/标题/标签/备注；结束日沿用旧值。
5. 覆盖迁移：`originalDate >= 分割日` 的覆盖改挂到新 `itemId`；完成/跳过/删除语义保留。
6. 专注会话不迁移：历史会话仍指向旧 `itemId`，未来会话走新 `id`。
7. 全部写入在 `splitPlanItem` 的同一事务内；撤销需同时恢复新旧两条系列与覆盖集合。

---

## 7. 架构与文件

### 7.1 分层

```
domain（纯 Dart，禁 Flutter）
  models: plan_item / recurrence_rule / plan_occurrence / plan_occurrence_override / focus_tag
  services: plan_occurrence_expander / timeline_layout / occurrence_packing /
            schedule_stats / quick_schedule_parser / plan_reminder_planner

data
  tables: plan_items / plan_occurrence_overrides / focus_tags
  repositories: plan_item_repository / plan_occurrence_override_repository / focus_tag_repository
  store: io_focus_store / web_focus_store（唯一跨平台门面）
  providers_io / providers_web（只暴露 provider，不暴露 repository）

features/schedule
  controller: view / actions / editor / overlay / drag
  ui: schedule_view + widgets + editor 子组件
```

### 7.2 纯服务函数签名

```dart
// plan_occurrence_expander.dart
List<PlanOccurrence> expand({
  required List<PlanItem> items,
  required List<PlanOccurrenceOverride> overrides,
  required DateTime start,   // 含
  required DateTime end,     // 不含
  List<FocusSession> sessions = const [],
});

// timeline_layout.dart
class TimelineLayout {
  final List<TimelineSegment> segments;
  final double totalHeight;
  double minuteToPx(int minute);
  int pxToMinute(double px);
  Rect blockBounds(int startMinute, int durationMinutes);
}
TimelineLayout buildTimelineLayout({
  required List<PlanOccurrence> occurrences,
  required bool collapseEmpty,
  required Set<int> expandedHours,
});

// occurrence_packing.dart
List<PackedOccurrence> packTimedOccurrences(List<PlanOccurrence> dayOccurrences);
List<OverlapCluster> clusterTimedOccurrences(List<PlanOccurrence> dayOccurrences);
List<FreeSlot> findAvailableSlots({
  required List<PlanOccurrence> dayOccurrences,
  required int desiredDurationMinutes,
  int minStartMinute = 8 * 60,
  int maxEndMinute = 22 * 60 + 30,
  int limit = 6,
});
int snapMinute(int minute, {int step = 15});

// schedule_stats.dart
class SchedulePeriodStats { int total; int completed; int scheduledMinutes; double ratio; }
SchedulePeriodStats computePeriodStats(List<PlanOccurrence> occurrences);

// quick_schedule_parser.dart
QuickScheduleHint? parseQuickScheduleInput(String raw, DateTime baseDate);
```

### 7.3 控制器与 Provider

| Provider | 类型 | 职责 |
|---|---|---|
| `scheduleViewProvider` | Notifier | 锚点日期、视图、折叠、手动展开小时、筛选标签、搜索词、全屏 |
| `scheduleVisibleDateKeysProvider` | Provider | 由视图与锚点推导可见日期 |
| `scheduleVisibleOccurrencesProvider` | Provider | 展开 + 标签/搜索过滤 |
| `scheduleTimelineLayoutProvider` | Provider | 折叠布局与像素换算 |
| `schedulePeriodStatsProvider` | Provider | 周期统计 |
| `scheduleDayDataProvider(date)` | Provider.family | 单日 occurrences / 计划分钟 / 完成数（保留给首页） |
| `scheduleWeekOverviewProvider` | Provider | 7 天概览（保留给首页） |
| `todayScheduleOccurrencesProvider` | Provider | 首页今日（保留） |
| `selectableFocusTagsProvider` | Provider | 未归档标签，供编辑器/筛选器/出发配置 |
| `scheduleNowProvider` | StreamProvider | 30 秒 tick，只给当前线/焦点卡订阅 |
| `scheduleActionsProvider` | Provider | 增删改、移动、缩放、完成、跳过、顺延、复制、排空档、撤销 |
| `scheduleEditorDraftProvider` | Notifier | 新建/编辑草稿 + 作用域 |
| `scheduleOverlayProvider` | Notifier | 筛选 / 标签管理 / 弹性抽屉 / 重叠详情 / 重复作用域，用 sealed class 表达 |
| `scheduleDragProvider` | Notifier | 拖拽状态与落点（不放进页面 setState） |
| `scheduleUndoProvider` | Notifier | 撤销命令 |

原则：
- 浮层统一由 `scheduleOverlayProvider` 的 sealed 状态驱动，避免散落的 bool。
- 拖拽状态独立，卡片用 `select` 只订阅自身是否被拖拽，避免全网格重建。
- 所有写操作走 `scheduleActionsProvider`，UI 不直接碰 store。

### 7.4 文件树（目标态）

```
lib/features/schedule/
├─ controller/
│  ├─ schedule_view_controller.dart
│  ├─ schedule_actions.dart
│  ├─ schedule_editor_controller.dart
│  ├─ schedule_overlay_controller.dart
│  └─ schedule_drag_controller.dart
├─ ui/
│  ├─ schedule_view.dart
│  └─ widgets/
│     ├─ schedule_top_bar.dart
│     ├─ schedule_week_strip.dart
│     ├─ timetable_grid.dart
│     ├─ timeline_axis.dart
│     ├─ day_column.dart
│     ├─ timed_occurrence_card.dart
│     ├─ clustered_occurrence_card.dart
│     ├─ flexible_tray.dart
│     ├─ flexible_task_chip.dart
│     ├─ now_indicator.dart
│     ├─ drop_preview.dart
│     ├─ schedule_filter_sheet.dart
│     ├─ schedule_editor_sheet.dart
│     ├─ schedule_editor/
│     │  ├─ title_tag_field.dart
│     │  ├─ placement_switcher.dart
│     │  ├─ date_recurrence_picker.dart
│     │  ├─ time_block_picker.dart
│     │  └─ overlap_hint.dart
│     ├─ schedule_tag_manager_sheet.dart
│     ├─ schedule_overlap_sheet.dart
│     ├─ schedule_flex_drawer.dart
│     ├─ schedule_scope_sheet.dart
│     └─ schedule_undo_banner.dart
```

纯服务放在 `lib/domain/services/`，不放进 feature，保证可测与复用。

### 7.5 参考 → Flutter 对照表

| 参考 | Flutter | 备注 |
|---|---|---|
| `App.tsx` 状态编排 | `schedule_view_controller` + `schedule_overlay_controller` | 不照搬 10 个 useState |
| `useScheduleStore` | `schedule_actions` + `FocusStore` | 撤销改命令式 |
| `scheduleEngine` 展开 | `plan_occurrence_expander` | 复用现有并强化 |
| `scheduleEngine` 分栏/集群 | `occurrence_packing` | 纯函数 + 单测 |
| `timelineLayout` | `timeline_layout` | 纯函数 + 单测 |
| `usePointerDrag` | `schedule_drag_controller` | 只做移动与缩放 |
| `TimetableGrid` | `timetable_grid` + `day_column` + 卡片 | 拆小文件 |
| `TopBar` | `schedule_top_bar` | 合并视图段控 |
| `MobileWeekStrip` | `schedule_week_strip` | |
| `MobileBottomBar` | 不实现 | 并入页头 + FAB |
| `FilterMenuPopover` | `schedule_filter_sheet` | 去掉清空全部（设置页已有） |
| `TaskEditorModal` | `schedule_editor_sheet` | 保留流程，修正单次作用域 |
| `ScheduleDateRecurrencePicker` | `date_recurrence_picker` | |
| `TimeBlockPicker` | `time_block_picker` | |
| `CategoryManagerModal` | `schedule_tag_manager_sheet` | 复用 FocusTag |
| `RecurrenceScopeModal` | `schedule_scope_sheet` | |
| `SlotOverlapSheet` | `schedule_overlap_sheet` | |
| `MobileFlexDrawer` | `schedule_flex_drawer` | |
| `ToastBanner` | `schedule_undo_banner` | 沿用现有撤销条样式 |
| `FocusTimerSheet` | 不实现 | 走真实专注链路 |
| `smartParse` | `quick_schedule_parser` | 纯 Dart |
| `seedData` | `demo_seeder`（可选） | 仅重置 demo 时写入 |
| `index.css` | 现有 `DesignTokens` | 不新增视觉体系 |

---

## 8. 专注接入时序

```
用户点「专注」
  → ScheduleActions.startFocus(occurrence)
  → pendingScheduleDepartureProvider = PendingScheduleDeparture(
       blockId: item.id,
       planOccurrenceId: occurrence.occurrenceId,
       durationMinutes: occurrence.durationMinutes,
       tagId: occurrence.tagId,
       createdAt: now)
  → focusStore.markPlanItemStarted(item.id, now)   // 当天提醒抑制
  → go('/explore')

探索页选路线
  → DepartureConfigSheet 读取 pending，预填标签 / 时长 / 倒计时
  → 开始专注，config.planOccurrenceId 带入会话

结算
  → focus_sessions.plan_occurrence_id 落库
  → 日程展开器按 occurrenceId 聚合 effectiveSeconds
  → 卡片显示实际/计划；达标自动完成，不足显示部分完成
```

失败与边界：
- 用户中途放弃专注：会话标记 abandoned，不写有效秒数，日程保持待执行。
- 用户当天重复出发同一系列的不同实例：按 occurrenceId 聚合，互不污染。
- 非今天的条目也允许「专注」：预填照旧，但不写「今天已出发」抑制（按条目当天判断）。
- 通知点击：沿用现有 `notification_bootstrap`，把 `blockId` 改为 `itemId`，并带上 occurrenceId。

---

## 9. 分阶段执行

> 阶段按依赖排序，不按时间估算。每个阶段结束都必须 `dart analyze` 无告警、相关测试通过。

### P0 · 地基：模型、数据、纯引擎

任务：
- [ ] 新建 `RecurrenceRule`、重写 `PlanItem`（删除 kind/groupId/done/weekday，新增 notes）。
- [ ] 重写 `PlanOccurrence` 状态（三种完成来源）与 `PlanOccurrenceOverride`（completionOverride）。
- [ ] `FocusTag` 增加 `colorKey / sortOrder / archivedAt`；新增 `TagColorKey`；新增 `selectableFocusTagsProvider`。
- [ ] 重写 `PlanOccurrenceExpander`（daily/workdays/weekly 多选/monthly/起止日期/改期进出窗口）。
- [ ] `ApplyScope` 三档与「本次及以后」拆分事务（旧系列截断、新系列生成、覆盖迁移）。
- [ ] 新增 `timeline_layout`、`occurrence_packing`、`schedule_stats`、`quick_schedule_parser`。
- [ ] 改表：`plan_items`、`plan_occurrence_overrides`、`focus_tags`；bump schemaVersion；重建策略。
- [ ] 改仓库、`FocusStore` 接口、IO/Web 实现、providers、demo seeder。
- [ ] 全仓替换引用：home、reminder coordinator、notification bootstrap、departure、settings、archive、settlement。
- [ ] 删除旧课表 UI 与旧 controller；路由先挂新空壳页，保证可编译。

验收：
- 纯 Dart 单测覆盖重复规则（含 2 月无 31 日、跨月、结束日期、改期进出窗口）、分栏、集群、空闲档期、布局换算、自然语言解析。
- 现有首页、提醒、专注、结算、设置均可运行；无旧字段残留（`rg "PlanBlock|groupId|repeatRule|PlanBlockKind"` 为空）。
- `flutter pub run build_runner build --delete-conflicting-outputs` 成功。

### P1 · 只读网格

任务：
- [ ] `schedule_view_controller` 与派生 providers。
- [ ] 页面骨架：页头、周条、网格、时间轴、表头、当前线。
- [ ] 单日焦点卡 + 弹性托盘；三日/周表头弹性入口。
- [ ] 卡片（普通/集群/完成/部分完成/进行中）、重叠 `+N`。
- [ ] 空态、自动滚动定位、30 秒 tick。
- [ ] 移除月视图入口与 `ScheduleViewMode.month`。
- [ ] 底部 Tab 文案由「课表」改为「日程」，同步路由与测试断言。

验收：
- 日/三日/周可切换；今天高亮；00:00 与 24:00 标签完整可见。
- 有安排/无安排/全部完成三种状态正确。
- 7 天数据只渲染可见 42 天内的实例，滚动流畅（无整页重建）。
- 首屏在 300ms 内可交互（本地真机验证）。

### P2 · 拖拽、改期、改时长、撤销

任务：
- [ ] `schedule_drag_controller`：长按 260ms 进入移动；15 分钟吸附；跨列换日期；底边缩放。
- [ ] 目标列虚线预览；拖动结束 320ms 内忽略点击。
- [ ] 重复条目拖动/缩放触发作用域浮层。
- [ ] 撤销命令与撤销条。
- [ ] 触觉反馈、拖动时禁用页面滚动。

验收：
- 非重复条目拖动后数据正确；重复条目可选择仅本次 / 本次及以后 / 全部系列。
- 缩放最短 15 分钟、最晚 24:00。
- 拖拽与纵向/横向滚动不互相抢占；取消拖拽无副作用。
- 撤销可恢复移动、缩放、删除、完成、跳过。

### P3 · 编辑器与全部浮层

任务：
- [ ] 编辑器：标题/标签、安排方式、日期与重复、时间标尺、时长、备注、提醒、作用域、快捷动作。
- [ ] 自然语言识别条与一键应用；速填模板（可选）。
- [ ] 标签管理（改名、改色、软删除与回退）。
- [ ] 筛选/搜索浮层、重叠详情、弹性抽屉、重复作用域浮层。
- [ ] 新建入口：FAB、页头、幽灵槽、托盘、抽屉。
- [ ] 「排入空档」「同时段再添一项」「顺延明天」「复制」。

验收：
- 新建/编辑/删除/重复系列全链路可用。
- 仅本次作用域下分类与备注不可编辑且有提示；本次及以后的拆分结果正确。
- 键盘不遮挡输入；长表单可滚动；保存后回原位置。
- 标签删除后无孤儿条目、无失效筛选。

### P4 · 专注、提醒、首页联动

任务：
- [ ] 「专注」入口写入 pending 并跳探索；结算后卡片显示实际/计划。
- [ ] 完成态优先级与「恢复自动判定」。
- [ ] 提醒编辑器与 reminder planner 对接新重复规则。
- [ ] 首页今日安排、周概览继续可用；文案与状态对齐。
- [ ] 通知点击按 occurrenceId 定位。

验收：
- 出发 → 结算 → 日程完成态闭环可复现。
- 改系列/删条目/删标签后提醒被取消并重排。
- 首页与日程页对同一天的数据一致。

### P5 · 清理、性能、无障碍、文档

任务：
- [ ] 删除旧 `schedule_*` 文件、旧 README、旧测试。
- [ ] 性能：网格线 `CustomPainter`、`RepaintBoundary`、provider `select`、避免整列重建。
- [ ] 无障碍：卡片语义、勾选按钮 44 触控区、色弱可读、减少动效。
- [ ] 更新 `lib/features/schedule/README.md`；标注旧 `docs/schedule-plan-design.md` 为历史文档。
- [ ] 手工走查矩阵 + 全量测试。

验收：
- `dart analyze` 0 issue；`flutter test` 全绿。
- 真机：Android 小屏（360×640）、iPhone 刘海屏、横屏全屏各走一遍。
- 无未使用文件、无旧字段、无重复概念。

---

## 10. 测试计划

### 10.1 纯 Dart 单测（优先）

| 文件 | 覆盖 |
|---|---|
| `recurrence_rule_test.dart` | none/daily/weekdays/weekly 多选/monthly/起止日期/2 月无 31 日/描述文案 |
| `plan_occurrence_expander_test.dart` | 窗口内展开、改期移入/移出、删除、完成覆盖、实际秒数聚合 |
| `plan_item_split_test.dart` | 本次及以后：旧系列截断、新系列生成、覆盖迁移、分割日边界、专注会话不迁移 |
| `occurrence_packing_test.dart` | 两两重叠、链式重叠、三列、同起点不同时长、集群主项选择 |
| `timeline_layout_test.dart` | 完整 24h、折叠 ≥2h、手动展开、minute↔px 往返、边界 00:00/24:00 |
| `free_slot_test.dart` | 空档合并、吸附、今天从当前时间起算、无空档 |
| `quick_schedule_parser_test.dart` | 时间范围、单位、明天/后天、中文「9 点半」 |
| `schedule_stats_test.dart` | 完成率、已排时长、跳过不计 |
| `focus_tag_archive_test.dart` | 软删除后历史解析、可选列表过滤、条目回退、未引用硬删 |

### 10.2 Widget 测试

- 网格渲染：单日/三日/周、今天线、首尾刻度、空态。
- 卡片交互：点击打开编辑器、长按进入拖动、勾选完成。
- 编辑器：安排方式切换、重复周期、仅本次禁用分类、作用域三档、保存载荷。
- 浮层：筛选、标签管理、重叠详情、弹性抽屉、作用域。

### 10.3 手工走查矩阵

| 场景 | 期望 |
|---|---|
| 23:45 创建 60 分钟 | 结束显示次日 00:45；保存后截断到 24:00；无崩溃 |
| 23:30 拖到次日 | 跨列日期正确 |
| 重叠 2 / 3 / 4 项 | 单日并排；三日/周集群 +N |
| 每周一三五系列改到周二 | 仅本次=周二单次；本次及以后=从该周起改成新规律；全部=旧周一→周二、周三→周四、周五→周六 |
| 系列时间改动 | 旧日期/时长覆盖被清理，完成/跳过保留 |
| 删除标签 | 有历史引用→归档并从选择器消失，条目回退；从未引用→直接删除 |
| 搜索无结果 | 网格空但可新建；新建后提示筛选不可见 |
| 横屏全屏 | 周网格紧凑、时间轴与表头同步 |
| 深色模式 | 分类色可读、当前线可见、无低对比文字 |
| 勿扰/后台 | 提醒仍按计划触发（系统允许时） |

---

## 11. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| 手势与滚动冲突 | 拖拽误触、页面卡住 | 长按进入拖动；底边 handle 独立识别器；纯函数落点；真机矩阵 |
| 周视图双轴滚动错位 | 表头与列不对齐 | 固定时间轴 + 两个横向控制器同步；只在用户滚动时同步，避免回环 |
| 系列编辑留下脏覆盖 | 某天时间错乱 | `savePlanItem` 事务内清理；单测覆盖 |
| 完成态语义混乱 | 勾选无效/自动翻转 | 明确优先级 + 恢复自动判定 |
| 24h 网格性能 | 掉帧 | CustomPainter 画网格；卡片只订阅自身；当前线独立 tick |
| 删除标签产生孤儿 | 无颜色/无分类 | 软删除 + 数据层统一回退，历史仍可解析 |
| 提醒与系列不一致 | 幽灵提醒 | coordinator 监听 item/override/tag 变化并重排 |
| 参考代码的隐式 bug 被照搬 | 单次编辑丢分类/备注 | 本计划主动修正（5.8） |
| 月视图移除引起回归 | 旧入口/测试失败 | 全仓搜 `month` / `ScheduleViewMode.month` 一次清 |
| Web 预览态不持久 | 误判数据问题 | 沿用现有约定：Web 仅预览，不列入验收 |

---

## 12. 清理清单

删除：
- `lib/features/schedule/ui/widgets/schedule_day_view.dart`
- `lib/features/schedule/ui/widgets/schedule_month_view.dart`
- `lib/features/schedule/ui/widgets/schedule_timeline.dart`
- `lib/features/schedule/ui/widgets/schedule_components.dart`
- `lib/features/schedule/ui/widgets/schedule_editor_sheet.dart`（由新编辑器取代）
- `lib/features/schedule/ui/widgets/schedule_instance_sheets.dart`
- `lib/features/schedule/controller/schedule_controller.dart`（拆成 5 个控制器）
- `lib/domain/models/plan_block.dart`（被 `plan_item.dart` 取代）
- `lib/data/repositories/plan_block_repository.dart`（被 `plan_item_repository.dart` 取代）
- 相关旧测试文件中针对 `PlanBlockKind / groupId / done / month / manualCompletedAt` 的断言
- 底部导航中「课表」文案与相关断言（改为「日程」）

重写：
- `lib/features/schedule/README.md`
- `lib/features/schedule/ui/schedule_view.dart`
- `lib/domain/services/plan_occurrence_expander.dart`
- `lib/domain/services/plan_reminder_planner.dart`
- `lib/data/database/tables/plan_blocks.dart` → `plan_items.dart`
- `lib/data/store/io_focus_store.dart` / `web_focus_store.dart` 的课表段
- `lib/data/providers_io.dart` / `providers_web.dart` 的课表 provider

新增：
- 第 7.4 节文件树；第 7.2 节纯服务；`TagColorKey`；`schedule_tag_manager_sheet`。

检查命令：
```
cd focustrail_flutter
flutter pub run build_runner build --delete-conflicting-outputs
dart analyze
flutter test
```
全仓残留检查（应为空）：
```
rg "PlanBlock|PlanBlockKind|groupId|repeatRule|manualCompletedAt|ScheduleViewMode.month" lib test
```

---

## 13. 决策记录（2026-12-09 已确认）

| # | 议题 | 最终结论 |
|---|---|---|
| 1 | 折叠空闲 | **默认开启**；完整 00:00–24:00 作为显式开关。此前「时间轴必须完整展示」的硬约束由本次决策取代。 |
| 2 | 标签管理 | 所有标签可改名、改色、删除；删除为**软删除**（`archivedAt`），历史会话仍可解析；条目与单次例外回退到剩余第一个标签；完全未引用则硬删除。 |
| 3 | 重复作用域 | 三档：**仅本次 / 本次及以后 / 全部系列**；「本次及以后」通过拆分系列实现（6.8），避免改动历史。 |
| 4 | 导航文案 | 底部 Tab 由「课表」改为**「日程」**，路由与测试断言同步。 |

以上结论已同步到第 2、4.5、5.8、5.9、5.12、6.4、6.6、6.7、6.8、7.3、9、10 节。
