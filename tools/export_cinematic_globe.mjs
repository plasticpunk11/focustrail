#!/usr/bin/env node
/**
 * B0 视觉真源导出（路线 A · Flutter 原生分层保真）
 *
 * 从参考项目 styles.ts / App.tsx / GlobeViewport.tsx 直接读取并导出：
 *   - MOOD_PRESETS.cinematic 与 GLOBE_STYLES.ne2 全量色值/参数
 *   - 默认相机、太阳、图层与自动旋转态
 *   - 6 条极光帘幕与行星环/尘粒参数
 * 并核对文档 docs/explore-cinematic-globe-migration-plan.md 中抄录的关键数值。
 *
 * 用法：
 *   node tools/export_cinematic_globe.mjs [--src <参考项目根目录>]
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DEFAULT_REF = 'D:\\BaiduNetdiskDownload\\星图地球-·-minimalist-3d-globe';

const args = process.argv.slice(2);
const srcIdx = args.indexOf('--src');
const refRoot = srcIdx >= 0 ? path.resolve(args[srcIdx + 1]) : DEFAULT_REF;

function read(rel) {
  const p = path.join(refRoot, rel);
  if (!fs.existsSync(p)) throw new Error(`参考源文件不存在: ${p}`);
  return fs.readFileSync(p, 'utf8');
}

const stylesSrc = read('src/globe/styles.ts');
const appSrc = read('src/App.tsx');
const viewportSrc = read('src/components/GlobeViewport.tsx');
const shadersSrc = read('src/globe/shaders.ts');

// styles.ts 无 import，可直接 TS→ESM 转译后动态导入，避免手抄色值漂移
const requireFromRef = createRequire(path.join(refRoot, 'package.json'));
let esbuild;
try {
  esbuild = requireFromRef('esbuild');
} catch {
  throw new Error(`无法从参考项目加载 esbuild（需先安装依赖）：${refRoot}`);
}
const { code } = await esbuild.transform(stylesSrc, { loader: 'ts', format: 'esm' });
const stylesMod = await import(`data:text/javascript;base64,${Buffer.from(code).toString('base64')}`);

const mood = stylesMod.MOOD_PRESETS.cinematic;
const style = stylesMod.GLOBE_STYLES.ne2;
const tuning = stylesMod.DEFAULT_VISUAL_TUNING;
const presets = Object.fromEntries(
  stylesMod.CAMERA_PRESETS
    .filter((p) => ['global', 'aurora', 'ringHorizon'].includes(p.id))
    .map((p) => [p.id, p])
);

// 从源码解析关键参数（不手抄）
function matchOne(re, src, label) {
  const m = src.match(re);
  if (!m) throw new Error(`未能从源码解析 ${label}`);
  return m;
}
const cam = {
  fov: Number(matchOne(/new THREE\.PerspectiveCamera\((\d+)/, viewportSrc, 'FOV')[1]),
  lat: Number(matchOne(/const DEFAULT_LAT = ([\d.-]+);/, viewportSrc, 'DEFAULT_LAT')[1]),
  lon: Number(matchOne(/const DEFAULT_LON = ([\d.-]+);/, viewportSrc, 'DEFAULT_LON')[1]),
  distance: Number(matchOne(/const DEFAULT_CAM_DISTANCE = ([\d.-]+);/, viewportSrc, 'DEFAULT_CAM_DISTANCE')[1]),
  minDistance: Number(matchOne(/const MIN_CAM_DISTANCE = ([\d.-]+);/, viewportSrc, 'MIN_CAM_DISTANCE')[1]),
  maxDistance: Number(matchOne(/const MAX_CAM_DISTANCE = ([\d.-]+);/, viewportSrc, 'MAX_CAM_DISTANCE')[1]),
};
const sun = {
  angle: Number(matchOne(/^\s*sunAngle: ([\d.-]+),/m, appSrc, 'sunAngle')[1]),
  lat: Number(matchOne(/^\s*sunLat: ([\d.-]+),/m, appSrc, 'sunLat')[1]),
  realtime: matchOne(/^\s*realtimeSun: (true|false),/m, appSrc, 'realtimeSun')[1] === 'true',
};
const layersSrc = matchOne(/const DEFAULT_PREFS: SavedPrefs = \{([\s\S]*?)\n\};/m, appSrc, 'DEFAULT_PREFS')[1];
const layers = Object.fromEntries(
  [...layersSrc.matchAll(/^\s*(aurora|clouds|orbits|refLabels|roads): (true|false),/gm)]
    .map((m) => [m[1], m[2] === 'true'])
);
const autoRotate = matchOne(/const \[autoRotate, setAutoRotate\] = useState\((true|false)\)/, appSrc, 'autoRotate')[1] === 'true';

const auroraTilt = matchOne(/auroraTiltGroup\.rotation\.set\(([^)]+)\)/, viewportSrc, 'auroraTiltGroup.rotation')[1]
  .split(',').map((s) => Number(s.trim()));
const auroraBlock = matchOne(/const auroraConfigs = \[([\s\S]*?)\];/, viewportSrc, 'auroraConfigs')[1];
const curtains = [...auroraBlock.matchAll(/\{ lat: ([\d.-]+), height: ([\d.-]+), wave: ([\d.-]+), seed: ([\d.-]+) \}/g)]
  .map((m) => ({ lat: Number(m[1]), height: Number(m[2]), wave: Number(m[3]), seed: Number(m[4]) }));
const orbitTilt = matchOne(/orbitGroup\.rotation\.set\(([^)]+)\)/, viewportSrc, 'orbitGroup.rotation')[1]
  .split(',').map((s) => Number(s.trim()));
const ring = {
  orbitGroupRotation: orbitTilt,
  innerRadius: Number(matchOne(/createPlanetaryRingBelt\(([\d.]+), ([\d.]+)/, viewportSrc, 'ring radii')[1]),
  outerRadius: Number(matchOne(/createPlanetaryRingBelt\(([\d.]+), ([\d.]+)/, viewportSrc, 'ring radii')[2]),
  dust: {
    innerRadius: Number(matchOne(/createKeplerianDustBelt\([^,]+, [^,]+, ([\d.]+), ([\d.]+), (\d+)/, viewportSrc, 'dust belt')[1]),
    outerRadius: Number(matchOne(/createKeplerianDustBelt\([^,]+, [^,]+, ([\d.]+), ([\d.]+), (\d+)/, viewportSrc, 'dust belt')[2]),
    count: Number(matchOne(/createKeplerianDustBelt\([^,]+, [^,]+, ([\d.]+), ([\d.]+), (\d+)/, viewportSrc, 'dust belt')[3]),
    seed: Number(matchOne(/let s = (\d+);/, matchOne(/export function createKeplerianDustBelt[\s\S]*?\n\}/, shadersSrc, 'createKeplerianDustBelt block')[0], 'dust seed')[1]),
  },
};
const starfieldBlock = matchOne(/export function createStarfield[\s\S]*?\n\}/, shadersSrc, 'createStarfield block')[0];
const starSeed = Number(matchOne(/let s = (\d+);/, starfieldBlock, 'star seed')[1]);
const starCount = Number(matchOne(/createStarfield\((\d+)\)/, viewportSrc, 'star count')[1]);

const tokens = {
  _meta: {
    generatedBy: 'tools/export_cinematic_globe.mjs',
    referenceRoot: refRoot,
    sources: ['src/globe/styles.ts', 'src/App.tsx', 'src/components/GlobeViewport.tsx', 'src/globe/shaders.ts'],
    lockedState: 'cinematic + fusion, NE2 瓦片与 NASA 纹理加载完成态',
  },
  mood,
  style,
  defaultVisualTuning: tuning,
  defaultState: {
    styleId: 'ne2',
    moodId: 'cinematic',
    lightingMode: 'fusion',
    layers,
    labelMode: matchOne(/labelMode: '(\w+)'/m, appSrc, 'labelMode')[1],
    sun,
    autoRotate,
  },
  camera: cam,
  cameraPresets: presets,
  aurora: {
    tiltGroupRotation: auroraTilt,
    baseRadius: 1.018,
    segments: 224,
    heightSegs: 18,
    curtains,
  },
  ring,
  starfield: { count: starCount, seed: starSeed },
};

// 与计划文档 §2.1 / §2.3 / §5.3 核对
const expected = {
  'camera.fov': [40, cam.fov],
  'camera.lat': [26, cam.lat],
  'camera.lon': [74, cam.lon],
  'camera.distance': [3.68, cam.distance],
  'sun.angle': [34, sun.angle],
  'sun.lat': [16, sun.lat],
  'mood.spaceBg': ['#040811', mood.spaceBg],
  'mood.atmosphereInner': ['#63d6ff', mood.atmosphereInner],
  'mood.atmosphereOuter': ['#2d7cd6', mood.atmosphereOuter],
  'mood.auroraColorEdge': ['#9e54ff', mood.auroraColorEdge],
  'mood.auroraColorLow': ['#23f0ad', mood.auroraColorLow],
  'mood.auroraColorMid': ['#2dc8ff', mood.auroraColorMid],
  'mood.auroraColorHigh': ['#e04878', mood.auroraColorHigh],
  'mood.cityLightWarm': ['#f09a40', mood.cityLightWarm],
  'mood.twilightWarm': ['#f29248', mood.twilightWarm],
  'mood.twilightRose': ['#c85b74', mood.twilightRose],
  'mood.twilightColor': ['#2c4c9e', mood.twilightColor],
  'mood.ringInnerColor': ['#9ab0c4', mood.ringInnerColor],
  'mood.ringOuterColor': ['#768ea6', mood.ringOuterColor],
  'mood.ringDustColor': ['#c9d7e6', mood.ringDustColor],
  'mood.ringAccentColor': ['#e8dcc8', mood.ringAccentColor],
  'mood.bloomStrengthDay': [0.08, mood.bloomStrengthDay],
  'mood.bloomStrengthFusion': [0.17, mood.bloomStrengthFusion],
  'mood.bloomStrengthNight': [0.18, mood.bloomStrengthNight],
  'mood.vignetteDarkness': [0.18, mood.vignetteDarkness],
  'aurora.tiltGroupRotation': ['0.09,0,0.2', auroraTilt.join(',')],
  'aurora.curtains.length': [6, curtains.length],
  'ring.orbitGroupRotation': ['0.26,0.14,-0.34', orbitTilt.join(',')],
  'ring.innerRadius': [1.24, ring.innerRadius],
  'ring.outerRadius': [1.62, ring.outerRadius],
  'ring.dust.count': [720, ring.dust.count],
  'ring.dust.seed': [419931, ring.dust.seed],
  'starfield.count': [4200, starCount],
  'starfield.seed': [88123, starSeed],
};
const mismatches = Object.entries(expected).filter(([, [want, got]]) => String(want) !== String(got));

const outPath = path.join(REPO_ROOT, 'focustrail_flutter/assets/globe/cinematic_tokens.json');
fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, `${JSON.stringify(tokens, null, 2)}\n`, 'utf8');
console.log(`导出: ${outPath}`);
console.log(`核对: ${Object.keys(expected).length - mismatches.length}/${Object.keys(expected).length} 项一致`);
if (mismatches.length) {
  console.error('不一致项:', JSON.stringify(mismatches, null, 2));
  process.exitCode = 1;
}

// 同步生成 Dart 常量，避免运行时解析 JSON 或手抄色值
const cap = (s) => s.charAt(0).toUpperCase() + s.slice(1);
const dart = [
  '// GENERATED by tools/export_cinematic_globe.mjs — 不要手工编辑',
  "import 'dart:ui' show Color;",
  '',
  'class CinematicGlobeTokens {',
  '  const CinematicGlobeTokens._();',
  '',
  "  static Color hexColor(String hex) => Color(int.parse('FF${hex.substring(1)}', radix: 16));",
  '',
  '  // MOOD_PRESETS.cinematic (styles.ts:89-139)',
];
for (const [k, v] of Object.entries(mood)) {
  if (typeof v === 'string') {
    const ignore = /[\u4e00-\u9fff]/.test(v) ? ' // i18n-ignore' : '';
    dart.push(`  static const String mood${cap(k)} = '${v}';${ignore}`);
  } else if (typeof v === 'number') dart.push(`  static const double mood${cap(k)} = ${v};`);
}
dart.push('', '  // GLOBE_STYLES.ne2 色值与光照参数');
for (const [k, v] of Object.entries(style)) {
  if (typeof v === 'string' && v.startsWith('#')) dart.push(`  static const String style${cap(k)} = '${v}';`);
  else if (typeof v === 'number') dart.push(`  static const double style${cap(k)} = ${v};`);
}
dart.push('', '  // tileLayer.ts:232-243 NE2 tile overrides');
dart.push(`  static const double tileSat = 1.55;`);
dart.push(`  static const double tileContrast = 1.55;`);
dart.push(`  static const double tileBrightness = 0.88;`);
dart.push(`  static const double tilePivot = 0.78;`);
dart.push(`  static const String seaDeep = '#4aa8d1';`);
dart.push(`  static const String seaMid = '#69c2e0';`);
dart.push(`  static const String seaShelf = '#e3f5f7';`);
dart.push('', '  // 默认相机、太阳与图层态 (App.tsx:62-78, GlobeViewport.tsx:96-100, 376)');
dart.push(`  static const double cameraFov = ${cam.fov};`);
dart.push(`  static const double cameraLat = ${cam.lat};`);
dart.push(`  static const double cameraLon = ${cam.lon};`);
dart.push(`  static const double cameraDistance = ${cam.distance};`);
dart.push(`  static const double minCameraDistance = ${cam.minDistance};`);
dart.push(`  static const double maxCameraDistance = ${cam.maxDistance};`);
dart.push(`  static const double sunAngle = ${sun.angle};`);
dart.push(`  static const double sunLat = ${sun.lat};`);
dart.push(`  static const bool autoRotate = ${autoRotate};`);
dart.push('', '  // 6 条极光帘幕 (GlobeViewport.tsx:557-564)');
for (let i = 0; i < curtains.length; i++) {
  const c = curtains[i];
  dart.push(`  static const List<double> auroraCurtain${i + 1} = [${c.lat}, ${c.height}, ${c.wave}, ${c.seed}];`);
}
dart.push(`  static const List<double> auroraTiltRotation = [${auroraTilt.join(', ')}];`);
dart.push(`  static const List<double> ringRotation = [${orbitTilt.join(', ')}];`);
dart.push(`  static const double ringInnerRadius = ${ring.innerRadius};`);
dart.push(`  static const double ringOuterRadius = ${ring.outerRadius};`);
dart.push(`  static const int dustCount = ${ring.dust.count};`);
dart.push(`  static const int dustSeed = ${ring.dust.seed};`);
dart.push(`  static const int starCount = ${starCount};`);
dart.push(`  static const int starSeed = ${starSeed};`);
dart.push('}');
const dartPath = path.join(REPO_ROOT, 'focustrail_flutter/lib/features/explore/globe/cinematic_tokens.dart');
fs.mkdirSync(path.dirname(dartPath), { recursive: true });
fs.writeFileSync(dartPath, `${dart.join('\n')}\n`, 'utf8');
const sdkRoot = process.env.FOCUSTRAIL_FLUTTER_SDK || 'D:\\flutter-3.47.9';
const dartExe = path.join(sdkRoot, 'bin/cache/dart-sdk/bin/dart.exe');
if (fs.existsSync(dartExe)) {
  execFileSync(dartExe, ['format', dartPath], { stdio: 'ignore' });
}
console.log(`导出: ${dartPath}`);
