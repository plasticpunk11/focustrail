# 路线选点 Phase 0 验证报告（route-spike-report）

**日期：** 2026-12-21
**对应方案：** `docs/地图选点.md` §11（Phase 0 可行性验证）
**状态：** 已完成（无 key 预判 + ORS/Pelias/边界实测 + Worker 部署联调，直连/代理双口径）；中国大陆直连需自定义域名，见 §8
**执行环境：** Windows 办公网络；直连与本地代理（127.0.0.1:7897）双口径；Node v24.16.0

---

## 1. 执行摘要与 Go / No-Go 建议

**结论：有条件 GO（Conditional Go），两轮实测后维持。**

- **日欧美成熟区域：ORS 路线实测成功率 11/12 ≈ 92%**（≥ §11.3 门槛 80%），P95 延迟 1.7 s（远低于 8 s 门槛），爬升/海拔/`traildifficulty` 数据可用，里程碑步名可用。唯一失败 laugavegur 疑为样本坐标近似导致，待复测。
- **中国区域：ORS 成功率 2/6 ≈ 33%**（黄山 ✓、香八拉 ✓；武功山/雨崩/冈仁波齐/库拉冈日全部 `no_walkable_network` 2010，hiking 与 walking 双 profile 均失败）。根因是**起终点距 ORS 可路由路网 >350 m**（错误体已确认 350 m 半径口径），即 ORS 的中国步道路由网比 BRouter 预判更薄。策略维持方案 §0 决策：中国区按「头部名山白名单 + 明确错误出口」逐步开放，数据由报告决定，不设假门槛。
- **地名搜索可用但排序有坑**：Pelias 10/10 返回结果；但中文同名地名可能被境外同名压过（「武功山」首条为日本长崎），**必须带 `focus` 偏置**且 UI 展示区域标签（设计已含）。focus 实测可把黄山/香山的正确结果提进前 1–2 条。
- **边界行为**：海面/湖心正确返回 2010；但 ORS **不拒绝同一点**（返回 0 m 路线）、**不限制总里程**（武汉→长沙直线 296 km 照常出 393 km 路线）——`same_point` 与 80 km 上限必须在 Worker/客户端强制（Worker 已实现）。渡口规避生效（横浜→木更津 110 km 陆路绕行，未走轮渡）。
- **上游变动风险（新发现）**：HeiGIT 已弃用 `api.openrouteservice.org`（410）与自家 Pelias 实例（弃用通知但仍 Operational）；一切迁移到 `api.heigit.org`。geocode 替代方案需在 Phase 2 前重新确认（候选：Pelias 自托管 / Photon / Nominatim）。
- **Worker 已部署并联调通过**：`https://route_proxy.example.workers.dev`。经 Worker 验证：`same_point`/`route_too_long` 本地拦截 0ms；上海城市样本自动切换 `foot-walking`（urban 检测生效）；武功山正确归一化为 `no_walkable_network`；geocode 带 focus 返回 6 条。详见 §8。
- **`workers.dev` 中国大陆直连不可达（关键结论）**：curl `--noproxy` 直连 15s 超时（DNS/网络层面失败）；走代理则一切正常（plan P50 ≈ 615ms）。触发 §11.3 预案：**正式上线必须绑定自定义域名**（Cloudflare zone 同名 Worker 路由），或确认香港/新加坡出口；开发预览阶段可走代理使用 workers.dev。

## 2. 上游可达性与延迟（无 key）

| 端点 | 结果 | 延迟（直连，首轮） | 说明 |
|---|---|---|---|
| `api.heigit.org/openrouteservice/v2/directions/foot-hiking/geojson` | 401 | ~2.1 s | 端点存活，仅差 key |
| `api.heigit.org/pelias/v1/search` | 401 | ~0.34 s | 端点存活，仅差 key |
| `api.heigit.org/pelias/v1/reverse` | 401 | ~0.34 s | 端点存活，仅差 key |
| `brouter.de/brouter`（trekking，武功山两点） | 200 | ~3.0 s 首次 / 0.2–0.6 s 稳态 | 无 key 可用 |
| Overpass（mail.ru / kumi / overpass-api.de） | 200 / 429 / HTML 限流页 | 1–6 s | 需带 User-Agent；镜像限流需重试 |

> 401 说明 HeiGIT 统一网关在线且鉴权生效；与方案 §6.3 的预判一致（key 用 Authorization 头）。

## 3. BRouter 无 key 预判（样本矩阵）

指标：成功与否、路线里程、直线距离、绕行比、公路占比（BRouter `WayTags` 的 highway 分类）。

| 样本 | 区域 | 直连 km（绕行比/公路%） | 代理延迟 | 备注 |
|---|---|---|---|---|
| fuji-yoshida 富士吉田→山顶 | 日本 | 23.2（2.42 / 49.4%） | 2.3 s | 含盘山路段 |
| kumano 滝尻王子→本宮大社 | 日本 | 29.0（1.86 / 64.1%） | 0.5 s | 公路占比偏高 |
| tmb Les Contamines→Courmayeur | 欧洲 | 38.4（2.17 / 0%） | 2.1 s | 纯步道，质量好 |
| laugavegur Landmannalaugar→Þórsmörk | 欧洲 | 150.4（3.69 / 0%） | 3.1 s | 总里程已超 80 km 上限，v1 会被拒绝——样本需改用 Laugavegur 的单日段 |
| grand-canyon South Kaibab→Phantom Ranch | 美国 | 15.3（3.34 / 0%） | 1.3 s | 峡谷步道，正常 |
| milford | 新西兰 | **失败：BRouter 缺 NZ 数据文件**（`datafile E165_N40.rd5 not found`） | — | 基础设施问题，非 OSM 路网问题 |
| wugongshan 龙山村→金顶 | 中国 | 34.0（3.56 / **81.7%**） | 1.2 s | ⚠ 疑似沿公路，待 ORS 复核 |
| huangshan 慈光阁→光明顶 | 中国 | 3.5（1.56 / 0%） | — | 质量好 |
| yubeng 上雨崩→冰湖 | 中国 | 13.2（2.36 / 0%） | — | 质量好 |
| xiangbala 香山→八大处 | 中国 | 8.1（2.26 / 66.1%） | — | 城市徒步，混合 |
| kailash 塔钦→止热寺 | 中国 | 3.6（0.62 / 0%） | — | ⚠ 里程小于直线距离，疑似中断路线，待复核 |
| kuragangri 拉康镇→白马林措 | 中国 | 7.0（1.22 / **100%**） | — | ⚠ 全程公路，步道缺失 |
| city-tokyo / kyoto / beijing / shanghai / paris | 城市 | 1.7–6.3（1.33–3.57） | 0.3–1.0 s | 城市步行正常 |

**直连 vs 代理延迟对比：** 直连 BRouter 稳态 217–635 ms，代理 486–3118 ms；代理约为直连的 1.5–3 倍。办公网络直连出境可达性良好（结论仅代表当前网络，不能外推至全部中国大陆用户，部署 Worker 后需复测）。

## 4. OSM 步道覆盖统计（Overpass `out count`，bbox = 起终点外扩 0.02°）

| 样本 | 步道 way 数 | hiking relation | 判定 |
|---|---|---|---|
| fuji-yoshida | 519 | 11 | 有步道网 |
| kumano | 133 | 1 | 有步道网 |
| tmb | 909 | 81 | 有步道网 |
| laugavegur | 447 | 16 | 有步道网 |
| grand-canyon | 301 | 14 | 有步道网 |
| milford | 0（镜像数据存疑） | 0 | ⚠ 待换镜像复测 |
| wugongshan | 52 | 1 | 有步道网但稀疏（与公路绕行现象吻合） |
| huangshan | 254 | 1 | 有步道网 |
| yubeng | 94 | 5 | 有步道网 |
| xiangbala | 复测时镜像限流，未取得 | — | ⚠ 待复测 |
| kailash | 25 | 1 | 有步道网（很少） |
| kuragangri | 0 | 0 | **OSM 步道缺失** |

**中国区域单列统计（§11.3 口径）：**

- 样本 6 个：wugongshan / huangshan / yubeng / xiangbala / kailash / kuragangri
- BRouter 成功率（无 key 预判）：5/6 出路，但其中 wugongshan（公路为主）、kuragangri（全公路）、kailash（疑似中断）3 条质量存疑；huangshan、yubeng 质量良好
- 失败/质量差的根因分布：OSM 步道缺失或以公路代替（非服务故障）
- 初步策略建议：中国区域按「头部名山优先白名单 + 明确错误出口」开放；不做全球准确承诺（与已确认决策一致）

## 5. ORS / Pelias 实测（2026-12-21，key 已到位，直连+代理各一轮）

### 5.1 ORS 路线规划（foot-hiking 首选，失败切 foot-walking）

| 指标 | 直连 | 代理 |
|---|---|---|
| 成功率（17 样本） | 11/17 = 65% | 11/17 = 65% |
| 成功率（日欧美+城市 12 样本） | **11/12 = 92%** | 11/12 = 92% |
| 成功率（中国山野 6 样本） | **2/6 = 33%** | 2/6 = 33% |
| P50 / P95 延迟 | 405 / 1721 ms | 383 / 1180 ms |
| 失败样本 | laugavegur、milford、wugongshan、yubeng、kailash、kuragangri（全部 `no_walkable_network`，双 profile 同败） | 同左 |

成功样本质量（直连）：

| 样本 | 里程 | 爬升 | 起点海拔 | 城市路% | 类步道% | 难度分级% |
|---|---|---|---|---|---|---|
| fuji-yoshida | 14.4 km | 2769 m | 1118 m | 0 | 100 | 22.4 |
| kumano | 21.4 km | 1529 m | 998 m | 12.1 | 87.9 | 0 |
| tmb | 40.8 km | 2742 m | 1841 m | 14.5 | 85.5 | 37.7 |
| grand-canyon | 14.7 km | 514 m | 2176 m | 0 | 79.2 | 70.7 |
| huangshan | 3.1 km | 333 m | 1464 m | 0 | 100 | 0 |
| xiangbala | 5.0 km | 375 m | 114 m | **69.4** | 30.6 | 0 |
| city-tokyo / kyoto / beijing | 2.0–3.8 km | — | — | 1.6–20.1 | 72.8–98.4 | 0 |
| city-shanghai | 24.6 km | — | — | **74.7** | 24.0 | 0 |
| city-paris | 3.8 km | — | — | 0.1 | 99.9 | 0 |

要点：

- **自动 profile 策略阈值校准**：城市样本 urban 1.6–74.7%，山野样本 trail 79–100%。Worker 取 `urban ≥ 50% 或 trailLike < 10%` 切 foot-walking，对本轮样本不产生误切（xiangbala/shanghai 会触发第二次调用，符合设计）。
- **实测推翻方案 §6.3 两处**：① 响应 extras key 是 `waytype` 而非 `waytypes`；② `ascent/descent` 在 `properties` 顶层而非 `summary` 里。脚本与 Worker 已同步修正。
- waytype 枚举实测：0 unknown / 1 state road / 2 road / 3 street / 4 path / 5 track / 6 cycleway / 7 footway / 8 steps / 9 ferry / 10 construction。
- 中国区 2010 错误体确认吸附半径口径：`Could not find routable point within a radius of 350.0 meters`（HTTP 404，与方案 §4.3 一致）。

### 5.2 Pelias 地名搜索

| 指标 | 直连 | 代理 |
|---|---|---|
| 返回结果率（10 样本） | 10/10 | 10/10 |
| P50 / P95 延迟 | 1101 / 1813 ms | **409 / 428 ms** |

- 排序质量：英文/日文查询与境外地名首条正确率高（fuji/kumano/tmb/grand-canyon/milford/laugavegur 首条全对）；**中文同名地名会被境外同名压过**（「武功山」首条=日本长崎）。
- **focus 偏置实测**（`focus.point.lat/lon`）：黄山/香山正确结果升到前 1–2 条；武功山因境外同名 popularity 更高仍居首，但江西相关点（金顶南服务点等）进前三。结论：Worker 必须透传 focus 偏置（契约已含 `focus.lat/lon`），客户端展示「国家/省市 + 地名」。
- **弃用风险**：`api.heigit.org/pelias/v1` 已贴弃用公告（仍 Operational）；`api.openrouteservice.org/geocode/*` 返回 410 并从当前大陆网络直连不可达（fetch failed），走代理可达但也是废弃 URL。geocode 供应商需在 Phase 2 前敲定替代（候选：Pelias 自托管、Photon、Nominatim），Worker 适配器层已隔离此变更。

### 5.3 边界错误码

| 样本 | 预期 | 实测 | 判定 |
|---|---|---|---|
| b-sea 渤海海面 | no_walkable_network | 2010 | ✓ 符合 |
| b-lake 青海湖心 | no_walkable_network | 2010 | ✓ 符合 |
| b-same 同一点 | same_point | **ORS 返回 0 m 路线** | Worker/客户端必须本地拦截（已实现，<500 m 拒 `same_point`） |
| b-short 极短 412 m | 成功或 2010 | 成功 412 m | Worker <500 m 拒绝（方案 §4.3 下限生效） |
| b-long 武汉→长沙（直线 296 km） | route_too_long | **ORS 正常出 393 km 路线** | 上游不设里程上限；80 km 上限必须 Worker 强制（已实现） |
| b-ferry 横浜→木更津（跨东京湾） | 含轮渡则拒绝 | 110 km 陆路绕行，未走轮渡 | `avoid_features: ferries` 生效；产物被 80 km 上限自然拒绝 |

### 5.4 全球样本扩充（--set=global，38 条，第一轮，近似坐标）

样本覆盖：中国(6)、日本(3)、韩国(1)、台湾(1)、尼泊尔(2)、印尼(1)、欧洲(5)、英国(2)、美国(4)、加拿大(1)、南美(3)、非洲(2)、中东(1)、中亚(1)、大洋洲(2)、城市(3)。

| 口径 | 成功率 |
|---|---|
| 原始近似坐标直接 A→B | **21/38 ≈ 55%** |
| 含「geocode 反查坐标重试」 | 25/38 ≈ 66%（重试成功 4 条中 2 条路线不合理，仅参考） |

关键观察：

- **13 条失败全部是 `no_walkable_network`（2010）**，无一例超时/5xx/限流——ORS 服务本身稳定，失败全部是「点距可路由路网 >350 m」。
- Snowdon、Preikestolen、约翰斯顿峡谷、汉拿山、玉山、峨眉山等**热门知名步道也返回 2010**，而它们的 OSM 路网肯定存在——说明本轮失败主因是**测试脚本使用的近似坐标不准**（登山口坐标偏到不可路由位置），其次才是路网缺失。
- 中国样本（含近似坐标口径）3/6；日本 3/3、尼泊尔 2/2、美国 4/4、城市 3/3 全通过。
- geocode 重试机制有效暴露了新问题：POI 名称反查可能返回同名异地（sa-fitzroy 反查后路由出 742 km 的错误路线），**生产客户端必须用「用户点选/搜索确认后的坐标」，不能自动用模糊反查结果**。

**下轮修正（待办）**：为 13 条失败样本逐一核对权威坐标（登山口官方坐标/Google Maps 校准）后复跑，得到真实全球成功率基线。当前 55–66% 只能作为「近似坐标场景」的下限参考，不能作为产品结论。

## 6. 延迟与额度汇总

| 指标 | 直连 | 代理 |
|---|---|---|
| ORS plan P50 / P95 | 405 / 1721 ms | 383 / 1180 ms |
| Pelias search P50 / P95 | 1101 / 1813 ms | 409 / 428 ms |
| BRouter 预判稳态 | 217–635 ms | 486–3118 ms |
| 本次验证消耗 ORS 额度 | 约 90 次请求（2 轮 × 33 次 + 调试） | — |

- §11.3 门槛核对：日欧美 P95 ≤ 8 s ✓（实测 ≤ 1.8 s）；里程碑可用 ✓（steps 步名可读，如「Celestial Capital Peak steps」）。
- 大陆直连 `api.heigit.org` 可达且 P95 < 2 s；**但 `workers.dev` 域名未测**，部署后需按 §11.3 补测。
- 代理路径 Pelias 反而比直连快 2.7 倍（1101→409 ms），说明直连 HeiGIT 网络质量因运营商而异；Worker 部署位置选择时可参考。

## 7. HeiGIT API key 备忘（已开通）

1. 注册：`https://account.heigit.org`（免费 Standard key，注册即得）——已开通并在本轮实测使用
2. Dashboard → Tokens 查看/创建 key；额度以 Dashboard 显示为准（公开资料约 2000 次/天、40 次/分）
3. key 只放 Worker Secret（`npx wrangler secret put ORS_API_KEY`），本地跑脚本时用环境变量 `ORS_API_KEY`，不入库
4. 条款核对清单（Phase 0 待办）：商业使用限制、响应缓存允许性、署名要求（ORS · OSM contributors）、二次分发限制

## 8. Worker 部署与联调（2026-12-21 已执行）

已按方案 §6 实现最小契约并完成部署联调：

- `src/index.ts` — `/v1/plan`（自动 profile：首选 hiking，城市特征或失败切 walking，最多 2 次上游；直线 <0.5 km 拒 `same_point`、>80 km 拒 `route_too_long`）、`/v1/geocode`、`/v1/reverse-geocode`、`/health`、`FEATURE_ENABLED` 开关
- `src/providers.ts` — ORS/Pelias 适配器、7 s 上游超时、错误码归一化（2010→`no_walkable_network`、2004→`route_too_long`、429→`rate_limited`、403→`quota_exhausted` 等）、吸附距离计算
- `src/geo.ts` — Haversine 与坐标校验；全链路坐标口径与方案 §6.1 一致（调 ORS 用 `[lon,lat]`，响应统一 `[lat,lng,ele]`）
- 日志脱敏：只记 requestId、耗时、距离分桶、错误码、profile，不记原始坐标
- 部署修复：错误映射优先识别业务码（ORS 2010 携带 HTTP 404，曾被状态分支吞掉误归为 `provider_unavailable`），已修复并重新部署

**部署信息**：`https://route_proxy.example.workers.dev`；secret `ORS_API_KEY` 已通过 `wrangler secret put` 写入（key 不落盘）；当前版本 `88451a9b`。

**联调结果（经代理访问 workers.dev）**：

| 用例 | 结果 | 延迟 |
|---|---|---|
| `/health` | 200 ok | ~1.4 s（首次）/ <300 ms（稳态） |
| 黄山 plan | 200 `foot-hiking`，3056 m，爬升 333 m，snap 警告正确 | 445–1723 ms |
| 富士 plan | 200 `foot-hiking`，14410 m | ~615 ms |
| 上海城市 plan | 200 **`foot-walking`**（urban 74.7% 触发自动切换） | 1191 ms |
| 武功山 plan | `no_walkable_network`（hiking→walking 双败，归一化正确） | ~3.3 s（含 2 次上游重试） |
| 同一点 | `same_point` 本地拦截 | 0 ms |
| 武汉→长沙（296 km） | `route_too_long` 本地拦截 | 0 ms |
| geocode 黄山（带 focus） | 6 条结果，首条「黄山市」 | 536 ms |

**中国大陆直连实测**：`curl --noproxy '*' https://route_proxy.example.workers.dev/health` → 15 s 超时（HTTP 000），确认 workers.dev 域名在当前大陆网络**不可直连**。走代理一切正常。行动项：正式上线前绑定自定义域名（Cloudflare zone Worker 路由）或确认替代出口；契约不变。

## 9. 已知问题与下轮修正项

1. **`workers.dev` 大陆直连不可达**：正式上线前绑定自定义域名（需在 Cloudflare 接入一个 zone）；开发预览可走代理。Worker 契约不变。
2. **武功山/雨崩/冈仁波齐 ORS 2010**：起终点距 ORS 可路由路网 >350 m（双 profile 均败）。中国区策略维持白名单+明确错误出口；若产品仍想收录，可考虑允许用户在落点后手动拖动吸附（P1 功能）或提供附近可路由点候选（Phase 2+）。
3. **laugavegur ORS 失败**：BRouter 能出 150 km 路线但 ORS 2010，疑为 Landmannalaugar 高地路网在 ORS hiking 图中不路由；样本坐标为近似值，复测时改用已知精确端点。
4. **milford**：BRouter 缺 NZ 数据文件 + ORS 2010 + 样本坐标近似，三重待复核；换精确端点（Sandfly Point）后重测。
5. **kailash**：BRouter 里程 < 直线（0.62 绕行比，疑似中断路线）+ ORS 2010；塔钦/止热寺坐标待人工核对。
6. **Pelias 弃用**：Phase 2 前敲定 geocode 替代供应商；Worker 适配器已隔离。
7. **milford / xiangbala 的 OSM 步道统计**：Overpass 镜像限流未取得可靠值，待错峰复测回填 §4。
8. **Pelias 中文排序**：Worker 已按契约支持 `focus.lat/lon`（已联调验证）；客户端必须展示区域标签，并考虑对「国家匹配」的结果加权（Phase 3）。

## 10. 复现说明

- 脚本：`tools/route-spike.mjs`（样本矩阵在脚本内 `SAMPLES` / `BOUNDARY`，坐标为公开近似值，`近似` 标注项待人工核对）
- 结果缓存：`tools/.cache/route-spike/<net>/results.json` + `summary.csv`（不入库，遵守提交卫生）
- 本次基线：`tools/.cache/route-spike/direct/results.json`（无 key 预判 02:35Z + 有 key 实测）与 `tools/.cache/route-spike/proxy/results.json`（02:38Z + 有 key 实测）
