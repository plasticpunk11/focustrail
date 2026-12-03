# 结伴徒步 · Flutter 迁移执行计划（第一期：本地原型）

> 版本 v1 · 2026-12-03 · 状态：待评审（**只出计划，不动代码**）
>
> 目标一句话：把 `design-demo/index.html` 里已定稿的「结伴徒步」原型（创建房间 / 邀请等待厅 / 结伴专注 / 结伴合影 + 两个入口）**如实复刻进 Flutter 工程**，跑通「建房 → 邀请 → 一起出发 → 地图上多队友头像 → 合影」主链路，**第一期只用本地假数据，不接后端、不做账号**。

---

## 0. 这份文档是什么 / 不是什么

- **是**：从 HTML 原型到 Flutter 的**施工图**。写清「改哪些文件、每步做到什么程度算完成、怎么验证、有哪些坑」。
- **不是**：设计文档。设计口径以 `docs/party-trek-focus-design.md` 为准，本文只补 Flutter 落地细节与缺口。
- **不改代码**：本文评审通过后，再按 T 阶段逐块实施；每块做完用 sub agent 复查。
- **工程规范**：整体分层/选型/依赖必须遵循 `docs/flutter-migration-plan.md`（feature-first、Riverpod、`FocusStore` 门面、IO=drift / Web=内存条件导出）。

### 迁移 Agent 必读的四份材料（按顺序）

| 顺序 | 文件 | 作用 |
|---|---|---|
| 1 | `docs/party-trek-focus-design.md` | 产品设计（做什么、为什么、决策口径） |
| 2 | `design-demo/index.html`（搜 `结伴徒步 Party`，看 `#party-create` / `#party-waiting` / `#party-focus` / `#party-settle`） | **视觉真源**（布局、尺寸、文案） |
| 3 | 本文 | 施工步骤、文件清单、验收、坑 |
| 4 | `docs/flutter-migration-plan.md` | 工程规范（分层、依赖、命名、测试） |

> 冲突时：**行为与文案**以设计文档为准；**视觉细节**以 HTML 原型为准；**工程写法**以 `flutter-migration-plan.md` 为准。

---

## 1. 范围与已确认决策

### 1.1 本期做 / 不做

| 本期做（T1–T8） | 本期不做 |
|---|---|
| 创建房间、邀请等待厅、结伴专注、结伴合影 四屏 | 真实跨设备联机 / WebSocket / 服务端 |
| 旅程页入口卡 + 出发抽屉轻入口 | 账号体系、登录、云同步 |
| 地图上多队友头像（假数据驱动） | 实时音视频、语音连麦 |
| 队伍信息条 + 队伍目标进度 | 自由聊天、图片上传 |
| 本场进度从 0（支持重走已走过路线） | 公开房间 / 陌生人匹配 / 排行榜 |
| 新增单测 + 与 HTML 视觉对拍 | 常驻好友群组、drift 新表（本期用内存假数据） |

### 1.2 已确认决策（来自设计文档 1.3 / 1.4，直接沿用）

| 决策项 | 结论 |
|---|---|
| 形态 | 私密好友房间，6 位邀请码/链接 |
| 人数 | 2–4 人 |
| 共同目标 | 可选（专注时长 / 同行里程），无目标也可；**所有人始终同一条路线** |
| 重走 | 允许重走已完成路线，**本场进度从 0 独立计算** |
| 虚拟形象 | 预设黑白徒步小人（不做自由上传） |
| 中途加入 | 允许 |
| 约束强度 | **纯陪伴**：不提醒、不惩罚、不做"全组树死"、不做聊天/表情 |
| 入口 | 旅程页主入口 + 出发抽屉轻入口 |

---

## 2. Flutter 现状 vs 目标（缺口一览）

结论：**单机专注闭环很完整，但完全没有"多人/组队"概念；地图 marker 链路可直接复用，是最大便利。**

| # | 模块 | 现在在哪 | 现状 | 本期要做什么 |
|---|---|---|---|---|
| 1 | 专注计时 | `lib/domain/services/focus_timer_engine.dart`、`focus_session_controller.dart` | 完整：倒计时/正计时/番茄、暂停、快照、结算 | **不改**，只在其上加"组队展示层" |
| 2 | 里程换算 | `lib/domain/models/enums.dart` `kMetersPerFocusMinute = 100` | 专注 1 分钟 = 100 米 | 复用 |
| 3 | 地图 | `lib/shared/map/trail_map.dart`（5 模式）、`trail_layers.dart` | 完整，含"单人 hiker marker 按里程定位" | **加队友 marker** |
| 4 | 坐标插值 | `lib/core/utils/geo.dart` `getPositionAtMeters` | 已实现 | 复用（队友里程→坐标） |
| 5 | 专注全屏页 | `lib/features/focus_session/ui/focus_session_view.dart` | 完成 | 加"队伍信息条" + 传队友给地图 |
| 6 | 出发配置 | `lib/features/focus_session/ui/departure_config_sheet.dart` | 完成（两步向导） | 加"邀请好友一起"轻入口 |
| 7 | 旅程页 | `lib/features/home/ui/home_view.dart`（`_LiteBar` 等） | 完成 | 加"结伴徒步"入口卡 |
| 8 | 结算/海报 | `lib/features/settlement/`、`lib/shared/painting/share_poster_painter.dart` / `postcard_painter.dart` | 单人海报 | 扩展多人合影 |
| 9 | 覆盖层机制 | `lib/app/overlay_host.dart` | 统一 overlay 打开专注/出发等 | 新屏沿用 overlay |
| 10 | 账号/后端 | — | **完全没有**（昵称仅本地，云同步是假 UI） | **本期不做** |
| 11 | 组队领域模型 | — | **没有** | **新建** `party.dart` + `party_source.dart` |
| 12 | 组队状态 | — | **没有** | **新建** `PartyController` / `PartyState` |
| 13 | 底部 Tab | `lib/core/navigation/app_tab.dart` 5 Tab（旅程/探索/课表/基地/足迹） | 完成 | **不加 Tab**，组队走入口 + overlay |

> 两个必须先记住的坑：
> 1. **不要给组队加底部 Tab**，也不要把组队塞进 `FocusSessionController`（会污染单人计时状态机）。组队用独立 `PartyController` + overlay。
> 2. **"自己"的组队里程口径要从 0 起**，不能叠加历史 `Trek.walkedMeters`，否则重走已走完路线会直接贴在终点（见 §4）。

---

## 3. 架构：数据源门面 + 独立状态

### 3.1 分层

```
UI（features/party/ui/*、home 入口、departure 入口、focus 队伍条、settlement 合影）
        │
        ▼
PartyController（Riverpod，产出 PartyState：成员 + 各自 run 里程 + 状态）
        │
        ▼
PartySource（抽象门面，可替换）
   ├── LocalPartySource（第一期：内存假数据 / 机器人队友，不联网、不落库）
   └── RemotePartySource（第二期：真联机，本期不做）
```

- UI **只认 `PartyState`**，不关心数据真假。第二期换 `RemotePartySource` 时 UI 与地图渲染不动。
- **第一期不新增 drift 表**：`LocalPartySource` 用内存持有房间与成员，App 运行期间有效，重启即清空（本地原型可接受）。避免 schema 迁移风险。
- 不直接依赖 repository；门面模式对齐现有 `FocusStore` 的做法（`domain/services/focus_store.dart`）。

### 3.2 与现有单人专注的关系

- 组队是**专注的一种模式**：仍然是本机 `FocusTimerEngine` 产出自己的有效秒数 → 自己的 `runWalkedMeters`。
- `PartyController` 只负责"房间里其他人的展示数据"和"队伍汇总"，**不接管本机计时**。
- 单人专注路径保持原样；组队模式下仅改变：
  1. 地图传入 `teammates`；
  2. 本机展示里程用 `runWalkedMeters`（从 0）而非 `baseWalkedMeters`；
  3. 顶部多一条队伍信息条。

---

## 4. 数据模型（纯 Dart，禁 import Flutter）

新增 `lib/domain/models/party.dart`：

```dart
enum PartyStatus { waiting, countdown, running, finished }
enum PartyGoalKind { duration, distance }      // 无目标用 null
enum TeammateStatus { focusing, resting, arrived, offline, joined }

class PartyGoal {
  final PartyGoalKind kind;
  final int targetMinutes;   // kind=duration 时用
  final double targetKm;     // kind=distance 时用
}

class PartyRoom {
  final String id;
  final String inviteCode;       // 6 位，展示用
  final String routeId;          // routes.json 路线，可含已完成路线
  final String hostMemberId;
  final PartyGoal? goal;         // 可空
  final int maxMembers;          // 2–4
  final bool allowLateJoin;      // 本期恒 true
  final PartyStatus status;
}

class PartyMember {
  final String memberId;
  final String nickname;
  final String avatarId;         // 预设黑白徒步小人变体 id
  final bool isHost;
  final bool isReady;
}

class TeammateSnapshot {
  final String memberId;
  final int runWalkedMeters;     // 【本场】里程，从 0 起；决定地图位置
  final TeammateStatus status;
}

class PartyState {
  final PartyRoom room;
  final List<PartyMember> members;
  final List<TeammateSnapshot> teammates; // 不含自己；自己由本机引擎给
  final int teamTotalMeters;              // Σ 成员本场里程
  final double? goalProgress;             // 0..1，无目标为 null
}
```

### 4.1 本场进度与历史进度隔离（务必）

- 现有 `Trek.walkedMeters` 按 `routeId` 持久化、会保留。组队重走时**不能**用它定位。
- 本期所有组队地图定位（自己 + 队友）一律用 `runWalkedMeters`（本场从 0 起）。
- `focus_session_view.dart` 里组装 `currentWalkedMeters` 的地方，需要加"组队模式"分支：`runMeters` 而不是 `baseWalkedMeters + sessionMeters`。
- 结算仍照现有 `settle` 逻辑记录 `FocusSession`（个人专注记录不丢）；是否推进历史 `Trek` 沿用现有规则，本期不特殊处理。

---

## 5. 视觉规格（从 HTML 提取，迁移须 1:1）

> 统一沿用现有设计 token：`lib/core/theme/design_tokens.dart`（黑白灰 + `r-xl 26 / r-lg 20 / r-md 14` + 轻毛玻璃）。**禁止引入彩色（尤其绿色）**。

| 元素 | 规格 |
|---|---|
| 旅程页入口卡 `.party-banner` | 46×46 黑底圆角图标 + 标题「结伴徒步」+ 副文案「拉上好友，一起走一段路 · 最多 4 人」+ 右侧「发起 ›」；白卡、`r-lg`、`sh-sm`、hover 上浮 |
| 出发抽屉入口 `.party-invite-row` | 虚线边框行，32px 圆图标 + 「邀请好友一起 / 选好路线后，拉朋友结伴同行」+ 「邀请 ›」 |
| 创建房间 | 半屏抽屉 80% 高；路线摘要 + 三段目标切换（不设/专注时长/同行里程）+ 2–4 人数选择 + 三条说明 + 底部「创建房间并邀请」 |
| 等待厅 | 邀请码 **40px mono、letter-spacing .2em**（如 `WUGONG`）+ 二维码 + 复制/分享 + 成员墙（2 列，44px 头像，空位虚线）+ 路线目标小结 + 底部「一起出发 / 继续邀请好友」 |
| 地图队友 `.mate` | 头像 **34px** 圆形、白底 1.6px 黑边、22px 黑白小人；下方昵称 9.5px 胶囊；`self` 黑底白小人、`rest` 半透明虚线、`off` 去饱和 |
| 队伍条 `.team-strip` | `canvas-2` 底、圆角 14、28px 重叠小头像 + 「队友 N 人在线 / 队伍已同走 X km / 目标还差 Y 分」 |
| 目标进度 `.prog-strip` | 细进度条 + 两端文案（队伍目标 / 已完成） |
| 结伴合影 `.pfs-hero` | **黑底**大卡、58px 重叠头像、路线标题、日期、`r-xl`、`sh-lg`；下方队伍统计 + 每人里程列表 |
| 头像（虚拟形象） | 统一"黑白徒步小人"内联 SVG/vector；等待厅/地图/合影复用同一形象；不做照片上传 |
| 图标 | 统一取 **kubai.design**，优先 `Line` 风格；「结伴」用双人、「邀请」用人+、「合影」用相机/山 |
| 文案语气 | 温和、无压、不评判；如「队友在等你」「小A 在路边歇会儿」「今天，你们一起走了 12.4km」 |

> HTML 里的小人 SVG 可直接转成 Flutter `CustomPainter` 或 `SvgPicture` 资源；若项目已用 `lucide`/内联 SVG，按现有方式复用。

---

## 6. 文件级改动清单

### 6.1 新增

```
lib/domain/models/party.dart                     # §4 模型（纯 Dart）
lib/domain/services/party_source.dart            # PartySource 抽象门面
lib/data/store/local_party_source.dart           # 第一期内存假数据 + 机器人队友
lib/features/party/controller/party_controller.dart
lib/features/party/ui/party_create_sheet.dart    # 创建房间（overlay）
lib/features/party/ui/party_waiting_view.dart    # 邀请等待厅（overlay 全屏）
lib/features/party/ui/party_focus_overlay.dart   # 或复用 FocusSessionView + 队伍层（见 T5）
lib/features/party/ui/party_settle_view.dart     # 结伴合影
lib/features/party/ui/party_widgets.dart         # 头像、队伍条、成员卡等共享 widget
lib/features/party/README.md                     # feature 说明（按现有 feature README 习惯）
test/party/party_source_test.dart
test/party/party_controller_test.dart
```

### 6.2 修改

| 文件 | 改什么 |
|---|---|
| `lib/features/home/ui/home_view.dart` | 旅程页插入「结伴徒步」入口卡（对齐 HTML `.party-banner`，位置在"进行中路线"卡之后、"时令策展"之前） |
| `lib/features/focus_session/ui/departure_config_sheet.dart` | Step1 路线摘要下插入「邀请好友一起」轻入口（`.party-invite-row`） |
| `lib/app/overlay_host.dart` | 注册派对相关 overlay（创建/等待厅/合影）；沿用现有 overlay 打开方式，不加路由页 |
| `lib/features/focus_session/ui/focus_session_view.dart` | 顶部加队伍信息条；把 `teammates` 传给 `TrailMap`；组队模式里程口径改 `runWalkedMeters` |
| `lib/shared/map/trail_layers.dart` | `TrailMarkerKind` 加 `teammate`；新增 `buildTeammateMarker(s)`，按 `runWalkedMeters → getPositionAtMeters` 定位 |
| `lib/shared/map/trail_map.dart` | 构造加 `List<Teammate> teammates = const []`；focus 分支把队友 specs 加入渲染 |
| `lib/features/settlement/` + `lib/shared/painting/share_poster_painter.dart` | 扩展多人「结伴合影」海报模板（复用现有绘制链路） |

> 不新增底部 Tab；`lib/core/navigation/app_tab.dart` 不动。

---

## 7. 任务拆解（T1–T8）与验收标准

> 每完成一个 T，先自测（`flutter analyze` + 相关测试 + Chrome/模拟器看效果），再用 sub agent 复查，再进下一个。

### T0 · 只读确认（不动代码）
- 读 §0 四份材料；读 `focus_session_view` / `trail_layers` / `trail_map` / `overlay_host` / `home_view` / `departure_config_sheet` 相关代码。
- 输出一页「计划 vs 现状差异」，特别是：hiker marker 的具体扩展点、overlay 注册方式、5 Tab 现状。
- 验收：不改任何代码；列出 3–5 个落地风险点。

### T1 · 领域模型 + PartySource + LocalPartySource
- 新增 `party.dart`、`party_source.dart`、`local_party_source.dart`。
- `LocalPartySource` 造 1 个房间 + 3 个机器人队友；队友里程按时间匀速增长（可配置速度）。
- 验收：单测覆盖模型不可变、`teamTotalMeters` 汇总、机器人里程随时间推进。

### T2 · PartyController + PartyState
- Riverpod `PartyController`：`createRoom / join / ready / start / tick / finish`；产出 `PartyState`。
- 目标进度派生：duration 用共同有效分钟，distance 用队伍总里程（口径写清）。
- 验收：单测覆盖 create→ready→start→tick→finish 状态迁移；无目标时 `goalProgress == null`。

### T3 · 创建房间（overlay）
- 复用出发配置抽屉的视觉语言；路线默认取当前选中路线；目标三段切换；人数 2–4；「创建房间并邀请」→ 打开等待厅。
- 验收：可在 Flutter 里切换目标/人数；点创建进入等待厅；与 HTML `#party-create` 视觉对拍一致。

### T4 · 邀请等待厅（overlay）
- 邀请码大字 + 复制（写剪贴板 + toast）+ 分享（可先 toast 占位）+ 二维码占位 + 成员墙（我 + 机器人队友 + 空位）+ 准备状态 + 「一起出发」。
- 验收：全员准备后点出发 → 倒计时 → 进结伴专注；与 HTML `#party-waiting` 一致。

### T5 · 结伴专注 + 地图队友 + 队伍条
- `TrailMap` 支持 `teammates`；每个队友一个头像 marker（self/rest/off 三态）；队伍信息条 + 目标进度。
- **本场里程口径**：组队模式下自己用 `runWalkedMeters`（从 0），不叠加历史 `baseWalkedMeters`。
- 中途加入：`joined` 状态头像从起点出现并标注"刚加入"。
- 验收：地图可见 4 个头像沿同一路线前进；暂停队友变 `rest`；与 HTML `#party-focus` 对拍；**重走已完成路线时自己从起点开始**。

### T6 · 结伴合影结算
- 复用结算链路，生成多人合影：4 头像 + 路线 + 日期 + 队伍总里程 + 每人里程；可分享。
- 验收：从结伴专注结束进入合影；海报可生成；与 HTML `#party-settle` 一致。

### T7 · 两个入口 + 串联
- 旅程页 `.party-banner` 入口；出发抽屉 `.party-invite-row` 入口；两者都能进入创建房间。
- 验收：从两个入口各走一遍完整链路都通。

### T8 · 收尾验证
- `flutter analyze` 0 issue；新增单测全绿；回归单人专注/出发/结算不破。
- Web 预览与 Android 模拟器各走一遍；与 HTML 逐屏截图对拍（宽窗 + 手机尺寸）。
- 用 sub agent 复查代码与视觉差距，修完再收。

---

## 8. 验证与测试（本机环境特别注意）

1. **跑 Flutter 命令一律用 PowerShell**，不要用 git-bash（会失败）。
2. **Flutter 版本统一用 `D:\flutter-3.47.9`**（Flutter 3.47.9 / Dart 3.13.7）；不要混用旧 `D:\Download\flutter`（Dart 3.11.5），会 kernel 版本不匹配。
3. 命令示例：
   ```powershell
   D:\flutter-3.47.9\bin\flutter.bat analyze
   D:\flutter-3.47.9\bin\flutter.bat test
   D:\flutter-3.47.9\bin\flutter.bat test test/party
   ```
   给这些命令留足 timeout。
4. **测试基线可能本来就红**：跑全量 test 前先 `git status` / `git diff` 确认改动前是否已红（见记忆「既有测试基线红灯」）。只把**你改动引入的新失败**当回归，别把既有失败一并修。
5. **Web 预览用谷歌 Chrome**（不用 Brave）；HTML 原型也用 Chrome 打开对拍：
   ```bash
   "C:\Program Files\Google\Chrome\Application\chrome.exe" "file:///<repo>/design-demo/index.html?s=party-create"
   ```
6. C 盘临时目录满会导致测试卡住（OS Error 112）；清理 `flutter_tools.*` 或把临时目录切到 D 盘。
7. 视觉对拍至少看：`party-create` / `party-waiting` / `party-focus` / `party-settle` / `home`（入口卡）。

---

## 9. 风险与边界

| 风险 | 处理 |
|---|---|
| 队友 marker 与现有 hiker marker 冲突 | 新增 `teammate` kind，复用 `buildHikerMarker` 的定位/脉冲逻辑，不改单人分支 |
| 组队里程误用历史进度 | 严格 `runWalkedMeters`（从 0）；组队模式单独分支，写完用"重走已完成路线"用例验证 |
| 污染单人计时状态机 | 组队状态放独立 `PartyController`，`FocusSessionController` 只加展示钩子 |
| 破坏 5 Tab 导航 | 不加 Tab；入口 + overlay |
| Web 内存态刷新丢失 | 本期可接受（原型）；第二期接后端再解决 |
| 测试基线红灯混淆 | 先 git 比对，只修自己引入的失败 |
| 过度设计后端 | 本期禁止引入 http/ws/firebase/supabase；`PartySource` 留好接口即可 |

---

## 10. 完成定义（DoD）

- [ ] 四屏主链路可走通：创建 → 等待厅 → 一起出发 → 地图多队友 → 合影。
- [ ] 两个入口（旅程页 / 出发抽屉）都能进入创建房间。
- [ ] 地图上自己 + 队友头像按 `runWalkedMeters` 正确定位；`rest / offline / joined` 状态可区分。
- [ ] 重走已完成路线时，本场从起点开始（不贴终点）。
- [ ] 队伍信息条 + 目标进度（有目标时）正确显示；无目标时不显示目标段。
- [ ] 结伴合影可生成/分享。
- [ ] `flutter analyze` 0 issue；新增单测通过；单人专注/出发/结算无回归。
- [ ] 与 HTML 原型逐屏视觉对拍一致（黑白灰、清透、无彩色）。
- [ ] 未新增后端/账号/音视频/聊天/新 Tab。

---

## 11. 给迁移 Agent 的开工 Prompt（可直接复制）

```text
你是 FocusTrail 的 Flutter 迁移 Agent。仓库：<repo>

请先完整阅读这四份材料，再动手：
1) docs/party-trek-focus-design.md        —— 产品设计（行为/文案口径权威）
2) design-demo/index.html                 —— 视觉真源（搜「结伴徒步 Party」，看 #party-create / #party-waiting / #party-focus / #party-settle）
3) docs/party-trek-flutter-execution-plan.md —— 本施工图（按 T0–T8 执行）
4) docs/flutter-migration-plan.md         —— 工程规范（分层/依赖/命名/测试）

硬性约束：
- 第一期只做本地假数据（LocalPartySource），不接后端、不做账号、不做音视频/聊天。
- 不新增底部 Tab；组队走「旅程页入口 + 出发抽屉入口」，页面用现有 overlay 机制。
- 组队状态独立 PartyController，不污染现有 FocusSessionController / 单人专注路径。
- 组队地图定位一律用本场 runWalkedMeters（从 0），不得叠加历史 Trek.walkedMeters。
- 视觉严格黑白灰 + 清透，禁止彩色；与 design-demo 逐屏对拍。
- Flutter 命令一律用 PowerShell + D:\flutter-3.47.9，不要用 git-bash。

执行方式：
先做 T0（只读代码、确认现状、输出计划与现状差异），不要改代码；
我确认后再按 T1→T8 逐阶段实施。每完成一个 T，跑 analyze + 相关测试 + 自测，
再用 sub agent 复查，再进入下一阶段。
```

---

> 下一步：本文评审通过后，把上面这段 Prompt 连同两份文档一起交给新的迁移 Agent；从 **T0 只读确认**开始，不要一上来就写代码。