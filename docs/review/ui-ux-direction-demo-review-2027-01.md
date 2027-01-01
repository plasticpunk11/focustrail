# UI/UX 方向与设计系统样张评审（B3 v5 · 2027-01 · G1 已确认）

> 批次：P1 · B3 HTML 风格确认 demo（G1 已确认，`docs/design.md` 冻结 v1.0；P2 待启动）
> 日期：2027-01-01
> 样张：[design-demo/ui-ux-direction-demo.html](../../design-demo/ui-ux-direction-demo.html)
> 截图证据：`docs/review/assets/ui-ux-direction-demo-2027-01/`（37 张）
> 依据：[docs/design.md](../design.md) v1.0 冻结（v5 定稿）、[ui-ux-redesign-execution-plan.md](../ui-ux-redesign-execution-plan.md) v1.11 B3 / G1、[ui-ux-baseline-2027-01.md](ui-ux-baseline-2027-01.md)（B0）、现有 ARB 文案与 demo 路线数据
> 方法：`apple-design`（review checklist：两层材质 / 克制 / 目标尺寸 / 对比度 / 减弱动效与透明度）+ WCAG 2.1 对比度脚本（页面内实时计算 + `apple-design/scripts/contrast.mjs` 交叉校验）+ 无头 Chrome 自动化审计（49 项状态：触控尺寸、4 语言 × 100% / 200% 溢出、交互、转场、减弱动效、控制台错误）
> 范围：改 `design-demo/ui-ux-direction-demo.html`、`design-demo/assets/fonts/`（新增 Allo WOFF2 + OFL）、`docs/design.md`（v1.0 冻结）、`docs/ui-ux-redesign-execution-plan.md`、`docs/README.md`、`docs/assets-optimization.md`、本评审记录；**未改 `lib/`、golden、`web/`、`server/`**

---

## 0. 结论摘要

**B3 样张已按你的最新反馈迭代到 v5，自动化检查全部通过；G1 已于 2027-01-01 确认，`docs/design.md` 冻结 v1.0，P2 待启动（按你的要求先不执行）。**

本轮（v5）针对字体搭配 / 数字 / 图片白框反馈完成：

1. **数字改粗、变活泼**：产品 UI 数字 / 计时从 JetBrains Mono 改为 **Allo 700/800 + tabular figures**——计时 `25:00` Allo 800（64px，200% 上限 104px，字距 -1.6）、今日专注 `25` 24px/800、统计 `126.4 / 8 / 42` 24px/800、进度 `37.8%` 16px/700、日期 / 时间 / 步进 700；实测 `1111` 与 `8888` 同宽 158.86px，数值滚动不抖宽。JetBrains Mono 降为工作台技术标签 / 代码 / 导出元信息；季节眉标也改 Allo 700，产品 UI 内不再使用 mono。
2. **内容照片加暖白画框**：时令策展 / 旅记头图 5dp 画框，路线卡 / 探索 / 旅记 / 足迹缩略图 3dp 画框 + 1dp hairline + 柔和阴影；画框色 `photo.frame` light `#FFFFFF` / dark `#F5F5F3`；全幅专注背景与地图不加框，避免把沉浸场景切碎。拍立得式底边留白作为待确认选项。
3. **字体搭配梳理**：保留三角色——Playfair Display + Noto Serif（品牌 / 编辑展示）、Allo + Noto Sans（UI 与数字）、Noto Sans CJK（简 / 繁 / 日）；不再让 mono 进入产品主数字；英文眉标与数字都回到 Allo，角色更干净、更符合「山径手记 + 活泼可爱」。
4. **回归验证**：49 项状态审计 0 溢出 / 0 触控失败 / 0 控制台错误；对比度 14 组 13 PASS + legacy 弃用；37 张截图更新；Allo 加载与 Kubai 44 symbol 全部通过。

> v4 已完成并保留：Allo 默认 UI 拉丁 + 三栏对比、Kubai Line 真实路径 44 symbol、可交互 5 Tab / 页面推入返回 / 按钮回弹 / 分段滑块 / 开关 / 暂停卡 / 混音 Sheet / 山径线、精简 20+ 处解释文案、覆盖层 `inert` / Esc、减弱动效 120ms 淡入。

| 检查 | 结果 |
|---|---|
| 代表屏（首页可交互 / 专注会话 / 设置）× 430px 手机框 | 完成；首页含 5 Tab + 2 个页面覆盖层 |
| light / dark 两套 | 完成；暗色玻璃 / 卡片 / 开关 / 危险按钮独立 token |
| 4 语言（zh / en / ja / zh_Hant） | 完成；全部文案取自现有 ARB / demo 数据，无硬编码可见文案 |
| Allo 字体加载与对比 | 完成；`document.fonts.check('600 16px Allo') === true`；4 语言拉丁 / 数字均命中 Allo，CJK 走 Noto |
| Allo 数字 / 计时 | 完成；计时 / 统计 800、次级数字 700、tabular figures 实测等宽；JetBrains Mono 仅工作台技术标签 |
| 照片白框 | 完成；大图 5dp / 缩略图 3dp + hairline + 柔和阴影；全幅专注与地图不加框；light / dark 均验证 |
| Kubai 图标 | 完成；44 个内联 symbol 全部解析，`missingSymbols: []` |
| 交互动效 | 完成；Tab 胶囊偏差 ≤0.4px；页面转场中途 opacity 0.57 / transform 非 none，结束归位；暂停 / 混音 / Esc / 返回全部通过 |
| 毛玻璃与纯色回退 | 完成；三档 token + 纯色回退 + 最坏背景矩阵；同屏 ≤2 层（首页 1 / 专注 2 / 设置 0） |
| 对比度 | 14 组页面内实时计算：13 组 PASS + legacy `inkMuted` 明确弃用；`contrast.mjs` 交叉校验 6 组通过 |
| 触控尺寸 | 49 项状态审计中 0 项 <44×44dp（含 200%、覆盖层、混音、暂停） |
| 溢出审计 | 4 语言 × 100% / 200% × 5 Tab + 覆盖层 + 混音 / 暂停：0 溢出、0 文本截断、0 文档横向溢出 |
| 控制台错误 | 0 |
| G1 确认（2027-01-01） | 已确认风格、Allo（含数字 4A）、白框摄影（1A 深色暖白 / 2A 均匀框 / 3A 全部内容照片）、Kubai、毛玻璃、动效、精简文案与 E1–E8；`docs/design.md` 冻结 v1.0；P2 待用户发令启动 |

---

## 1. 交付物与打开方式

| 文件 | 说明 |
|---|---|
| [design-demo/ui-ux-direction-demo.html](../../design-demo/ui-ux-direction-demo.html) | 自包含 HTML 样张（单文件 CSS / JS；字体与图片引用仓库内相对路径） |
| `design-demo/assets/fonts/AlloVariableFriendly.woff2` | Allo 官方 1.2.5 Friendly 可变字体（ROND 固定 50，wght 100–900 + opsz，376 KB），仅样张使用，**未进入 Flutter 应用** |
| `design-demo/assets/fonts/OFL-Allo.txt` | Allo OFL 1.1 许可文件（Josh Puckett + Inter Project Authors） |
| `design-demo/assets/fonts/Figtree-{400,500,600,700}.ttf` + `OFL-Figtree.txt` | Figtree 对比候选（保留） |
| `docs/review/assets/ui-ux-direction-demo-2027-01/` | 37 张截图（见 §9.3） |

**打开**：在仓库根目录双击 `design-demo/ui-ux-direction-demo.html`（或 `npx serve` 后访问）。字体 / 图片使用相对路径 `../focustrail_flutter/assets/...`，需保持仓库目录结构。当前本地预览服务：`http://127.0.0.1:4173/design-demo/ui-ux-direction-demo.html`。

**顶部控制条**：
- **Theme**：浅色素纸 / 深色山夜（设置页主题预览卡也可切换）
- **Lang**：中文 / EN / 日本語 / 繁體（切换全部手机文案、路线名、地区、字阶样张与字体回退链）
- **Latin**：Allo（默认）/ Figtree / Jakarta（切换全部手机与样张的 UI 拉丁字体，CJK 始终走 Noto 子集）
- **Text**：100% / 200%（放大三个手机屏，验证重排）
- **减弱透明度**：玻璃全部切纯色回退（无模糊、布局不变）
- **减弱动效**：位移 / 缩放 / 回弹 / 循环降为 120ms 淡入 / 终态；胶囊直接跳位；顶部状态行同步提示

**可交互点（首页手机）**：
- 底栏 5 Tab：旅程 / 探索 / 日程 / 旅记 / 足迹（点击切换，胶囊滑动 + 图标 pop + 内容交叉淡入）
- 首页齿轮 → 推入设置覆盖层（横向 320ms）；返回按钮 / Esc 返回
- 「开始一段旅程」/ 当前旅程卡 / 探索路线行 → 推入专注覆盖层（纵向 320ms）；返回按钮 / Esc 返回
- 「查看日程」/「全部」→ 切换对应 Tab；「重置」回到首页
- 专注：暂停 / 继续、混音按钮打开环境音 Sheet（滑块可拖动，关闭 / 遮罩 / Esc）
- 设置（含覆盖层内克隆）：每日目标步进（60 ↔ 65 分，同时更新首页目标与山径线）、切出宽限期分段滑块、4 个开关、主题预览卡、当前语言值随切换更新
- 探索：筛选 chip、路线行；日程：周条、完成勾选（pop 动画）；旅记 / 足迹：滚动
- 动效面板：播放山径线、按压实验室（按住 / 松开状态提示）

---

## 2. 覆盖矩阵（B3 验收 + 本轮反馈）

| 验收项 / 反馈 | 实现 |
|---|---|
| 430px 手机框 | 3 个 430×932 手机框（首页可交互 / 专注会话 / 设置） |
| light / dark | 全部 token 双套；手机、工作台、对比矩阵同步 |
| 4 语言切换 | zh / en / ja / zh_Hant；CJK 回退 SC / TC / JP；语言行显示当前语言名 |
| 3 个代表屏 | 首页（5 Tab 可交互）、专注会话、设置 |
| Allo 字体（用户反馈） | 默认 UI 拉丁；顶部 Latin 三选；Allo / Figtree / Jakarta 同屏样张；OFL 入样张 |
| Allo Numeric（v5 用户反馈） | 数字 / 计时全部 Allo 700/800 + tabular；计时 800 / 64px、今日与统计 24px/800、次级数字 700；JetBrains Mono 仅工作台技术元信息 |
| 照片白框（v5 用户反馈） | 内容摄影统一暖白画框：时令 / 旅记头图 5dp，路线卡 / 列表缩略图 3dp + hairline + 柔和阴影；全幅专注与地图不加框；拍立得留白待确认 |
| Kubai 图标（用户反馈） | 全部图标为 Kubai `svg-line` 真实路径；新增图标面板 + 尺寸行；0 自绘 |
| 交互动效（用户反馈） | Tab 胶囊 / 内容、页面推入 / 返回、按钮按压回弹、分段滑块、开关 spring、数值滚动、暂停卡、混音 Sheet、山径线跟随 |
| 排版精简（用户反馈） | 删除 / 缩短 20+ 处解释性文案；首页 / 专注 / 设置信息层级更清晰；新增 4 个 Tab 视图 |
| 其它专业提升（用户反馈） | 触觉映射、覆盖层 `inert` + `role=dialog` + Esc、焦点环、颜色非唯一载体、减弱动效 120ms 淡入、图标尺寸 / 语义、对比度矩阵、E8 登记、视觉收口 |
| token 与字体样张面板 | 语义色 swatches、对比度矩阵、三栏字体对比、Noto Sans CJK、Playfair + Noto Serif、Allo Numeric 数字 / 计时、7 级字阶 + badge |
| 毛玻璃示例 | 底栏 / 专注顶栏 + 控制坞（2 层）、玻璃实验室三档对照 + 纯色回退 + 最坏背景对比度 |
| 大字号 200% | 手机屏内文本 ×2；底栏标签上限 1.3×（E6）；计时数字上限 104px（E8，G1 已确认）；49 项审计 0 溢出 |
| 减弱动效 / 透明度 | 顶部开关 + 动效实验 + 玻璃回退状态提示；减弱动效 computed `transform: none` / 0.12s |
| 不编造内容 | 文案取自现有 ARB（首页 / 专注 / 设置 / 导航 / 探索 / 日程 / 音乐名）与 `assets/data` demo 路线名 / 地区；无真实用户数据 |

---

## 3. 屏幕设计与文案精简

### 3.1 首页（Home）
- **保留**：`FocusTrail.` Playfair 字标、今日专注卡（山径线 + 连续天数 + 查看日程）、当前旅程卡、主 CTA「开始一段旅程」、时令策展（立冬）、编辑精选。
- **精简**：删除主按钮下方副标题（「挑选一条世界路线，马上出发」）；删除季节卡描述句；删除分区 kicker（`时令策展 · 立冬` 的重复部分与 `ROUTES`）；「编辑精选 · 世界路线」缩短为「编辑精选」；「左右滑动 ›」改为「全部 ›」；今日卡底部空占位改为 `41.7%` 进度；箭头统一用 Kubai `chevron-right`。
- **提升**：今日专注目标步进会同步更新首页目标与山径线（320ms 跟随）；连续天数配 Kubai `flame`（`status.warning`）；主 CTA 图标按压轻推 2px。
- **玻璃层数**：1（底栏 `glass.regular`）。

### 3.2 探索 / 日程 / 旅记 / 足迹（新增可交互 Tab 视图）
- **探索**：搜索胶囊（`search` 图标 + 本地化 placeholder）、地区筛选 chips、等高线地图卡（山径线 + Kubai `map-pin` / `mountain`）、附近路线列表（路线行点击进入专注）。
- **日程**：周条（44dp+ 日 pill，选中墨底）、2 条日程（时间 / 时长 / 标签 / 路线）、44dp 勾选按钮（pop 动画）、新建日程按钮。
- **旅记**：大幅路线照片卡（底部 86% 暗遮罩，标题 + 日期 + 路线）、次条列表卡、新建按钮；无长段说明。
- **足迹**：3 个统计卡（`auto-fit` 随 200% 自动换列）、坚持日历（14×2 热力格）、最近路线 2 行（进度百分比）。
- **玻璃层数**：均 1（底栏）。

### 3.3 专注会话（Focus session）
- **精简**：删除底部 Sheet 的重复标签行、重复统计、混音行与 grabber；将统计并入计时卡一行；删除暂停卡提示句；顶栏 / 控制坞保持 2 层玻璃。
- **结构**：顶栏 `glass.regular`（返回 + 路线名 + 行军状态 + 混音图标）；计时卡不透明 `surface.default`（25:00、目标 + 下一站一行、山径线、已走 / 剩余 + 37.8%）；底部 `glass.thick` 控制坞（暂停 / 结束专注）；暂停卡不透明（标题 + 继续）；环境音混音 Sheet 实心表面（细雨 / 山风 / 营火滑块，44dp+）。
- **动效**：暂停卡 240ms spring 缩放入场 + 底层 0.25 透明度；混音 Sheet 320ms easeDrawer + 200ms 遮罩；Esc / 遮罩 / 关闭按钮均可关闭。

### 3.4 设置（Settings）
- **精简**：删除页眉 kicker「偏好与账户」、3 个分区右侧英文眉标（FOCUS / SCHEDULE / APPEARANCE）、6 条副标题（每日目标、分心监测、屏幕常亮、主题、语言、基地微动画）；切出宽限期副标题缩短为「超过此时长记为分心」；课表提醒缩短为「到点轻提醒；专注中不打扰」；账户副标题缩短为「数据仅保存在此设备」；头像改为 Kubai `mountain` 图标（避免硬编码汉字）。
- **交互**：分段控件单 thumb 160ms 滑动；开关 180ms spring；目标步进数值 180ms 上滚；主题预览卡按压回弹；语言值动态显示当前语言名；所有控件 ≥44dp。
- **玻璃层数**：0（纯表面 + hairline）。

---

## 4. 字体：Allo / Figtree / Plus Jakarta Sans

| 项 | Allo（默认候选） | Figtree（对比） | Plus Jakarta Sans（回退） |
|---|---|---|---|
| 来源 / 许可 | Josh Puckett；SIL OFL 1.1（无 Reserved Font Name，可子集化） | Google Fonts；OFL 1.1 | 现有品牌字体；OFL |
| 轴 / 字重 | Variable wght 100–900 / ROND 0–100 / opsz 9–32；真斜体 | 400 / 500 / 600 / 700 静态 | Variable wght 200–800 |
| 样张文件 | `AlloVariableFriendly.woff2` 376 KB（ROND 50） | 4 × ~36 KB | `PlusJakartaSans-Variable.ttf` 176 KB |
| 性格 | 友好圆润、界面优化、有 tabular figures / 连字 / 箭头等细节；与 Noto CJK 搭配自然 | 几何感强、圆润活泼 | 中性、品牌延续 |
| 样张观察 | 按钮 / 正文 / 标题更柔和；英文长文案与数字清晰；`600/700` 对比明显；设置 / 首页层级更「轻快」 | 也合适，但与 Allo 相比个性略平 | 稳，但相对偏冷静 |
| 体积 / B4 注意 | 完整 TTF 2.4 MB → B4 必须子集化并记录体积；保留 Plus Jakarta Sans 一键回退 | 仅样张，不迁移 | 回退保留 |
| 建议 | **G1 确认 Allo 为 UI 拉丁**，B4 子集化后入包并保留回退 | 保留对比 | 保留回退 |

> 样张入口：页面「字体与字阶」面板（三栏均为英文拉丁样张，避免 CJK 掩盖拉丁差异）+ 顶部 **Latin** 开关。Allo 的 OFL 文件在 `design-demo/assets/fonts/OFL-Allo.txt`；B4 若迁移，需同步更新 `pubspec.yaml`、`AppFonts`、`docs/assets-optimization.md` 与 locale golden。

### 4.1 v5 字体角色与数字调整

| 角色 | v4 | v5 | 理由 |
|---|---|---|---|
| 品牌 / 编辑展示 | Playfair Display + Noto Serif | 不变 | 字标、时令标题、旅记头图保持「山径手记」的编辑感；只用于品牌 / 叙事时刻，不进入控件 |
| UI 拉丁 / CJK | Allo + Noto Sans | 不变 | 按钮、正文、标签、标题；Allo 圆润但克制，Noto 负责简 / 繁 / 日 |
| 数字 / 计时 | JetBrains Mono 600 | **Allo 700/800 + tabular** | 用户要求「更粗、更活泼可爱」；Allo 数字圆润、与 UI 同源，`tnum` 实测 `1111` / `8888` 同为 158.86px；计时 / 统计 800，次级 700 |
| 技术元信息 | JetBrains Mono（数字） | JetBrains Mono（仅工作台 / 代码 / 导出） | 产品 UI 不再出现 mono；工作台标签、代码、hex 继续用 mono 保持工具感 |
| 季节眉标 | JetBrains Mono | Allo 700 uppercase | 避免产品内混入第三种拉丁角色；英文 `EARLY WINTER` 与中文「立冬」都回到 UI 无衬线 |

> 结论：当前搭配为三角色体系（编辑展示 / UI + 数字 / 技术元信息），产品 UI 只出现 Allo + Noto；数字不再有「仪表盘 / 终端」的冷感。仍可继续优化的点：白框是否拍立得化、深色模式是否保持暖白、Allo 数字是否再加重到 900（当前 800 已较粗，900 可能压迫计时卡）。

---

## 5. 图标：Kubai Icons（真实路径）

- **来源**：`kubai-icons-static 0.35.2`（MIT）`svg-line`；生产对应 `kubai_icons 0.35.2`。样张内联 44 个 `<symbol>`，其中 32 个在屏内 / 图标面板展示；**0 自绘**。
- **底栏 5 Tab**：`compass` / `telescope` / `calendar-days` / `notebook-pen` / `route`（Kubai Line，22dp，选中 2.25 视觉重量由图标 pop 与墨点强化）。
- **操作**：`arrow-left` / `arrow-right` / `chevron-right` / `plus` / `minus` / `check` / `x` / `sliders` / `search`。
- **对象**：`mountain` / `map-pin` / `flag` / `timer` / `flame` / `cloud-rain` / `wind` / `sparkles` / `bell` / `globe` / `shield` / `sun` / `target` / `eye-off` / `clock` / `users` / `settings` / `notebook`。
- **验证**：页面内 `missingSymbols: []`；44 个 symbol 的 `<mask>` id 已按 icon 命名空间隔离（避免 Kubai 原始 `l-m0` 冲突）；图标面板展示 16 / 20 / 24 / 28 四档尺寸。
- **无障碍**：所有图标按钮 / 开关 / 输入均有 `aria-label` 或 `data-i18n-aria`；装饰性 SVG（等高线、地图线、热力格）`aria-hidden="true"`；图标颜色继承语义文本色。

---

## 6. 动效与交互

### 6.1 MotionTokens 更新（`docs/design.md` §3.8）

| Token | 时长 | 曲线 | 用途 |
|---|---:|---|---|
| `press` | 100ms | `easePress` `Cubic(0.3,0,0.2,1)` | 按压缩放 0.96 / 图标轻推 2px |
| `release`（新增） | 220ms | `easeSpring` `Cubic(0.34,1.32,0.64,1)` | 释放回弹 / 分段 / 开关 / 图标 pop |
| `segment` | 160ms | `easeOutStrong` | 分段单 thumb 位移 / 尺寸 |
| `toggle` | 180ms | `easeSpring` | 开关滑块 |
| `valueRoll`（新增） | 180ms | `easeOutStrong` | 步进数值上滚淡入 |
| `tabContent`（新增） | 180ms | `linear` + 位移 `easeOutStrong` | Tab 内容交叉淡入 + 8dp 上移 |
| `capsule` | 220ms | `easeOutStrong` | 底栏单胶囊滑动（图标 pop 280ms） |
| `pagePush` / `pagePop` | 320 / 260ms | `easePage` | 覆盖层推入 / 返回：24dp 位移 + 0.98 缩放 + 淡入；底层 0.985 缩放让位 |
| `sheetIn` / `sheetOut` | 320 / 220ms | `easeDrawer` / `easeOutStrong` | 混音 Sheet 升起 / 关闭；遮罩 200ms |
| `grow` | 1600ms | `easeOutStrong` | 山径线生长（动效实验室） |
| `reducedFade` | 120ms | `linear` | 减弱动效统一淡入 / 终态 |

### 6.2 实现与实测
- **Tab 切换**：单个 `.nav-capsule` 用 `transform: translateX` + `width` 在 220ms 内滑动；实测 5 Tab 胶囊与激活项偏差 `dx ≤ 0.4px`、`dw ≤ 0.2px`、`dy = 0`；激活图标 `navIconPop` 280ms；面板 `opacity` 180ms + `translateY(8px→0)` 220ms。
- **页面转场**：`.page-overlay` 打开时 320ms（横向 settings / 纵向 focus），关闭 260ms；中途实测 `opacity 0.57`、`transform` 非 none；底层 `tab-stage` 0.985 缩放 + 淡出并 `inert`；关闭后 300ms 清空 DOM，焦点与底层恢复。覆盖层 `role=dialog` + `aria-modal`；Esc 先关混音 Sheet 再关覆盖层。
- **按钮按压**：`:active` / `.is-pressed` 下压 0.96（100ms easePress），释放 220ms spring；图标轻推 2px；按压实验室显示状态提示。
- **分段 / 开关 / 数值**：分段单 thumb 用 rect 定位（160ms easeOutStrong，支持 200% 换行）；开关 180ms spring；目标步进同时更新首页目标、今日百分比与山径线（320ms 跟随）。
- **减弱动效**：实测 `.page-overlay` / `.tab-panel` `transform: none`、过渡 `0.12s`；`.nav-capsule` 过渡 `0s`；无缩放 / 回弹 / 循环；数字直接终值。
- **触觉映射（设计规范，HTML 不触发）**：`selectionClick`（Tab / 分段 / 开关）、`lightImpact`（按钮 / 卡片）、`mediumImpact`（暂停 / 完成）；不依赖触觉传达唯一信息。

---

## 7. 对比度与毛玻璃证据

### 7.1 页面内实时对比度（14 组，与 `docs/design.md` §3.3.2 / §3.5.3 一致）

| 组合 | Light | Dark | 阈值 | 判定 |
|---|---:|---:|---|---|
| `text.primary` on `surface.default` | 18.87 | 17.00 | ≥4.5 | PASS |
| `text.secondary` on `surface.default` | 6.64 | 7.23 | ≥4.5 | PASS |
| `text.muted` on `surface.default` | 5.69 | 5.71 | ≥4.5 | PASS |
| `text.muted` on `surface.raised` | 4.80 | 5.22 | ≥4.5 | PASS |
| legacy `inkMuted` on `surface.raised` | **4.27** | **3.36** | ≥4.5 | 弃用（禁止用于启用文字） |
| `status.success` on `surface.default` | 6.11 | 9.84 | ≥4.5 | PASS |
| `status.warning` on `surface.default` | 5.76 | 9.69 | ≥4.5 | PASS |
| `status.danger` on `surface.default` | 6.29 | 8.59 | ≥4.5 | PASS |
| `text.onCta` on `action.primary`（主按钮） | 17.30 | 18.13 | ≥4.5 | PASS |
| `text.onDestructive` on `action.destructive`（危险按钮） | 5.28 | 5.06 | ≥4.5 | PASS |
| `border.control` on `surface.default`（非文本） | 5.69 | 5.71 | ≥3 | PASS |
| `glass.regular` + `text.primary`（最坏背景） | 9.47 | 6.81 | ≥4.5 | PASS |
| `glass.thick` + `text.muted`（最坏背景） | 4.98 | 4.94 | ≥4.5 | PASS |
| `glass.clear` + `text.onMedia`（35% 黑遮罩） | 5.65 | 5.65 | ≥4.5 | PASS |

- 新增选中态（filter chip / day pill / check-btn）使用 `surface.canvas` on `action.primary`（约 17.3–18.1:1），不依赖新色值。
- `apple-design/scripts/contrast.mjs` 交叉校验 6 组：`#66666E on #ECECE8` 4.80、`#8E8E96 on #1C1C20` 5.22、`#F8F8F6 on #C42B32` 5.28、`#0A0A0B on #E5484D` 5.06、`#F8F8F6 on #141416` 17.30、`#0A0A0B on #F5F5F3` 18.13，全部 OK。

### 7.2 玻璃使用与层数

| 屏 | 玻璃表面 | 层数 |
|---|---|---:|
| 首页 / 4 个 Tab 视图 | 底部导航 `glass.regular` | 1 |
| 专注会话 | 顶栏 `glass.regular` + 控制坞 `glass.thick`；暂停卡 / 计时卡 / 混音 Sheet 实心 | 2 |
| 设置 | 无 | 0 |
| 玻璃实验室 | regular / thick / clear 三档并列对照（非同一屏） | 对照样张 |

- 纯色回退：打开「减弱透明度」后 `.bottom-nav` 的 `backdrop-filter: none`、背景 `rgb(255,255,255)`（dark `#131315`），布局 / 圆角 / 对比度不变；截图 `light_zh_solid_*`、`glass_lab_solid_zh.png`。
- `glass.regular` 只放主文字（非激活 0.80）；`glass.thick` 才放 secondary / muted；`glass.clear` 只放图标 / 短标签 + `text.onMedia`。

---

## 8. 自动化审计结果

### 8.1 交互与状态断言（全部通过）
- 字体：加载 Allo 100–900、Plus Jakarta Sans、Figtree 400/600、Noto Sans SC、Playfair、Noto Serif SC、JetBrains Mono；`alloCheck: true`；`bodyFont` 含 `Allo, "Noto Sans SC", ...`；计时 `.t-timer` computed `font-family: Allo...`、`font-weight: 800`、`font-feature-settings: "tnum"`；Allo `.num` 实测 `1111` / `8888` 同宽 158.86px；`.season-kicker` 为 Allo。
- 主题 / 语言 / 字体 / 200% / 减弱透明度 / 减弱动效切换均生效；减弱动效 computed 值见 §6.2。
- 设置：目标 60→65→60，首页目标 `/ 65 分`、进度 `38.5%` 同步；宽限期 60 秒选中且 thumb 偏差 `dx 0 / dw 0`；开关 `true → false`；设置内主题卡切 dark。
- 专注：暂停 / 继续、混音打开 / 关闭、覆盖层内暂停 / 继续 / 混音 / Esc / 返回全部通过。
- 页面覆盖层：settings 打开后 `state=settings`、`is-open`、`has-page`；切 EN 后覆盖层标题变 `Settings`、目标 `60 min`；返回后 `state=null`、DOM 清空、`has-page=false`；focus 覆盖层含 `.focus-screen`，嵌套交互通过。
- Tab：5 Tab 激活面板与胶囊位置匹配（见 §6.2）。
- 控制台错误：0。

### 8.2 49 项状态审计
覆盖：4 语言 × 100% × 5 Tab（20）、zh dark 100% × 5 Tab（5）、4 语言 × 200% × 5 Tab（20）、en 200% × settings / focus 覆盖层（2）、zh dark 100% 混音 / 暂停（2） = 49 项。
- **溢出 / 文本截断 / 文档横向溢出**：0。
- **触控 <44×44dp**：0（含 200% 与覆盖层；覆盖层打开时底层 `inert` 不参与）。
- 200% 实测：`today-label` 14→28px；计时数字 64→104px（E8）。

### 8.3 截图证据（37 张，`docs/review/assets/ui-ux-direction-demo-2027-01/`）
- 桌面全页：`desktop_light_zh.png`、`desktop_dark_zh.png`
- 3 屏 × light 4 语言：`light_{zh,en,ja,zh_Hant}_{home,focus,settings}.png`（12）
- 3 屏 × dark zh：`dark_zh_{home,focus,settings}.png`（3）
- 3 屏 × 200% zh：`light_zh_200_{home,focus,settings}.png`（3）
- 3 屏 × 纯色回退 zh：`light_zh_solid_{home,focus,settings}.png`（3）
- 首页 4 个 Tab：`light_zh_home_{explore,schedule,journal,archive}.png`（4）
- 页面覆盖层：`light_zh_home_settings_overlay.png`、`light_zh_home_focus_overlay.png`（2）
- 专注状态：`light_zh_focus_paused.png`、`light_zh_focus_mixer.png`（2）
- 面板：`panel_typography_zh.png`、`panel_icons_zh.png`、`panel_motion_zh.png`（3）
- 毛玻璃实验室：`glass_lab_{light,dark,solid}_zh.png`（3）

> 截图由无头 Chrome（1440 视口、手机框 430×932 @1×）生成；采集全页截图时临时将顶部控制条改为 static 并回到顶部，不改变页面设计。

---

## 9. 迭代记录（v1–v5）

| 版本 | 发现 | 修复 / 结果 |
|---|---|---|
| **v1** | SVG 图标无描边渲染成黑块；对比度脚本 `composite` 数组背景报错；触控 <44dp；200% 溢出；玻璃层数超 2 | 记录失败项，进入 v2 |
| **v2** | 图标描边 / 解析修复；返回 / 开关 44dp；200% 重排；层数收口 | 基础审计通过 |
| **v3** | apple-design 审查：专注 / 首页玻璃层数仍超；季节卡 200% 文字进入浅色渐变；设置语言行误用锁图标；底栏标签 200% 截断 | 首页 1 / 专注 2 / 设置 0 层；季节遮罩 84%；语言行改 globe；底栏标签实测 14–72px < 80px；27 张截图 |
| **v4** | 用户反馈：英文尝试 Allo；确认图标库为 Kubai；优化页面 / Tab / 按钮交互动效；精简排版与解释文字；继续提升美观与交互；专业人员视角补漏 | ① 接入 Allo 默认 + 三栏对比 + OFL；② 全部图标替换为 Kubai Line 真实路径（44 symbol / 32 展示）；③ 首页 5 Tab 可交互 + 设置 / 专注覆盖层 + 按钮回弹 + 分段滑块 + 开关 spring + 数值滚动 + 暂停卡 + 混音 Sheet + 山径线跟随；④ 删除 / 缩短 20+ 处解释文案，新增 4 个 Tab 视图；⑤ 覆盖层 `inert` / `role=dialog` / Esc、触觉映射、E8 登记；⑥ 修复负 margin 导致的 4px 文本溢出与胶囊 1px 偏移；最终 49 项审计 0 问题 / 0 控制台错误，37 张截图 |
| **v5**（本轮） | 用户反馈：评估不同字体形式在不同位置的搭配是否最优；数字更粗、更活泼可爱；给图片加白色框罩住；可提问 | ① 数字 / 计时全面切 Allo 700/800 + tabular（计时 800 / 64px / 104px 上限，今日与统计 24px/800，次级 700），JetBrains Mono 降为工作台技术元信息；② 内容摄影加暖白画框（大图 5dp / 缩略图 3dp + hairline + 柔和阴影，light `#FFFFFF` / dark `#F5F5F3`），全幅专注与地图不加框；③ 季节眉标改 Allo 700，产品 UI 去 mono；④ 字体搭配收敛为编辑展示 / UI + 数字 / 技术元信息三角色；⑤ 49 项审计仍 0 溢出 / 0 触控 / 0 控制台错误，37 张截图更新；待确认白框深色 / 拍立得 / 范围与数字是否再加重 |

---

## 10. apple-design 审查结论与残余项

| 检查项 | 结论 | 处理 |
|---|---|---|
| 两层材质 | 通过 | 首页 1 / 专注 2 / 设置 0；混音 Sheet 实心；实验室并列对照 |
| 克制 | 通过 | regular 仅主文字；thick 才放辅助；clear 仅图标 / 短标签；文案已精简 |
| 对比度 | 通过 | 14 组矩阵 + 脚本交叉校验；legacy 弃用；新增选中态沿用 ink/canvas |
| 目标尺寸 | 通过 | 49 项审计 0 项 <44dp；CTA ≥48；滑块 / 开关 / 分段热区 ≥44 |
| 动态字体 / 200% | 通过（含 2 个约束） | 底栏标签上限 1.3×（E6）；计时数字上限 104px（E8 已确认）；其余 200% 重排 |
| 减弱透明度 / 减弱动效 | 通过 | 纯色回退；120ms 淡入 / 终态；computed transform none |
| 颜色独立 / 状态 | 通过 | 选中胶囊 + 墨点 + 图标 pop；勾选图标 + 墨底；危险按钮文字 + 图标；底栏角标数字 |
| 覆盖层与键盘 | 通过 | `role=dialog` + `aria-modal`；底层 `inert`；Esc 逐层关闭；焦点环 2dp + 2dp |
| 品牌连续性 | 通过 | 暖白 / 墨黑、Playfair 字标、墨线雪山插画、真实路线摄影 + 暖白画框、山径线；Allo 更友好但不破坏手记感 |
| 字体角色 | 通过（G1 确认） | 编辑展示 / UI + 数字 / 技术元信息三角色；数字 Allo 700/800 更粗更活泼（4A）；白框定稿 1A 深色保持暖白、2A 均匀画框、3A 覆盖全部内容照片（不含全幅专注与地图） |
| 图标体系 | 通过 | Kubai Line 真实路径；0 自绘；尺寸 / 语义标签齐全 |

**残余 / 未覆盖**：
- 本样张是 HTML 原型，不代表 Flutter 真机渲染；地图 / 3D 地球 / 专注会话真实轨迹由 B8–B10 落地验证。
- Allo 样张使用 Friendly WOFF2（ROND 50）；B4 需对完整 `AlloVariable.ttf`（2.4 MB）做拉丁子集化并实测包体 / 首屏加载，保留 Plus Jakarta Sans 一键回退。
- Kubai 图标在样张中是静态 SVG（不播放 Kubai 自带物体动效）；生产 `kubai_icons` 的 hover / tap / `KubaiMotionArea` 由 B4/B6 落地验证。
- 毛玻璃性能（p95 帧时间、低端机 / Web 预览）未在 B3 实测，由 B21 / B23 验证；回退路径已演示。
- 触觉反馈仅写入规范（§3.9.2），HTML 样张不触发；真机由 B20 验证。
- 4 语言人工走查、读屏（TalkBack / VoiceOver）、真机动态字体由你在 G1 / B22 / B23 按清单验收。
- E8（计时数字 200% 上限 104px）已随 G1 确认写入冻结版 v1.0。
- 白框摄影已定稿（G1）：1A 深色保持暖白 `#F5F5F3`（light `#FFFFFF`）、2A 均匀画框（大图 5dp / 缩略图 3dp）、3A 覆盖全部内容照片（时令 / 旅记头图、路线卡、探索 / 旅记 / 足迹缩略图）；全幅专注背景与地图不加框；拍立得式底边留白未采用。
- Allo 数字已定稿（G1）：4A 当前 Allo 800/700 + tabular；JetBrains Mono 仅保留工作台技术元信息。

---

## 11. G1 风格确认记录（2027-01-01 已确认）

- [x] **方向**：极简骨架 + 清透材质 + 活泼细节；「山径线」贯穿；首页首屏「开始一段旅程」为主行动；新增 4 个 Tab 视图认可。
- [x] **Allo**：UI 拉丁切到 Allo，B4 子集化并保留 Plus Jakarta Sans 回退。
- [x] **Allo Numeric（4A）**：数字 / 计时改为 Allo 700/800 + tabular（计时 800，今日 / 统计 24px/800，次级 700）；JetBrains Mono 仅工作台技术元信息，产品 UI 不再用 mono。
- [x] **白框摄影（1A / 2A / 3A）**：1A 深色保持暖白 `#F5F5F3`（light `#FFFFFF`，由助手选定最优解）；2A 均匀画框（大图 5dp / 缩略图 3dp）；3A 覆盖全部内容照片（时令 / 旅记头图、路线卡、探索 / 旅记 / 足迹缩略图）；全幅专注与地图不加框；拍立得式底边留白未采用。
- [x] **Kubai**：全部图标为 Kubai Line 真实路径，无自绘 / 无混用。
- [x] **交互动效**：Tab 胶囊滑动、页面推入 / 返回、按钮按压回弹、分段滑块、开关 spring、数值滚动、暂停卡、混音 Sheet、山径线跟随；减弱动效 120ms 淡入。
- [x] **排版与文案**：精简后的首页 / 专注 / 设置与 4 个 Tab 视图；删除的解释文字清单确认。
- [x] **light / dark**：暖白 / 墨黑基底、毛玻璃底栏、墨线插画、对比度与层级 OK。
- [x] **4 语言**：zh / en / ja / zh_Hant 均无溢出、无截断关键动作词、术语一致；Allo 英文观感 OK。
- [x] **毛玻璃**：regular / thick / clear 三档 + 纯色回退 + 最坏背景对比度；同屏 ≤2 层。
- [x] **200% 与减弱动效 / 透明度**：重排、底栏标签 E6、计时数字 E8 可接受。
- [x] **例外**：E1–E8 随规范冻结；E8（计时数字 200% 上限 104px）已补入 `docs/design.md` v1.0。
- [x] **结论**：风格 OK，进入 P2；按用户要求**先不执行**，等用户发令后从 B4 开始。

> G1 已通过并冻结 `docs/design.md` v1.0；B3 样张不是规范，规范唯一真源为 `docs/design.md`。P2 待启动。
