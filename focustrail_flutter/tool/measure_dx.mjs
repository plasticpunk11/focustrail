#!/usr/bin/env node
// DX 基线测量（dev-iteration-speed-plan §P0-3）。
//
// 用法（从 focustrail_flutter/）：
//   node tool/measure_dx.mjs            # 自动测全部可测项
//   node tool/measure_dx.mjs --quick    # 跳过全量门禁（不含构建），只测快速项
//
// 输出到仓库根 docs/dx-baseline.md。
//
// 设计原则：
// - 只自动测「能被机器可靠计时」的项；热重载 P50 必须人工盯界面，脚本不编造，
//   只在报告里留手工栏位与测量步骤（见 §9.1 / §13.4）。
// - 所有 flutter 调用走受控 SDK（FOCUSTRAIL_FLUTTER_SDK 或默认 D:/flutter-3.47.9），
//   与 run_gates.mjs 同源；run_gates 子调用继承同一环境变量。
// - 步骤串行，绝不并发两个 flutter test/build（run_gates 注释的 P7 教训）。
// - 每步独立超时；失败的步骤记 FAIL 并继续其余测量，最后汇总。

import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const flutterRoot = path.resolve(here, '..');
const repoRoot = path.resolve(flutterRoot, '..');
const reportPath = path.join(repoRoot, 'docs', 'dx-baseline.md');
const logDir = path.join(flutterRoot, 'gates_log');
mkdirSync(logDir, { recursive: true });

const sdkRoot = process.env.FOCUSTRAIL_FLUTTER_SDK || 'D:/flutter-3.47.9';
const FLUTTER = process.env.FLUTTER_BIN || path.join(sdkRoot, 'bin', 'flutter.bat');
const NODE = process.execPath;
const quick = process.argv.includes('--quick');
const tempDir =
  process.env.FOCUSTRAIL_TEMP ||
  (process.platform === 'win32' && existsSync('D:/') ? 'D:/tmp-flutter' : null);
if (tempDir) mkdirSync(tempDir, { recursive: true });
const childEnv = tempDir ? { ...process.env, TEMP: tempDir, TMP: tempDir } : process.env;

// 从 SDK 的 version.json 读版本（毫秒级），用于报告抬头；读不到就标 unknown。
function sdkVersion() {
  try {
    const f = path.join(path.dirname(FLUTTER), 'cache', 'flutter.version.json');
    const j = JSON.parse(readFileSync(f, 'utf8'));
    return `${j.frameworkVersion} / Dart ${j.dartSdkVersion}`;
  } catch {
    return 'unknown';
  }
}

function run(name, cmd, args, timeoutMs) {
  const started = Date.now();
  const stamp = new Date().toISOString().replace(/[:.]/g, '-');
  const logFile = path.join(logDir, `${stamp}-measure-${name}.log`);
  return new Promise((resolve) => {
    const full = [cmd, ...args].map((p) => (/\s/.test(p) ? `"${p}"` : p)).join(' ');
    // 用 shell 执行整条命令：node.exe 路径含空格时，手动拼 cmd /c 参数会被转义破坏。
    const child = spawn(full, { cwd: flutterRoot, shell: true, env: childEnv });
    let out = '';
    const collect = (c) => {
      out += c.toString();
    };
    child.stdout.on('data', collect);
    child.stderr.on('data', collect);
    let timedOut = false;
    const timer = setTimeout(() => {
      timedOut = true;
      out += '\n[measure_dx] TIMEOUT\n';
      spawn('taskkill', ['/pid', String(child.pid), '/T', '/F']);
    }, timeoutMs);
    child.on('exit', (code) => {
      clearTimeout(timer);
      out += `\n[measure_dx] exit=${code}\n`;
      writeFileSync(logFile, out);
      // 失败时抓日志里的阶段标记，让报告能说清「卡在哪一步」，而不是笼统 FAIL。
      const stage = [...out.matchAll(/=== ([a-z-]+): (OK|FAIL)[^\n]*/g)].map(
        (m) => `${m[1]}=${m[2]}`,
      );
      const changed = out.match(/Formatted \d+ files? \((\d+) changed\)/);
      let reason = '';
      if (changed && Number(changed[1]) > 0) {
        reason = `format-check 发现 ${changed[1]} 个未格式化文件（多为工作树在途改动，非 P0 引入）`;
      } else if (stage.length) {
        reason = `失败阶段：${stage.join(', ')}`;
      } else if (timedOut) {
        reason = '超时（疑似 flutter test/build 挂起，见 run_gates P7 注释）';
      }
      resolve({
        name,
        ok: code === 0 && !timedOut,
        seconds: (Date.now() - started) / 1000,
        timedOut,
        reason,
        log: path.relative(repoRoot, logFile),
      });
    });
  });
}

const steps = [
  { name: 'analyze', cmd: FLUTTER, args: ['analyze', '--no-pub'], timeoutMs: 420_000 },
  {
    name: 'single-test',
    cmd: FLUTTER,
    args: ['test', '--no-pub', 'test/core/widgets/bottom_nav_test.dart'],
    timeoutMs: 300_000,
  },
  {
    name: 'smoke',
    cmd: NODE,
    args: ['tool/run_gates.mjs', '--smoke'],
    timeoutMs: 300_000,
  },
];
if (!quick) {
  steps.push({
    name: 'gates-no-build',
    cmd: NODE,
    args: ['tool/run_gates.mjs', '--skip-builds'],
    timeoutMs: 1_200_000,
  });
}

console.log(`[measure_dx] SDK=${sdkVersion()}  steps=${steps.map((s) => s.name).join(', ')}`);
const results = [];
for (const s of steps) {
  const r = await run(s.name, s.cmd, s.args, s.timeoutMs);
  results.push(r);
  console.log(
    `[measure_dx] ${r.name}: ${r.ok ? 'OK' : 'FAIL'}${r.timedOut ? ' (timeout)' : ''} ${r.seconds.toFixed(1)}s  log=${r.log}`,
  );
}

const targets = {
  analyze: '≤25s',
  'single-test': '≤20s',
  smoke: '<60s',
  'gates-no-build': '不设目标（只在提交前跑）',
};
const labels = {
  analyze: 'analyze --no-pub',
  'single-test': '单文件测试 bottom_nav_test.dart',
  smoke: '日常验证 --smoke（3 文件）',
  'gates-no-build': '全量门禁（不含构建）',
};
const verdict = (r) => {
  if (!r.ok) return `未通过${r.reason ? `（${r.reason.split('（')[0]}）` : ''}`;
  if (r.name === 'analyze') return r.seconds <= 25 ? '达标' : '未达标';
  if (r.name === 'single-test') return r.seconds <= 20 ? '达标' : '未达标';
  if (r.name === 'smoke') return r.seconds < 60 ? '达标' : '未达标';
  return '已记录';
};
const sec = (r) => (r.ok ? `${r.seconds.toFixed(1)}s` : `FAIL(${r.seconds.toFixed(1)}s)`);

const now = new Date().toISOString();
const rows = results
  .map(
    (r) =>
      `| ${labels[r.name]} | ${sec(r)} | ${targets[r.name]} | ${verdict(r)} | ${r.log} |`,
  )
  .join('\n');
const missed = results.filter((r) => !r.ok);
const missedLines = missed
  .map((r) => `- **${r.name}**：${r.reason || '未知原因'}（${r.log}）`)
  .join('\n');

const report = `# DX 基线（自动生成）

> 测量时间：${now}
> SDK：${sdkVersion()}
> 生成命令：\`node tool/measure_dx.mjs${quick ? ' --quick' : ''}\`（在 \`focustrail_flutter/\` 下）
> 本文件的自动测量段由脚本覆盖生成；**手工项（热重载）重跑不会被脚本填充，请勿把手工数据写在此文件内**。

## 自动测量（机器计时，可复现）

| 指标 | 实测 | 目标（§9.1） | 判定 | 日志 |
|---|---|---|---|---|
${rows}

## 需人工测量（脚本不自动填，绝不编造）

| 指标 | 值 | 测量方法 |
|---|---|---|
| 热重载 P50（5 次） | 待测 | \`tool\\use-flutter.cmd run -d chrome\` 后改一行 Dart，秒表记「保存→界面更新」5 次取中位数 |
| 热重载 P90 | 待测 | 同上，取第 90 百分位 |
| 连续 3 次热重载 SDK 指纹 | 待测 | 每次后看 \`.dart_tool/version\` 是否恒为 3.47.9（P0-2 已用 analyze 连续验证通过） |

## 口径说明

- \`gates-no-build\` = \`run_gates --skip-builds\`：跑 analyze/format/check-layers/tests/golden，**不含** web/apk 构建；串行执行。
- \`--quick\` 会跳过 \`gates-no-build\`，日常只跑前三项。
- 热重载无法由脚本可靠计时（需人工观察界面更新时刻），故不自动测量；在 P0-3 手工填入前，任何「整体提速 X%」都不成立（§13.4）。
- ⚠️ 环境噪音：若日志出现 \`磁盘空间不足 / errno 112 / output.dill writeFrom failed\`，说明 C 盘写满导致 dart 编译器失败，\`flutter test\` 会卡在 loading 后超时——本轮数字全部作废。先释放磁盘空间再重测。判定以「达标/未达标」为准，跨轮对比须在相近负载下多测取中位数，勿用单轮数字推导趋势（§9.1 / §13.4）。
${missedLines ? `\n## 未通过步骤（本轮）\n\n${missedLines}\n\n> ⚠️ 上述步骤未通过，数字仅供参考，勿作为达标基线。修好后重跑脚本覆盖本文件。\n` : ''}`;

mkdirSync(path.dirname(reportPath), { recursive: true });
writeFileSync(reportPath, report);
console.log(`[measure_dx] 报告已写入 ${path.relative(repoRoot, reportPath)}`);
process.exitCode = missed.length ? 1 : 0;
