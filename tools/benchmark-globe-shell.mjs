#!/usr/bin/env node
/**
 * 产品壳层交互基准（第一性原理计划 Phase 0 · 0.4）：带 Pin/标签/搜索胶囊的
 * 完整 App（`lib/main.dart`，`--dart-define=A7_PROBE=true` 的 release 构建），
 * 进入探索页 3D 地球后按视口 × 场景测 rAF 帧时间与 JS 堆。
 *
 * 用法：
 *   node tools/benchmark-globe-shell.mjs \
 *     [--url http://127.0.0.1:8765/] \
 *     [--out docs/globe-baseline/b7/perf/shell-interaction.json] \
 *     [--scenarios idle,drag,wheel] [--seconds 5] \
 *     [--viewports desktop_1440x900@1,desktop_1440x900@2,desktop_1920x1080@1.5,mobile_390x844@3] \
 *     [--no-probe] [--globe-wait-ms 30000] [--min-shot-bytes 120000] [--settle-ms 7000]
 *
 * 每个视口用独立浏览器上下文（全新 localStorage → 固定走一次引导页，
 * 避免重复点「跳过」误入设置页）。A7 probe 提供 globeReady/globePresented/
 * stage/loadedMs/tier/dpr 等快照用于确认真的在地球态；`--no-probe` 的干净包
 * 改用截图字节数判定地球已出图（骨架屏 ≈ 50–60 KB，出图后 > 200 KB），
 * 出图后再 settle 等延后层补齐，避免在编译期/骨架屏上测帧时间。
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const baseUrl = getArg('url', 'http://127.0.0.1:8765/');
const outPath = path.resolve(
  REPO_ROOT,
  getArg('out', 'docs/globe-baseline/b7/perf/shell-interaction.json'),
);
const seconds = Number(getArg('seconds', '5'));
const scenarioNames = getArg('scenarios', 'idle,drag,wheel')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const viewportSpecs = getArg(
  'viewports',
  'desktop_1440x900@1,desktop_1440x900@2,desktop_1920x1080@1.5,mobile_390x844@3',
)
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean)
  .map((spec) => {
    const [name, dpr] = spec.split('@');
    const m = /(\d+)x(\d+)$/.exec(name);
    if (!m) {
      console.error(`bad viewport spec: ${spec}`);
      process.exit(2);
    }
    const width = Number(m[1]);
    const height = Number(m[2]);
    return {
      name: `${name}@${dpr || '1'}`,
      width,
      height,
      dpr: Number(dpr || '1'),
      isMobile: width < 600,
    };
  });
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
// --no-probe：给不带 A7_PROBE 的干净 release 包用；固定等待进入地球，
// 不读 window.__a7（避免探针本身的重建/序列化开销污染基线）。
const noProbe = args.includes('--no-probe');
const settleMs = Number(getArg('settle-ms', '7000'));
// `--no-probe` 的干净包没有探针，固定 sleep 可能在骨架屏/编译期就开始测量（Phase 4
// 实测首视口冷编译时如此）。这里按截图字节数判定「地球已出图」：骨架屏 PNG ≈ 50–60 KB，
// 出图后 > 200 KB，阈值默认 120 KB；出图后再额外 settle 等延后层补齐。
const globeWaitMs = Number(getArg('globe-wait-ms', '30000'));
const minShotBytes = Number(getArg('min-shot-bytes', '120000'));
const shotDir = getArg('shot-dir', '');

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function pick(sorted, q) {
  if (!sorted.length) return 0;
  return sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * q))];
}

function summarize(stamps) {
  const sorted = [...stamps].sort((a, b) => a - b);
  const sum = stamps.reduce((a, b) => a + b, 0);
  return {
    count: stamps.length,
    avgMs: stamps.length ? sum / stamps.length : 0,
    p50Ms: pick(sorted, 0.5),
    p95Ms: pick(sorted, 0.95),
    p99Ms: pick(sorted, 0.99),
    maxMs: sorted[sorted.length - 1] ?? 0,
    over16_7: stamps.filter((x) => x > 16.7).length,
    over33_3: stamps.filter((x) => x > 33.3).length,
  };
}

const browser = await puppeteer.launch({
  executablePath: chromePath,
  headless: true,
  args: [
    '--no-sandbox',
    '--disable-setuid-sandbox',
    '--disable-dev-shm-usage',
    '--enable-gpu',
    '--ignore-gpu-blocklist',
    '--use-angle=d3d11',
    '--enable-webgl',
    '--no-proxy-server',
    '--window-size=1920,1080',
  ],
});

async function probe(page) {
  return page.evaluate(() => window.__a7 ?? null);
}

/** `--no-probe`：轮询截图直到 PNG 字节数达到阈值（骨架屏 → 地球出图）。 */
async function waitForGlobePixels(page) {
  const deadline = Date.now() + globeWaitMs;
  let lastBytes = 0;
  while (Date.now() < deadline) {
    const buf = await page.screenshot({ type: 'png' });
    lastBytes = buf.length;
    if (buf.length >= minShotBytes) return { ok: true, bytes: lastBytes };
    await sleep(500);
  }
  return { ok: false, bytes: lastBytes };
}

/** 与 tools/a7-web-walkthrough.mjs 的 enterExplore 同一路径。 */
async function enterExplore(page, width, height) {
  const appWidth = Math.min(430, width);
  const appLeft = (width - appWidth) / 2;
  const tabY = height - 45;
  const exploreX = appLeft + appWidth * 0.3;
  const skipX = appLeft + appWidth - 30;
  await sleep(9500);
  await page.mouse.click(skipX, 28).catch(() => {});
  await sleep(1500);
  await page.mouse.click(exploreX, tabY).catch(() => {});
  await sleep(1500);
  await page.mouse.click(exploreX, tabY).catch(() => {});
  if (noProbe) {
    const shot = await waitForGlobePixels(page);
    if (!shot.ok) return { probe: null, pixelReady: false, shotBytes: shot.bytes };
    await sleep(settleMs);
    return { probe: null, pixelReady: true, shotBytes: shot.bytes };
  }
  const deadline = Date.now() + 30000;
  while (Date.now() < deadline) {
    const p = await probe(page);
    if (p && p.globeReady && p.globePresented && p.stage === 'globe') {
      return { probe: p, pixelReady: null, shotBytes: null };
    }
    await sleep(500);
  }
  return { probe: await probe(page), pixelReady: null, shotBytes: null };
}

async function measureRaf(page, ms) {
  return page.evaluate(
    (ms) =>
      new Promise((resolve) => {
        const stamps = [];
        const start = performance.now();
        const end = start + ms;
        let prev = null;
        function tick(now) {
          if (prev !== null) stamps.push(now - prev);
          prev = now;
          if (now < end) {
            requestAnimationFrame(tick);
          } else {
            resolve(stamps);
          }
        }
        requestAnimationFrame(tick);
      }),
    ms,
  );
}

async function dragFor(page, ms, width, height) {
  const appWidth = Math.min(430, width);
  const cx = width / 2;
  const cy = height * 0.46;
  const radius = Math.min(appWidth, height) * 0.22;
  await page.mouse.move(cx, cy);
  await page.mouse.down();
  const start = Date.now();
  let t = 0;
  while (Date.now() - start < ms) {
    t += 1;
    const a = t * 0.05;
    await page.mouse.move(cx + Math.cos(a) * radius, cy + Math.sin(a) * radius, {
      steps: 1,
    });
    await sleep(8);
  }
  await page.mouse.up();
}

async function wheelFor(page, ms, width, height) {
  const cx = width / 2;
  const cy = height * 0.46;
  await page.mouse.move(cx, cy);
  const start = Date.now();
  let i = 0;
  while (Date.now() - start < ms) {
    const deltaY = Math.sin(i * 0.15) > 0 ? -120 : 120;
    await page.mouse.wheel({ deltaY });
    i += 1;
    await sleep(24);
  }
}

const result = {
  generatedAt: new Date().toISOString(),
  url: baseUrl,
  seconds,
  entry: noProbe
    ? 'lib/main.dart (release, clean build)'
    : 'lib/main.dart (release, --dart-define=A7_PROBE=true)',
  scenarios: scenarioNames,
  viewports: {},
};

try {
  const infoPage = await browser.newPage();
  await infoPage.goto('about:blank');
  result.info = await infoPage.evaluate(() => {
    const c = document.createElement('canvas');
    const gl = c.getContext('webgl2') || c.getContext('webgl');
    let renderer = null;
    if (gl) {
      const ext = gl.getExtension('WEBGL_debug_renderer_info');
      renderer = ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER);
    }
    return {
      webgl2: !!gl,
      renderer,
      userAgent: navigator.userAgent,
      hardwareConcurrency: navigator.hardwareConcurrency,
    };
  });
  await infoPage.close();

  for (const vp of viewportSpecs) {
    const context = await browser.createBrowserContext();
    const page = await context.newPage();
    page.setDefaultNavigationTimeout(240000);
    const errors = [];
    page.on('pageerror', (e) => errors.push(`pageerror: ${e.message}`));
    page.on('console', (m) => {
      if (m.type() === 'error') errors.push(`console: ${m.text()}`);
    });
    try {
      await page.setViewport({
        width: vp.width,
        height: vp.height,
        deviceScaleFactor: vp.dpr,
        isMobile: vp.isMobile,
        hasTouch: vp.isMobile,
      });
      const navStart = Date.now();
      await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
      const entered = await enterExplore(page, vp.width, vp.height);
      const p = entered.probe;
      await sleep(1500);
      const entry = {
        viewport: vp,
        enterMs: Date.now() - navStart,
        pixelReady: entered.pixelReady,
        shotBytes: entered.shotBytes,
        probe: p
          ? {
              stage: p.stage,
              globeReady: p.globeReady,
              globePresented: p.globePresented,
              loadedMs: p.loadedMs,
              tier: p.tier,
              dpr: p.dpr,
              viewport: p.viewport,
              frames: p.frames,
            }
          : null,
        scenarios: {},
      };
      if (shotDir) {
        const dir = path.resolve(REPO_ROOT, shotDir);
        fs.mkdirSync(dir, { recursive: true });
        await page.screenshot({ path: path.join(dir, `${vp.name}_entry.png`) });
      }
      if (!noProbe && (!p || !p.globeReady || !p.globePresented)) {
        entry.error = 'explore 3D globe not ready';
        entry.errors = errors.slice(0, 10);
        result.viewports[vp.name] = entry;
        continue;
      }
      if (noProbe && !entered.pixelReady) {
        entry.error = `globe not rendered within ${globeWaitMs} ms (skeleton?)`;
        entry.errors = errors.slice(0, 10);
        result.viewports[vp.name] = entry;
        continue;
      }
      for (const scenario of scenarioNames) {
        const before = await probe(page);
        let stamps;
        if (scenario === 'idle') {
          stamps = await measureRaf(page, seconds * 1000);
        } else if (scenario === 'drag') {
          const rafPromise = measureRaf(page, seconds * 1000);
          await dragFor(page, seconds * 1000, vp.width, vp.height);
          stamps = await rafPromise;
        } else if (scenario === 'wheel') {
          const rafPromise = measureRaf(page, seconds * 1000);
          await wheelFor(page, seconds * 1000, vp.width, vp.height);
          stamps = await rafPromise;
        } else {
          console.error(`unknown scenario: ${scenario}`);
          process.exit(2);
        }
        await sleep(400);
        const after = await probe(page);
        const raf = summarize(stamps);
        const memory = await page.evaluate(() =>
          performance.memory
            ? {
                usedMB: performance.memory.usedJSHeapSize / (1024 * 1024),
                totalMB: performance.memory.totalJSHeapSize / (1024 * 1024),
              }
            : null,
        );
        entry.scenarios[scenario] = {
          ...raf,
          heapUsedMB: memory?.usedMB ?? null,
          cameraMoved:
            before && after
              ? Math.abs((after.lat ?? 0) - (before.lat ?? 0)) +
                Math.abs((after.lon ?? 0) - (before.lon ?? 0)) +
                Math.abs((after.distance ?? 0) - (before.distance ?? 0))
              : null,
          stage: after?.stage ?? null,
        };
        console.log(
          `[${vp.name}/${scenario}] avg=${raf.avgMs.toFixed(2)} p50=${raf.p50Ms.toFixed(2)} p95=${raf.p95Ms.toFixed(2)} p99=${raf.p99Ms.toFixed(2)} max=${raf.maxMs.toFixed(2)} frames=${raf.count} heap=${(memory?.usedMB ?? 0).toFixed(1)}MB moved=${entry.scenarios[scenario].cameraMoved}`,
        );
      }
      if (errors.length) entry.errors = errors.slice(0, 10);
      result.viewports[vp.name] = entry;
    } finally {
      await page.close();
      await context.close();
    }
  }
} finally {
  await browser.close();
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, `${JSON.stringify(result, null, 2)}\n`);
  console.log(`[done] ${outPath}`);
}
