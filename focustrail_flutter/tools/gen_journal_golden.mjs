// 旅记排版引擎黄金参照生成器（T2 对拍）。
// 用 web 工程自带的 typescript 把 wandernote 源 layoutEngine.ts/trips.ts 转译为 CJS，
// monkeypatch Math.random 为 mulberry32 同种子序列后跑全组合，输出 JSON 黄金参照。
// 产物：test/domain/fixtures/journal_layout_golden.json
// 运行：node tools/gen_journal_golden.mjs
import { createRequire } from 'node:module';
import { readFileSync, writeFileSync, mkdirSync, rmSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const here = dirname(fileURLToPath(import.meta.url));
const flutterRoot = join(here, '..');
const sourceRoot = 'D:/360Downloads/拾光手账-·-wandernote/src';
const tsLib = '<repo>/web/node_modules/typescript/lib/typescript.js';
const outFixture = join(flutterRoot, 'test/domain/fixtures/journal_layout_golden.json');

const ts = require(tsLib);

function transpile(rel) {
  const source = readFileSync(join(sourceRoot, rel), 'utf8');
  const { outputText } = ts.transpileModule(source, {
    compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 },
  });
  return outputText;
}

// 临时构建目录（trips/layoutEngine 的 require 相对路径打补丁后落盘）。
const buildDir = join(here, '.journal_golden_build');
if (existsSync(buildDir)) rmSync(buildDir, { recursive: true, force: true });
mkdirSync(buildDir, { recursive: true });

writeFileSync(join(buildDir, 'journal.cjs'), transpile('types/journal.ts'));
writeFileSync(
  join(buildDir, 'trips.cjs'),
  transpile('data/trips.ts')
    .replaceAll('require("../types/journal")', 'require("./journal.cjs")')
);
writeFileSync(
  join(buildDir, 'layout.cjs'),
  transpile('utils/layoutEngine.ts')
    .replaceAll('require("../data/trips")', 'require("./trips.cjs")')
    .replaceAll('require("../types/journal")', 'require("./journal.cjs")')
);

const { TRIP_PRESETS } = require('./.journal_golden_build/trips.cjs');
const layout = require('./.journal_golden_build/layout.cjs');

// 与 Dart 侧 Mulberry32 完全一致的 PRNG。
function mulberry32(seed) {
  let a = seed >>> 0;
  return function () {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t = (t ^ (t + Math.imul(t ^ (t >>> 7), t | 1))) >>> 0;
    const r = (t ^ (t >>> 14)) >>> 0;
    return r / 4294967296;
  };
}

// monkeypatch：每个 case 前调用。
function seedMathRandom(seed) {
  Math.random = mulberry32(seed);
}

// 剔除随机 id（JS toString(36) 无法在 Dart 复刻，对拍按约定忽略 id）。
function stripIds(el) {
  const copy = { ...el };
  delete copy.id;
  return copy;
}

const rawTemplateIds = [
  'route-guide', 'field-atlas', 'editorial-spread', 'minimal-gallery',
  'film-darkroom', 'vintage-postcard', 'polaroid-mosaic', 'quad-scrapbook',
  'timeline-notes', 'postcard-cutout',
];
const normalizedIds = [
  'route-guide', 'field-atlas', 'editorial-spread', 'minimal-gallery',
  'film-darkroom', 'vintage-postcard', 'polaroid-mosaic', 'quad-scrapbook',
  'timeline-notes',
];

const fixture = { trips: TRIP_PRESETS, layout: [], layoutRandom: [], themes: [], bags: [], compose: [], shuffles: [], next: [], papers: [], fonts: [] };

let seedCounter = 1000;
const nextSeed = () => ++seedCounter;

// A. 整页版式：3 trip × 10 rawId × 3 变体（含 postcard-cutout 归一化路径）。
for (const trip of TRIP_PRESETS) {
  for (const rawId of rawTemplateIds) {
    for (let v = 0; v < 3; v++) {
      const seed = nextSeed();
      seedMathRandom(seed);
      const elements = layout.generateLayoutElements(trip, rawId, false, v);
      fixture.layout.push({ tripId: trip.id, templateId: rawId, variant: v, seed, elements: elements.map(stripIds) });

      // A2. randomizeVariation=true 模式同组合（jitter/shift 链直接对拍）。
      const seed2 = nextSeed();
      seedMathRandom(seed2);
      const elements2 = layout.generateLayoutElements(trip, rawId, true, v);
      fixture.layoutRandom.push({ tripId: trip.id, templateId: rawId, variant: v, seed: seed2, elements: elements2.map(stripIds) });
    }
  }
}

// B. 变体主题查表。
for (const id of normalizedIds) {
  for (let v = 0; v < 3; v++) {
    const t = layout.getTemplateVariantTheme(id, v);
    fixture.themes.push({ templateId: id, variant: v, paperStyle: t.paperStyle, fontStyle: t.fontStyle, label: t.label });
  }
}

// C. 内容抽取：每 trip × 9 模板 + 空 elements 的 fallback header 分支。
for (const trip of TRIP_PRESETS) {
  for (const id of normalizedIds) {
    seedMathRandom(nextSeed());
    const els = layout.generateLayoutElements(trip, id, false, 0);
    seedMathRandom(nextSeed());
    const bag = layout.extractContentFromElements(els, trip);
    fixture.bags.push({
      seed: 0,
      input: els.map(stripIds),
      bag: {
        header: stripIds(bag.header),
        map: bag.map ? stripIds(bag.map) : null,
        photos: bag.photos.map(stripIds),
        textBlocks: bag.textBlocks.map(stripIds),
        tickets: bag.tickets.map(stripIds),
        stamps: bag.stamps.map(stripIds),
        doodles: bag.doodles.map(stripIds),
      },
    });
  }
}
{
  const seed = nextSeed();
  seedMathRandom(seed);
  const bag = layout.extractContentFromElements([], TRIP_PRESETS[0]);
  fixture.bags.push({
    seed, input: [],
    bag: { header: stripIds(bag.header), map: null, photos: [], textBlocks: [], tickets: [], stamps: [], doodles: [] },
  });
}

// D. 多元混排 compose：bag 输入 JSON 一并记录（Dart 侧直接从 fixture 构造 bag，
//    覆盖 0 图有/无地图、空 textBlocks、meta 空串、map 高度非 202 等对拍盲区）。
function bagToJson(bag) {
  return {
    header: bag.header,
    map: bag.map ?? null,
    photos: bag.photos,
    textBlocks: bag.textBlocks,
    tickets: bag.tickets,
    stamps: bag.stamps,
    doodles: bag.doodles,
  };
}
function makeBag(trip, tpl) {
  seedMathRandom(nextSeed());
  const els = layout.generateLayoutElements(trip, tpl, false, 0);
  seedMathRandom(nextSeed());
  return layout.extractContentFromElements(els, trip);
}
function pushCompose(bag, tpl, note) {
  const seed = nextSeed();
  seedMathRandom(seed);
  const composed = layout.composeAdaptiveLayout(bag, tpl, true);
  fixture.compose.push({ note, tpl, seed, bag: bagToJson(bag), elements: composed.map(stripIds) });
}

const mixTargets = {
  'mix-1p-3t': 'editorial-spread',
  'mix-2p-map': 'route-guide',
  'mix-3p-2t': 'polaroid-mosaic',
  'mix-4p-1t': 'quad-scrapbook',
};
for (const trip of TRIP_PRESETS) {
  for (const [mixId, tpl] of Object.entries(mixTargets)) {
    pushCompose(makeBag(trip, tpl), tpl, `${trip.id} ${mixId}`);
  }
}
{
  // 0 图 + 有地图（TS 强制 map height 196）；源用 field-atlas（map 高 214）。
  const bag = makeBag(TRIP_PRESETS[0], 'field-atlas');
  bag.photos = [];
  pushCompose(bag, 'route-guide', 'zero-photo-with-map');
}
{
  // 0 图 + 无地图。
  const bag = makeBag(TRIP_PRESETS[0], 'editorial-spread');
  bag.photos = [];
  pushCompose(bag, 'editorial-spread', 'zero-photo-no-map');
}
{
  // 2 图 + 有地图 + map 高度非 202（TS 强制覆盖 height 202）。
  const bag = makeBag(TRIP_PRESETS[1], 'route-guide');
  bag.map.height = 214;
  pushCompose(bag, 'route-guide', 'map-height-214');
}
{
  // 2 图 + 地图 + 空 textBlocks（TS slice 安全，Dart 曾有 RangeError 风险）。
  const bag = makeBag(TRIP_PRESETS[1], 'route-guide');
  bag.textBlocks = [];
  pushCompose(bag, 'route-guide', 'empty-textblocks');
}
{
  // 3 图 + 空 textBlocks。
  const bag = makeBag(TRIP_PRESETS[2], 'polaroid-mosaic');
  bag.textBlocks = [];
  pushCompose(bag, 'polaroid-mosaic', '3p-empty-textblocks');
}
{
  // minimal-caption meta 空串（TS falsy 判 30，Dart 曾按 != null 判 48）。
  const bag = makeBag(TRIP_PRESETS[2], 'film-darkroom');
  for (const blk of bag.textBlocks) {
    if (blk.type === 'minimal-caption') blk.meta = '';
  }
  pushCompose(bag, 'film-darkroom', 'empty-meta-caption');
}

// E. 反相似洗牌：9 current × 3 组 recent（含超过 3 条的 slice(-3) 情形）。
const recentFull = ['vintage-postcard', 'quad-scrapbook', 'editorial-spread'];
const recentLong = ['route-guide', 'field-atlas', 'vintage-postcard', 'quad-scrapbook', 'editorial-spread'];
for (const current of normalizedIds) {
  for (const recent of [recentFull, recentLong, []]) {
    const seed = nextSeed();
    seedMathRandom(seed);
    const pick = layout.pickHighContrastTemplate(current, recent);
    fixture.shuffles.push({
      seed, current, recent,
      pick: { template: pick.template.id, paperStyle: pick.paperStyle, fontStyle: pick.fontStyle, styleVariant: pick.styleVariant },
    });
  }
}

// F. next 模板。
for (const current of normalizedIds) {
  const seed = nextSeed();
  seedMathRandom(seed);
  fixture.next.push({ seed, current, pick: layout.pickNextTemplate(current) });
}

// G. 随机纸张/字体（各 12 连抽，同一 seed）。
{
  const seed = nextSeed();
  seedMathRandom(seed);
  fixture.papers.push({ seed, values: Array.from({ length: 12 }, () => layout.pickRandomPaper()) });
}
{
  const seed = nextSeed();
  seedMathRandom(seed);
  fixture.fonts.push({ seed, values: Array.from({ length: 12 }, () => layout.pickRandomFont()) });
}

rmSync(buildDir, { recursive: true, force: true });
mkdirSync(dirname(outFixture), { recursive: true });
writeFileSync(outFixture, JSON.stringify(fixture, null, 1));
console.log(`golden fixture written: ${outFixture}`);
console.log(`layout=${fixture.layout.length} bags=${fixture.bags.length} compose=${fixture.compose.length} shuffles=${fixture.shuffles.length} next=${fixture.next.length}`);