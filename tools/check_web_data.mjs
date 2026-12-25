// 对比 Flutter 真源（focustrail_flutter/assets/data）与 web/lib/data 的跨端数据。
// 检查 routes / trail_landmarks / narrative_segments；有差异时输出摘要并 exit 1。
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const flutterDataDir = path.join(root, 'focustrail_flutter', 'assets', 'data');
const webDataDir = path.join(root, 'web', 'lib', 'data');

const errors = [];

function readJson(dir, name) {
  const file = path.join(dir, name);
  if (!fs.existsSync(file)) {
    errors.push(`缺少文件：${path.relative(root, file)}`);
    return null;
  }
  try {
    return JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch (error) {
    errors.push(`JSON 解析失败：${path.relative(root, file)}：${error.message}`);
    return null;
  }
}

function sameJson(a, b) {
  return JSON.stringify(a) === JSON.stringify(b);
}

function diffRoutes(flutterRoutes, webRoutes) {
  if (!Array.isArray(flutterRoutes) || !Array.isArray(webRoutes)) {
    errors.push('routes.json 结构不是数组');
    return;
  }
  if (flutterRoutes.length !== webRoutes.length) {
    errors.push(
      `routes.json 路线数量不一致：Flutter ${flutterRoutes.length} vs web ${webRoutes.length}`,
    );
  }
  const flutterMap = new Map(flutterRoutes.map((route) => [route.id, route]));
  const webMap = new Map(webRoutes.map((route) => [route.id, route]));
  for (const id of flutterMap.keys()) {
    if (!webMap.has(id)) errors.push(`routes.json：web 缺少路线 ${id}`);
  }
  for (const id of webMap.keys()) {
    if (!flutterMap.has(id)) errors.push(`routes.json：web 多出路线 ${id}`);
  }
  for (const [id, flutterRoute] of flutterMap) {
    const webRoute = webMap.get(id);
    if (!webRoute) continue;
    const keys = new Set([...Object.keys(flutterRoute), ...Object.keys(webRoute)]);
    const fields = [];
    for (const key of keys) {
      if (!sameJson(flutterRoute[key], webRoute[key])) fields.push(key);
    }
    if (fields.length > 0) {
      errors.push(`routes.json：${id} 字段不一致（${fields.join(', ')}）`);
    }
  }
  const flutterOrder = flutterRoutes.map((route) => route.id).join(',');
  const webOrder = webRoutes.map((route) => route.id).join(',');
  if (flutterOrder !== webOrder) errors.push('routes.json：路线顺序不一致');
}

function diffLandmarks(flutterDoc, webDoc) {
  if (!flutterDoc || !webDoc) return;
  for (const key of ['landmarks', 'regionPresets']) {
    const flutterList = flutterDoc[key] || [];
    const webList = webDoc[key] || [];
    if (flutterList.length !== webList.length) {
      errors.push(
        `trail_landmarks.json：${key} 数量不一致（Flutter ${flutterList.length} vs web ${webList.length}）`,
      );
    }
    const flutterMap = new Map(flutterList.map((item) => [item.id, item]));
    const webMap = new Map(webList.map((item) => [item.id, item]));
    for (const id of flutterMap.keys()) {
      if (!webMap.has(id)) errors.push(`trail_landmarks.json：web 缺少 ${key} ${id}`);
    }
    for (const id of webMap.keys()) {
      if (!flutterMap.has(id)) errors.push(`trail_landmarks.json：web 多出 ${key} ${id}`);
    }
    for (const [id, flutterItem] of flutterMap) {
      const webItem = webMap.get(id);
      if (webItem && !sameJson(flutterItem, webItem)) {
        errors.push(`trail_landmarks.json：${key} ${id} 不一致`);
      }
    }
    const flutterOrder = flutterList.map((item) => item.id).join(',');
    const webOrder = webList.map((item) => item.id).join(',');
    if (flutterOrder !== webOrder) errors.push(`trail_landmarks.json：${key} 顺序不一致`);
  }
  const flutterLabels = flutterDoc.routeShortPlaceLabels || {};
  const webLabels = webDoc.routeShortPlaceLabels || {};
  for (const key of Object.keys(flutterLabels)) {
    if (!(key in webLabels)) errors.push(`trail_landmarks.json：routeShortPlaceLabels 缺少 ${key}`);
  }
  for (const key of Object.keys(webLabels)) {
    if (!(key in flutterLabels)) errors.push(`trail_landmarks.json：routeShortPlaceLabels 多出 ${key}`);
  }
  for (const key of Object.keys(flutterLabels)) {
    if (key in webLabels && flutterLabels[key] !== webLabels[key]) {
      errors.push(`trail_landmarks.json：routeShortPlaceLabels.${key} 不一致`);
    }
  }
}

function diffNarrative(flutterDoc, webDoc) {
  if (!flutterDoc || !webDoc) return;
  const flutterNarratives = flutterDoc.narratives || {};
  const webNarratives = webDoc.narratives || {};
  for (const id of Object.keys(flutterNarratives)) {
    if (!(id in webNarratives)) errors.push(`narrative_segments.json：web 缺少叙事 ${id}`);
  }
  for (const id of Object.keys(webNarratives)) {
    if (!(id in flutterNarratives)) errors.push(`narrative_segments.json：web 多出叙事 ${id}`);
  }
  for (const id of Object.keys(flutterNarratives)) {
    if (id in webNarratives && !sameJson(flutterNarratives[id], webNarratives[id])) {
      errors.push(`narrative_segments.json：${id} 叙事不一致`);
    }
  }
}

const flutterRoutes = readJson(flutterDataDir, 'routes.json');
const webRoutes = readJson(webDataDir, 'routes.json');
const flutterLandmarks = readJson(flutterDataDir, 'trail_landmarks.json');
const webLandmarks = readJson(webDataDir, 'trail_landmarks.json');
const flutterNarrative = readJson(flutterDataDir, 'narrative_segments.json');
const webNarrative = readJson(webDataDir, 'narrative_segments.json');

if (flutterRoutes && webRoutes) diffRoutes(flutterRoutes, webRoutes);
if (flutterLandmarks && webLandmarks) diffLandmarks(flutterLandmarks, webLandmarks);
if (flutterNarrative && webNarrative) diffNarrative(flutterNarrative, webNarrative);

if (errors.length > 0) {
  console.error(`[web-data] 发现 ${errors.length} 处差异：`);
  for (const message of errors) console.error(`  - ${message}`);
  process.exit(1);
}

const routeCount = Array.isArray(flutterRoutes) ? flutterRoutes.length : 0;
const landmarkCount = (flutterLandmarks?.landmarks || []).length;
const presetCount = (flutterLandmarks?.regionPresets || []).length;
const shortLabelCount = Object.keys(flutterLandmarks?.routeShortPlaceLabels || {}).length;
const narrativeCount = Object.keys(flutterNarrative?.narratives || {}).length;
console.log(
  `[web-data] 通过：routes ${routeCount} 条、landmarks ${landmarkCount} 个、presets ${presetCount} 个、shortPlaceLabels ${shortLabelCount} 条、narrative ${narrativeCount} 条一致`,
);
