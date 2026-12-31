#!/usr/bin/env node
/**
 * 探索页 3D 地球性能门禁（第一性原理计划 Phase 4）：
 * 把 Phase 0 的基准脚本接成可重复执行的检查——读冷启动 / POC 交互 / 产品壳层
 * 交互的结果 JSON，与基线阈值（`perf-gate-baseline.json`）逐项比较，超阈值退出 1。
 *
 * 用法：
 *   # 1) 只评估已有结果（任何机器可跑）
 *   node tools/globe-perf-gate.mjs \
 *     --coldstart docs/globe-baseline/b7/coldstart-phase4.json \
 *     --interaction docs/globe-baseline/b7/perf/phase4-poc-interaction.json \
 *     --shell docs/globe-baseline/b7/perf/phase4-shell-interaction.json
 *
 *   # 2) 自己跑 POC 冷启动 + 交互矩阵（需先把 POC release 构建到
 *   #    focustrail_flutter/build/web：flutter build web --release
 *   #    --no-tree-shake-icons -t lib/dev/globe_scene_poc_main.dart）
 *   node tools/globe-perf-gate.mjs --run
 *
 * 选项：
 *   --baseline <json>     阈值（默认 docs/globe-baseline/b7/perf/perf-gate-baseline.json）
 *   --out <json>          写评估报告（默认 docs/globe-baseline/b7/perf/perf-gate-report.json）
 *   --advisory            只报告不失败（无 GPU 的 CI runner / 趋势记录用）
 *   --run                 启动本地静态服务器并跑冷启动 + POC 交互矩阵
 *   --root <dir>          --run 的静态根（默认 focustrail_flutter/build/web）
 *   --results-dir <dir>   --run 的原始结果落盘目录（默认与 --out 同目录）
 *   --seconds <n>         --run 的交互每场景秒数（默认 5）
 *   --viewports <specs>   --run 的视口列表（默认基线 pocInteraction 的视口）
 *   --skip-coldstart / --skip-interaction   --run 时跳过某项
 *   --chrome <path>       传给基准脚本的 Chrome 路径
 *   --quiet               子脚本输出静默（只打印结论）
 *
 * 口径：阈值基于 2026-12-31 基线机（Windows 11 / HeadlessChrome 159 /
 * ANGLE D3D11 / AMD Radeon Vega 8 / release）的实测值留抖动余量；换机器或
 * 无 GPU 的 runner 上数字不可比，用 `--advisory` 只记录趋势。
 */
import fs from 'node:fs';
import path from 'node:path';
import { spawn, spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const hasFlag = (name) => args.includes(`--${name}`);

const baselinePath = path.resolve(
  REPO_ROOT,
  getArg('baseline', 'docs/globe-baseline/b7/perf/perf-gate-baseline.json'),
);
const outPath = path.resolve(
  REPO_ROOT,
  getArg('out', 'docs/globe-baseline/b7/perf/perf-gate-report.json'),
);
const resultsDir = path.resolve(
  REPO_ROOT,
  getArg('results-dir', path.relative(REPO_ROOT, path.dirname(outPath))),
);
const advisory = hasFlag('advisory');
const doRun = hasFlag('run');
const quiet = hasFlag('quiet');
const chromeArg = getArg('chrome', '');
const seconds = getArg('seconds', '5');

let coldstartPath = getArg('coldstart', '');
let interactionPath = getArg('interaction', '');
let shellPath = getArg('shell', '');

if (!fs.existsSync(baselinePath)) {
  console.error(`[globe-perf-gate] baseline not found: ${baselinePath}`);
  process.exit(2);
}
const baseline = JSON.parse(fs.readFileSync(baselinePath, 'utf8'));

function runTool(script, toolArgs) {
  const r = spawnSync(
    process.execPath,
    [path.join(REPO_ROOT, 'tools', script), ...toolArgs],
    { cwd: REPO_ROOT, stdio: quiet ? 'ignore' : 'inherit' },
  );
  if (r.status !== 0) {
    throw new Error(`${script} exited with ${r.status}`);
  }
}

/** 启动 serve-static（port 0 让系统挑端口），从 stdout 解析实际地址。 */
function startStaticServer(root) {
  return new Promise((resolve, reject) => {
    const child = spawn(
      process.execPath,
      [path.join(REPO_ROOT, 'tools', 'serve-static.mjs'), '--root', root, '--port', '0'],
      { cwd: REPO_ROOT, stdio: ['ignore', 'pipe', 'pipe'] },
    );
    let buf = '';
    const timer = setTimeout(() => {
      child.kill();
      reject(new Error('serve-static did not report a port within 15 s'));
    }, 15000);
    const onData = (chunk) => {
      buf += String(chunk);
      const m = /serving .* at (http:\/\/[^\s]+)/.exec(buf);
      if (m) {
        clearTimeout(timer);
        resolve({ child, url: m[1].endsWith('/') ? m[1] : `${m[1]}/` });
      }
    };
    child.stdout.on('data', onData);
    child.stderr.on('data', onData);
    child.on('exit', (code) => {
      clearTimeout(timer);
      reject(new Error(`serve-static exited early (${code})`));
    });
  });
}

async function runBenchmarks() {
  const root = path.resolve(REPO_ROOT, getArg('root', 'focustrail_flutter/build/web'));
  if (!fs.existsSync(path.join(root, 'main.dart.js'))) {
    throw new Error(`web build not found at ${root} (build the POC release first)`);
  }
  fs.mkdirSync(resultsDir, { recursive: true });
  const server = await startStaticServer(root);
  console.log(`[globe-perf-gate] serving ${root} at ${server.url}`);
  try {
    if (!hasFlag('skip-coldstart')) {
      coldstartPath = path.join(resultsDir, 'gate-coldstart.json');
      const a = ['--url', server.url, '--json-out', coldstartPath, '--timeout', '180000'];
      if (chromeArg) a.push('--chrome', chromeArg);
      runTool('measure-globe-coldstart.mjs', a);
    }
    if (!hasFlag('skip-interaction')) {
      interactionPath = path.join(resultsDir, 'gate-interaction.json');
      const a = [
        '--url',
        server.url,
        '--out',
        interactionPath,
        '--seconds',
        seconds,
        '--viewports',
        getArg('viewports', Object.keys(baseline.pocInteraction ?? {}).join(',')),
      ];
      if (chromeArg) a.push('--chrome', chromeArg);
      runTool('benchmark-globe-interaction.mjs', a);
    }
  } finally {
    server.child.kill();
  }
}

const checks = [];
function pushCheck(name, actual, spec) {
  const ok = Number.isFinite(actual) && actual <= spec.max;
  checks.push({
    name,
    actualMs: Number.isFinite(actual) ? Math.round(actual * 100) / 100 : null,
    maxMs: spec.max,
    targetMs: spec.target ?? null,
    ok,
    warn: ok && spec.target != null && actual > spec.target,
  });
}

function loadJson(file) {
  const p = path.resolve(REPO_ROOT, file);
  if (!fs.existsSync(p)) throw new Error(`result not found: ${p}`);
  return JSON.parse(fs.readFileSync(p, 'utf8'));
}

function evaluateColdstart(file) {
  const d = loadJson(file);
  const stage = d.runs?.[0]?.stages?.['first-frame'];
  if (!stage) throw new Error(`no first-frame stage in ${file}`);
  pushCheck('coldstart.firstFrameMs', stage.ms, baseline.coldstart.firstFrameMs);
  return { file, firstFrameMs: stage.ms };
}

function evaluateInteraction(kind, file, spec) {
  const d = loadJson(file);
  for (const [vp, scenarios] of Object.entries(spec ?? {})) {
    const v = d.viewports?.[vp];
    if (!v) {
      checks.push({
        name: `${kind}.${vp}`,
        actualMs: null,
        maxMs: null,
        targetMs: null,
        ok: false,
        warn: false,
        note: 'viewport missing in result',
      });
      continue;
    }
    for (const [scenario, limits] of Object.entries(scenarios)) {
      const s = v.scenarios?.[scenario];
      const raf = s?.raf ?? s;
      if (!raf) {
        checks.push({
          name: `${kind}.${vp}.${scenario}`,
          actualMs: null,
          maxMs: null,
          targetMs: null,
          ok: false,
          warn: false,
          note: 'scenario missing in result',
        });
        continue;
      }
      pushCheck(`${kind}.${vp}.${scenario}.p95Ms`, raf.p95Ms, {
        max: limits.p95Ms,
      });
      if (limits.p99Ms != null) {
        pushCheck(`${kind}.${vp}.${scenario}.p99Ms`, raf.p99Ms, {
          max: limits.p99Ms,
        });
      }
    }
  }
  return { file };
}

const sources = {};
let error = null;
try {
  if (doRun) await runBenchmarks();
  if (coldstartPath) sources.coldstart = evaluateColdstart(coldstartPath);
  if (interactionPath) {
    sources.pocInteraction = evaluateInteraction(
      'pocInteraction',
      interactionPath,
      baseline.pocInteraction,
    );
  }
  if (shellPath) {
    sources.shellInteraction = evaluateInteraction(
      'shellInteraction',
      shellPath,
      baseline.shellInteraction,
    );
  }
} catch (e) {
  error = String(e?.message ?? e);
}

if (!error && checks.length === 0) {
  console.error(
    '[globe-perf-gate] no inputs: pass --coldstart/--interaction/--shell result JSON, or --run',
  );
  process.exit(2);
}

const failed = checks.filter((c) => !c.ok);
const warned = checks.filter((c) => c.warn);
const status = error ? 'error' : failed.length ? 'fail' : 'pass';

const report = {
  generatedAt: new Date().toISOString(),
  status,
  advisory,
  baseline: path.relative(REPO_ROOT, baselinePath).replaceAll('\\', '/'),
  baselineMeasuredAt: baseline.measuredAt ?? null,
  environment: baseline.environment ?? null,
  sources,
  summary: {
    total: checks.length,
    passed: checks.length - failed.length,
    failed: failed.length,
    warned: warned.length,
  },
  error,
  checks,
};

if (error) {
  console.error(`[globe-perf-gate] ERROR ${error}`);
} else {
  for (const c of checks) {
    if (c.note) {
      console.log(`  MISS  ${c.name} (${c.note})`);
      continue;
    }
    const mark = c.ok ? (c.warn ? 'WARN' : ' ok ') : 'FAIL';
    const target = c.targetMs != null ? `, target ${c.targetMs}` : '';
    console.log(
      `  ${mark}  ${c.name.padEnd(46)} ${String(c.actualMs).padStart(8)} ms <= ${c.maxMs} ms${target}`,
    );
  }
  console.log(
    `[globe-perf-gate] ${status.toUpperCase()} ${checks.length - failed.length}/${checks.length} checks` +
      ` (${warned.length} warn)${advisory ? ' [advisory]' : ''}`,
  );
}

fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, `${JSON.stringify(report, null, 2)}\n`);
console.log(`[globe-perf-gate] report: ${path.relative(REPO_ROOT, outPath)}`);

if (error) process.exit(2);
if (failed.length && !advisory) process.exit(1);
