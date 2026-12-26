#!/usr/bin/env node
// P0-P11 gate runner (shadcn migration plan §10.1).
//
// Usage (from focustrail_flutter/):
//   node tool/run_gates.mjs [--fast] [--smoke] [--changed] [--skip-golden] [--skip-builds] [--no-cache]
//
// - --fast: 3 smoke test files only; fastest inner loop (no lint/analyze/golden/builds).
// - --smoke: daily check; parallel pure-Dart lint (format/layers/fn-scan/i18n) + smoke tests,
//   skips analyze/golden/builds. Analyze runs in --skip-builds and CI.
// - --changed: lint + analyze + tests selected from changed files (only when changes are
//   confined to one feature; otherwise falls back to the full suite). Skips golden/builds.
// - --skip-golden: full non-golden suite + lint + analyze, useful when only logic changed.
// - --skip-builds: full tests + golden + lint + analyze, but no Web/Android build.
// - --no-cache: force lint/analyze/golden even when their input fingerprint is unchanged.
//   Lint/analyze/golden results are cached by input fingerprint in gates_log/.stamps.json;
//   only non-code changes (docs etc.) skip the whole run.
//
// - Runs flutter steps SEQUENTIALLY. Never run two `flutter test`/`build`
//   processes at once: concurrent runs contend on the .dart_tool build
//   lock and can hang a sibling run (observed 2026-11-26, P7).
//   Pure-Dart checks (format/check-layers/fn-scan/i18n) are read-only and run in parallel.
// - Every step has its own timeout and writes a full log under
//   gates_log/. A hung step (e.g. `flutter test` stuck at "loading")
//   is killed at the timeout; the golden step retries ONCE on timeout.
// - Test/analyze steps pass --no-pub; pub-get only runs when package_config is
//   missing or older than pubspec.yaml/pubspec.lock.
// - Child processes get TEMP/TMP on D: when available (C: is nearly full).

import { spawn, spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import {
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  statSync,
  writeFileSync,
} from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { getChangedFiles, selectChangedTests } from './changed_tests.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const flutterRoot = path.resolve(here, '..');
const repoRoot = path.resolve(flutterRoot, '..');
const logDir = path.join(flutterRoot, 'gates_log');
mkdirSync(logDir, { recursive: true });

const EXPECTED_VERSION = '3.47.9';
const isWindows = process.platform === 'win32';

function findOnPath(names) {
  const pathEnv = process.env.PATH || process.env.Path || '';
  for (const dir of pathEnv.split(path.delimiter).filter(Boolean)) {
    for (const name of names) {
      const candidate = path.join(dir, name);
      if (existsSync(candidate)) return candidate;
    }
  }
  return null;
}

// SDK 解析顺序（跨平台）：
// 1. FOCUSTRAIL_FLUTTER_SDK 指向 SDK 根目录（与 use-flutter.* 同名）；
// 2. FLUTTER_BIN / DART_BIN 显式覆盖；
// 3. PATH 上的 flutter / dart（从 flutter 位置反推 SDK 根目录）。
// 无论哪种来源都会被下面的版本预检拦下不匹配的 SDK。
function resolveTools() {
  const exe = (name) => (isWindows ? `${name}.bat` : name);
  let flutterBin = process.env.FLUTTER_BIN || '';
  let dartBin = process.env.DART_BIN || '';
  const sdkRoot = process.env.FOCUSTRAIL_FLUTTER_SDK;
  if (sdkRoot) {
    if (!flutterBin) flutterBin = path.join(sdkRoot, 'bin', exe('flutter'));
    if (!dartBin) dartBin = path.join(sdkRoot, 'bin', exe('dart'));
  }
  if (!flutterBin) {
    flutterBin = findOnPath([exe('flutter'), 'flutter']) || '';
  }
  if (!dartBin && flutterBin) {
    const sibling = path.join(path.dirname(flutterBin), exe('dart'));
    if (existsSync(sibling)) dartBin = sibling;
  }
  if (!dartBin) {
    dartBin = findOnPath([exe('dart'), 'dart']) || '';
  }
  return { flutterBin, dartBin };
}

const { flutterBin: FLUTTER, dartBin: DART } = resolveTools();

// ——— SDK 版本预检（P0-1）—————————————————————————————
// 目的：让"用错 SDK"在 0 步就失败，而不是跑到一半才发现缓存指纹分叉、
// 产生一次全量重编。只读 version.json（毫秒级），不启动 flutter（秒级）。
function readFrameworkVersion(flutterBin) {
  // <sdk>/bin/flutter.bat -> <sdk>/bin/cache/flutter.version.json
  const versionFile = path.join(path.dirname(flutterBin), 'cache', 'flutter.version.json');
  if (!existsSync(versionFile)) return null;
  try {
    return JSON.parse(readFileSync(versionFile, 'utf8')).frameworkVersion || null;
  } catch {
    return null;
  }
}

function preflight() {
  const failures = [];
  if (!FLUTTER || !existsSync(FLUTTER)) {
    failures.push(`未找到 flutter 可执行文件（${FLUTTER || '空'}）。请设置 FOCUSTRAIL_FLUTTER_SDK 指向 ${EXPECTED_VERSION} SDK 根目录，或把 flutter 加入 PATH。`);
  }
  if (!DART || !existsSync(DART)) {
    failures.push(`未找到 dart 可执行文件（${DART || '空'}）。请设置 FOCUSTRAIL_FLUTTER_SDK 指向 ${EXPECTED_VERSION} SDK 根目录，或把 dart 加入 PATH。`);
  }
  const fv = FLUTTER && existsSync(FLUTTER) ? readFrameworkVersion(FLUTTER) : null;
  if (!fv && FLUTTER && existsSync(FLUTTER)) {
    failures.push(`无法读取 SDK 版本文件（${path.join(path.dirname(FLUTTER), 'cache', 'flutter.version.json')}），请确认 FOCUSTRAIL_FLUTTER_SDK 指向完整安装的 3.47.9 SDK。`);
  } else if (fv && !fv.startsWith(EXPECTED_VERSION)) {
    const hint = process.env.FOCUSTRAIL_FLUTTER_SDK
      ? `FOCUSTRAIL_FLUTTER_SDK 当前指向 ${process.env.FOCUSTRAIL_FLUTTER_SDK}（${fv}），请改为 ${EXPECTED_VERSION} SDK 根目录`
      : isWindows
        ? `请设置 FOCUSTRAIL_FLUTTER_SDK 指向 ${EXPECTED_VERSION} SDK 根目录，或用 tool/use-flutter.cmd`
        : `请设置 FOCUSTRAIL_FLUTTER_SDK 指向 ${EXPECTED_VERSION} SDK 根目录，或把该 SDK 的 bin 放到 PATH 前面`;
    failures.push(`FLUTTER 解析到 ${fv}，期望 ${EXPECTED_VERSION}。${hint}。`);
  }
  // dart 必须与 flutter 同属一个 SDK，否则 analyze/format 与 test 用不同工具链。
  const dartDir = DART ? path.dirname(DART).toLowerCase() : '';
  const flutterDir = FLUTTER ? path.dirname(FLUTTER).toLowerCase() : '';
  if (dartDir && flutterDir && dartDir !== flutterDir) {
    failures.push(`DART 与 FLUTTER 来自不同目录（${path.dirname(DART)} vs ${path.dirname(FLUTTER)}），请统一 SDK。`);
  }
  // .dart_tool/version 是上次 pub get / build 写入的 SDK 指纹；不一致即会触发全量重编。
  const dotToolVersion = path.join(flutterRoot, '.dart_tool', 'version');
  if (existsSync(dotToolVersion)) {
    const cached = readFileSync(dotToolVersion, 'utf8').trim();
    if (cached && cached !== EXPECTED_VERSION) {
      failures.push(`.dart_tool/version=${cached}，期望 ${EXPECTED_VERSION}（缓存指纹会分叉；确认用对 SDK 后可删 .dart_tool 重建）。`);
    }
  }
  if (failures.length) {
    console.error('[run_gates] SDK 预检失败：');
    for (const f of failures) console.error('  - ' + f);
    process.exit(2);
  }
  console.log(`[run_gates] SDK 预检通过：${fv}（${path.dirname(FLUTTER)}，${process.platform}）`);
}

preflight();

const skipBuilds = process.argv.includes('--skip-builds');
const fast = process.argv.includes('--fast');
const smoke = process.argv.includes('--smoke');
const changed = process.argv.includes('--changed');
const noCache = process.argv.includes('--no-cache');
const quick = smoke || fast;
const skipGolden = process.argv.includes('--skip-golden') || quick || changed;
const smokeTests = [
  'test/core/widgets/bottom_nav_test.dart',
  'test/features/navigation_test.dart',
  'test/widget_test.dart',
];
// 显式列出 golden 入口：`--tags golden` 会先加载/编译全部测试入口。
// 只有这 5 个文件带 @Tags(['golden'])；其余 matchesGoldenFile 调用被
// JOURNAL_PREVIEW 等 fromEnvironment 开关挡住，默认不执行。
const goldenTests = [
  'test/golden/visual_baseline_test.dart',
  'test/golden/schedule_golden_test.dart',
  'test/golden/locale_golden_test.dart',
  'test/golden/globe_transition_golden_test.dart',
  'test/features/journal/passport_golden_test.dart',
];
const smokeJobs = process.env.FOCUSTRAIL_SMOKE_JOBS || '1';
const goldenJobs = process.env.FOCUSTRAIL_GOLDEN_JOBS || '1';
const testJobs = process.env.FOCUSTRAIL_TEST_JOBS;

function needsPubGet() {
  const packageConfig = path.join(flutterRoot, '.dart_tool', 'package_config.json');
  if (!existsSync(packageConfig)) return true;
  const configMtime = statSync(packageConfig).mtimeMs;
  for (const file of ['pubspec.yaml', 'pubspec.lock']) {
    const p = path.join(flutterRoot, file);
    if (existsSync(p) && statSync(p).mtimeMs > configMtime) return true;
  }
  return false;
}

// ——— 输入指纹缓存（减少重复检查频率）—————————————————————
// lint（format/layers/fn-scan/i18n）与 analyze 都是只读检查；输入文件内容没变时
// 重复跑只是白付固定成本。指纹按文件内容计算（不是 mtime），改过再改回也会重跑。
const stampFile = path.join(logDir, '.stamps.json');
function loadStamps() {
  try {
    return JSON.parse(readFileSync(stampFile, 'utf8'));
  } catch {
    return {};
  }
}
function saveStamp(key, value) {
  const stamps = loadStamps();
  stamps[key] = value;
  writeFileSync(stampFile, JSON.stringify(stamps, null, 2));
}
const TEXT_EXT = new Set(['.dart', '.mjs', '.js', '.txt', '.yaml', '.yml', '.json', '.arb']);
function collectFiles(dir, out, includeBinary) {
  if (!existsSync(dir)) return;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, entry.name);
    if (entry.isDirectory()) collectFiles(p, out, includeBinary);
    else if (entry.isFile() && (includeBinary || TEXT_EXT.has(path.extname(entry.name)))) {
      out.push(p);
    }
  }
}
function fingerprint(roots, { includeBinary = false } = {}) {
  const files = [];
  for (const root of roots) {
    const p = path.join(flutterRoot, root);
    if (!existsSync(p)) continue;
    if (statSync(p).isDirectory()) collectFiles(p, files, includeBinary);
    else files.push(p);
  }
  files.sort();
  const hash = createHash('sha256');
  for (const file of files) {
    hash.update(path.relative(flutterRoot, file));
    hash.update('\0');
    if (TEXT_EXT.has(path.extname(file))) {
      hash.update(readFileSync(file));
    } else {
      const st = statSync(file);
      hash.update(`${st.size}:${st.mtimeMs}`);
    }
    hash.update('\0');
  }
  return hash.digest('hex');
}
const lintFingerprint = fingerprint([
  'lib',
  'test',
  'tool',
  'pubspec.yaml',
  'pubspec.lock',
  'analysis_options.yaml',
]);
const analyzeFingerprint = lintFingerprint;
const goldenFingerprint = fingerprint(
  ['lib', 'test', 'assets', 'shaders', 'pubspec.yaml', 'pubspec.lock'],
  { includeBinary: true },
);

// 只改了 docs/ 等非代码路径时，整套门禁没有意义：直接跳过。
function onlyNonCodeChanges() {
  const r = spawnSync('git', ['status', '--porcelain'], { cwd: repoRoot, encoding: 'utf8' });
  if (r.status !== 0) return false;
  const paths = r.stdout
    .split('\n')
    .filter(Boolean)
    .map((line) => line.slice(3).trim().replace(/^"|"$/g, ''));
  if (paths.length === 0) return false;
  return paths.every(
    (p) =>
      !p.startsWith('focustrail_flutter/') &&
      !p.startsWith('tools/') &&
      p !== '.github/workflows/flutter-ci.yml',
  );
}
if (onlyNonCodeChanges()) {
  console.log('[run_gates] 当前只有非代码改动（docs 等），跳过门禁。');
  process.exit(0);
}

const tempDir =
  process.env.FOCUSTRAIL_TEMP ||
  (process.platform === 'win32' && existsSync('D:/') ? 'D:/tmp-flutter' : null);
if (tempDir) mkdirSync(tempDir, { recursive: true });
const childEnv = tempDir ? { ...process.env, TEMP: tempDir, TMP: tempDir } : process.env;

function runStep(step) {
  const stepStartedAt = Date.now();
  return new Promise((resolve) => {
    const stamp = new Date().toISOString().replace(/[:.]/g, '-');
    const logFile = path.join(logDir, `${stamp}-${step.name}.log`);
    // Windows 通过 cmd.exe 运行 .bat；类 Unix 直接 spawn 可执行文件并建进程组，
    // 以便超时时整组杀掉（等价于 taskkill /T /F）。
    const child = isWindows
      ? spawn(
          process.env.ComSpec || 'cmd.exe',
          [
            '/d',
            '/s',
            '/c',
            [step.cmd, ...step.args]
              .map((part) => (part.includes(' ') ? `"${part}"` : part))
              .join(' '),
          ],
          { cwd: flutterRoot, env: childEnv },
        )
      : spawn(step.cmd, step.args, {
          cwd: flutterRoot,
          env: childEnv,
          detached: true,
        });

    let output = '';
    const collect = (chunk) => {
      output += chunk.toString();
    };
    child.stdout.on('data', collect);
    child.stderr.on('data', collect);

    let timedOut = false;
    const timer = setTimeout(() => {
      timedOut = true;
      output += `\n[run_gates] TIMEOUT after ${step.timeoutMs / 1000}s, killing process tree.\n`;
      if (isWindows) {
        spawn('taskkill', ['/pid', String(child.pid), '/T', '/F']);
      } else {
        try {
          process.kill(-child.pid, 'SIGKILL');
        } catch {
          child.kill('SIGKILL');
        }
      }
    }, step.timeoutMs);

    child.on('exit', (code) => {
      clearTimeout(timer);
      output += `\n[run_gates] exit=${code}\n`;
      writeFileSync(logFile, output);
      const tail = output.split('\n').filter(Boolean).slice(-6).join('\n');
      resolve({
        code,
        timedOut,
        tail,
        logFile,
        elapsedMs: Date.now() - stepStartedAt,
      });
    });
  });
}

// Pure-Dart checks are read-only and independent: run them concurrently.
function runParallel(name, checks) {
  const startedAt = Date.now();
  return Promise.all(checks.map((check) => runStep(check))).then((results) => {
    const failed = results.filter((r) => r.code !== 0 || r.timedOut);
    const ok = failed.length === 0;
    const elapsedMs = Date.now() - startedAt;
    for (const [i, r] of results.entries()) {
      console.log(
        `  - ${checks[i].name}: ${r.code === 0 && !r.timedOut ? 'OK' : 'FAIL'} (${(r.elapsedMs / 1000).toFixed(1)}s)`,
      );
    }
    return {
      name,
      ok,
      elapsedMs,
      tail: failed.length ? failed.map((r) => r.tail).join('\n---\n') : '',
      logFile: failed.length ? failed[0].logFile : results[0].logFile,
    };
  });
}

const steps = [];
if (needsPubGet()) {
  steps.push({ name: 'pub-get', cmd: FLUTTER, args: ['pub', 'get'], timeoutMs: 180_000 });
} else {
  console.log('[run_gates] package_config 已是最新，跳过 pub-get');
}

if (!fast) {
  const lintChecks = [
    {
      name: 'format-check',
      cmd: DART,
      args: ['format', '--output=none', '--set-exit-if-changed', 'lib', 'test', 'tool'],
      timeoutMs: 180_000,
    },
    {
      name: 'check-layers',
      cmd: DART,
      args: ['tool/check_layers.dart'],
      timeoutMs: 120_000,
    },
    {
      name: 'fn-scan',
      cmd: DART,
      args: ['tool/fn_scan.dart', '--max-lines=200'],
      timeoutMs: 120_000,
    },
    {
      name: 'i18n',
      cmd: DART,
      args: ['run', 'tool/i18n.dart'],
      timeoutMs: 240_000,
    },
  ];
  if (!smoke) {
    lintChecks.push({
      name: 'i18n-content',
      cmd: DART,
      args: ['run', 'tool/i18n.dart', 'check-content'],
      timeoutMs: 240_000,
    });
  }
  const stamps = loadStamps();
  if (!noCache && stamps.lint === lintFingerprint) {
    console.log('[run_gates] lint 输入未变化，跳过（--no-cache 可强制重跑）');
  } else {
    steps.push({ name: 'lint', parallel: lintChecks, stampKey: 'lint', stampValue: lintFingerprint });
  }
  if (!smoke) {
    if (!noCache && stamps.analyze === analyzeFingerprint) {
      console.log('[run_gates] analyze 输入未变化，跳过（--no-cache 可强制重跑）');
    } else {
      steps.push({
        name: 'analyze',
        cmd: FLUTTER,
        args: ['analyze', '--no-pub'],
        timeoutMs: 420_000,
        stampKey: 'analyze',
        stampValue: analyzeFingerprint,
      });
    }
  }
}

let selectedTests = null;
if (changed) {
  const changedFiles = process.env.FOCUSTRAIL_CHANGED_FILES
    ? process.env.FOCUSTRAIL_CHANGED_FILES.split(',').map((p) => p.trim()).filter(Boolean)
    : getChangedFiles(repoRoot);
  if (changedFiles.length === 0) {
    console.log('[run_gates] --changed 未发现改动，回退全量测试');
  } else {
    const selection = selectChangedTests(flutterRoot, changedFiles);
    if (selection.fallback) {
      console.log(`[run_gates] --changed 回退全量测试：${selection.reason}`);
    } else {
      selectedTests = selection.tests;
      console.log(
        `[run_gates] --changed 选中 ${selectedTests.length} 个测试（feature=${selection.feature}）：`,
      );
      for (const t of selectedTests) console.log(`  - ${t}`);
    }
  }
}

steps.push({
  name: 'tests',
  cmd: FLUTTER,
  args: quick
    ? ['test', '--no-pub', '-j', smokeJobs, ...smokeTests]
    : selectedTests
      ? ['test', '--no-pub', '-j', smokeJobs, ...selectedTests]
      : [
          'test',
          '--no-pub',
          ...(testJobs ? ['-j', testJobs] : []),
          '--exclude-tags',
          'golden',
        ],
  timeoutMs: 900_000,
});

if (!skipGolden) {
  const stamps = loadStamps();
  if (!noCache && stamps.golden === goldenFingerprint) {
    console.log('[run_gates] golden 输入未变化，跳过（--no-cache 可强制重跑）');
  } else {
    steps.push({
      name: 'golden',
      cmd: FLUTTER,
      args: ['test', '--no-pub', '-j', goldenJobs, ...goldenTests],
      timeoutMs: 900_000,
      retryOnTimeout: true,
      stampKey: 'golden',
      stampValue: goldenFingerprint,
    });
  }
}

if (!skipBuilds && !quick && !changed) {
  steps.push(
    {
      name: 'build-web',
      cmd: FLUTTER,
      args: ['build', 'web', '--release'],
      timeoutMs: 1_800_000,
    },
    {
      name: 'build-apk',
      cmd: FLUTTER,
      args: ['build', 'apk', '--debug'],
      timeoutMs: 2_400_000,
    },
  );
}

const results = [];
let aborted = false;
const startedAt = Date.now();

for (const step of steps) {
  let result = step.parallel ? await runParallel(step.name, step.parallel) : await runStep(step);
  if (result.timedOut && step.retryOnTimeout) {
    console.log(`[run_gates] ${step.name} timed out; retrying once...`);
    result = await runStep(step);
  }
  const ok = result.ok !== undefined ? result.ok : result.code === 0 && !result.timedOut;
  results.push({ name: step.name, ok });
  console.log(
    `\n=== ${step.name}: ${ok ? 'OK' : 'FAIL'} (${(result.elapsedMs / 1000).toFixed(1)}s) ===`,
  );
  if (result.tail) console.log(result.tail);
  if (result.logFile) console.log(`log: ${result.logFile}`);
  if (!ok) {
    // Fatal: later steps depend on earlier ones passing.
    aborted = true;
    break;
  }
  if (step.stampKey) saveStamp(step.stampKey, step.stampValue);
}

const failed = results.filter((r) => !r.ok);
console.log(
  `\n[run_gates] ${
    failed.length === 0
      ? 'ALL GATES PASSED'
      : `FAILED: ${failed.map((r) => r.name).join(', ')}`
  } (${((Date.now() - startedAt) / 1000).toFixed(1)}s)`,
);
process.exitCode = failed.length === 0 ? 0 : 1;
