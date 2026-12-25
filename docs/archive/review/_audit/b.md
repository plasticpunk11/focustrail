# 审计：code-review.md §5–7（B1/B2/B3，共 20 条）

审计基准：`<repo>` 工作树 @ 2026-12-11。只读，未改源码与 code-review.md。
判定用词：成立 / 部分成立（结论对、证据或措辞有误）/ 不成立 / 无法核实（本轮未读到的文件，预算耗尽）。
行号均已回源码逐行比对。

## 一、逐条判定

### B1-01 track.js 无 body 限制/白名单/限流 —— **成立**
- 证据：`web/functions/api/track.js:6` `const data = await request.json();`；`:8` `...data` 原样展开；`:13` `console.log('[track]', JSON.stringify(enriched));`。全文 36 行，无 length 校验、无键白名单、无限流。行号 `4-16` 精确（函数体 4-16）。
- 修法：方向对，但"读 body 前检查 `content-length`"不够——header 可缺省或伪造（chunked 请求），应 `const raw = await request.text(); if (new TextEncoder().encode(raw).length > 4096) return 204;` 再 `JSON.parse`。CORS `*` 可接受的说法与 `:20` 一致。
- 数字/行号：无错。

### B1-02 两套 COMPLETED_KEY 写同一 key —— **成立**
- 证据：`web/lib/client-data.ts:63` `const COMPLETED_KEY = 'ft.completedRoutes.v1';`、`:76-85` Set 版 `markRouteCompleted`（`:70` 读时 `filter((x) => typeof x === 'string')`）；`web/lib/focus-store.ts:3` 同名导出、`:151-157` 数组版、`:159-161` `isRouteCompleted`。四处行号全部精确。
- 措辞需修正：「行为当前等价」不严格——focus-store 走 `read<string[]>` 不做元素类型过滤，若 key 被写坏成 `["a",1]`，两端口径不同。属"当前等价"应改为"当前在正常数据下等价"。
- 修法：收敛方向可行，但只 export `markRouteCompleted` 不够，`isRouteCompleted`（focus-store 独有）必须一并搬走或改成 `readCompletedRoutes().includes(...)`，否则删掉 `COMPLETED_KEY` 会编译失败。文档漏了这一句。

### B1-03 / B1-04 —— **无法核实**（本轮未读 `lib/audio-engine.ts`、`lib/og.ts`）。

### B2-01 核心漏斗断头 —— **成立（P0 判定正确）**，行号有偏移
- 证据：`web/components/StartButton.tsx:6` 签名只有 `{ label }`；`:13-16` `onClick={() => { setToast(true); window.setTimeout(...) }}`；`:22` toast 文案"专注体验将在 P2 交付…"。函数体内无 `router`、无 `href`。文档标 `:20-25` 实际落在 `</button>` 到 toast 块，核心逻辑在 13-16，偏移 7 行。
- 「唯一入口」核实通过：全仓 `app/focus` 仅 2 处——`web/components/focus/SettlementView.tsx:265` `router.push(\`/app/focus/${result.routeId}/\`)`（生产入口），`web/scripts/flow-focus.mjs:11` `page.goto(.../app/focus/wugongshan-classic/)`（测试脚本）。`StartButton` 仅被 `web/app/app/routes/[id]/page.tsx:126` 以 `<StartButton />` 无参调用，文档给的调用点行号正确。
- 修法是最优吗：**基本最优**。静态导出 MPA，`<a href>` 优于 `router.push`（无需 client 导航、可被爬虫/新标签打开）。两点补正：① 文档说"track('focus_start') 移到 FocusFlow 已有的 launch 处"——`FocusFlow.tsx:121` 本来就 `track('focus_start', {...})`，实际动作是"删掉 StartButton 的分支、什么都不用加"，表述可简化；② 删 toast 时 `app-toast` 的 `useState` 整段可删，别留未用 import。

### B2-02 守护在桌面后台失效 + 阈值矛盾 —— **成立（机制全对）**，一处措辞过头
- 证据：`web/components/focus/FocusFlow.tsx:439` `lastWallRef.current = now;`（在 `if (pausedRef.current)` 之前，故暂停也照更）；`:446` `if (delta > 120) delta = 0;`；`:563` `const away = (now - lastWallRef.current) / 1000;`；`:564` `away > 60`。三组行号 `433-460 / 446 / 558-573` 全部精确。
- 结论正确：只要 interval 还在跑（桌面隐藏 tab 会被节流但不停），`away` 恒≈一个 tick 间隔，`>60` 永不成立；仅在移动端/系统冻结 interval 时"碰巧正确"。`delta>120→0` 与 60s 守护阈值确实不同源。
- 措辞修正：Chrome 隐藏 >5 分钟后是 intensive throttling（约 1 次/分钟），单次 `delta≈60s < 120`，**不会**被归零；归零只发生在单次间隔 >120s。所以"关掉守护后离场 >2 分钟的时间直接蒸发"应改为"单次 tick 间隔 >120s（系统睡眠/合盖/移动端冻结）时该段被吞"，否则读者会以为桌面挂机 3 分钟必丢 3 分钟。
- 修法：`hiddenAt` 方案正确。但"守护关闭：全额计入（删掉 delta>120）"要小心——直接删阈值会把合盖睡眠的几小时算进专注时长；正确做法是守护关闭时按墙钟对账但设上限（与 A3-focus-09 的不变式同批定）。这条比文档现有写法更严，建议采纳。

### B2-03 rAF 收敛后仍每帧 render —— **成立**
- 证据：`web/components/focus/Focus3DMap.tsx:262-271`，`:266` `if (Math.abs(diff) < 0.4) curRef.current = target;`、`:268` 无条件 `render(curRef.current);`、`:269` 续帧；`render` 在 `:164-180`，`:170/:171` 两次 `setData`、`:179` `map.jumpTo`。行号 `262-271,164-180` 精确。
- 补充（修法可更优）：`render` 内 `:167` `coords.slice(0, p.idx)` + `:169` `[p.pos].concat(...)` 每帧新建两个数组，收敛停帧后收益比"只停 jumpTo"大得多；另建议收敛后不要 `cancelAnimationFrame` 后留在 `targetRef` effect 里裸重启（StrictMode 双挂载会重入），改为"effect 内维护 running 标志"。

### B2-04 三组件 cleanup 只 `if (map) map.remove()`，异步 new Map 泄漏 —— **部分成立，核心泄漏场景不成立**
- 成立部分：三处 cleanup 确实只认局部 `map`——`Focus3DMap.tsx:299-305`、`ExploreShell.tsx:425-431`、`RouteMiniMap.tsx:180-186`，行号全部精确。
- 不成立部分（关键）：「cleanup 时 map 为 null，IIFE 随后照常 new Map」这个链条被三处已有的 `cancelled` 前置检查挡住了，且检查点与 `new Map` 之间**没有 await**：`Focus3DMap.tsx:111` `if (cancelled || !containerRef.current || !route) return;` → `:126` `map = new maplibregl.Map(...)`；`ExploreShell.tsx:249` → `:251`；`RouteMiniMap.tsx:56` → `:65`。因此"StrictMode dev 双挂载必现泄漏""每次挂载漏一个 WebGL context"**不成立**：首挂的 IIFE 在 `await import` 期间就被置 `cancelled`，命中 111/249/56 直接 return，不会创建实例。
- 仍成立的真实缺陷（可保留为 P3）：① `ExploreShell.tsx:385-391` 的 15s `failTimer` 只在 `style.load` 清除，cleanup（406-433）不 `clearTimeout`，是**真**的定时器泄漏，文档没提；② cleanup 不查 `mapRef.current`，一旦以后有人在检查点与 `new Map` 之间插入 await 就会立刻变成真泄漏（脆性而非现状缺陷）；③ `RouteMiniMap.tsx:171` 先 `mapRef.current = null` 再 `:180 map.remove()`，顺序无害但易被误读成"已清理"。
- 修法：统一改成 `const m = map ?? mapRef.current; if (m) m.remove();` 仍然值得做（防御性、三行），但**理由要改写**，不能以"已泄漏"为由排进 P2；建议降 P3，报告"潜在/脆性"。

### B2-05 地图三件套重复 —— **部分成立，数字需改**
- `el/GLYPH/emptyFC/lineFC` 4 份：成立，但"逐字相同"打折——`ExploreShell.tsx:19/28/75`（GLYPH/emptyFC/el，无 lineFC）、`RouteMiniMap.tsx:8/17`（GLYPH/el，无 FC）、`FocusMap.tsx:32/39/58/64/65`、`Focus3DMap.tsx:13/41/48/53`。即 4 份 GLYPH + 4 份 el，FC 3 份。
- geo 数学：只有 **2 份**（`Focus3DMap.tsx:21-39` 含 hav/bearingBetween、`:147-162` pointAt；`FocusMap.tsx:39-57` + `:123` pointAt），**不是** §0.3 说的"3 份"。文档表格写"Focus3DMap + FocusMap 同款再抄一份"是对的，与 §0.3 自相矛盾，需统一。
- "lib/geo.ts 已有更好实现"成立且可加强：`web/lib/geo.ts:6` haversineMeters 有 `Math.min(1, sqrt(h))` 保护，内联版 `Focus3DMap.tsx:29` 没有；`:90` bearingBetween 用标准球面公式，内联版 `:32-39` 用中点纬度平面近似；`:46` trackPositionAt 是二分，内联 `:150-151` 线性扫描。**另有一条文档没说的正确性问题**：`Focus3DMap.tsx:116` 用 raw haversine 逐点累加做总长，而 `geo.ts:23-36` `buildCumulativeTrack` 会把 raw 距离按 `distanceKm` 缩放——同一个 routeId 在地图点位上与 `/app/routes/[id]` 的里程碑投影**不是同一把尺子**（`walkedMeters` 是 100m/min 累计，`cum` 是 raw 地形长度），进度越界/提前到达都可能出现。这条该升 P1 并入 B2-05。
- `/data/routes-map.json` 手写 2 处 ✓：`Focus3DMap.tsx:109`、`RouteMiniMap.tsx:54`，均无 `r.ok` 检查；`client-data.ts:6-19` 有 promise 缓存 + `r.ok` + catch 重置，替换理由成立。

### B2-06 自定义标签不持久化 —— **成立**
- 证据：`FocusFlow.tsx:103` `const [customTags, setCustomTags] = useState([...])`、`:107` `const tags = [...FOCUS_TAGS, ...customTags]`、`:108` `?.name ?? '深度工作'`。行号 `103-118` 精确（`addTag` 在 110-118）。修法（并入 draft 或独立 key + 只存 name）与代码事实吻合。### B2-07 / B2-08 / B2-10 / B2-11 —— **无法核实**
本轮未读 `app/routes/[id]/page.tsx`、`app/app/routes/[id]/page.tsx`、`app/page.tsx`、`ExploreShell` 完整函数体、`FocusFlow:314,664-683`。仅记录一处可证事实：`ExploreShell.tsx:441` `function selectById(id: string, closeSearch: boolean)` 签名与文档一致，但 450 行以后未见 `closeSearch` 使用（片段内未出现），不足以断言"未使用"，标**待核实**。

### B2-09 /experience/ 死链 —— **成立**，2 处小瑕疵
逐环核实结果（全部命中）：
- `/experience/` 不在 sitemap：`web/app/sitemap.ts:15-20` 只输出 `/`、`/privacy/`、`/terms/` 与 `routes/*`。
- 不在 robots 例外：`web/app/robots.ts:9` `disallow: ['/app/']`，`/experience/` 属 allow 但无收录入口。
- 无内链：全仓 `experience` 仅命中 `web/lib/catalog.ts:51`、3 个 screenshot 脚本、`experience/page.tsx:1`（自引用）与 `globals.css:1487` 注释。
- `FocusMap.tsx` 仅被该页引用：`web/app/experience/page.tsx:1` `import FocusMap from '@/components/FocusMap';`、`:49` 渲染。
- `focusPagePath` 零消费：`web/lib/catalog.ts:50-51` 仅定义，全仓无调用点。
- 3 个脚本默认 URL ✓：`web/scripts/debug.mjs:3`、`grab-hero.mjs:4`、`shot.mjs:3` 均为 `'http://localhost:4173/experience/'`。
瑕疵：① 建议里写"改为复用 **B2-09** 里那个 client 重定向模式"是自我引用，应为 `app/explore/page.tsx`；② "可达性为零"措辞过头——该页是静态导出的真实路由且 robots 放行，直连可访问，准确说法是"零内链 + 未收录"；③ "FocusMap.tsx（372 行）"本轮无法核实行数（未读全文），标**无法核实**。

### B3-01 src/ 空树 + export_web_data.mjs 死链 —— **成立**
- `src/` 无任何文件：`search_files(target=files, pattern=**/*)` 在 `src/` 下 0 命中；`src/data` 是目录（`read_file` 返回 "Path is not a file: ...src\data"）。空目录数量（components/data/store/types/utils/assets-images 是否都在）无法用文件搜索核实，标**部分无法核实**（"全空"已证实，"五个空目录"未逐个证实）。
- `tools/export_web_data.mjs:6` 头注释"数据源为 src/data/*.ts" ✓；`:13-21` import 的 5 个文件（achievements/encounters/routes/trailLandmarks/trailJournals 的 .ts）全部不存在 ✓。
- 补充（可加强本条）：脚本内的自检断言也已过期——`:59` `check(routes.length === 10, ...)`、`:61` 29 条奇遇、`:65` 21 个地标、`:68` 10 条叙事，而 `web/public/data/map-meta.json` 当前 `routeCount: 36`。即该脚本即使补回数据源也会失败，归档/删除的判断比文档写的更充分。

### B3-03 四组常量双栈手写 —— **部分成立：2 组确证、1 组已漂移、1 组疑似不成立**
| 常量 | 判定 | 核实证据 |
|---|---|---|
| 100 m/min | 成立，行号错 | Web `lib/focus-protocol.ts:36` ✓；Flutter 实为 `lib/domain/models/enums.dart:23` `const int kMetersPerFocusMinute = 100;`，文档写 `:25` 落在注释行（`/// 历史会话换算率…`），**偏移 2 行** |
| 9 通道 | 成立 | Web `focus-protocol.ts:3-13` 9 项 ✓；Flutter `enum AmbientSoundChannel` 在 `enums.dart:88`（文档只写"音频通道枚举 + asset 命名"，未给行号，可补） |
| 5 标签 | 成立但**已漂移**，且"不在同步范围"错误 | 见下 |
| 时长档位 | **疑似不成立** | Web `focus-protocol.ts:38` `DURATION_PRESETS = [15,25,45,60,90]` ✓；但 Flutter 全仓 grep `durationPresets|durationPreset|kDuration|durationOptions|presetMinutes|\[15, *25|15, 25` 均 0 命中，"`DURATION_PRESETS` 同名常量"**无法核实**，很可能不存在（Flutter 侧时长可能是滑块或分散字面量）。这条按现文不可交付 |

**标签这组是本次审计最重要的修正（三层都错）：**
1. "不在 sync-data.mjs 同步范围" —— 错。`web/scripts/sync-data.mjs:14` 同步 `encounters.json`，而该文件已含标签：`web/lib/data/encounters.json:2-28` `focusTags`。
2. 不是"将来会漂移"，而是**已经漂移**：同步链里是 `tag-work/tag-study/tag-read/tag-write/tag-explore`（深度工作/学业备考/阅读研习/写作创作/静心探索，含 `iconKey`）；Web 硬编码 `focus-protocol.ts:41-47` 是 `tag-work/tag-study/tag-read/tag-create/tag-rest`（深度工作/**专注学习**/**阅读**/**创作**/**静心**）——**2 个 id 不同、3 个名称不同**，且 Web 版缺 `iconKey`。
3. 修法因此更便宜：标签组**不需要新建 `focus-constants.json`**，直接 `import tags from '@/lib/data/encounters.json'` 读 `focusTags` 即可（已在 prebuild 同步链内），只需给 `FOCUS_TAGS` 加一层映射补 `name`。文档"一次性改造约半天 + 新导出一份 JSON"对标签是过度设计；真正需要新导出的是通道 label/icon、时长档位、100 m/min 三项。
- 另一条文档未提的更大缺口：Flutter 有 `ConvertRate`（`enums.dart:26-44`，50/100/200）与 `settlement_engine.dart:62-63` `convertRate?.metersPerMinute ?? kMetersPerFocusMinute`，Web 侧完全没有"旧会话换算率"概念（只有常量 100）。这不是"双份 100"，而是 Web 缺一个语义字段，比 B3-03 现描述的更值得记一条。

### B3-02 / B3-04 / B3-05 —— **无法核实**（未逐个读 `flutter_*_probe.dart`、web/scripts 18 个文件、design-demo 清单）。仅可确认 §7.1 的活链描述正确：`sync-data.mjs:7-15` 源目录为 `focustrail_flutter/assets/data`，同步 5 个 JSON（routes/trail_landmarks/achievements/encounters/narrative_segments），与文档列举一致。

## 二、对 §0.3「安全面干净」的复核：3 条漏判（均为可证实项）

1. **隐私面缺口（比 B1-01 说的"日志配额"更实质）**：`web/functions/api/track.js:7-13` 把客户端 `...data` 全量展开，并**主动追加** `country`（`:9`）、`colo`（`:10`）、完整 `user-agent`（`:11`）后整行落 Workers Logs；而前端白名单本身包含 `path`/`utm_*`（B1-01 条目自述，`lib/analytics.ts` 的 `TRACK_KEYS`）。组合起来 = 路径 + 归因参数 + UA + 边缘机房 + 国别，无脱敏、无保留期说明、无 IP 处理说明，而 `privacy/page.tsx` 宣称的隐私边界未覆盖这一层。文档只把该端点记成"成本面"问题，漏了隐私面。
2. **`ft.*` 全无版本/迁移，且下一条 schema 变更会静默读脏数据**：`web/lib/focus-store.ts:3-9` 六个 key 一律 `.v1` 后缀，`read<T>(key, fallback)` 只有 JSON.parse + fallback，无 `schemaVersion`、无字段校验；`FocusDraft`（`:11-20`）类型里没有版本字段，写入端 `FocusFlow.tsx:523-532` `saveDraft({...})` 也没有。这与文档 A3-settings-05 指出的 Flutter `schemaVersion` 缺口是**同一缺口的两端**，B2-06/B2-11 的修法（往 draft 里加 `customTags`/`overtimeAccepted`）正好会踩到它：旧草稿缺字段 → 运行时 `undefined` 分支，而不是被识别为旧版本丢弃/迁移。§0.3 说"localStorage 读写全仓一致带守卫"只覆盖了"不抛异常"，没覆盖"版本演进"，措辞需收窄。
3. **静态导出 404 面有一处真实风险（不是 canonical）**：`/experience/focus/[id]` 这类路径由 `focusPagePath`（`catalog.ts:51`）唯一生成，但它既无路由也无调用方，所以**目前**只产生"文档里的死函数"；真正的 soft-404 风险在 `/app/*` —— `robots.ts:9` 只做 disallow，不阻止直连，`/app/focus/<不存在 id>/` 的行为取决于 `app/app/focus/[id]/page.tsx` 是否 `notFound()`（本轮未读该文件）。标**无法核实**，不建议照现文宣称"SEO 面完整且正确"（`§6.2` 第 3 条）。

未核实项（明确缺口，不作结论）：`web/public/_headers` 是否存在、是否配置 CSP / X-Frame-Options / Referrer-Policy / Permissions-Policy；`app/layout.tsx` 的 canonical 与 OG 兜底链；`not-found.tsx` 与 Pages 的 404 映射。本轮预算耗尽前未读取这三处，**不能**据此说"安全头缺失"，也不能说"完整"。

## 三、审计结论（对文档的净影响）

- 20 条中：**明确成立 8 条**（B1-01、B1-02、B2-01、B2-02、B2-03、B2-06、B2-09、B3-01）；**部分成立/需改写 3 条**（B2-04 核心泄漏场景不成立、应降 P3；B2-05 数字与内部矛盾；B3-03 标签组已漂移且修法过度、时长档位疑似不成立）；**无法核实 9 条**（B1-03/04、B2-07/08/10/11、B3-02/04/05）。
- 必须改的数字/行号：`StartButton` `:20-25` → `:13-16`；`enums.dart:25` → `:23`；§0.3"3 份 geo 数学" → 2 份；§6.1 B2-09 建议里的"B2-09" → `app/explore/page.tsx`。
- 必须改的判定：B2-04 的"StrictMode 必现泄漏"无代码支撑（三处 `cancelled` 前置检查已挡）；B3-03 的"5 标签不在同步链"与 `encounters.json` 事实相反，且两端已实测漂移 2 个 id / 3 个名称。
- 建议新增（已证实，各 1 条）：Focus3DMap 的 `cum` 用 raw 长度而 `geo.ts` 用 `distanceKm` 缩放（同一条路线两把尺子）；ExploreShell `failTimer` 未在 cleanup 清除（真定时器泄漏）；`ft.*` 无版本迁移（与 A3-settings-05 对称）；track 端点的 PII 面。

证据缺口（本轮未覆盖，需下一轮补读）：`lib/audio-engine.ts`、`lib/og.ts`、`app/page.tsx`、两个 `routes/[id]/page.tsx`、`app/explore/page.tsx`、`app/app/focus/[id]/page.tsx`、`app/layout.tsx`、`web/public/_headers`、`FocusMap.tsx` 全文行数、Flutter 侧时长档位定义。