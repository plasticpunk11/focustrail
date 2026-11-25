export interface TrailLandmark {
  id: string;
  routeId: string;
  name: string;
  subtitle: string;
  kind: 'peak' | 'water' | 'town' | 'pass';
  lat: number;
  lng: number;
  eleM?: number;
}

export interface MapRegionPreset {
  id: string;
  label: string;
  bounds: [[number, number], [number, number]];
  maxZoom?: number;
}

export const MAP_REGION_PRESETS: MapRegionPreset[] = [
  {
    id: 'global',
    label: '全球全览',
    bounds: [
      [21.0, -10.5],
      [48.5, 141.0],
    ],
    maxZoom: 4,
  },
  {
    id: 'china',
    label: '中国山野',
    bounds: [
      [25.5, 80.5],
      [41.5, 118.5],
    ],
    maxZoom: 6,
  },
  {
    id: 'himalaya',
    label: '喜马拉雅',
    bounds: [
      [26.8, 80.5],
      [32.2, 92.0],
    ],
    maxZoom: 7,
  },
  {
    id: 'japan',
    label: '富士山',
    bounds: [
      [35.28, 138.62],
      [35.46, 138.84],
    ],
    maxZoom: 12,
  },
  {
    id: 'alps',
    label: '阿尔卑斯',
    bounds: [
      [45.68, 6.68],
      [46.08, 7.16],
    ],
    maxZoom: 11,
  },
  {
    id: 'spain',
    label: '朝圣之路',
    bounds: [
      [42.72, -8.62],
      [42.98, -7.32],
    ],
    maxZoom: 10,
  },
];

// Real-world geographic landmarks, peaks, valleys, lakes & trailheads around the 10 routes
export const TRAIL_LANDMARKS: TrailLandmark[] = [
  // 1. 武功山
  {
    id: 'lm-wugong-peak',
    routeId: 'wugongshan-classic',
    name: '白鹤峰金顶',
    subtitle: '罗霄山脉北段主峰',
    kind: 'peak',
    lat: 27.4655,
    lng: 114.1462,
    eleM: 1918,
  },
  {
    id: 'lm-wugong-fayun',
    routeId: 'wugongshan-classic',
    name: '发云界草甸脊线',
    subtitle: '十万亩高山草甸',
    kind: 'pass',
    lat: 27.4538,
    lng: 114.2028,
    eleM: 1620,
  },
  {
    id: 'lm-wugong-town',
    routeId: 'wugongshan-classic',
    name: '萍乡芦溪河谷',
    subtitle: '武功山北麓补给带',
    kind: 'town',
    lat: 27.425,
    lng: 114.246,
    eleM: 360,
  },

  // 2. 香八拉
  {
    id: 'lm-xs-guixiao',
    routeId: 'xiangshan-loop',
    name: '香炉峰 · 鬼笑石',
    subtitle: '西山全景东望北京城',
    kind: 'peak',
    lat: 39.9885,
    lng: 116.1782,
    eleM: 575,
  },
  {
    id: 'lm-xs-park',
    routeId: 'xiangshan-loop',
    name: '西山国家森林公园',
    subtitle: '油松黄栌林带',
    kind: 'town',
    lat: 39.9708,
    lng: 116.1852,
    eleM: 280,
  },

  // 3. 富士山
  {
    id: 'lm-fuji-crater',
    routeId: 'fuji-yoshida',
    name: '富士山火山口 · 大内院',
    subtitle: '日本最高峰主火山口',
    kind: 'peak',
    lat: 35.3606,
    lng: 138.7274,
    eleM: 3776,
  },
  {
    id: 'lm-fuji-kawaguchi',
    routeId: 'fuji-yoshida',
    name: '河口湖盆地远景',
    subtitle: '富士五湖自然带',
    kind: 'water',
    lat: 35.424,
    lng: 138.748,
    eleM: 830,
  },

  // 4. 圣地亚哥朝圣之路
  {
    id: 'lm-camino-river',
    routeId: 'camino-sarria',
    name: '米尼奥河谷 Miño',
    subtitle: '贝莱萨尔古石桥流域',
    kind: 'water',
    lat: 42.8068,
    lng: 7.6152 * -1,
    eleM: 360,
  },
  {
    id: 'lm-camino-cathedral',
    routeId: 'camino-sarria',
    name: '圣地亚哥老城广场',
    subtitle: '世界遗产朝圣终点',
    kind: 'town',
    lat: 42.8805,
    lng: -8.5446,
    eleM: 260,
  },

  // 5. 格底斯峡谷
  {
    id: 'lm-gedisi-zheduo',
    routeId: 'gedisi-canyon',
    name: '折多山雪峰群',
    subtitle: '康巴第一关西侧水系',
    kind: 'peak',
    lat: 30.214,
    lng: 101.629,
    eleM: 4298,
  },
  {
    id: 'lm-gedisi-stream',
    routeId: 'gedisi-canyon',
    name: '折多河冰川融水溪',
    subtitle: '冷杉苔藓峡谷',
    kind: 'water',
    lat: 30.193,
    lng: 101.653,
    eleM: 3300,
  },

  // 6. 雨崩神瀑
  {
    id: 'lm-yubeng-kawagarbo',
    routeId: 'yubeng-trek',
    name: '卡瓦格博雪峰',
    subtitle: '梅里雪山主峰（6740m）',
    kind: 'peak',
    lat: 28.438,
    lng: 98.685,
    eleM: 6740,
  },
  {
    id: 'lm-yubeng-lancang',
    routeId: 'yubeng-trek',
    name: '澜沧江大峡谷',
    subtitle: '德钦飞来寺东侧谷地',
    kind: 'water',
    lat: 28.432,
    lng: 98.842,
    eleM: 2050,
  },

  // 7. 冈仁波齐
  {
    id: 'lm-kailash-summit',
    routeId: 'kailash-kora',
    name: '冈仁波齐主峰',
    subtitle: '冈底斯山脉圣山（6656m）',
    kind: 'peak',
    lat: 31.0675,
    lng: 81.3119,
    eleM: 6656,
  },
  {
    id: 'lm-kailash-manasarovar',
    routeId: 'kailash-kora',
    name: '玛旁雍措方向',
    subtitle: '高原三大圣湖之一',
    kind: 'water',
    lat: 30.922,
    lng: 81.345,
    eleM: 4588,
  },

  // 8. 尼泊尔 EBC
  {
    id: 'lm-ebc-everest',
    routeId: 'everest-ebc',
    name: '珠穆朗玛峰顶',
    subtitle: '世界最高峰 Sagarmatha',
    kind: 'peak',
    lat: 27.9881,
    lng: 86.925,
    eleM: 8848,
  },
  {
    id: 'lm-ebc-amadablam',
    routeId: 'everest-ebc',
    name: '阿玛达布朗峰',
    subtitle: '昆布峡谷金字塔雪峰',
    kind: 'peak',
    lat: 27.8619,
    lng: 86.8614,
    eleM: 6812,
  },

  // 9. 环勃朗峰 TMB
  {
    id: 'lm-tmb-montblanc',
    routeId: 'tour-du-mont-blanc',
    name: '勃朗峰主峰 Mont Blanc',
    subtitle: '西欧阿尔卑斯最高峰',
    kind: 'peak',
    lat: 45.8326,
    lng: 6.8652,
    eleM: 4808,
  },
  {
    id: 'lm-tmb-chamonix',
    routeId: 'tour-du-mont-blanc',
    name: '霞慕尼冰川谷地',
    subtitle: '法国阿尔卑斯登山中心',
    kind: 'town',
    lat: 45.9237,
    lng: 6.8694,
    eleM: 1035,
  },

  // 10. 库拉冈日
  {
    id: 'lm-kula-summit',
    routeId: 'kula-kangri',
    name: '库拉冈日雪峰群',
    subtitle: '洛扎极地冰川主峰',
    kind: 'peak',
    lat: 28.2275,
    lng: 90.6164,
    eleM: 7538,
  },
  {
    id: 'lm-kula-lake',
    routeId: 'kula-kangri',
    name: '白玛林措圣湖',
    subtitle: '莲花生大师魂湖',
    kind: 'water',
    lat: 28.255,
    lng: 90.518,
    eleM: 4450,
  },
];

export const ROUTE_SHORT_PLACE_LABELS: Record<string, string> = {
  'wugongshan-classic': '武功山 · 江西萍乡',
  'xiangshan-loop': '香八拉 · 北京西山',
  'fuji-yoshida': '富士山 · 日本山梨',
  'camino-sarria': '圣地亚哥 · 西班牙',
  'gedisi-canyon': '格底斯峡谷 · 川西',
  'yubeng-trek': '雨崩神瀑 · 梅里雪山',
  'kailash-kora': '冈仁波齐 · 西藏阿里',
  'everest-ebc': '珠峰 EBC · 尼泊尔',
  'tour-du-mont-blanc': '环勃朗峰 · 法意瑞',
  'kula-kangri': '库拉冈日 · 西藏山南',
};
