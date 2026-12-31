import type { GeoAnchor } from './styles';

// Clean cartographic labels (kept sparse and tasteful for the illustrated atlas)
export const MAJOR_ANCHORS: GeoAnchor[] = [
  // Continents
  { id: 'c-asia', name: '亚洲', lat: 41, lon: 94, tier: 'continent' },
  { id: 'c-eu', name: '欧洲', lat: 52, lon: 14, tier: 'continent' },
  { id: 'c-af', name: '非洲', lat: 6, lon: 21, tier: 'continent' },
  { id: 'c-na', name: '北美洲', lat: 46, lon: -102, tier: 'continent' },
  { id: 'c-sa', name: '南美洲', lat: -15, lon: -58, tier: 'continent' },
  { id: 'c-oc', name: '大洋洲', lat: -25, lon: 134, tier: 'continent' },
  { id: 'c-an', name: '南极洲', lat: -79, lon: 20, tier: 'continent' },

  // Oceans
  { id: 'o-pac-w', name: '太平洋', lat: 14, lon: 162, tier: 'ocean' },
  { id: 'o-pac-e', name: '太平洋', lat: -10, lon: -130, tier: 'ocean' },
  { id: 'o-atl', name: '大西洋', lat: 25, lon: -41, tier: 'ocean' },
  { id: 'o-ind', name: '印度洋', lat: -18, lon: 78, tier: 'ocean' },
  { id: 'o-arc', name: '北冰洋', lat: 81, lon: -12, tier: 'ocean' },

  // Iconic mountain & natural regions (shown softly when zoomed in)
  { id: 'r-him', name: '喜马拉雅山脉', lat: 30.2, lon: 84.5, tier: 'region' },
  { id: 'r-alp', name: '阿尔卑斯山脉', lat: 46.8, lon: 10.6, tier: 'region' },
  { id: 'r-and', name: '安第斯山脉', lat: -28.0, lon: -70.0, tier: 'region' },
  { id: 'r-roc', name: '落基山脉', lat: 46.5, lon: -112.5, tier: 'region' },
  { id: 'r-sah', name: '撒哈拉荒漠', lat: 23.0, lon: 10.0, tier: 'region' },
  { id: 'r-gob', name: '戈壁高原', lat: 43.0, lon: 104.0, tier: 'region' },
  { id: 'r-pat', name: '巴塔哥尼亚', lat: -48.5, lon: -71.5, tier: 'region' },
  { id: 'r-tib', name: '青藏高原', lat: 33.2, lon: 89.2, tier: 'region' },

  // Major world cities (fade in gently at medium-close zoom)
  { id: 'city-bj', name: '北京', lat: 39.9, lon: 116.4, tier: 'city' },
  { id: 'city-sh', name: '上海', lat: 31.2, lon: 121.5, tier: 'city' },
  { id: 'city-hk', name: '香港', lat: 22.3, lon: 114.2, tier: 'city' },
  { id: 'city-cd', name: '成都', lat: 30.6, lon: 104.1, tier: 'city' },
  { id: 'city-ls', name: '拉萨', lat: 29.65, lon: 91.1, tier: 'city' },
  { id: 'city-tyo', name: '东京', lat: 35.68, lon: 139.77, tier: 'city' },
  { id: 'city-sel', name: '首尔', lat: 37.57, lon: 126.98, tier: 'city' },
  { id: 'city-sin', name: '新加坡', lat: 1.35, lon: 103.82, tier: 'city' },
  { id: 'city-del', name: '新德里', lat: 28.61, lon: 77.21, tier: 'city' },
  { id: 'city-ktm', name: '加德满都', lat: 27.72, lon: 85.32, tier: 'city' },
  { id: 'city-dxb', name: '迪拜', lat: 25.2, lon: 55.27, tier: 'city' },
  { id: 'city-cai', name: '开罗', lat: 30.04, lon: 31.24, tier: 'city' },
  { id: 'city-ist', name: '伊斯坦布尔', lat: 41.01, lon: 28.98, tier: 'city' },
  { id: 'city-mow', name: '莫斯科', lat: 55.75, lon: 37.62, tier: 'city' },
  { id: 'city-par', name: '巴黎', lat: 48.86, lon: 2.35, tier: 'city' },
  { id: 'city-lon', name: '伦敦', lat: 51.51, lon: -0.13, tier: 'city' },
  { id: 'city-zrh', name: '苏黎世', lat: 47.37, lon: 8.54, tier: 'city' },
  { id: 'city-rom', name: '罗马', lat: 41.9, lon: 12.5, tier: 'city' },
  { id: 'city-rek', name: '雷克雅未克', lat: 64.15, lon: -21.94, tier: 'city' },
  { id: 'city-osl', name: '奥斯陆', lat: 59.91, lon: 10.75, tier: 'city' },
  { id: 'city-nyc', name: '纽约', lat: 40.71, lon: -74.01, tier: 'city' },
  { id: 'city-lax', name: '洛杉矶', lat: 34.05, lon: -118.24, tier: 'city' },
  { id: 'city-sfo', name: '旧金山', lat: 37.77, lon: -122.42, tier: 'city' },
  { id: 'city-van', name: '温哥华', lat: 49.28, lon: -123.12, tier: 'city' },
  { id: 'city-mex', name: '墨西哥城', lat: 19.43, lon: -99.13, tier: 'city' },
  { id: 'city-rio', name: '里约热内卢', lat: -22.91, lon: -43.17, tier: 'city' },
  { id: 'city-bue', name: '布宜诺斯艾利斯', lat: -34.6, lon: -58.38, tier: 'city' },
  { id: 'city-lim', name: '利马', lat: -12.05, lon: -77.04, tier: 'city' },
  { id: 'city-cpt', name: '开普敦', lat: -33.92, lon: 18.42, tier: 'city' },
  { id: 'city-nbo', name: '内罗毕', lat: -1.29, lon: 36.82, tier: 'city' },
  { id: 'city-syd', name: '悉尼', lat: -33.87, lon: 151.21, tier: 'city' },
  { id: 'city-akl', name: '奥克兰', lat: -36.85, lon: 174.76, tier: 'city' },
  { id: 'city-zqn', name: '皇后镇', lat: -45.03, lon: 168.66, tier: 'city' },
];

// Geographic elevation envelopes [lat, lon, radiusLatDeg, radiusLonDeg, weight]
// Used by the procedural relief engine so real-world mountain belts sculpt true shadows.
export const MOUNTAIN_ENVELOPES: Array<[number, number, number, number, number]> = [
  // Himalayas & Tibetan Plateau
  [31.5, 86.0, 6.8, 17.5, 1.0],
  [28.5, 85.0, 4.2, 11.5, 0.95],
  [35.2, 75.5, 4.6, 8.2, 0.9], // Karakoram / Pamir
  [39.0, 79.0, 3.0, 14.0, 0.72], // Kunlun / Tian Shan
  [30.5, 101.0, 6.2, 4.8, 0.8], // Hengduan / Sichuan Alps
  [46.5, 92.0, 3.2, 8.5, 0.56], // Altai
  // Alps / Caucasus / Pyrenees / Norway
  [46.2, 9.8, 2.3, 6.8, 0.84],
  [42.8, 44.0, 1.9, 6.2, 0.78], // Caucasus
  [42.6, 0.8, 1.4, 3.6, 0.58], // Pyrenees
  [65.5, 14.2, 6.5, 3.6, 0.66], // Scandinavian / Lofoten spine
  [64.5, -18.8, 1.8, 4.2, 0.64], // Iceland volcanic highlands
  // Japan arc (Mt. Fuji spine)
  [35.4, 138.7, 2.6, 2.2, 0.78],
  [38.8, 140.4, 3.5, 1.6, 0.58],
  // Rockies & Sierra Nevada & Cascades
  [42.5, -110.5, 14.0, 6.2, 0.84],
  [37.5, -119.3, 4.8, 2.4, 0.86], // Sierra Nevada / Yosemite
  [46.8, -121.6, 4.5, 2.1, 0.72], // Cascades
  [62.2, -148.5, 3.4, 8.8, 0.82], // Alaska Range
  // Andes & Patagonia
  [-12.0, -75.0, 14.0, 3.2, 0.92],
  [-32.0, -70.0, 11.0, 2.8, 0.88],
  [-50.2, -73.4, 6.0, 2.8, 0.86], // Torres del Paine / Patagonia
  // East African Rift / Atlas / Ethiopian Highlands
  [9.0, 39.2, 5.2, 4.2, 0.72],
  [-2.5, 36.8, 5.0, 3.2, 0.62],
  [31.8, -6.2, 2.2, 6.8, 0.62], // Atlas
  // Zagros & Anatolia
  [32.5, 49.5, 4.5, 8.2, 0.68],
  [39.2, 36.5, 2.8, 9.0, 0.58],
  // New Zealand Southern Alps (Milford)
  [-44.2, 169.0, 3.4, 1.9, 0.82],
  // Ural
  [60.0, 59.5, 9.0, 2.2, 0.44],
];

// Geographic desert / warm ochre envelopes [lat, lon, rLat, rLon, weight]
export const DESERT_ENVELOPES: Array<[number, number, number, number, number]> = [
  [23.5, 11.0, 10.5, 27.0, 1.0], // Sahara
  [23.0, 46.5, 9.2, 13.0, 0.96], // Arabian Peninsula
  [41.8, 96.0, 6.5, 17.5, 0.88], // Gobi / Taklamakan
  [34.5, 62.5, 7.0, 13.5, 0.82], // Iranian / Afghan arid belt
  [-24.2, 133.0, 9.5, 16.5, 0.9], // Australian Outback
  [-23.5, 16.5, 7.5, 5.5, 0.74], // Namib / Kalahari
  [32.5, -112.0, 6.5, 8.5, 0.78], // Sonora / Mojave
  [-23.5, -69.5, 7.5, 2.5, 0.82], // Atacama
  [-44.5, -68.5, 6.8, 3.5, 0.52], // Patagonian steppe
];

// Geographic lush rainforest envelopes [lat, lon, rLat, rLon, weight]
export const RAINFOREST_ENVELOPES: Array<[number, number, number, number, number]> = [
  [-4.0, -61.0, 11.0, 15.5, 1.0], // Amazon
  [0.5, 20.5, 8.5, 11.0, 0.92], // Congo basin
  [2.5, 113.0, 10.5, 18.0, 0.88], // Maritime SE Asia
  [16.0, 101.0, 7.5, 9.0, 0.76], // Indochina
  [-44.5, 168.0, 2.6, 2.2, 0.8], // Fiordland temperate rainforest
];

// Curated urban filament corridors for crisp gold-leaf night lighting (strictly masked to land!)
export interface NightCorridor {
  points: Array<[number, number]>;
  intensity: number;
  width: number;
  density: number;
}

export const NIGHT_CORRIDORS: NightCorridor[] = [
  // East China Coast & Yangtze / Bohai / Pearl River
  { points: [[39.9, 116.4], [39.1, 117.2], [36.7, 117.0], [34.2, 117.2], [32.1, 118.8], [31.2, 121.5], [30.3, 120.2]], intensity: 1.0, width: 3.4, density: 42 },
  { points: [[30.6, 114.3], [31.2, 121.5]], intensity: 0.86, width: 2.8, density: 28 },
  { points: [[23.1, 113.3], [22.5, 114.1], [22.3, 114.2], [24.5, 118.1], [26.1, 119.3], [28.0, 120.7], [30.3, 120.2]], intensity: 0.96, width: 2.6, density: 30 },
  { points: [[39.9, 116.4], [38.0, 114.5], [34.8, 113.6], [30.6, 114.3], [28.2, 112.9], [23.1, 113.3]], intensity: 0.84, width: 3.0, density: 32 },
  { points: [[30.6, 104.1], [29.6, 106.5], [34.3, 108.9]], intensity: 0.72, width: 2.4, density: 18 },
  // Japan Tokaido & South Korea
  { points: [[43.1, 141.3], [38.3, 140.9], [35.7, 139.7], [35.2, 136.9], [34.7, 135.5], [34.4, 132.5], [33.6, 130.4]], intensity: 1.0, width: 1.6, density: 28 },
  { points: [[37.5, 127.0], [36.3, 127.4], [35.2, 129.1]], intensity: 0.94, width: 1.5, density: 18 },
  { points: [[25.0, 121.5], [24.1, 120.7], [22.6, 120.3]], intensity: 0.88, width: 1.0, density: 14 },
  // Indo-Gangetic Plain & India coasts
  { points: [[31.5, 74.3], [28.6, 77.2], [26.8, 80.9], [25.3, 83.0], [25.6, 85.1], [22.6, 88.4]], intensity: 0.98, width: 3.8, density: 50 },
  { points: [[23.0, 72.6], [19.1, 72.9], [18.5, 73.9], [12.9, 77.6], [13.1, 80.3]], intensity: 0.86, width: 2.6, density: 28 },
  // Nile Ribbon & Eastern Mediterranean & Persian Gulf
  { points: [[31.2, 29.9], [30.0, 31.2], [27.2, 31.2], [24.1, 32.9]], intensity: 1.0, width: 1.1, density: 24 },
  { points: [[32.1, 34.8], [33.9, 35.5], [36.9, 35.3], [39.9, 32.9], [41.0, 29.0]], intensity: 0.88, width: 1.9, density: 24 },
  { points: [[24.5, 54.4], [25.2, 55.3], [26.2, 50.6], [29.4, 48.0], [33.3, 44.4]], intensity: 0.92, width: 2.2, density: 22 },
  // Western Europe Blue Banana
  { points: [[53.5, -2.2], [52.5, -1.9], [51.5, -0.1], [50.8, 4.4], [52.4, 4.9], [51.2, 6.8], [50.1, 8.7], [48.1, 11.6], [45.5, 9.2], [43.8, 11.2], [41.9, 12.5]], intensity: 1.0, width: 2.9, density: 56 },
  { points: [[48.9, 2.35], [45.8, 4.8], [43.3, 5.4], [41.4, 2.2], [40.4, -3.7], [38.7, -9.1]], intensity: 0.9, width: 2.5, density: 32 },
  { points: [[55.7, 37.6], [56.3, 44.0], [59.9, 30.3]], intensity: 0.84, width: 2.8, density: 26 },
  { points: [[52.2, 21.0], [50.1, 14.4], [48.2, 16.4], [47.5, 19.0], [44.4, 26.1]], intensity: 0.78, width: 2.4, density: 24 },
  { points: [[55.7, 12.6], [57.7, 11.9], [59.9, 10.8], [59.3, 18.1]], intensity: 0.76, width: 1.9, density: 18 },
  // North America
  { points: [[42.4, -71.1], [40.7, -74.0], [39.9, -75.2], [38.9, -77.0], [35.2, -80.8], [33.7, -84.4], [27.9, -82.5], [25.8, -80.2]], intensity: 1.0, width: 3.1, density: 50 },
  { points: [[43.7, -79.4], [42.3, -83.0], [41.9, -87.6], [39.8, -86.2], [38.6, -90.2], [32.8, -96.8], [29.8, -95.4]], intensity: 0.9, width: 3.4, density: 42 },
  { points: [[49.3, -123.1], [47.6, -122.3], [45.5, -122.7], [37.8, -122.4], [34.0, -118.2], [32.7, -117.2]], intensity: 0.96, width: 2.2, density: 34 },
  { points: [[20.7, -103.3], [19.4, -99.1], [19.0, -98.2]], intensity: 0.88, width: 2.0, density: 20 },
  // South America
  { points: [[-22.9, -43.2], [-23.5, -46.6], [-25.4, -49.3], [-30.0, -51.2], [-34.6, -58.4]], intensity: 0.9, width: 2.6, density: 32 },
  { points: [[-12.0, -77.0], [-33.4, -70.7]], intensity: 0.72, width: 1.4, density: 12 },
  // SE Asia & Oceania
  { points: [[13.7, 100.5], [3.1, 101.7], [1.35, 103.8], [-6.2, 106.8], [-7.3, 112.7]], intensity: 0.88, width: 2.1, density: 26 },
  { points: [[-27.5, 153.0], [-33.9, 151.2], [-37.8, 145.0]], intensity: 0.84, width: 1.6, density: 18 },
  // Africa coastal anchors
  { points: [[6.5, 3.4], [5.6, -0.2]], intensity: 0.72, width: 1.8, density: 14 },
  { points: [[-26.2, 28.0], [-29.8, 31.0]], intensity: 0.82, width: 1.9, density: 18 },
  { points: [[-33.9, 18.4], [-33.9, 25.6]], intensity: 0.7, width: 1.4, density: 10 },
];

// Localized Chinese names for countries returned by world-atlas/countries-50m.json
export const COUNTRY_NAME_ZH: Record<string, string> = {
  China: '中国',
  'United States of America': '美国',
  Canada: '加拿大',
  Mexico: '墨西哥',
  Brazil: '巴西',
  Argentina: '阿根廷',
  Chile: '智利',
  Peru: '秘鲁',
  Colombia: '哥伦比亚',
  Venezuela: '委内瑞拉',
  Bolivia: '玻利维亚',
  Ecuador: '厄瓜多尔',
  Paraguay: '巴拉圭',
  Uruguay: '乌拉圭',
  Russia: '俄罗斯',
  Mongolia: '蒙古',
  Kazakhstan: '哈萨克斯坦',
  India: '印度',
  Pakistan: '巴基斯坦',
  Afghanistan: '阿富汗',
  Iran: '伊朗',
  Iraq: '伊拉克',
  'Saudi Arabia': '沙特阿拉伯',
  Turkey: '土耳其',
  Syria: '叙利亚',
  Israel: '以色列',
  Jordan: '约旦',
  Egypt: '埃及',
  Libya: '利比亚',
  Algeria: '阿尔及利亚',
  Morocco: '摩洛哥',
  Tunisia: '突尼斯',
  Sudan: '苏丹',
  Ethiopia: '埃塞俄比亚',
  Kenya: '肯尼亚',
  Tanzania: '坦桑尼亚',
  Nigeria: '尼日利亚',
  'South Africa': '南非',
  Namibia: '纳米比亚',
  Angola: '安哥拉',
  Madagascar: '马达加斯加',
  'Dem. Rep. Congo': '刚果（金）',
  Congo: '刚果（布）',
  Mali: '马里',
  Niger: '尼日尔',
  Chad: '乍得',
  Mauritania: '毛里塔尼亚',
  Somalia: '索马里',
  'United Kingdom': '英国',
  Ireland: '爱尔兰',
  France: '法国',
  Spain: '西班牙',
  Portugal: '葡萄牙',
  Germany: '德国',
  Italy: '意大利',
  Switzerland: '瑞士',
  Austria: '奥地利',
  Netherlands: '荷兰',
  Belgium: '比利时',
  Poland: '波兰',
  Ukraine: '乌克兰',
  Belarus: '白俄罗斯',
  Romania: '罗马尼亚',
  Greece: '希腊',
  Sweden: '瑞典',
  Norway: '挪威',
  Finland: '芬兰',
  Denmark: '丹麦',
  Iceland: '冰岛',
  Greenland: '格陵兰',
  Czechia: '捷克',
  Slovakia: '斯洛伐克',
  Hungary: '匈牙利',
  Croatia: '克罗地亚',
  Serbia: '塞尔维亚',
  Bulgaria: '保加利亚',
  Japan: '日本',
  'South Korea': '韩国',
  'North Korea': '朝鲜',
  Taiwan: '中国台湾',
  Vietnam: '越南',
  Thailand: '泰国',
  Myanmar: '缅甸',
  Laos: '老挝',
  Cambodia: '柬埔寨',
  Malaysia: '马来西亚',
  Indonesia: '印度尼西亚',
  Philippines: '菲律宾',
  Australia: '澳大利亚',
  'New Zealand': '新西兰',
  'Papua New Guinea': '巴布亚新几内亚',
  Antarctica: '南极洲',
  Cuba: '古巴',
  'W. Sahara': '西撒哈拉',
  Uzbekistan: '乌兹别克斯坦',
  Turkmenistan: '土库曼斯坦',
  Kyrgyzstan: '吉尔吉斯斯坦',
  Tajikistan: '塔吉克斯坦',
  Oman: '阿曼',
  Yemen: '也门',
  'United Arab Emirates': '阿联酋',
  Nepal: '尼泊尔',
  Bhutan: '不丹',
  Bangladesh: '孟加拉国',
  'Sri Lanka': '斯里兰卡',
  'S. Sudan': '南苏丹',
  Zambia: '赞比亚',
  Zimbabwe: '津巴布韦',
  Mozambique: '莫桑比克',
  Botswana: '博茨瓦纳',
  Cameroon: '喀麦隆',
  Ghana: '加纳',
  Senegal: '塞内加尔',
  "Côte d'Ivoire": '科特迪瓦',
  Gabon: '加蓬',
  Uganda: '乌干达',
  'Central African Rep.': '中非',
  'Svalbard and Jan Mayen': '斯瓦尔巴群岛',
  'Falkland Is.': '马尔维纳斯群岛',
};

export function formatOceanName(lat: number, lon: number): string {
  if (lat > 66) return '北冰洋';
  if (lat < -60) return '南冰洋';
  if (lon >= 20 && lon < 146 && lat < 30) return '印度洋';
  if (lon >= -72 && lon < 20) return '大西洋';
  return '太平洋';
}

export function latLonToCoordsText(lat: number, lon: number): string {
  const latDir = lat >= 0 ? 'N' : 'S';
  const lonDir = lon >= 0 ? 'E' : 'W';
  return `${Math.abs(lat).toFixed(2)}°${latDir}  ${Math.abs(lon).toFixed(2)}°${lonDir}`;
}
