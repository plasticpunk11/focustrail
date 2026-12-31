#!/usr/bin/env node
/**
 * 冷启动分段计时：用全新 Chrome profile 打开 POC，收集 `[globe-timing]` 阶段日志，
 * 输出 nav-to-main / static-resources / materials / assets / vignette /
 * scene-build / first-frame 的分段耗时。
 *
 * 用法：
 *   node tools/measure-globe-coldstart.mjs --url http://127.0.0.1:8899/ \
 *     [--runs 1] [--timeout 240000] [--profile <dir>] [--keep-profile] \
 *     [--json-out docs/globe-baseline/v0/coldstart.json]
 *
 * 说明：默认每次使用临时 profile（模拟首次访问）；--profile 复用目录时
 * 结果代表“有缓存”的热启动，不再等价于冷启动。
 */
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const arg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const hasFlag = (name) => args.includes(`--${name}`);

const url = arg('url', 'http://127.0.0.1:8899/');
const runs = Math.max(1, Number(arg('runs', '1')));
const timeoutMs = Number(arg('timeout', '240000'));
const profileArg = arg('profile', '');
const keepProfile = hasFlag('keep-profile');
const jsonOut = arg('json-out', '');
const chromePath = arg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const STAGES = [
  'nav-to-main',
  'static-resources',
  'materials',
  'assets',
  'vignette',
  'scene-build',
  'deferred-materials',
  'deferred-assets',
  'deferred-ready',
  'layers-ready',
  'first-frame',
];

function parseTimingLine(text) {
  const marker = '[globe-timing]';
  const i = text.indexOf(marker);
  if (i < 0) return null;
  const payload = text.slice(i + marker.length).trim();
  if (!payload.startsWith('{')) return null;
  try {
    return JSON.parse(payload);
  } catch {
    return null;
  }
}

async function runOnce(index) {
  const profileDir = profileArg || fs.mkdtempSync(path.join(os.tmpdir(), 'globe-cold-'));
  const stages = new Map();
  let firstFrameAt = null;
  let error = null;
  const startedAt = Date.now();
  const browser = await puppeteer.launch({
    executablePath: chromePath,
    headless: true,
    userDataDir: profileDir,
    args: [
      '--no-sandbox',
      '--disable-setuid-sandbox',
      '--disable-dev-shm-usage',
      '--enable-gpu',
      '--ignore-gpu-blocklist',
      '--use-angle=d3d11',
      '--enable-webgl',
      '--no-proxy-server',
      `--window-size=${arg('width', '1440')},${arg('height', '900')}`,
    ],
  });
  try {
    const page = await browser.newPage();
    page.on('console', (msg) => {
      const parsed = parseTimingLine(msg.text());
      if (!parsed) return;
      if (parsed.event === 'first-frame') {
        firstFrameAt = Date.now();
        stages.set('first-frame', { ms: parsed.ms, at: Date.now() });
        return;
      }
      if (parsed.event === 'stage' && parsed.stage) {
        stages.set(parsed.stage, { ms: parsed.ms, totalMs: parsed.totalMs });
      }
    });
    page.on('pageerror', (err) => {
      error = String(err);
    });
    await page.goto(url, { waitUntil: 'domcontentloaded', timeout: timeoutMs });
    const deadline = Date.now() + timeoutMs;
    while (firstFrameAt == null && error == null && Date.now() < deadline) {
      await sleep(250);
    }
    if (firstFrameAt == null) {
      error ??= `timeout after ${timeoutMs}ms waiting for first-frame`;
    }
  } finally {
    await browser.close();
    if (!profileArg && !keepProfile) {
      fs.rmSync(profileDir, { recursive: true, force: true });
    }
  }
  return {
    run: index + 1,
    profile: profileArg || '(temporary)',
    wallMs: Date.now() - startedAt,
    error,
    stages: Object.fromEntries(
      STAGES.filter((s) => stages.has(s)).map((s) => [s, stages.get(s)]),
    ),
  };
}

const results = [];
for (let i = 0; i < runs; i++) {
  console.error(`[coldstart] run ${i + 1}/${runs}: ${url}`);
  results.push(await runOnce(i));
}

for (const r of results) {
  console.log(`\nrun ${r.run} (${r.wallMs} ms, profile=${r.profile})`);
  if (r.error) console.log(`  error: ${r.error}`);
  for (const [stage, value] of Object.entries(r.stages)) {
    const rel = value.ms == null ? '' : `${value.ms} ms`;
    const total = value.totalMs == null ? '' : ` (page +${value.totalMs} ms)`;
    console.log(`  ${stage.padEnd(18)} ${rel}${total}`);
  }
  if (!r.stages['first-frame'] && !r.error) {
    console.log('  first-frame missing');
  }
}

const payload = {
  generatedAt: new Date().toISOString(),
  url,
  runs: results,
};
if (jsonOut) {
  const outPath = path.resolve(REPO_ROOT, jsonOut);
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, `${JSON.stringify(payload, null, 2)}\n`, 'utf8');
  console.log(`\n[json] ${outPath}`);
}
