#!/usr/bin/env node
// P0-P11 gate runner (shadcn migration plan §10.1).
//
// Usage (from focustrail_flutter/):
//   node tool/run_gates.mjs [--fast] [--smoke] [--changed] [--skip-golden] [--skip-builds] [--no-cache]
//
// - --fast: 3 smoke test files only; fastest inner loop (no lint/analyze/golden/builds).
// - --smoke: daily check; parallel pure-Dart lint (format/layers/fn-scan/i18n) + smoke tests,
//   skips analyze/golden/builds. Analyze runs in --skip-builds and CI.
// - --changed: lint + analyze + deterministic incrementally selected tests (ADR-0012);
//   falls back to the full suite when the dual cap (40% files / 35% cases) is hit.
//   Optionally accepts --changed-from <git-ref> to replay a batch diff.
// - --skip-golden: full non-golden suite + lint + analyze, useful when only logic changed.
// - --skip-builds: full tests + golden + lint + analyze, but no Web/Android build.
// - --no-cache: force lint/analyze/golden even when their input fingerprint is unchanged.
//   Lint/analyze/golden results are cached by input fingerprint in gates_log/.stamps.json;
//   only non-code changes (docs etc.) skip the whole run.
//
// - Runs flutter steps SEQUENTIALLY. Never run two `flutter test`/`build`
//   processes at once: concurrent runs contend on the .dart_tool build
//   lock and can hang a sibling run (observed 2026-11-26, P7).
// - Pure-Dart checks also run serially by default on low-memory Windows hosts
//   (ADR-0012 §3): 7GB RAM + build hooks OOM under parallelism. Override with
//   FOCUSTRAIL_LINT_JOBS. Completion sentinels cut short the known Dart VM
//   exit hang after output has already been produced.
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
  statfsSync,
  statSync,
  writeFileSync,
} from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { getChangedFiles, getGoldenReachableTestFiles, selectChangedTests } from './changed_tests.mjs';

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
  // 资源预警（不阻断）：低内存 + 低磁盘余量是本机 Dart 子进程挂起/OOM 的主因。
  const warnings = [];
  const freeMb = Math.round(os.freemem() / 1024 / 1024);
  if (freeMb < 1536) {
    warnings.push(`可用物理内存 ${freeMb} MB（<1536 MB），Dart 并发易 OOM/退出挂起；建议关闭其他常驻应用`);
  }
  try {
    const fsStat = statfsSync(flutterRoot);
    const freeGb = (Number(fsStat.bavail) * Number(fsStat.bsize)) / 1024 ** 3;
    if (freeGb < 10) {
      warnings.push(`工作区所在盘仅剩 ${freeGb.toFixed(1)} GB（<10 GB），曾触发 ENOSPC；建议先清理 gates_log / build / D:/Temp`);
    }
  } catch {
    // 文件系统不支持 statfs 时跳过。
  }
  for (const w of warnings) console.warn(`[run_gates] 资源预警：${w}`);
}

preflight();

const skipBuilds = process.argv.includes('--skip-builds');
const fast = process.argv.includes('--fast');
const smoke = process.argv.includes('--smoke');
const changed = process.argv.includes('--changed');
const noCache = process.argv.includes('--no-cache');
const changedFromArg = process.argv.includes('--changed-from')
  ? process.argv[process.argv.indexOf('--changed-from') + 1]
  : null;
const quick = smoke || fast;
// --changed 不再无条件跳过 golden：由 goldenFingerprint 决定是否触发（ARB/UI 改动需要本地 golden）。
const skipGolden = process.argv.includes('--skip-golden') || quick;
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
// golden 指纹：lib/assets/shaders/pubspec 全量保留（零漏判），
// test/ 只纳入 golden 入口的传递依赖文件，避免普通测试文件改动白跑 53–65s golden。
const goldenTestFiles = getGoldenReachableTestFiles(flutterRoot, goldenTests);
const goldenFingerprint = fingerprint(
  ['lib', 'assets', 'shaders', 'pubspec.yaml', 'pubspec.lock', ...goldenTestFiles],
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

function killTree(child) {
  if (isWindows) {
    spawn('taskkill', ['/pid', String(child.pid), '/T', '/F']);
  } else {
    try {
      process.kill(-child.pid, 'SIGKILL');
    } catch {
      child.kill('SIGKILL');
    }
  }
}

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
    let settled = false;
    let lastOutputAt = Date.now();
    let sentinelTimer = null;
    let sentinelCode = 0;
    const idleTimeoutMs = step.idleTimeoutMs ?? (step.cmd === FLUTTER ? 300_000 : 90_000);
    const sentinelGraceMs = step.sentinelGraceMs ?? 5_000;

    const finish = (code, reason) => {
      if (settled) return;
      settled = true;
      clearTimeout(hardTimer);
      clearInterval(idleTimer);
      if (sentinelTimer) clearTimeout(sentinelTimer);
      output += `\n[run_gates] ${reason}${code !== null ? ` exit=${code}` : ''}\n`;
      if (/Out of memory|3221226505/.test(output)) {
        output +=
          '[run_gates] 诊断：Dart VM 内存不足（本机物理内存 7GB，可用 <1GB 时 analyzer JIT 易 OOM）；' +
          '请关闭其他常驻应用或释放 D 盘页面文件空间后重跑。\n';
      }
      writeFileSync(logFile, output);
      const tail = output.split('\n').filter(Boolean).slice(-6).join('\n');
      resolve({
        code,
        timedOut: reason === 'TIMEOUT' || reason === 'IDLE_TIMEOUT',
        sentinelCompleted: reason === 'SENTINEL',
        tail,
        logFile,
        elapsedMs: Date.now() - stepStartedAt,
      });
    };

    const collect = (chunk) => {
      output += chunk.toString();
      lastOutputAt = Date.now();
      if (step.completionSentinel && !sentinelTimer) {
        const m = step.completionSentinel.exec(output);
        if (m) {
          sentinelCode = step.sentinelExitCode
            ? step.sentinelExitCode(m)
            : 0;
          // 已打印完成标记但 Dart VM 在低内存 Windows 上可能不退出；给短宽限期后收树。
          sentinelTimer = setTimeout(() => {
            output += `\n[run_gates] 已完成输出但进程未退出（${sentinelGraceMs / 1000}s），按完成标记结束。\n`;
            killTree(child);
            finish(sentinelCode, 'SENTINEL');
          }, sentinelGraceMs);
        }
      }
    };
    child.stdout.on('data', collect);
    child.stderr.on('data', collect);

    const hardTimer = setTimeout(() => {
      output += `\n[run_gates] TIMEOUT after ${step.timeoutMs / 1000}s, killing process tree.\n`;
      killTree(child);
      finish(null, 'TIMEOUT');
    }, step.timeoutMs);

    const idleTimer = setInterval(() => {
      if (settled || sentinelTimer) return;
      if (Date.now() - lastOutputAt > idleTimeoutMs) {
        output += `\n[run_gates] IDLE_TIMEOUT after ${idleTimeoutMs / 1000}s without output, killing process tree.\n`;
        killTree(child);
        finish(null, 'IDLE_TIMEOUT');
      }
    }, 15_000);

    child.on('exit', (code) => finish(code, 'EXIT'));
  });
}

// 低内存 Windows 上纯 Dart 检查默认串行；可用 FOCUSTRAIL_LINT_JOBS 覆盖。
const lintJobs = Math.max(1, Number(process.env.FOCUSTRAIL_LINT_JOBS || 1));
async function runChecks(name, checks) {
  const startedAt = Date.now();
  const results = new Array(checks.length);
  let idx = 0;
  const worker = async () => {
    while (idx < checks.length) {
      const i = idx++;
      const r = await runStep(checks[i]);
      results[i] = r;
      const ok = r.code === 0 && !r.timedOut;
      console.log(
        `  - ${checks[i].name}: ${ok ? 'OK' : 'FAIL'} (${(r.elapsedMs / 1000).toFixed(1)}s${r.sentinelCompleted ? ', 完成哨兵收敛' : ''})`,
      );
    }
  };
  await Promise.all(Array.from({ length: Math.min(lintJobs, checks.length) }, worker));
  const failedIdx = results.flatMap((r, i) => (r.code !== 0 || r.timedOut ? [i] : []));
  return {
    name,
    ok: failedIdx.length === 0,
    elapsedMs: Date.now() - startedAt,
    tail: failedIdx.length ? failedIdx.map((i) => results[i].tail).join('\n---\n') : '',
    logFile: failedIdx.length ? results[failedIdx[0]].logFile : results[0].logFile,
    failedChecks: failedIdx.map((i) => checks[i]),
  };
}

// 本地 i18n 生成物新鲜度检查：重生成后比对内容指纹，避免未提交生成物时 git diff 假红。
async function runI18nFreshness() {
  const startedAt = Date.now();
  const targets = ['lib/l10n/generated', 'lib/l10n/arb/app_zh_XA.arb'];
  const before = fingerprint(targets, { includeBinary: true });
  const gen = await runStep({
    name: 'gen-l10n',
    cmd: FLUTTER,
    args: ['gen-l10n'],
    timeoutMs: 240_000,
    idleTimeoutMs: 180_000,
  });
  const pseudo = await runStep({
    name: 'pseudo-l10n',
    cmd: DART,
    // 无 analyzer 依赖的轻量脚本，避免低内存下编译 analyzer 触发 OOM。
    args: ['tool/i18n_pseudo.dart'],
    timeoutMs: 90_000,
    completionSentinel: /\[i18n\] 已生成伪语言/,
  });
  const after = fingerprint(targets, { includeBinary: true });
  const genOk = gen.code === 0 && !gen.timedOut;
  const pseudoOk = pseudo.code === 0 && !pseudo.timedOut;
  const fresh = before === after;
  const ok = genOk && pseudoOk && fresh;
  const hints = [];
  if (!genOk) hints.push('flutter gen-l10n 失败');
  if (!pseudoOk) hints.push('伪语言生成失败');
  if (!fresh) hints.push('生成物指纹不一致（请重新生成并同提交）');
  const tail = ok ? '' : `${hints.join('；')}\n${gen.tail}\n${pseudo.tail}`;
  return { name: 'i18n-freshness', ok, elapsedMs: Date.now() - startedAt, tail, logFile: pseudo.logFile };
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
      timeoutMs: 120_000,
      completionSentinel: /Formatted \d+ files \((\d+) changed\) in [\d.]+ seconds/,
      sentinelExitCode: (m) => (Number(m[1]) > 0 ? 1 : 0),
    },
    {
      name: 'check-layers',
      cmd: DART,
      args: ['tool/check_layers.dart'],
      timeoutMs: 90_000,
      completionSentinel: /\[check_layers\] ok:/,
    },
    {
      name: 'fn-scan',
      cmd: DART,
      args: ['tool/fn_scan.dart', '--max-lines=200'],
      timeoutMs: 90_000,
      completionSentinel: /\[fn_scan\] 单函数/,
    },
    {
      // 直接执行脚本而非 `dart run`：跳过 Dart 3.13 构建钩子；check-all 把基线与
      // 覆盖层校验合并到单次 VM/JIT，避免低内存 Windows 上两次 analyzer 编译 OOM。
      name: smoke ? 'i18n' : 'i18n-checks',
      cmd: DART,
      args: smoke ? ['tool/i18n.dart'] : ['tool/i18n.dart', 'check-all'],
      timeoutMs: 180_000,
      completionSentinel: smoke
        ? /\[i18n\] ok:/
        : /\[i18n\] ok:[\s\S]*\[check-content\] ok:/,
    },
  ];
  const stamps = loadStamps();
  if (!noCache && stamps.lint === lintFingerprint) {
    console.log('[run_gates] lint 输入未变化，跳过（--no-cache 可强制重跑）');
  } else {
    steps.push({ name: 'lint', checks: lintChecks, stampKey: 'lint', stampValue: lintFingerprint });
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
let changedSelection = null;
if (changed) {
  const changedFiles = process.env.FOCUSTRAIL_CHANGED_FILES
    ? process.env.FOCUSTRAIL_CHANGED_FILES.split(',').map((p) => p.trim()).filter(Boolean)
    : getChangedFiles(repoRoot, changedFromArg);
  if (changedFiles.length === 0) {
    changedSelection = { fallback: true, reason: '--changed 未发现改动，回退全量测试' };
  } else {
    changedSelection = selectChangedTests(flutterRoot, changedFiles, { goldenTests });
    if (!changedSelection.fallback) selectedTests = changedSelection.tests;
  }
  console.log(
    `[run_gates] --changed ${changedSelection.fallback ? '回退全量' : '增量选测'}：${changedSelection.reason ?? `选中 ${selectedTests.length} 个测试（feature=${changedSelection.feature}）`}`,
  );
  if (changedSelection.stats) {
    console.log(
      `[run_gates] 影响面：文件 ${changedSelection.stats.selectedFiles}/${changedSelection.stats.totalFiles} (${(changedSelection.stats.fileRatio * 100).toFixed(1)}%)，` +
        `用例约 ${changedSelection.stats.selectedCases}/${changedSelection.stats.totalCases} (${(changedSelection.stats.caseRatio * 100).toFixed(1)}%)`,
    );
  }
  if (changedSelection.hits?.length) {
    console.log('[run_gates] 命中映射：');
    for (const h of changedSelection.hits.slice(0, 20)) console.log(`  - ${h}`);
  }
  if (selectedTests) for (const t of selectedTests) console.log(`  - ${t}`);
  writeFileSync(path.join(logDir, '.changed-selection.json'), JSON.stringify(changedSelection, null, 2));
  if (changedSelection.i18nChecks?.length && !quick) {
    steps.push({ name: 'i18n-freshness', custom: runI18nFreshness });
  }
}

steps.push({
  name: 'tests',
  cmd: FLUTTER,
  args: quick
    ? ['test', '--no-pub', '-j', smokeJobs, ...smokeTests]
    : selectedTests
      ? ['test', '--no-pub', '-j', smokeJobs, '--exclude-tags', 'golden,manual', ...selectedTests]
      : [
          'test',
          '--no-pub',
          ...(testJobs ? ['-j', testJobs] : []),
          '--exclude-tags',
          'golden,manual',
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
  let result = step.custom
    ? await step.custom()
    : step.checks
      ? await runChecks(step.name, step.checks)
      : await runStep(step);
  // 并发 >1 时 lint 失败先串行重试一次，区分环境抖动与真实失败。
  if (step.checks && !result.ok && lintJobs > 1) {
    console.log(`[run_gates] ${step.name} 并发失败，串行重试失败项...`);
    const retry = await runChecks(`${step.name}-serial`, result.failedChecks);
    result = {
      ...result,
      ok: retry.ok,
      elapsedMs: result.elapsedMs + retry.elapsedMs,
      tail: retry.ok ? '' : retry.tail,
      logFile: retry.ok ? result.logFile : retry.logFile,
    };
  }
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
