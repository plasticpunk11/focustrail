import type {
  FocusTag,
  JournalEntry,
  PendingMoment,
  Route,
  TripPhoto,
} from '../types/focustrail';

const IMG_RIDGE_SUNRISE = '/src/assets/images/photo_ridge_sunrise_1795263782120.jpg';
const IMG_VOLCANO_GRAVEL = '/src/assets/images/photo_volcano_gravel_1795263782445.jpg';
const IMG_GLACIER_LAKE = '/src/assets/images/photo_glacier_lake_1795263781697.jpg';
const IMG_CANYON_STREAM = '/src/assets/images/photo_canyon_stream_1795263782009.jpg';
const IMG_PILGRIM_STONE = '/src/assets/images/photo_pilgrim_stonepath_1795263781643.jpg';
const IMG_WUGONG_COVER = '/src/assets/images/route_wugongshan_1795256401142.jpg';
const IMG_ALPINE_COVER = '/src/assets/images/route_alpine_snow_1795256401267.jpg';
const IMG_VALLEY_COVER = '/src/assets/images/route_pilgrim_valley_1795256400874.jpg';
const IMG_MIST_FOREST = '/src/assets/images/splash_mist_forest_1795256401111.jpg';

interface SegmentNarrative {
  placeLabel: string;
  weatherPool: string[];
  journalTitles: string[];
  sensoryDetails: string[];
  reflectionHooks: string[];
  photoUrl: string;
  photoCaptions: string[];
}

export const ROUTE_NARRATIVES: Record<string, SegmentNarrative[]> = {
  'wugongshan-classic': [
    {
      placeLabel: '龙山村竹林石阶',
      weatherPool: ['晨雾微润', '竹影清风'],
      journalTitles: ['石阶入竹林的安静起步', '露水未干的龙山村晨径'],
      sensoryDetails: [
        '刚离开龙山村的农舍，石阶两旁全是高耸的翠竹，清晨的潮气把鞋面打得微湿，风穿过竹叶时有细碎的沙沙声。',
        '山脚的溪流在石桥下轻轻流淌，沿着苔藓石阶稳步向上爬升，视野在林隙之间一点点被打开。',
      ],
      reflectionHooks: [
        '没有急着加快脚步，而是像进入心流一样，把呼吸放慢到刚刚好的节奏。',
        '最初的半小时最适合用来稳住心神，石阶一步接一步，念头也逐渐清晰起来。',
      ],
      photoUrl: IMG_MIST_FOREST,
      photoCaptions: [
        '龙山村后竹林间的晨雾石径，林梢透出淡淡天光。',
        '刚入山时的翠绿坡道，露水还挂在路边蕨类叶尖。',
      ],
    },
    {
      placeLabel: '发云界十万亩草甸',
      weatherPool: ['山脊薄雾', '草甸晴风'],
      journalTitles: ['风吹过发云界的绿色波浪', '踏上高山草甸主脊线'],
      sensoryDetails: [
        '走出林线那一刻风突然变大，发云界连绵起伏的草坡在眼前铺开，山脊上的木桩路标一直延伸到远方的云雾里。',
        '云层在脚下的山谷间缓慢翻涌，偶尔被风撕开一道口子，露出底下深绿色的褶皱与远方模糊的山影。',
      ],
      reflectionHooks: [
        '置身这样开阔的脊线之上，手头正在推进的事务仿佛也有了更从容的尺度。',
        '在无遮蔽的高山风口里保持稳定前行，原来长久的定力本身就是一种风景。',
      ],
      photoUrl: IMG_RIDGE_SUNRISE,
      photoCaptions: [
        '发云界主脊木桩步道与翻涌云海，阳光斜斜铺在草坡上。',
        '站在草甸风口回头望，来时的山脊已经被薄雾轻轻盖住。',
      ],
    },
    {
      placeLabel: '绝望坡与好汉坡脊线',
      weatherPool: ['云海翻涌', '高坡劲风'],
      journalTitles: ['在起伏脊线上与耐力同行', '翻过长坡后的松弛时刻'],
      sensoryDetails: [
        '眼前是接连不断向上扬起的草甸长坡，风吹得衣领猎猎作响，每翻过一个小山包就能看见更远的群峰露出一角。',
        '下午的阳光把草叶晒出淡淡的青草暖香，山脊线像一条柔软的丝带把几座山峰连在一起。',
      ],
      reflectionHooks: [
        '看似漫长的爬升其实只要拆成眼前这几十米，专注把当下这一段走稳就够了。',
        '累的时候站定喘一口气，远方的云海刚好飘过山鞍，一切又重新轻盈起来。',
      ],
      photoUrl: IMG_WUGONG_COVER,
      photoCaptions: [
        '绝望坡上回头拍下的连绵山脊与草甸，云层在山谷间流动。',
        '长坡中段的背光轮廓，风把山坡上的草浪吹向同一侧。',
      ],
    },
    {
      placeLabel: '白鹤峰金顶云海',
      weatherPool: ['天高云淡', '金顶暮光'],
      journalTitles: ['白鹤峰顶的万亩云澜', '抵达金顶时的微风与余晖'],
      sensoryDetails: [
        '站上 1918 米的白鹤峰顶，四周山谷已被厚实的云海填平，只有几座远山尖顶像安静的孤岛浮在光晕里。',
        '金顶的石碑旁空气格外清冽，夕阳把云层边缘染成浅浅的蜜糖色，风声反而显得比山下更柔和。',
      ],
      reflectionHooks: [
        '一段看似遥远的路程，在一次次不起眼的专注累积里就这样走到了山巅。',
        '停下脚步把这段风景收进相册，心里那块悬着的事情也跟着落了地。',
      ],
      photoUrl: IMG_RIDGE_SUNRISE,
      photoCaptions: [
        '白鹤峰金顶前最后一段脊线，万亩云海正铺满天际。',
        '站在 1918 米山巅按下的快门，远峰像岛屿浮在云层之上。',
      ],
    },
  ],

  'xiangshan-loop': [
    {
      placeLabel: '香山邮局北线石阶',
      weatherPool: ['晴朗微风', '晨光树影'],
      journalTitles: ['都市边缘的一段安静出走', '松针气息里的清晨起步'],
      sensoryDetails: [
        '从香山邮局旁的石阶转入北线小路，市井车声很快被油松与黄栌遮挡在身后，只剩鞋底踩在碎石上的清脆声。',
        '几只灰喜鹊在侧柏枝间跳过，阳光穿过稀疏树冠在石阶上晃出细碎光斑。',
      ],
      reflectionHooks: [
        '不必远行千里，只需要半小时不被打扰的专注，就能替日常开辟出一块山野自留地。',
        '在近郊的林间小径上，思绪比在写字台前松弛得多，也更容易聚焦。',
      ],
      photoUrl: IMG_VALLEY_COVER,
      photoCaptions: [
        '香山北线松林石阶，树影在清晨坡道上拉得很长。',
        '转过第一个弯道后的林间微光，空气里有淡淡松脂味。',
      ],
    },
    {
      placeLabel: '好汉坡碎石爬升段',
      weatherPool: ['林间清风', '朗晴微暖'],
      journalTitles: ['碎石陡坡上的匀速呼吸', '树梢露出的半城轮廓'],
      sensoryDetails: [
        '好汉坡的碎石路面坡度陡了不少，额头渗出细汗时刚好有一阵西北风从山凹吹来，带着干爽的秋叶气味。',
        '半山腰的空隙处可以远远望见城市轮廓安静地铺在雾霭边缘，和山上的松涛隔着两个世界。',
      ],
      reflectionHooks: [
        '爬升最集中的路段反而最让人心无旁骛，所有注意力都收回到了自己的脚步里。',
        '维持稳定的配速，其实和解决一个复杂问题一样，急不得也停不得。',
      ],
      photoUrl: IMG_PILGRIM_STONE,
      photoCaptions: [
        '穿过林荫坡道时回头拍下的石径光影，叶色渐次染暖。',
        '好汉坡中途歇脚处，阳光正穿过老树的枝桠。',
      ],
    },
    {
      placeLabel: '打鹰洼西山脊线',
      weatherPool: ['脊线朗风', '秋高气爽'],
      journalTitles: ['打鹰洼脊线上的开阔视野', '太行余脉的秋色画卷'],
      sensoryDetails: [
        '站上打鹰洼的开阔平台，整条西山脊线向南北两侧延伸出去，风声里夹着山雀清脆的短鸣。',
        '山坡上的黄栌和橡树交织出深浅不一的暖褐与翠绿，阳光毫无遮拦地洒满整条防火道。',
      ],
      reflectionHooks: [
        '视野一下子打开之后，刚才纠结的细枝末节忽然变得很好拆解。',
        '把这一段沉静的脊线风声留作今天专注的注脚，心里格外踏实。',
      ],
      photoUrl: IMG_VALLEY_COVER,
      photoCaptions: [
        '打鹰洼高处俯瞰的西山连绵山谷，暖色秋林铺满坡面。',
        '西山脊线开阔步道，远方层峦在晴空下层次分明。',
      ],
    },
    {
      placeLabel: '八大处古刹山门',
      weatherPool: ['斜阳暖金', '暮色轻风'],
      journalTitles: ['古刹檐下的安静终点', '带着松果气息回到日常'],
      sensoryDetails: [
        '沿着石阶一路向下穿过八大处的古柏群，暮色把红墙灰瓦染得温柔，远处隐约传来几声晚钟。',
        '走出山门时天色刚好转暖，鞋底还沾着西山的细土，完成了一次轻盈却扎实的出走。',
      ],
      reflectionHooks: [
        '短途旅程的好处在于每天都能走完、每天都能带回一点可见的推进。',
        '收拾好呼吸，带着这份清朗回到手边的事情里。',
      ],
      photoUrl: IMG_PILGRIM_STONE,
      photoCaptions: [
        '八大处下行林道，暮光照在石墙与古树枝干上。',
        '终点山谷前的静谧石径，结束一日轻徒步的最后一程。',
      ],
    },
  ],

  'fuji-yoshida': [
    {
      placeLabel: '五合目林线边缘',
      weatherPool: ['高山清寒', '薄云掠坡'],
      journalTitles: ['火山砾石路的第一道脚印', '告别五合目针叶林带'],
      sensoryDetails: [
        '从 2305 米的五合目出发，脚下的落叶松很快稀疏下来，取而代之的是黑褐色的火山浮石与苍凉的山坡。',
        '云层在身侧几百米处缓缓流动，凉风里带着高山特有的干净质感。',
      ],
      reflectionHooks: [
        '离开熟悉的植被带进入开阔岩坡，就像进入一段纯粹的深度学习时间，周围一切都安静下来。',
        '踩在疏松的砾石上需要比平时更稳的重心，不急不躁才能走得远。',
      ],
      photoUrl: IMG_VOLCANO_GRAVEL,
      photoCaptions: [
        '五合目之上渐开的火山碎石坡，云海已沉在脚下谷地。',
        '林线之上回望山麓，远处湖盆在薄云里若隐若现。',
      ],
    },
    {
      placeLabel: '七合目花小屋岩坡',
      weatherPool: ['暮色微凉', '岩壁晴空'],
      journalTitles: ['赤色玄武岩上的之字形攀登', '山小屋门前的一盏微光'],
      sensoryDetails: [
        '来到海拔两千七百米的七合目，赤褐色玄武岩陡坡像阶梯一样横在面前，风吹过岩缝发出低沉的呼啸。',
        '花小屋的木窗透出暖黄灯光，空气已经明显清冽，呼出的气息化成一团极浅的白雾。',
      ],
      reflectionHooks: [
        '山小屋就像专注里程上的一个小锚点，知道前方有光，心就不会轻易浮躁。',
        '手脚并用地攀过一段岩坡后，整个人反而变得沉着专注起来。',
      ],
      photoUrl: IMG_VOLCANO_GRAVEL,
      photoCaptions: [
        '七合目火山岩之字形路径，曙光把远山雪冠染成浅粉。',
        '玄武岩陡坡旁的小径，云海正在两千多米处铺平。',
      ],
    },
    {
      placeLabel: '本八合目高寒星夜',
      weatherPool: ['星夜清寒', '稀薄晴风'],
      journalTitles: ['三千四百米之上的低垂星辰', '砾石坡上的静默节奏'],
      sensoryDetails: [
        '海拔越过三千四百米，头顶的天色纯净得近乎深靛蓝，山风虽然清寒，却把一切多余的杂音吹得干干净净。',
        '回头望去，山腰上串珠般的微光沿着之字形山路蜿蜒向下，安静而有秩序。',
      ],
      reflectionHooks: [
        '高度越高，每一步的频率反而越要慢下来；专注也是如此，匀速才能保持长久。',
        '在这样接近星空的地方推进一步任务，有一种脱离琐碎的静谧仪式感。',
      ],
      photoUrl: IMG_ALPINE_COVER,
      photoCaptions: [
        '高海拔雪线砾石坡与远方亮起微光的山脊轮廓。',
        '三千四百米以上的高寒斜坡，山风里透出破晓前的凉意。',
      ],
    },
    {
      placeLabel: '剑峰火山口与御来光',
      weatherPool: ['破晓金辉', '山巅澄澈'],
      journalTitles: ['剑峰之上的第一道破晓金光', '3776 米火山口边缘的静默'],
      sensoryDetails: [
        '终于站上 3776 米的剑峰边缘，太平洋方向的天际由墨蓝缓缓转为绯红，第一道日光跃出云海时整座火山口都被点燃。',
        '火山灰与残雪在朝阳下呈现出温柔的玫瑰金，刚才一路的清寒在这一刻全部消散。',
      ],
      reflectionHooks: [
        '最值得期待的风景永远留给稳住节奏走到最后的人。',
        '把这道御来光记进日记本里，下次开启长途专注时也能想起这份明亮。',
      ],
      photoUrl: IMG_VOLCANO_GRAVEL,
      photoCaptions: [
        '剑峰破晓前的火山口脊线，朝阳即将跃出云海天际。',
        '海拔 3776 米高处的晨光，黑褐色火山岩被镀上一层暖金。',
      ],
    },
  ],

  'camino-sarria': [
    {
      placeLabel: '萨里亚橡树林荫道',
      weatherPool: ['田园晨雾', '柔风微暖'],
      journalTitles: ['加利西亚橡树荫下的第一步', '石墙边的黄色箭头路标'],
      sensoryDetails: [
        '离开萨里亚小镇不久，道路便钻进幽深的欧洲橡树林，湿润的泥土混合着青苔和牧草的清香扑面而来。',
        '苔藓覆盖的矮石墙沿着小径蜿蜒，墙角石碑上的扇贝符号在清晨柔光里安静指路。',
      ],
      reflectionHooks: [
        '百公里的朝圣之路从不急着赶路，只需要看着脚下这一段石径稳稳走下去。',
        '像老式旅人那样保持恒定的步频，手上的任务也在不知不觉间推进了一截。',
      ],
      photoUrl: IMG_PILGRIM_STONE,
      photoCaptions: [
        '萨里亚郊外长满青苔的古老石径，晨雾在橡树林间缓缓散开。',
        '石砌矮墙伴随的乡间林道，阳光正从树梢洒下来。',
      ],
    },
    {
      placeLabel: '波尔托马林古石桥',
      weatherPool: ['河谷晴朗', '微风和煦'],
      journalTitles: ['跨过米尼奥河上的拱形石桥', '白墙钟楼传来的清晨钟声'],
      sensoryDetails: [
        '米尼奥河面平缓得像一块绿镜子，古石桥拱门把河谷的晨雾剪成温柔的弧线。',
        '村口石头教堂钟楼顶上的白鹳巢在阳光下格外清晰，偶尔有微风吹过桥畔的水草。',
      ],
      reflectionHooks: [
        '走过一座桥就像完成一个工作阶段，站在桥心回头看，来路已经拉出了清晰的距离。',
        '心绪像眼前的河水一样平静流动，没有焦虑，只有向前的秩序感。',
      ],
      photoUrl: IMG_PILGRIM_STONE,
      photoCaptions: [
        '跨越米尼奥河的古旧花岗岩拱桥，晨光中水面泛着微雾。',
        '河畔树影与石阶小路，清晨几乎听不到一丝喧嚣。',
      ],
    },
    {
      placeLabel: '梅利德乡间砾石路',
      weatherPool: ['田园午后', '林荫疏风'],
      journalTitles: ['百公里中点的松弛午后', '穿过加利西亚的石头村落'],
      sensoryDetails: [
        '午后的梅利德小镇格外宁静，穿过散落着石屋与粮仓的小村落，砾石路在桉树与橡树交替的树荫里向西延伸。',
        '草地上卧着几头悠闲的棕牛，远方的低矮丘陵起伏成柔和的波浪线。',
      ],
      reflectionHooks: [
        '漫长旅途走到中段，最需要的不是爆发力，而是像今天这样平稳持久的日常心流。',
        '慢下来走一百公里，反而比急着抵达更懂得欣赏沿途微小的变化。',
      ],
      photoUrl: IMG_VALLEY_COVER,
      photoCaptions: [
        '加利西亚丘陵间的乡村小径，柔和阳光铺满起伏山谷。',
        '梅利德附近的橡树林道，落叶把乡间土路垫得很软。',
      ],
    },
    {
      placeLabel: '圣地亚哥大教堂广场',
      weatherPool: ['暖阳蜂蜜色', '广场微风'],
      journalTitles: ['奥布拉多伊罗广场的百公里汇聚', '花岗岩尖塔下的安宁时刻'],
      sensoryDetails: [
        '穿过老城狭窄的石板巷弄，圣地亚哥大教堂高耸的花岗岩尖塔忽然出现在眼前，在阳光下泛着温暖的蜂蜜色光泽。',
        '广场上十分开阔，百公里的风尘在这一方安静的石砖地面前化作满心平静的回响。',
      ],
      reflectionHooks: [
        '所有看似漫长的工作与积累，最终都会汇入这样安静而笃定的完成时刻。',
        '合上这一程的记录，替这段持续数百分钟的沉静专注留一枚印记。',
      ],
      photoUrl: IMG_PILGRIM_STONE,
      photoCaptions: [
        '通往圣地亚哥老城的最后一段石径，夕照把古石染成暖金。',
        '穿越森林与河谷后的开阔归途，圆满结束百公里朝圣。',
      ],
    },
  ],

  'gedisi-canyon': [
    {
      placeLabel: '谷口冷杉木桥',
      weatherPool: ['峡谷清凉', '林间细雾'],
      journalTitles: ['踏过冰川融水之上的木桥', '冷杉林入口的清冽水声'],
      sensoryDetails: [
        '木桥底下是折多山融雪汇成的碧蓝溪流，水流撞在圆润灰岩上溅起细碎白沫，把林子里的暑气一扫而空。',
        '高大的冷杉枝干上垂挂着浅绿松萝，踩在厚厚的松针和青苔上几乎没有脚步声。',
      ],
      reflectionHooks: [
        '溪流声是最好的自然白噪音，让人一瞬间就沉进手头的事情里。',
        '短途而纯净的峡谷徒步，很适合用来开启一段零压力的深度思考。',
      ],
      photoUrl: IMG_CANYON_STREAM,
      photoCaptions: [
        '格底斯谷口的冰川融水溪流与苔藓小径，阳光斜穿过冷杉梢头。',
        '挂满松萝的原始森林步道，水声一直陪伴在侧。',
      ],
    },
    {
      placeLabel: '松萝营地苔藓石滩',
      weatherPool: ['雾散微光', '静谧溪风'],
      journalTitles: ['苔藓石滩旁的片刻停顿', '挂满松萝的幽静林谷'],
      sensoryDetails: [
        '来到三千三百米的松萝营地，溪面稍微拓宽，几块覆满厚苔的大石头静静卧在水流中央。',
        '几缕下午的日光恰好穿透湿润薄雾落在水面上，整座山谷安静得能听见针叶落地的声音。',
      ],
      reflectionHooks: [
        '像溪水打磨石块一样，连续几十分钟的专注也在悄悄打磨出内心的秩序感。',
        '在这里不需要刻意赶路，顺着峡谷的节奏慢慢向前推进就很好。',
      ],
      photoUrl: IMG_MIST_FOREST,
      photoCaptions: [
        '松萝营地附近的迷雾森林，光线在冷杉枝叶间形成柔和光柱。',
        '幽静的苔藓林下小道，溪雾让整片森林像水墨画一样安静。',
      ],
    },
    {
      placeLabel: '峡谷中段急流叠瀑',
      weatherPool: ['晴爽高寒', '水雾轻扬'],
      journalTitles: ['沿着水声往海拔更高处去', '白沫飞溅的灰岩峡谷'],
      sensoryDetails: [
        '峡谷逐渐收窄，溪流落差变大，碧绿的水流穿过乱石堆形成一连串小叠瀑，凉爽的水气扑面而来。',
        '林间的风越来越清冽，前方岩壁的缝隙里已经能隐约看见雪峰的白色一角。',
      ],
      reflectionHooks: [
        '越靠近峡谷深处，心越容易沉下来，杂念仿佛都被水声过滤掉了。',
        '再坚持十几分钟，就能穿过这片高密度的森林走出观景崖台。',
      ],
      photoUrl: IMG_CANYON_STREAM,
      photoCaptions: [
        '格底斯峡谷深处的急流与苔藓巨石，碧水绕过古老树根。',
        '沿溪向上行进的窄径，林间光线透出干净的蓝绿色调。',
      ],
    },
    {
      placeLabel: '折多雪峰观景崖台',
      weatherPool: ['云开雪霁', '崖风清朗'],
      journalTitles: ['走出峡谷的豁然开朗', '远望折多雪峰的静默崖台'],
      sensoryDetails: [
        '走出最后一片冷杉林，视野在 3540 米的观景崖台骤然敞开，远方折多雪峰群在薄云间亮出凛冽的白线。',
        '回望来时的深谷，碧蓝溪流细得像一条线，刚才那段沉浸的时光一下子有了具体的长度。',
      ],
      reflectionHooks: [
        '每一段看似平淡的专注，走到尽头往往都会迎来这样开阔的一瞬。',
        '带着雪谷的清亮气息收工，今天这一程十分圆满。',
      ],
      photoUrl: IMG_GLACIER_LAKE,
      photoCaptions: [
        '峡谷尽头豁然开朗的高山雪峰远景，空气澄澈透明。',
        '海拔 3540 米处回望雪峰倒影，完成这趟川西轻徒步。',
      ],
    },
  ],

  'yubeng-trek': [
    {
      placeLabel: '西当骡马土道',
      weatherPool: ['山岚微润', '林间早风'],
      journalTitles: ['梅里山脚下的稳定爬升', '穿过松针铺地的骡马古道'],
      sensoryDetails: [
        '从西当温泉踏上宽阔的骡马土道，四周全是参天云南松与杜鹃灌木，偶尔传来的清脆铃声在山谷里荡开。',
        '每转过一个之字弯，海拔都在悄然抬升，远方的澜沧江河谷已经沉到视野最底端。',
      ],
      reflectionHooks: [
        '一开始就选定自己的步频，不和别人比快慢，这是长途爬升和深度专注共同的秘诀。',
        '脚下的松针软而厚实，心也跟着一步步稳了下来。',
      ],
      photoUrl: IMG_MIST_FOREST,
      photoCaptions: [
        '西当上山道上的晨雾松林，阳光正试图穿透山岚。',
        '梅里东坡原始林带，挂满松萝的古树安静守在路旁。',
      ],
    },
    {
      placeLabel: '南争垭口经幡风口',
      weatherPool: ['风动经幡', '雪峰晴空'],
      journalTitles: ['翻过 3720 米南争垭口的那一刻', '卡瓦格博雪峰群首次亮相'],
      sensoryDetails: [
        '翻上 3720 米的南争垭口，五彩经幡在山风里猎猎翻飞，遮挡了整整一上午的梅里雪山群峰毫无保留地立在眼前。',
        '冷风穿过衣袖，但望着洁白陡峭的雪峰刃脊，整个人反倒觉得神清气爽。',
      ],
      reflectionHooks: [
        '所有爬升中的枯燥与喘息，都在跨过垭口看见雪峰的那一秒得到了加倍补偿。',
        '站在风口调整呼吸，准备好往下雨崩的木屋谷地滑行。',
      ],
      photoUrl: IMG_ALPINE_COVER,
      photoCaptions: [
        '南争垭口远眺梅里雪峰群，白雪刃脊直插高空蓝天。',
        '风吹经幡的垭口高台，谷底就是隐世的雨崩村落。',
      ],
    },
    {
      placeLabel: '下雨崩藏式木屋谷地',
      weatherPool: ['炊烟晴暖', '雪谷清风'],
      journalTitles: ['藏在雪山怀抱里的木屋炊烟', '穿过杜鹃林与青苔牧场'],
      sensoryDetails: [
        '走入下雨崩村，几座藏式原木屋安静错落在雪峰脚下的平坦草坡上，屋顶升起几缕极淡的松枝炊烟。',
        '村后杜鹃林下铺满柔软青苔，融雪化成的清泉沿着木槽哗哗流过。',
      ],
      reflectionHooks: [
        '在这样一个没有车马喧嚣的山村谷地里推进手头的思考，效率与安宁竟然可以同时发生。',
        '把繁杂的任务放在一旁，像村里的节奏一样只专心做好眼前这一件。',
      ],
      photoUrl: IMG_CANYON_STREAM,
      photoCaptions: [
        '下雨崩通往神瀑的杜鹃与冷杉溪谷，清泉贴着苔藓石径奔流。',
        '村落边缘的原始林带，抬头就能看见高耸雪峰。',
      ],
    },
    {
      placeLabel: '卡瓦格博神瀑崖下',
      weatherPool: ['水雾彩虹', '圣峰晴日'],
      journalTitles: ['雪崖倾泻而下的圣水微虹', '神瀑之下的虔诚句点'],
      sensoryDetails: [
        '贴近神瀑悬崖，雪峰融水从百米高崖凌空垂落，化作漫天细密凉爽的水雾扑打在脸颊上。',
        '午后的一缕斜阳恰好穿过谷口，在水帘前折出一道若隐若现的小彩虹，周围只剩瀑布的低鸣。',
      ],
      reflectionHooks: [
        '走完这二十六公里山路，心里忽然多了一种“再难的事情只要一直走就能抵达”的笃定。',
        '带着神瀑水雾的清凉收束今天的专注，替这段雪山旅程画上完美句号。',
      ],
      photoUrl: IMG_GLACIER_LAKE,
      photoCaptions: [
        '雨崩神瀑前的雪峰冰川近景，清冽阳光照亮峭壁融水。',
        '海拔三千六百米处的雪山圣境，风与水声织成安静的仪式感。',
      ],
    },
  ],

  'kailash-kora': [
    {
      placeLabel: '塔尔钦经幡原野',
      weatherPool: ['高原晴空', '高寒轻风'],
      journalTitles: ['神山南壁下的起行时刻', '4675 米稀薄空气里的慢步调'],
      sensoryDetails: [
        '清晨的塔尔钦旷野风很大，远方冈仁波齐南壁像一座被冰雪雕刻的金字塔静静耸立在日光里。',
        '踏过拉曲河谷边缘的高原草甸，五千米级的高原让人不自觉放慢每一步，连呼吸都变得格外清晰。',
      ],
      reflectionHooks: [
        '高海拔转山教给人的第一课就是“慢即是快”，这和戒掉浮躁进入深度专注完全相通。',
        '把呼吸调匀，稳住节奏，剩下的里程交给时间。',
      ],
      photoUrl: IMG_ALPINE_COVER,
      photoCaptions: [
        '塔尔钦原野仰望冈底斯雪峰，高原蓝天透亮得几乎没有杂质。',
        '外圈起行处的碎石河谷，经幡在清晨罡风里轻轻响动。',
      ],
    },
    {
      placeLabel: '止热寺北壁营地',
      weatherPool: ['极净蓝天', '雪壁冷风'],
      journalTitles: ['直面冈仁波齐北壁的震撼', '拉曲河谷的金色暮光'],
      sensoryDetails: [
        '沿着拉曲河谷转过山弯，冈仁波齐陡峭威严的黑色北壁骤然近在咫尺，岩石纹理上覆着一层薄雪。',
        '止热寺的石墙安静依偎在河谷山坡上，几只藏原羚在金色夕阳里停驻在远方草甸边缘。',
      ],
      reflectionHooks: [
        '在这样巨大的自然尺度面前，日常的许多焦虑一下子缩小到了可以忽略的程度。',
        '专注的本质或许就是学会在喧闹世界里，为自己留出一座像止热寺这样沉静的山坡。',
      ],
      photoUrl: IMG_GLACIER_LAKE,
      photoCaptions: [
        '止热寺附近的高原冰川融水与雪山倒影，海拔已过五千米。',
        '拉曲河谷旁的石堆玛尼墙，每一块石头都记录着行者的耐心。',
      ],
    },
    {
      placeLabel: '卓玛拉 5630m 垭口',
      weatherPool: ['稀薄罡风', '风雪微晴'],
      journalTitles: ['跨过 5630 米最高垭口', '风雪与万千经幡的最高点'],
      sensoryDetails: [
        '一步步攀上海拔 5630 米的卓玛拉山口，稀薄的空气让每次呼气都带着白雾，风把玛尼堆上的经幡吹成一片彩浪。',
        '脚下冰冻的碧绿托吉措像一块镶嵌在碎石坡中的翡翠，阳光穿过云隙冷冽而明亮。',
      ],
      reflectionHooks: [
        '跨过整趟旅程海拔最高、呼吸最吃力的一段，后面便全是向下的豁然之路。',
        '遇到最难啃的难题时，只要像过卓玛拉垭口那样不回头地再多坚持十分钟，坎就过去了。',
      ],
      photoUrl: IMG_ALPINE_COVER,
      photoCaptions: [
        '卓玛拉垭口 5630 米处的碎石雪檐与远方群峰。',
        '风口上层层叠叠的玛尼石堆，在强日光下显得静默而庄严。',
      ],
    },
    {
      placeLabel: '塔尔钦圆满归途',
      weatherPool: ['玫瑰金夕照', '原野暮静'],
      journalTitles: ['冈底斯夕照里的闭环归途', '回到出发的原野与平静'],
      sensoryDetails: [
        '夕阳把冈仁波齐的四棱岩壁染成温柔的玫瑰金与琥珀色，沿着东侧开阔谷地缓缓走回塔尔钦原野。',
        '52 公里的外圈转山终于在此画成一个完整的圆，风声在暮色里渐渐平息下来。',
      ],
      reflectionHooks: [
        '从起点走回起点，外面的风景还是那座神山，但走完这一圈的自己已经更加沉着。',
        '把这段静水流深的定力带回生活里，下一次专注依然可以走得这么稳。',
      ],
      photoUrl: IMG_RIDGE_SUNRISE,
      photoCaptions: [
        '黄昏光线里的冈底斯山脉余晖，外圈闭环归途安静而开阔。',
        '回到原野边缘时留下的最后一张高原落日。',
      ],
    },
  ],

  'everest-ebc': [
    {
      placeLabel: '南池巴扎夏尔巴山镇',
      weatherPool: ['山谷晴朗', '高寒轻风'],
      journalTitles: ['马蹄形山镇里的第一步', '跨越吊桥进入昆布河谷'],
      sensoryDetails: [
        '离开热闹的南池巴扎，沿着都得科西河谷高悬的铁索吊桥稳步前行，谷底雪水轰鸣着奔向远方。',
        '冷杉与高山杜鹃把山坡点缀得苍翠厚重，偶尔抬头就能在云雾缺口处窥见六七千米的白色峰尖。',
      ],
      reflectionHooks: [
        '通往世界最高峰大本营的路也是从这样普通的一段步梯开始的。',
        '在心流里不急不躁地积累海拔，每多专注一分钟都是向雪线更近一米。',
      ],
      photoUrl: IMG_CANYON_STREAM,
      photoCaptions: [
        '昆布河谷初段的冷杉峡谷小径，碧蓝融雪溪水在脚下奔流。',
        '南池巴扎以北的山腰林道，远方的喜马拉雅雪峰初露真容。',
      ],
    },
    {
      placeLabel: '腾波切寺山脊古寺',
      weatherPool: ['云线晴风', '日光澄澈'],
      journalTitles: ['阿玛达布朗峰守望的古寺山脊', '3860 米处的钟声与茶香'],
      sensoryDetails: [
        '穿过一段陡峭林坡登上腾波切寺所在的开阔山脊，金字塔般的阿玛达布朗峰正以极其完美的比例矗立在正前方。',
        '寺前空地上飘着淡雅的柏枝香烟，几只高山乌鸦在经幡柱间优雅滑翔。',
      ],
      reflectionHooks: [
        '站在腾波切的山脊平台上喘一口气，像极了阶段性复盘时刻：看见自己已经爬了多高，也看清接下来的峰顶在哪里。',
        '保持内心的整洁与秩序，接下来的高海拔路段才会更加顺畅。',
      ],
      photoUrl: IMG_ALPINE_COVER,
      photoCaptions: [
        '腾波切寺山脊平台遥望阿玛达布朗峰，雪峰在蓝天下锐利如刃。',
        '3860 米林线之上的云层与雪山，日光格外通透。',
      ],
    },
    {
      placeLabel: '罗布切冰碛荒原',
      weatherPool: ['冰碛清寒', '极夜繁星'],
      journalTitles: ['接近五千米的冰碛石荒原', '昆布冰川边缘的寂静之夜'],
      sensoryDetails: [
        '越过森林线进入罗布切，周围已全是灰色碎石与千年冰碛垄，植被退成稀疏的耐寒地衣。',
        '傍晚的雪山余晖退去后，空气冻得清脆，银河悄无声息地悬在努子峰黑漆漆的山脊上方。',
      ],
      reflectionHooks: [
        '四千九百米的荒原几乎没有多余的色彩，这种极简感反而最能护住一颗专注的心。',
        '越接近目标最后一段，越需要守住最朴素、最稳健的动作节奏。',
      ],
      photoUrl: IMG_GLACIER_LAKE,
      photoCaptions: [
        '罗布切冰碛垄旁的冰川融湖，冷冽湖水映出周围陡峭雪峰。',
        '接近五千米处的碎石与残雪交界，世界安静得只剩风声。',
      ],
    },
    {
      placeLabel: '珠峰南坡大本营 EBC',
      weatherPool: ['冰瀑晴冷', '雪域罡风'],
      journalTitles: ['站在昆布冰瀑千仞冰塔之前', '5364 米的沉静抵达'],
      sensoryDetails: [
        '踏过最后一段起伏的冰碛乱石坡，海拔 5364 米的珠峰大本营终于展开在蓝白色的昆布冰瀑之前。',
        '千仞冰塔在强劲的山风里静默矗立，远方努子峰与珠峰肩脊接连着苍茫天际。',
      ],
      reflectionHooks: [
        '六十五公里的漫长跋涉，是用一次又一次看似微不足道的专注时刻堆叠起来的。',
        '原来只要保持步频，世界屋脊脚下也能被稳稳走到。',
      ],
      photoUrl: IMG_ALPINE_COVER,
      photoCaptions: [
        '珠峰大本营前高耸林立的昆布冰瀑与雪峰群。',
        '5364 米大本营经幡石堆，见证六十五公里稳步累积的终点。',
      ],
    },
  ],

  'tour-du-mont-blanc': [
    {
      placeLabel: '霞慕尼冰川山谷',
      weatherPool: ['阿尔卑斯晴风', '谷地微凉'],
      journalTitles: ['从勃朗峰脚下的登山之都启程', '仰望冰川悬崖的第一段山路'],
      sensoryDetails: [
        '告别霞慕尼小镇木屋区，沿冰川谷地边缘的松林步道一路爬升，抬头就是垂悬在花岗岩峭壁上的波松冰川。',
        '溪流带着冰川特有的乳蓝色穿过木桥，清晨的欧洲落叶松林显得清爽又明媚。',
      ],
      reflectionHooks: [
        '170 公里的跨国大环线并不需要一口气跑完，今天只需要专心走好眼前的这几公里。',
        '清新的山谷空气让思路也跟着通透起来，很适合开启深度工作。',
      ],
      photoUrl: IMG_CANYON_STREAM,
      photoCaptions: [
        '霞慕尼谷地边缘的松林与冰川融水溪流，上午光线十分通透。',
        '初入阿尔卑斯林道，远处雪峰尖顶在林梢隐约可见。',
      ],
    },
    {
      placeLabel: '法意边境塞涅山口',
      weatherPool: ['山口劲风', '高山草甸晴'],
      journalTitles: ['跨过法意边境的塞涅风口', '冰川与翠绿牧场同框的脊线'],
      sensoryDetails: [
        '爬上海拔 2516 米的塞涅山口，法国一侧的云雾被山脊挡住，意大利一侧阳光灿烂的冰川谷地瞬间在脚下铺开。',
        '陡峭岩架上几只阿尔卑斯羱羊正安静俯瞰山谷，风吹过草甸发出整齐的沙沙声。',
      ],
      reflectionHooks: [
        '翻越边界山口的成就感，就像终于解开一个卡了很久的难题，眼前的地图瞬间宽阔。',
        '在两千五百米的高处稍作记录，然后继续顺着南坡向前。',
      ],
      photoUrl: IMG_RIDGE_SUNRISE,
      photoCaptions: [
        '塞涅山口脊线步道与脚下翻涌云海，跨入意大利山谷视野。',
        '法意边境高山草甸脊线，远方冰川峰群清晰锐利。',
      ],
    },
    {
      placeLabel: '库马耶南坡阳光牧场',
      weatherPool: ['南坡暖阳', '牧场微风'],
      journalTitles: ['南坡阳光牧场里的轻快穿行', '意式木屋与牛铃轻响'],
      sensoryDetails: [
        '来到勃朗峰南坡的库马耶河谷，气温明显温暖起来，绿油油的高山牧场间点缀着野花与石头木屋。',
        '远处传来零星牛铃的叮当声，花岗岩大块上晒着太阳的旱獭一晃眼便钻回了草丛。',
      ],
      reflectionHooks: [
        '长距离徒步里最迷人的从来不是咬牙苦撑，而是像这样松弛却坚定的中段节奏。',
        '心情明朗时，专注反而成了一种享受而非消耗。',
      ],
      photoUrl: IMG_VALLEY_COVER,
      photoCaptions: [
        '勃朗峰南坡阳光山谷，翠绿草坡与木屋在午后光线里舒展。',
        '意式山居边缘的林荫小径，远方大乔拉斯峰岩壁高耸。',
      ],
    },
    {
      placeLabel: '白湖 Lac Blanc 倒影',
      weatherPool: ['冰湖澄澈', '雪峰暮光'],
      journalTitles: ['白湖水面映出的完整勃朗峰', '三国大环线的静谧终点'],
      sensoryDetails: [
        '登上勃朗湖畔的冰蚀岩台，没有一丝风的湖面像一面透明镜子，将整个勃朗峰雪脊完整映在水里。',
        '绕行三国山脉一百七十公里后重望这座山巅，霞慕尼谷地的灯光正在下方山坳逐一亮起。',
      ],
      reflectionHooks: [
        '再宏大的环线，也是由一个个普通夜晚点亮屏幕后的静水流深攒出来的。',
        '把这面湖水的清澈倒影收进照片墙，完成这场跨越法意瑞的专注旅程。',
      ],
      photoUrl: IMG_GLACIER_LAKE,
      photoCaptions: [
        '白湖 Lac Blanc 清澈的冰蚀湖面，完整倒映阿尔卑斯雪脊。',
        '三国环线终点岩台拍下的冰湖与石堆路标。',
      ],
    },
  ],

  'kula-kangri': [
    {
      placeLabel: '措玉村藏南晨霜路',
      weatherPool: ['藏南微霜', '极静晨曦'],
      journalTitles: ['藏南边界村落的微霜起行', '在极静清晨走入山南秘境'],
      sensoryDetails: [
        '从 3980 米的措玉村起身时草坡上还挂着一层薄霜，晨曦一点点把远方的雪峰顶染成浅金色。',
        '山谷里几乎见不到别的行人，只听见自己踩在碎石和干草上的平稳声响。',
      ],
      reflectionHooks: [
        '越是人迹罕至的高海拔秘境，越能让人听见自己内心真实的思考节奏。',
        '今天不求赶路，只要保持清醒而温柔的专注就够了。',
      ],
      photoUrl: IMG_MIST_FOREST,
      photoCaptions: [
        '措玉村山谷清晨未散的薄雾，远方藏南群峰刚刚苏醒。',
        '四千米边缘的林线小径，清晨空气冷冽而清新。',
      ],
    },
    {
      placeLabel: '白玛林措蓝绿圣湖',
      weatherPool: ['圣湖晴朗', '雪谷清风'],
      journalTitles: ['白玛林措蓝绿浅滩边的起舞鹤影', '雪山怀抱里的冰川魂湖'],
      sensoryDetails: [
        '转过冰碛坡顶，蓝绿得近乎不真实的白玛林措骤然铺满整个山坳，水面倒映着七千五百米雪峰的冷峻轮廓。',
        '浅滩边一对黑颈鹤正低头涉水，水面荡开几圈细微的涟漪，把群山的倒影轻轻揉碎。',
      ],
      reflectionHooks: [
        '在这样剔透的湖边工作或阅读，连心境都会跟着变得透明起来。',
        '留一张照片记下这一刻的湖色，继续向更高的垭口进发。',
      ],
      photoUrl: IMG_GLACIER_LAKE,
      photoCaptions: [
        '白玛林措冰川湖的蓝绿水色与雪峰倒影，岸边立着一小座玛尼石堆。',
        '四千四百米圣湖畔的午后光线，湖水清透得像一块翡翠。',
      ],
    },
    {
      placeLabel: '过拉卡日 5060m 垭口',
      weatherPool: ['高寒烈风', '冰川晴空'],
      journalTitles: ['贴着绝壁雪檐跨过五千米垭口', '过拉卡日的冰川全景图'],
      sensoryDetails: [
        '攀上 5060 米的过拉卡日垭口，两侧是刀削般的岩壁与垂悬蓝冰，一群岩羊正从容贴着绝壁碎石斜坡横穿过去。',
        '狂风在耳畔呼啸，但整座喜马拉雅东段的冰川长河尽数收在眼底，壮阔得令人失语。',
      ],
      reflectionHooks: [
        '五千米的定力是在每一步看似缓慢的呼吸里攒出来的，难事面前也是如此。',
        '翻过这最后一座高耸垭口，前方就是连接三座高原冰湖的折公三措。',
      ],
      photoUrl: IMG_ALPINE_COVER,
      photoCaptions: [
        '过拉卡日垭口 5060 米俯瞰喜马拉雅东段巨型冰川。',
        '绝壁雪檐旁的碎石脊线，高空阳光显得格外明亮。',
      ],
    },
    {
      placeLabel: '折公三措星夜圣湖',
      weatherPool: ['极静星夜', '雪峰夜风'],
      journalTitles: ['三座冰湖各自盛着半瓢星光', '山南七千米峰群下的史诗终章'],
      sensoryDetails: [
        '夜幕降临在折公三措，三座连串的高山冰湖平如黑曜石，库拉冈日峰群像银白色巨墙立在头顶银河之下。',
        '山谷极静，一百一十公里的高海拔穿越在此终于归于宁静与丰盈。',
      ],
      reflectionHooks: [
        '只有足够长久的定力，才能带人走到这样人迹罕至却光芒万丈的地方。',
        '把这段山南夜色存进日记本与照片墙，纪念每一次毫不敷衍的专注。',
      ],
      photoUrl: IMG_GLACIER_LAKE,
      photoCaptions: [
        '折公三措最后一汪冰湖与雪峰全景，完成山南极地雪山环线。',
        '群峰环抱的高原湖岸，一百一十公里旅程在此安静定格。',
      ],
    },
  ],
};

function getTimeOfDayLabel(date: Date): { label: string; moodAdj: string } {
  const h = date.getHours();
  if (h >= 5 && h < 10) return { label: '清晨', moodAdj: '清朗从容' };
  if (h >= 10 && h < 14) return { label: '午间', moodAdj: '饱满笃定' };
  if (h >= 14 && h < 18) return { label: '午后', moodAdj: '沉静松弛' };
  if (h >= 18 && h < 22) return { label: '暮色时分', moodAdj: '温和沉浸' };
  return { label: '深夜灯下', moodAdj: '专注清寂' };
}

function getTagContextSentence(tagName: string, timeLabel: string): string {
  if (tagName.includes('读') || tagName.includes('研')) {
    return `${timeLabel}这一程是伴着「${tagName}」慢慢往前走的，一边梳理书页里的脉络，一边看海拔在脚下悄然爬升，心绪比平时沉稳许多。`;
  }
  if (tagName.includes('写') || tagName.includes('创')) {
    return `在「${tagName}」的${timeLabel}时光里，字句和山路一起向前延展，卡住的地方随着风声走过一段坡道也顺畅了许多。`;
  }
  if (tagName.includes('学') || tagName.includes('备')) {
    return `把这一整段「${tagName}」拆进${timeLabel}的山野行进里，原本觉得枯燥的知识点，也像路边的路标一样一块块被稳稳踏过。`;
  }
  if (tagName.includes('探')) {
    return `${timeLabel}的「${tagName}」没有赶时间的压力，只是把注意力安安稳稳放在当下，与这条山路并肩走了一程。`;
  }
  return `在${timeLabel}投入「${tagName}」的这段时间里，几乎忘了去盯时间，回过神时已经翻过了这一段安静的山脊。`;
}

export function getSegmentIndexForProgress(walkedMeters: number, totalMeters: number): number {
  const ratio = totalMeters > 0 ? walkedMeters / totalMeters : 0;
  if (ratio < 0.25) return 0;
  if (ratio < 0.55) return 1;
  if (ratio < 0.85) return 2;
  return 3;
}

export function getWeatherForRouteElevation(routeId: string, eleM: number, segIdx: number): string {
  const list = ROUTE_NARRATIVES[routeId];
  if (list && list[segIdx]) {
    return list[segIdx].weatherPool[0];
  }
  if (eleM >= 4500) return '高寒清冽云线';
  if (eleM >= 2500) return '山脊薄雾微风';
  if (eleM >= 900) return '林间爽朗微风';
  return '晴朗谷地微风';
}

/**
 * Evaluates whether a new understated journal or photo moment should quietly trigger
 * during an active focus session. Returns null if no trigger is due yet.
 */
export function pickPendingMomentIfDue(params: {
  route: Route;
  effectiveSeconds: number;
  currentWalkedMeters: number;
  currentElevationM: number;
  existingMoments: PendingMoment[];
}): PendingMoment | null {
  const { route, effectiveSeconds, currentWalkedMeters, currentElevationM, existingMoments } = params;

  // Thresholds in effective focus seconds (works smoothly in both 1x real-time and 60x demo)
  // First event at 3 min (180s), then 8 min (480s), 15 min (900s), 23 min (1380s), 35 min (2100s), 50 min (3000s)
  const TIME_CHECKPOINTS = [180, 480, 900, 1380, 2100, 3000];
  const count = existingMoments.length;
  if (count >= TIME_CHECKPOINTS.length) return null;
  if (effectiveSeconds < TIME_CHECKPOINTS[count]) return null;

  const totalMeters = route.distanceKm * 1000;
  const segIdx = getSegmentIndexForProgress(currentWalkedMeters, totalMeters);
  const narratives = ROUTE_NARRATIVES[route.id] ?? ROUTE_NARRATIVES['wugongshan-classic'];
  const seg = narratives[segIdx] ?? narratives[0];

  // Alternate photo and journal cleanly, starting with photo or journal depending on step
  const kind: 'journal' | 'photo' = count % 2 === 0 ? 'photo' : 'journal';
  const weather = seg.weatherPool[count % seg.weatherPool.length];

  const nearestMilestone = route.milestones.reduce((best, m) => {
    const dBest = Math.abs(best.km * 1000 - currentWalkedMeters);
    const dCur = Math.abs(m.km * 1000 - currentWalkedMeters);
    return dCur < dBest ? m : best;
  }, route.milestones[0]);

  const placeHint = seg.placeLabel || nearestMilestone.name;
  const briefHint =
    kind === 'photo'
      ? `途经${placeHint} · 拍下一张旅途照片（结束后可查看）`
      : `路过${placeHint} · 记录了一段山野随笔（结束后可阅读）`;

  return {
    id: `moment-${Date.now()}-${count}`,
    kind,
    triggerMeters: currentWalkedMeters,
    milestoneName: placeHint,
    elevationM: Math.round(currentElevationM),
    weather,
    briefHint,
    segmentIndex: segIdx,
    triggeredAtIso: new Date().toISOString(),
  };
}

/**
 * Dynamically assembles rich local JournalEntry and TripPhoto records upon session settlement.
 * Returns empty arrays if the session was too brief (< 120s) to stay authentic.
 */
export function assembleMomentOutputs(params: {
  route: Route;
  pendingMoments: PendingMoment[];
  focusTag: FocusTag | undefined;
  effectiveSeconds: number;
  sessionId: string;
  abandoned?: boolean;
}): { journals: JournalEntry[]; photos: TripPhoto[] } {
  const { route, pendingMoments, focusTag, effectiveSeconds, sessionId, abandoned } = params;

  // Keep data authentic: if abandoned very early (< 2 min) or zero moments triggered, skip fake logs
  if (effectiveSeconds < 120 || (abandoned && effectiveSeconds < 180)) {
    return { journals: [], photos: [] };
  }

  const narratives = ROUTE_NARRATIVES[route.id] ?? ROUTE_NARRATIVES['wugongshan-classic'];
  const tagName = focusTag?.name ?? '深度工作';
  const now = new Date();
  const { label: timeLabel, moodAdj } = getTimeOfDayLabel(now);

  // If user focused >= 5 minutes without a pre-triggered moment (e.g. direct jump), synthesize 1 authentic moment
  const effectiveMoments: PendingMoment[] =
    pendingMoments.length > 0
      ? pendingMoments
      : effectiveSeconds >= 300
      ? [
          {
            id: `moment-auto-${Date.now()}`,
            kind: 'journal',
            triggerMeters: 0,
            milestoneName: narratives[0].placeLabel,
            elevationM: route.coordinates[0]?.ele ?? 1000,
            weather: narratives[0].weatherPool[0],
            briefHint: '',
            segmentIndex: 0,
            triggeredAtIso: now.toISOString(),
          },
        ]
      : [];

  const journals: JournalEntry[] = [];
  const photos: TripPhoto[] = [];
  const usedTitles = new Set<string>();
  const usedPhotoUrls = new Set<string>();

  effectiveMoments.forEach((m, idx) => {
    const seg = narratives[m.segmentIndex] ?? narratives[0];

    if (m.kind === 'journal') {
      let title = seg.journalTitles[idx % seg.journalTitles.length];
      if (usedTitles.has(title)) {
        title = `${seg.placeLabel} · ${timeLabel}手记`;
      }
      usedTitles.add(title);

      const sensory = seg.sensoryDetails[idx % seg.sensoryDetails.length];
      const reflection = seg.reflectionHooks[idx % seg.reflectionHooks.length];
      const tagSentence = getTagContextSentence(tagName, timeLabel);

      const content = `${sensory}\n\n${tagSentence}${reflection}（海拔约 ${m.elevationM}m · ${m.weather}）`;

      journals.push({
        id: `journal-auto-${Date.now()}-${idx}`,
        routeId: route.id,
        title,
        content,
        mood: moodAdj,
        weather: m.weather,
        createdAt: m.triggeredAtIso,
        locationLabel: `${route.name} · ${seg.placeLabel}`,
        elevationM: m.elevationM,
        sessionId,
        isAutoGenerated: true,
      });
    } else {
      // Pick distinct photo URL when multiple photos happen in one session
      let photoUrl = seg.photoUrl;
      if (usedPhotoUrls.has(photoUrl)) {
        const altSeg = narratives.find((n) => !usedPhotoUrls.has(n.photoUrl));
        if (altSeg) photoUrl = altSeg.photoUrl;
      }
      usedPhotoUrls.add(photoUrl);

      const caption = seg.photoCaptions[idx % seg.photoCaptions.length];
      photos.push({
        id: `photo-auto-${Date.now()}-${idx}`,
        routeId: route.id,
        imageUrl: photoUrl,
        caption,
        locationLabel: `${route.country} · ${seg.placeLabel}`,
        elevationM: m.elevationM,
        takenAt: m.triggeredAtIso,
        sessionId,
        isAutoGenerated: true,
      });
    }
  });

  return { journals, photos };
}
