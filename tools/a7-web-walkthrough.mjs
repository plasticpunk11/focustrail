#!/usr/bin/env node
/**
 * A7 Web 走查（CanvasKit）：首屏 3D → 缩放序列跨交接 → 2D → 反向回 3D
 * → 昼夜三态 → 拖动到 lat≈60 再交接；全程收集 console error / 失败请求。
 *
 * A7-v2（交接文档 §6.2）：不再用亮度阈值反推状态。
 * - 状态来自 `--dart-define=A7_PROBE=true` 暴露的 `window.__a7`
 *   （stage / zoom / mapZoom / handoffZoom / dissolve / fade / loadedMs / frameMs）；
 * - 交接窗口用 CDP screencast 逐帧录制，存到 `<viewport>/transition/*.jpg`；
 * - 页面内 rAF 采样 `__a7`（约 60Hz），写出 `fade/zoom/mapZoom` 时间线；
 * - 每个静帧旁边记录 probe 快照，指标脚本据此判定 3D/2D 与交接帧。
 *
 * 用法：
 *   node tools/a7-web-walkthrough.mjs [url] [outDir]
 * 默认 url=http://127.0.0.1:10937/，outDir=docs/globe-baseline/a7/web
 *
 * 前置：产物必须是 `--dart-define=A7_PROBE=true` 的构建，否则 probe 为空、
 * 脚本只做截图（并在 walkthrough.json 里标注 probeAvailable=false）。
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(path.join(REPO_ROOT, 'package.json'));
const puppeteer = require('puppeteer-core');

const baseUrl = process.argv[2] ?? 'http://127.0.0.1:10937/';
const outRoot = path.resolve(REPO_ROOT, process.argv[3] ?? 'docs/globe-baseline/a7/web');
fs.mkdirSync(outRoot, { recursive: true });

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const nowMs = () => Date.now();

const browser = await puppeteer.launch({
  executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe',
  headless: true,
  args: [
    '--no-sandbox',
    '--disable-setuid-sandbox',
    '--disable-dev-shm-usage',
    '--use-gl=angle',
    '--use-angle=swiftshader',
    '--enable-webgl',
    '--ignore-gpu-blocklist',
    '--enable-unsafe-swiftshader',
    '--no-proxy-server',
  ],
});

const allErrors = [];
const results = [];

async function probe(page) {
  return page.evaluate(() => window.__a7 ?? null);
}

async function enterExplore(page, width, height) {
  // App 在宽屏上居中为 ~440px 列；底栏 5 个 Tab，探索是第 2 个。
  const appWidth = Math.min(440, width);
  const appLeft = (width - appWidth) / 2;
  const tabY = height - 45;
  const exploreX = appLeft + appWidth * 0.3;
  const skipX = appLeft + appWidth - 30;
  // 引导页固定 8s 后才可跳过。**只能点一次**：首页右上角同一位置是「设置」，
  // 重复点会把 App 带进设置页（walk8/9 的桌面端就是这么废掉的）。
  await sleep(9500);
  await page.mouse.click(skipX, 28).catch(() => {});
  await sleep(1500);
  // 底部 Tab → 探索（首屏即 3D 全球态）；Tab 可重复点，不会跳页。
  await page.mouse.click(exploreX, tabY).catch(() => {});
  await sleep(1500);
  await page.mouse.click(exploreX, tabY).catch(() => {});
  const deadline = nowMs() + 25000;
  while (nowMs() < deadline) {
    const p = await probe(page);
    if (p && p.globeReady) return p;
    await sleep(700);
  }
  return probe(page);
}

/** 探索页没进去（probe 为空）时整页重载再走一遍，避免把设置页当探索页拍。 */
async function enterExploreWithRetry(page, width, height) {
  let probeNow = await enterExplore(page, width, height);
  if (probeNow && probeNow.globeReady) return probeNow;
  await page.reload({ waitUntil: 'domcontentloaded' }).catch(() => {});
  for (let i = 0; i < 120; i++) {
    const booted = await page.evaluate(() => document.querySelectorAll('canvas').length > 0);
    if (booted) break;
    await sleep(500);
  }
  await sleep(2000);
  probeNow = await enterExplore(page, width, height);
  return probeNow;
}

async function shot(page, dir, name) {
  const file = path.join(dir, `${name}.png`);
  await page.screenshot({ path: file });
  return path.relative(REPO_ROOT, file).split(path.sep).join('/');
}

async function startScreencast(page, width, height) {
  const cdp = await page.createCDPSession();
  const frames = [];
  let active = true;
  cdp.on('Page.screencastFrame', async ({ data, metadata, sessionId }) => {
    if (active) frames.push({ t: Math.round((metadata.timestamp ?? 0) * 1000), data });
    try {
      await cdp.send('Page.screencastFrameAck', { sessionId });
    } catch {}
  });
  await cdp.send('Page.startScreencast', {
    format: 'jpeg',
    quality: 85,
    everyNthFrame: 1,
    maxWidth: width,
    maxHeight: height,
  });
  return {
    frames,
    stop: async () => {
      active = false;
      try {
        await cdp.send('Page.stopScreencast');
      } catch {}
      try {
        await cdp.detach();
      } catch {}
    },
  };
}

async function startFadeSampler(page) {
  await page.evaluate(() => {
    window.__a7Samples = [];
    const started = performance.now();
    const loop = () => {
      const s = window.__a7;
      if (s) {
        window.__a7Samples.push({
          t: Math.round(performance.timeOrigin + performance.now()),
          stage: s.stage,
          zoom: s.zoom,
          mapZoom: s.mapZoom,
          fade: s.fade,
          dissolve: s.dissolve,
          loadedMs: s.loadedMs,
          frameMs: s.frameMs,
        });
      }
      if (performance.now() - started < 60000) requestAnimationFrame(loop);
    };
    requestAnimationFrame(loop);
  });
}

async function readFadeSamples(page) {
  return page.evaluate(() => window.__a7Samples ?? []);
}

/** 把交接窗口内的 screencast 帧落盘（jpeg 原样保存，指标脚本用 PIL 解码）。 */
function saveTransitionFrames(frames, dir, windowStart, windowEnd) {
  const picked = frames.filter((f) => f.t >= windowStart && f.t <= windowEnd);
  if (!picked.length) return { saved: [], dir: null };
  const transDir = path.join(dir, 'transition');
  fs.rmSync(transDir, { recursive: true, force: true });
  fs.mkdirSync(transDir, { recursive: true });
  const saved = [];
  picked.forEach((frame, index) => {
    const name = `${String(index).padStart(3, '0')}_${frame.t}.jpg`;
    fs.writeFileSync(path.join(transDir, name), Buffer.from(frame.data, 'base64'));
    saved.push({ file: name, t: frame.t });
  });
  return {
    saved,
    dir: path.relative(REPO_ROOT, transDir).split(path.sep).join('/'),
  };
}

async function runViewport(width, height, tag) {
  const dir = path.join(outRoot, tag);
  fs.mkdirSync(dir, { recursive: true });
  // 清掉上一次构建的帧，避免旧图混进指标（跨轮目录复用）。
  for (const file of fs.readdirSync(dir)) {
    if (file.endsWith('.png')) fs.rmSync(path.join(dir, file), { force: true });
  }
  fs.rmSync(path.join(dir, 'transition'), { recursive: true, force: true });
  const errors = [];
  const page = await browser.newPage();
  page.on('error', (e) => errors.push(`[crash] ${e.message}`));
  page.on('console', (m) => {
    if (m.type() === 'error') errors.push(`[console.error] ${m.text()}`);
  });
  page.on('pageerror', (e) => errors.push(`[pageerror] ${e.message}`));
  page.on('requestfailed', (r) =>
    errors.push(`[requestfailed] ${r.url()} ${r.failure()?.errorText ?? ''}`),
  );

  await page.setViewport({ width, height, deviceScaleFactor: 1 });
  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  // CanvasKit 首次启动可能很慢（软件渲染）：等 canvas 出现，失败重载一次。
  let booted = false;
  for (let i = 0; i < 120; i++) {
    booted = await page.evaluate(() => document.querySelectorAll('canvas').length > 0);
    if (booted) break;
    await sleep(500);
  }
  if (!booted) {
    errors.push('[boot] canvas 60s 未出现，重载一次');
    await page.reload({ waitUntil: 'domcontentloaded' }).catch(() => {});
    for (let i = 0; i < 120; i++) {
      booted = await page.evaluate(() => document.querySelectorAll('canvas').length > 0);
      if (booted) break;
      await sleep(500);
    }
  }
  // CanvasKit 首帧后再稳 2s，避免点击落在入场动画里。
  if (booted) await sleep(2000);
  const enterProbe = await enterExploreWithRetry(page, width, height);

  const frames = [];
  const frameProbes = [];
  const addShot = async (name) => {
    const rel = await shot(page, dir, name);
    const p = await probe(page);
    frames.push([name, rel]);
    frameProbes.push({ name, probe: p });
    return rel;
  };

  await addShot('01_globe_initial');

  const cx = Math.round(width / 2);
  const cy = Math.round(height / 2);
  await page.mouse.move(cx, cy);

  await startFadeSampler(page);
  let cast = null;
  let screencastError = null;
  try {
    cast = await startScreencast(page, width, height);
  } catch (error) {
    screencastError = String(error && error.message ? error.message : error);
  }

  // 放大序列：以 probe 判断是否跨过交接（最多 20 步）。
  const zoomProbe = [];
  let crossedIndex = -1;
  for (let i = 1; i <= 20; i++) {
    await page.mouse.wheel({ deltaY: -220 });
    // 交接瞬间要贴着拍（拖到 450ms 会被 2D 引擎的惰性漂移污染）。
    await sleep(160);
    await addShot(`02_zoom_in_${String(i).padStart(2, '0')}`);
    const p = frameProbes[frameProbes.length - 1].probe;
    zoomProbe.push({ step: i, stage: p?.stage ?? null, zoom: p?.zoom ?? null, mapZoom: p?.mapZoom ?? null });
    if (p && p.stage === 'flat') {
      crossedIndex = i;
      // 交接后再拍两帧，确保 2D 稳定、淡出结束。
      await sleep(500);
      break;
    }
    await sleep(290);
  }
  await sleep(1200);
  await addShot('03_flat');
  if (cast) await cast.stop();

  const samples = await readFadeSamples(page);
  const timeline = await page.evaluate(() => window.__a7Timeline ?? null);
  // 交接窗口以 probe 的 handoff 事件时间为锚（权威），不靠 fade 轮询猜。
  const probeNow = await probe(page);
  const handoffEventNow =
    [...(probeNow?.events ?? [])].reverse().find((e) => e.name === 'handoff') ?? null;
  const handoffStart = handoffEventNow ? handoffEventNow.t : null;
  const timelineSpan =
    timeline && timeline.length > 1 ? timeline[timeline.length - 1].t - timeline[0].t : 400;
  const handoffEnd = handoffStart === null ? null : handoffStart + timelineSpan;
  let transition = { saved: [], dir: null };
  if (cast && handoffStart !== null) {
    transition = saveTransitionFrames(
      cast.frames,
      dir,
      handoffStart - 350,
      (handoffEnd ?? handoffStart + 500) + 300,
    );
  }

  // 反向缩回地球。
  for (let i = 0; i < 12; i++) {
    await page.mouse.wheel({ deltaY: 420 });
    await sleep(320);
  }
  await sleep(2500);
  await addShot('04_back_globe');

  // 昼夜三态（胶囊在 App 列内左上：日间/融合/夜间）。
  const appLeft = (width - Math.min(440, width)) / 2;
  const toggleY = 76;
  await page.mouse.click(appLeft + 50, toggleY).catch(() => {});
  await sleep(1800);
  await addShot('05_day');
  await page.mouse.click(appLeft + 140, toggleY).catch(() => {});
  await sleep(1800);
  await addShot('06_night');
  // 回到融合态。
  await page.mouse.click(appLeft + 92, toggleY).catch(() => {});
  await sleep(1500);

  // 拖动到 lat≈60：按 probe 实时纬度自适应，且拖完停手 250ms 再抬起消除惯性。
  for (let attempt = 0; attempt < 10; attempt++) {
    const p = await probe(page);
    const lat = p?.lat ?? 26;
    if (lat >= 56 || lat >= 82) break;
    const stepPx = Math.max(4, Math.min(14, Math.round((60 - lat) * 0.9)));
    await page.mouse.move(cx, cy - 30);
    await page.mouse.down();
    for (let i = 1; i <= 8; i++) {
      await page.mouse.move(cx, cy - 30 + (stepPx * i) / 8);
      await sleep(25);
    }
    await sleep(250);
    await page.mouse.up();
    await sleep(700);
  }
  await sleep(1200);
  await addShot('07_globe_lat60');

  // lat60 下再交接一次。
  for (let i = 0; i < 20; i++) {
    await page.mouse.wheel({ deltaY: -220 });
    await sleep(420);
    const p = await probe(page);
    if (p && p.stage === 'flat') break;
  }
  await sleep(2000);
  await addShot('08_flat_lat60');

  const summary = await page.evaluate(() => ({
    canvases: document.querySelectorAll('canvas').length,
    maplibre: document.querySelectorAll('.maplibregl-map').length,
    webgl: (() => {
      const c = document.createElement('canvas');
      return !!(c.getContext('webgl2') || c.getContext('webgl'));
    })(),
    dpr: window.devicePixelRatio,
    probeAvailable: Boolean(window.__a7),
  }));
  const finalProbe = await probe(page);
  await page.close();
  allErrors.push(...errors.map((e) => `[${tag}] ${e}`));

  const handoffEvent = (finalProbe?.events ?? []).find((e) => e.name === 'handoff') ?? null;
  const afterHandoff = samples.find((s) => s.stage === 'flat' && typeof s.mapZoom === 'number');
  return {
    viewport: `${width}x${height}`,
    tag,
    frames,
    frameProbes,
    enterProbe,
    zoomProbe,
    crossedIndex,
    handoffEvent,
    samples,
    timeline,
    handoffWindow: handoffStart === null ? null : { start: handoffStart, end: handoffEnd },
    cameraAfterHandoff: afterHandoff
      ? { zoom3d: afterHandoff.zoom, mapZoom: afterHandoff.mapZoom }
      : null,
    transition,
    screencastError,
    summary,
    finalProbe,
    errors,
  };
}

const onlyArg = process.argv.find((a) => a.startsWith('--only='));
const only = onlyArg ? onlyArg.slice('--only='.length).split(',') : null;
const targets = [
  [1440, 900, 'desktop1440x900'],
  [1000, 700, 'tablet1000x700'],
  [390, 844, 'mobile390x844'],
].filter(([, , tag]) => !only || only.includes(tag));

for (const [w, h, tag] of targets) {
  results.push(await runViewport(w, h, tag));
}

await browser.close();

const reportPath = path.join(outRoot, 'walkthrough.json');
// `--only=` 重跑单视口时，保留其他视口上一轮的结果，避免 metrics 丢数据。
let previous = { results: [], errors: [] };
if (only && fs.existsSync(reportPath)) {
  try {
    previous = JSON.parse(fs.readFileSync(reportPath, 'utf8'));
  } catch {}
}
const merged = [
  ...(previous.results ?? []).filter((r) => !targets.some(([, , t]) => t === r.tag)),
  ...results,
];
const report = {
  baseUrl,
  outRoot: path.relative(REPO_ROOT, outRoot),
  generatedAt: new Date().toISOString(),
  results: merged,
  errors: allErrors,
};
fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));
console.log(
  JSON.stringify(
    {
      viewports: results.map((r) => r.viewport),
      errors: allErrors.length,
      probe: results.map((r) => ({
        viewport: r.viewport,
        probeAvailable: r.summary.probeAvailable,
        crossedIndex: r.crossedIndex,
        handoff: r.handoffEvent,
        windowMs: r.handoffWindow
          ? r.handoffWindow.end - r.handoffWindow.start
          : null,
        timelineSamples: (r.timeline ?? []).length,
        transitionFrames: r.transition.saved.length,
      })),
    },
    null,
    2,
  ),
);
