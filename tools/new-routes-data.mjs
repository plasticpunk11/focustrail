// 全球虚拟徒步路线库 · 30 条（来自《全球虚拟徒步路线库_30条精选》文档）
// 每条：meta（文案/主题/难度等）+ bias（Photon 地理偏置）+ overpass 查询 + matchRe + milestones（锚点名/图标/说明）
// 几何来源策略：优先 OSM route=hiking relation；force:'brouter' 或无 relation 时用 Photon 锚点 + BRouter。

const STD_DISCLAIMER = '数据仅供参考，真实徒步请以专业轨迹与实地气象为准。';

export const ROUTES = [
  // ================= 亚洲 =================
  {
    id: 'kumano-nakahechi',
    meta: { name: '熊野古道中边路', englishName: 'Kumano Kodo Nakahechi', region: '日本·和歌山县', country: '日本', mountainRange: '纪伊山地', themes: ['古道', '朝圣', '森林'], difficulty: 3, daysSuggested: 3, intro: '沿着千年朝圣者的足迹，从滝尻王子拾级而上，穿过杉木林与雾中山道，最终抵达熊野本宫大社。石板路、王子社与原始森林交织，每一步都通向神域。', bestSeason: '春、秋较舒适；雨季与台风季需检查步道状况', distanceNote: '文档口径：中边路主线约37.8km（精华段约7–7.5km）；本线取OSM中边路主relation几何', souvenir: { id: 'souvenir-kumano', name: '熊野三山御守', subtitle: '中边路 · 本宫大社', story: '千年朝圣道上的一枚御守，见证你一步步走向熊野神域。', symbol: 'lantern' } },
    bias: { lat: 33.85, lng: 135.75 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"熊野古道 中辺路"];out geom;',
    matchRe: '熊野古道 中辺路', tol: 25,
    milestones: [
      { q: '滝尻王子', name: '滝尻王子', icon: 'start', note: '中边路起点，石阶与杉木林相伴出发' },
      { q: 'Takahara', name: '高原', icon: 'village', note: '山间小村与王子社，远眺群峰' },
      { q: '継桜王子', name: '継桜王子', icon: 'pass', note: '古杉环绕的王子社，中边路中点' },
      { q: '発心門王子', name: '発心門王子', icon: 'pass', note: '熊野本宫大社的入口之门' },
      { q: '熊野本宮大社', name: '熊野本宮大社', icon: 'peak', note: '熊野三山之一，朝圣终点', isFinish: true },
    ],
  },
  {
    id: 'nakasendo',
    meta: { name: '中山道马笼宿—妻笼宿', englishName: 'Nakasendo Magome–Tsumago', region: '日本·岐阜县/长野县', country: '日本', mountainRange: '木曾山脉', themes: ['历史驿道', '乡村', '森林'], difficulty: 2, daysSuggested: 1, intro: '沿江户时代中山道连接马笼宿与妻笼宿两座保存完好的驿站小镇，石板坡道、木造旅笼与森林小径一路相随，是轻量又完整的日本文化体验。', bestSeason: '春、秋最佳；雨雪天注意石板路湿滑', distanceNote: '文档口径：约8km单程；本线取OSM中山道relation几何', souvenir: { id: 'souvenir-nakasendo', name: '驿站木牌徽章', subtitle: '木曾路 · 马笼—妻笼', story: '两座驿站之间的古道记忆，藏进这一枚木牌。', symbol: 'cairn' } },
    bias: { lat: 35.525, lng: 137.565 }, force: 'brouter',
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"中山道|Nakasendo",i](35.42,137.4,35.66,137.75);out geom;',
    matchRe: '中山道|Nakasendo', tol: 15,
    milestones: [
      { q: 'Magome-juku', name: '马笼宿', icon: 'start', note: '石板坡道上的驿站小镇，旅程从这里开始' },
      { q: 'Tsumago-juku', name: '妻笼宿', icon: 'peak', note: '保存完好的江户驿站，古道终点', isFinish: true },
    ],
  },
  {
    id: 'fuji-yoshida',
    meta: { name: '富士山吉田线', englishName: 'Mt. Fuji · Yoshida Trail', region: '日本·山梨县', country: '日本', mountainRange: '富士山', themes: ['火山', '高山登顶', '日出'], difficulty: 5, daysSuggested: 2, intro: '从富士斯巴鲁线五合目出发，沿火山砾石坡逐段攀升，经山小屋群抵达剑峰山顶，在云海之上迎接日出——全球辨识度最高的登顶路线之一。', bestSeason: '官方攀登季通常7月初至9月上旬；以当年入山规定为准', distanceNote: '文档口径：五合目登顶约6.8km、下山约7.0km；本线取上行吉田线轨迹', souvenir: { id: 'souvenir-fuji', name: '剑峰日出木札', subtitle: '3776m · 富士山', story: '在山顶迎接第一缕日出，这枚木札记住你的登顶。', symbol: 'peak' } },
    bias: { lat: 35.37, lng: 138.73 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Yoshida",i](35.33,138.695,35.42,138.795);out geom;',
    matchRe: 'Yoshida', tol: 15,
    milestones: [
      { q: 'Fuji Subaru Line 5th Station', name: '五合目', icon: 'start', note: '吉田线登山口，云海在脚下铺开' },
      { q: 'Fuji 8th Station', name: '八合目', icon: 'camp', note: '山小屋群中段的休整点' },
      { q: 'Mount Fuji', name: '剑峰山顶', icon: 'peak', note: '海拔3776m，日本最高峰', isFinish: true },
    ],
  },
  {
    id: 'tiger-leaping-gorge',
    meta: { name: '虎跳峡高路', englishName: 'Tiger Leaping Gorge High Trail', region: '中国·云南省迪庆州', country: '中国', mountainRange: '横断山脉·玉龙/哈巴雪山', themes: ['峡谷', '高山', '江河'], difficulty: 4, daysSuggested: 2, intro: '金沙江在玉龙与哈巴雪山之间深切出世界级峡谷，高路沿悬崖横切、翻越二十八道拐，垂直景观反差强烈。', bestSeason: '春秋较舒适；雨季前后关注降雨与落石', distanceNote: '文档口径：常见高路约18.6–25km（起终点/轨迹口径不一）；本线取高路主线轨迹', souvenir: { id: 'souvenir-tiger', name: '金沙江峡谷徽章', subtitle: '虎跳峡 · 高路', story: '玉龙哈巴之间的峡谷记忆，二十八道拐一步一景。', symbol: 'ridge' } },
    bias: { lat: 27.25, lng: 100.12 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"虎跳峡|Tiger Leaping",i](27.05,99.9,27.45,100.35);out geom;',
    matchRe: '虎跳峡|Tiger Leaping', tol: 20,
    milestones: [
      { q: '虎跳峡', name: '桥头', icon: 'start', note: '高路起点，金沙江在谷底奔涌' },
      { q: 'Tiger Leaping Gorge', name: '二十八道拐', icon: 'pass', note: '连续之字形陡坡，耐力考验' },
      { q: 'Tina\'s Guesthouse', name: '中峡客栈', icon: 'peak', note: '高路终点，可下切中峡', isFinish: true },
    ],
  },
  {
    id: 'everest-ebc',
    meta: { name: '珠峰大本营徒步', englishName: 'Everest Base Camp Trek', region: '尼泊尔·昆布地区', country: '尼泊尔', mountainRange: '喜马拉雅', themes: ['喜马拉雅', '高山村落', '冰川'], difficulty: 5, daysSuggested: 14, intro: '从卢克拉沿都德科西河谷深入昆布地区，穿过南池山城、腾波切修道院与冰碛荒原，最终抵达珠峰大本营，是喜马拉雅最具标志性的长线。', bestSeason: '春季与秋季为常见窗口；按当年天气与航班复核', distanceNote: '文档口径：往返约2周、总里程因适应日与支线而异；本线取Lukla→EBC单程主轴线', souvenir: { id: 'souvenir-ebc', name: '昆布冰瀑罗盘', subtitle: '5364m · EBC', story: '面向世界之巅保持沉静与秩序。每一次专注，都在把你的意志海拔抬高一米。', symbol: 'compass' } },
    bias: { lat: 27.8, lng: 86.72 },
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Everest Base Camp|EBC",i](27.6,86.6,28.0,86.9);out geom;',
    matchRe: 'Everest Base Camp', tol: 30,
    milestones: [
      { q: 'Lukla', name: '卢卡拉', icon: 'start', note: '昆布门户，山谷徒步从这里开始' },
      { q: 'Namche Bazaar', name: '南池巴扎', icon: 'village', note: '马蹄形夏尔巴山镇，高海拔适应起点' },
      { q: 'Tengboche', name: '腾波切寺', icon: 'camp', note: '山脊古寺，阿玛达布朗峰近在咫尺' },
      { q: 'Everest Base Camp', name: '珠峰大本营', icon: 'peak', note: '海拔5364m，昆布冰瀑静立眼前', isFinish: true },
    ],
  },
  {
    id: 'huangshan',
    meta: { name: '黄山核心景区步行线', englishName: 'Huangshan Scenic Area', region: '中国·安徽省黄山市', country: '中国', mountainRange: '黄山', themes: ['奇松', '怪石', '云海', '山岳文化'], difficulty: 4, daysSuggested: 2, intro: '从云谷寺拾级而上，经北海、光明顶、鳌鱼峰到玉屏楼，奇松、怪石与云海在石阶两侧不断展开，是中国山岳景观的代表。', bestSeason: '春、秋与冬季雪景各有特点；云海与索道开放受天气影响', distanceNote: '文档口径：无统一全程距离（索道/开放路段/环线差异大）；本线取选定步行段', souvenir: { id: 'souvenir-huangshan', name: '迎客松云海章', subtitle: '黄山 · 光明顶', story: '松、石、云海之间的山岳记忆。', symbol: 'cloud' } },
    bias: { lat: 30.13, lng: 118.17 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"黄山|Huangshan",i](30.05,118.10,30.22,118.26);out geom;',
    matchRe: '黄山|Huangshan', tol: 20,
    milestones: [
      { q: '云谷寺', name: '云谷寺', icon: 'start', note: '登山起点，石阶穿林而上' },
      { q: '光明顶', name: '光明顶', icon: 'pass', note: '黄山第二高峰，云海观景处' },
      { q: '玉屏楼', name: '玉屏楼', icon: 'peak', note: '迎客松所在，经典终点', isFinish: true },
    ],
  },

  // ================= 欧洲 =================
  {
    id: 'laugavegur',
    meta: { name: '冰岛劳加维格徒步', englishName: 'Laugavegur Trail', region: '冰岛·高地', country: '冰岛', mountainRange: '冰岛中央高地', themes: ['火山', '彩色流纹岩', '黑沙荒原'], difficulty: 4, daysSuggested: 4, intro: '从兰德曼纳劳卡的五彩流纹岩山脊出发，穿越地热蒸汽、黑曜石与冰川河，最后走进Þórsmörk的桦树林。色彩从暖到冷再到绿，是冰岛高地最丰富的一段。', bestSeason: '6月下旬至9月中旬（依雪况与高地道路开放）', distanceNote: '文档口径：约54–55km单程；本线取BRouter锚点轨迹', souvenir: { id: 'souvenir-laugavegur', name: '高地火山岩徽章', subtitle: '彩色流纹岩 · 冰岛', story: '从彩色山脊到黑沙荒原，这枚徽章封存了冰岛高地最浓烈的色彩。', symbol: 'ridge' } },
    bias: { lat: 63.85, lng: -19.2 }, force: 'brouter',
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Laugavegur",i](63.55,-19.7,64.1,-18.6);out geom;',
    matchRe: 'Laugavegur', tol: 25,
    milestones: [
      { q: 'Landmannalaugar', name: '兰德曼纳劳卡', icon: 'start', note: '彩色流纹岩山脊的起点' },
      { q: 'Hrafntinnusker', name: '黑曜石营地', icon: 'camp', note: '高地第一夜，黑曜石与冰川荒原' },
      { q: 'Álftavatn', name: '天鹅湖', icon: 'camp', note: '湖畔营地，色彩转为冷调' },
      { q: 'Emstrur', name: '恩斯特勒', icon: 'camp', note: '黑沙荒原边缘的绿洲营地' },
      { q: 'Þórsmörk', name: '索斯莫克', icon: 'peak', note: '桦树林与冰川山谷的终点', isFinish: true },
    ],
  },
  {
    id: 'tour-du-mont-blanc',
    meta: { name: '环勃朗峰大环线 TMB', englishName: 'Tour du Mont Blanc', region: '法国/意大利/瑞士', country: '法国', mountainRange: '阿尔卑斯·勃朗峰', themes: ['阿尔卑斯', '冰川', '山村', '三国穿越'], difficulty: 4, daysSuggested: 11, intro: '一条路线穿越法意瑞三国，冰川、牧场与高山垭口交替出现，是最经典的长距离跨国徒步。', bestSeason: '夏季6月下旬至9月，以山屋开放与雪况为准', distanceNote: '文档口径：约170–174km（随变体变化）；本线取主线relation几何', souvenir: { id: 'souvenir-tmb', name: '三国界碑银章', subtitle: 'TMB · 三国穿越', story: '一条路，三个国家，一段长旅。', symbol: 'alpine' } },
    bias: { lat: 45.85, lng: 6.87 },
    overpass: '[out:json][timeout:120];relation["route"~"hiking|foot"]["name"~"Tour du Mont Blanc|TMB",i](45.6,6.6,46.1,7.2);out geom;',
    matchRe: 'Tour du Mont Blanc', tol: 30,
    milestones: [
      { q: 'Les Houches', name: '莱苏什', icon: 'start', note: '霞慕尼谷地起点' },
      { q: 'Courmayeur', name: '库尔马约尔', icon: 'village', note: '意大利侧的山村' },
      { q: 'Champex', name: '尚佩湖', icon: 'camp', note: '瑞士侧湖畔休整点' },
      { q: 'Chamonix', name: '霞慕尼回归', icon: 'peak', note: '绕行三国后回到勃朗峰脚下', isFinish: true },
    ],
  },
  {
    id: 'alta-via-1',
    meta: { name: '多洛米蒂高路一号', englishName: 'Alta Via 1', region: '意大利·多洛米蒂', country: '意大利', mountainRange: '多洛米蒂', themes: ['高山穿越', '石灰岩峰群', '山屋'], difficulty: 4, daysSuggested: 11, intro: '从布赖埃斯湖进入月球般的高原，石灰岩峰墙与山屋网络一路相伴，最终下到贝卢诺山谷，是阿尔卑斯最著名的高路之一。', bestSeason: '通常6月下旬至9月', distanceNote: '文档口径：约120–125km（约12阶段）；本线取主线relation几何', souvenir: { id: 'souvenir-altavia1', name: '多洛米蒂石灰岩徽章', subtitle: 'Alta Via 1', story: '峰墙与山屋之间的穿越记忆。', symbol: 'ridge' } },
    bias: { lat: 46.5, lng: 12.1 }, force: 'brouter',
    anchors: ['Lago di Braies', 'Lagazuoi', 'Croda da Lago', 'Belluno'],
    overpass: '[out:json][timeout:120];relation["route"~"hiking|foot"]["name"~"Alta Via 1|Alta Via",i](46.3,11.8,46.75,12.4);out geom;',
    matchRe: 'n\\. 1 delle Dolomiti', tol: 30,
    milestones: [
      { q: 'Lago di Braies', name: '布赖埃斯湖', icon: 'start', note: '高路起点，翡翠色湖面' },
      { q: 'Fanes', name: '法内斯高原', icon: 'camp', note: '月球般的高原与山屋' },
      { q: 'Civetta', name: '奇维塔峰墙', icon: 'peak', note: '巨大的石灰岩峰墙，终点方向', isFinish: true },
    ],
  },
  {
    id: 'west-highland-way',
    meta: { name: '苏格兰西高地之路', englishName: 'West Highland Way', region: '英国·苏格兰', country: '英国', mountainRange: '苏格兰高地', themes: ['湖泊', '高地荒原', '乡村'], difficulty: 3, daysSuggested: 7, intro: '从米尔盖出发，沿洛蒙德湖、兰诺赫荒原与格伦科山谷一路向北，雾气、湖岸与小村庄交织，是苏格兰最经典的长距离步道。', bestSeason: '春末至初秋；全年天气多变', distanceNote: '文档口径：154km（96英里）；本线取主线relation几何', souvenir: { id: 'souvenir-whw', name: '高地荒原徽章', subtitle: '96 miles · 苏格兰', story: '湖泊、荒原与雾中的苏格兰。', symbol: 'stone' } },
    bias: { lat: 56.3, lng: -4.6 },
    relationIds: [19772647, 19772648, 19772650, 19772651, 19772652, 19772653, 19772654, 19772655, 19772656],
    overpass: null,
    matchRe: 'West Highland Way', tol: 30,
    milestones: [
      { q: 'Milngavie', name: '米尔盖', icon: 'start', note: '步道南端起点' },
      { q: 'Loch Lomond', name: '洛蒙德湖', icon: 'village', note: '苏格兰最大湖泊的东岸' },
      { q: 'Rannoch Moor', name: '兰诺赫荒原', icon: 'camp', note: '空旷辽阔的高地荒原' },
      { q: 'Fort William', name: '威廉堡', icon: 'peak', note: '步道北端终点，本尼维斯山脚下', isFinish: true },
    ],
  },
  {
    id: 'camino-frances',
    meta: { name: '法国之路 Camino Francés', englishName: 'Camino Francés', region: '法国/西班牙', country: '西班牙', mountainRange: '比利牛斯—加利西亚', themes: ['朝圣', '乡村', '历史城镇'], difficulty: 3, daysSuggested: 35, intro: '从圣让皮耶德波尔翻越比利牛斯，穿越潘普洛纳、布尔戈斯、莱昂直到圣地亚哥大教堂，是一条穿越村庄、古桥与教堂的社会文化长旅。', bestSeason: '春季与秋季常见；夏季内陆高温', distanceNote: '文档口径：约765–780km（随起点与变体变化）；本线取主线relation几何', souvenir: { id: 'souvenir-camino', name: '加利西亚扇贝铜章', subtitle: 'Camino Francés', story: '一路向西，走向圣地亚哥。', symbol: 'shell' } },
    bias: { lat: 42.8, lng: -2.0 }, force: 'brouter',
    anchors: ['Saint-Jean-Pied-de-Port', 'Burgos', 'Leon', 'Santiago de Compostela'],
    overpass: '[out:json][timeout:180];relation["route"~"hiking|foot"]["name"~"Camino Francés|Camino Frances",i](42.4,-8.7,43.2,-1.3);out geom;',
    matchRe: 'Camino Franc', tol: 45,
    milestones: [
      { q: 'Saint-Jean-Pied-de-Port', name: '圣让皮耶德波尔', icon: 'start', note: '法国之路起点，翻越比利牛斯' },
      { q: 'Pamplona', name: '潘普洛纳', icon: 'village', note: '穿越比利牛斯后的第一座大城' },
      { q: 'Burgos', name: '布尔戈斯', icon: 'village', note: '卡斯蒂利亚高原上的古城' },
      { q: 'Santiago de Compostela', name: '圣地亚哥', icon: 'peak', note: '朝圣终点，大教堂前广场', isFinish: true },
    ],
  },
  {
    id: 'tre-cime',
    meta: { name: '三峰山环线', englishName: 'Tre Cime di Lavaredo Loop', region: '意大利·多洛米蒂', country: '意大利', mountainRange: '多洛米蒂', themes: ['标志性山峰', '高山草甸', '山屋'], difficulty: 2, daysSuggested: 1, intro: '三座巨大岩峰构成极强的视觉符号，环线在草甸与岩壁间展开，是短时间内就能完成的经典山峰环游。', bestSeason: '夏季至初秋，山屋多在6–9月开放', distanceNote: '文档口径：约9.5km环线（约400m爬升）；本线取环线relation几何', souvenir: { id: 'souvenir-trecime', name: '三峰全景徽章', subtitle: 'Tre Cime · Dolomiti', story: '三座岩峰环绕的完整记忆。', symbol: 'peak' } },
    bias: { lat: 46.62, lng: 12.30 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Tre Cime|Lavaredo|Drei Zinnen",i](46.58,12.25,46.66,12.36);out geom;',
    matchRe: 'Tre Cime|Lavaredo|Drei Zinnen', tol: 12,
    milestones: [
      { q: 'Rifugio Auronzo', name: '奥龙佐山屋', icon: 'start', note: '环线起点，三峰正面全景' },
      { q: 'Rifugio Locatelli', name: '洛卡特利山屋', icon: 'camp', note: '三峰背后的经典山屋' },
      { q: 'Rifugio Auronzo', name: '回到奥龙佐', icon: 'peak', note: '环线闭合，全景相册解锁', isFinish: true },
    ],
  },
  {
    id: 'cinque-terre',
    meta: { name: '五渔村蓝色小径', englishName: 'Sentiero Azzurro', region: '意大利·利古里亚', country: '意大利', mountainRange: '利古里亚海岸', themes: ['海岸', '彩色村庄', '梯田'], difficulty: 2, daysSuggested: 1, intro: '地中海海岸与五座彩色村庄由蓝色小径相连，葡萄梯田、海边房屋与港湾交替出现，与其他山地路线形成鲜明反差。', bestSeason: '春秋较舒适；夏季日晒强、游客多', distanceNote: '文档口径：约12km（部分路段或因维护关闭）；本线取主线relation几何', souvenir: { id: 'souvenir-cinqueterre', name: '五渔村海岸徽章', subtitle: 'Sentiero Azzurro', story: '彩色村庄串起的海岸线。', symbol: 'compass' } },
    bias: { lat: 44.13, lng: 9.70 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Verde Azzurro|Sentiero Azzurro|Cinque Terre",i](44.0,9.6,44.2,9.8);out geom;',
    matchRe: 'Riomaggiore - Monterosso', tol: 12,
    milestones: [
      { q: 'Monterosso', name: '蒙特罗索', icon: 'start', note: '蓝色小径北端，海滩村庄' },
      { q: 'Vernazza', name: '韦尔纳扎', icon: 'village', note: '彩色房屋环抱的小港' },
      { q: 'Riomaggiore', name: '里奥马焦雷', icon: 'peak', note: '南端村庄，爱之路方向', isFinish: true },
    ],
  },

  // ================= 北美洲 =================
  {
    id: 'mist-trail',
    meta: { name: '优胜美地迷雾瀑布步道', englishName: 'Yosemite Mist Trail', region: '美国·加利福尼亚州', country: '美国', mountainRange: '内华达山脉', themes: ['瀑布', '花岗岩峡谷', '森林'], difficulty: 4, daysSuggested: 1, intro: '极短距离内穿过森林、河流与强烈的水雾，抵达弗纳尔瀑布顶端，是最适合“短时进入自然”的路线。', bestSeason: '春季瀑布水量大；夏季人流多', distanceNote: '文档口径：至Vernal Fall顶约3.9km往返（至Footbridge约2.6km往返）；本线取单程至瀑布顶', souvenir: { id: 'souvenir-mist', name: '迷雾瀑布水雾徽章', subtitle: 'Vernal Fall', story: '被水雾打湿的一小段自然。', symbol: 'cloud' } },
    bias: { lat: 37.727, lng: -119.545 }, force: 'brouter',
    anchors: ['Happy Isles', 'Vernal Fall'],
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Mist Trail|Vernal",i](37.70,-119.58,37.75,-119.51);out geom;',
    matchRe: 'Mist Trail|Vernal', tol: 10,
    milestones: [
      { q: 'Happy Isles', name: '快乐岛', icon: 'start', note: '步道起点，默塞德河畔' },
      { q: 'Vernal Fall Footbridge', name: '弗纳尔瀑布桥', icon: 'village', note: '第一处观瀑点' },
      { q: 'Vernal Fall', name: '弗纳尔瀑布顶', icon: 'peak', note: '花岗岩石阶登顶，水雾扑面', isFinish: true },
    ],
  },
  {
    id: 'south-kaibab',
    meta: { name: '大峡谷南凯巴布步道', englishName: 'South Kaibab Trail', region: '美国·亚利桑那州', country: '美国', mountainRange: '大峡谷', themes: ['峡谷', '红岩层', '观景脊线'], difficulty: 4, daysSuggested: 1, intro: '从南缘沿陡峭的之字形步道一路下切，越过Ooh Aah Point直抵Cedar Ridge，把巨大的红色岩层剖面一层层展开在眼前。下行轻快，回程才是真正的考验。', bestSeason: '春秋较适合；夏季高温、冬季冰雪', distanceNote: '文档口径：至Cedar Ridge约4.8km往返（单程约2.4km）；本线取单程Ooh Aah→Cedar Ridge段轨迹', souvenir: { id: 'souvenir-kaibab', name: '大峡谷红岩徽章', subtitle: 'Cedar Ridge · 峡谷', story: '一层层红色岩壁在脚下展开，这枚徽章记住了你深入峡谷又爬回边缘的专注。', symbol: 'stone' } },
    bias: { lat: 36.05, lng: -112.08 }, force: 'brouter',
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"South Kaibab",i](36.02,-112.13,36.09,-112.04);out geom;',
    matchRe: 'South Kaibab', tol: 10,
    milestones: [
      { q: 'South Kaibab Trailhead', name: '南凯巴布登山口', icon: 'start', note: '从南缘步道口开始下切' },
      { q: 'Ooh Aah Point', name: 'Ooh Aah Point', icon: 'pass', note: '第一个观景平台，峡谷豁然展开' },
      { q: 'Cedar Ridge', name: '雪松岭', icon: 'peak', note: '本次折返点，红色岩层尽收眼底', isFinish: true },
    ],
  },
  {
    id: 'zion-narrows',
    meta: { name: '锡安河床峡谷', englishName: 'The Narrows', region: '美国·犹他州', country: '美国', mountainRange: '锡安国家公园', themes: ['河流徒步', '狭缝峡谷', '红色岩壁'], difficulty: 4, daysSuggested: 1, intro: '沿维京河逆流而上，峡谷逐渐收窄成高耸的红色岩壁，是路线库里最沉浸、最不像普通山路的体验。', bestSeason: '需按河流流量与山洪预报决定能否进入', distanceNote: '文档口径：至Big Spring最远约15.1km往返；本线取单程至Big Spring', souvenir: { id: 'souvenir-narrows', name: '狭缝峡谷岩壁徽章', subtitle: 'The Narrows', story: '赤壁夹峙的一线天光。', symbol: 'stone' } },
    bias: { lat: 37.30, lng: -112.95 }, force: 'brouter',
    anchors: ['Temple of Sinawava', 'Big Spring'],
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Narrows",i](37.27,-113.0,37.33,-112.92);out geom;',
    matchRe: 'Narrows', tol: 15,
    milestones: [
      { q: 'Temple of Sinawava', name: '西纳瓦瓦神庙', icon: 'start', note: '河床徒步起点' },
      { q: 'Orderville Canyon', name: '奥德维尔岔口', icon: 'pass', note: '峡谷变窄的关键节点' },
      { q: 'Big Spring', name: '大泉', icon: 'peak', note: '日间折返所能到达的最远点', isFinish: true },
    ],
  },
  {
    id: 'kalalau-trail',
    meta: { name: '纳帕利海岸步道', englishName: 'Kalalau Trail', region: '美国·夏威夷州考艾岛', country: '美国', mountainRange: '考艾岛海岸', themes: ['海岸悬崖', '热带山谷', '海滩'], difficulty: 5, daysSuggested: 2, intro: '海岸断崖、绿色山谷与海滩交替，是热带海岸探险的代表路线。', bestSeason: '天气与降雨影响大；出发前核实公园关闭与海况', distanceNote: '文档口径：全线至Kalalau Beach约17.7km单程；本线取前段有效轨迹', souvenir: { id: 'souvenir-kalalau', name: '纳帕利海崖徽章', subtitle: 'Kalalau · Kauai', story: '海崖与热带山谷的尽头。', symbol: 'compass' } },
    bias: { lat: 22.22, lng: -159.58 }, force: 'brouter',
    anchors: ['Haena', 'Hanakapiai Beach', 'Kalalau Beach'],
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Kalalau",i](22.15,-159.68,22.25,-159.5);out geom;',
    matchRe: 'Kalalau', tol: 20,
    milestones: [
      { q: 'Haena', name: '哈埃纳海滩', icon: 'start', note: '步道起点，考艾岛北岸' },
      { q: 'Hanakapiai Beach', name: '哈纳卡皮艾海滩', icon: 'village', note: '前段常见的日间折返点' },
      { q: 'Kalalau Beach', name: '卡拉劳海滩', icon: 'peak', note: '全线终点，需过夜许可', isFinish: true },
    ],
  },
  {
    id: 'bryce-queens-garden',
    meta: { name: '布莱斯峡谷女王花园环线', englishName: "Bryce Queen's Garden + Navajo Loop", region: '美国·犹他州', country: '美国', mountainRange: '布莱斯峡谷', themes: ['石林', '侵蚀地貌', '峡谷'], difficulty: 3, daysSuggested: 1, intro: '独特的石柱地貌辨识度极高，短距离即可沿女王花园与纳瓦霍环线形成完整的石林体验。', bestSeason: '春秋较舒适；冬季部分Wall Street路段关闭', distanceNote: '文档口径：组合环线约4.6km；本线取环线relation几何', souvenir: { id: 'souvenir-bryce', name: '布莱斯石柱徽章', subtitle: "Queen's Garden", story: '石柱林间的短环线记忆。', symbol: 'stone' } },
    bias: { lat: 37.63, lng: -112.17 }, force: 'brouter',
    anchors: ['Sunrise Point', "Queen's Garden", 'Sunset Point'],
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Queen\'s Garden|Navajo",i](37.61,-112.19,37.65,-112.14);out geom;',
    matchRe: "Queen's Garden|Navajo", tol: 12,
    milestones: [
      { q: 'Sunrise Point', name: '日出点', icon: 'start', note: '环线起点，晨光中的石林' },
      { q: "Queen's Garden", name: '女王花园', icon: 'village', note: '石柱群中的下切路段' },
      { q: 'Sunset Point', name: '日落点', icon: 'peak', note: '环线终点，Thor\'s Hammer 近旁', isFinish: true },
    ],
  },

  // ================= 南美洲 =================
  {
    id: 'inca-trail',
    meta: { name: '印加古道经典线', englishName: 'Classic Inca Trail', region: '秘鲁·库斯科/马丘比丘', country: '秘鲁', mountainRange: '安第斯', themes: ['古文明', '山地云雾林', '遗址'], difficulty: 4, daysSuggested: 4, intro: '沿古石路穿过云雾林与印加遗址，翻越死人垭口，最终从太阳门俯瞰马丘比丘，是叙事终点最明确的长线。', bestSeason: '5–9月较干燥；2月常有维护关闭', distanceNote: '文档口径：经典4日线路约43km；本线取主线relation几何', souvenir: { id: 'souvenir-inca', name: '太阳门古城徽章', subtitle: 'Intipunku · Machu Picchu', story: '穿过太阳门初见马丘比丘。', symbol: 'cairn' } },
    bias: { lat: -13.2, lng: -72.5 },
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Inca Trail|Camino Inca",i](-13.4,-72.75,-12.95,-72.25);out geom;',
    matchRe: 'Inca Trail|Camino Inca', tol: 25,
    milestones: [
      { q: 'Piscacucho', name: 'Km82 起点', icon: 'start', note: '印加古道徒步起点' },
      { q: 'Dead Woman Pass', name: '死人垭口', icon: 'pass', note: '全线最高点，海拔约4215m' },
      { q: 'Intipunku', name: '太阳门', icon: 'pass', note: '俯瞰马丘比丘的古城之门' },
      { q: 'Machu Picchu', name: '马丘比丘', icon: 'peak', note: '云雾中的天空之城，终点', isFinish: true },
    ],
  },
  {
    id: 'w-trek',
    meta: { name: '百内国家公园 W 线', englishName: 'Torres del Paine W Trek', region: '智利·巴塔哥尼亚', country: '智利', mountainRange: '巴塔哥尼亚', themes: ['花岗岩尖峰', '冰川湖', '草原'], difficulty: 4, daysSuggested: 5, intro: '三座花岗岩塔、法国谷与格雷冰川构成三组强烈视觉资产，是巴塔哥尼亚的旗舰长线。', bestSeason: '南半球春夏至初秋；冬季需专业向导', distanceNote: '文档口径：约70–80km（依支线/船运/营地组合）；本线取W线主线', souvenir: { id: 'souvenir-wtrek', name: '百内三塔徽章', subtitle: 'Base Torres', story: '三塔之下的风与冰川。', symbol: 'alpine' } },
    bias: { lat: -50.95, lng: -72.9 },
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Torres del Paine|W Trek",i](-51.1,-73.3,-50.8,-72.6);out geom;',
    matchRe: 'Torres del Paine|W Trek', tol: 30,
    milestones: [
      { q: 'Torres del Paine', name: '托雷斯营地', icon: 'start', note: 'W线东端起点的巴塔哥尼亚荒野' },
      { q: 'Base Torres', name: '三塔基地', icon: 'village', note: '仰望三座花岗岩塔' },
      { q: 'Valle del Frances', name: '法国谷', icon: 'pass', note: 'W线中段的山谷' },
      { q: 'Glaciar Grey', name: '格雷冰川', icon: 'peak', note: '巨大的冰川浮冰，终点', isFinish: true },
    ],
  },
  {
    id: 'fitz-roy',
    meta: { name: '菲茨罗伊峰三湖线', englishName: 'Laguna de los Tres', region: '阿根廷·巴塔哥尼亚 El Chaltén', country: '阿根廷', mountainRange: '巴塔哥尼亚', themes: ['冰川湖', '花岗岩山峰', '高山草甸'], difficulty: 4, daysSuggested: 1, intro: '菲茨罗伊山群与蓝绿色冰川湖构成经典巴塔哥尼亚画面，有短线与全程两个版本。', bestSeason: '南半球春夏至初秋；冬季检查雪冰与步道', distanceNote: '文档口径：至三湖约25km往返（短线至Capri约8km往返）；本线取单程主线', souvenir: { id: 'souvenir-fitzroy', name: '菲茨罗伊尖峰徽章', subtitle: 'Laguna de los Tres', story: '蓝绿冰湖之上的花岗岩尖峰。', symbol: 'peak' } },
    bias: { lat: -49.33, lng: -72.9 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Laguna de los Tres|Fitz Roy",i](-49.4,-73.0,-49.25,-72.85);out geom;',
    matchRe: 'Laguna de los Tres|Fitz Roy', tol: 20,
    milestones: [
      { q: 'El Chalten', name: '查尔腾', icon: 'start', note: '巴塔哥尼亚徒步小镇，起点' },
      { q: 'Laguna Capri', name: '卡普里湖', icon: 'village', note: '短线终点，菲茨罗伊倒影' },
      { q: 'Laguna de los Tres', name: '三湖', icon: 'peak', note: '最后陡坡后的冰川湖，终点', isFinish: true },
    ],
  },
  {
    id: 'santa-cruz-trek',
    meta: { name: '圣克鲁斯徒步', englishName: 'Santa Cruz Trek', region: '秘鲁·Cordillera Blanca', country: '秘鲁', mountainRange: '安第斯·布兰卡', themes: ['冰川山谷', '高山湖', '山口'], difficulty: 4, daysSuggested: 4, intro: '冰川、蓝绿色湖泊与高山垭口连续展开，比印加古道更偏原始自然。', bestSeason: '5–9月较干燥', distanceNote: '文档口径：约45–50km（常见4日3夜）；本线取主线relation几何', souvenir: { id: 'souvenir-santacruz', name: '布兰卡冰川湖徽章', subtitle: 'Santa Cruz · Huascarán', story: '冰川与高山湖的荒野记忆。', symbol: 'alpine' } },
    bias: { lat: -8.9, lng: -77.5 },
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Santa Cruz",i](-9.1,-77.7,-8.7,-77.3);out geom;',
    matchRe: 'Santa Cruz', tol: 25,
    milestones: [
      { q: 'Vaquería', name: '瓦克里亚', icon: 'start', note: '山谷起点' },
      { q: 'Punta Union', name: '联盟垭口', icon: 'pass', note: '约4750m的高山垭口' },
      { q: 'Cashapampa', name: '卡沙潘帕', icon: 'peak', note: '山谷终点', isFinish: true },
    ],
  },

  // ================= 非洲 =================
  {
    id: 'kilimanjaro-machame',
    meta: { name: '乞力马扎罗马查梅线', englishName: 'Kilimanjaro Machame Route', region: '坦桑尼亚·乞力马扎罗国家公园', country: '坦桑尼亚', mountainRange: '乞力马扎罗', themes: ['火山登山', '生态带变化', '雪峰'], difficulty: 5, daysSuggested: 7, intro: '从热带雨林到高山荒漠再到非洲之巅，生态带变化明显，是渐进式的多章节攀登。', bestSeason: '干季较稳定；以公园与当年气象为准', distanceNote: '文档口径：约60–65km（6–7日版本）；本线取Machame上行主线', souvenir: { id: 'souvenir-kilimanjaro', name: '乌呼鲁峰徽章', subtitle: '5895m · Uhuru Peak', story: '从雨林走向非洲之巅。', symbol: 'peak' } },
    bias: { lat: -3.07, lng: 37.35 }, force: 'brouter',
    anchors: ['Machame Gate', 'Machame Camp', 'Shira Camp', 'Barranco Camp', 'Barafu Camp', 'Uhuru Peak'],
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Machame",i](-3.2,37.25,-2.95,37.55);out geom;',
    matchRe: 'Machame', tol: 30,
    milestones: [
      { q: 'Machame Gate', name: '马查梅门', icon: 'start', note: '雨林中的登山口' },
      { q: 'Barranco Camp', name: '巴兰科营地', icon: 'camp', note: '巴兰科墙下的营地' },
      { q: 'Barafu Camp', name: '巴拉夫营地', icon: 'camp', note: '登顶前的冲顶营地' },
      { q: 'Uhuru Peak', name: '乌呼鲁峰', icon: 'peak', note: '海拔5895m，非洲最高点', isFinish: true },
    ],
  },
  {
    id: 'table-mountain',
    meta: { name: '桌山普拉特克利普峡谷', englishName: 'Table Mountain Platteklip Gorge', region: '南非·开普敦', country: '南非', mountainRange: '桌山', themes: ['山地', '城市全景', '海岸线'], difficulty: 3, daysSuggested: 1, intro: '从城市边缘直接登上桌山平台，城市、海湾与海洋视野有极强的地理辨识度。', bestSeason: '天气稳定、能见度好时；桌山天气变化快', distanceNote: '文档口径：约3km单程上山；本线取单程轨迹', souvenir: { id: 'souvenir-table', name: '桌山平顶徽章', subtitle: 'Table Mountain · Cape Town', story: '城市之上的平坦山顶。', symbol: 'ridge' } },
    bias: { lat: -33.96, lng: 18.40 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Platteklip|Table Mountain",i](-33.99,18.36,-33.94,18.43);out geom;',
    matchRe: 'Platteklip', tol: 15,
    milestones: [
      { q: 'Tafelberg Road', name: '特尔费伯格路', icon: 'start', note: '桌山步道起点' },
      { q: 'Table Mountain', name: '桌山平台', icon: 'peak', note: '平顶山顶，俯瞰开普敦与海湾', isFinish: true },
    ],
  },
  {
    id: 'mount-toubkal',
    meta: { name: '图卜卡勒山经典登顶', englishName: 'Mount Toubkal', region: '摩洛哥·阿特拉斯山脉', country: '摩洛哥', mountainRange: '阿特拉斯', themes: ['高山', '柏柏尔村落', '岩石荒原'], difficulty: 4, daysSuggested: 3, intro: '北非最高峰与阿特拉斯山村形成独特的人文高山体验，从伊姆利尔出发经圣所逐步登顶。', bestSeason: '晚春至秋季较温和；冬季需冰雪装备', distanceNote: '文档口径：常见2–3日（里程未锁定统一km）；本线取Imlil→Toubkal轨迹', souvenir: { id: 'souvenir-toubkal', name: '图卜卡勒峰徽章', subtitle: '4167m · 阿特拉斯', story: '北非之巅的岩石与村落。', symbol: 'stone' } },
    bias: { lat: 31.06, lng: -7.92 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"Toubkal",i](31.0,-8.0,31.1,-7.85);out geom;',
    matchRe: 'Toubkal', tol: 20,
    milestones: [
      { q: 'Imlil', name: '伊姆利尔', icon: 'start', note: '阿特拉斯山村的起点' },
      { q: 'Toubkal Refuge', name: '图卜卡勒避难所', icon: 'camp', note: '海拔约3207m的登顶基地' },
      { q: 'Toubkal', name: '图卜卡勒峰', icon: 'peak', note: '海拔4167m，北非最高峰', isFinish: true },
    ],
  },

  // ================= 大洋洲 =================
  {
    id: 'milford-track',
    meta: { name: '米尔福德步道', englishName: 'Milford Track', region: '新西兰·峡湾国家公园', country: '新西兰', mountainRange: '峡湾地区', themes: ['原始雨林', '冰川山谷', '瀑布'], difficulty: 4, daysSuggested: 4, intro: '被冰川雕刻的山谷、原始雨林与巨大瀑布连续展开，是新西兰最著名的多日步道。', bestSeason: 'Great Walks旺季通常11月至次年4月', distanceNote: '文档口径：53.5km单程；本线取主线relation几何', souvenir: { id: 'souvenir-milford', name: '米尔福德峡湾徽章', subtitle: 'Milford Track', story: '雨林与峡湾之间的四日。', symbol: 'cloud' } },
    bias: { lat: -44.7, lng: 167.9 },
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Milford Track",i](-45.0,167.5,-44.4,168.2);out geom;',
    matchRe: 'Milford Track', tol: 25,
    milestones: [
      { q: 'Glade Wharf', name: '格莱德码头', icon: 'start', note: '步道起点，克林顿河谷' },
      { q: 'Mintaro Hut', name: '明塔罗小屋', icon: 'camp', note: '翻越山口前的小屋' },
      { q: 'Mackinnon Pass', name: '麦金农山口', icon: 'pass', note: '全线最高点，瀑布群景观' },
      { q: 'Sandfly Point', name: '桑德弗莱角', icon: 'peak', note: '峡湾边的终点', isFinish: true },
    ],
  },
  {
    id: 'overland-track',
    meta: { name: '塔斯马尼亚跨陆步道', englishName: 'Overland Track', region: '澳大利亚·塔斯马尼亚', country: '澳大利亚', mountainRange: '塔斯马尼亚荒野', themes: ['高山荒野', '冰川湖', '雨林'], difficulty: 5, daysSuggested: 6, intro: '冰川谷地、桉树林、草甸与高山平台组成澳大利亚标志性的高山荒野穿越。', bestSeason: '夏季徒步旺季；冬季需荒野与雪地经验', distanceNote: '文档口径：65km单程（含湖岸步行可增约17.5km）；本线取主步道', souvenir: { id: 'souvenir-overland', name: '跨陆荒野徽章', subtitle: 'Overland Track', story: '摇篮山到圣克莱尔湖的荒野。', symbol: 'alpine' } },
    bias: { lat: -41.9, lng: 146.0 },
    relationIds: [7765187, 7765186, 7765185, 7765184, 7765183, 7765182],
    overpass: null,
    matchRe: 'Overland Track', tol: 30,
    milestones: [
      { q: 'Ronny Creek', name: '罗尼溪', icon: 'start', note: '摇篮山旁的起点' },
      { q: 'Waterfall Valley', name: '瀑布谷', icon: 'camp', note: '第一夜的高山草甸营地' },
      { q: 'Kia Ora', name: '基奥拉', icon: 'camp', note: '中段的高山平台营地' },
      { q: 'Lake St Clair', name: '圣克莱尔湖', icon: 'peak', note: '澳洲最深湖泊，终点', isFinish: true },
    ],
  },
  {
    id: 'tongariro-crossing',
    meta: { name: '汤加里罗高山穿越', englishName: 'Tongariro Alpine Crossing', region: '新西兰·汤加里罗国家公园', country: '新西兰', mountainRange: '汤加里罗', themes: ['火山口', '翡翠湖', '地热'], difficulty: 4, daysSuggested: 1, intro: '火山地貌变化强烈，红火山口与翡翠湖形成极具记忆点的色彩体验。', bestSeason: '11月至次年4月较适合普通步行者；冬季需高山技能', distanceNote: '文档口径：20.2km单程；本线取单程轨迹', souvenir: { id: 'souvenir-tongariro', name: '翡翠湖火山徽章', subtitle: 'Tongariro Crossing', story: '红火山口与翡翠湖的穿越。', symbol: 'star' } },
    bias: { lat: -39.13, lng: 175.65 },
    relationIds: [104369],
    overpass: null,
    matchRe: 'Tongariro', tol: 20,
    milestones: [
      { q: 'Mangatepopo', name: '芒加特波波', icon: 'start', note: '穿越起点，火山碎石坡' },
      { q: 'Red Crater', name: '红火山口', icon: 'pass', note: '全线最高点，红色火山口' },
      { q: 'Emerald Lakes', name: '翡翠湖', icon: 'village', note: '矿物质染成的翡翠色湖泊' },
      { q: 'Ketetahi', name: '凯特塔希', icon: 'peak', note: '穿越终点，需安排接驳', isFinish: true },
    ],
  },
  {
    id: 'larapinta-trail',
    meta: { name: '拉拉平塔步道', englishName: 'Larapinta Trail', region: '澳大利亚·北领地', country: '澳大利亚', mountainRange: '西麦克唐奈尔山脉', themes: ['红色沙漠', '山脊', '内陆荒野'], difficulty: 5, daysSuggested: 14, intro: '红色岩脊、沙漠山谷与辽阔天空，提供与绿色雨林完全不同的澳洲内陆视觉。', bestSeason: '较凉爽季节；高温期需谨慎补水', distanceNote: '文档口径：超过230km（12段）；本线取主线relation几何', souvenir: { id: 'souvenir-larapinta', name: '红土荒漠徽章', subtitle: 'Larapinta · NT', story: '红色内陆的辽阔记忆。', symbol: 'stone' } },
    bias: { lat: -23.7, lng: 133.6 },
    relationIds: [3958653, 3958654, 3958656, 3958657, 3958658, 3958659, 3959484],
    overpass: null,
    matchRe: 'Larapinta', tol: 45,
    milestones: [
      { q: 'Alice Springs Telegraph Station', name: '电报站', icon: 'start', note: '步道东端起点' },
      { q: 'Ormiston Gorge', name: '奥林斯顿峡谷', icon: 'village', note: '红色峡谷中的水潭' },
      { q: 'Mount Sonder', name: '松德山', icon: 'peak', note: '步道西端高点，日出胜地', isFinish: true },
    ],
  },
  {
    id: 'great-ocean-walk',
    meta: { name: '大洋路步道', englishName: 'Great Ocean Walk', region: '澳大利亚·维多利亚州', country: '澳大利亚', mountainRange: '大洋路海岸', themes: ['海岸悬崖', '海滩', '森林'], difficulty: 3, daysSuggested: 8, intro: '从森林过渡到海岸草地、海滩与石灰岩海蚀柱，是海岸主题的代表路线。', bestSeason: '春秋较舒适；全年留意海风与降雨', distanceNote: '文档口径：超过100km（Apollo Bay→Twelve Apostles）；本线取主线relation几何', souvenir: { id: 'souvenir-gow', name: '十二使徒徽章', subtitle: 'Great Ocean Walk', story: '南大洋边的海岸穿越。', symbol: 'compass' } },
    bias: { lat: -38.7, lng: 143.4 },
    overpass: '[out:json][timeout:120];relation["route"~"hiking|foot"]["name"~"Great Ocean Walk",i](-38.9,143.0,-38.4,143.9);out geom;',
    matchRe: 'Great Ocean Walk', tol: 35,
    milestones: [
      { q: 'Apollo Bay', name: '阿波罗湾', icon: 'start', note: '步道东端起点' },
      { q: 'Cape Otway', name: '奥特威海角', icon: 'village', note: '灯塔与海岸森林' },
      { q: 'Twelve Apostles', name: '十二使徒岩', icon: 'peak', note: '石灰岩海蚀柱，终点', isFinish: true },
    ],
  },
];

export const STD = STD_DISCLAIMER;