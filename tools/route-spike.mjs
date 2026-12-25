#!/usr/bin/env node
/**
 * Phase 0 样本验证脚本（docs/地图选点.md §11）。
 *
 * 用法（在仓库根目录）：
 *   node tools/route-spike.mjs --net=direct --phases=brouter,osm          # 无 key 预判
 *   node tools/route-spike.mjs --net=proxy  --phases=brouter,osm          # 走代理跑同一矩阵
 *   ORS_API_KEY=xxx node tools/route-spike.mjs --net=direct --phases=ors,pelias,boundary
 *
 * 网络口径：脚本本身不设代理；代理由启动环境控制——
 *   直连：  node tools/route-spike.mjs ...
 *   代理：  NODE_USE_ENV_PROXY=1 HTTPS_PROXY=http://127.0.0.1:7897 node tools/route-spike.mjs ...
 * --net= 仅作为输出目录/CSV 的标签。
 *
 * 输出：tools/.cache/route-spike/<net>/results.json + summary.csv（缓存不入库）
 */
import fs from 'node:fs';
import path from 'node:path';

const argv = process.argv.slice(2);
const FLAG = (k) => argv.includes(k);
const net = (argv.find((a) => a.startsWith('--net=')) || '--net=direct').slice(6) || 'direct';
const phasesArg = argv.find((a) => a.startsWith('--phases='));
const hasKey = Boolean(process.env.ORS_API_KEY);
const PHASES = (phasesArg ? phasesArg.slice(9) : hasKey ? 'brouter,osm,ors,pelias,boundary' : 'brouter,osm')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);

const OUT_DIR = path.join('tools', '.cache', 'route-spike', net);
const setArg = argv.find((a) => a.startsWith('--set='));
const SAMPLE_SET = setArg ? setArg.slice(6) : 'phase0';
const RESULTS_FILE = SAMPLE_SET === 'phase0' ? 'results.json' : `results-${SAMPLE_SET}.json`;
const BROUTER = 'https://brouter.de/brouter';
const OVERPASS_EPS = [
  'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://overpass-api.de/api/interpreter',
];
const ORS_BASE = 'https://api.heigit.org/openrouteservice/v2/directions';
const PELIAS_BASE = 'https://api.heigit.org/pelias/v1';

/* ----------------------------- 样本矩阵（§11.1） ----------------------------- */
/** kind: trail=山野步道 city=城市步行 boundary=错误码边界（仅 ORS 阶段） */
const SAMPLES = [
  { id: 'fuji-yoshida', region: '日本', kind: 'trail', lang: 'ja', q: '富士山',
    start: { name: '富士吉田駅', lat: 35.4408, lon: 138.7660 },
    end: { name: '富士山山顶', lat: 35.3606, lon: 138.7274 } },
  { id: 'kumano', region: '日本', kind: 'trail', lang: 'ja', q: '熊野本宮大社',
    start: { name: '滝尻王子', lat: 33.8929, lon: 135.6157 },
    end: { name: '熊野本宮大社', lat: 33.8913, lon: 135.7850 } },
  { id: 'tmb', region: '欧洲', kind: 'trail', lang: 'en', q: 'Mont Blanc',
    start: { name: 'Les Contamines', lat: 45.8086, lon: 6.7432 },
    end: { name: 'Courmayeur', lat: 45.7956, lon: 6.9709 } },
  { id: 'laugavegur', region: '欧洲', kind: 'trail', lang: 'en', q: 'Landmannalaugar',
    start: { name: 'Landmannalaugar', lat: 63.9793, lon: -19.0638 },
    end: { name: 'Þórsmörk', lat: 63.6853, lon: -19.5607 } },
  { id: 'grand-canyon', region: '美国', kind: 'trail', lang: 'en', q: 'Grand Canyon',
    start: { name: 'South Kaibab Trailhead', lat: 36.0600, lon: -112.1060 },
    end: { name: 'Phantom Ranch', lat: 36.1005, lon: -112.0966 } },
  { id: 'milford', region: '新西兰', kind: 'trail', lang: 'en', q: 'Milford Sound',
    start: { name: 'Glade House(近似)', lat: 44.8100, lon: 167.9060 },
    end: { name: 'Milford Sound', lat: 44.6717, lon: 167.9250 } },
  { id: 'wugongshan', region: '中国', kind: 'trail', lang: 'zh', q: '武功山',
    start: { name: '龙山村', lat: 27.4312, lon: 114.2368 },
    end: { name: '金顶', lat: 27.4648, lon: 114.1476 } },
  { id: 'huangshan', region: '中国', kind: 'trail', lang: 'zh', q: '黄山',
    start: { name: '慈光阁', lat: 30.1203, lon: 118.1775 },
    end: { name: '光明顶', lat: 30.1325, lon: 118.1590 } },
  { id: 'yubeng', region: '中国', kind: 'trail', lang: 'zh', q: '雨崩',
    start: { name: '上雨崩(近似)', lat: 28.4273, lon: 98.7970 },
    end: { name: '冰湖(近似)', lat: 28.3889, lon: 98.7600 } },
  { id: 'xiangbala', region: '中国', kind: 'trail', lang: 'zh', q: '香山公园',
    start: { name: '香山', lat: 39.9833, lon: 116.1960 },
    end: { name: '八大处', lat: 39.9550, lon: 116.1760 } },
  { id: 'kailash', region: '中国', kind: 'trail', lang: 'zh', q: '冈仁波齐',
    start: { name: '塔钦(近似)', lat: 31.1333, lon: 81.2833 },
    end: { name: '止热寺(近似)', lat: 31.1000, lon: 81.3300 } },
  { id: 'kuragangri', region: '中国', kind: 'trail', lang: 'zh', q: '洛扎',
    start: { name: '拉康镇(近似)', lat: 28.3267, lon: 90.8589 },
    end: { name: '白马林措(近似)', lat: 28.2900, lon: 90.9000 } },
  { id: 'city-tokyo', region: '城市', kind: 'city', lang: 'ja', q: '東京駅',
    start: { name: '東京駅', lat: 35.6812, lon: 139.7671 },
    end: { name: '渋谷', lat: 35.6586, lon: 139.7454 } },
  { id: 'city-kyoto', region: '城市', kind: 'city', lang: 'ja', q: '京都駅',
    start: { name: '京都駅', lat: 34.9859, lon: 135.7588 },
    end: { name: '清水寺', lat: 34.9949, lon: 135.7850 } },
  { id: 'city-beijing', region: '城市', kind: 'city', lang: 'zh', q: '天安门',
    start: { name: '天安门', lat: 39.9087, lon: 116.3975 },
    end: { name: '王府井', lat: 39.9097, lon: 116.4109 } },
  { id: 'city-shanghai', region: '城市', kind: 'city', lang: 'zh', q: '人民广场',
    start: { name: '人民广场', lat: 31.2304, lon: 121.4737 },
    end: { name: '外滩', lat: 31.2380, lon: 121.4900 } },
  { id: 'city-paris', region: '城市', kind: 'city', lang: 'en', q: 'Eiffel Tower',
    start: { name: 'Eiffel Tower', lat: 48.8584, lon: 2.2945 },
    end: { name: 'Louvre', lat: 48.8606, lon: 2.3376 } },
];

/** 边界样本（§11.1 边界行；仅 ORS/boundary 阶段跑，测错误码而非成功） */
const BOUNDARY = [
  { id: 'b-sea', expect: 'no_walkable_network', desc: '渤海海面', start: { lat: 38.8000, lon: 119.5000 }, end: { lat: 38.9000, lon: 119.6000 } },
  { id: 'b-lake', expect: 'no_walkable_network', desc: '青海湖心', start: { lat: 36.9500, lon: 100.1000 }, end: { lat: 36.9800, lon: 100.1300 } },
  { id: 'b-same', expect: 'same_point', desc: '同一点', start: { lat: 39.9833, lon: 116.1960 }, end: { lat: 39.9833, lon: 116.1960 } },
  { id: 'b-short', expect: '成功或2010', desc: '极短(<0.5km)', start: { lat: 39.9087, lon: 116.3975 }, end: { lat: 39.9095, lon: 116.3975 } },
  { id: 'b-long', expect: 'route_too_long(2004)', desc: '超80km(武汉→长沙)', start: { lat: 30.5928, lon: 114.3055 }, end: { lat: 28.2282, lon: 112.9388 } },
  { id: 'b-ferry', expect: '含轮渡则拒绝', desc: '跨湾(横浜→木更津)', start: { lat: 35.4536, lon: 139.6400 }, end: { lat: 35.3833, lon: 139.9333 } },
];

/* ----------------------------- 全球样本集（--set=global） ----------------------------- */
/** 覆盖全球各大区域的山野步道与城市步行样本；坐标为公开资料近似值，标「近似」的若失败需人工核对 */
const GLOBAL_SAMPLES = [
  // 中国
  { id: 'cn-taishan', region: '中国', kind: 'trail', lang: 'zh', q: '泰山',
    start: { name: '红门(近似)', lat: 36.2110, lon: 117.1130 }, end: { name: '玉皇顶', lat: 36.2560, lon: 117.1060 } },
  { id: 'cn-huashan', region: '中国', kind: 'trail', lang: 'zh', q: '华山',
    start: { name: '玉泉院(近似)', lat: 34.5280, lon: 110.0750 }, end: { name: '北峰(近似)', lat: 34.4790, lon: 110.0700 } },
  { id: 'cn-emei', region: '中国', kind: 'trail', lang: 'zh', q: '峨眉山',
    start: { name: '报国寺(近似)', lat: 29.5480, lon: 103.3480 }, end: { name: '金顶(近似)', lat: 29.5200, lon: 103.3370 } },
  { id: 'cn-sanqingshan', region: '中国', kind: 'trail', lang: 'zh', q: '三清山',
    start: { name: '外双溪索道(近似)', lat: 28.9020, lon: 118.0550 }, end: { name: '玉京峰(近似)', lat: 28.9330, lon: 118.0640 } },
  { id: 'cn-siguniang', region: '中国', kind: 'trail', lang: 'zh', q: '四姑娘山',
    start: { name: '长坪沟口(近似)', lat: 31.1000, lon: 102.9000 }, end: { name: '枯树滩(近似)', lat: 31.0600, lon: 102.9500 } },
  { id: 'cn-baiyunshan', region: '中国', kind: 'city', lang: 'zh', q: '白云山',
    start: { name: '白云山南门(近似)', lat: 23.1550, lon: 113.2900 }, end: { name: '摩星岭(近似)', lat: 23.1750, lon: 113.3000 } },
  // 日本 / 韩国 / 台湾
  { id: 'jp-fuji', region: '日本', kind: 'trail', lang: 'ja', q: '富士山',
    start: { name: '富士吉田駅', lat: 35.4408, lon: 138.7660 }, end: { name: '富士山山顶', lat: 35.3606, lon: 138.7274 } },
  { id: 'jp-tateyama', region: '日本', kind: 'trail', lang: 'ja', q: '立山',
    start: { name: '立山駅(近似)', lat: 36.5750, lon: 137.5150 }, end: { name: '室堂(近似)', lat: 36.5650, lon: 137.5050 } },
  { id: 'jp-takaosan', region: '日本', kind: 'city', lang: 'ja', q: '高尾山',
    start: { name: '京王高尾山駅', lat: 35.6448, lon: 139.2855 }, end: { name: '高尾山山顶', lat: 35.6650, lon: 139.2436 } },
  { id: 'kr-hallasan', region: '韩国', kind: 'trail', lang: 'en', q: 'Hallasan',
    start: { name: 'Gwaneumsa Trailhead(近似)', lat: 33.3620, lon: 126.5300 }, end: { name: 'Hallasan Summit(近似)', lat: 33.3617, lon: 126.5331 } },
  { id: 'tw-yushan', region: '台湾', kind: 'trail', lang: 'zh', q: '玉山',
    start: { name: '塔塔加登山口(近似)', lat: 23.4780, lon: 120.9350 }, end: { name: '玉山主峰(近似)', lat: 23.4700, lon: 120.9355 } },
  // 东南亚 / 南亚
  { id: 'np-ebc', region: '尼泊尔', kind: 'trail', lang: 'en', q: 'Namche Bazaar',
    start: { name: 'Lukla', lat: 27.6870, lon: 86.7310 }, end: { name: 'Namche Bazaar', lat: 27.8040, lon: 86.7140 } },
  { id: 'np-abc', region: '尼泊尔', kind: 'trail', lang: 'en', q: 'Annapurna Base Camp',
    start: { name: 'Chhomrong(近似)', lat: 28.1350, lon: 83.8580 }, end: { name: 'ABC(近似)', lat: 28.1390, lon: 83.7430 } },
  { id: 'id-ijen', region: '印尼', kind: 'trail', lang: 'en', q: 'Ijen',
    start: { name: 'Paltuding(近似)', lat: -8.1310, lon: 114.2310 }, end: { name: 'Kawah Ijen(近似)', lat: -8.0580, lon: 114.2420 } },
  // 欧洲
  { id: 'eu-tmb', region: '欧洲', kind: 'trail', lang: 'en', q: 'Mont Blanc',
    start: { name: 'Les Contamines', lat: 45.8086, lon: 6.7432 }, end: { name: 'Courmayeur', lat: 45.7956, lon: 6.9709 } },
  { id: 'eu-trecime', region: '欧洲', kind: 'trail', lang: 'en', q: 'Tre Cime di Lavaredo',
    start: { name: 'Rifugio Auronzo(近似)', lat: 46.6180, lon: 12.3030 }, end: { name: 'Tre Cime(近似)', lat: 46.6380, lon: 12.3130 } },
  { id: 'eu-snowdon', region: '英国', kind: 'trail', lang: 'en', q: 'Snowdon',
    start: { name: 'Pen-y-Pass', lat: 53.0680, lon: -4.0960 }, end: { name: 'Snowdon Summit(近似)', lat: 53.0685, lon: -4.0763 } },
  { id: 'eu-bennevis', region: '英国', kind: 'trail', lang: 'en', q: 'Ben Nevis',
    start: { name: 'Glen Nevis(近似)', lat: 56.8170, lon: -5.1060 }, end: { name: 'Ben Nevis Summit', lat: 56.7969, lon: -5.0037 } },
  { id: 'eu-zermatt', region: '欧洲', kind: 'trail', lang: 'en', q: 'Zermatt',
    start: { name: 'Zermatt', lat: 46.0207, lon: 7.7491 }, end: { name: 'Gornergrat(近似)', lat: 46.0915, lon: 7.7830 } },
  { id: 'eu-preikestolen', region: '欧洲', kind: 'trail', lang: 'en', q: 'Preikestolen',
    start: { name: 'Prekestolhytta', lat: 58.9836, lon: 6.1937 }, end: { name: 'Preikestolen', lat: 58.9864, lon: 6.1903 } },
  { id: 'eu-picoruivo', region: '欧洲', kind: 'trail', lang: 'en', q: 'Pico Ruivo',
    start: { name: 'Pico do Arieiro(近似)', lat: 32.7490, lon: -16.9210 }, end: { name: 'Pico Ruivo(近似)', lat: 32.7510, lon: -16.9100 } },
  // 北美
  { id: 'na-halfdome', region: '美国', kind: 'trail', lang: 'en', q: 'Half Dome',
    start: { name: 'Happy Isles(近似)', lat: 37.7290, lon: -119.5940 }, end: { name: 'Half Dome(近似)', lat: 37.7460, lon: -119.5330 } },
  { id: 'na-johnston', region: '加拿大', kind: 'trail', lang: 'en', q: 'Johnston Canyon',
    start: { name: 'Johnston Canyon Trailhead(近似)', lat: 51.2430, lon: -115.8530 }, end: { name: 'Upper Falls(近似)', lat: 51.2630, lon: -115.8550 } },
  { id: 'na-angels', region: '美国', kind: 'trail', lang: 'en', q: 'Angels Landing',
    start: { name: 'The Grotto(近似)', lat: 37.2000, lon: -112.9860 }, end: { name: 'Angels Landing(近似)', lat: 37.2130, lon: -112.9880 } },
  { id: 'na-centralpark', region: '美国', kind: 'city', lang: 'en', q: 'Central Park',
    start: { name: 'Columbus Circle', lat: 40.7678, lon: -73.9718 }, end: { name: 'Met Museum(近似)', lat: 40.7794, lon: -73.9632 } },
  { id: 'na-sf', region: '美国', kind: 'city', lang: 'en', q: 'Golden Gate Bridge',
    start: { name: 'Golden Gate Bridge(近似)', lat: 37.7983, lon: -122.4660 }, end: { name: 'Fisherman Wharf(近似)', lat: 37.8080, lon: -122.4160 } },
  // 南美
  { id: 'sa-torres', region: '南美', kind: 'trail', lang: 'en', q: 'Torres del Paine',
    start: { name: 'Hotel Las Torres(近似)', lat: -50.9820, lon: -72.9930 }, end: { name: 'Base Torres(近似)', lat: -50.9607, lon: -73.0110 } },
  { id: 'sa-inca', region: '南美', kind: 'trail', lang: 'en', q: 'Machu Picchu',
    start: { name: 'KM104(近似)', lat: -13.1650, lon: -72.5440 }, end: { name: 'Machu Picchu', lat: -13.1631, lon: -72.5450 } },
  { id: 'sa-fitzroy', region: '南美', kind: 'trail', lang: 'en', q: 'Fitz Roy',
    start: { name: 'El Chalten(近似)', lat: -49.3315, lon: -72.8863 }, end: { name: 'Laguna de los Tres(近似)', lat: -49.3310, lon: -72.9950 } },
  // 非洲 / 中亚中东
  { id: 'af-kili', region: '非洲', kind: 'trail', lang: 'en', q: 'Kilimanjaro',
    start: { name: 'Marangu Gate', lat: -3.1440, lon: 37.3170 }, end: { name: 'Mandara Hut(近似)', lat: -3.1560, lon: 37.3200 } },
  { id: 'af-toubkal', region: '非洲', kind: 'trail', lang: 'en', q: 'Toubkal',
    start: { name: 'Imlil(近似)', lat: 31.1360, lon: -7.9200 }, end: { name: 'Toubkal Summit(近似)', lat: 31.0600, lon: -7.9140 } },
  { id: 'me-cappadocia', region: '中东', kind: 'trail', lang: 'en', q: 'Goreme',
    start: { name: 'Goreme(近似)', lat: 38.6430, lon: 34.8280 }, end: { name: 'Love Valley(近似)', lat: 38.6370, lon: 34.8450 } },
  { id: 'ca-kazbegi', region: '中亚', kind: 'trail', lang: 'en', q: 'Kazbegi',
    start: { name: 'Stepantsminda(近似)', lat: 42.6580, lon: 44.6200 }, end: { name: 'Gergeti Trinity(近似)', lat: 42.6660, lon: 44.6180 } },
  // 大洋洲
  { id: 'oc-bondi', region: '大洋洲', kind: 'city', lang: 'en', q: 'Bondi Beach',
    start: { name: 'Bondi Beach', lat: -33.8908, lon: 151.2743 }, end: { name: 'Coogee Beach(近似)', lat: -33.9180, lon: 151.2720 } },
  { id: 'oc-milford', region: '大洋洲', kind: 'trail', lang: 'en', q: 'Milford Sound',
    start: { name: 'Glade House(近似)', lat: 44.8100, lon: 167.9060 }, end: { name: 'Milford Sound', lat: 44.6717, lon: 167.9250 } },
  // 城市
  { id: 'city-london', region: '城市', kind: 'city', lang: 'en', q: 'Trafalgar Square',
    start: { name: 'Trafalgar Square', lat: 51.5080, lon: -0.1281 }, end: { name: 'St Pauls(近似)', lat: 51.5138, lon: -0.0984 } },
  { id: 'city-seoul', region: '城市', kind: 'city', lang: 'en', q: 'Myeongdong',
    start: { name: 'Myeongdong(近似)', lat: 37.5637, lon: 126.9830 }, end: { name: 'Gyeongbokgung(近似)', lat: 37.5796, lon: 126.9770 } },
  { id: 'city-singapore', region: '城市', kind: 'city', lang: 'en', q: 'Marina Bay Sands',
    start: { name: 'Marina Bay Sands(近似)', lat: 1.2834, lon: 103.8607 }, end: { name: 'Gardens by the Bay(近似)', lat: 1.2816, lon: 103.8636 } },
];

const SAMPLE_SETS = { phase0: SAMPLES, global: GLOBAL_SAMPLES };
const ACTIVE_SAMPLES = SAMPLE_SETS[SAMPLE_SET] ?? SAMPLES;

/* ----------------------------- 工具 ----------------------------- */
const R = 6371000;
const rad = (d) => (d * Math.PI) / 180;
function haversineMeters(a, b) {
  const dLat = rad(b.lat - a.lat), dLon = rad(b.lon - a.lon);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}
function sumLen(t) { let s = 0; for (let i = 1; i < t.length; i++) s += haversineMeters(t[i - 1], t[i]); return s; }

function roadShareOf(trackMessages) {
  if (!trackMessages?.length) return null;
  const header = trackMessages[0] || [];
  const iDist = header.indexOf('Distance');
  const iTags = header.indexOf('WayTags');
  if (iDist < 0 || iTags < 0) return null;
  const surfaces = {};
  for (const row of trackMessages.slice(1)) {
    const d = Number(row[iDist]) || 0;
    const hw = ((row[iTags] || '').match(/highway=([^|]+)/) || [])[1] || 'unknown';
    surfaces[hw] = (surfaces[hw] || 0) + d;
  }
  const total = Object.values(surfaces).reduce((a, b) => a + b, 0) || 1;
  const road = ['trunk', 'primary', 'secondary', 'tertiary', 'residential', 'unclassified', 'service']
    .reduce((a, k) => a + (surfaces[k] || 0), 0);
  return +((road / total) * 100).toFixed(1);
}

async function timedFetch(url, init = {}, timeoutMs = 45000) {
  const t0 = Date.now();
  const res = await fetch(url, { ...init, signal: AbortSignal.timeout(timeoutMs) });
  const latencyMs = Date.now() - t0;
  return { res, latencyMs };
}

/* ----------------------------- Phase: BRouter 预判（无 key） ----------------------------- */
async function phaseBrouter(samples) {
  const out = [];
  for (const s of samples) {
    const straight = haversineMeters(s.start, s.end);
    try {
      const lonlats = `${s.start.lon.toFixed(6)},${s.start.lat.toFixed(6)}%7C${s.end.lon.toFixed(6)},${s.end.lat.toFixed(6)}`;
      const url = `${BROUTER}?lonlats=${lonlats}&profile=trekking&alternativeidx=0&format=geojson`;
      const { res, latencyMs } = await timedFetch(url, { headers: { 'user-agent': 'focustrail-route-spike/1.0' } }, 45000);
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const json = await res.json();
      const f = json.features?.[0];
      if (!f) throw new Error('无轨迹');
      const coords = f.geometry.coordinates.map(([lon, lat]) => ({ lat, lon }));
      const distKm = +(sumLen(coords) / 1000).toFixed(1);
      const roadPct = roadShareOf(f.properties?.messages);
      const detourRatio = straight > 0 ? +(distKm / ((straight / 1000) || 0.001)).toFixed(2) : null;
      out.push({ phase: 'brouter', id: s.id, region: s.region, kind: s.kind, ok: true,
        latencyMs, distKm, straightKm: +(straight / 1000).toFixed(1), detourRatio, roadPct,
        note: roadPct != null && roadPct > 50 ? '城市道路为主' : '' });
    } catch (e) {
      out.push({ phase: 'brouter', id: s.id, region: s.region, kind: s.kind, ok: false,
        latencyMs: null, error: String(e?.message || e).slice(0, 120) });
    }
    await new Promise((r) => setTimeout(r, 700));
  }
  return out;
}

/* ----------------------------- Phase: OSM route=hiking（无 key） ----------------------------- */
async function overpassQuery(query) {
  let lastErr;
  for (const ep of OVERPASS_EPS) {
    try {
      const { res } = await timedFetch(ep, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'user-agent': 'focustrail-route-spike/1.0' },
        body: 'data=' + encodeURIComponent(query),
      }, 60000);
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      return await res.json();
    } catch (e) { lastErr = e; }
  }
  throw lastErr ?? new Error('Overpass 全部失败');
}

async function phaseOsm(samples) {
  const out = [];
  for (const s of samples.filter((x) => x.kind === 'trail')) {
    const pad = 0.02;
    const lats = [s.start.lat, s.end.lat], lngs = [s.start.lon, s.end.lon];
    const bbox = `${Math.min(...lats) - pad},${Math.min(...lngs) - pad},${Math.max(...lats) + pad},${Math.max(...lngs) + pad}`;
    try {
      const data = await overpassQuery(`[out:json][timeout:60];(way["highway"~"^(path|track|footway|steps)$"](${bbox});relation["route"="hiking"](${bbox}););out count;`);
      const tags = data.elements?.find((e) => e.type === 'count')?.tags ?? {};
      const trailWays = Number(tags.ways) || 0;
      const hikingRels = Number(tags.relations) || 0;
      out.push({ phase: 'osm', id: s.id, region: s.region, ok: true,
        trailWays: Number(trailWays) || 0, hikingRelations: Number(hikingRels) || 0,
        verdict: (Number(trailWays) || 0) > 5 ? 'OSM 有步道网' : 'OSM 步道稀疏/缺失' });
    } catch (e) {
      out.push({ phase: 'osm', id: s.id, region: s.region, ok: false, error: String(e?.message || e).slice(0, 120) });
    }
    await new Promise((r) => setTimeout(r, 1000));
  }
  return out;
}

/* ----------------------------- Phase: ORS（需 key） ----------------------------- */
function mapOrsError(status, text) {
  if (status === 429) return 'rate_limited';
  if (status === 403) return 'quota_exhausted';
  if (text.includes('2010') || text.includes('Could not find routable point')) return 'no_walkable_network';
  if (text.includes('2004')) return 'route_too_long';
  if (text.includes('2009') || text.includes('2003')) return 'no_path';
  return `http_${status}`;
}

async function orsDirections(profile, start, end, key) {
  const body = {
    coordinates: [[start.lon, start.lat], [end.lon, end.lat]],
    instructions: true,
    elevation: true,
    extra_info: ['waytype', 'surface', 'traildifficulty', 'steepness'],
    options: { avoid_features: ['ferries'] },
  };
  const { res, latencyMs } = await timedFetch(`${ORS_BASE}/${profile}/geojson`, {
    method: 'POST',
    headers: { Authorization: key, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  }, 30000);
  const text = await res.text();
  if (!res.ok) throw Object.assign(new Error(mapOrsError(res.status, text)), { code: mapOrsError(res.status, text), latencyMs });
  const json = JSON.parse(text);
  const f = json.features?.[0];
  if (!f) throw Object.assign(new Error('no_path'), { code: 'no_path', latencyMs });
  const props = f.properties ?? {};
  // 实测（2026-12-21）：响应 extras key 为 waytype（非 waytypes）；ascent/descent 在 properties 顶层
  const waytypes = props.extras?.waytype?.summary ?? [];
  const totalM = waytypes.reduce((a, b) => a + (b.distance ?? 0), 0) || 1;
  const urbanM = waytypes.filter((w) => [1, 2, 3].includes(w.value)).reduce((a, b) => a + (b.distance ?? 0), 0);
  const trailM = waytypes.filter((w) => [4, 5, 7, 8].includes(w.value)).reduce((a, b) => a + (b.distance ?? 0), 0);
  const diffM = (props.extras?.traildifficulty?.summary ?? []).filter((w) => w.value > 0).reduce((a, b) => a + (b.distance ?? 0), 0);
  return {
    latencyMs,
    profile,
    distanceMeters: Math.round(props.summary?.distance ?? 0),
    ascentMeters: Math.round(props.ascent ?? 0),
    descentMeters: Math.round(props.descent ?? 0),
    urbanShare: +((urbanM / totalM) * 100).toFixed(1),
    trailShare: +((trailM / totalM) * 100).toFixed(1),
    diffPct: +((diffM / totalM) * 100).toFixed(1),
    points: f.geometry.coordinates.length,
    firstEle: f.geometry.coordinates[0]?.[2],
  };
}

async function peliasGeocode(q, lang, focus, key) {
  let url = `${PELIAS_BASE}/search?text=${encodeURIComponent(q)}&lang=${lang}&size=1`;
  if (focus) url += `&focus.point.lat=${focus.lat}&focus.point.lon=${focus.lon}`;
  const { res } = await timedFetch(url, { headers: { Authorization: key } }, 20000);
  const text = await res.text();
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  const feats = JSON.parse(text).features ?? [];
  const f = feats[0];
  return f ? { lat: f.geometry.coordinates[1], lon: f.geometry.coordinates[0], label: f.properties?.label ?? '' } : null;
}

async function phaseOrs(samples, key) {
  const out = [];
  for (const s of samples) {
    const row = { phase: 'ors', id: s.id, region: s.region, kind: s.kind };
    try {
      let plan;
      try {
        plan = await orsDirections('foot-hiking', s.start, s.end, key);
        row.selectedProfile = 'foot-hiking';
        row.secondCall = false;
      } catch (hikingErr) {
        row.hikingError = hikingErr.code ?? String(hikingErr.message).slice(0, 60);
        row.hikingLatencyMs = hikingErr.latencyMs ?? null;
        if (hikingErr.code === 'no_walkable_network' || hikingErr.code === 'no_path') {
          plan = await orsDirections('foot-walking', s.start, s.end, key);
          row.selectedProfile = 'foot-walking';
          row.secondCall = true;
        } else {
          throw hikingErr;
        }
      }
      out.push({ ...row, ok: true, ...plan });
    } catch (e) {
      // 双 profile 失败：若是吸附失败，用 Pelias 反查权威坐标重试一次，区分「坐标不准」与「路网缺失」
      if (e?.code === 'no_walkable_network') {
        try {
          const fix = await peliasGeocode(s.q ?? s.end.name, s.lang ?? 'en', { lat: s.start.lat, lon: s.start.lon }, key);
          if (fix) {
            await new Promise((r) => setTimeout(r, 1600));
            const retry = await orsDirections('foot-hiking', { lat: s.start.lat, lon: s.start.lon }, { lat: fix.lat, lon: fix.lon }, key);
            out.push({ ...row, ok: true, ...retry, geoRetried: true, geoLabel: fix.label });
            await new Promise((r) => setTimeout(r, 1600));
            continue;
          }
        } catch {
          // 重试也失败，按原始失败记录
        }
      }
      out.push({ ...row, ok: false, error: String(e?.code ?? e?.message ?? e).slice(0, 80), latencyMs: e?.latencyMs ?? null });
    }
    // 保持 ORS 免费档 40 次/分以下
    await new Promise((r) => setTimeout(r, 1700));
  }
  return out;
}

/* ----------------------------- Phase: 边界错误码（需 key） ----------------------------- */
async function phaseBoundary(key) {
  const out = [];
  for (const b of BOUNDARY) {
    const row = { phase: 'boundary', id: b.id, desc: b.desc, expect: b.expect };
    try {
      const plan = await orsDirections('foot-hiking', b.start, b.end, key);
      out.push({ ...row, ok: true, distanceMeters: plan.distanceMeters, note: '上游成功返回（需人工判断是否含轮渡/直线兜底）' });
    } catch (e) {
      out.push({ ...row, ok: false, code: e?.code ?? String(e?.message).slice(0, 60), latencyMs: e?.latencyMs ?? null });
    }
    await new Promise((r) => setTimeout(r, 400));
  }
  return out;
}

/* ----------------------------- Phase: Pelias 地名搜索（需 key） ----------------------------- */
async function phasePelias(samples, key) {
  const out = [];
  for (const s of samples.filter((x) => ['trail', 'city'].includes(x.kind)).slice(0, 10)) {
    const row = { phase: 'pelias', id: s.id, region: s.region, q: s.q };
    try {
      const url = `${PELIAS_BASE}/search?text=${encodeURIComponent(s.q)}&lang=${s.lang}&size=6`;
      const { res, latencyMs } = await timedFetch(url, { headers: { Authorization: key } }, 20000);
      const text = await res.text();
      if (!res.ok) throw new Error(`HTTP ${res.status}: ${text.slice(0, 80)}`);
      const json = JSON.parse(text);
      const feats = json.features ?? [];
      const first = feats[0]?.properties ?? {};
      row.ok = feats.length > 0;
      row.latencyMs = latencyMs;
      row.results = feats.length;
      row.firstName = first.name ?? '';
      row.firstLabel = first.label ?? '';
      row.firstCountry = (first.country_code ?? '').toUpperCase();
    } catch (e) {
      row.ok = false;
      row.error = String(e?.message || e).slice(0, 120);
    }
    await new Promise((r) => setTimeout(r, 300));
    out.push(row); // 修复：此前漏 push 导致 pelias 阶段零行
  }
  return out;
}

/* ----------------------------- 主流程 ----------------------------- */
async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const results = { generatedAt: new Date().toISOString(), net, hasKey, set: SAMPLE_SET, phases: PHASES, rows: [] };
  const trailCity = ACTIVE_SAMPLES;

  if (PHASES.includes('brouter')) {
    console.error(`[brouter] BRouter 无 key 预判（${net}/${SAMPLE_SET}）…`);
    results.rows.push(...(await phaseBrouter(trailCity)));
  }
  if (PHASES.includes('osm')) {
    console.error(`[osm] Overpass route=hiking/步道统计…`);
    results.rows.push(...(await phaseOsm(trailCity)));
  }
  if (PHASES.includes('ors')) {
    if (!hasKey) { console.error('[ors] 跳过：未设置 ORS_API_KEY'); }
    else {
      console.error(`[ors] ORS foot-hiking→foot-walking 自动切换实测（${net}/${SAMPLE_SET}）…`);
      results.rows.push(...(await phaseOrs(trailCity, process.env.ORS_API_KEY)));
    }
  }
  if (PHASES.includes('boundary')) {
    if (!hasKey) { console.error('[boundary] 跳过：未设置 ORS_API_KEY'); }
    else {
      console.error('[boundary] 边界错误码实测…');
      results.rows.push(...(await phaseBoundary(process.env.ORS_API_KEY)));
    }
  }
  if (PHASES.includes('pelias')) {
    if (!hasKey) { console.error('[pelias] 跳过：未设置 ORS_API_KEY'); }
    else {
      console.error('[pelias] 地名搜索实测…');
      results.rows.push(...(await phasePelias(trailCity, process.env.ORS_API_KEY)));
    }
  }

  fs.writeFileSync(path.join(OUT_DIR, RESULTS_FILE), JSON.stringify(results, null, 2));

  // CSV 摘要
  const csvPath = path.join(OUT_DIR, SAMPLE_SET === 'phase0' ? 'summary.csv' : `summary-${SAMPLE_SET}.csv`);
  const csv = results.rows.map((r) => {
    const keys = ['phase', 'id', 'region', 'kind', 'ok', 'latencyMs', 'distKm', 'straightKm', 'detourRatio', 'roadPct', 'selectedProfile', 'secondCall', 'distanceMeters', 'ascentMeters', 'urbanShare', 'trailShare', 'diffPct', 'points', 'hikingError', 'code', 'error', 'trailWays', 'hikingRelations', 'verdict', 'results', 'firstName', 'firstLabel', 'firstCountry', 'q', 'desc', 'expect', 'note'];
    return keys.map((k) => JSON.stringify(r[k] ?? '')).join(',');
  }).join('\n');
  fs.writeFileSync(csvPath, 'phase,id,region,kind,ok,latencyMs,distKm,straightKm,detourRatio,roadPct,selectedProfile,secondCall,distanceMeters,ascentMeters,urbanShare,trailShare,diffPct,points,hikingError,code,error,trailWays,hikingRelations,verdict,results,firstName,firstLabel,firstCountry,q,desc,expect,note\n' + csv + '\n');

  // 控制台表
  for (const phase of ['brouter', 'osm', 'ors', 'boundary', 'pelias']) {
    const rows = results.rows.filter((r) => r.phase === phase);
    if (!rows.length) continue;
    console.log(`\n=== ${phase}（${net}）===`);
    console.table(rows.map((r) => {
      const base = { id: r.id, region: r.region };
      if (phase === 'brouter') return { ...base, ok: r.ok, 'km': r.distKm, '直线km': r.straightKm, '绕行比': r.detourRatio, '公路%': r.roadPct, 'ms': r.latencyMs, '备注': r.note || r.error || '' };
      if (phase === 'osm') return { ...base, ok: r.ok, '步道way数': r.trailWays ?? '-', 'hiking关系': r.hikingRelations ?? '-', '判定': r.verdict ?? r.error ?? '' };
      if (phase === 'ors') return { ...base, ok: r.ok, 'profile': r.selectedProfile ?? '-', '第二次调用': r.secondCall ?? '-', 'km': r.distanceMeters != null ? +(r.distanceMeters / 1000).toFixed(1) : '-', '爬升m': r.ascentMeters ?? '-', '城市路%': r.urbanShare ?? '-', '步道%': r.trailShare ?? '-', '难度%': r.diffPct ?? '-', 'ms': r.latencyMs ?? '-', '失败': r.hikingError ?? r.error ?? '' };
      if (phase === 'boundary') return { ...base, 期望: r.expect, '结果': r.ok ? `成功(${r.distanceMeters}m)` : r.code ?? r.error, 'ms': r.latencyMs ?? '-' };
      if (phase === 'pelias') return { ...base, ok: r.ok, '结果数': r.results ?? '-', '首名': r.firstName ?? r.error ?? '-', '首标签': r.firstLabel ?? '-', 'ms': r.latencyMs ?? '-' };
      return base;
    }));
  }
  console.log(`\n结果已写入 ${path.join(OUT_DIR, RESULTS_FILE)} 与 summary.csv`);
}

main().catch((e) => {
  console.error('route-spike 未捕获错误：', e);
  process.exit(1);
});
