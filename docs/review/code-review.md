# FocusTrail 代码审查与优化建议

> **状态说明（2026-12-25）**：本文是 2026-12-11 的审查快照；§10 跟踪表未随修复更新，部分 P0（seed 语义、升级备份等）已落地。当前架构、债务与重构计划以 [../architecture-audit-2026-12.md](../architecture-audit-2026-12.md) 与 [../architecture.md](../architecture.md) 为准。
>
> 版本：v3（v2 全量 + 一次「对抗性复核」：核实原判、修正修法、补漏判；新增 §0.5）
> 审查基准：`focustrail_flutter/lib` + `web/`（Next.js 16 / MapLibre / Cloudflare Pages）+ 仓库级 @ 2026-12-11（工作树状态）
> 说明：**只审查不修改源码**。修复按批次另行执行，每项独立 commit。

## 0. 审查总览

### 0.1 范围与方法

| 批次 | 范围 | 代码量 | 发现 |
|---|---|---|---|
| A1 | `lib/domain/` + `lib/data/` | ~5.0k 行手写 | 25 条（P0×1、P1×6） |
| A2 | `lib/core/` | services/widgets/theme 等 | 16 条（P1×4） |
| A3 | `lib/features/` 13 个模块 | ~21k 行 | 76 条（P0×1、P1×16） |
| A4 | `lib/app/` + 全局架构 | 916 行 + 分层规则 | 7 条（P1×1） |
| B1 | `web/functions/` + `web/lib/` | 1.7k 行 | 5 条 |
| B2 | `web/app/` + `web/components/` | ~4.1k 行 | 11 条（P0×1、P1×2） |
| B3 | scripts/tools + 仓库级 | — | 5 条 |
| **合计** | | | **145 条（P0×3、P1×29、P2×86、P3×27）** |

> v3 复核后变动：新增 6 条（A1-23、A1-24、A2-16、A3-focus-09、A3-schedule-11、A3-settings-05）；A1-20 由 P2 降为 P3（影响描述不成立，见该条）；A1-01 / A1-03 的修法被修正。详见 §0.5。
>
> v4 准确性审计后变动：撤销 1 条误判（A3-party-05，遮罩实际拦截指针）；A3-schedule-01 由 P1 降为 P2（因果链改写为「静默失败/可观测性」）；B2-04 由 P2 降为 P3（泄漏机制不成立，仅保留防御性写法）；新增 4 条（A1-25 schema v7 丢弃旧课表、A3-focus-10 生产可达 60× 演示倍速、A3-schedule-12 iOS 提醒上限/时区、B1-05 埋点隐私与安全头）。详见 §0.6。

方法：每个模块沿「DB → repository → store → UI」纵向对账，再横向扫跨模块重复；每个结论带文件:行号，行号无把握的标注待核实；每批同时产出「明确不用改」清单防止误重构。Flutter 架构图见 §4.1（核实过依赖方向的实际架构，不是文档声称的）。

### 0.2 实际架构图（两栈 + 数据链）

**Flutter 侧**：见 §4.1 启动/外壳图与状态数据流图——四层骨架名实相符（domain/data/features 零越界），组合根在 app/，共享平台基建在 shared/。

**Web 侧**（Next.js 静态导出 → Cloudflare Pages，纯 MPA）：

```
web/app/（16 路由，SSG）
 ├─ 营销面（RSC）：/ 、/routes/[id]×36、/privacy、/terms
 │    └─ 唯一动态 import 面在 RouteInteractive → RouteMiniMap（client）
 ├─ App 面（client）：/app/explore → /app/routes/[id] → /app/focus/[id] → /app/settlement
 │    ├─ ExploreShell（MapLibre 2D + 搜索/筛选）
 │    ├─ FocusFlow → Focus3DMap（MapLibre 3D + terrarium DEM + AmbientEngine）
 │    └─ SettlementView（canvas 海报 + Web Share）
 ├─ 状态：无全局 store，全部 localStorage（ft.* key）+ 每页整载（MPA）
 └─ /api/track（Cloudflare Function，纯日志，无持久化）
数据链：focustrail_flutter/assets/data/*.json（单一真源）
        → web/scripts/sync-data.mjs（prebuild）→ web/lib/data/*.json
```

### 0.3 总体结论

1. **两个代码库整体健康，没有需要推倒的部分。** Flutter 四层分层名实相符、分层规则有 ratchet 机制托底；Web 侧的静态导出/按需加载/SEO/降级路径是一套成体系的正确决策。145 条里没有一条指向「架构错了」，全部指向「半途状态」与「局部疏漏」。
2. **三条 P0 全是「交付最后一公里」问题**：
   - A1-01 + A3-onboard-01（同根因）：`seed()` 语义过载——重播引导会清空全部用户数据 / 重播后死锁。**这是产品数据安全，最高优先修**。**v3 补正**：v2 给的 `seedIfEmpty` 修法只查 2 张表却要保护 16 张，且有日程/日记的用户仍会被清空；同时 `seed()` 会连 `isPro` 与已购路线一起重置（A1-23）。修这条必须连着「数据分类」一起想。
   - B2-01：Web 核心漏斗断头——约 1600 行专注功能已交付，但出发按钮还停在 P1 占位 toast。10 行改动解锁整个转化路径。
3. **五条主题性规律横跨两栈**（修复时按主题批量做，不按文件零散做）：
   - ① **计时/口径正确性**（A1-02/09、A3-focus-01/09、A3-schedule-03、B2-02）：「离场计不计」「分钟怎么算」「override 键怎么迁」从未被统一决策，两端各自写了一半——先出一份两栈共同遵守的语义决策文档，再动代码。**v3 补正**：口径统一只解决「数字怎么算」，解决不了「tick 没跑」；A3-focus-09 的墙钟不变式才是根。
   - ② **异步写路径无错误边界**（A3 6+ 处 + A3-store-01）：await 后复位不进 finally、异常不上报。全仓已有正确模板（collection 的 `_savePostcard`），一批对齐。
   - ③ **接线缺失**（A3-cozy-01/02、B2-01、B2-09、B3-01）：引擎/页面已交付，入口/字段没接上——迁移半途的半成品，修复便宜收益大。
   - ④ **常驻浪费**（A3-home-01、A3-focus-03、B2-03）：Flutter 的 tick 整页重建与 Web 的 rAF 满帧是同一个病（渲染层没有「值收敛就停」的概念），单独一批性能收口。
   - ⑤ **提醒送达（v3 新增）**（A1-04、A2-16、A3-schedule-02、A3-schedule-11）：全量取消+全量重建的重排方式 + inexact 闹钟 = 「提醒偶尔不响」。四条一个根因，应合并一批。
4. **重复实现的分布很有规律**：跨文件重复在 Flutter 侧集中在 core 层（5 份按压反馈、两份 Sheet 入口），Web 侧集中在地图组件（4 份 el/GLYPH、3 份 geo 数学）；跨栈的 geo/数据 JSON 是刻意对拍对**不要合并**，但 100 m/min 与 9 通道还没进同步链、5 个标签已经漂移（B3-03），是唯一会随迭代分叉的双份。
5. **安全面基本干净**：无密钥泄漏（wrangler/env 均为公开值）、无 XSS 面（地图 marker HTML 全部来自可信 JSON）、localStorage 读写全仓一致带守卫。但 v4 补记两点：track.js 的日志配额（B1-01）之外，它还把 `path`/UTM/UA/country 写进日志而隐私政策仍写「上线后可能」（B1-05，P2）；`web/public/_headers` 缺失，无 CSP/Referrer-Policy。
6. **仓库卫生良好**：git ignore 覆盖所有产物目录；tools/scripts 的「零引用文件」绝大多数是有用途的手工工具，不需要清理风暴；真正的死代码集中在 Web 死路由链（FocusMap 372 行）与 Flutter 少数整文件（focus_metrics、cozy_room_hud）。
7. **（v3 新增）最大的系统性风险不是任何单条 bug，而是「本地单副本 + 无云端 + 无导入 + 无升级前备份」。** 这一条决定了上面所有数据类问题的**代价上限**：任何一次 wipe、迁移失败、清库误触，都是不可恢复的。所以 R0（升级/启动/破坏性操作前的本地快照 + 完整性检查）虽然只是 ~40 行，但它是所有数据修复的兜底，应排在任何 schema 变更之前；A1-25 的 v7 丢课表就是这条风险的实例。

### 0.4 修复优先级总路线（指向第 9 章编号步骤）

`本地快照保险`（R0，升级/启动/破坏性操作前，先于一切 schema 变更）→ `seed 语义拆分 + 数据分类`（R1，数据安全）→ `出发按钮 + Web 死链清理`（R2，转化路径）→ `数据口径与提醒送达`（R3，需先拍板）→ `异步错误边界批`（R4，批量套模板）→ `分层归位 + 常量同步链`（R5，架构卫生）→ `性能收口批`（R6）。每步可独立验证，判据见第 9 章。

### 0.5 复核（v3）：原判核实、修法修正、漏判补充

本节是对 v2 的**对抗性复核**：不只补缺项，而是回代码逐条验证「这条成立吗」「这个修法真的解决问题吗」。因为「写下来了但不成立」比「写漏了」贵得多——所有人都以为它已经被解决了。

#### 0.5.1 一句话结论

**三条 P0 全部成立**（已回代码核实：`seed()` 确实 `for table in _db.allTables → delete`；`onboardingSeedProvider` 确实是缓存型 `FutureProvider`，且重播路径上没有任何代码写回 `hasSeenOnboarding=true`；`StartButton` 确实只弹 toast 无跳转）。**但 v2 的 136 条里有 1 条影响描述不成立（A1-20）、2 条修法需要修正（A1-01 判据不全；A1-03 的两个方案只有一个有效）**，另外有 6 条整类漏判——其中 2 条（A2-16 提醒送达、A1-23 权益被 wipe）我认为与已列的 P1 同级。

#### 0.5.2 三个结构性盲区（v2 的审查方法覆盖不到的）

v2 的方法是「DB → repository → store → UI 纵向对账 + 横向扫重复」。这个方法擅长找**链路断裂**，不擅长找**语义与承诺的偏差**。三处盲区都源于此：

1. **数据生命周期没有分层。** 全仓把「数据」当成一个整体（`allTables` 全删、`seed` 全清），但产品里其实有三类数据、三种生命周期：**权益**（`isPro`、`unlocked_routes` 购买记录）／**用户内容**（会话、日记、照片、日程、Cozy 进度）／**演示内容**（seed 铺的 16 条会话）。v2 只看到「wipe 会删用户内容」（A1-01），没看到「wipe 同时删权益」（A1-23），也没看到「演示内容和真实内容共表、无法区分」（A1-24）。这是本地单副本、无云端、无导入的架构下**最贵的一类问题**——删了就是永久没了。
2. **提醒只审了「什么时候重排」，没审「排了到底会不会响」。** A1-04/A3-schedule-01/02 把重排链路审得很细，但调度参数本身是 `AndroidScheduleMode.inexactAllowWhileIdle`、manifest 里没有任何精确闹钟权限（A2-16）——一个「到点提醒」功能建在不保证准点的闹钟上，且这个决定没有任何注释说明。同时 `cancel-all + 只排未来` 的重排方式会吞掉边界提醒（A3-schedule-11）。
3. **计时正确性被当成「口径」问题，其实是「时钟模型」问题。** A1-09/A3-focus-01/B2-02 都在讨论「这个数字该算多少」，但根因是引擎用 `delta` 累加、`_lastWall` 作为唯一时间锚点，而不是用墙钟对账（A3-focus-09）。口径统一之后，后台挂机、时钟回拨、进程被杀仍会漂移；只有不变式（`effective ≈ now - startedAt - pause - awayExcluded`）能兜住。

#### 0.5.3 本次修订清单

| 类型 | 编号 | 变动 | 依据（已核实的代码位置） |
|---|---|---|---|
| 修法修正 | A1-01 | `seedIfEmpty` 判据不完整（只查 2 表，`seed()` 删 16 表）；且 `seed()` 会把 `isPro` 写成 false、`unlocked_routes` 写成免费集 | `demo_seeder.dart:462-484`、`providers_io.dart:292` |
| 修法修正 | A1-03 | v2 方案 1（实例 `_tail`）无效（repo 多处 `new`）；方案 2（事务包裹）**成立**（v3 一度误判，回读 drift 源码后更正）；最终推荐字段级 UPDATE | `io_focus_store.dart:52`、`settlement_repository.dart:52`、`demo_seeder.dart:468`、drift 2.29.0 `helpers/engines.dart:200-240` |
| 降级 P2→P3 | A1-20 | 「旧通知无法取消 → 幽灵提醒」不成立：取消是按 payload 前缀枚举 pending 完成的，与 id 派生无关 | `notification_service_io.dart:183-191` |
| 新增 P1 | A1-23 | 权益（`isPro`/已购路线）被三条 wipe 路径清空，含「重置演示数据」 | 同上 + `io_focus_store.dart:443-446` |
| 新增 P2 | A1-24 | 演示数据进生产表，真实统计永久被 16 条假会话污染（A1-02 的深层问题） | `demo_seeder.dart:484-506` |
| 新增 P1 | A2-16 | 日程提醒用 inexact 闹钟，manifest 无精确闹钟权限，承诺的「到点」不成立 | `notification_service_io.dart:162`、`AndroidManifest.xml` |
| 新增 P1 | A3-schedule-11 | 重排先 cancel-all 再只排未来，触发点刚过的提醒被吞掉 | `notification_service_io.dart:139-146`、`plan_reminder_planner.dart:70` |
| 新增 P2 | A3-focus-09 | 计时缺墙钟不变式，建议 resume/restore 时对账（A3-focus-01 的根本修法） | `focus_timer_engine.dart:149-176` |
| 新增 P2 | A3-settings-05 | 导出无导入、无 `schemaVersion`、升级前无自动备份——「备份」承诺不成立 | `settings_view.dart:486-532`、`app_database.dart:187-191` |

#### 0.5.4 对 v2 方法的评价（哪些是对的，别改）

- **「每批同时产出『明确不用改』清单」是这份文档最有价值的设计。** 复核的 6 条新发现，没有一条推翻 v2 已确认的正确项（分层、结算原子性、CozyRoomRules 模式、时钟注入、迁移幂等全部经得起复核），说明那套清单是可信的——它把「值得保护的设计」和「待修的缺陷」分开了，这在动辄 100+ 条的审查里非常少见。
- **「行号无把握的标注待核实」的自律是对的**——本次抽查了 20 余处行号（含 v3 新增引用的全部行号），除 2 处偏移 1 行已就地修正外，其余准确。
- **不做「架构错了」的判断也是对的**：复核没有发现任何指向「四层分层不成立」的证据，新增的 6 条仍然全是局部疏漏与语义缺口。
- **但方法本身有一个可迁移的教训**：v3 在修 A1-03 时**自己也误判了一次**——凭「事务只保证原子性、不保证互斥」的一般印象，断言「事务包裹不能串行化」，回读 drift 2.29.0 的 `DelegatedDatabase._synchronized` 才发现 native 后端在事务期间会阻塞整个连接，v2 那条建议其实成立。**结论：涉及「框架在某条件下到底怎么执行」的判断，必须回源码，不能凭经验。** 这也是为什么本节的每条修正都带代码位置。

### 0.6 准确性审计（v4）：数字、因果链与修法

> 本节是对 v3 的**事实核验**，不是第三次观点复核。只回答三件事：这句话在代码里成立吗？这个数字对吗？这个修法是最优解吗？
> 方法：对 142 条中的 P0/P1 与全部带数字/「零引用」/「框架行为」的条目回源；数量类断言用脚本重算；框架行为回读依赖源码（drift 2.29.0、Flutter 3.50.2）。所有结论带 file:line。

#### 0.6.1 结论

- **2 条误判**（A3-party-05 结论完全相反；B2-04 的泄漏机制不成立）、**1 条因果链错**（A3-schedule-01）、**1 条影响不成立**（A3-store-01 的「覆盖单路线解锁」）、**约 25 处数字/计数/路径/措辞错误**。
- 最贵的错误是 **A1-02 的表格**：按 `demo_seeder.dart` 的 16 条 `_SessionSpec` 逐条重算，wugongshan 98 min / 9800 m、fuji 42 / 4200、xiangshan 120 / 12000、gedisi 490 / 49000，**总计 750 min / 75000 m（12.5 h / 75 km）**；v3 写的 640 min / 63500 m（10.58 h）三行皆错，且 640×100≠63500 本身自相矛盾。A1-02 的**结论仍成立**（gedisi 490 min/49 km 与 trek 10 km 物理矛盾；两套累计互相打脸），但所有引用这些数字的判断（包括 v3 写的档案页 10.6 h/63.5 km、成就 10 h）都要改。
- **v3 的「抽查 20 余处行号仅 2 处偏移」是真的，但它不覆盖表格与计数**。本次错误集中在「数量」与「框架语义」，不在行号——这恰好是抽查最难发现的两类。
- 修法层面：A1-02、A1-03、A3-focus-09、A3-schedule-11、A3-settings-05/R0、B3-03 六条的建议需要升级或收窄，见 §0.6.4。

#### 0.6.2 勘误表（v3 说法 → 实际）

| 编号 | v3 说法 | 实际（已回源） | 处理 |
|---|---|---|---|
| A1-02 | wugong 54 min/5400 m、fuji 21/2100、xiangshan 75/7500；总计 640 min/63500 m/10.58 h | 98/9800、42/4200、120/12000、490/49000；总计 **750 min/75000 m/12.5 h**（逐条 `_SessionSpec` 重算） | 改表与全部引用数字 |
| A1-22 | `schemaVersion=9，9 个迁移分支` | **8 个分支**（`from<2..from<9`；`app_database.dart:70,74,80,89,94,103,117,122`） | 改 |
| A1-24 | 4 条日记、46 km | **3 条日记**；trek 口径 36 km、session 口径 75 km | 改 |
| A2-01 | 「其余 16 个组件都走 tokens」「深色整体不可用」 | `core/widgets` 21 个文件，**10 个**直接 `context.tokens`；深色是白底黑字、可读但视觉断裂；`bottom_nav` 9 处硬编码 | 改措辞，不降级 |
| A2-04 | 13 子类、5 枚举值、18 中文串 | **16 个 `title` 实现、6 个枚举值、20 个中文字面量**（`overlay_controller.dart:24..216`） | 改 |
| A2-05 | 8 个分支有 key、7 个无 key | **7 有 key / 9 无 key**；4 个带参数无 key 的是 `CozyDiaryView`、`CozyChestRewardView`、`BookOverlay(encounter)`、`BaseModalOverlay(photo)` | 改清单 |
| A3-schedule-01 | 平台通道抛错 → `_tail` rejected → 提醒永久死 | 服务层 4 处 `on Object {}` **吞掉全部插件异常**（`notification_service_io.dart:96,130,168,178`）；`_tail` 仍可能被 planner/ref 异常毒化，但现实可抛点近乎为零 | 重写并降 P2 |
| A3-schedule-03 | 统计、首页完成态同步丢失 | 归档统计取自 `sessions`，**不受影响**；丢的是首页/日程完成态，且 `tagId`/`reminderMinutesBefore` 覆盖同样错位（`plan_item_split.dart:168-173`） | 改 |
| A3-schedule-11 | 「刚投递」的提醒被 cancel | `pendingNotificationRequests()` **不含已投递项**；被吞的是「已过期但尚未投递、仍在 pending」的 | 改措辞 |
| A3-focus-02 | 只有雪风/虫鸣时「永远」不 start | 仅当**本会话 backend 尚未 start** 时静音；已 start 过则 `setVolumes` 有效 | 改「永远」 |
| A3-focus-05 | 环境音不回来 | 自动音景下次 tick 会恢复；**仅手动混音**永久静音 | 改 |
| A3-focus-08 | `_countdown` 停在 0 | 停在 **1**（最后一步 `next<=0` 分支不 `setState`） | 改 |
| A3-focus-09 | 公式 `(now-startedAt)*speed`；「历史区间用当前倍速」 | 切倍速前控制器已 `tick` 固化（`focus_session_controller.dart:432-440`），**历史未错算**；公式在倍速变化时失效 | 重写公式 |
| A3-store-01 | 连点 `activateProDemo` 可覆盖单路线解锁 | 传入的是**全量目录 id 的超集**（`store_controller.dart:24-26`），不会丢；真实风险是无错误边界/防重入 + `delete-all` 窗口 | 删该影响 |
| A3-cozy-02/03 | `features/cozyroom/ui/scene/...` | `features/cozyroom/scene/iso_room_canvas.dart` | 改路径 |
| A3-cozy-05 | 三处默认值 0/1/1 | **两处字面量**（表 0 / 模型 1）+ 一处公共常量引用 | 改 |
| A3-cabin-01 | `_editingName` 永久卡死 | 停在编辑态、可关闭；**无取消、无反馈**；`_saving` 才是永久 busy | 改措辞 |
| A3-settings-01 | payload「十项」 | **9 项固定 + `appState` 条件项**；无 `planItems`/`planOccurrenceOverrides` | 改 |
| A3-onboard-01 | `hasSeenOnboarding=true` 唯一写入者；永久死锁 | 至少 3 处写 true（`providers_io:296`、`io_focus_store:445`、`demo_seeder:517/470`）；**仅当次会话死锁**，重启后新进程 seed 会写回 true（代价是 A1-01 清库） | 改 |
| A3-onboard-02 | `settings_view.dart:211-224` 是正确模板 | 该模板把 `unsupported` 判为「已开启」（枚举只有 `granted/denied/unsupported`），应三分支 | 改模板 |
| B2-01 | `StartButton.tsx:20-25` | 实际 `:13-16`；调用点 `app/app/routes/[id]/page.tsx:126` 无 `routeId` | 改行号 |
| B2-02 | 后台 away 永远 <60 s；离场 >2 min 蒸发 | Chrome 隐藏 tab 约 1 次/分，away≈60 s；`delta>120→0` 只吞「单次 >120 s」（睡眠/冻结） | 改措辞 |
| B2-05 | 3 份 geo 内联 | 手写 **2 份**（Focus3DMap/FocusMap）+ `lib/geo.ts` 1 份；`el/GLYPH` 4 份 | 统一口径 |
| B2-09 | 「复用 B2-09 里那个 client 重定向模式」 | 自我引用；范例是 `app/explore/page.tsx` | 改 |
| B3-03 | 四组常量双份；时长档位 Flutter 同名常量 | 只有 **100 m/min** 与 **9 通道**是双份；5 标签**已漂移**（Web `tag-create/tag-rest` vs 同步 JSON `tag-write/tag-explore`）；Flutter **无**时长档位常量（5–240 step 5 scrubber） | 改表 |
| §7.3 | 「P1：3 条」但只列 2 条 | 2 条（B2-02/B2-03），B3-03 可升 P1 | 改 |

#### 0.6.3 三条要撤销/重写的判断

**A3-party-05 不成立（撤销）**：`_CountdownOverlay` 返回的是 `ColoredBox`（`party_waiting_view.dart:756`），而 Flutter 的 `_RenderColoredBox` 以 `HitTestBehavior.opaque` 参与命中测试（`flutter/lib/src/widgets/basic.dart:8392`）。它在 `Stack` 中位于按钮之上，命中即终止，**底层按钮不可点**——与文档结论相反，反而与 A3-focus-08「黑层盖住关闭按钮」互相印证。删条目，不修。

**B2-04 的泄漏机制不成立（P2→P3，仅保留防御性写法）**：三个组件都在 `await import` / `await fetch` 之后、`new Map` 之前检查 `cancelled`，且**检查与构造之间没有 await**（`Focus3DMap.tsx:108-126`、`ExploreShell.tsx:242-251`、`RouteMiniMap.tsx:56-65`）。卸载发生在 await 期间时，`cancelled` 已为 true，直接 return；发生在构造之后时，cleanup 拿到的是已赋值的局部 `map`。JS 单线程保证两者不可能交错，因此 StrictMode「必现泄漏」无依据。保留 `const m = map ?? mapRef.current` 的防御写法即可，标 P3；R6 的「StrictMode 无 WebGL 泄漏」验证项应改为「无重复 canvas/监听器堆积」，不要把它当已证缺陷。

**A3-schedule-01 因果链错（P1→P2，改写为可观测性）**：`IoNotificationService.schedulePlanReminders` 从 `_cancelScheduled` 到 `zonedSchedule` 整段包在 `try { ... } on Object { }` 里（`notification_service_io.dart:136-171`），`initialize()` 也全包（`:78-100`）。插件异常**不会**冒泡到 `_tail`，所以「一次插件异常 → 链 rejected → 所有提醒静默死亡」不成立。`_tail` 仍应加 `catchError` 作防御（planner/ref 异常在未来仍可能发生），但真正的问题是：**权限被拒、调度失败、插件缺失在用户侧与开发侧都没有任何信号**（四处 `on Object {}` 连 `debugPrint` 都没有）。这条应改写成「提醒链路全静默失败，无可观测性」，P2；这比原描述更值得修。

#### 0.6.4 六条修法升级

1. **A1-02：不要只「由 session 反算 trek」，要把 trek 聚合降级为可重建缓存。** 现方案会把 gedisi 的 490 min 反算成 49 km，等于把错误从「两套数字」变成「一套更大的错数字」。正确做法：`treks` 只持久化**路线状态**（status、startedAt、hitMilestones、finishedAt），`walkedMeters`/`focusSecondsTotal`/`distractionCount` 由 sessions 派生（或写成缓存列 + `rebuildTrekAggregates()` 在启动/迁移/测试中重建）。这样 A1-02、A1-24、A3-cabin-03、A3-party-03 四条的「两套口径」从根上消失。断言也要改：`walkedMeters == min(route.totalMeters, Σ session.metersEarned)` 在当前 seed 上就能通过（除了 gedisi），抓不到真问题；应断言**每个 session 的 metersEarned 也受 route.totalMeters 约束**，或直接断言「聚合 == 派生」。
2. **A1-03：字段级 diff 仍不是最优；热路径用意图化 setter，复合更新才用事务。** diff 方案每次都要 `get()`（全行读 + 列反序列化），5 s 一次的 `saveSnapshot` 白读一次；且同字段并发仍会丢。更好的是把 `AppStateRepository` 的 API 改成**意图化字段更新**：`setPlanStarted(itemId, date)`、`saveSnapshot(json)`、`setPro(bool)`、`setLastDeparturePrefs(...)`，每个方法直接 `UPDATE app_state SET col = ?`，零读、零 diff 维护、跨实例/isolate 天然成立。只有 streak 这种「读-算-写多列」的复合更新才需要事务或 diff。v3 的「短期事务止血」仍可作过渡，但不要把它当终点。
3. **A3-focus-09：公式要按「区间」写，不能按「当前倍速 × 总时长」。** 会话中 1×↔60× 可切（`focus_session_controller.dart:432-440`），任何 `(now-startedAt)*speed` 的公式都会在切换点算错。正确模型是**分段累计 + 单调锚点**：`effective = Σ (segmentEnd - segmentStart) × multiplier_i - pauseSeconds - awayExcluded`；切倍速时先 `tick` 固化上一段（现有代码已这么做），并把 `(fromSeconds, multiplier)` 或「已固化秒数 + 新段起点」持久化。进程被杀后的恢复用「上次检查点 + `min(now - checkpoint, cap)`」并记一条异常，不要用 `startedAt` 反推。另：A3-focus-01 的「无条件 onLeave」在生命周期回调正常触发时**已经能修掉后台全额计入**（`onReturn` 会重置 `_lastWall`），不要为了推不变式而否定它；不变式解决的是时钟回拨、进程死亡、倍速切换这三类它修不了的情况。
4. **A3-schedule-11：宽限期要落在 planner，且要「立即补发」。** 只在 IO 层保留一条已过期的 `zonedSchedule`，planner 的 `!trigger.isAfter(now)` 仍会把它过滤掉；且依赖 inexact 闹钟「立即投递」不可靠。正确做法：planner 接收 `now` 与一个 `grace`，对 `now-grace < trigger <= now` 的请求标记 `deliverNow`，IO 层用 `show()` 立即发；`> now` 的正常排。宽限期默认 60 s，与 A3-schedule-02 的「专注结束补发」分开处理（后者要 clamp 到专注结束时刻，不能靠 60 s 覆盖）。
5. **A3-settings-05 / R0：迁移前备份是必要不充分；加「启动日快照 + 完整性检查 + 破坏性操作前快照」。** 单副本、无云端、无导入的架构下，运行时 SQLite 损坏、`clearAllData` 误触、迁移失败三者都会造成不可恢复。建议 `R0` 扩成：① `onUpgrade` 前复制 `focustrail.v{from}.bak`；② 启动时若当天无快照，复制 `focustrail.YYYYMMDD.bak` 并保留 3 份；③ 启动时 `PRAGMA quick_check`，失败则提示并保留原库；④ `clearAllData` / `resetDemoData` 前先快照。总成本 ~40 行，仍远低于任何一次数据丢失的代价。
6. **B3-03：收窄到「两个常量 + 一组标签」，并把标签漂移当既成事实。** 100 m/min 与 9 通道确实是双份；5 标签**已经漂移**（Web `tag-create/tag-rest`，同步 JSON `tag-write/tag-explore`，且 `tag-study/tag-read` 名称不同），不是「未来会漂移」；时长档位不是同一契约（Web 固定档位 `[15,25,45,60,90]`，Flutter 是 5–240 step 5 的 scrubber），不要并入同步链，除非产品先统一交互。标签应从 `encounters.json` 的 `focusTags` 派生（它已在同步链内），而不是再建一份 `focus-constants.json`。

#### 0.6.5 新增漏判（4 条，已并入跟踪表）

##### [A1-25][P1][lib/data/database/app_database.dart:103-110] schema v7 升级直接丢弃旧课表，无数据迁移

- **现象**：`from < 7` 分支 `DROP TABLE IF EXISTS plan_blocks` + `DROP TABLE IF EXISTS plan_occurrence_overrides`，随后只 `m.createTable(planItems)` / `createTable(planOccurrenceOverrides)`；注释明写「无兼容重建：旧课表结构与字段直接丢弃」。
- **影响**：任何 schema ≤6 的安装（测试包、早期用户）升级到 v7+，全部日程条目与 override 永久丢失。它发生在**升级**而非用户操作，用户不会预期，也没有确认；叠加「无备份」（R0 未实现）即不可恢复。与 A1-23 同属「数据生命周期」主题，但触发点更隐蔽。
- **建议**：① 若 1.0 前确无外部用户，把这条写进 release note，并加「升级前快照 + 一次性提示」；② 若已有用户，补 v6→v7 映射（`plan_blocks` 的 weekday/start/end/kind → `plan_items` 的规则字段），无法映射的字段降级而不是整表丢弃；③ R0 必须先落。
- **验证**：造一个 v6 库（3 条 plan_blocks + 2 条 override）→ 打开 v9 → 3 条仍在（或至少 `.bak` 存在且可回退）。

##### [A3-focus-10][P2] 60× 演示倍速在生产可达，并全额计入统计/成就/连续天数

- **现象**：`departure_config_sheet.dart:550-596` 的「开发者选项」无 `kDebugMode` 门控，`_SpeedRow` 提供 1×/60×；专注页顶部还有「Demo 倍速」胶囊（`focus_session_view.dart:636`，ARB 明写「1 秒等于 1 分钟」）。`focus_timer_engine.dart:164` 把 `delta × speedMultiplier` 累进 `effectiveSeconds`；结算只传放大后的 `effectiveSeconds`（`focus_session_controller.dart:522-536`），全仓没有 `isDemo` 标记或下游过滤。
- **影响**：1 分钟真实专注 = 60 分钟记录；可快速刷满路线、成就、`streakDays`，并写入与真实数据无法区分的 `sessions`/`treks`。与 A1-24 的「seed 假数据」叠加，用户看到的「自己的历史」同时被两类演示数据塑形。
- **建议**：① release flavor 用 `kReleaseMode` 门控整个开发者选项（Web 端同理，`toggleSpeed` 也应只在 demo 构建出现）；② 若要保留演示，给 `FocusSession` 加 `isDemo`，成就/streak/统计默认排除，列表标「演示」；③ 演示会话不写 `treks` 聚合。
- **验证**：release 包中开发者选项与倍速胶囊不可见；60× 会话结算后成就/streak 不变。

##### [A3-schedule-12][P2] 提醒只排 7 天，未处理 iOS 64 条上限与时区变化

- **现象**：`plan_reminder_planner.dart:20` `days = 7`；coordinator 只在数据变化/启动时重排（`plan_reminder_coordinator.dart:27-33`）；`zonedSchedule` 生成多少排多少，无平台上限截断；无时区变化监听/重算。
- **影响**：① 用户 8 天不打开 App，第 8 天起的提醒不存在；② iOS 的 pending 本地通知上限为 64 条，多日程用户（如 10 条/天 × 7 天 = 70）会静默丢掉较远的提醒；③ 跨时区后提醒按旧绝对时刻触发，本地时间偏移。
- **建议**：① 排程前按「最近的 N 条」截断到平台上限（iOS 64 / Android 500），优先保留最近的；② 启动时比较 `tz.local` 与上次记录，变化则全量重排；③ 窗口改为「30 天或上限条数」，设置页文案说明「长期未打开可能漏提醒」。
- **验证**：造 10 条/天 × 7 天，iOS 模拟器查 `pendingNotificationRequests().length` 与最近的 64 条；改系统时区后重开 App，提醒本地时间正确。

##### [B1-05][P2] 埋点已上线并记录 path/UTM/UA/country，隐私政策仍写「上线后可能」

- **现象**：`functions/api/track.js:5-14` 把 `...data`（含 `path`、UTM、event）+ `cf.country`/`cf.colo`/`user-agent` 写入 Workers Logs；`lib/analytics.ts:75-95` 已被 `DownloadButton`、`FocusFlow`、`SettlementView` 实际调用；`app/privacy/page.tsx:25-29` 仍写「上线后可能使用…仅记录页面访问与下载按钮点击等聚合事件」，未提 UA/国家/path，也没有退出方式与保留期。
- **影响**：合规与信任风险（尤其 EU/UK 访客）；「聚合事件」的表述与实际逐条日志（含 UA/国家）不符。另：`web/public/_headers` 不存在，缺 CSP/Referrer-Policy/X-Content-Type-Options，与「安全面干净」的结论不匹配。
- **建议**：① 隐私政策改为「已启用」，列明字段、目的、保留期与访问方；② 提供 `localStorage` 级别的退出开关，`track()` 早退；③ 或去掉 UA/country，只留 event/ts/path 的聚合；④ 补 `_headers`（CSP 至少允许 `self` + `tiles.openfreemap.org` + `s3.amazonaws.com` + `commons.wikimedia.org` + `images.pexels.com`）。
- **验证**：关闭开关后无 POST；隐私页字段与 `track.js` 一致；`curl -I` 能看到安全头。

#### 0.6.6 第一性原理：还没考虑周到的六件事

1. **派生值应可重建，而不是「两份事实对账」。** `treks` 聚合、`streakDays`、成就进度、party 里程都是 `sessions` 的派生。当前架构把派生值也持久化，于是每个写路径都要维护两份，必然出现 A1-02/A3-cabin-03/A3-party-03 这类「同一事实两个数字」。专家的做法是先画「源 → 派生」图，派生值只做缓存，并提供 `rebuildDerived()`；测试里随机改源、重建、断言派生一致。这比逐条对账便宜，也更彻底。
2. **计时要用单调时钟 + 检查点，不是墙钟反推。** `DateTime.now()` 可被用户改、可被 NTP 跳变；`Stopwatch` 不受影响，但不能跨进程。正确组合是「进程内 `Stopwatch` + 持久化 `elapsedAtCheckpoint` + 恢复时 `min(wallDelta, cap)` 并记录异常」。A3-focus-09 的不变式是方向，但公式必须按区间写，且要承认「进程死亡后无法精确恢复」——这时应保守（少算）而不是多算。
3. **提醒要区分「意图」与「投递」。** 现在把「重排」当成「送达」：planner 产出意图，IO 直接排，失败静默。专家会持久化 desired reminders，投递层只做 reconcile；把权限、平台限额（iOS 64）、时区、重启、Doze 都当 reconcile 的输入，并记录「上次成功排程时间/条数」。没有这一步，「提醒偶尔不响」永远无法归因。
4. **发布门禁：demo 能力必须 build-flavor 门控，不能靠文案。** 60× 倍速、假分享/二维码、免费 Pro、seed 假数据、`resetDemoData` 都是 demo 期能力；它们现在与生产代码同包，只靠「Demo」字样区分。专家会做 `demo` / `prod` flavor（或 `kReleaseMode` 门控 + 独立入口），并在 CI 里断言 release 包不含这些入口。否则「演示很顺，上线全是洞」。
5. **可观测性是本地优先应用的基础设施，不是可选。** 全仓至少 6 处 `catch { /* 静默 */ }`（通知 4 处、快照写、音频），一旦用户报「提醒不响/音频没声/结算失败」，没有任何本地证据。加一个 30 行的环形日志（时间、模块、错误、最近一次状态）+ 设置页「导出诊断」，比逐条猜 bug 便宜得多。A4-07 的「不修」应改为「P3：加最小错误钩子」。
6. **数据耐久性要覆盖「运行时」而不只是「迁移时」。** R0 只保单次迁移；SQLite 损坏、磁盘满、`clearAllData` 误触、进程在写事务中被杀，都不在覆盖内。单副本 + 无云端的架构，至少需要「每日启动快照 + `quick_check` + 破坏性操作前快照」。这三件事合起来 ~40 行，是这份文档里性价比最高的防御。

#### 0.6.7 方法教训（写给下一次审查）

- **数量/表格必须程序化重算。** A1-02 的 16 条 spec 用 10 行脚本就能验；本次三行数字错、总计错、行内乘法自相矛盾，都是「手抄汇总」的典型产物。
- **框架行为必须回源码。** 本次三条误判（drift 事务、`ColoredBox` 命中测试、StrictMode 泄漏）全部是「凭直觉判断框架行为」。drift 的 `_synchronized`/`_waitingChildExecutors`、Flutter 的 `_RenderColoredBox`、React 的 effect 清理时序，都能在依赖源码里 2 分钟确认。
- **「零引用/零消费」必须限定搜索根，并把 dev/tool/integration_test 计入。** A1-07/A1-08 的做法是对的（全仓 grep），但 A2-04 把「18 条 i18n-ignore 注释」当成了「18 个中文串」——这是把注释数量当代码数量。
- **每条 finding 建议标证据等级**：E1 直读代码、E2 基于代码的推断、E3 未核实。v3 的「待核实」只覆盖了少数条目，读者无法区分「已证」与「听起来对」。本次勘误的 25 处里，至少 6 处是 E2 被写成了 E1。
- **结论**：v3 的「对抗性复核」方向正确，但复核本身也要遵守同样的证据标准；否则会出现「修正的修正是错的」这种更贵的错误。



## 1. 批次 A1：domain + data

**范围**：`lib/domain/`（38 个模型 + 24 个服务 + 3 个目录常量）、`lib/data/`（16 张表 + 13 个仓库 + 6 个 store + 2 个 seeder + content 合并层），约 5.0k 行手写代码（不含 `app_database.g.dart` 的 13.2k 生成代码）。

**方法**：先读数据契约（表结构 → 仓库映射 → store 门面 → provider 派生），再沿「一次结算」「一次日程展开」「一次标签删除」「一次清空数据」四条链路做纵向对账，最后做跨文件重复实现扫描。

> v4 新增的 A1-25（schema v7 丢弃旧课表）见 §0.6.5；A1-02 的数字已在正文勘误，原表不再保留。

### 1.1 问题发现

#### [A1-01][P0][lib/data/providers_io.dart:292 / lib/data/seed/demo_seeder.dart:461] 走完引导会清空全部用户数据

- **现象**：`onboardingSeedProvider` 在引导完成时调用 `DemoSeeder.seed()`，而 `seed()` 的第一件事是 `for (table in allTables) delete(table)`——把 16 张表全部清空后写入演示数据。设置页「重播引导」只把 `hasSeenOnboarding` 置回 false，不做任何保护。
- **本质原因**：`seed()` 一个函数承担了两种语义——「首启铺底」和「重置演示」，但两者对已有数据的态度相反。`resetDemoData()` 需要 wipe，首启不需要，实现上却复用了同一入口，且首启路径没有「仅空库」前置判断。
- **影响**：可稳定复现的数据丢失路径 —— 设置 →「重播引导」（此时 `hasSeenOnboarding=false`）→ 杀掉 App / 系统回收 → 重新进入 → 引导页走完 → `FutureProvider` 重新构建（进程已换，缓存失效）→ `seed()` 清空真实会话、日记、照片、日程、CozyRoom 全部数据，换成 demo。用户没有任何确认提示。首启路径正常（库本来就是空的），所以测试与走查都不会暴露。
- **建议**：拆成语义明确的两个入口，首启用 `seedIfEmpty`，重置继续用 `seed`。**但 `seedIfEmpty` 的判据与 `seed()` 的 wipe 范围都要改，见下方「复核补正」。**

改前（`providers_io.dart`）：

```dart
final FutureProvider<void> onboardingSeedProvider = FutureProvider<void>((ref) async {
  final DemoSeeder seeder = await ref.watch(demoSeederProvider.future);
  await seeder.seed(now: DateTime.now(), hasSeenOnboarding: true);
});
```

改后：

```dart
final FutureProvider<void> onboardingSeedProvider = FutureProvider<void>((ref) async {
  final DemoSeeder seeder = await ref.watch(demoSeederProvider.future);
  // 首启只铺底，不覆盖已有数据：重播引导后杀进程再进来是真实数据。
  await seeder.seedIfEmpty(now: DateTime.now(), hasSeenOnboarding: true);
});
```

改前（`demo_seeder.dart`，新增方法，`seed()` 本身不动）：

```dart
// 新增
Future<SeedSummary?> seedIfEmpty({
  required DateTime now,
  bool hasSeenOnboarding = false,
}) async {
  final bool hasTreks = (await _db.select(_db.treks).limit(1).get()).isNotEmpty;
  final bool hasSessions =
      (await _db.select(_db.focusSessions).limit(1).get()).isNotEmpty;
  if (hasTreks || hasSessions) {
    await AppStateRepository(_db).setHasSeenOnboarding(hasSeenOnboarding);
    return null;
  }
  return seed(now: now, hasSeenOnboarding: hasSeenOnboarding);
}
```

> 附带收益：`seed()` 里 `delete` + 重新 `insert` 的 16 表遍历在首启时是纯浪费，`seedIfEmpty` 可以省掉。

> **复核补正（v3）：上面这个修法不完整，照抄会留下两条数据丢失路径。**
>
> 1. **判据只看两张表，`seed()` 删的是 16 张表。** `seedIfEmpty` 用「有没有 trek / session」判断「是不是首启」，但用户完全可能只用了日程（建了几十条课表）、日记、Cozy 房间，一次专注都没结算过——此时两张表都是空的，`seedIfEmpty` 判定「空库」，进 `seed()` 把 16 张表全删。**这比原 bug 更隐蔽：A1-01 至少要求「走完引导 + 杀进程」，这条只要「没结算过会话」就成立。**
> 2. **`seed()` 会把权益一起写成默认值。** `demo_seeder.dart:468-478` 写的是 `AppStateData(isPro: false, ...)`，`:484` 写 `replaceRouteIds(freeRouteIds)`。也就是说**任何一次 wipe 都会把 Pro 标记和已购路线清掉**——这不只是 A1-01 的连带伤害，`resetDemoData()`（设置页「重置演示数据」，一个正常功能）本身就在做这件事。权益问题单独立为 **A1-23**。
>
> **正确判据不是「表里有没有数据」，而是「这个安装有没有初始化过」。** 空库 ≠ 首启：用户清空过数据、只用了非结算类功能，都会让「空」与「首启」脱钩。建议二选一：
>
> - **推荐：持久化一个安装级标记。** 在 `app_state` 加 `seededAtIso`（或 `installId`），`seedIfEmpty` 判据改成 `seededAt == null`；`clearAllData()` 也写这个标记（清空是用户的显式选择，不该被当成首启）。这样「是否首启」由写入侧决定，不依赖对业务表的推断。
> - **次选：判「全部用户表都空」。** 用 `_db.allTables` 逐表 `limit(1)`（16 次查询，首启一次可忽略），任一非空即跳过。这修掉了上面第 1 条，但仍修不了第 2 条，且新增一张表就多一个漏判点。
>
> 另外：`seed()` 本身也需要把「权益」与「演示内容」分开处理（见 A1-23），否则 `resetDemoData` 仍然是个会删 Pro 的按钮。

---

#### [A1-02][P1][lib/data/seed/demo_seeder.dart:80-348] 演示数据的 trek 聚合与 session 明细不自洽，导致两套「累计」互相打脸

- **现象**：seed 里的 `Trek` 聚合值是手写的，`FocusSession` 列表也是手写的，两者没有对账关系：

| 路线 | trek.walkedMeters | trek.focusSecondsTotal | 该路线 session 合计 | session 折合里程 |
|---|---|---|---|---|
| wugongshan-classic | 9800 | 5880（98 min） | 3 条 / 98 min | 9800 m |
| fuji-yoshida | 4200 | 2520（42 min） | 1 条 / 42 min | 4200 m |
| xiangshan-loop | 12000 | 7200（120 min） | 2 条 / 120 min | 12000 m |
| gedisi-canyon | 10000 | 6000（100 min） | **10 条 / 490 min** | **49000 m** |
| **合计** | **36000 m** | **21600 s = 6.00 h** | **16 条 / 750 min** | **75000 m = 12.5 h** |

> v4 勘误：上表三行与总计已按 `demo_seeder.dart` 的 16 条 `_SessionSpec` 重算。wugong/fuji/xiangshan 的 session 合计与 trek 严格相等，只有 gedisi 一条不自洽（490 min/49 km vs trek 100 min/10 km）。v3 的 54/21/75 min、5400/2100/7500 m、640 min/63500 m 均为手抄错误。

  gedisi-canyon 官方里程 10 km，却被记录了 49 km 的专注里程——物理上不可能。
- **本质原因**：`treks` 与 `sessions` 是两份独立的「事实」，产品里也确实是双源：`totalFocusSecondsProvider` / `totalWalkedMetersProvider`（`app/derived_providers.dart:28,35`）读 **trek 聚合**，`ArchiveAnalytics` / `todayMinutesProvider` 读 **session 明细**。seed 只保证了 trek 内部自洽（min × 100 = meters），没有保证与 session 一致。
- **影响**：用户可见的直接矛盾——基地「累计统计」弹窗（`features/cabin/ui/modals/base_stats_modal.dart:53`）显示 **6.0 h / 36 km**，档案统计页显示 **12.5 h / 75 km**；成就「专注十小时」（`ach-ten-hours`，目标 10 h）按 trek 算是 6 h → **未解锁**，按 session 算已 12.5 h → 用户会认为成就算错了。这类矛盾在走查时最容易被误判成「统计 bug」，而真实原因是种子数据。
- **建议**：**不建议只做「由 session 反算 trek」**——那会把 gedisi 的 490 min 反算成 49 km，把错误从「两套数字」变成「一套更大的错数字」。改法见 §0.6.4-1：treks 只持久化路线状态，聚合列降级为可重建缓存（或直接由 sessions 派生），并加 `rebuildTrekAggregates()`。若暂不重构，至少把 seed 的 16 条 session 裁剪到路线总里程内，并让 trek 聚合由 session 反算。
  断言也要改：`walkedMeters == min(route.totalMeters, Σ metersEarned)` 在当前 seed 上除 gedisi 外都成立，抓不到真问题；应断言「每个 session 的 metersEarned 受 route.totalMeters 约束」或「聚合 == 派生」。

---

#### [A1-03][P1][lib/data/repositories/app_state_repository.dart:31] 单行状态 `update()` 是读-改-写，无串行化，存在丢失更新

- **现象**：`update(transform)` = `get()` → `transform` → `save(整个 Companion)`。`app_state` 只有一行，但被 6 个互不相关的功能并发写：`saveSnapshot`（专注中每 5 s）、`clearSnapshot`、`markPlanStarted`（日程出发）、`setPro`、`setHasSeenOnboarding`、`setLastDeparturePrefs`，以及结算事务内的 streak 更新。
- **本质原因**：把「一行的整表覆盖」当成了字段级更新。`_toCompanion` 会写全部列，因此任何两次 `update` 交错，后写者会用它读到的旧快照覆盖前者的改动。
- **影响**：具体可复现的组合——专注中第 N 次快照写入（读到 `planStarted={}`）与用户同时点日程「出发」（写入 `{itemA: today}`）交错 → `planStarted` 被覆盖回空 → 该日程当天再次弹出到点提醒。同理 `lastTagId`/`lastTimerMode` 也可能被快照写回旧值（表现为「上次选的标签莫名变回去」）。发生窗口是毫秒级，但不是不可能，且失败静默。
- **建议（v3 已修正，并附一次自我更正）**：
  - ❌ **v2 方案 1「仓库层 `_tail` 队列」无效。** `AppStateRepository` 不是单例：`io_focus_store.dart:52` 的 `AppStateRepository get _appState => AppStateRepository(_db)` **每次访问都 new 一个**，`settlement_repository.dart:52`、`demo_seeder.dart:468` 也各自 new。队列挂在实例上，等于「每个调用方自己排自己的队」——恰恰是并发写最需要串行的那几个点（快照写 vs 结算写 vs 引导写）完全不受保护。要这么做，队列必须挂在 `AppDatabase` 上（一个 DB 一个队列）或把 repo 收成单例。
  - ✅ **v2 方案 2「放进 drift transaction 内读+写」成立**（此条 v3 一度误判为不成立，回读 drift 2.29.0 源码后更正）。`DelegatedDatabase._synchronized` 在 `_waitingChildExecutors > 0` 时走同一把 `Lock`；事务在 `ensureOpen` 里 `_waitingChildExecutors++` 并**在锁内 `await _done.future` 直到事务结束**，因此事务期间主连接上的其他语句全部排队——两个 `update()` 各自开事务时无法交错。代价是「事务期间整库阻塞」+ 每次 `update` 一次 `BEGIN/COMMIT`（快照每 5s 一次，尚可接受），且前提是所有调用方共用同一个 `AppDatabase`（当前成立）。
  - ✅✅ **仍推荐字段级 UPDATE，因为它比方案 2 更省且不阻塞。** `save()` 用 `write(_toCompanion(state))` 写全部列才是丢失更新的根因；把 `update(transform)` 改成「先 `get()`，再对 diff 出变化的列放进 `AppStateCompanion`」，SQL 层就是 `UPDATE app_state SET plan_started = ? WHERE id = 1`——不同字段的并发写在数据库层面天然不冲突，**不需要事务、不阻塞查询、跨实例跨 isolate 都成立**。代价是维护一份字段 diff（`AppStateData` 有 `==`，逐字段比即可，约 20 行）。
  - 结论：**短期用方案 2（事务包裹）先止血，成本 3 行；A2 统一治理时换字段级 diff。** 两者不冲突，diff 版上线后事务包裹可以去掉。
  - **v4 进一步**：字段级 diff 仍要每次 `get()`（全行读），对 5 s 一次的 `saveSnapshot` 是多余开销；最终形态建议改为**意图化字段 setter**（`saveSnapshot(json)`、`setPlanStarted(...)`、`setPro(...)` 各自直接 `UPDATE` 指定列），零读、零 diff 维护、同字段并发也不会互相覆盖。只有 streak 这类「读-算-写多列」才保留事务。见 §0.6.4-2。


```dart
// 方向示意：只写变化列（不是最终实现）
Future<AppStateData> update(AppStateData Function(AppStateData) transform) async {
  final AppStateData before = await get();
  final AppStateData after = transform(before);
  final AppStateCompanion delta = _diffCompanion(before, after); // 只含变化的列
  await (_db.update(_db.appState)..where((t) => t.id.equals(1))).write(delta);
  return after;
}
```

---

#### [A1-04][P1][lib/app/plan_reminder_coordinator.dart:31 / lib/data/store/io_focus_store.dart:148] 专注期间每 5 秒触发一次「取消并重排全部提醒」

- **现象**：`PlanReminderCoordinator.build()` 里 `ref.listen(appStateProvider, (_, _) => _reschedule())`；而专注计时器每 5 个有效秒就 `saveSnapshot()`（`focus_timer_engine.dart:337` 的 `shouldSaveSnapshot`），每次都改 `active_focus_snapshot`（含 `savedAtMs`，值必然变化），于是 `appStateProvider` 必然 emit。
- **本质原因**：`ref.listen` 监听的是整行状态，没有按字段 `select`；而快照是高频写、提醒只关心 `planStarted` / `activeFocusSnapshot != null` 这类低频语义。
- **影响**：一次 25 分钟专注会产生约 300 次「取消全部待发通知 + 重新规划 7 天 × N 条目 + 重新 schedule」；且 `PlanReminderPlanner.build` 在 `inFocus` 时返回空列表，即这 300 次里每一次都会把其他日程的提醒全部取消掉。表现为耗电、通知抖动，以及专注结束瞬间的通知重排卡顿。
- **建议**：把监听收窄成两个字段级监听：

```dart
ref.listen(appStateProvider.select((v) => v.valueOrNull?.planStarted), (_, _) => _reschedule());
ref.listen(appStateProvider.select((v) => v.valueOrNull?.activeFocusSnapshot != null), (_, _) => _reschedule());
```
  `Map` 字段用 `deepMapEquals` 比较（模型已实现 `==`，`select` 比较可直接生效）。

---

#### [A1-05][P1][lib/data/seed/demo_seeder.dart:484 / lib/data/providers_web.dart:142 / lib/domain/services/focus_store.dart:104] `unlocked_routes` 语义三分裂，`restorePurchases()` 返回 33

- **现象**：同一张表有三套语义：
  1. 接口契约（`focus_store.dart:104`）写明「已解锁的**付费**路线 id（免费路线不在其中，与 Web 一致）」；
  2. IO 的 seed 却执行 `UnlockRepository.replaceRouteIds(freeRouteIds)`，把 **33 条免费路线**写进了表；
  3. Web 的 `unlockedRouteIdsProvider` 反而是把免费路线与购买集合**在 provider 层合并**，表里只存购买。
- **本质原因**：没有明确「谁负责合并免费路线」。IO 选择在写入侧合并，Web 选择在读取侧合并，契约文本又要求两边都不合并。
- **影响**：`IoFocusStore.restorePurchases()` 返回 `getRouteIds().length` = **33**（用户一条都没买），设置页弹「已验证 33 条已解锁路线权益」（`app_l10n` `settingsRestoreDone`）。`activateProDemo` 同理把免费路线一起写进去，让「已购买」与「免费」永久不可区分，未来接真 IAP 时无法迁移。
- **建议**：统一到「表只存付费解锁」：seed 改为写空集（免费路线由 `RouteAccess.isUnlocked` 的 `priceType == free` 分支覆盖，本来就不需要落库），`activateProDemo` 只写 `priceType != free` 的 id，Web provider 的合并逻辑上移为共享函数（见 A1-07 的统一口径）。

---

#### [A1-06][P2][lib/domain/models/enums.dart:390] 读取路径对枚举做 fail-fast 解析，一行脏数据会让整张列表不可用

- **现象**：`_byWire` 找不到匹配就 `throw FormatException`；仓库映射层直接调用它（`session_repository.dart:73` 的 `ConvertRate.fromWire`、`:78` 的 `TimerMode.fromWire`、`trek_repository.dart:104` 的 `TrekStatus.fromWire`、`settings_repository.dart:29` 的 `AppThemeMode.fromWire` 等）。对比 `TagColorKey.fromWire` 是宽容实现（未知值回落 `obsidian`）。
- **本质原因**：把「写入校验」和「读取容错」用了同一个严格解析函数。数据库是外部输入（历史版本、手工改库、未来降级），读取路径不应假设值一定合法。
- **影响**：`SessionRepository.watchAll()` 的 `.map(_toModels)` 里任意一行抛错，整个 `StreamProvider` 进入 `AsyncError`，`sessionsProvider.valueOrNull` 变 null → 档案页、今日分钟、成就全部退化为 0/空态，且**没有错误提示**。概率低（当前所有写入都来自枚举），但一旦发生就是「历史数据全没了」的观感。
- **建议**：给 `WireEnum` 加 `fromWireOrNull`，仓库映射层用宽容版本 + 记录一次诊断日志；严格版本只保留给 `fromJson`（内容资产校验）和写入断言。

---

#### [A1-07][P2][lib/domain/services/analytics_engine.dart（602 行，生产零引用）] 两套统计引擎并存且口径不同

- **现象**：`AnalyticsEngine` 在 `lib/` 内**没有任何实例化**（全仓仅 `test/domain/analytics_summary_test.dart`、`test/domain/golden_parity_test.dart` 引用），实际生产链路全部走 `ArchiveAnalytics`（`archive_controller.dart:81`、`archive_view.dart:36`、`archive_records_sheet.dart:29`）。两者同名不同义：

| 维度 | AnalyticsEngine | ArchiveAnalytics |
|---|---|---|
| `day` 范围 | 近 14 天 | 仅今天 |
| `week` 范围 | 近 56 天 | 本周一至今天 |
| `purityPct`（无分心率） | 无数据时 100 | 无数据时 null |
| `avgDailyMin` 分母 | `min(spanDays, activeDays)` | `activeDays` |
| 24 小时归属 | `startedAt` | `endedAt`（`sessionTime`） |
| 热力图对齐 | 对齐到本周周六 | 对齐到本周周一 |
| 热力图分钟来源 | `max(session 派生, 外部传入 dailyMinutesByDate)` | 仅 session 派生 |

- **本质原因**：Web → Flutter 迁移期的「对拍参照物」被留在了 `lib/` 里，测试仍依赖它，于是既不敢删也无人用。
- **影响**：① 602 行 + 2 个测试文件长期维护成本；② 最危险的是热力图的 `max()` 合并（`:267-273`）——它把「trek 派生的每日分钟」和「session 派生的每日分钟」取较大值，正是 A1-02 双源问题的症状式补丁，任何人读到这里都会误以为线上在用。③ `dailyMinutesByDate` 参数是为这个补丁存在的，删掉它才能让「每日分钟只有 session 一个来源」成立。
- **建议**：**归档而非直接删**——把 `analytics_engine.dart` 与两个测试一起移到 `test/fixtures/`（或 `lib/dev/`，仓库已有 `lib/dev/`），文件头注明「Web 对拍参照物，非运行时」。这样既保留 parity 价值，又让 `lib/domain/services` 只留下唯一事实源。等 B 批次确认 Web 侧统计不再演进后，再连测试一起删。

---

#### [A1-08][P2] 三处死代码：两个功能完全相同的派生 Provider + 一组过期常量

- **`lib/app/focus_metrics.dart`（整文件）**：`dailyFocusMinutesProvider` 与 `derived_providers.dart:42` 的 `dailyMinutesByDateProvider` 实现完全相同（同一句 `TrekProgressEngine().deriveDailyMinutes(sessions)`），且**两者全仓零消费**（`lib/` 与 `test/` 均无引用）。两个名字、一份逻辑、零使用。
- **`lib/domain/models/catalog.dart:136-142`**：`expectedRoutes = 10` / `expectedEncounters = 29` / `expectedBuiltInTags = 5` / `expectedNarrativesPerRoute = 4` / `expectedLandmarks = 21` / `expectedPresets = 6` / `expectedAchievements = 6`，7 个常量全部零引用，且数值已过期：实际 `routes.json` 有 **36** 条路线、`encounters.json` 有 **28** 条奇遇。`validate()` 用的是 `isEmpty` 类检查，不读这些常量。
- **建议**：`focus_metrics.dart` 直接删除（`derived_providers.dart` 里同名同义的那份也删，`todayMinutesProvider` 已覆盖唯一真实用途）；`expected*` 常量删除，若想保留「资产条数哨兵」，改为 `validate()` 内基于 `>= 1` 与 id 唯一性的结构性断言，而不是硬编码条数——硬编码条数在内容迭代时只会变成谎言。

---

#### [A1-09][P2] 「一次会话折算多少分钟」有三份实现，口径不完全一致

- `trek_progress_engine.dart:110`：`(effectiveSeconds / 60).round()`
- `archive_analytics.dart:221`：`max(1, (effectiveSeconds / 60).round())`
- `demo_seeder.dart:292`：`(effectiveSeconds / 60).round()`

- **影响**：`< 30 s` 的会话在首页「今日分钟」算 **0**，在档案统计算 **1**。日常会话不会这么短，但「放弃的会话」可以——用户点开 10 秒就退出，档案里会看到 1 分钟，首页不变，属于「同一事实两个数字」的最小版本。
- **建议**：在 `TrekProgressEngine` 上收敛成一个 `sessionMinutes(FocusSession)`，`ArchiveAnalytics` 与 seeder 都调它；`max(1, ...)` 这个策略要么全局采用要么全局弃用，不要两边各一套。

---

#### [A1-10][P2] 四组跨文件重复实现（可直接提取）

| 重复内容 | 位置 1 | 位置 2 | 说明 |
|---|---|---|---|
| `dateKey(DateTime)` | `core/utils/date_key.dart:4` | `domain/models/schedule_date.dart:7` | 逻辑等价（后者 `padLeft` 手写），domain 层重复造轮子；`schedule_date` 版本还额外被 `PlanOccurrence.occurrenceId` 等 8 处依赖 |
| 标题回落（title → tagName → fallback） | `PlanItem.displayTitle`（`plan_item.dart:64`） | `PlanOccurrence.titleFor`（`plan_occurrence.dart:102`） | 逐字相同的语义，改一处忘一处会让「无标题条目」在两个页面显示不同 |
| `_applyOverrideMutations`（解析 `itemId@date` 后 upsert/delete） | `io_focus_store.dart:513` | `web_focus_store.dart:607` | 分隔符解析规则（`lastIndexOf('@')`）重复，未来 id 格式变化要改两处 |
| 新建标签（截断 10 字符 + 同名去重 + 六色轮转） | `io_focus_store.dart:75-100` | `web_focus_store.dart:107-126` | 见 A1-11 |

- **建议**：`dateKey` 只保留 `core/utils/date_key.dart`，`schedule_date.dart` 改为 `export`；标题回落提取为 `String resolvePlanTitle({String? title, String? tagName, required String fallback})` 放 `domain/models/`；`_applyOverrideMutations` 与「新建标签」上移为 `domain/services` 的纯函数（IO/Web 只负责落库），这样 A1-11 的截断问题只需修一处。

---

#### [A1-11][P2][lib/data/store/io_focus_store.dart:77] 标签名 `substring(0, 10)` 会切断 UTF-16 代理对

- **现象**：`clean.length > 10 ? clean.substring(0, 10) : clean`。`String.length` 是 UTF-16 code unit 数，不是字符数。
- **影响**：用户输入 10 个以内字符 + 一个 emoji（如 `读书📚打卡` 这类组合）时，截断点可能落在代理对中间，产生孤立代理项——渲染为 `�`，写库后不可逆。中文单字占 1 个 unit，所以纯中文场景不受影响，只有 emoji / 生僻字（扩展 B 区）触发。
- **建议**：改用 `characters` 包的 `characters.take(10)`（Flutter 自带依赖），并同步修 Web 实现（两处同源，见 A1-10）。

---

#### [A1-12][P2] 单条 trek 变更用「全表删了重插」，写放大且会覆盖并发写

- **位置**：`io_focus_store.dart:168`、`:184` → `TrekRepository.replaceAll`（`trek_repository.dart:89`）。
- **现象**：`selectOrResumeRoute` / `restartCompletedRoute` 对内存列表做一次变换，然后把**全部** trek 删掉重插（虽然包在事务里，原子性没问题）。
- **影响**：① 每次切换路线写 N 行而不是 1 行（36 条路线量级下可接受，但语义上是 O(N) 写）；② 若同时有 `settle()` 在写另一条 trek（它先读全表、再 upsert 目标行），`replaceAll` 会用自己那份旧快照覆盖掉刚写入的里程——丢失一次结算进度。当前 UI 流程基本串行（选路线在出发前、结算在专注结束），所以是潜在而非现发问题。
- **建议**：改成差量 upsert：引擎返回 `(changed: List<Trek>, removed: List<String>)`，仓库只 `insertOnConflictUpdate(changed)` + 按 id 删除。这样也顺手解决 `replaceAll` 在「其他设备/其他入口写入」场景的覆盖风险。

---

#### [A1-13][P2] `SessionRepository.insert` 用裸 `insert`，其余仓库用 `insertOnConflictUpdate`

- **位置**：`session_repository.dart:40`（`_db.into(...).insert(...)`）对比 `journal_repository.dart:34`、`photo_repository.dart:32`、`encounter_repository.dart:34` 全部是 `insertOnConflictUpdate`。
- **影响**：`SettlementRepository.apply` 里若因重试、双击、或 A1-03 那类竞态导致同一 `session.id` 写两次，裸 `insert` 抛主键冲突 → 整个结算事务回滚 → 用户看到「结算失败」且本次专注数据丢失。目前 `FocusSessionController.finish()` 有 `_settling` 守卫（`focus_session_controller.dart:512`），所以是防御深度问题。
- **建议**：统一为 `insertOnConflictUpdate`，或在 `settle` 入口做幂等（先按 id 查存在则直接返回上次结果）。结算这种「一次性、不可重放」的写，值得在 store 层也做幂等。

---

#### [A1-14][P2][lib/data/database/app_database.dart:132] 打开了外键开关，但 schema 里没有任何外键；全库零索引

- **现象**：`beforeOpen` 执行 `PRAGMA foreign_keys = ON`，但 16 张表的列定义里**没有任何 `references()`**（`focus_sessions.trek_id`、`plan_items.tag_id`、`plan_occurrence_overrides.item_id` 全是裸 `text()`）。`focus_sessions` 的注释还特意说明「`tagId` 故意不加 FK」——但 `trekId`、`planOccurrenceId` 也没有。
- **影响**：① 该 PRAGMA 是空转配置，读代码的人会以为有引用完整性；② `deletePlanItem` 手工删 override 是对的，但 `trek` 被删/重建（A1-12 的 `replaceAll` 会短暂删空）时，`focus_sessions.trek_id` 会悬挂，档案页按 trek 分组时只能靠容错；③ 无索引：`focus_sessions` 按 `ended_at` 全表排序、`plan_items` 按 `tag_id` 过滤，都是全扫。当前数据量（百级）无感，但这张表是唯一随时间单调增长的。
- **建议**：① 要么加真实 FK（`trek_id` 不加速是因为 `replaceAll` 会短暂删空——改成差量后就可以加），要么删掉 PRAGMA 并注释「无 FK 约束，完整性由 store 保证」，不要留误导性配置；② 给 `focus_sessions(ended_at)`、`plan_items(tag_id)`、`plan_occurrence_overrides(item_id)` 加索引（drift 支持 `@TableIndex` 或在 migration 里 `createIndex`），这属于「现在加零成本、以后加要迁移」的投资。

---

#### [A1-15][P2] `convertRate` 是一条贯穿四层的死字段

- **链路**：`app_settings.convert_rate`（`app_settings.dart:9`）→ `UserSettings.convertRate`（`user_settings.dart:77`）→ `SettlementEngine.compute(convertRate:)`（`settlement_engine.dart:56`）→ `focus_sessions.convert_rate`（`focus_sessions.dart:16`）→ `FocusSession.convertRate`。
- **现状**：产品已定「里程固定 100 m/min」（`enums.dart:25` 注释、`user_settings.dart:46` 明确「遗留字段，读取时忽略」），`fromJson`/`toJson` 都跳过它，`IoFocusStore.settle` 也**不传** `convertRate` 给 `compute()`。于是 `compute` 的 `convertRate` 参数、`buildSession` 的同名参数、`ConvertRate` 枚举的三个档位、settings 表的一列，全部是死路径。
- **影响**：`ConvertRate.fromWire` 是 A1-06 里唯一「会抛异常且值域有限」的枚举，一个无意义的遗留字段成了读取路径的脆弱点。另外 `compute()` 的 `convertRate` 参数存在但永远为 null，会让人误以为「换算是可配置的」。
- **建议**：分两步——① 先删 `SettlementEngine.compute/buildSession` 的 `convertRate` 参数（纯代码，不动数据）；② 数据库列与模型字段保留但标注 `@Deprecated`，等下一个 schema 版本再连列一起删（drift 删列需要重建表，成本高于收益）。**不要**现在动列。

---

#### [A1-16][P2][lib/domain/models/app_state_data.dart:18] `AppStateData.initial()` 带着 `streakDays: 5` 的演示默认值

- **现象**：`initial()` 返回 `streakDays: 5`、`lastActiveDate: ''`；而 `app_state` 表默认值是 `streakDays: 0`、`lastActiveDate: ''`。
- **影响**：目前只有 `WebMemoryAppState.build()`（Web 预览）和测试调用，所以生产无影响。但「initial」这个名字暗示「新用户的初始状态」，实际是「demo 已跑 5 天的状态」。任何人以后在真实首启路径上用它，新用户一进来就有 5 天连续记录，且 `lastActiveDate=''` 会让第一次结算的 `StreakEngine` 判为「断签 → 重置为 1」，出现「5 天连续 → 专注一次变 1 天」的怪异跳变。
- **建议**：拆成 `AppStateData.empty()`（全 0，与表默认一致）与 `AppStateData.demo()`（streak=5，仅 Web 预览/测试用），`initial()` 保留为 `empty()` 的别名或直接改名。这是「命名撒谎」类问题，改起来 5 分钟，不改迟早被误用。

---

#### [A1-17][P2][lib/data/store/web_focus_store.dart:223] `WebFocusStore.settle` 不落 journals/photos，IO 落——双实现行为漂移

- **现象**：`settle()` 两边都调用 `NarrativeEngine.assembleMomentOutputs`，但 IO 通过 `SettlementRepository.apply` 把 `moments.journals` / `moments.photos` 写库（`io_focus_store.dart:302`）；Web 只把结果放进 `SettlementResult` 返回给结算页，**没有** `_journals.insert` / `_photos.insert`（对比 `addJournalEntry` 是写了 `_journals` 的）。
- **影响**：Web 预览里走完一次专注，结算页有拾光，但退出后日记本/影集为空；下次再结算又是空。走查 UI 的人会误判为「拾光没保存」的产品 bug。另外 Web 的 `deleteFocusTag` 也没有 reassign overrides（`clearPlanItemTag` 里做了），同类漂移。
- **建议**：`FocusStore` 是双实现的抽象，建议补一个**契约测试**（同一组操作跑 IO/Web 两个实现，断言最终可观测状态一致），否则这类漂移只会越积越多。短期先把 Web 的 `settle` 补上 journals/photos 写入。

---

#### [A1-18][P2][lib/domain/services/cozy_room_rules.dart:47] Cozy 规则层名不副实：金币校验在 store、`openChest` 有未用参数

- **现象**：`canUnlock(profile, id, unlocked, knownIds)` 收了 `profile` 却完全不看金币，`insufficientCoins` 这个返回值在规则里永远不可能产生——真正的校验在两个 store 里各写一遍（`drift_cozy_room_store.dart:120`、`web_memory_cozy_room_store.dart:143`）。`openChest(profile, unlocked)` 的 `unlocked` 参数在规则里也没用到（选奖在 store 里做）。
- **影响**：价格校验这条业务规则有两份实现，改价格/改判定条件要改三处（规则 + 2 store）。`openChest` 的签名让人以为「开箱结果由规则决定」，实际不是。
- **建议**：把 `price` 纳入规则签名（`canUnlock(profile, id, unlocked, knownIds, price)`），返回 `insufficientCoins` 由规则负责；`openChest` 去掉 `unlocked` 参数或把选奖逻辑收进来。这样 IO/Web 只剩「读写」，与 `CozyRoomRules` 文件头声明的「IO 与 Web 共用的纯规则」一致。

---

#### [A1-19][P2][lib/domain/services/terrain_profile_builder.dart:123] `_eleAtKm` 每次调用重算整条累积距离表

- **现象**：`_eleAtKm` 内部 `for (i in coordinates)` 重建 `cumulative` 数组；`buildFrom` 每个地形段调用它 **两次**（`eleStart` / `eleEnd`）。一条 500 点轨迹切 30 段 → 30,000 次距离计算，而累积距离只依赖坐标、与 km 无关。
- **影响**：`TerrainProfileBuilder.build(route)` 被 `FocusSessionController` 构造时调用一次（`focus_session_controller.dart` 内 `_terrainProfile`），单次几十毫秒量级，用户感知为「进入专注页卡一下」。若未来在 `build()` 里调用就会变成每帧重算。
- **建议**：把累积距离表提到 `buildFrom` 开头算一次，传进 `_eleAtKm`；或用二分查找替代线性扫描。

---

#### [A1-20][P3][lib/domain/services/plan_reminder_planner.dart:101] 通知 id 用 `String.hashCode` 派生（影响描述已修正，降为 P3）

- **现象**：`_idFor(occurrenceId) => occurrenceId.hashCode & 0x7fffffff`。Dart 对 `hashCode` 的契约只保证「同一对象在同一次运行内一致」，跨进程/跨平台/跨 SDK 版本不保证稳定。
- **影响（v3 修正）**：v2 写的「旧通知无法被取消 → 幽灵提醒」**不成立**。取消不依赖 id 派生：`_cancelScheduled()`（`notification_service_io.dart:183-191`）是 `pendingNotificationRequests()` 全枚举、按 payload 前缀 `schedule:` 匹配后 `cancel(item.id)`——id 怎么算出来都无所谓。因此 hashCode 跨版本漂移的实际后果接近于零。
  真正剩下的两条（都更小，但确实存在）：
  1. **两个通知种类共用同一个 31 位 id 空间。** `showTargetReached()` 用 `DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF` 当 id（`notification_service_io.dart:111`），与提醒 id 同域。撞上时后写覆盖先写：达成通知可能被一条日程提醒顶掉（或反之），且同毫秒内连发两次会互相覆盖。概率低，但这是「id 生成没有命名空间」的直接后果。
  2. **同一 occurrenceId 的哈希碰撞**：几十条提醒下概率可忽略，但碰撞即静默丢一条。
- **建议**：不必引入 CRC32/FNV（那是为「id 必须跨版本稳定」准备的，而这里不需要稳定）。低成本做法是**给两类通知划分 id 区间**：提醒用 `1..0x3FFFFFFF`、达成通知用 `0x40000000 + (递增计数)`，再给达成通知加一个进程内自增而非时间戳。真要稳定，才用 FNV-1a + 日期桶。

---

#### [A1-21][P2] 迁移与恢复的两处健壮性缺口

- **迁移**：`app_database.dart:70-73`（`from < 2`）直接 `addColumn`，没有 `_tableExists` 守卫；而 `from < 4` 之后每个分支都加了守卫。注释说守卫是给「极简测试库」用的，说明历史上确实遇到过缺表，但 v2 分支漏了。
- **快照**：`ActiveFocusSnapshot` 不持久化 `isPaused`（`active_focus_snapshot.dart:112` 的 `toJson` 无该字段），`FocusTimerEngine.restore` 硬编码 `isPaused: false`（`focus_timer_engine.dart:83`）。用户暂停后杀进程，重进直接继续计时——原本暂停的时间不会补，但「暂停态丢失」会让用户以为计时器自己跑了。
- **建议**：迁移守卫补全（`if (await _tableExists('app_settings'))`）；快照加 `isPaused` 字段（向后兼容：缺字段默认 false，与现状一致）。

---

#### [A1-22][P2] 文档与注释系统性过期

| 位置 | 声称 | 实际 |
|---|---|---|
| `lib/domain/README.md:4` | 29 个模型 | 38 个 |
| `lib/domain/README.md:5` | 七大引擎 | 24 个服务文件 |
| `lib/data/README.md:3` | 10 张表 | 16 张 |
| `lib/data/README.md:5` | `schemaVersion = 2`，v1→v2 补两列 | `schemaVersion = 9`，8 个迁移分支（`from<2..from<9`） |
| `lib/domain/models/route.dart:47` | 10 条静态目录数据 | 36 条 |
| `lib/data/content/content_schema.dart:55` | 路线（36 条） | 正确 |

- **影响**：`data/README.md` 的 schema 版本是最容易被当成事实引用的信息（新人接手、迁移决策都会先读它）。domain/README 的「七大引擎」会让审查者漏看 17 个服务文件。
- **建议**：本批次修复时同步更新两份 README；更根本的做法是把「表数量 / schema 版本 / 路线条数」这类可派生事实从文档里删掉，只保留「怎么加一张表」的流程说明。

---

#### [A1-23][P1][lib/data/seed/demo_seeder.dart:468-484 / lib/data/store/io_focus_store.dart:443-446] 三条 wipe 路径都会清掉「权益」，其中一条是正常功能按钮

- **现象**：`app_state` 和 `unlocked_routes` 里混着两类性质完全不同的数据——**权益**（`isPro`、已购路线 id）和**用户状态**（streak、偏好、快照）。而三条写路径都是「全表删 + 写默认值」：
  | 路径 | 触发点 | 对权益的后果 |
  |---|---|---|
  | `seed()` | 首启 / A1-01 的 bug 路径 / **`resetDemoData()`** | 写 `isPro: false`（`:471`）+ `replaceRouteIds(freeRouteIds)`（`:484`） |
  | `resetDemoData()` | 设置页「重置演示数据」**正常功能** | 同上——Pro 与已购路线全部丢失 |
  | `clearAllData()` | 设置页「清空全部数据」 | `app_state` / `unlocked_routes` 被删后重建为空行 |
- **本质原因**：没有「权益 vs 内容」的数据分类。`allTables` 是物理清单，不是语义清单，`for (table in allTables) delete` 把语义差别抹平了。同时 `isPro` 存在 `app_state`（一个会被 wipe 的单行表）里，本身就是位置错误——权益的持久化语义是「只增不减、跨 wipe 存活、可恢复」，和 streak/快照完全相反。
- **影响**：接真 IAP 之后，这条会变成**付费用户点一下「重置演示数据」就丢 Pro**。即使现在 `isPro` 还是 demo 开关，`unlocked_routes` 的已购记录已经是「用户资产」的形态（A1-05 正在把它的语义定成「只存付费解锁」），一旦定完，wipe 清它就是从「脏数据」升级成「丢购买」。
- **建议**：按「权益 / 内容 / 演示」三类分治，**不是**给 `seed` 加白名单那种补丁：
  1. **权益独立持久化**：`isPro` 与已购路线从 `app_state` 迁出（`unlocked_routes` 本身已经是独立表，只需保证它不在 wipe 名单里）；`isPro` 建议单独一列/一表，并在 `clearAllData` 里显式排除。
  2. **wipe 白名单化**：把 `for (table in allTables) delete` 改成显式列举「内容表」（sessions/treks/journals/photos/plan_items/overrides/encounters/souvenirs/cozy_*），权益表与 `app_settings` 不动。**用白名单而不是黑名单**——新增一张表时默认「不删」比默认「删」安全。
  3. `resetDemoData()` 的语义改成「重建演示内容」，不动权益、不动用户设置（当前连 `UserSettings.defaults()` 都重置，语言/主题/提醒开关会一起回到默认，用户视角是「重置演示数据把我的设置也清了」）。
- **验证**：`isPro=true` + 解锁 3 条付费路线 → 依次执行 `resetDemoData()` / `clearAllData()` / 重播引导 → 权益仍在，演示内容按语义重建或清空。

---

#### [A1-24][P2] 演示数据写进生产表，真实统计从第一天起就被 16 条假会话污染

- **现象**：`seed()` 把 16 条 `FocusSession`、36 km 的 `Trek`、3 条日记、4 张照片直接写进与用户数据完全相同的表，没有任何标记字段。A1-02 修好「trek 与 session 自洽」之后，这套数据依然会永久留在用户库里。
- **本质原因**：把「引导用的展示数据」当成了「用户数据」。产品上没有「演示模式」这个概念，实现上也没有 `isDemo` 之类的区分位。
- **影响**：这是 A1-02 的深层版本，而且**修 A1-02 修不掉它**：
  1. 新用户专注 25 分钟后看到「累计 6.0 小时 / 36 km」（trek 口径）或「12.5 小时 / 75 km」（session 口径）——统计不诚实，且用户无法分辨哪些是自己的。seed 还写死 `streakDays: 5` + `lastActiveDate: today`，新用户首日就带着「连续 5 天」的假记录。
  2. 成就按累计值解锁（`ach-ten-hours` 等），首日就会解锁一批用户没做过的成就。
  3. 档案页热力图、连续天数、周报全被这批数据塑形，用户看到的「自己的历史」是假的。
  4. 用户想「从头开始」只能 `clearAllData`，而那条路径会连权益一起清（A1-23）。
- **建议**：先做产品决策（这属于 §9 R3 的「先拍板」范畴），三个选项按推荐度排：
  1. **演示数据带 `isDemo` 标记**（会话/trek/日记/照片表各加一列，或用一个 `demo_seeded_at` + id 前缀约定），统计层默认排除，档案页给一个「包含演示数据」的开关。改动中等，但保住了「首启有内容可看」的体验，也让「我的数据」永远干净。
  2. **演示数据只在「演示模式」下可见**：独立 DB 文件或独立 profile，用户点「看看示例」才加载。改动最大，语义最干净。
  3. **不 seed 业务数据，只 seed 目录**：首启空态用引导卡承接（「开始第一次专注」），而不是用假历史填满。改动最小、最诚实，但首启观感最空。
- **不建议**的做法：只把数字调小让它「看起来不那么假」——那是在保留污染的前提下粉饰。


---

### 1.2 优化建议

按「投入产出比」排序，前 3 项建议立刻做，其余按批次穿插。

**立刻做（本批修复，各自独立 commit）**

1. **A1-01 引导清库**（P0）。这是最直接的一条真实数据丢失路径，且修复面极小（新增 `seedIfEmpty` + 改一行调用）。修完补两条测试：① `seed()` 前先插入一条 trek，调 `seedIfEmpty`，断言 trek 仍在；② **v3 新增**——只插入一条 `plan_item`（不插 trek/session），调 `seedIfEmpty`，断言 `plan_item` 仍在（这一条才是 v2 修法漏掉的场景）。
2. **A1-23 权益不被 wipe**（P1，v3 新增）。与 A1-01 同批做，但语义独立：`seed`/`resetDemoData`/`clearAllData` 三条路径都不能清 `isPro` 与已购路线。这一条比 A1-01 更容易被忽略，因为它藏在「正常功能」里。
3. **A1-02 种子对账**（P1）。不改的话，任何走查都会被「统计对不上」误导，且会污染对 A1-07/A1-09 的判断。**但不要只做「由 session 反算 trek」**——见 §0.6.4-1：gedisi 的 490 min 会反算出 49 km。应把 trek 聚合降级为可重建缓存，并加「聚合 == 派生」断言。**注意**：A1-02 只解决「两个数字互相打脸」，解决不了「假数据混在真数据里」（A1-24），后者需要产品决策。
4. **A1-05 `unlocked_routes` 语义**（P1）。三条写入路径统一到「只存付费」，同时修掉「恢复购买显示 33 条」这个用户可见的错误。做完这一步，A1-23 里的 `unlocked_routes` 才真正成为「权益表」，wipe 排除它才有意义——**建议 A1-05 先于 A1-23 落地**。
5. **A1-25 schema v7 丢课表**（P1，v4 新增）。若已有外部测试包，这是「升级即丢全部日程」；至少先落 R0 的升级前快照，再决定补迁移还是写 release note。

**本批修复（低风险，可批量）**

5. A1-08 删死代码（2 个 Provider + 7 个常量）、A1-22 更新文档——纯删除/改写注释，无行为变化。
6. A1-10 提取 4 组重复、A1-11 截断改用 `characters`——同一批做，因为 A1-11 依赖 A1-10 的「新建标签上移」。
7. A1-13 统一 `insertOnConflictUpdate`、A1-21 迁移守卫 + 快照 `isPaused`。

**排到 A2/A3 一起做**

8. A1-03 单行状态写（v3 修正了修法）：**止血**用「`update` 内包一层 `_db.transaction`」（3 行，成立但会阻塞整库）；**根治**不要停在字段级 diff（仍要全行读），改用意图化字段 setter（`saveSnapshot(json)` 直接 `UPDATE` 指定列，约 20 行，零读、跨实例成立），见 §0.6.4-2。**不要**照 v2 的实例 `_tail` 队列方案写——repo 多处 `new`，那修不掉任何东西。
9. A1-04 提醒重排风暴：改动点在 `app/`（A4 范围），但根因在 data 层的高频写。建议 A4 收尾时与「派生 Provider 收窄」一起做。**与 A3-schedule-11 强相关**——重排不只是耗电，还会吞提醒。
10. A1-12 差量 upsert、A1-19 地形缓存、A1-20 通知 id 空间划分（降为 P3）：属于性能/健壮性优化，等 A1-14 的索引方案定了一起动（都是 trek/session 写入路径）。
11. A1-17 契约测试：建议作为 A1 收尾的唯一「新增测试」，它能防住后续所有 IO/Web 漂移。
12. A1-24 演示数据标记：**先产品拍板再动**（与 A1-02 同批讨论，但实现可晚一批），不要在没有决策的情况下先改 seed 数字。

**明确不用改（这块是对的）**

- **分层是真的**：`domain/` 零 `flutter` / `drift` / `data` / `features` 依赖（grep 全库确认，仅有注释里的路径提及），`features/` 零 drift 直连（全部经 `data/providers.dart`）。A4 评估架构时不要因为「还能更纯」而重排目录。
- **结算原子性是对的**：`SettlementRepository.apply` 把 trek / session / journal / photo / encounter / souvenir / streak 七类写入放进一个 drift transaction，且 `AppStateRepository.update` 在事务内调用（drift 嵌套事务 = savepoint），这个设计不需要改。
- **`CozyRoomRules` 的模式是对的**：IO/Web 共用纯规则、store 只负责读写，方向正确，A1-18 只是把漏掉的 price 校验补回规则层，不是重构。
- **`clockProvider` 注入是对的**：`ArchiveAnalytics` / `todayMinutesProvider` / `CozyRoomStore` 全部走注入时钟，测试可控，保持。
- **迁移的 `_addColumnIfMissing` 幂等设计是对的**：可以重复执行，这是 9 个版本的迁移能一直稳住的关键，A1-21 只是补齐守卫，不要重写。

## 2. 批次 A2：core

**范围**：`lib/core/` 全部 40 个文件、4162 行（utils 3 + l10n 2 + navigation 1 + overlay 3 + feedback 1 + services 10 + theme 3 + widgets 17），以及被它反向依赖的 `domain/models`（`geo.dart` 的 `LatLngPoint`）与调用方（`app/`、`features/`）的消费方式。

**方法**：A2 的重点是「被 features 依赖的公共抽象质量」，所以按三个问题过：① 这套原语是否**只有一种用法**（同一件事不会在不同 feature 里各写一遍）？② 它的**契约是否诚实**（受控/非受控、主题响应、参数是否真的被用）？③ 新增第 5 种语言 / 第 6 个 Tab / 第 2 个主题时，哪些地方会静默失效？

### 2.1 问题发现

#### [A2-01][P1][lib/core/widgets/bottom_nav.dart:42-43,128,314-318] `BottomNav` 完全不读 DesignTokens，深色主题下变成白底黑字

- **现象**：整个组件硬编码浅色——托盘 `Color(0xBDFFFFFF)`（白色 74%）、文字/图标 `_ink = Color(0xFF0B0B0C)`、选中底 `_activeBg = Color(0x110B0B0C)`、顶部高光 `0xB3FFFFFF`、阴影 `0x1C000000`。全文没有一次 `context.tokens`。
- **本质原因**：`core/widgets` 21 个组件里只有 10 个直接走 `context.tokens`（其余走 `ShadCard`/ShadTheme 或 Material 默认色），而 `BottomNav` 是**唯一完全没有主题感知**的一个——它按 design-demo 的浅色稿一比一硬编码了 9 处色值（含 `:318` 的焦点环 `0xFF5A76F2`），之后主题系统上线（P2）时漏了这一处。
- **影响**：设置页可切深色（`settings_view.dart:277`），切过去之后主界面是近黑画布（`bgCanvas 0xFF0A0A0B`）配一条白色胶囊导航 + 黑色图标。它本身仍可读（白底黑字），不是「不可用」，但它是**每个页面都在用**的组件，构成全局最显眼的主题断裂；深色下的焦点环还是第三种品牌色，键盘用户会看到与主题无关的蓝色描边。
- **建议**：改用 token：托盘 `tokens.bgSurface.withValues(alpha: 0.74)`、文字 `tokens.inkPrimary`、选中底 `tokens.hairline`、高光与阴影按 `tokens.isDark` 分支（仓库里 `archive_card.dart:26` 已有同类写法可参照）。
  - **待确认设计意图**：如果「白色玻璃托盘」是刻意的品牌元素（iOS 式恒白 tabbar），那也应该显式写 `// 有意为之：导航恒用浅色托盘` 并给深色下的描边/阴影补偿。当前状态是「没有注释的硬编码」，两种解释都不能接受。

---

#### [A2-02][P1] 缺失的公共抽象：「可交互表面」在 5 处各写一遍，键盘行为还不一致

- **现象**：`Focus + onKeyEvent(Enter/Space) + GestureDetector(onTap/onTapDown/onTapUp/onTapCancel) + AnimatedScale/AnimatedContainer 按压反馈` 这套组合被完整复制了 5 次：

| 位置 | 键盘支持 | 按压反馈 | 备注 |
|---|---|---|---|
| `app_surface.dart:44-64` | Enter / Space | AnimatedScale 0.99 | 整卡可点 |
| `app_action_surface.dart:70-88` | Enter / Space | AnimatedScale 0.98 | 整卡可点 |
| `app_action_row.dart:106-123` | Enter / Space | 背景色 | 列表行 |
| `bottom_nav.dart:281-301` | Enter / Space | AnimatedScale 0.96 | 底部 Tab |
| `app_segmented_control.dart:310-353` | Enter / Space / **numpadEnter / select** + **左右方向键** | 背景色 + 焦点环 | 分段项 |

- **本质原因**：`core/widgets` 提供了「容器」（Surface）和「行」（ActionRow）两种**成品**，但没有提供「可点」这个**能力**。于是每个成品各写一遍，第三个成品出现时已经无法收敛。
- **影响**：① 键盘可达性不一致——分段控件支持方向键与 numpadEnter，其余四处只认 Enter/Space，同一页里 Tab 到不同控件的行为不同；② 按压位移量 0.96 / 0.98 / 0.99 三个值无来源；③ 新增第 6 个可点组件时必然再抄一遍，`Semantics(button/enabled/label)` 的写法也已经有细微差异（`app_surface` 少了 `enabled` 的 false 分支）。
- **建议**：提取 `core/widgets/app_pressable.dart`：

```dart
class AppPressable extends StatefulWidget {
  const AppPressable({
    required this.child,
    required this.onTap,
    this.semanticsLabel,
    this.enabled = true,
    this.pressedScale = 0.98,
    this.pressedColor,      // 二选一：缩放 or 背景
  });
}
```
  五处改为包一层，键盘语义收在 `AppPressable` 内（含 numpadEnter/select，与 shadcn 对齐）。这是一次纯收敛，不改任何视觉——只要把各处的 scale 作为参数传进去。

---

#### [A2-03][P1][lib/core/widgets/app_scrubber.dart:66-92 / app_select.dart:26,45] 同一套原语的「受控值」契约不统一

- **现象**：三个「值由外部决定」的控件，三种语义：

| 控件 | 契约 | 外部改值时 |
|---|---|---|
| `AppSlider` | 受控（`value`） | `didUpdateWidget` 显式同步到 controller，注释还专门解释了为什么这样写不会打断拖动 |
| `AppScrubber` | 名为受控（`value` 必填） | **只在 `initState` 和 min/max/step 变化时读取**；仅 `value` 变化被完全忽略 |
| `AppSelect` | 非受控（`initialValue`） | 只在首次构建生效，父级值变化不反映 |

- **本质原因**：`AppSlider` 把「拖动中的值」和「外部写入的值」这一对矛盾想清楚了并落成代码；`AppScrubber` 是同一问题的另一份实现，但漏了外部写入这一半；`AppSelect` 干脆放弃了受控。
- **影响**：`AppScrubber` 现在只有一个调用点（`departure_config_sheet.dart:1083`），且该调用点只靠 `onChanged` 驱动，所以**暂时没有可见 bug**。但它是公共组件：任何「预设按钮 / 撤销 / 从快照恢复」场景一接进来，就会表现为「数值变了、标尺不动」或「标尺不动、数值也不变」。这正是 A1-10 里说的「公共抽象名实不符」，代价要到下一个使用者才付。
- **建议**：给 `AppScrubber` 补 `didUpdateWidget` 分支（照 `AppSlider` 的写法：`widget.value != oldWidget.value` 时按帧后 `jumpTo`，并跳过「本次变化来自自己的 onChanged」的情况，可用 `_index` 反推比对）；`AppSelect` 增加 `value`（受控）并保留 `initialValue` 作为便捷别名，或至少在文档里写明「非受控，切换数据源需换 key」。

---

#### [A2-04][P2] 公共 API 上的死成员，且都硬编码中文

- **`AppOverlay.title`**：`overlay_controller.dart` 里 **16 个 sealed 子类**各实现一个 `title` getter（14 个直接字面量 + `BookOverlay`/`BaseModalOverlay` 两个由 `kind.label` 拼装），返回 `'路线详情'` / `'出发配置'` / `'结伴徒步'` / `'邀请等待厅'` / `'专注会话'` / `'结伴合影'` / `'结算'` / `'旅程报告'` / `'商店'` / `'我的衣柜'` / `'卧室收集品'` / `'生活日记'` / `'惊喜宝箱'` / `'设置'`。**全仓零消费**（`overlay_host.dart` 只用 `layer` 做 switch，不读 `title`）。
- **`BookKind.label` / `BaseModalKind.label`**：**6 个枚举值**同样带中文 label（`'纪念品'` / `'成就'` / `'奇遇'` / `'日记本'` / `'影集'` / `'基地手账'`），只被 `BookOverlay.title` 引用，因此也是死的。
- **`NotificationService.showTargetReached({routeName, minutes, title, body})`**：两个实现（`notification_service_io.dart:103`、`notification_service_base.dart:32`）都**只用 title/body**，`routeName` / `minutes` 从未读取；唯一调用点（`focus_session_controller.dart:403`）仍然老老实实传了这两个值。
- **本质原因**：都是「先设计好接口、UI 还没接」的中间态，且每处都留了 `// i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）`。注释是诚实的，但 **20 个中文字面量**（14 个直接 + 6 个枚举）+ 2 个死参数就这么留在了公共层。
- **影响**：① i18n 工程每次全量扫描都要为这 20 个串做一次「确认是死的」判断；② 一旦有人按注释字面意思「接入 l10n」直接拿 `title` 去渲染，就会以最省事的方式把中文发给英文用户（因为这些 getter 现在返回的就是中文）；③ `showTargetReached` 的多余参数让调用方误以为通知里会带路线名。
- **建议**：删掉 `AppOverlay.title` 与两个枚举的 `label`（Android 返回键不需要标题，`overlay_host` 也不需要）；`showTargetReached` 收敛成 `({required String title, required String body})`。**如果**确实需要「返回键/无障碍读出的覆盖层名」，那就现在用 l10n 实现一次（`AppOverlay` 改成返回一个 ARB 键枚举），而不是留 20 个中文占位。

---

#### [A2-05][P2][lib/app/overlay_host.dart:99-123] 带参数的覆盖层分支恰好都没有 key

- **现象**：`_buildLayer` 里 **7 个分支**给了 `ValueKey`（`departure-$routeId`、`focus-$routeId-$savedAtMs`、`party-create-$routeId`、`party-settle-${session.id}`、`settlement-${session.id}`、`detail-$routeId`、`report-$trekId`），而剩下 **9 个分支**没有 key，其中 4 个是**带实例参数的**：`CozyDiaryView(initialTrailEntryId:)`、`CozyChestRewardView(reward:)`、`BookOverlay(kind, initialEncounterId)`（encounter 分支）、`BaseModalOverlay(kind, initialPhotoId)`（photo 分支）。`SouvenirBookView`/`AchievementBookView`/`JournalModal`/`BaseStatsModal` 是 const，不在此列。
- **本质原因**：`OverlayController.open()` 按 `runtimeType` 去重（同类型只留一个），所以「先开 A 型再开同型不同参」时，`Stack` 里的位置不变、widget 类型不变 → **Element 被复用**，`State` 不重建。
- **影响**：以 `EncounterBookView` 为例，`_initialSelectionResolved` 是一次性闩锁（`encounter_book_view.dart:41-55`），第二次带新 `initialEncounterId` 打开时被复用 State 直接忽略新目标；`CozyChestRewardView(reward:)` 若在 `initState` 里起动画，连开两个宝箱第二个不会播。当前 UI 路径很难触发（需要在同型覆盖层未关闭时再次 open），所以标**待核实**，但根因（有参数却不给 key）是确定的。
- **建议**：给这 4 个带参数分支补 key（`chest-${reward.collectibleId ?? reward.coins}`、`book-${kind.name}-${initialEncounterId ?? ''}`、`album-${initialPhotoId ?? ''}`、`diary-${initialTrailEntryId ?? ''}`），其余 const 分支可一并补成常量 key。统一规则：**凡是 `_buildLayer` 的分支都必须有 key**，让「同型替换」= 「重建」。

---

#### [A2-06][P2][lib/core/utils/geo.dart:3] `core` 不是叶子层：与 `domain` 形成双向依赖

- **现象**：`core/utils/geo.dart` 第 3 行 `import '../../domain/models/route.dart'`（为了 `LatLngPoint`）；而 `domain/services/archive_analytics.dart`、`trek_progress_engine.dart` 等 6 处又 `import '../../core/utils/date_key.dart'` / `format.dart`。core ↔ domain 互相依赖。
- **本质原因**：`geo.dart` 是 Web `utils/geo.ts` 的直译，落位时按「文件来源」而不是「依赖方向」放进了 core。它其实是**领域算法**（haversine、轨迹归一化、里程插值、轨迹切分），只是恰好没有 Flutter 依赖。
- **影响**：① core 无法独立于 domain 复用/测试（A4 画架构图时这一层不是叶子，任何「core 是基础设施」的假设都不成立）；② domain 的 `LatLngPoint` 一改字段，core 跟着编译失败，形成反向耦合；③ `tool/check_layers.dart` 的 10 条规则**没有一条**约束 core↔domain 方向，所以这类越界不会被 CI 拦住。
- **建议**：把 `geo.dart` 整体移到 `domain/services/track_geometry.dart`（零 Flutter 依赖，纯移动即可，调用点改 import 路径），core 只保留 `date_key` / `format` 这类真正的基础设施；然后在 `check_layers.dart` 加第 11 条规则：**`core/**` 禁止 import `domain/**`**。这条规则加完，未来同类越界会在 CI 直接失败。

---

#### [A2-07][P2] 430 魔数散落 13 处，Sheet 高度比例有三个互不相同的值

- **现象**：`430`（Web `max-w-[430px]` 的手机画框宽度）在代码里出现 13 次：`app_frame.dart:21,25`、`app_page.dart:21`、`app_sheet.dart:25,26,100,101`、`fullscreen_page.dart:93`、`route_detail_sheet.dart:130,179`、`departure_config_sheet.dart:250`，dev 页面 2 处（另 3 处仅在注释）。同时 Sheet 高度：`showAppSheet` 用 `maxHeight: 0.9`，`showAppSheetFrame` 用 `maxHeight: 0.92` **且**内部 `SizedBox(height: available * 0.8)` —— 后者使 0.92 实际无效。
- **影响**：改一次设计宽度要改 13 处；0.8 / 0.9 / 0.92 三个值让「抽屉到底多高」没有唯一答案，且 `showAppSheetFrame` 的 0.92 是死配置（永远被 0.8 覆盖）。
- **建议**：`core/theme/layout.dart` 定义 `kAppMaxWidth = 430`、`kSheetHeightRatio = 0.9`、`kSheetFrameHeightRatio = 0.8`，`showAppSheetFrame` 的 `maxHeight` 直接由 frame ratio 推导（去掉 0.92 这个不一致值）。

---

#### [A2-08][P2][lib/core/widgets/app_sheet.dart:12-114] 两个 Sheet 入口重复 15 行，拖动条重复 2 次

- **现象**：`showAppSheet` 与 `showAppSheetFrame` 的 `showShadSheet` 调用参数（`useRootNavigator` / `backgroundColor` / `barrierColor` / `constraints` 三段 / `radius` / `padding` / `closeIcon`）逐字相同，只有 `maxHeight` 与 `child` 不同；`AppSheet` 与 `AppSheetFrame` 的拖动指示条（`Padding > Container(36×4, inkMuted α0.45, radius 999)`）也是逐字相同的 10 行。
- **影响**：改圆角、改 barrier 透明度、改拖动条尺寸都要改两处，漏一处就是「两种抽屉长得不一样」。
- **建议**：私有 `_showShadSheet<T>({required WidgetBuilder builder, required double maxHeightRatio})` 收口公共参数；拖动条提取 `_SheetGrabber`（或 `AppSheetGrabber`）。

---

#### [A2-09][P2][lib/core/l10n/app_locale.dart:55] `resolveAppLocale` 的 `supported` 参数完全未使用

- **现象**：签名 `Locale resolveAppLocale(Locale? locale, Iterable<Locale> supported)`，函数体从头到尾没碰 `supported`；逻辑是硬编码的 `ja → ja`、`zh(含 Hant/TW/HK/MO/XA) → zh/zh_Hant`、`其余 → en`。两个调用点（`app.dart:98` 作为 `localeResolutionCallback`、`providers_io/web.dart` 的 `catalogLocaleProvider`）都传了 `kSupportedAppLocales`。
- **影响**：新增第 5 种语言（比如韩语）时，`kSupportedAppLocales` 加了 `ko`、`pubspec`/ARB 都加了，`resolveAppLocale` 仍会把韩语系统判成 `en` —— 而参数名叫 `supported`，读代码的人会以为已经处理了。这是「签名承诺了行为、实现没做」的典型。
- **建议**：要么用上参数（`if (supported.contains(candidate)) return candidate;` 作为兜底），要么删掉参数并把函数改名 `resolveAppLocaleFromHardcodedSet`。推荐前者——它顺手让「新增语言只改 `kSupportedAppLocales`」这条承诺成立。

---

#### [A2-10][P2][lib/core/theme/design_tokens.dart:78,148,186] `DesignTokens` 缺 `==`，`lerp`/`copyWith` 是死代码

- **现象**：`DesignTokens` 有 12 个 `Color` 字段，但**没有 `operator ==` / `hashCode`**（`domain/models` 里 38 个模型全都有）。`DesignTokensScope.updateShouldNotify` 用 `tokens != oldWidget.tokens` —— 退化为 identity 比较。`lerp()`（19 行）与 `copyWith()`（29 行）全仓零引用（含测试）。
- **影响**：目前只注入 `DesignTokens.light` / `.dark` 两个 const 单例，identity 恰好等于值相等，所以**现在是对的**。但 `isDark` 的实现是 `bgCanvas == dark.bgCanvas`，而 `copyWith(bgCanvas:)` 能造出一个 `isDark` 判定与实际不符的实例——两个未使用的方法正好能踩中这个坑。将来若做主题过渡动画（`lerp` 就是为此写的），每帧新实例都会让 `updateShouldNotify` 恒真，全树重建。
- **建议**：删 `lerp`/`copyWith`（现在没人用，等真要做过渡动画时再带着 `==` 一起加）；或补齐 `==`/`hashCode` 并让 `isDark` 变成构造参数。**不要**只加 `==` 而留着 `lerp`——那会把「全树重建」变成「动画不生效」，更难查。

---

#### [A2-11][P2][lib/core/theme/text_styles.dart:21-53] `AppFonts` 用全局可变静态承载语言，测试间会串味

- **现象**：`_sansCjk` / `_serifCjk` / `_isCjk` 三个 `static` 可变字段，由 `AppFonts.applyLocale()` 在 `ShadApp.router` 的 `builder` 里（即 **build 期**）写入；`AppTextStyles.bodyHeight` / `titleHeight` / `minButtonWidth` 都读它们。
- **本质原因**：这是一次有意识的权衡（文件注释写明「逐个传 locale 会把语言维度漏进所有 UI 代码」），方向可以接受，但代价没被约束。
- **影响**：① **测试隔离**：`_isCjk` 默认 `true`，上一个测试切到 `en` 后没有复位，下一个测试就以「非 CJK 行高」运行——而 `test/` 里 476 个用例共用一个进程；② **无法 const**：`AppTextStyles.sans()` 每次调用都新建 `TextStyle` + `List<FontVariation>`，几百个调用点意味着每次重建都在分配；③ **缓存失效**：任何把 `TextStyle` 存进 `late final` 字段或静态常量的地方，切语言后不会更新（当前未发现，但这是该设计的固有陷阱）。
- **建议**：不改架构，只补三件事——① 提供 `@visibleForTesting AppFonts.resetForTest()` 并在 `test/flutter_test_config.dart` 的 `setUp` 里调用；② 在 `applyLocale` 里加断言/日志，防止在 build 期以外被误调；③ 把常用的几个 `TextStyle`（正文 14、标题 16、等宽）提成 `static TextStyle get body => ...` 的缓存 getter，按 `_isCjk` 命中两个预建实例。

---

#### [A2-12][P2][lib/core/widgets/app_action_row.dart:44-47] 注释说「不硬编码第二套色板」，代码正在硬编码

- **现象**：
  ```dart
  // 危险色与主题成功/危险 token 对齐（§5.2），不硬编码第二套色板。
  final Color textColor = widget.destructive
      ? const Color(0xFFC42B32)
      : tokens.inkPrimary;
  ```
  `0xFFC42B32` 既不是 `DesignTokens.light.danger`（`0xFF9B463D`）也不是 `dark.danger`（`0xFFE0A198`）。
- **影响**：浅色下比 token 更饱和（可辩称为设计调整），深色下 `0xFFC42B32` 落在近黑背景上对比度不足（`dark.danger` 之所以调亮到 `0xFFE0A198` 正是为此）。注释与代码相反，是最容易被后人信任并复制的一类错误。
- **建议**：改用 `tokens.danger`；若确实要更饱和的红，就把它加进 `DesignTokens` 作为第 13 个 token（`dangerStrong`）并同时给深浅两套值，让「第二套色板」显式存在而不是藏在注释背后。

---

#### [A2-13][P2][lib/domain/models/enums.dart:8 / lib/core/navigation/app_tab.dart:7] Tab 枚举有两份，domain 那份是死的且已过期

- **现象**：`domain/models/enums.dart` 的 `TabKey`（4 个：home/explore/archive/cabin）在生产代码里**零引用**（只有 `test/domain/catalog_models_test.dart:231` 遍历它做 `fromWire` 往返测试）；真正在用的是 `core/navigation/app_tab.dart` 的 `AppTab`（5 个，多了 schedule）。`AppTab` 的文件头还写着「路由路径与 Web 端 `TabKey` 一一对应」。
- **影响**：两个同名概念、不同基数，注释声称一一对应。谁按 `TabKey` 写「遍历所有 Tab」的逻辑就会漏掉日程页；`TabKey.fromWire` 的测试则给人「这个枚举在用」的错觉。
- **建议**：删 `TabKey`（连同那条往返测试），或把它降级为 `AppTab` 的 wire 映射。`AppTab` 的注释改成「与 Web 端 `TabKey` 对应，另含 Flutter 新增的 schedule」。

---

#### [A2-14][P2] core 文档与注释过期

| 位置 | 声称 | 实际 |
|---|---|---|
| `lib/core/README.md:6` | 「`constants.dart`、`widgets/`：Phase 2 起补充」 | `constants.dart` 不存在（常量散在 `enums.dart` / `design_tokens.dart`） |
| `lib/core/README.md:3` | geo 直译 Web `utils/geo.ts` | 正确，但没提它反向依赖 `domain`（A2-06） |
| `lib/core/widgets/app_scrubber.dart:8` | 「供出发配置时长标尺**与课表编辑的开始时刻/时长标尺**共用」 | 课表编辑已不再使用（`lib/features/schedule/` 零引用），只有 1 个调用点 |
| `lib/core/navigation/app_tab.dart:3` | 「与 Web 端 `TabKey` 一一对应」 | 5 vs 4（A2-13） |
| `lib/core/widgets/bottom_nav.dart:13` | 「与 design-demo 的 `.bottomnav` 对齐」 | 正确，但没说明为何不跟主题（A2-01） |

- **建议**：随本批修复一起改。`README` 里「Phase 2 起补充」这类进度性描述建议直接删掉——它必然过期，且没有信息量。

---

#### [A2-15][P2] core 的测试覆盖只有 4 个文件，`OverlayController` 这个「唯一导航源」没有单测

- **现状**：`test/core/` 只有 `localized_font_test.dart` + `widgets/bottom_nav_test.dart`，`test/theme/design_tokens_test.dart`、`test/app/app_locale_test.dart`。**`OverlayController`（297 行、覆盖层栈语义、Android 返回键关闭顺序）零直接单测**，只在 feature 测试里被当作工具用（`container.read(overlayControllerProvider.notifier).open(...)`）。
- **影响**：`open` 的「同类型去重」、`closeIfContains` 的「移除全部同型」、`closeTop` 的返回值这些语义全靠读代码确认。A2-05 那个 key 问题正是「同型替换」语义的下游后果——如果当初有 `open(BookOverlay(souvenir))` → `open(BookOverlay(achievement))` 的断言，栈语义与渲染后果都会被固定住。
- **建议**：补 `test/core/overlay_controller_test.dart`（纯 Dart 测栈：去重/顺序/closeTop 返回值/closeIfContains 全清），以及 `AppSegmentedControl` 的方向键导航（唯一有方向键语义的控件）。这两个文件加起来的成本远低于它们的回归价值。

---

#### [A2-16][P1][lib/core/services/notification_service_io.dart:162 + android/app/src/main/AndroidManifest.xml] 日程提醒建在「不保证准点」的闹钟上，且这个决定没有任何注释

- **现象**：`zonedSchedule` 传的是 `AndroidScheduleMode.inexactAllowWhileIdle`。manifest 只声明了 `INTERNET` / `POST_NOTIFICATIONS` / `RECEIVE_BOOT_COMPLETED`，**没有 `SCHEDULE_EXACT_ALARM` 或 `USE_EXACT_ALARM`**，也没有任何 `requestExactAlarmsPermission()` 调用。全文没有一句注释解释为什么选 inexact。
- **本质原因**：把「调度一条通知」当成纯 API 调用，没有决策「这个提醒对时间的敏感度有多高」。产品文案是「到点提醒」（`PlanReminderPlanner` 按 `startMinute - reminderMinutesBefore` 精确算到分钟），实现却选了系统可以任意批处理、任意延后的档位——**承诺与实现不是一回事**。
- **影响**（三层，逐层放大）：
  1. **inexact 本身**：`inexactAllowWhileIdle` 在非 Doze 下通常延后几十秒到几分钟，进入 Doze 后可能延后十几分钟到数十分钟。对「提前 10 分钟提醒我开会」这类场景，延后 15 分钟等于提醒失效。
  2. **叠加 A1-04 的重排风暴**：每次 `schedulePlanReminders` 都先 `_cancelScheduled()` 再重排，等于把闹钟从系统的批处理队列里摘出来重新排队。专注期每 5 秒一次，45 分钟专注就是 500+ 次「摘出→重排」，**提醒的投递位置被持续推后**。这不是耗电问题，是功能问题。
  3. **叠加国产 ROM**：MIUI / EMUI / ColorOS / OriginOS 的省电策略会冻结后台、清理 AlarmManager。inexact + 被冻结 = 提醒可能直到用户下次打开 App 才补发。这一层代码解决不了，但必须在产品上被承认（见建议 3）。
- **建议**：
  1. **先拍板语义**（放进 §9 R3 的语义决策文档）：提醒是「准点」还是「当天内大致提醒」。两者对应不同的权限与文案，不能含糊。
  2. **若选准点**：manifest 加 `SCHEDULE_EXACT_ALARM`（Android 12+，需用户授权）+ 运行时 `requestExactAlarmsPermission()`，被拒时降级为 inexact 并在设置页显式提示「提醒可能延迟」；`zonedSchedule` 改用 `AndroidScheduleMode.exactAllowWhileIdle`。注意 Play 政策：`USE_EXACT_ALARM` 仅限闹钟/日历类应用，日程提醒应走 `SCHEDULE_EXACT_ALARM` + 用户授权路径。iOS 侧把 `DarwinNotificationDetails()` 补成 `interruptionLevel: InterruptionLevel.timeSensitive`（需 Time Sensitive 能力），否则专注模式下通知会被折叠。
  3. **无论选哪个**：在「日程提醒」开关旁写清实际行为（例如「提醒可能延迟数分钟」），并在首次开启时引导用户把 App 加入系统「自启动/不受限」白名单。**把不可控的部分诚实地告诉用户，比假装准点好。**
- **验证（零成本，本周可做）**：设一条 10 分钟后的提醒 → 锁屏静置 → 记录实际到达时间差；再用 `adb shell dumpsys alarm | grep -i focustrail` 看这条 alarm 的类型是否带 exact 标记。**如果偏差稳定在 1 分钟以上，这一条就该升 P0**（因为它是产品核心承诺）。
- **关联**：A1-04（重排风暴放大了本条）、A3-schedule-02（专注期整体取消）、A3-schedule-11（重排吞边界提醒）——这四条是同一个「提醒送达」主题，建议在 R3 一起拍板、一起改。


---

### 2.2 优化建议

按投入产出比排序。

**立刻做（本批修复）**

1. **A2-01 深色导航**（P1）。这是深色主题下唯一肉眼可见的断裂，改动局限在 `bottom_nav.dart` 的 9 处硬编码色值（含焦点环）。改完在深色下截一张主界面图对比即可验收。
2. **A2-02 提取 `AppPressable`**（P1）。这是 A2 里唯一「现在做省事、以后做要动 5 个文件」的结构性改动。建议一次只替换 2 个调用点（`app_action_row` + `app_action_surface`）验证视觉零变化，再替换剩下 3 个，每个 commit 独立。
3. **A2-04 删死成员**（P2 但零风险）。删 20 个中文字面量 + 2 个死参数，同时让 i18n 扫描少 20 条噪音。**注意**：`AppOverlay.title` 删除后 `sealed class` 只剩空体，可一并删掉 `title` 的抽象声明。
4. **A2-16 提醒准点性**（P1，v3 新增）。这条不是纯代码改动——先做「10 分钟提醒 + 锁屏实测」拿到偏差数据，再拍板准点/非准点，然后才动 manifest 与调度参数。**先测后改**，别先改代码。

**本批修复（低风险批量）**

5. A2-06 移动 `geo.dart` → `domain/services/track_geometry.dart` + 加第 11 条分层规则。纯移动 + 改 import，是「一次投入、永久防回归」。
6. A2-07 / A2-08 布局常量与 Sheet 收口：一起做，因为 `kAppMaxWidth` 和 `_showShadSheet` 都在同一批文件里。
7. A2-12 危险色改 token、A2-14 更新注释、A2-10 删 `lerp`/`copyWith`。
8. A2-05 给 4 个带参数分支（及剩余 const 分支）补 key（纯增量，风险接近 0）。
9. A2-09 `resolveAppLocale` 用上 `supported`（3 行）。

**排到 A3/A4**

10. A2-03 受控值契约：`AppScrubber` 补 `didUpdateWidget` 需要和「撤销/预设」的交互一起验证，建议 A3 走查课表与出发配置时做；`AppSelect` 的受控改造要动调用点，留到 A3 一并看。
11. A2-11 `AppFonts` 测试复位：在 A3 大量跑 widget 测试时更容易暴露串味，届时加 `resetForTest` 并统一到 `flutter_test_config.dart`。
12. A2-15 `OverlayController` 单测：建议作为 A2 收尾的唯一新增测试（与 A1-17 的 IO/Web 契约测试一起提交，形成「先有护栏再改」的顺序）。

**明确不用改（这块是对的）**

- **`AppSegmentedControl` 的纯 Flutter 重写是对的**：文件头把 shadcn 0.61.2 的 `Row(min)` + 无界约束 + `FittedBox` 三者的因果链写清楚了，并且实现了 `_joinedRadius` 对齐 shadcn 的 joined 圆角。这是全仓注释质量的标杆，A3 走查其他组件时应以它为模板，**不要**为了「统一用 shadcn」而回退。
- **`AppSlider` 的受控实现是对的**：`didUpdateWidget` 里那句「拖动回调引起的重建中二者相等，跳过」是正确的解法，A2-03 建议 `AppScrubber` 照抄它，而不是重新发明。
- **`showAppConfirm` 的默认焦点在「取消」是对的**：危险操作的安全默认，且用 `AppButton.autofocus` 表达而非自绘，保持。
- **`showAppToast` 用时间窗口去重而非 Timer 是对的**：注释点明「避免给 widget 测试留下挂起计时器」，这是被 golden 测试教育过的正确取舍。
- **`DesignTokens` 不继承 `ThemeExtension` 是对的**：注释说明「core 层不得为了主题回退引入 Material」，与分层规则 4 一致。
- **`check_layers.dart` 的 10 条规则方向是对的**：只缺 core↔domain 这一条（A2-06），不要重写。

## 3. 批次 A3：features

**范围**：13 个 feature 模块共约 2.1 万行，按 5 个子批并行审查——g1（home + focus_session + settlement）、g2（schedule + party）、g3（archive + cabin + collection）、g4（cozyroom + store）、g5（explore + onboarding + settings）。完整子批报告存于 `docs/archive/review/_work/a3-g*.md`。

**方法**：每模块过「页面 + 状态 + 交互」并做 UI → controller/state → provider → store/repository → DB 全链路对账；已知 A1/A2 问题按编号引用不重报；所有发现均经 Read 核实行号后才落笔。

> v4 新增的 A3-focus-10（60× 演示倍速计入统计）与 A3-schedule-12（iOS 64 条上限/时区）见 §0.6.5；A3-party-05 已撤销。

### 3.1 问题发现（按模块）

#### 3.1.1 schedule（19 文件 / 7909 行）

结构：ScheduleView（日/三日/周网格+全屏）→ ScheduleViewController（视图状态+派生 Provider）+ schedule_actions（写操作+撤销）→ PlanOccurrenceExpander / plan_item_split / PlanReminderPlanner 纯领域引擎 → StreamProvider（planItems/Overrides/sessions/focusTags）→ IoFocusStore 事务 → drift。

- **[A3-schedule-01][P2][lib/app/plan_reminder_coordinator.dart:37-39]** 提醒重排串行链无 catch，且整条通知链路静默吞错（v4 改写）
  - 现象：`_tail = _tail.then((_) => _doReschedule())`，`_doReschedule` 无 try/catch；一旦它抛出，`_tail` 变 rejected，后续 `.then` 全部静默跳过。**但 v3 说的「平台通道抛错」不成立**：`IoNotificationService.schedulePlanReminders` 从 `_cancelScheduled` 到 `zonedSchedule` 整段包在 `try { ... } on Object { }`（`notification_service_io.dart:136-171`），`initialize()` 也全包（`:78-100`），插件异常不会冒泡；`_doReschedule` 的现实可抛点只剩 `ref.read` 在 provider 销毁后调用等边缘情况。
  - 本质原因：两层都没有错误策略——编排层假定「不会抛」，服务层假定「抛了也不用管」。结果是**失败既不会停摆（被吞），也不会被看见（无日志）**。
  - 影响：真正的用户症状不是「提醒永久死亡」，而是「提醒没排上/权限被拒/插件缺失，但用户和开发都不知道」；叠加 A3-settings-02 的假「已开启」开关，用户只能得出「提醒时好时坏」。
  - 建议：① 服务层四处 `on Object {}` 至少 `debugPrint`，并暴露「上次成功排程时间/条数」供设置页显示；② `_tail` 加 `catchError` 作防御；③ 若要上报，统一到 §0.6.6-5 的错误钩子。**不要**只加 `catchError` 就宣布修完——它防的是链毒化，不是静默失败。
- **[A3-schedule-02][P1][lib/domain/services/plan_reminder_planner.dart:35,70 + lib/app/plan_reminder_coordinator.dart:66]** 专注期间提醒被整体取消，错过的触发点不补发
  - 现象：`inFocus` 时 planner 返回空请求 → 通知层取消全部日程提醒；专注结束后重排时 `trigger.isAfter(now)` 把专注期间到达的触发点过滤掉——一次 60 分钟专注覆盖下一个日程的提醒时刻，该提醒静默丢弃（直到下次重复实例）。
  - 本质原因：「专注中不打扰」只实现了「取消」半边，「结束后怎么办」没有决策。
  - 影响：用户按日程安排却收不到提醒，且无任何解释；提醒的可靠性存疑。
  - 建议：`inFocus` 时保留请求但把 `triggerAt` 延后到专注结束时刻，或至少记录被跳过的提醒供专注结算页展示。
- **[A3-schedule-03][P1][lib/features/schedule/controller/schedule_actions.dart:272-278 + lib/domain/services/plan_item_split.dart:134-158]** 「整个系列」改期平移锚点后，保留的完成/跳过覆盖全部错位
  - 现象：把周一实例拖到周三并选「整个系列」时锚点平移 2 天，此后展开的 originalDate 全部平移；`cleanSeriesOverrides` 特意保留的 completionOverride/skippedAt 仍挂在旧 `itemId@originalDate` 键上，旧日期永不再展开——完成/跳过历史等于被清空（首页/日程完成态同步丢失）。**同样被保留但错位的还有 `tagId` 与 `reminderMinutesBefore`**（`plan_item_split.dart:168-173`）：单次改标签/改提前提醒的覆盖也会静默失效。
  - 本质原因：override 键（`itemId@originalDate`）携带日期语义，而系列平移改变了日期轴，键却没随锚点 delta 迁移。
  - 影响：完成/跳过与单次标签/提醒覆盖静默丢失，属数据完整性缺陷；与 A1-02 同级。**归档统计不受影响**（它取自 `sessions`，不读 completionOverride）——v3 的「统计丢失」应删。
  - 建议：`_applyAll` 日期分支平移锚点的同时，把保留类覆盖的 `originalDate` 同步平移 delta（或 `cleanSeriesOverrides` 接收 delta 迁移键），并一并处理 `tagId`/`reminderMinutesBefore` 两类保留行；只修完成/跳过会漏一半。
- **[A3-schedule-04][P1][lib/features/schedule/ui/widgets/schedule_overlap_sheet.dart:31-49,83-87,163-174]** 重叠集群 sheet 内勾选完成：UI 不重建且用 stale 对象反复写库
  - 现象：sheet 只 watch `focusTagsProvider`，occurrence 是打开时的快照；点击勾选后 DB 已写但 UI 不变，第二击仍基于同一 stale 对象计算 `!isCompleted`，重复写同一值，只有关掉 sheet 才能看到结果。对照 `schedule_flexible_sheet.dart:41-43`（watch provider、实时刷新）是正确写法。
  - 本质原因：sheet 与最新状态脱钩，跨层断链。
  - 建议：sheet 改为按日期 watch `scheduleDayOccurrencesProvider(date)`，用 occurrenceId 从最新列表取行数据。
- **[A3-schedule-05][P2][lib/domain/models/schedule_date.dart:29-30]** `daysBetween` 用 `difference().inDays`，DST 春令时日返回 0（锚点平移 delta 出错）；对照 `addDays`（:26-27）用 `DateTime(y,m,d+days)` 构造是 DST 安全的——两者口径不一致正是隐患来源。中国无夏令时，风险限定海外 locale。修法：按 y/m/d 差值计算。
- **[A3-schedule-06][P2][lib/domain/services/timeline_layout.dart:116-133]** 折叠布局的「占用分钟」跨列合并：三日/周视图中 B 列有块会让 A 列同小时空白保持展开，按列折叠的直觉不符。建议按列求占用或至少加注释。
- **[A3-schedule-07][P2][lib/features/schedule/ui/widgets/schedule_week_strip.dart:57-73]** 周条 7 个 family provider + 主视图 1 个，同帧内 `PlanOccurrenceExpander.expand` 至少跑 8 遍；A1-04 的 5 秒快照写会放大为 8 次重展开。建议周条汇总一个「周展开」Provider 复用。
- **[A3-schedule-08][P2][lib/features/schedule/ui/widgets/schedule_editor_sheet.dart:119]** 编辑器提醒初值取系列值（`occurrence?.item.reminderMinutesBefore`）而非生效值（`occurrence.reminderMinutesBefore` 已合并 override），保存 scope=all 会把用户未动过的字段按系列值覆盖回写。
- **[A3-schedule-09][P2][lib/features/schedule/ui/schedule_view.dart:132-155,180]** 全屏入口先改共享控制器 mode=week 再 push，导致全屏页的周条分支（`if (mode == day)`）永不显示——死代码或意图 bug 二选一；且底层页面首帧闪切为周视图。
- **[A3-schedule-10][P2][schedule_view_controller.dart:266-273 / schedule_block_tile.dart:135-138 / schedule_grid.dart:529-532 / schedule_editor_sheet.dart:356]** 跨午夜结束时刻三套格式化口径并存（`25:30` / `01:30` / `24:00`），同一块在不同视图显示互斥。应统一为 `24:00+` 或「次日 HH:mm」。
- **[A3-schedule-11][P1][lib/core/services/notification_service_io.dart:139-146 + lib/domain/services/plan_reminder_planner.dart:70]** 重排先「全量取消」再「只排未来」，已过期未投递的提醒被吞掉
  - 现象：`schedulePlanReminders` 的第一步是 `_cancelScheduled()`（把 payload 以 `schedule:` 开头的 pending 全部 `cancel`），随后逐条 `if (!when.isAfter(now)) continue` 跳过已过期触发点；planner 侧同样 `if (!trigger.isAfter(now)) continue`。于是「触发时刻已经过去、但因 inexact/休眠尚未投递、仍在 pending」的那条会被取消且不再重排。**注意**：`pendingNotificationRequests()` 不含已投递通知，所以「刚投递、已在通知栏」的那条不在取消集合里——v3 的「刚投递也被 cancel」不准确。
  - 复现路径（不需要极端操作）：提醒设在 10:00 → 用户在 09:59:58 做了任何触发重排的动作（专注中的 5s 快照写、改一条日程、点出发、结算）→ 10:00:02 的那次重排把它 cancel 掉，planner 因 `trigger` 已过不再生成 → **该提醒彻底消失，且没有任何日志**。inexact 闹钟（A2-16）让 10:00:00 的投递本来就可能延后，撞上的概率显著上升。
  - 本质原因：重排被实现成「全量取消 + 全量重建」的幂等操作，但「取消」和「重建」不是同一个集合——取消是全部 pending，重建是「未来且未完成」。两个集合的差集（已过期未投递的）就凭空消失了。
  - 影响：用户视角是「日程提醒偶尔不响」，无法复现、无法归因。与 A3-schedule-02（专注期取消）叠加后，提醒可靠性实际上取决于「用户当时有没有在做别的事」。
  - 建议：**改成差量重排**——算出 `pending` 与 `desired` 的差集，只 cancel「不再需要的 id」、只 schedule「新增的 id」、对已存在的 id 不碰。这一个改动同时消掉三个症状：A1-04 的 500 次取消/重排风暴、本条吞提醒、A2-16 的投递位置被持续推后（同一个根因：全量重建）。若短期不做差量，**宽限逻辑必须落在 planner**（`now-grace < trigger <= now` 标记 `deliverNow`，IO 用 `show()` 立即补发）；只在 IO 层保留过期 `zonedSchedule` 会被 planner 的 `:70` 再次过滤，且 inexact 下不保证立即投递。
  - 说明：这条与 A1-04 不是重复——A1-04 说的是「不该重排时重排了」（频率问题），本条说的是「重排本身会丢数据」（正确性问题）。修 A1-04 能降低触发概率，但修不掉机制。


#### 3.1.2 party（4 文件 / 2403 行）

结构：party_create_sheet / party_waiting_view / party_settle_view 三覆盖层 → PartyController（shared 层 Notifier 门面）→ LocalPartySource（内存假数据源，机器人推进，无 DB 是显式设计）→ 与专注页仅 `updateSelfMeters` 单向注入。

- **[A3-party-01][P1][lib/features/party/ui/party_waiting_view.dart:66-71,798-845]** 分享与二维码是纯占位假功能：`_share` 只弹「已生成」toast 无任何分享行为；`_FakeQrPainter` 是固定图案假二维码（注释明示第一期占位）。用户点分享得到成功反馈但什么都没发生。建议至少置灰或标注「即将上线」，避免假成功反馈。
- **[A3-party-02][P1][lib/domain/models/party.dart:5 + lib/features/party/ui/party_waiting_view.dart:73-87,133-160]** 等待厅无超时/失效路径：`PartyStatus.countdown` 是死枚举（数据源从未使用），倒计时只是 UI 局部状态；倒计时中途退出房间停留 waiting、无清理。状态机与 UI 状态分裂。第一期本地原型可接受，但应把 countdown 落到 PartyStatus 或删掉死枚举。
- **[A3-party-03][P2][lib/features/party/ui/party_settle_view.dart:185,233 + shared/party/local_party_source.dart:434]** 结算页本机里程/分钟三套口径并存（`metersEarned` / `effectiveSeconds/60` / `里程÷100` 反推），A1-09 分钟口径问题在 party 的复刻。建议统一取 `_result.session` 一处或在 PartyState 暴露单一 selfMinutes。
- **[A3-party-04][P2][lib/features/party/ui/party_waiting_view.dart:101-107]** `_fire` 硬编码兜底 `tagId: 'tag-work'` 与「任意选第一个标签」——与出发配置的标签选择脱节，标签删空后产生悬空引用。建议沿用 `PendingScheduleDeparture` 同款预填结构。
- ~~**[A3-party-05][P2] 倒计时遮罩不拦截指针**~~（v4 撤销：`ColoredBox` 实际以 `HitTestBehavior.opaque` 参与命中测试，底层按钮不可点；原判断与 A3-focus-08 的黑层覆盖互相矛盾。见 §0.6.3）
- **[A3-party-06][P2][shared/party/local_party_source.dart:225 + lib/domain/models/party.dart:131-140]** 每次 `stateAt` 都生成新快照且 `updatedAt: now`，`==` 含 updatedAt → watch 方全量 rebuild，里程每秒注入时是稳定开销。建议 updatedAt 仅在状态真实变化时更新。
- **[A3-party-07][P2][lib/features/party/ui/party_settle_view.dart:61-79]** 「再来一次/回首页」先 reset 后关层，结算页闪一帧「已结束」占位。交换顺序即可。

#### 3.1.3 archive（15 文件 / 2801 行）

结构：ArchiveView → AnalyticsFilterController + analyticsDataProvider → ArchiveAnalytics 纯函数引擎 → sessionsProvider/focusTagsProvider 流。全链纯派生无越界。

- **[A3-archive-01][P2][lib/domain/services/archive_analytics.dart:362-390,423-435]** 热力图「当日最热标签」全链路死代码：`tagMinutesByDate` 三层 Map + `topTagName` 扫描每次重算，但全仓无 UI 消费（heatmap 卡只用 dateKey/minutes/level/isFuture）。建议删除或接回热力单元格语义提示。
- **[A3-archive-02][P2][lib/features/archive/ui/archive_records_sheet.dart:131-135]** 自定义标签被删后 `tagNames[tagId] ?? ''` 传空串，行标题渲染为空白。改用 `focusTagLabelById`（core/l10n/focus_tag_label.dart:36-37 已有正确兜底）。
- **[A3-archive-03][P2][lib/features/archive/ui/archive_overview_card.dart:93,104,221,226]** 计量单位硬编码英文（`' min'`/`' km'`/`'h'`/`'m'`），同文件 :82 会话数单位已走 ARB，同卡片内中英混杂。
- **[A3-archive-04][P2][lib/features/archive/ui/archive_records_sheet.dart:51-54]** 记录 sheet 对已排序数据二次排序（白做）+ Column 全量渲染数百条记录无虚拟化。建议改 `ListView.builder` + 删重复排序。
- **[A3-archive-05][P3][lib/features/archive/ui/trek_report_view.dart:406]** 会话分钟 `(s/60).round()` 无 `max(1,…)` 下限——A1-09 的又一命中点，修复 A1-09 时一并替换。
- **[A3-archive-06][P3][lib/features/archive/ui/trek_report_view.dart:190-203]** 报告页指标取 trek 聚合列、下方明细按 sessions 过滤——A1-02 在本模块的表现点，不另立编号。

#### 3.1.4 cabin（6 文件 / 2036 行）

结构：base_stats_modal / journal_modal / photo_album_modal 三覆盖层 + cabinStatsProvider/baseOverviewProvider 两个只读聚合。读链干净，写链由 UI 直连 focusStore。

- **[A3-cabin-01][P1][lib/features/cabin/ui/modals/base_stats_modal.dart:344-354、journal_modal.dart:297-316、photo_album_modal.dart:528-548]** 三条写路径 await 无 try/catch/finally：`_saveName` 失败后停在编辑态（可关闭重试，但无取消出口、无错误反馈）；两个 `_save` 失败后 `_saving` 永久为 isBusy，全部静默无反馈。本仓库正确模板在 encounter_book_view.dart:348-374（try/catch/finally + toast），三处应向其对齐；`diary_view.dart:634-660`（表单保存 + toast）更贴近 cabin 场景，可一并参照。
- **[A3-cabin-03][P1][lib/features/cabin/ui/modals/base_stats_modal.dart:53,121 + lib/features/cabin/controller/cabin_controller.dart:143-146]** 同一页面并存两套「总专注时长」口径：「累计专注」大数字取 trek 聚合（totalFocusSecondsProvider），壁炉等级取 sessions 直加（cabinStatsProvider）——A1-02 的同屏表现，两数可互相矛盾。修复应统一到单一 provider。
- **[A3-cabin-02][P2][base_stats_modal.dart:347-351、journal_modal.dart:301-320、photo_album_modal.dart:532-555]** UI 直连 focusStore 写库，写路径完全绕过 controller（cabin 是三个模块中唯一 UI→store 直写的模块），与 A3-cabin-01 互为因果。建议抽 `CabinMutationController` 承载写路径。
- **[A3-cabin-04][P2][journal_modal.dart:384-399、photo_album_modal.dart:333-358]** 删除日记/照片无确认、无撤销、无 toast——误触即永久丢数据。建议确认层或撤销 toast。
- **[A3-cabin-05][P3·待核实][journal_modal.dart:77、photo_album_modal.dart:114]** `catalog.routes.first` 空列表时抛 `StateError`。内置资源正常时不可达，低概率防御缺口。

#### 3.1.5 collection（5 文件 / 1182 行）

结构：souvenir/achievement/encounter 三本册（BookOverlay），解锁状态统一读 souvenirIdsProvider / unlockedEncountersProvider / achievementProgressProvider，无写路径。

- **[A3-coll-01][P2][lib/features/collection/controller/collection_controller.dart:21-32]** `encounterSelectionProvider` 全仓零消费——encounter_book_view.dart:42 实际用局部 setState 自管选择态，与 SouvenirSelectionProvider（真实在用）形成不对称双轨。建议删除或让 encounter 册改用它（与 souvenir 册对齐）。
- **[A3-coll-02][P2][lib/features/collection/ui/encounter_book_view.dart:76-79]** `obtainedAt` 覆盖 map 保留流中最后一条而非最新一条（重走路线重复解锁时展示的获得日期可能偏旧）；同源数据 base_overview_controller.dart:169-175 做了排序取 top2，两处口径不同。建议 map 构建按 obtainedAt 取 max（待核实 watchUnlockedEncounters 排序保证）。
- **[A3-coll-03][P3][lib/features/collection/ui/widgets/encounter_postcard_card.dart:203-204]** 日期解析失败 substring 截断兜底——A1-11 同款，统一治理时一并纳入。

#### 3.1.6 cozyroom（20 文件 / 5651 行）

结构：base_view 是 Riverpod 装配入口，CozyRoomController（ChangeNotifier）watch store 双流驱动 iso_room_canvas 场景；衣柜/收集品/日记/宝箱为覆盖层；CozyRoomRules 纯规则 + CozyRoomStore 接口 + drift/web 双实现。

- **[A3-cozy-01][P1][全仓调用点核实]** 金币收支闭环断裂：earn 侧无任何生产调用点
  - `claimDailyBonus`/`openChest` 全仓只有 store 实现与测试调用，生产代码零调用；`CozyChestRewardOverlay` 只有渲染分支（overlay_host.dart:109-110）没有任何 `open(...)` 调用 → chest_reward_view.dart 整页不可达；`sprite_catalog.dart:81` 的 chest 贴图加载后从未绘制。
  - 后果：coins 唯一入口是 seed 默认 2400，出口是解锁扣款（累计 2100），`unopenedChests` 恒 3 永不消耗，`+200/日`、`+350/箱` 全部死路径。
  - 本质原因：Web 版移植时只搬了规则层与存储层，UI 入口没接——「有引擎没方向盘」。
  - 建议：基地 HUD 接入 `openChest()` → `CozyChestRewardOverlay`，每日奖励挂每日首入基地钩子；若产品决定砍掉该玩法，则删除整条链（页面+overlay 分支+接口+贴图），避免死代码滞留。
- **[A3-cozy-02][P1][lib/features/cozyroom/scene/iso_room_canvas.dart:75,114-119,222]** 角色 idle 浮动动画永久冻结 + 场景每帧空转 setState
  - `_sprites` 字段只读不写（grep 核实），`_onTick` 守卫 `if (!_reduceMotion && widget.active && _sprites != null)` 永假 → `_idleElapsed` 恒 0 → 角色呼吸浮动完全静止；ticker 仍每帧 setState 重建语义子树。
  - 本质原因：FutureBuilder 改造时漏了 snapshot 完成回调里的赋值。改后：FutureBuilder 内 `if (_sprites == null && snapshot.hasData) _sprites = snapshot.data;`。
- **[A3-cozy-03][P2][lib/features/cozyroom/scene/iso_room_canvas.dart:422-428,435-438,440-446]** 反馈气泡的清除 Timer 只挂在触摸手势路径，Semantics/键盘激活路径（ActivateIntent → _activateFurniture）永不调度清除——读屏用户看到永久停留的气泡与弹跳高亮。修法：清除调度收进 `controller.feedback()`。
- **[A3-cozy-06][P2][lib/features/cozyroom/ui/widgets/cozy_room_hud.dart]** 整文件死代码（`CozyRoomHudButton`/`CozyCoinBadge` 零引用，87 行），且自带硬编码浅色（A2-12 延伸）。建议删除。
- **[A3-cozy-05][P3][data/database/tables/cozy_profiles.dart:13 + domain/models/cozy_profile.dart:11 + web_memory_cozy_room_store.dart:26]** seedVersion 默认值漂移：表默认 0 / 模型默认 1 两处字面量不一致（`web_memory_cozy_room_store.dart:26` 引用的是公共常量 `cozySeedVersion`，不是第三个字面量）；当前靠 seeder 显式写 1 掩盖。
- **[A3-cozy-07][P3][lib/data/store/web_memory_cozy_room_store.dart:42-47]** Web store `_emit()` 任何写操作向 4 条流全量广播（IO 走 drift 表级 watch 只发受影响表）——IO/Web 事件粒度漂移，排查「改家具时 profile 也刷」会困惑。
- **[A3-cozy-08][P3][lib/features/cozyroom/ui/wardrobe_view.dart:291-292]** 预览 painter 的 shouldRepaint 依赖未实现 `==` 的 CozyProfile（引用比较），无关流事件触发 220px 重绘。
- **[A3-cozy-04][P3][lib/domain/services/cozy_room_rules.dart:99]** `normalizeDiary` 硬编码 `mood:'开心'` 是从未被消费的死字段——误导性建议删除或注释清楚。
- **[A3-cozy-09][P3·待核实][lib/features/cozyroom/ui/cozy_room_base_view.dart:518-529]** 家具激活后 240ms 延迟开面板无去重，快速连点可能双开（取决于 OverlayAPI.openPage 幂等语义，待核实）。

#### 3.1.7 store（2 文件 / 556 行）

结构：StoreView 订阅 catalog/appState/unlockedRouteIds 三 provider；StoreActions 是 30 行纯转发层，无自有状态。

- **[A3-store-01][P1][lib/features/store/ui/store_view.dart:184-205]** 三个购买动作（解锁单路线/激活 Pro/恢复购买）全部缺失错误边界与防重入：无 try/catch、无 busy、按钮不禁用；连点会重复弹 toast/重复写库，`activateProDemo` 的 `replaceRouteIds`（io_focus_store.dart:422 破坏性整表替换）还存在 `delete-all → re-add` 的短暂空窗。**v4 修正**：`activateProDemo` 传入的是全量目录 id 的超集（`store_controller.dart:24-26`），并发不会「覆盖掉单条购买」——原影响描述过重，真实风险是无错误边界/防重入与空窗。对照组 settings_view.dart:556-566 有完整 try/catch + busy + failed toast——同一动作两处入口质量不一致。修法：`_busy` Set + try/catch/finally，对齐 settings 写法。
- **[A3-store-02][P2][lib/data/store/io_focus_store.dart:426-427 + lib/features/store/ui/store_view.dart:200-205]** restorePurchases 用 unlocked_routes 总行数冒充「恢复的购买数」：集合里混着 activateProDemo 写入的免费路线（A1-05），toast 数字虚高（可达 33）且语义误导。建议文案改「当前已解锁 N 条路线」或接口返回结构化结果。
- **[A3-store-03][P2][lib/features/store/ui/store_view.dart:511 + lib/l10n/arb/app_zh.arb:716,718]** 价格展示硬编码：`'¥${route.priceYuan ?? 0}'` 使 priceYuan 为 null 的付费路线显示「¥0」且可点击解锁；年/月订阅价锁死在 ARB 文案，与 Route.priceYuan 数据模型脱钩。建议订阅价进常量/catalog，null 价格渲染禁用态。
- **[A3-store-04][P3][lib/features/store/ui/store_view.dart:32,83,297-315]** 年/月计费周期切换纯装饰，激活逻辑完全忽略周期参数。Demo 可接受，留痕即可。

#### 3.1.8 explore（7 文件 / 3142 行）

结构：Map-First 首屏 + ExploreController 纯状态迁移（filterRoutes 等纯函数）→ catalogProvider → RouteAccess.isUnlocked（free/isPro/unlockedRouteIds 三分支）→ 出发衔接 selectOrResumeRoute → DepartureConfigOverlay。主链路无断链。

- **[A3-explore-01][P2][lib/features/explore/ui/route_detail_sheet.dart:396-436]** `_handleStart` 无 try/finally：`restartCompletedRoute`/`selectOrResumeRoute` 任一抛出后 `_starting` 卡 true，出发按钮永久 Busy，详情页不可再出发。同文件 settings 的 `_exportJson` 就有 try/finally，写法不一致，对齐即可。
- **[A3-explore-04][P3][lib/features/explore/ui/explore_view.dart:324,355、route_bubble.dart:30-33]** 搜索胶囊/筛选入口/气泡 onTap 均无 Semantics，键盘/读屏不可达（A2-02 的 explore 落点）。
- **[A3-explore-03][P3][lib/features/explore/ui/explore_view.dart:44,186-197]** 气泡锚点不随选中切换重置：切换路线后新气泡先落在旧标记屏幕位置，直到地图下一次投影回报。
- **[A3-explore-02][P3·待核实][route_detail_sheet.dart:162-165]** 进度百分比对 totalMeters==0 无防护（`double.nan.clamp` 返回 NaN 本身，渲染 "NaN%"）；当前 36 条路线均 >0，属防御缺口。
- **[A3-explore-05][P3][explore_view.dart:63-66]** settings/treks 加载瞬间以 defaults 空集渲染，流到达后闪变一次。观察项，不强制改。
- 分层观察：出发动作直调 FocusStore 绕过 controller（route_detail_sheet.dart:411,421），FocusStore 是 domain 门面不构成 DB 越界，但与 settings 已收敛到 SettingsActions 的模式不一致（A3-settings-04 同款），建议随 A3-explore-01 一并下沉。

#### 3.1.9 onboarding（2 文件 / 722 行）

结构：AppShell 按 `hasSeenOnboarding == false` 全屏挂 OnboardingFlow（PopScope 拦截返回）→ OnboardingController.complete() → onboardingSeedProvider → DemoSeeder.seed 写回标记。

- **[A3-onboard-01][P0][lib/features/onboarding/controller/onboarding_controller.dart:20-28 + lib/data/providers_io.dart:292-297 + lib/app/app_shell.dart:37-38,72]** 重播引导必然死锁在引导页：hasSeenOnboarding 永远写不回 true
  - 现象：完成引导的副作用被建模成缓存型 FutureProvider。「完成」是可重复发生的事件：首次 complete() 触发 seed 并缓存结果；用户在设置页重播（settings_view.dart:551-554 置 false）再走完引导时，`ref.read(onboardingSeedProvider.future)` 只返回已缓存的旧 future 不重新执行；而重播这条路径上没有任何代码写回 true（`providers_io.dart:296` 的 seed、`io_focus_store.dart:445` 的 clearAllData、`demo_seeder.dart:517/470` 的 resetDemoData 都会写 true，但重播时一个都不会执行）→ AppShell 在**当次会话**里持续渲染 OnboardingFlow 全屏覆盖，PopScope `canPop:false` 连返回都拦死。杀进程重启后新进程的 seed 会写回 true，但代价是 A1-01 的全表清库——所以用户看到的是「卡死 → 重启 → 数据没了」。Web 侧同理。另：首次完成时 seed 抛错的话，缓存的是错误，重试每次读到同一失败 future。
  - 本质原因：把「事件」建模成「缓存值」；FutureProvider 的语义是一次性派生，不是可重入动作。与 A1-01 是同一根因的两面（A1-01 是「seed 语义过载」，本条是「完成动作依赖 seed」）。
  - 改前 → 改后：
    ```dart
    // 改前（onboarding_controller.dart:25-27）
    state = await AsyncValue.guard(
      () => ref.read(onboardingSeedProvider.future),   // 二次调用只拿缓存
    );
    // 改后（完成动作改为显式幂等写库；seed 与「看过引导」解耦）
    state = await AsyncValue.guard(() async {
      final FocusStore store = ref.read(focusStoreProvider);
      await store.setHasSeenOnboarding(true);          // 可重复调用，幂等
      // 首启 seed 需另立「仅首启」判定（如 appState 尚无数据时）执行，
      // 不能靠「引导完成」事件驱动，否则重播会触发 A1-01 的清库
    });
    ```
  - 关联：修复时**不要**简单改成 `ref.refresh(onboardingSeedProvider.future)`——那会让每次重播都触发 A1-01 的全表清库。应与 A1-01 一起作为「seed 语义拆分」单批修复。
- **[A3-onboard-02][P2][lib/features/onboarding/ui/onboarding_flow.dart:63-72,538,560-575]** 通知权限请求结果被丢弃：`request()` 返回的 status 被忽略后无条件 `_notifyRequested = true`，用户拒绝系统弹窗后引导页仍显示「已开启 ✓」。**不要照抄** settings_view.dart:211-224：它用 `status != denied` 判断，而枚举只有 `granted/denied/unsupported`（`notification_permission.dart:6`），桌面/插件缺失时 `unsupported` 会被误判成「已开启」。正确做法是三分支：`granted → true`；`denied/unsupported → false + 提示 + openAppSettings`。
- **[A3-onboard-03][P2][lib/features/settings/ui/settings_view.dart:551-554,348-355]** 设置页「重播引导」无确认：同一列表里 `_resetDemo`/`_clearAll` 都有 `showAppConfirm`，唯独这个「打断使用 + 潜在清库（与 A1-01 叠加）」的入口没有。应补确认并把后果写进文案。
- **[A3-onboard-04][P3][lib/features/onboarding/ui/onboarding_flow.dart:208]** 失败文案直拼异常 `toString()`（可能含 DB 路径、SQL 细节）给用户，应改错误码/简短描述，原文进日志。

#### 3.1.10 settings（2 文件 / 1622 行）

结构：SettingsView（自建 st-* 组件体系）→ SettingsActions 收口全部持久化动作 → settingsProvider 流回推；主题/语言经 app.dart 单一来源即时生效。

- **[A3-settings-01][P1][lib/features/settings/ui/settings_view.dart:486-532]** JSON 导出不含日程（planItems），且全部读内存缓存、未就绪时静默导出空集
  - payload 覆盖 9 项固定字段（settings/tags/treks/sessions/journals/photos/encounters/souvenirs/unlockedRoutes）+ `appState` 条件项，但**没有 planItems / planOccurrenceOverrides**——用户做了课表提醒后导出备份，日程整域丢失；导出是数据带走的唯一出口（无导入功能，单向）。
  - 全部集合用 `ref.read(x).valueOrNull ?? const []` 读内存缓存：任一流未加载（冷启动直达设置页）时导出空数组且无提示，用户拿到看似成功的坏备份。
  - 建议：导出改 `ref.read(provider.future)` 或 store 权威读取；payload 增加 planItems。
- **[A3-settings-02][P2][lib/features/settings/ui/settings_view.dart:203-225]** 开启「日程提醒」被系统拒后开关静默落回 false（`_update(scheduleEnabled: false)`），无 toast 无「去系统设置」引导——用户视角是「开关坏了」。
- **[A3-settings-03][P3][lib/features/settings/ui/settings_view.dart:407-412,61-66]** 同步时间标签只输出 HH:mm，昨天的同步也显示「14:30」，无法区分「刚刚」与「昨天」。应加日期或相对时间。
- **[A3-settings-04][P3][route_detail_sheet.dart:411,421]** RouteDetailSheet 直调 FocusStore 绕过本 feature controller——与 SettingsActions 收口模式不一致（见 3.1.8 分层观察，同一事项）。
- **[A3-settings-05][P2] 「导出」是单向的、无版本号的、无升级前备份的——它不构成「备份」**
  - 现象：`_exportJson` 产出的 payload 只有 `exportedAt`，没有 `schemaVersion`、没有 app 版本，全仓也没有任何导入入口（A3-settings-01 已记 planItems 缺失与读缓存问题，本条是同一功能的产品层缺口）。同时 `AppDatabase` 的 8 个迁移分支直接 `addColumn` / `createTable` 跑在用户唯一的数据库上（`app_database.dart:69-130`；`from<7` 还会 DROP 旧课表，见 A1-25），**升级前不复制任何备份**。
  - 本质原因：把「导出」理解成「调试用的 JSON dump」，而它在本地单副本、无账号、无云端的架构里实际承担的是**唯一的灾备手段**。这两件事的工程要求完全不同。
  - 影响：① 用户导出的文件**无法导回**——所以它不能恢复任何东西，只能被人工阅读；② 没有 `schemaVersion`，未来即使做导入也无法判断兼容性；③ 迁移失败（缺列、表不存在、磁盘满、中途被杀）时，用户既没有旧库副本也没有可用的导出——**这正是 A1-21 那类迁移守卫问题真正贵的地方**：不是「可能抛异常」，而是「抛了之后没有退路」。
  - 建议：
    1. **迁移前自动备份**（最高性价比）：`onUpgrade` 第一件事把 `focustrail.sqlite` 复制成 `focustrail.v{from}.bak`，保留最近 2 份。约 20 行，覆盖所有 8 个分支，是这套「无云端单副本」架构里最该有的一行防御。
    2. **导出加 `schemaVersion` + `exportedAt` + `appVersion`**，并明确文案：当前导出仅供留档/反馈问题，暂不支持导入（**不要**让用户以为这是可恢复的备份）。
    3. 若要做导入（推荐排到有真实用户之后）：导入按 `schemaVersion` 分流 + 先备份当前库 + 全部走事务，失败即回滚。
  - 说明：这条不改任何用户可见功能，但它决定了「A1-01/A1-23 那类数据丢失事故有没有兜底」。修复顺序上应**先于**任何 schema 变更（A1-14 加索引、A1-23 迁权益都会动 schema）。

#### 3.1.11 home（1 文件 / 1720 行）

结构：单文件纯展示页（无 controller）：品牌栏 + 今日卡 + 未结算恢复卡 + 当前旅程条 + 结伴入口 + 四组横滑策展 + 手记轮换 + 成就三格。数据全靠 `ref.watch`，事件走 OverlayController。

- **[A3-home-01][P1][lib/features/home/ui/home_view.dart:59-62,87,342-357]** `StatefulShellRoute.indexedStack` 使 HomeView 常驻不销毁，而 `_quoteTimer` 每 3.6s `setState` 触发**整页**重建，build 内还顺带重算 `_expandToday`（PlanOccurrenceExpander 对 planItems+overrides+sessions 全量展开）——用户切走 Tab 后定时器与整页重建仍在后台持续。本质：轮换文案只是局部动画，却以整页 rebuild 为载体。建议：轮换下沉到 `_QuoteBlock` 自持 State/ValueNotifier，或用生命周期监听暂停。
- **[A3-home-02][P2][home_view.dart:196,1665-1667]** 恢复卡条件 `snapshot != null && snapshotRoute != null`：快照的 routeId 在目录查不到时（路线下线）整卡静默消失，孤儿快照从此无任何清理/恢复入口。卡内分钟 `max(1, round)` 是 A1-09 的第三落点。
- **[A3-home-03][P2][home_view.dart:95-98,407-454]** 路线 id 硬编码耦合（武功山回退、策展 id 集合）——目录改名/删线后对应卡静默消失，无告警或测试锚点。建议集中到 catalog 层常量并加 seed 校验。
- **[A3-home-04][P2][home_view.dart:203]** UI 直接 `ref.read(focusStoreProvider).clearSnapshot()` 绕过 controller——FocusStore 是 domain 门面不算 DB 越界，但与「动作走 controller」的既定分层不一致（与 A3-explore-04/A3-settings-04 同族）。

#### 3.1.12 focus_session（8 文件 / 4039 行，本批核心）

结构：FocusSessionArgs → autoDispose family FocusSessionController（计时状态机编排：tick/暂停/离场/快照/里程碑/达标/结算，UI 经 FocusSessionState 只读）→ FocusTimerEngine 纯状态机；FocusSessionView（地图层 WebView 真 3D + 原生伪 3D 回退 + HUD + 混音器）；DepartureConfigSheet 两步向导；audio/ 为 App 级 AmbientAudioService 串行副作用队列 + Soloud 后端。

- **[A3-focus-01][P1][lib/features/focus_session/controller/focus_session_controller.dart:477,485 vs lib/domain/services/focus_timer_engine.dart:276-284]** 分心监测关闭时后台离场时长被**全额计入专注**，引擎为该场景写的「不补计」分支是死代码
  - 证据链：`_onAway` 在 `!_monitorEnabled` 时直接 return（不调 onLeave）；`_onReturn` 因 `_awayActive` 未置位也 return；后台期间 Timer 挂起，回前台下一次 `_tick` 的 `deltaMs` 覆盖整个离场时长（60× 演示速度再放大 60 倍）。而 `FocusTimerEngine.onReturn` 明明写了「graceSeconds<=0 || !focusModeSync → 重置 `_lastWall` 丢弃离场时长」，因控制器 gating 该分支永远不可达。**两层语义必有一错**。
  - 建议（以引擎文档「离开 ≤ 宽限计入；> 宽限不补」为准）：`_onAway` 对所有未暂停离场统一走 `onLeave`，是否补计交给引擎判断；`_monitorEnabled` 只控制快照写不写。
  - 影响：专注分钟数的正确性根基；分心监测关闭的用户可以「后台挂机刷时长」。
- **[A3-focus-02][P1][lib/features/focus_session/audio/ambient_audio_service.dart:106-113]** `_hasAnyLevel` 只检查 7/9 通道，漏 `snowwind`、`crickets`（对照 `FocusSessionState.hasAnySound` 是全 9 通道）：混音中只有雪风或虫鸣时走 `setVolumes` 分支而**不触发 `backend.start()`**；若本会话此前后端从未 start 过，Soloud 未初始化时 setVolumes 是 no-op → 彻底静音但 UI 音量图标显示有声（若之前已 start 过，则 setVolumes 有效，不会静音）。修复：补齐通道，取同一常量表。
- **[A3-focus-03][P1][lib/features/focus_session/ui/focus_session_view.dart:167,175 vs controller:222-225]** 每 500ms tick 的整页 rebuild 中重复做重活：`buildCumulativeTrack` 每帧对全部路线坐标 O(n) haversine 重算 + `NarrativeEngine` 每帧新建；而控制器 build 时已构造同一条 `_track` 却未暴露给 UI。**同一病灶还有一处**：controller `:338` 的 `_maybePickMoment` 每 tick 又新建一个 `NarrativeEngine`（v4 补记）。建议 track/NarrativeEngine 在 State 或 provider 层缓存一次。
- **[A3-focus-04][P2][lib/domain/models/active_focus_snapshot.dart]** 快照 schema 缺 `overtimeAccepted`：达标记「继续超时」后杀进程，恢复时「已达目标」询问立即重现。与 A1-21（isPaused 未持久化）同族，随快照 schema 一并补字段。
- **[A3-focus-05][P2][focus_session_controller.dart:518-519,549-555]** `finish()` 失败分支只复位 settling/finished/重启 ticker，但此前已执行 `_audio.stop()` 与 `ScreenAwake.disable()`——失败恢复后屏幕常亮不会回来（`ScreenAwake.enable` 只在 build 调一次）；环境音要分情况——自动音景会在下一次 tick 恢复，**手动混音**则永久静音。`_errorMessage` 无自动清除路径，错误 banner 常驻。
- **[A3-focus-06][P2][focus_session_controller.dart:208]** 会话期配置一次性读取：从 home 恢复卡冷启动直达会话时 settings 流可能尚未 emit，`graceSeconds` 静默落 0 → 分心监测整场禁用（尽管设置里开着）。建议 await firstValue 或 build 内 watch。
- **[A3-focus-07][P2][focus_session_controller.dart:254-264]** 竞态窗口：`finish()` await settle 期间 provider 若被提前 dispose（onDispose 守卫是 `!_finished`，此刻仍 false）会执行 `_persistSnapshot()`；若落在 `SettlementRepository.apply` 的 `clearActiveFocusSnapshot` 之后，home 将出现已结算会话的「未结算恢复卡」，继续将同批里程二次结算（叠加 A1-13 非幂等）。窗口窄；建议 onDispose 守卫加 `&& !_settling`。
- **[A3-focus-08][P2][lib/features/focus_session/ui/departure_config_sheet.dart:156-183,343-380]** 出发倒计时全屏遮罩无退出路径：`_launch` 中 route==null 仅复位 `_launching` 并 return，`_countdown` 停在 **1**（最后一步 `next<=0` 分支不 setState），黑色全屏层覆盖关闭按钮，页面永久卡死。低成本修法：route==null 时复位 `_countdown = null`。
- **[A3-focus-09][P2] 计时缺「区间对账」，A3-focus-01 的补分支只能修一半（v4 修正公式）**
  - 现象：`FocusTimerEngine` 的时长完全靠 `tick` 里的 `delta = wallNow - _lastWall` 累加（`focus_timer_engine.dart:149-176`），`_lastWall` 是唯一时间锚点，且 `tick` 对 `delta` **没有任何上限**。`startedAt` 被存下来只用于快照与展示，从不参与计算。因此「实际专注了多久」取决于「tick 有没有按时被调用」，而不是「现在几点、从几点开始」。
  - 本质原因：把「单调累加」当成了计时。累加模型在三种情况下必然漂移：① tick 被系统挂起（后台/Doze/进程冻结）→ 下一次 delta 吞掉整段；② 用户改系统时间（回拨/前拨）→ delta 为负被 `max(0, …)` 截断，或为巨大正值被全额计入；③ 倍速切换（`speedMultiplier` 会话内可改）→ 用「当前倍速」乘总时长重算不可能。**但 v3 的「历史区间用当前倍速」不成立**：控制器在切倍速前先 `tick(_now)` 固化上一段（`focus_session_controller.dart:432-440`），历史区间并未错算；错算只会由文档建议的 `(now-startedAt)*speed` 公式引入。
  - 影响：A3-focus-01（离场全额计入）、B2-02（Web 同款）、A1-09（分钟口径）都在修「数字怎么算」，但即使口径全统一，上面三种情况仍会让同一个会话在不同设备/不同时刻算出不同时长。**这是产品数据的地基**——里程、成就、连续天数、结算海报全挂在它上面。
  - 建议（架构级，成本比想象低）：
    1. **建立区间不变式（不要用「当前倍速 × 总时长」）**：`effectiveSeconds = Σ (segmentEnd - segmentStart) × multiplier_i - pauseSeconds - awayExcludedSeconds`。任何一次 `resume` / `restore` / 生命周期回前台，都用「上次检查点 + 本段墙钟差」对账一次，偏差超过阈值（如 2s）就记一条诊断；进程死亡后用 `min(now - checkpoint, cap)` 保守恢复。
    2. **离场区间化**：`_awaySince` 已经是区间起点，补一个 `awayExcludedSeconds` 累计；`onReturn` 时把 `now - _awaySince` 按语义（计入/不计入/超宽限暂停）一次性结算，**不依赖 tick 是否被调用**。注意：A3-focus-01 的「让 `_onAway` 无条件调 `onLeave`」在生命周期回调正常触发时**已经能修掉后台全额计入**（`onReturn` 会重置 `_lastWall`），不是「只让分支可达」；它修不了的是时钟回拨、进程被杀、倍速切换。
    3. **倍速记录成区间**：`(fromSeconds, multiplier)` 列表，或在切倍速时把已累计值固化、之后按新倍速累加（现有 `baseEffectiveSeconds` 已是雏形，只是只用于快照迁移）。
  - 说明：这条不是「新增 bug」，而是把 A3-focus-01 / B2-02 / A1-09 三条的**修法方向**从「补分支、统口径」提升到「补不变式」。若只按 v2 的修法做，口径会统一，但后台挂机仍可刷时长。
- 已知项引用：A1-04（5s 快照写）、A1-09（分钟口径）、A1-11（io_focus_store.dart:77 同款 substring）、A1-13、A1-17、A2-07（departure_config_sheet.dart:250）、A3-focus-09（计时不变式，本模块的架构级建议）。

#### 3.1.13 settlement（1 文件 / 1454 行）

结构：单文件结算页（无 controller），`SettlementOverlay(result:)` 直入、key=session.id；首屏按 moments 是否为空二选一；海报走 renderSharePosterPng + 预览 + 保存/分享。

- **[A3-settle-01][P2][lib/features/settlement/ui/settlement_view.dart:95,124,74-76,313-317]** 「有拾光」两套判定不一致：首屏分支用 `result.moments`，Continue 按钮文案与 goCabin 用 `newlyGeneratedJournals || newlyCapturedPhotos`——native store 两者同批产出不会分裂，但 Web 内存 store 的 A1-17 场景下会出现「按钮说去拾光袋、页面没有拾光卡」的错位。建议统一以 `moments` 为准。
- **[A3-settle-02][P2][settlement_view.dart:72-73]** `streakDays ?? 5`：A1-16 同源问题在结算页复现——appState 流加载瞬间显示 streak=5 假数据，应回落 0 或等待。
- **[A3-settle-03][P2][settlement_view.dart:1450-1454]** `_hexColor` 对 palette 十六进制串直接 `int.parse(radix:16)`，坏值抛 FormatException 崩整页。当前 palette 来自内置 catalog 可信，内容外置/云端化即踩雷；建议 tryParse + 回退色。

### 3.2 纵向数据流核对总结论（13 模块全量）

| 模块 | 读链 | 写链 | 结论 |
|---|---|---|---|
| schedule | ✅ 无断链（expander/split/cleanup 三处 override 键语义一致） | ✅ actions→FocusStore 事务→StreamProvider 回灌闭环 | 唯一裂缝：A3-schedule-03 锚点平移不迁键；tag manager sheet 在 UI 层直连 focusStoreProvider（同层调用非越界，建议收敛） |
| party | ✅ 链路短且自洽（无 DB 是显式设计） | ✅ 校验在 PartyController._requireActive | 缺房间超时路径（A3-party-02）；重复加入/满员/禁删房主/结算容错均正确 |
| archive | ✅ 纯派生无越界，filter==/hash 保证 Provider 复用 | —（无写路径） | 无断链 |
| cabin | ✅ 读链干净，徽标计数与档案页分母口径一致 | ❌ UI 直连 focusStore 且无错误处理（A3-cabin-01/02） | 断链风险 100% 在写侧 |
| collection | ✅ 三册解锁状态同源 Provider，分子分母与基地页一致 | —（无写路径） | 无断链；仅 encounter 选择态双轨（A3-coll-01） |
| cozyroom | ✅ UI 全部经 controller→store 接口→双实现，零越界 | ✅ 金币三写点全部单事务，无双花路径 | IO/Web 漂移仅 seedVersion 默认值与 emit 粒度两处小项 |
| store | ✅ unlockRoute 展示态统一走 RouteAccess.isUnlocked | ⚠️ StoreActions 零逻辑透传，错误边界/幂等无人负责（A3-store-01） | 分层正确、职责缺失 |
| explore | ✅ 目录/解锁/搜索主链路无断链 | ⚠️ 出发直调 FocusStore 绕过 controller + 无异常兜底 | A3-explore-01/04 |
| onboarding | ❌ 重播完成路径断链（A3-onboard-01，P0） | ❌ 同左 | 首启路径正确、重播路径死锁 |
| settings | ✅ 主题/语言/危险操作主链路完整 | ✅ SettingsActions 收口，invalidate 集合精确 | 弱点仅在导出读缓存（A3-settings-01） |
| home | ✅ watch 全有 valueOrNull 兜底，恢复卡增删由 appState 流驱动 | ✅ discard→clearSnapshot→watch 即时消失 | 无断链；A3-home-01 是性能问题非断链 |
| focus_session | ✅ UI 经 FocusSessionState 只读，args==/hash 只取关键字段 | ✅ settle 单事务（trek upsert 非 replaceAll）、引擎分层清晰 | 唯一竞态缺口 A3-focus-07（dispose × settle）；A3-focus-01 是计时口径语义冲突 |
| settlement | ✅ 展示与落库同源（同一份 SettlementResult 直入） | ✅ 入口幂等（key + _settling 守卫 + closeIfContains） | native 路径无断链；口径分裂仅在 Web 实现（A1-17/A3-settle-01） |

### 3.3 「明确不用改」确认清单（防止后人误重构）

**schedule**（13 条，摘最关键的）：
1. `addDays`/`dateOnly` 用 `DateTime(y,m,d+days)` 构造是 DST 安全的——勿「优化」成 `add(Duration(days))`（那才会引入 23/25 小时日）。
2. `occurrenceId = itemId@originalDate` 稳定键 + expander 双循环 `putIfAbsent` 去重——窗口外改期进入窗口的实例不会重复，勿改键格式。
3. `_applyOverrideMutations` 先 upsert 后 delete：split 场景两个 id 集不相交，顺序无碍——勿按直觉「统一顺序」。
4. `PlanOccurrenceOverride.copyWith` 的 `clearXxx` 显式清除位（三态靠 flag 区分）是本文件最容易被「简化」掉的机制，勿动。
5. 撤销命令捕获改动前快照再原样回写、`_thisAndFuture` 拆分失败降级「整个系列」，都是刻意行为。
6. 完成态优先级链「跳过 > 手动 > 实际达标 > 部分 > 待执行」是产品语义，勿按布尔简化。
7. 拖拽期间禁滚动物理 + 320ms 吞 tap 防误触、grabOffset 与 start 钳制，勿移除。

**party**（8 条，摘最关键的）：
1. `addMember` 重复/满员幂等、`removeMember` 禁删房主——异常路径已正确处理。
2. 结算页对 party==null 的占位兜底与 teammates 字段缺失 fallback 已到位。
3. 用 postFrame 冻结机器人里程（非 initState 直改）写法正确，勿内联。

**archive**（8 条，摘最关键的）：
1. `ArchiveRangeWindow` 只产结构化边界、展示串由 archive_l10n 还原的分层——勿把 l10n 串塞回引擎。
2. `sessionDateKey` 归结束日本地日 + `parseIsoLocal` 统一 toLocal——跨午夜归属口径全仓一致，勿改。
3. `AnalyticsFilter` 的 `clearSelectedBarKey` sentinel 模式正确解决 copyWith 置 null 问题。
4. 热力图色阶基于 token 的 alpha 阶（archive_heatmap_card.dart:191-204）是 A2-12 的可参照实现，勿动。

**cabin**（7 条，摘最关键的）：
1. `_compareDatesDesc` 把 null/无效时间恒排末尾（不冒充最新），勿改成 null 比较 crash。
2. `journal_presets.dart` 中文持久化值 + ARB 展示映射是数据/展示分离的正确范式，勿把存储值改英文。
3. 图片统一 `cacheWidth` + errorBuilder 兜底——图片加载实践正确。

**collection**（7 条，摘最关键的）：
1. 未解锁纪念品/奇遇的防剧透隐藏与解锁闸门逻辑正确。
2. `_savePostcard` 的 try/catch/finally + 权限细分提示是本仓库异步写路径的标杆，A3-cabin-01 修复以此为模板。
3. 明信片 painter 是屏显与导出 PNG 的单一来源，勿拆散。

**cozyroom**（10 条，摘最关键的）：
1. `CozyRoomController._watchStore` 的 onError 降级、换绑先 cancel、dispose 防护——竞态处理正确。
2. drift store 的 openChest/unlockCollectible 事务内先读后写 + `insertOrIgnore` 防重复，勿改成局部 update。
3. Web `_serial` 队列吞错续跑是刻意设计（后续操作不被前一个失败卡死），勿「修复」为透传。
4. 场景命中检测顺序与绘制 depth 排序一致，热区与视觉层序对齐，勿单独调整某一侧。
5. `CozyRoomSpriteLoader` 资源管理无泄漏（失败 Future 不缓存支持重试）。
6. `collectibles_view` 的 `_unlock`（busy 防重入 + 全结果枚举 + try/catch）是本模块异步动作范本。

**store**（6 条，摘最关键的）：
1. `StoreActions` 的存在本身是正确的分层——需要增强的是它的职责（错误/幂等），不是删掉它。
2. `RouteAccess.isUnlocked` 统一判定勿在 view 内联重写；`_ProCard` isPro 禁用态自洽。

**explore**（8 条，摘最关键的）：
1. `filterRoutes` 等纯函数设计（零副作用、可单测、与 Web 对齐）——勿搬回 Widget。
2. 地图交互互斥（`mapInteractionAllowed` + `TrailMap(active:)`）保证同屏单实例可交互，机制干净。
3. 详情页大图 `cacheWidth: 1080` / 缩略图 160——解码尺寸有界，无内存隐患。
4. 里程碑浮点容差（`km*1000-1`）与 `(difficulty-1).clamp(0,4)` 防御是有意为之。
5. onboarding 恒定深色配色是设计意图，勿接 DesignTokens。

**settings**（10 条，摘最关键的）：
1. `clearAllData` 后手动 invalidate 的正是五个非流式 cozy provider，invalidate 集合是精确的，勿「补齐」成全量。
2. 危险操作确认框 destructive 语义与文案严重度匹配；`_StSeg` 的 Map 字面量保序勿改排序。
3. `displayNickname` 空串回落默认名保证了 `nickname.characters.first` 不对空串抛错。

### 3.4 批次小结

- **P0：1 条**（A3-onboard-01 重播引导死锁——与 A1-01 同根因，应作为「seed 语义拆分」单批修复）。
- **P1：16 条**（schedule 4 / focus_session 3 / home 1 / cabin 2 / cozyroom 2 / store 1 / settings 1 / party 2）。**v3 新增 A3-schedule-11**，与 A1-04/A2-16 同属「提醒送达」主题；**v4 将 A3-schedule-01 降为 P2**（因果链改写为静默失败/可观测性），故 schedule 由 5 变 4。六个主题性规律：
  1. **「计时/口径正确性」类**（A3-focus-01、A3-schedule-03、A3-cabin-03、A3-party-03、A3-archive-05）：专注分钟与 override 键语义是产品数据的根基，与 A1-02/A1-09 同族，应合并成一批「数据口径统一」处理；A3-focus-01 需先由产品拍板「离场计不计」再改代码。
  2. **「异步写路径无错误边界」类**（A3-cabin-01×3、A3-explore-01、A3-store-01、A3-schedule-01、A3-focus-05/07/08）：await 后复位状态不进 finally、异常不上报、竞态窗口无守卫。全仓有正确模板（encounter_book_view.dart:348-374、settings_view.dart:556-566），可以一次批量对齐。
  3. **「接线缺失」类**（A3-cozy-01/02、A3-store-01 的一半、A3-settings-01 的 planItems）：引擎和存储都对，UI 入口/字段没接上——移植自 Web 的功能只搬了一半。修复便宜（半天内），优先做。
  4. **「常驻后台浪费」类**（A3-home-01、A3-focus-03、A3-schedule-07）：indexedStack 常驻 + 每秒级 setState 放大重活。单独一批做性能收口。
  5. **「提醒送达」类（v3 新增，v4 扩展）**（A1-04、A2-16、A3-schedule-02、A3-schedule-11、A3-schedule-12、A3-schedule-01）：症状一个根因——重排是「全量取消 + 全量重建」，且建在 inexact 闹钟上、失败全静默。频率问题（A1-04）、正确性问题（A3-schedule-11）、平台能力问题（A2-16）、语义问题（A3-schedule-02）、平台限额/时区（A3-schedule-12）、可观测性（A3-schedule-01）叠在一起，用户看到的就是「提醒偶尔不响」。建议合并为一批，用「差量重排 + 准点决策 + 上限/时区 reconcile + 最小日志」四个动作收口。
  6. **「演示态污染」类（v4 新增）**（A1-24、A3-focus-10）：seed 假历史与 60× 演示会话都写入真实 `sessions`/`treks`，没有 `isDemo` 区分。应作为「发布门禁」单列（§0.6.6-4），而不是逐条修数字。
- **P2/P3：约 59 条**（76 − 1 P0 − 16 P1），以死代码（archive topTagName、cozy_room_hud、encounterSelectionProvider）、i18n 兜底（单位硬编码、空标签名）、UX 细节（删除无确认、权限拒绝静默、假分享功能）为主，见各小节。
- 各子批完整报告（含全部「不用改」清单与已否决疑点附录）在 `docs/archive/review/_work/a3-g1..g5.md`。

## 4. 批次 A4：app + Flutter 全局架构

**范围**：`lib/app/` 全部 14 个文件（916 行）+ `lib/main.dart` + `lib/shared/`（3 个子目录 + route_access）+ `tool/check_layers.dart` 与两张 allowlist 基线 + `test/` 覆盖分布；在此之上做 Flutter 侧全局架构收尾。

**方法**：通读 app 层全部源码后，沿「通知点击 → 冷启动 → 出发 → 专注 → 返回键」和「分层规则的每一条声明」两条线做核实（grep 验证消费方与依赖方向，不凭注释下结论）。

### 4.1 实际架构图（不是文档声称的）

**启动与外壳**（依赖自上而下）：

```
main.dart
 └─ ProviderContainer（音频 warmUp 后交给 UncontrolledProviderScope）
     └─ FocusTrailApp (app/app.dart)
         ├─ ShadApp.router ── theme/darkTheme: AppShadTheme（app/theme/）
         │                     ← 颜色全部由 DesignTokens（core/theme/）派生
         ├─ DesignTokensScope ── 直接选 tokens.light / tokens.dark
         │    （与上面 ShadApp 的 themeMode 是两套并行的深浅判断，
         │      目前都从同一个 appThemeModeProvider 派生，靠纪律保持一致）
         ├─ AppFonts.applyLocale（builder 内，全局静态，见 A2-11）
         └─ NotificationBootstrap ── 通知点击 → pendingScheduleDeparture
              │                       → closeAll → router.go(explore)
              └─ AppFrame（430dp 画框，A2-07）
                   └─ GoRouter（app/router.dart，StatefulShellRoute × 5 Tab）
                        └─ AppShell（Stack）
                             ├─ 5 个 Tab 内容（StatefulShellBranch 保活）
                             ├─ BottomNav（explore 时可隐藏）
                             ├─ OverlayHost ← overlayControllerProvider
                             └─ OnboardingFlow（hasSeenOnboarding=false 时盖满）
                             ↕ AppShell 常驻 watch planReminderCoordinatorProvider
                               （6 路 ref.listen → 通知重排，appState 全量监听 = A1-04）
```

**状态与数据流**（纵向）：

```
features/** UI
 ├─ watch Riverpod providers ──────────── UI 只读派生结果
 │   ├─ data/providers.dart ──── 唯一数据网关（规则 9 强制）
 │   │    ├─ 13 仓库 → drift 16 表（IO）/ 内存实现（Web）
 │   │    └─ 6 个 store 门面（IoFocusStore / WebFocusStore …）
 │   ├─ app/derived_providers.dart ── 跨 feature 派生（trek 聚合/成就/解锁，
 │   │    3 个 feature 经 layer_allowlist 基线反向 import，见 A4-03）
 │   └─ domain/services 引擎 ──── 纯函数，UI 与 provider 共同调用
 ├─ core/widgets + core/overlay ── 组件与覆盖层原语
 └─ shared/map（地图运行时）+ shared/party + shared/painting
      └─ import core + domain + l10n/generated（规则未覆盖，见 A4-04）
```

**关键机制的真实闭环**（核实过，不是声称）：

- **专注会话**：`focusSessionControllerProvider` 是 `autoDispose.family`（`focus_session_controller.dart:135`），引擎/ticker 生命周期挂在 controller 而非 widget；覆盖层被关闭（含返回键 `closeTop`）→ widget 卸载 → 无 watcher → controller dispose → `ref.onDispose` 落快照（`:254-264`）→ `appState.activeFocusSnapshot` 供下次恢复。返回键中途退出专注不会丢会话，这条链路成立。
- **通知点击**：冷启动等待 `planItemsProvider.future` 首帧数据再匹配（`notification_bootstrap.dart:61`，有 `mounted` 防护），预填出发配置后跳 explore。
- **提醒协调**：串行化 `_tail` 防并发重排（`plan_reminder_coordinator.dart:23,37-39`）——启动期的幽灵提醒问题已处理；剩余问题是 A1-04 的监听粒度。

### 4.2 分层名实相符评估

| 层 | 名实相符？ | 说明 |
|---|---|---|
| `domain/` | ✅ | 零 Flutter/drift 依赖（A1 已验证），38 模型 + 24 服务全是纯 Dart |
| `data/` | ✅ | IO/Web 双实现 + `providers.dart` 单网关，features 零 drift 直连 |
| `features/` | ✅（边界有 4 条基线） | 互相零 import（规则 2 全绿）；→app 有 4 条基线未清（A4-03） |
| `core/` | ⚠️ 不是叶子 | geo.dart 反向依赖 domain（A2-06），分层规则缺这一条 |
| `app/` | ✅ 实为 application 层 | 组合根 + 2 个业务协调器 + 派生 provider，职责合理但混进了 dev 专用代码（A4-02） |
| `shared/` | ⚠️ 名字含糊 | 实际是「平台适配基建」（地图运行时/poster painter/本地派对）+ 1 个放错位置的纯领域助手（route_access.dart，见 A4-03）；依赖 l10n 无规则约束（A4-04） |
| `dev/` | ✅ | 规则 8 强制隔离，非 dev 文件零引用 |

**总体结论**：四层骨架名实相符，方向是健康的；欠账集中在三处——core 的叶子性（A2-06）、shared 的规则真空（A4-04）、features→app 的 4 条基线（A4-03）。都不需要「重构」，只需要「归位 + 补规则」。

### 4.3 问题发现

#### [A4-01][P1][lib/app/notification_bootstrap.dart:33,55 / lib/core/services/notification_service_io.dart:22] 通知 wire 格式散落 4 个文件，`schedule:` 前缀有两份定义

- **现象**：`itemId@date` 的 `lastIndexOf('@')` 解析出现在三处——`io_focus_store.dart:521`、`web_focus_store.dart:617`、`notification_bootstrap.dart:55`（前两处 A1-10 已记录为 IO/Web 重复，本批确认 **app 层还有第三处**）；`'schedule:'` 前缀则在 `notification_service_io.dart:22`（公开常量 `schedulePrefix`）与 `notification_bootstrap.dart:33`（私有 `_prefix`）各定义一份。Planner 侧的 payload 构造是第四处消费这个格式的地方。
- **本质原因**：`occurrenceId` 的 wire 格式（`itemId@yyyyMMdd`）是一个跨层契约（domain 生成 → 通知服务编码 → app 层解码 → store 层解析 override），但没有任何一处单一事实源；每层各自手写解析。
- **影响**：改一次 id 格式（比如 occurrenceId 改用别的分隔符、日期桶前缀）要同步改 4 个文件 5 个位置，漏一处就是「提醒点进去找不到条目」或「override 改错日期」这类静默故障。`_prefix` 与 `schedulePrefix` 已经在事实上漂移风险中——一个是私有常量，一个是公开常量，全靠两边都写 `'schedule:'` 字面量才相等。
- **建议**：① `PlanOccurrence` 模型旁提供 `parseOccurrenceRef(String ref)` / `buildOccurrenceRef(...)`（domain 层，IO/Web/app 三处共用）；② `schedule:` 前缀只保留 `notification_service_io.dart` 的公开常量（或上移到 `core/services` 的公共位置），`notification_bootstrap` 引用它。两处都是纯归位，无行为变化。

---

#### [A4-02][P2][lib/app/app.dart:23-39] dev 专用 `ThemeModeController` 留在生产 app 层

- **现象**：`themeModeProvider`（手动 toggle）的消费方只有 `lib/dev/theme_preview_page.dart` 和 `test/widget_test.dart`；生产主题单一来源是 `appThemeModeProvider`（读 settings 持久化）。两者同名只差一个 `app` 前缀，且 `themeModeProvider` 的 toggle 对生产 UI **零效果**。
- **影响**：① 读 `app.dart` 的人需要自行判断哪个才是真主题源——注释解释了，但两个 Provider 同文件并存本身就是陷阱；② 违反仓库自己定的规则 8 精神（dev 用途进 `lib/dev/`）。
- **建议**：把 `ThemeModeController` + `themeModeProvider` 整体移到 `lib/dev/`（theme_preview_page 与 widget_test 改 import）。17 行纯移动。

---

#### [A4-03][P2][tool/layer_allowlist.txt] features→app 的 4 条基线可以清零，路径都是「归位」而非「重构」

- **现象**：基线共 4 条——3 个 feature import `app/derived_providers.dart`（cabin controller、cabin modal、collection view），1 个 import `app/app_tab_scope.dart`（explore_view.dart:8）。
- **本质原因**：`derived_providers.dart` 名义在 app 层，实际是**跨 feature 的数据派生**——按本仓库自己的分层语义它属于 data 层的 provider 面（和 `data/providers.dart` 同类）；`AppTabScope` 是个 InheritedWidget，它的消费方在 features，定义却在 app 层，而它的同类（`AppTab` 枚举）在 `core/navigation/`。
- **影响**：规则 7（features 禁止 import app）永远有 4 条豁免在跑，规则的威慑力打折；每个新 feature 都可能再抄一次「从 app 拿派生值」的路径。
- **建议**：① `derived_providers.dart` → `data/derived_providers.dart`（它 import 的全是 data providers + domain 引擎 + shared/route_access，无 UI 依赖，移动零风险）；② `app_tab_scope.dart` → `core/navigation/`；③ 两步做完跑 `--update-baseline` 确认基线清空，然后**删除 layer_allowlist.txt**——「最终本文件应为空」是文件头自己写的目标，这一步让它达成。规则 7 从此无豁免。

---

#### [A4-04][P2][lib/shared/map/*.dart] shared 层依赖 l10n 生成代码与 core→domain 链，是分层规则的第二块真空

- **现象**：`shared/map` 多个文件 `import '../../l10n/generated/app_localizations.dart'`；shared 同时 import `core/utils/geo.dart`（其本身反向 import domain，A2-06）。而 `check_layers.dart` 规则 10 只写了「domain / data 禁止 import l10n」——shared 对 l10n 的依赖**既没有被允许也没有被禁止**，处于规则真空。
- **本质原因**：规则 10 的意图是「领域层只产出类型化值，文案留在 UI 侧」，但 `shared/map` 实际承担了「地图上的用户可见标注」这类 UI 职责，它不是 infrastructure，叫 shared 是历史命名。
- **影响**：① l10n 边界的真实形状与文档不符——新人在 shared 里继续加文案不会被任何工具拦截；② `check_layers.dart` 的规则集覆盖不了第 7 个目录（dev 有规则 8，shared 没有）。
- **建议**：不搬家（shared/map 体量大、是合理的 platform 适配层），补两条低成本约束：① `check_layers.dart` 增加规则 **12**（规则 11 已被 A2-06 的 core→domain 占用）：`lib/shared/**` 的跨层 import 必须显式列入允许清单——至少把「shared 允许 import l10n」写成显式声明而不是默认放行；② `shared/route_access.dart` 只 import domain，是纯领域助手，移到 `domain/services/route_access.dart`（与 A2-06 的 geo 同批做，都是「归位」）。

---

#### [A4-05][P2][lib/app/plan_reminder_coordinator.dart:21-35] 纯副作用协调器用 `Notifier<int>` 承载，state 恒为 0 且无消费方

- **现象**：`PlanReminderCoordinator extends Notifier<int>`，`build()` 返回 `0`，state 从不变化、全仓无人读这个 int——它是靠 `AppShell` 常驻 `ref.watch(provider)` 维持存活的**监听集线器**，`int` 是为了满足 Notifier 签名的占位。
- **本质原因**：Riverpod 2.x 没有「无状态的可存活监听器」一等表达，于是借了 Notifier 的壳。
- **影响**：读代码的人会先去找「这个 int 是什么」；任何 `ref.listen` 该 provider 的地方会被无意义的重放事件误导（当前无此用法）。属于「签名撒谎」的最轻量版本。
- **建议**：二选一——① 保持现状，把类注释改成「state 是占位，勿消费」；② 改为普通类 + `Provider<PlanReminderCoordinator>`（provider 内部 `ref.listen` 同样可用，state 概念消失）。②更诚实，改动约 10 行。**注意**：无论哪种，`appStateProvider` 那一路监听按 A1-04 收窄字段，不要在本次顺手改（避免一次 commit 混两个语义）。

---

#### [A4-06][P2][test/app/ 只有 1 个文件] app 层两个业务协调器零直测

- **现象**：`test/app/` 仅 `app_locale_test.dart`。`PlanReminderCoordinator`（重排串行化 + 6 路监听）与 `NotificationBootstrap`（冷启动 payload 匹配 + `itemId@date` 解析 + 跳转副作用）没有直接单测；`pendingScheduleDeparture` 只在 `schedule_editor_test.dart` 里被当工具消费。
- **影响**：payload 解析（A4-01 的三处重复之一）和行为分支（item 不存在、override 缺失、冷启动竞态）全靠手工走查；A4-01 收敛成共享解析函数后，正好需要这层测试锁行为。
- **建议**：与 A4-01 同批补 `test/app/notification_bootstrap_test.dart`（纯逻辑部分：payload → item/occurrence 匹配），协调器的串行化已有 `_tail` 模式可仿照 `OverlayController` 的测法（A2-15）。这是 A4 收尾建议的唯一新增测试。

---

#### [A4-07][P2][lib/main.dart:12] `ProviderContainer` 无 onDispose、无错误处理入口

- **现象**：`main()` 创建容器后直接 `runApp`，没有 `container.dispose`（进程退出自然回收，无害），也没有挂 `ProviderContainer` 级的未捕获异步错误钩子。
- **影响**：危害接近零——单 Activity 应用生命周期内不 dispose 是社区常态，不构成问题；列在这里只是因为「全局收尾」审到过、给后续接入崩溃上报（如需要）留一个锚点。
- **建议**：**不修**。若未来接崩溃上报，在容器创建处统一挂 `FlutterError.onError` / `PlatformDispatcher.instance.onError`。

### 4.4 应该存在但缺失的抽象

1. **`OccurrenceRef` 解析/构造**（A4-01）——唯一一个跨三层复用的 wire 契约，最值得补。
2. **`AppPressable`**（A2-02，本批再次确认其必要性：A3 五个子批报告里涉及的每个可点表面都在各自手写按压反馈）。
3. **主题双系统的同源守卫**：`DesignTokensScope`（app.dart 手动选）与 `ShadApp.theme`（AppShadTheme.light/dark 由 themeMode 选）是两套并行的深浅判断，目前靠「都从 `appThemeModeProvider` 派生」保持一致。**不建议抽象合并**（两库类型不兼容，注释已写清因果），但可以在 `AppShadTheme` 增加 `static ShadThemeData of(AppThemeMode mode)` 并让 app.dart 两处都从同一个 switch 出发——把「靠纪律」变成「靠结构」。成本 5 行。

### 4.5 过度设计 / 应删除的抽象

| 项 | 位置 | 判定 |
|---|---|---|
| `ThemeModeController` | `app/app.dart:23-39` | 移 dev/（A4-02） |
| `dailyFocusMinutesProvider` | `app/focus_metrics.dart` | 删除（A1-08 已记） |
| `Notifier<int>` 的假 state | `plan_reminder_coordinator.dart` | 语义化或改 Provider（A4-05） |
| `AppOverlay.title`（16 个子类 / 20 个中文字面量） | `core/overlay/overlay_controller.dart` | 删除（A2-04 已记，A3 各子批再次确认无消费） |
| `shad_color_scheme.dart` 的 stringly-typed custom 色 | `app/theme/shad_color_scheme.dart:40-48` | **保留**——这是 shadcn API 的约束所致，文件注释已说明「不新增 DesignTokens 字段」的理由，别动 |

### 4.6 明确不用改（这块是对的）

- **返回键 × 专注会话的闭环**：`autoDispose.family` controller + `onDispose` 落快照 + `restoredSnapshot` 恢复（4.1 节已核实），返回键退出不丢会话，设计成立。
- **`AppShell` 的 `PopScope` 语义**：`canPop: overlay.isEmpty && !showOnboarding` + `closeTop()` 一次关一层，与覆盖层栈（core/overlay）严格对应，Android 返回行为正确。
- **`routerProvider` 的生命周期**：`ref.onDispose(router.dispose)` 挂了；覆盖层一律不走路由（注释 §3 规则 6）的决策与 `OverlayController` 单一导航源一致，保持。
- **`NotificationBootstrap` 的冷启动防护**：等待 `planItemsProvider.future` + 两处 `mounted` 检查（`notification_bootstrap.dart:61,69,78`），静默丢弃点击的路径已封住。
- **`_tail` 串行化重排**：协调器对启动期并发「先取消再排」的处理是正确的（A1-20 的 id 稳定性是独立问题，别混为一谈）。
- **`AppShadTheme` 从 DesignTokens 单向派生**：`app/theme/` 两个文件把「禁止默认蓝紫进入生产」执行得很干净，shad_color_scheme 的 custom 承载方式是 shadcn API 约束下的正确取舍。
- **`check_layers.dart` 的 ratchet 设计**：allowlist 只收缩不扩张、`--update-baseline` 流程明确，两张基线文件合计只剩 6 行——这套机制本身是本仓库工程化的亮点，A4-03/A4-04 是在它的框架内补规则，不是重写。
- **测试基建**：`flutter_test_config.dart` 固定 zh-CN 消除宿主语言漂移、golden 4 个、test/features 25 个文件按模块分布（cozyroom 6 个最厚）——底子是好的，缺口只在 app 层协调器（A4-06）。

### 4.7 优化建议（按执行顺序）

1. **A4-01 + A4-06**（一批）：收敛 occurrence wire 格式到 domain，补 `notification_bootstrap_test` 锁行为。这是 A4 唯一 P1。
2. **A4-03**（一批）：`derived_providers.dart` → data、`app_tab_scope.dart` → core/navigation、清空并删除 layer_allowlist.txt。三步三个 commit 或一个 commit 皆可（纯移动 + import 路径）。
3. **A4-02 + A4-05**：dev 控制器移位 + 协调器表达收口，顺手把 `AppShadTheme.of(AppThemeMode)` 同源守卫（4.4-3）带上。
4. **A4-04**：与 A2-06 同批做（A2-06 补规则 11，A4-04 补规则 12 + 纯移动归位）。
5. **A4-07 不修**；架构图与名实评估纳入第 0 章总览（收尾批次 C 引用本节）。

## 5. 批次 B1：Web functions/lib

**范围**：`web/functions/`（1 个 Function）、`web/lib/` 全部 14 个 TS 模块（1655 行）、`web/wrangler.toml`、`web/package.json`、`web/next.config.mjs`。

**方法**：安全面先行（Functions 入口、环境变量、密钥泄漏），再逐模块通读 lib/，最后对 localStorage 契约与数据流边界做对账。Web 端无用户账号、无服务端持久化（唯一端点 `/api/track` 纯日志），攻击面很小。

> v4 新增 B1-05（埋点已上线但隐私政策仍写「上线后可能」，且缺安全头）见 §0.6.5；v4 同时修正了「安全面干净」的绝对表述。

### 5.1 问题发现

#### [B1-01][P2][web/functions/api/track.js:4-16] 埋点端点对 payload 零约束，可被刷日志配额

- **现象**：`onRequestPost` 直接 `request.json()`，无 body 大小上限、无字段白名单、无速率限制，`...data` 展开后连同任意字段一起 `console.log` 进 Workers Logs。
- **本质原因**：端点按「内部调试」心态写的，但它是生产可达的公开 POST。
- **影响**：恶意脚本可以高频 POST 超大 JSON——每个请求都会被完整序列化写入 Workers Logs，烧日志配额/请求配额。数据本身只进日志不落库，无注入风险，但成本面敞开。
- **建议**：① 读 body 前检查 `content-length`（如 >4KB 直接 204 丢弃）；② 白名单收敛字段（event/ts/path/utm_* 等已知键），其余丢弃；③ 可选：按 UA/来源做粗粒度限流。CORS `*` 对公开埋点可接受，不用改。

#### [B1-02][P2][web/lib/client-data.ts:63-85 vs web/lib/focus-store.ts:3,151-157] 「已完成路线」两套实现写同一个 localStorage key

- **现象**：`COMPLETED_KEY = 'ft.completedRoutes.v1'` 与 `markRouteCompleted()` 在两个模块各定义一份——client-data 是 Set 版（读时过滤非字符串），focus-store 是数组版（`includes` 去重）。ExploreShell 走 client-data，FocusFlow 走 focus-store，写的是同一个 key。
- **本质原因**：探索页与专注页各自演化出读写工具，key 恰好一致所以没暴露。
- **影响**：行为当前等价，但改 key 版本号或加迁移逻辑时要改两处；`isRouteCompleted`（focus-store）与 `readCompletedRoutes`（client-data）未来可能走出不同容错口径。
- **建议**：收敛到 client-data.ts 一份（它已是探索页读取端），focus-store 删掉本地实现改 `export { markRouteCompleted } from './client-data'`（或反向，二选一），`COMPLETED_KEY` 单一来源。

#### [B1-03][P3][web/lib/audio-engine.ts:112-115] `setMuted` 内有一段无效果死循环

- **现象**：`for (const [, gain] of this.gains) { const current = gain.gain.value; if (!muted && current < 0.001) continue; }`——循环体只读值后 continue，无任何副作用。
- **影响**：无功能影响（unmute 的实际恢复靠 FocusFlow 的 `setMix` effect 闭环，链路成立），纯属残留。
- **建议**：删除该循环；顺手在 `setMuted` 注释写明「unmute 后由外部 setMix 恢复各通道音量」。

#### [B1-04][P3][web/lib/og.ts] `node:fs` 依赖无 server-only 声明

- **现象**：`ogCardExists` 用 `existsSync`，调用点在 `app/layout.tsx:7`（模块顶层）与 `app/routes/[id]/page.tsx:40`（generateMetadata）。当前两个调用点都是 server 组件，build 期执行正确。
- **影响**：该模块一旦被任何 client 组件 import，静态导出 build 直接崩（`node:fs` 不进浏览器 bundle）。
- **建议**：文件头加一行 `// server-only：依赖 node:fs，仅可在 Server 组件/SSG 阶段使用`（或引入 `server-only` 包）。

### 5.2 优化建议与「不用改」

**建议**：B1-02 收敛 + B1-03 删除一个 commit 可完成；B1-01 是唯一需要思考的（约束策略），其余两件是注释级改动。

**明确不用改**：
- **localStorage 读写纪律**：client-data / focus-store / analytics 三处全部 `try/catch + typeof window === 'undefined'` 守卫，SSR 与隐私模式都安全，全仓一致。
- **`streakDays` / `todayMinutes` 口径**（focus-store.ts:112-141）：按 `endedAt` 归本地日、`cursor.setDate(cursor.getDate() - 1)` 连续日判定（DST 安全）——与 Flutter 侧 `sessionDateKey` 口径一致，两端不打架。
- **analytics.ts**：sendBeacon + keepalive 兜底、attribution 值 120 字符截断、`TRACK_KEYS` 白名单、埋点异常静默不破 UI——质量好。
- **wrangler.toml / next.config.mjs**：纯静态 Pages 部署、`output: 'export'` + `trailingSlash` + `images.unoptimized` 三者互相匹配，`compatibility_date 2026-12-01` 与 wrangler v4 一致。无密钥泄漏（`NEXT_PUBLIC_*` 均为公开值）。

## 6. 批次 B2：Web app 路由

**范围**：`web/app/` 全部 16 个路由文件 + `web/components/` 全部 12 个组件（合计约 4090 行），按「营销首页 → 营销详情 → App 探索 → 详情 → 专注 → 结算」完整漏斗逐页过，重点核对 RSC/客户端边界、MapLibre 加载策略与静态导出首屏。

**方法**：全量通读；每个 MapLibre 组件核对生命周期（mount → style.load → cleanup）；用 grep 核实每个跨页跳转的真实入口，不凭按钮文案推断。

### 6.1 问题发现

#### [B2-01][P0][web/components/StartButton.tsx:13-16 + 全仓入口核实] 核心漏斗断头：专注页没有任何生产入口

- **现象**：`/app/focus/[id]/`（FocusFlow，785 行，含配置页/专注会话/混音台/断点恢复）全仓唯一入口是结算页的「再来一次」（`SettlementView.tsx:265`）。探索页的气泡去 `/app/routes/[id]/`，App 详情页的 CTA 是 `StartButton`——它点击后只弹 toast「专注体验将在 P2 交付，当前可先浏览路线与轨迹」，不发生任何跳转。
- **本质原因**：与 A3-cozy-01 同族——「有引擎没方向盘」。FocusFlow/Focus3DMap/音频引擎/结算卡这一整条 P2 交付链已经建完，但详情页的出发按钮还停在 P1 期的占位。
- **影响**：新用户从营销页进入 Web 版后，探索 → 详情 → **出发** 这一步是死的，约 1600 行已交付功能只能靠手输 URL 或结算页循环到达。Web 版的核心转化路径不可用。
- **建议**：`StartButton` 增加 `routeId` prop，改为 `<a href={'/app/focus/' + routeId + '/'}>`（保留埋点 `track('focus_start', …)` 移到 FocusFlow 已有的 launch 处即可）；ExploreShell 选中气泡可考虑加「直接出发」次入口。改动约 10 行。
- 改前（StartButton.tsx）：

```tsx
export default function StartButton({ label = '从这里出发' }: { label?: string }) {
  const [toast, setToast] = useState(false);
  return (
    <>
      <button type="button" className="btn btn-primary"
        onClick={() => { setToast(true); window.setTimeout(() => setToast(false), 2800); }}>
```

改后：

```tsx
export default function StartButton({ routeId, label = '从这里出发' }:
  { routeId: string; label?: string }) {
  return (
    <a className="btn btn-primary" href={`/app/focus/${routeId}/`}>
      {label}
      <Ico name="arrowRight" size={16} />
    </a>
  );
}
```

（调用点 `app/app/routes/[id]/page.tsx:126` 传入 `routeId={route.id}`。）

#### [B2-02][P1][web/components/focus/FocusFlow.tsx:433-460,558-573] 专注守护在桌面后台 tab 场景失效，且与 delta 丢弃阈值互相矛盾

- **现象**：计时 interval 在页面隐藏时继续被浏览器调度（后台 tab 会被节流：先 ≥1s，约 5 分钟后约 1 次/分），每 tick 都更新 `lastWallRef`；`visibilitychange` 只在回到可见时计算 `away = now - lastWallRef`——此刻 away 约等于最后一个 tick 间隔（通常 ≈60s），「离开超过 1 分钟自动暂停」在桌面端几乎不会触发，后台挂机照常全额计费。另外 `delta > 120 → delta = 0`（:446）的丢弃阈值与守护阈值 60s 不一致：它只吞「单次间隔 > 120s」的时长（笔记本睡眠、tab 冻结，移动端更常见），不是所有「离场 > 2 分钟」。
- **本质原因**：Web 与 Flutter（A3-focus-01）是同一个语义缺口的两份实现——「离场计不计、怎么计」从未被明确决策，两栈各自按直觉写了一半。interval 节流行为（前台 500ms / 后台 ~1s / 移动端冻结）让 `lastWallRef` 方案只在「interval 完全冻结」的移动端场景碰巧正确。
- **影响**：桌面端「专注守护」开关名不副实；两种离场时长处理（计入 / 丢弃）并存且阈值不一致，计时正确性根基存疑。
- **建议**：与 A3-focus-01 合并为一次产品决策——① 离场时间由 `visibilitychange(hidden)` 时刻记录 `hiddenAt`，回可见时按 `now - hiddenAt` 判断（不要依赖 interval 的 lastWallRef）；② 守护开启：> 60s 暂停；守护关闭：全额计入（删掉 delta>120 或与守护阈值统一）；③ 把决策写成两栈共同遵守的一条语义说明。

#### [B2-03][P1][web/components/focus/Focus3DMap.tsx:262-271,164-180] rAF 循环收敛后仍每帧全量 render

- **现象**：`loop` 中当 `|diff| < 0.4` 时 `curRef.current = target`（值已收敛），但下一帧起 `render()` 依然每帧执行：两个 GeoJSON source `setData` + `map.jumpTo`。整个专注期（45 分钟）持续 60fps 重绘。
- **本质原因**：rAF 循环按「连续动画」写，实际目标是「渐进逼近一个跳变值」——收敛后应该停止。
- **影响**：专注期间 GPU/CPU 持续满载（手机发热、笔记本风扇），而画面在两次进度跳变之间完全静止，纯属浪费。
- **建议**：`render` 返回是否发生实际变化（或在外层比较 `curRef !== target` 才调 render），收敛后停掉 rAF、在 `targetRef` 变化的 effect 里重启。与 B2-04 一起改这个文件。

#### [B2-04][P3][Focus3DMap.tsx:281-308 / ExploreShell.tsx:406-433 / RouteMiniMap.tsx:168-187] 三个地图组件的 cleanup 只认局部 `map`（v4 降级：不是泄漏）

- **现象**：cleanup 只 `if (map) map.remove()`。v3 推断「组件在 `new Map` 完成前卸载时，IIFE 随后照常 `new Map` → 泄漏」——**不成立**：三处都在 `await import`/`await fetch` 之后、`new Map` 之前检查 `cancelled`，且检查与构造之间没有 `await`（`Focus3DMap.tsx:108-126`、`ExploreShell.tsx:242-251`、`RouteMiniMap.tsx:56-65`）。卸载发生在 await 期间时直接 return；发生在构造之后时局部 `map` 已赋值。JS 单线程保证两者不交错。
- **剩余价值**：`const m = map ?? mapRef.current` 是更稳的防御写法（未来若在构造前插入 await 就会真泄漏）；`ExploreShell.tsx:385-391` 的 `failTimer` 未在 cleanup 清除，是一个真实的 15s 悬挂计时器（影响很小）。
- **影响**：没有已证的 WebGL 泄漏；不要把 R6 的验证项写成「StrictMode 必现泄漏」。
- **建议**：统一 cleanup 为 `const m = map ?? mapRef.current; if (m) m.remove(); mapRef.current = null;`，并在 cleanup 里 `clearTimeout(failTimer)`。与 B2-03 同批。

#### [B2-05][P2] 地图三件套重复实现：geo 数学 2 份、DOM 工具 4 份、数据获取 2 份

| 重复内容 | 位置 | 说明 |
|---|---|---|
| `hav` / `bearingBetween` / `pointAt`（线性扫描） | Focus3DMap.tsx:21-39,147-162 | `lib/geo.ts` 已有 `haversineMeters`/`bearingBetween`/`trackPositionAt`（二分版），Focus3DMap 又手写一份且算法更差；全 Web 共 2 份手写 + 1 份 lib（§0.3 的「3 份」即此口径） |
| 同款再抄一份 | FocusMap.tsx:39-57（死代码，见 B2-09） | — |
| `el()` / `GLYPH` / `emptyFC` / `lineFC` | Focus3DMap、ExploreShell、RouteMiniMap、FocusMap 共 4 份 | 逐字相同 |
| `fetch('/data/routes-map.json')` 手写 | Focus3DMap.tsx:109、RouteMiniMap.tsx:54 | 绕过 `client-data.loadMapRoutes()` 的缓存与错误处理 |
| **里程尺度** | Focus3DMap.tsx:116 用 raw haversine 累加；`lib/geo.ts:23-36` 的 `buildCumulativeTrack` 按 `distanceKm` 归一化 | 同一个 `walkedMeters` 在进度条（官方里程）与地图（折线原始长度）上对应不同位置；折线被简化时偏差可达数百米（v4 补记） |

- **建议**：Focus3DMap/RouteMiniMap 改用 `lib/geo.ts` + `client-data.loadMapRoutes()`（**必须用 `buildCumulativeTrack(points, route.distanceKm)`**，否则地图与进度条仍是两把尺子）；`el`/`GLYPH`/FC 工厂提取到 `lib/map-dom.ts`（一个 30 行文件消掉 4 份拷贝）。

#### [B2-06][P2][web/components/focus/FocusFlow.tsx:103-118] 自定义标签不持久化，草稿恢复时静默回落默认标签

- **现象**：`customTags` 是内存 `useState`，刷新即失；但草稿 `draft.config.tagId` 持久化了。带着自定义标签专注 → 杀进程 → 恢复草稿：`tagId` 指向已消失的 id，`tags.find(...)` 落空 → `tagName` 静默回落「深度工作」，UI 上也没有任何选中态。
- **本质原因**：与 A3-party-04（硬编码 `tag-work` 兜底）同族——标签集合与「当前选中」的生命周期不一致，靠兜底掩盖。
- **影响**：恢复后的结算与历史记录把自定义专注记到「深度工作」名下，标签口径漂移。
- **建议**：`customTags` 并入 draft 持久化（`draft.customTags ?? []`），或自定义标签写 localStorage 独立 key；恢复时找不到 id 的行为改为「显示原名称（只存 name 即可）」。

#### [B2-07][P2][web/app/routes/[id]/page.tsx:62-201 vs web/app/app/routes/[id]/page.tsx:34-129] 营销详情页与 App 详情页约 100 行重复 JSX

- **现象**：metrics 三格 / 「每专注 1 分钟前进 100 米」note / intro / bestSeason / `RouteInteractive` / disclaimer / credit 两个页面逐字重复；server 侧里程碑投影（`buildCumulativeTrack` + `trackPositionAt` + map）也重复一遍。
- **影响**：改一个详情区块要同步两处（两页视觉规范本来就不同，重复的是内容渲染而非样式）。
- **建议**：提取 server 组件 `RouteDetailBody({ route, landmarks, credit })`（含里程碑投影），两页各自套自己的壳（MarketingShell/AppShell）。

#### [B2-08][P3][web/app/page.tsx:57] 首页「36 条真实徒步路线」硬编码

- **现象**：`<b>36</b>` 手写在 hero stats；`FEATURED` 数组已按 id 派生，唯独总数写死。
- **影响**：routes.json 迭代后数字过期——与 A1-08 `expectedRoutes = 10`（实际 36）是同一个病：硬编码条数在内容迭代时只会变成谎言。
- **建议**：改为 `routes.length` 派生（`lib/catalog.ts` 已 import）。

#### [B2-09][P2][web/app/experience/page.tsx + web/components/FocusMap.tsx] 死代码链：旧体验页整链可达性为零，且三个截图工具默认指向它

- **现象**（链路逐环核实）：`/experience/` 不在 sitemap、不在 robots 例外、无任何内部链接（grep 全仓仅 3 个 puppeteer 脚本的默认 URL 指向它）；`FocusMap.tsx`（372 行）仅被该页引用；`lib/catalog.ts:50` 的 `focusPagePath` 返回 `/experience/focus/[id]/`——该路由不存在，且函数全仓零消费；`web/scripts/debug.mjs`、`grab-hero.mjs`、`shot.mjs` 的默认 URL 仍是 `http://localhost:4173/experience/`。
- **本质原因**：Focus3DMap 上线后旧体验页没有下线，工具默认值也没跟着改。
- **影响**：372 行 + 1 页 + 1 个死函数的维护噪音；按默认参数跑截图工具会截到死页误导走查。
- **建议**：整链归档（`app/experience/`、`FocusMap.tsx`、`focusPagePath` 删除，截图工具默认 URL 改 `/app/explore/`）；若想保留 `/experience/` 作为外部旧链接兼容，改为复用 `app/explore/page.tsx` 的 client 重定向模式。

#### [B2-10][P3] 调试残留与小死参数

- `(window).__ftmap` / `__ftMaplibre` / `__focusmap` 三个全局调试句柄（ExploreShell.tsx:240,269、Focus3DMap.tsx:137）——`__ftMaplibre` 被 `refreshLines`/`updateVisibleAndLabels` 当作 maplibre 传递通道使用（丑但能用），`__ftmap`/`__focusmap` 纯残留。
- `selectById(id, closeSearch)` 的 `closeSearch` 参数未使用（ExploreShell.tsx:441）。
- **建议**：删两个纯残留全局与死参数；`__ftMaplibre` 建议改为模块级单例（`lib/map-dom.ts` 里 `let maplibregl`）而非挂 window。

#### [B2-11][P3][web/components/focus/FocusFlow.tsx:314,664-683] 达标询问不持久化（A3-focus-04 Web 同族）

- **现象**：`targetAccepted` 只存内存 ref，draft 里没有对应字段。倒计时达标 → 点「继续心流前行」→ 刷新页面 → 恢复草稿后「已达成目标」询问重现。
- **建议**：随 A3-focus-04 一起把 `overtimeAccepted` 加进快照/draft schema（两端同批）。

### 6.2 优化建议与「不用改」

**按投入产出比排序**：
1. **B2-01 出发按钮**（P0）：约 10 行，解锁整条已交付漏斗，修复前任何转化优化都没有意义。
2. **B2-03 + B2-04**：同一个文件（Focus3DMap）的性能与 cleanup 防御性收口一批做（B2-04 已降 P3，不是已证泄漏），ExploreShell/RouteMiniMap 的 cleanup 随后各一行。
3. **B2-02**：先拍板离场语义（产品决策），再两端同批改（与 A3-focus-01 合并）。
4. **B2-05 + B2-09**：地图工具收敛 + 死链清理可以一起做（都动同一批文件）。
5. 其余 P2/P3 按批次穿插。

**明确不用改**：
- **MapLibre 按需加载策略是对的**：三处全部 `await import('maplibre-gl')`，营销页（/、/routes/*）零地图依赖零 maplibre bundle；worker URL 走 `/maplibre/` 公共目录副本（copy-worker.mjs 挂 prebuild）——静态导出下这是正确解法。
- **静态导出与 SSG 面是对的**：`generateStaticParams` 全 id 预渲染、OG 卡 build 期 `existsSync` 选择、`fetchPriority="high"` 只给 hero 与封面、封面 `srcSet` 480/960 两档、`loading="lazy"` 用于次级图——首屏决策干净。
- **SEO 面完整且正确**：sitemap 全路线收录、robots disallow `/app/`、JSON-LD（TouristAttraction）、canonical、OG fallback 链、`notFound()` 处理——营销页该有的都有。
- **nogpu 降级设计是对的**：ExploreShell 降级为搜索列表模式（还主动打开搜索面板）、Focus3DMap 降级为无地图计时模式——文案与功能都接住了。
- **MPA（静态导出全页刷新）换来的状态简单性是对的**：每页新 document，无跨页 stale state，状态全走 localStorage 且读写守卫一致；不要为「SPA 化」引入 App Router 缓存语义。
- **结算页（SettlementView）整体是对的**：空结果兜底、canvas 海报、系统分享 + 下载降级、`justFinished` 语义、`overflowMeters` 说明——作为 Web 端唯一无地图业务页质量最好。

## 7. 批次 B3：scripts + 仓库级

**范围**：`web/scripts/`（18 个 mjs）、`tools/`（26 个文件 + scene-renderer 子项目）、`design-demo/`（13 项）、`src/`、根目录散件（`flutter_*_probe.dart`、`flutter_ver.txt`、`skills-lock.json`）、`build/` 与 `output/`；在此之上识别两栈重复实现并给统一方案。

**方法**：对每个零引用文件读文件头注释定性（手工工具 vs 死代码），不按 grep 计数下结论；沿数据同步链逐环核实方向；两栈重复按「常量 / 算法 / 引擎 / 数据」四类对账。

### 7.1 数据单一真源：方向已反转，旧链残骸还在

- **活链（核实正确）**：`focustrail_flutter/assets/data/*.json`（单一真源）→ `web/scripts/sync-data.mjs`（package.json prebuild 第一步）→ `web/lib/data/*.json`。含 routes/landmarks/achievements/encounters/narrative 五份数据，带结构过滤（跳过缺失文件并 warn）。
- **死链（发现）**：`tools/export_web_data.mjs` 从 `src/data/*.ts` 导出——而 **`src/` 现在是全空目录树**（components/data/store/types/utils 五个空目录），该脚本 import 的 5 个 .ts 全部不存在，已无法运行。
- **结论**：数据流在历史上从「src（Web）→ Flutter」反转为「Flutter assets → Web」，反转后旧链的目录与脚本没有清理。**活链机制本身是对的（不硬抄 JSON、有自检、挂在 prebuild 保证不漂移），保持不动。**

#### [B3-01][P2] 删除 src/ 空目录树 + 归档 tools/export_web_data.mjs

- **现象**：`src/`（含 assets/images）全部为空；`export_web_data.mjs` 头注释仍声称「数据源为 src/data/*.ts」。
- **影响**：读仓库的人会以为 src/ 是 Web 源码目录（Next 项目实际在 web/），且「真源在 src」的旧认知与活链方向相反——这是文档性误导，不是无害残留。
- **建议**：`src/` 整树删除；`export_web_data.mjs` 移入归档（或删除，git 历史可找回）；在 `web/scripts/sync-data.mjs` 头部补一行「单一真源 = focustrail_flutter/assets/data，勿反向手抄」。

#### [B3-02][P3] 根目录散件：三个一次性诊断探针可删

- `flutter_lock_probe.dart` / `flutter_write_probe.dart` / `flutter_ver.txt`（2026-11-26）：Flutter SDK lockfile 写权限诊断的一次性产物，零引用。**建议删除**。`skills-lock.json` 是工具生成的锁文件，保留。

#### [B3-03][P2] 两栈内容常量双份手写，且 5 个标签已经漂移（v4 收窄）

- **现象**：只有下面两组是真正的双份手写；标签是「已漂移」，时长档位则不是同一契约：
  | 常量 | Web | Flutter | 判定 |
  |---|---|---|---|
  | 里程换算 100 m/min | `lib/focus-protocol.ts:36` `METERS_PER_MINUTE` | `enums.dart:23` `kMetersPerFocusMinute` | 双份 |
  | 环境音 9 通道 key+label | `lib/focus-protocol.ts:3-13` `AMBIENT_CHANNELS` | `enums.dart:88` 通道枚举 + ARB label | 双份 |
  | 5 个专注标签 | `lib/focus-protocol.ts:41-47` `FOCUS_TAGS`（`tag-create`/`tag-rest`） | `encounters.json` 的 `focusTags`（`tag-write`/`tag-explore`；study/read 名称也不同） | **已漂移**：同一 `tag-study` 在 Web 叫「专注学习」、在目录叫「学业备考」；Web 的 `tag-create/tag-rest` 在目录里不存在 |
  | 时长档位 | `[15,25,45,60,90]`（`focus-protocol.ts:38`） | **无同名常量**：出发配置是 5–240 step 5 的 scrubber（`departure_config_sheet.dart:449-457`） | 不是同一契约，勿强行同步 |
- **影响**：标签漂移已经是现网事实——Web 的标签选择与 App 的标签目录不是同一组，结算/统计按 tagId 聚合时会对不上。100 m/min 与 9 通道是「未来加通道/改换算才会漂」的潜在分叉。
- **建议**：① 标签直接读 `encounters.json` 的 `focusTags`（它已在 sync-data.mjs 的同步链内），删掉 Web 的本地 `FOCUS_TAGS`；② 100 m/min 与 9 通道并入同步链（从 Flutter enums 导出，或写进 `focus-constants.json`）；③ **不要**把时长档位并进去，除非产品先统一「固定档位 vs 连续 scrubber」的交互。

#### [B3-04][P3] 零引用脚本定性：绝大多数是手工工具，应保留；3 个默认 URL 指向死页

- **web/scripts/ 零引用 11 个**：`check-proto / debug / flow-explore / flow-focus / grab-hero / shot / shot-page / shot-filter / verify-p3`（puppeteer 截图与流程自查，手工运行是预期用法，**保留**）；其中 `debug.mjs / grab-hero.mjs / shot.mjs` 默认 URL 指向死页 `/experience/`（B2-09 一并改）；`serve-root.mjs`（仓库根静态服务，design-demo 预览用，**保留**）；`gen-explore-prototype.mjs`（探索页原型生成器，历史产物，**归档候选**）。
- **tools/ 零引用 14 个**：`new-route-pipeline / gen-camino / gen-route-preview / apply-new-routes`（加新路线流水线，**保留**）；`check_narrative / route-check / verify_routes / geo.test.mjs`（数据校验测试，**保留**）；`contact_sheet / crop45 / diagnose_flutter_build / serve_web / shot / web_probe / focus-zoom-tuner.html`（诊断与视觉工具，**保留**）；`scene-renderer`（独立 node 子项目，贴图渲染，**保留**）。
- **结论**：tools/ 与 web/scripts/ 不需要清理风暴——它们是「有注释、有用途、手工运行」的工具层；只有 `gen-explore-prototype.mjs` 与死链 `export_web_data.mjs`（B3-01）值得归档。

#### [B3-05][P3] design-demo / build / output 处置

- `design-demo/`（13 项）：设计过程产物（HTML 原型 + 截图 + palette 对比），`tools/serve-root.mjs` 与部分脚本注释引用它。**建议保留原样**（用户决定是否移入 docs/design-archive；不在本次清理范围）。
- `build/`、`output/`：git 均已正确 ignore（核实过 `git ls-files` 计数为 0），内容为本地诊断快照与 chrome profile 垃圾。**仓库层面不用改**；本机磁盘紧张时可手动清（属个人文件操作，需另行确认）。
- `web/out/`、`web/node_modules/`：同样已 ignore，正确。

### 7.2 两栈重复实现总账（统一方案）

| 类别 | 重复内容 | 判定 | 统一方案 |
|---|---|---|---|
| 数据 | routes/landmarks/achievements/encounters/narratives 五份 JSON | ✅ 已走同步链 | 保持（B3-01 收尾后写明真源方向） |
| 常量 | 里程换算 / 环境音通道 / 专注标签 / 时长档位 | ❌ 双份手写 | 并入同步链（B3-03） |
| 算法 | geo 数学（haversine/累计距离/插值/切分）：`web/lib/geo.ts` ↔ `focustrail_flutter/core/utils/geo.dart` | ✅ 刻意直译（Web→Flutter 迁移的对拍对） | 保持双份，勿强行抽包；对拍价值大于 DRY；Web **内部**的 3 份内联重复才是真问题（B2-05，收敛到 lib/geo.ts） |
| 引擎 | 计时状态机：`FocusFlow.tsx` ↔ `focus_timer_engine.dart` | ⚠️ 平行实现，语义缺口对称存在（B2-02 ↔ A3-focus-01） | 不共享代码；产出一份《离场/暂停/分钟口径》语义决策文档，两栈共同遵守；A1-09 统一口径时以 Web 的单一 `round` 口径为参照之一 |
| 展示 | canvas 成绩卡（SettlementView.drawPoster）↔ Flutter renderSharePosterPng | ✅ 各端原生实现合理 | 保持 |

### 7.3 批次小结

- **P0：1 条**（B2-01 出发断链——Web 端最高优先级，10 行改动解锁整个已交付漏斗）。
- **P1：2 条**（B2-02 离场语义、B2-03 rAF 满帧；B3-03 若视内容迭代频率可升 P1）。**v4 修正**：B2-04 降为 P3（泄漏机制不成立），不计入 P1。
- **P2：9 条**（B1-01/02/05、B2-05/06/07/09、B3-01/03）。
- **v4 新增/改判**：B1-05（埋点隐私与安全头，P2）；B2-04 由 P2 降 P3（泄漏机制不成立）；A3-party-05 撤销（遮罩实际拦截指针）。
- **P3：9 条**（B1-03/04、B2-04/08/10/11、B3-02/04/05），死代码与注释级。
- Web 侧整体判断：**架构与工程决策的质量高于 Flutter 侧**（静态导出、按需加载、SEO、SSG 守卫、降级路径都做对了），欠账集中在两类——①「接线缺失」（B2-01 出发断链、B2-09 死链、B3-01 旧真源残骸，全是迁移/交付半途的半成品状态）；②「三份地图组件复制粘贴」（B2-05，收敛便宜）。没有发现密钥泄漏与 XSS 面（marker HTML 均来自可信 JSON）。

## 8. 冗余/可精简清单（文件级）

（B3 收尾统一填写；A1 已确认的候选先记在此，均为「待确认后处理」）

| 路径 | 判定 | 依据 |
|---|---|---|
| `lib/app/focus_metrics.dart` | 删除 | 整文件零引用（A1-08） |
| `lib/domain/services/analytics_engine.dart` | 归档到 `test/fixtures/` | 生产零引用，仅 2 个对拍测试依赖（A1-07） |
| `lib/domain/models/catalog.dart` 的 `expected*` 7 常量 | 删除 | 零引用且数值过期（A1-08） |
| `lib/core/utils/geo.dart` | 移动 → `domain/services/track_geometry.dart` | core 反向依赖 domain，破坏叶子层（A2-06） |
| `lib/core/theme/design_tokens.dart` 的 `lerp` / `copyWith` | 删除 | 全仓零引用（含测试），且缺 `==` 时语义不安全（A2-10） |
| `lib/core/overlay/overlay_controller.dart` 的 `AppOverlay.title` | 删除 | 16 个子类实现、零消费、全硬编码中文（A2-04） |
| `BookKind.label` / `BaseModalKind.label` | 删除 | 5 个中文串，仅被上一条引用（A2-04） |
| `lib/domain/models/enums.dart` 的 `TabKey` | 删除 | 零生产引用，4 个值已过期（实际 5 个 Tab）（A2-13） |
| `lib/core/README.md` 的 `constants.dart` 提及 | 删除 | 文件不存在（A2-14） |
| `lib/features/cozyroom/ui/widgets/cozy_room_hud.dart` | 删除 | 整文件零引用，且自带硬编码浅色（A3-cozy-06） |
| `lib/features/collection/controller/collection_controller.dart` 的 `encounterSelectionProvider` | 删除 | 全仓零消费，与 SouvenirSelectionProvider 双轨（A3-coll-01） |
| `lib/domain/services/archive_analytics.dart` 的 topTagName 聚合段（:362-390,423-435） | 删除 | 全链路无 UI 消费（A3-archive-01） |
| `lib/app/app.dart` 的 `ThemeModeController` + `themeModeProvider` | 移动 → `lib/dev/` | 仅 dev 预览页与 widget_test 消费（A4-02） |
| `lib/domain/models/party.dart` 的 `PartyStatus.countdown` | 删除 | 死枚举，数据源从未使用（A3-party-02） |
| `lib/domain/services/cozy_room_rules.dart:99` 的 draft.mood | 删除 | 死字段，从未被消费（A3-cozy-04） |
| `lib/shared/route_access.dart` | 移动 → `domain/services/route_access.dart` | 纯领域助手放错层，只 import domain（A4-04） |
| `lib/app/derived_providers.dart` | 移动 → `lib/data/derived_providers.dart` | 数据派生面放错层，随后清空 features→app 基线（A4-03） |
| `lib/app/app_tab_scope.dart` | 移动 → `core/navigation/` | InheritedWidget 应与 AppTab 同层（A4-03） |
| `web/components/FocusMap.tsx` + `web/app/experience/page.tsx` | 删除（或重定向保留旧链接） | 死路由整链：不被收录、无内链，仅 3 个截图工具默认 URL 指向（B2-09） |
| `web/lib/catalog.ts` 的 `focusPagePath` | 删除 | 指向不存在的 `/experience/focus/[id]` 且零消费（B2-09） |
| `src/` 空目录树（components/data/store/types/utils/assets） | 删除 | 旧数据真源遗骸，活链已反转为 Flutter assets → web（B3-01） |
| `tools/export_web_data.mjs` | 归档 | import 的 `src/data/*.ts` 已不存在，无法运行（B3-01） |
| `flutter_lock_probe.dart` / `flutter_write_probe.dart` / `flutter_ver.txt` | 删除 | 一次性 Flutter 权限诊断探针，零引用（B3-02） |
| `web/lib/focus-store.ts` 的 `markRouteCompleted` / `COMPLETED_KEY` / `isRouteCompleted` | 合并 → `client-data.ts` | 与探索页两套实现写同一个 localStorage key（B1-02） |
| `web/lib/audio-engine.ts` `setMuted` 死循环（:112-115） | 删除 | 循环体无任何副作用（B1-03） |
| `(window).__ftmap` / `__focusmap` 调试全局 | 删除 | 零消费残留（`__ftMaplibre` 在用，改模块单例）（B2-10） |
| `web/scripts/gen-explore-prototype.mjs` | 归档 | 探索页原型期生成器，历史产物（B3-04） |
| `web/app/page.tsx` 的 `<b>36</b>` | 改派生 | routes.length 派生，硬编码条数必过期（B2-08） |

## 9. 架构重构路线（编号步骤，每步可独立验证）

> 原则：每步独立可验证、可独立 commit、失败可单独回滚；先数据安全、后架构卫生。R 编号供修复阶段引用。

### R0 · 本地数据保险（P2，但必须先于一切 schema 变更）

- **内容**：`AppDatabase` 的 `onUpgrade` 第一件事把 `focustrail.sqlite` 复制成 `focustrail.v{from}.bak`（保留最近 2 份），失败则不升级、保持旧库可用（A3-settings-05）；**v4 扩展**：② 启动时若当天无快照，复制 `focustrail.YYYYMMDD.bak` 保留 3 份；③ 启动时 `PRAGMA quick_check`，失败则提示并保留原库；④ `clearAllData` / `resetDemoData` 前先快照。约 40 行。
- **为什么单列且排最前**：R1（权益迁表）、R3（快照 schema 补字段）、A1-14（加索引）都会动 schema，且 A1-25 的 v7 分支已经真的 DROP 旧课表。在「本地单副本 + 无导入」的架构下，**没有这一行，任何一次迁移失败/误触/损坏都是不可恢复的**。它不是功能，是保险。
- **验证**：① 手工把库的 `user_version` 改成 1 → 启动 → 目录里出现 `focustrail.v1.bak` 且升级正常；② 故意让迁移抛错 → 旧库仍可打开；③ 当天第二次启动不重复快照、跨天生成新快照且总数 ≤3；④ 破坏 `quick_check` 的库 → 启动有提示且原文件仍在。

### R1 · seed 语义拆分 + 数据分类（P0，数据安全）

- **内容**：
  1. **首启判据换成安装级标记**（A1-01 补正）：`app_state` 加 `seededAtIso`，判据从「treks/sessions 是否为空」改为「`seededAt` 是否为 null」；`clearAllData` 也写标记。
  2. **重播引导完成路径写回 `hasSeenOnboarding=true`**（A3-onboard-01），与 seed 解耦。
  3. **权益与内容分治**（A1-23）：wipe 名单白名单化（只删内容表），`isPro` 与 `unlocked_routes` 不在名单内；`resetDemoData` 不再重置 `UserSettings`。
  4. `resetDemoData` 保留 wipe 语义，但只 wipe「演示 + 内容」。
- **验证**：① 走完引导产生数据 → 设置里重播引导 → 走完 → 原数据仍在且不再死锁；② 只建日程不结算会话 → 重播引导 → 日程仍在（v3 新增判据）；③ `isPro=true` + 已购 3 条 → `resetDemoData` / `clearAllData` 后权益仍在；④ 全新安装引导正常铺底；⑤ `flutter test` 全绿。
- **顺序提示**：A1-05（`unlocked_routes` 只存付费）应先落，否则「权益表」里还混着 33 条免费路线，白名单排除它没有意义。

### R2 · Web 漏斗接通 + 死链清理（P0/P2，转化路径）

- **内容**：StartButton 改真实链接（B2-01）；`/experience/` 死路由整链删除 + 3 个截图工具默认 URL 改 `/app/explore/`（B2-09）；`src/` 空目录与 `export_web_data.mjs` 清理 + sync-data 头注释写明真源方向（B3-01）；首页 36 改派生（B2-08）。
- **验证**：① 浏览器从首页 → 探索 → 详情 → 出发全程可达 FocusFlow；② `tsc --noEmit` + `next build` 通过；③ grep 全仓无 `/experience/focus` 残留引用。

### R3 · 数据口径与提醒送达（P1，先决策后动手）

- **内容（两部分，同一份决策文档驱动）**：
  - **A. 计时口径**：先写一页《离场/暂停/分钟口径语义决策》——离场计不计（A3-focus-01 ↔ B2-02 同决策）、分钟 round vs max(1,round)（A1-09 两端三份口径）、streak 演示默认（A1-16/A3-settle-02）；拍板后两端同批改。**并补上区间不变式**（A3-focus-09）：`effective = Σ 段长×倍速 - pause - awayExcluded`，resume/restore 时按「上次检查点 + 本段墙钟差」对账。附带 override 键迁移（A3-schedule-03，含 tagId/reminderMinutesBefore）、快照 schema 补字段（A1-21、A3-focus-04、B2-11 同批）、**60× 演示会话打标并从成就/streak/统计排除（A3-focus-10）**。
  - **B. 提醒送达**：先实测 inexact 的偏差（A2-16 的零成本验证），再拍板「准点 / 大致」；然后按决策补权限与调度参数（A2-16）、把重排改成差量（A3-schedule-11，顺带收 A1-04）、明确专注期策略（A3-schedule-02）、按 iOS 64 条上限截断并处理时区重排（A3-schedule-12）、给通知链路加最小日志/状态（A3-schedule-01 改写后的可观测性）。
- **验证**：① 两端同一组会话输入产出相同分钟数（对拍测试）；② 后台挂机 10 分钟 → 时长不虚增（不变式生效）；③ 改期 + 完成/跳过的 override 在锚点平移后保留；④ 杀进程恢复场景不再重现达标询问/暂停态丢失；⑤ 设 10 分钟提醒 → 锁屏静置 → 偏差在决策允许范围内；⑥ 在触发点前 2 秒触发一次重排 → 该提醒仍能送达。

### R4 · 异步写路径错误边界批（P1，批量套模板）

- **内容**：以 `encounter_book_view.dart:348-374` 为模板，对齐 A3-cabin-01×3、A3-explore-01、A3-store-01（含防重入）、A3-schedule-01、A3-focus-05/07/08——复位进 finally、异常上报、竞态窗口守卫。
- **验证**：每个修复点手工构造失败路径（断网/非法数据）确认 UI 可恢复；相关 Jest/flutter test 全绿。

### R5 · 分层归位 + 常量同步链（P2，架构卫生）

- **内容**：Flutter 三连归位（`geo.dart`→domain、`derived_providers.dart`→data、`app_tab_scope.dart`→core/navigation、`route_access.dart`→domain）+ `check_layers` 补规则 11（core→domain）与规则 12（shared 约束）+ 清空并删除 layer_allowlist.txt（A2-06/A4-03/A4-04）；Web 地图工具收敛（`lib/map-dom.ts` 消 4 份 el/GLYPH，Focus3DMap 改用 lib/geo.ts 与 loadMapRoutes，B2-05）；四组内容常量并入 sync-data.mjs 导出（B3-03）；Web 内部 `markRouteCompleted` 收敛（B1-02）。
- **验证**：① `dart run tool/check_layers.dart` 基线为空、`flutter analyze` 零警告；② 改 Flutter 侧一个标签名 → `npm run build` 后 Web 页面同步生效（端到端验证同步链）；③ Web 三处地图页（explore/详情/focus）手工走查正常。

### R6 · 性能收口批（P1/P2）

- **内容**：Flutter：home 常驻 Timer 收口（A3-home-01）、focus tick 局部化 + NarrativeEngine 复用（A3-focus-03）、schedule 周条去重展开（A3-schedule-07）、提醒重排监听收窄（A1-04 配合 A4-05）；Web：Focus3DMap rAF 收敛停帧（B2-03）+ 三组件 cleanup 防御性收口（B2-04，**不是已证泄漏**）。
- **验证**：① Flutter profile 模式 home Tab 静置无周期性 rebuild（devtools 时间线）；② Web 专注页在进度跳变之间 CPU 占用回落到 idle 水平；③ React StrictMode dev 下反复进出专注页，canvas/ResizeObserver 数量不增长（而不是「必现泄漏」）。

### R7 · 收尾杂项批（P2/P3，可穿插）

- 死代码删除（第 8 章清单逐项）、i18n 兜底（A3-archive-03 等）、UX 细节（删除确认、权限提示）、party 假功能（A3-party-01 明确降级或下线）、B1-01 track 端点约束、依赖面小项。
- **验证**：每项独立 commit + 对应门禁（`flutter analyze` + test / `tsc --noEmit` + build）。

**迁移完成判据**：R0–R6 完成后，两栈满足——分层规则零豁免、数据单一真源覆盖全部内容契约、离场/分钟口径两端一致且有对拍测试锁住、无整文件级死代码、核心转化路径两端全通、**升级/误触/损坏都有本地快照可回退**（v4 扩展）、**提醒偏差与漏提醒边界在已拍板的范围内**（v4 扩展）、**演示数据（60× 会话与 seed 假历史）与真实统计隔离**（v4 新增）。届时架构即与 §0.2 图纸名实一致。

## 10. 修复跟踪表

> 状态流转：待修复 → 修复中 → 已修复（勾选 + 填 commit）/ 不修复（注明理由）

| 编号 | 优先级 | 一句话描述 | 状态 | Commit |
|---|---|---|---|---|
| - [ ] A1-01 | P0 | 走完引导会清空全部用户数据 | 待修复 | |
| - [ ] A1-02 | P1 | 种子 trek 聚合与 session 明细不自洽，双源打脸 | 待修复 | |
| - [ ] A1-03 | P1 | 单行状态 update 读改写无串行化，丢失更新 | 待修复 | |
| - [ ] A1-04 | P1 | 专注期每 5s 触发全量提醒重排 | 待修复 | |
| - [ ] A1-05 | P1 | unlocked_routes 语义三分裂，恢复购买显示 33 | 待修复 | |
| - [ ] A1-06 | P2 | 读取路径枚举 fail-fast，脏行废整张列表 | 待修复 | |
| - [ ] A1-07 | P2 | AnalyticsEngine 生产死代码且口径与 ArchiveAnalytics 冲突 | 待修复 | |
| - [ ] A1-08 | P2 | 两个重复死 Provider + 7 个过期常量 | 待修复 | |
| - [ ] A1-09 | P2 | 会话分钟三份口径（round vs max(1,round)） | 待修复 | |
| - [ ] A1-10 | P2 | 四组跨文件重复实现可提取 | 待修复 | |
| - [ ] A1-11 | P2 | 标签名 substring 切断代理对 | 待修复 | |
| - [ ] A1-12 | P2 | 单条 trek 变更用全表删重插 | 待修复 | |
| - [ ] A1-13 | P2 | SessionRepository.insert 非幂等 | 待修复 | |
| - [ ] A1-14 | P2 | FK 开关空转 + 全库零索引 | 待修复 | |
| - [ ] A1-15 | P2 | convertRate 四层死字段 | 待修复 | |
| - [ ] A1-16 | P2 | AppStateData.initial 带 streak=5 演示默认 | 待修复 | |
| - [ ] A1-17 | P2 | WebFocusStore.settle 不落 journals/photos | 待修复 | |
| - [ ] A1-18 | P2 | Cozy 金币校验漏在 store，规则层名不副实 | 待修复 | |
| - [ ] A1-19 | P2 | 地形海拔插值每次重算累积距离 | 待修复 | |
| - [ ] A1-20 | P3 | 通知 id 用 hashCode 派生（影响已修正：取消不依赖 id；真问题是两类通知共用 id 空间） | 待修复 | |
| - [ ] A1-21 | P2 | 迁移 v2 缺守卫 + 快照不存 isPaused | 待修复 | |
| - [ ] A1-22 | P2 | domain/data README 与代码注释过期 | 待修复 | |
| - [ ] A1-23 | P1 | 三条 wipe 路径（含「重置演示数据」）清掉 isPro 与已购路线 | 待修复 | |
| - [ ] A1-24 | P2 | 演示数据进生产表，真实统计永久被 16 条假会话污染（需产品拍板） | 待修复 | |
| - [ ] A1-25 | P1 | schema v7 升级 DROP 旧课表，无数据迁移（升级即丢日程） | 待修复 | |
| - [ ] A2-01 | P1 | BottomNav 硬编码浅色，深色主题白底黑字 | 待修复 | |
| - [ ] A2-02 | P1 | 缺失 AppPressable，可交互表面重复 5 份且键盘不一致 | 待修复 | |
| - [ ] A2-03 | P1 | 受控值契约不统一（Scrubber 不同步 / Select 非受控） | 待修复 | |
| - [ ] A2-04 | P2 | AppOverlay.title 等 20 个中文字面量 + 2 个死参数 | 待修复 | |
| - [ ] A2-05 | P2 | overlay 带参数分支缺 key，同型替换复用 State | 待修复 | |
| - [ ] A2-06 | P2 | core 反向依赖 domain（geo.dart），缺第 11 条分层规则 | 待修复 | |
| - [ ] A2-07 | P2 | 430 魔数 13 处 + Sheet 高度比例三值 | 待修复 | |
| - [ ] A2-08 | P2 | 两个 Sheet 入口重复 15 行 + 拖动条重复 | 待修复 | |
| - [ ] A2-09 | P2 | resolveAppLocale 的 supported 参数未使用 | 待修复 | |
| - [ ] A2-10 | P2 | DesignTokens 缺 ==，lerp/copyWith 死代码 | 待修复 | |
| - [ ] A2-11 | P2 | AppFonts 全局可变静态，测试间串味 | 待修复 | |
| - [ ] A2-12 | P2 | AppActionRow 硬编码危险色，注释与代码矛盾 | 待修复 | |
| - [ ] A2-13 | P2 | TabKey 双份枚举，domain 那份死且过期 | 待修复 | |
| - [ ] A2-14 | P2 | core README 与注释过期（constants.dart 不存在等） | 待修复 | |
| - [ ] A2-15 | P2 | OverlayController 零单测 | 待修复 | |
| - [ ] A2-16 | P1 | 日程提醒用 inexact 闹钟 + 无精确闹钟权限，承诺的「到点」不成立 | 待修复 | |
| - [ ] A3-home-01 | P1 | home 常驻 Tab 下 3.6s Timer 整页重建 + 全量日程重展开 | 待修复 | |
| - [ ] A3-home-02 | P2 | 孤儿快照（routeId 失配）静默消失，无清理入口 | 待修复 | |
| - [ ] A3-home-03 | P2 | 路线 id 硬编码耦合（策展卡静默消失） | 待修复 | |
| - [ ] A3-home-04 | P2 | home UI 直连 focusStore.clearSnapshot，分层不一致 | 待修复 | |
| - [ ] A3-focus-01 | P1 | 分心监测关闭时离场时长全额计入专注，引擎不补计分支是死代码 | 待修复 | |
| - [ ] A3-focus-02 | P1 | 音频 _hasAnyLevel 漏 2 通道，纯雪风/虫鸣混音彻底静音 | 待修复 | |
| - [ ] A3-focus-03 | P1 | 500ms tick 整页重建中重复 O(n) 轨迹重算 + NarrativeEngine 每帧新建 | 待修复 | |
| - [ ] A3-focus-04 | P2 | 快照缺 overtimeAccepted，恢复后达标询问重现 | 待修复 | |
| - [ ] A3-focus-05 | P2 | finish 失败后音频/常亮不恢复，错误 banner 常驻 | 待修复 | |
| - [ ] A3-focus-06 | P2 | 冷启动直达会话 settings 未就绪，graceSeconds 静默落 0 | 待修复 | |
| - [ ] A3-focus-07 | P2 | finish await 期间 dispose 重写快照，可二次结算 | 待修复 | |
| - [ ] A3-focus-08 | P2 | 倒计时 route==null 时全屏遮罩永久卡死 | 待修复 | |
| - [ ] A3-focus-09 | P2 | 计时缺墙钟不变式（delta 累加无上限），A3-focus-01 的正确修法 | 待修复 | |
| - [ ] A3-focus-10 | P2 | 60× 演示倍速生产可达且全额计入统计/成就/streak（无 isDemo 标记） | 待修复 | |
| - [ ] A3-settle-01 | P2 | 「有拾光」两套判定，Web 场景按钮与页面错位 | 待修复 | |
| - [ ] A3-settle-02 | P2 | streakDays ?? 5 假数据复现（A1-16 同源） | 待修复 | |
| - [ ] A3-settle-03 | P2 | _hexColor 无容错，坏值崩整页 | 待修复 | |
| - [ ] A3-schedule-01 | P2 | 重排串行链无 catch，且通知链路四处静默吞错（v4 改写为可观测性） | 待修复 | |
| - [ ] A3-schedule-02 | P1 | 专注期提醒整体取消且错过不补发 | 待修复 | |
| - [ ] A3-schedule-03 | P1 | 系列改期平移锚点后完成/跳过覆盖全部错位丢失 | 待修复 | |
| - [ ] A3-schedule-04 | P1 | 重叠 sheet 勾选用 stale 对象反复写库、UI 不刷新 | 待修复 | |
| - [ ] A3-schedule-05 | P2 | daysBetween 的 DST 缺陷（inDays 截断） | 待修复 | |
| - [ ] A3-schedule-06 | P2 | 折叠布局占用分钟跨列合并，多日视图互相牵连 | 待修复 | |
| - [ ] A3-schedule-07 | P2 | 周条 7 个 family provider，同帧重复展开 8 次 | 待修复 | |
| - [ ] A3-schedule-08 | P2 | 编辑器提醒初值取系列值，保存覆盖单次 override | 待修复 | |
| - [ ] A3-schedule-09 | P2 | 全屏入口改共享 mode，全屏周条死分支 + 首帧闪切 | 待修复 | |
| - [ ] A3-schedule-10 | P2 | 跨午夜结束时刻三套格式化口径 | 待修复 | |
| - [ ] A3-schedule-11 | P1 | 重排 cancel-all + 只排未来，触发点刚过的提醒被吞掉 | 待修复 | |
| - [ ] A3-schedule-12 | P2 | 提醒只排 7 天，未处理 iOS 64 条上限与时区变化 | 待修复 | |
| - [ ] A3-party-01 | P1 | 分享/二维码是假功能，假成功反馈 | 待修复 | |
| - [ ] A3-party-02 | P1 | 等待厅无超时路径，countdown 死枚举状态机分裂 | 待修复 | |
| - [ ] A3-party-03 | P2 | 结算页本机贡献三套口径 | 待修复 | |
| - [ ] A3-party-04 | P2 | _fire 硬编码 tag-work 兜底，标签删空悬空引用 | 待修复 | |
| - [ ] A3-party-06 | P2 | 快照 updatedAt 恒新，watch 全量重建 | 待修复 | |
| - [ ] A3-party-07 | P2 | 先 reset 后关层，结算页闪帧 | 待修复 | |
| - [ ] A3-archive-01 | P2 | 热力图 topTagName 全链路死代码 | 待修复 | |
| - [ ] A3-archive-02 | P2 | 记录 sheet 空标签名渲染空白行 | 待修复 | |
| - [ ] A3-archive-03 | P2 | 概览卡单位硬编码英文，同卡片中英混杂 | 待修复 | |
| - [ ] A3-archive-04 | P2 | 记录 sheet 重复排序 + 无虚拟化 | 待修复 | |
| - [ ] A3-archive-05 | P3 | trek 报告分钟口径第三落点（A1-09 合并修） | 待修复 | |
| - [ ] A3-archive-06 | P3 | 报告页聚合与明细双源（A1-02 表现点） | 待修复 | |
| - [ ] A3-cabin-01 | P1 | 三条写路径无 try/catch/finally，失败永久卡死 | 待修复 | |
| - [ ] A3-cabin-02 | P2 | UI 直连 focusStore 写库，写路径绕过 controller | 待修复 | |
| - [ ] A3-cabin-03 | P1 | 同屏两套「总专注时长」口径（A1-02 表现点） | 待修复 | |
| - [ ] A3-cabin-04 | P2 | 删除日记/照片无确认无撤销 | 待修复 | |
| - [ ] A3-cabin-05 | P3 | catalog.routes.first 空列表崩溃风险（待核实） | 待修复 | |
| - [ ] A3-coll-01 | P2 | encounterSelectionProvider 零消费双轨 | 待修复 | |
| - [ ] A3-coll-02 | P2 | obtainedAt 覆盖 map 可能取非最新 | 待修复 | |
| - [ ] A3-coll-03 | P3 | 日期 substring 兜底（A1-11 同款） | 待修复 | |
| - [ ] A3-cozy-01 | P1 | 金币 earn 侧无生产入口，宝箱奖励页不可达 | 待修复 | |
| - [ ] A3-cozy-02 | P1 | _sprites 永不赋值，idle 动画冻结 + 每帧空转 setState | 待修复 | |
| - [ ] A3-cozy-03 | P2 | 反馈气泡 Semantics 路径永不清除 | 待修复 | |
| - [ ] A3-cozy-04 | P3 | normalizeDiary 硬编码 mood 死字段 | 待修复 | |
| - [ ] A3-cozy-05 | P3 | seedVersion 默认值两处字面量漂移 | 待修复 | |
| - [ ] A3-cozy-06 | P2 | cozy_room_hud.dart 整文件死代码（含硬编码浅色） | 待修复 | |
| - [ ] A3-cozy-07 | P3 | Web store 全量广播 emit 粒度与 IO 漂移 | 待修复 | |
| - [ ] A3-cozy-08 | P3 | 衣柜 painter shouldRepaint 引用比较 | 待修复 | |
| - [ ] A3-cozy-09 | P3 | 240ms 延迟开面板无去重（待核实） | 待修复 | |
| - [ ] A3-store-01 | P1 | 购买三动作无错误边界/防重入，连点可覆盖解锁 | 待修复 | |
| - [ ] A3-store-02 | P2 | 恢复购买用解锁总数冒充购买数 | 待修复 | |
| - [ ] A3-store-03 | P2 | ¥0 兜底可购买 + 订阅价锁死 ARB | 待修复 | |
| - [ ] A3-store-04 | P3 | 年/月计费切换纯装饰 | 待修复 | |
| - [ ] A3-explore-01 | P2 | 出发动作无 try/finally，失败 CTA 永久 Busy | 待修复 | |
| - [ ] A3-explore-02 | P3 | 进度百分比 NaN 防御缺口（待核实） | 待修复 | |
| - [ ] A3-explore-03 | P3 | 气泡锚点不随选中切换重置 | 待修复 | |
| - [ ] A3-explore-04 | P3 | 搜索/筛选/气泡无 Semantics，读屏不可达 | 待修复 | |
| - [ ] A3-explore-05 | P3 | 首帧 defaults 空集闪变（观察项） | 待修复 | |
| - [ ] A3-onboard-01 | P0 | 重播引导必然死锁（与 A1-01 同根因，合并修） | 待修复 | |
| - [ ] A3-onboard-02 | P2 | 通知权限拒绝仍显示「已开启 ✓」 | 待修复 | |
| - [ ] A3-onboard-03 | P2 | 重播引导入口无确认 | 待修复 | |
| - [ ] A3-onboard-04 | P3 | 失败文案直拼异常 toString | 待修复 | |
| - [ ] A3-settings-01 | P1 | 导出缺 planItems 且读缓存未就绪导出空集 | 待修复 | |
| - [ ] A3-settings-02 | P2 | 提醒权限被拒开关静默落回无提示 | 待修复 | |
| - [ ] A3-settings-03 | P3 | 同步时间无日期跨天误导 | 待修复 | |
| - [ ] A3-settings-04 | P3 | 出发直调 FocusStore 绕过 controller（分层观察） | 待修复 | |
| - [ ] A3-settings-05 | P2 | 导出单向无版本、无导入、升级前无自动备份——「备份」不成立 | 待修复 | |
| - [ ] A4-01 | P1 | occurrenceId wire 格式散落 4 文件、schedule: 前缀双份定义 | 待修复 | |
| - [ ] A4-02 | P2 | dev 专用 ThemeModeController 留在生产 app.dart | 待修复 | |
| - [ ] A4-03 | P2 | features→app 4 条基线可归位清零（derived_providers→data、app_tab_scope→core） | 待修复 | |
| - [ ] A4-04 | P2 | shared 层 l10n/依赖无规则约束，补第 12 条 + route_access 归位 domain | 待修复 | |
| - [ ] A4-05 | P2 | PlanReminderCoordinator 假 state int（配合 A1-04 改） | 待修复 | |
| - [ ] A4-06 | P2 | app 层协调器零直测，补 notification_bootstrap 测试 | 待修复 | |
| - [ ] A4-07 | P2 | main 容器无错误钩子——判定不修，仅留崩溃上报锚点 | 不修复 | |
| - [ ] B1-01 | P2 | track.js 埋点端点无 payload 大小/白名单/限流约束 | 待修复 | |
| - [ ] B1-02 | P2 | markRouteCompleted 两套实现写同一个 localStorage key | 待修复 | |
| - [ ] B1-03 | P3 | audio-engine setMuted 死循环 | 待修复 | |
| - [ ] B1-04 | P3 | og.ts 的 node:fs 依赖缺 server-only 声明 | 待修复 | |
| - [ ] B1-05 | P2 | 埋点已上线记录 path/UTM/UA/country，隐私政策仍写「上线后可能」；缺安全头 | 待修复 | |
| - [ ] B2-01 | P0 | 核心漏斗断头：StartButton 只弹 toast，专注页无生产入口 | 待修复 | |
| - [ ] B2-02 | P1 | 专注守护桌面后台失效 + delta>120 与守护阈值矛盾（与 A3-focus-01 同决策） | 待修复 | |
| - [ ] B2-03 | P1 | Focus3DMap rAF 收敛后仍每帧 setData+jumpTo，专注期持续满载 | 待修复 | |
| - [ ] B2-04 | P3 | 三个地图组件 cleanup 只认局部 map（v4：不是泄漏，仅作防御性收口） | 待修复 | |
| - [ ] B2-05 | P2 | 地图三件套重复：geo 数学/DOM 工具/routes-map fetch 各抄多份 | 待修复 | |
| - [ ] B2-06 | P2 | 自定义标签不持久化，草稿恢复静默回落默认标签 | 待修复 | |
| - [ ] B2-07 | P2 | 营销详情页与 App 详情页约 100 行重复 JSX + 重复投影计算 | 待修复 | |
| - [ ] B2-08 | P3 | 首页「36 条路线」硬编码，改 routes.length 派生 | 待修复 | |
| - [ ] B2-09 | P2 | /experience/ 死代码链（页面+FocusMap+死函数+3 个工具默认 URL） | 待修复 | |
| - [ ] B2-10 | P3 | 调试全局残留 __ftmap/__focusmap + selectById 死参数 | 待修复 | |
| - [ ] B2-11 | P3 | 达标询问不持久化（A3-focus-04 Web 同族，随快照 schema 同批） | 待修复 | |
| - [ ] B3-01 | P2 | src/ 空目录树 + export_web_data.mjs 死链（旧真源残骸误导） | 待修复 | |
| - [ ] B3-02 | P3 | 根目录 flutter_*_probe.dart / flutter_ver.txt 一次性探针可删 | 待修复 | |
| - [ ] B3-03 | P2 | 里程换算/环境音通道双份手写 + 5 个标签已漂移（时长档位非同一契约） | 待修复 | |
| - [ ] B3-04 | P3 | scripts/tools 零引用文件定性（保留为主）；3 个截图工具默认 URL 指向死页 | 待修复 | |
| - [ ] B3-05 | P3 | design-demo 保留待用户决定；build/output 已 ignore 不动 | 不修复 | |
