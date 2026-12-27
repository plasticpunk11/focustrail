// 覆盖率门禁：解析 coverage/lcov.info，输出整体/手写/domain 覆盖率与 diff coverage。
// 用法：
//   node tool/check_coverage.mjs --min-domain=88.0
//   node tool/check_coverage.mjs --min-domain=88.0 --diff-base=origin/master
//   node tool/check_coverage.mjs --diff-base=origin/master --diff-min=80 --diff-fail
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

function parseArgs(argv) {
  const args = {
    minDomain: 88.0,
    diffBase: null,
    diffMin: 80,
    diffFail: false,
    lcov: path.join(root, 'coverage', 'lcov.info'),
  };
  for (const raw of argv) {
    if (raw === '--diff-fail') {
      args.diffFail = true;
    } else if (raw === '--help' || raw === '-h') {
      console.log(
        '用法: node tool/check_coverage.mjs [--min-domain=88.0] [--diff-base=origin/master] [--diff-min=80] [--diff-fail] [--lcov=coverage/lcov.info]',
      );
      process.exit(0);
    } else if (raw.startsWith('--min-domain=')) {
      args.minDomain = Number(raw.slice('--min-domain='.length));
    } else if (raw.startsWith('--diff-base=')) {
      args.diffBase = raw.slice('--diff-base='.length);
    } else if (raw.startsWith('--diff-min=')) {
      args.diffMin = Number(raw.slice('--diff-min='.length));
    } else if (raw.startsWith('--lcov=')) {
      args.lcov = path.resolve(process.cwd(), raw.slice('--lcov='.length));
    } else {
      console.error(`[coverage] 未知参数: ${raw}`);
      process.exit(2);
    }
  }
  if (!Number.isFinite(args.minDomain) || args.minDomain < 0 || args.minDomain > 100) {
    console.error(`[coverage] --min-domain 非法: ${args.minDomain}`);
    process.exit(2);
  }
  if (!Number.isFinite(args.diffMin) || args.diffMin < 0 || args.diffMin > 100) {
    console.error(`[coverage] --diff-min 非法: ${args.diffMin}`);
    process.exit(2);
  }
  return args;
}

function normalizePath(file) {
  let normalized = file.replaceAll('\\', '/');
  if (normalized.startsWith('./')) normalized = normalized.slice(2);
  if (path.isAbsolute(normalized)) {
    const rel = path.relative(root, normalized).replaceAll('\\', '/');
    if (!rel.startsWith('..')) normalized = rel;
  }
  return normalized;
}

function parseLcov(file) {
  const records = new Map();
  let current = null;
  for (const rawLine of fs.readFileSync(file, 'utf8').split(/\r?\n/)) {
    const line = rawLine.trim();
    if (line.startsWith('SF:')) {
      current = new Map();
      records.set(normalizePath(line.slice(3)), current);
    } else if (line.startsWith('DA:') && current) {
      const [lineNo, hits] = line.slice(3).split(',');
      const n = Number(lineNo);
      const h = Number(hits);
      if (Number.isFinite(n) && Number.isFinite(h)) current.set(n, h);
    } else if (line === 'end_of_record') {
      current = null;
    }
  }
  return records;
}

function isGenerated(file) {
  return file.startsWith('lib/l10n/generated/') || file.endsWith('.g.dart');
}

function layerOf(file) {
  if (file.startsWith('lib/domain/')) return 'domain';
  if (file.startsWith('lib/data/')) return 'data';
  if (file.startsWith('lib/core/')) return 'core';
  if (file.startsWith('lib/shared/')) return 'shared';
  if (file.startsWith('lib/features/')) return 'features';
  if (file.startsWith('lib/app/')) return 'app';
  if (file.startsWith('lib/l10n/generated/')) return 'l10n/generated';
  return 'other';
}

function summarize(records, filter) {
  let total = 0;
  let hit = 0;
  let files = 0;
  for (const [file, lines] of records) {
    if (filter && !filter(file)) continue;
    files += 1;
    for (const hits of lines.values()) {
      total += 1;
      if (hits > 0) hit += 1;
    }
  }
  return { total, hit, files, pct: total === 0 ? 0 : (hit / total) * 100 };
}

function pct(value) {
  return `${value.toFixed(1)}%`;
}

function runGit(args) {
  return execFileSync('git', args, {
    cwd: root,
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'pipe'],
    maxBuffer: 64 * 1024 * 1024,
  });
}

function collectChangedLines(base) {
  let mergeBase;
  try {
    mergeBase = runGit(['merge-base', base, 'HEAD']).trim();
  } catch {
    console.warn(`[coverage] 无法计算 ${base} 与 HEAD 的 merge-base，跳过 diff coverage`);
    return null;
  }
  let diff;
  try {
    diff = runGit(['diff', '--no-color', '--unified=0', '--relative', mergeBase, '--', 'lib']);
  } catch (error) {
    console.warn(`[coverage] git diff 失败，跳过 diff coverage：${error.message}`);
    return null;
  }
  const changed = new Map();
  let currentFile = null;
  for (const line of diff.split(/\r?\n/)) {
    if (line.startsWith('+++ b/')) {
      currentFile = normalizePath(line.slice(6));
      if (!currentFile.endsWith('.dart')) currentFile = null;
      continue;
    }
    if (line.startsWith('+++ /dev/null')) {
      currentFile = null;
      continue;
    }
    if (!currentFile) continue;
    const match = /^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@/.exec(line);
    if (!match) continue;
    const start = Number(match[1]);
    const count = match[2] === undefined ? 1 : Number(match[2]);
    if (count <= 0) continue;
    if (!changed.has(currentFile)) changed.set(currentFile, new Set());
    const set = changed.get(currentFile);
    for (let i = 0; i < count; i += 1) set.add(start + i);
  }
  return changed;
}

function isExecutableSourceLine(file, lineNo) {
  let source;
  try {
    source = fs.readFileSync(path.join(root, file), 'utf8').split(/\r?\n/);
  } catch {
    return true;
  }
  const text = (source[lineNo - 1] ?? '').trim();
  if (text === '') return false;
  if (text.startsWith('//') || text.startsWith('/*') || text.startsWith('*')) return false;
  return true;
}

function computeDiffCoverage(changed, records) {
  const byLayer = new Map();
  let total = 0;
  let hit = 0;
  for (const [file, lines] of changed) {
    const lcov = records.get(file);
    const layer = layerOf(file);
    if (!byLayer.has(layer)) byLayer.set(layer, { total: 0, hit: 0 });
    const bucket = byLayer.get(layer);
    for (const lineNo of lines) {
      let covered;
      if (lcov) {
        if (!lcov.has(lineNo)) continue;
        covered = lcov.get(lineNo) > 0;
      } else {
        if (!isExecutableSourceLine(file, lineNo)) continue;
        covered = false;
      }
      total += 1;
      bucket.total += 1;
      if (covered) {
        hit += 1;
        bucket.hit += 1;
      }
    }
  }
  return { total, hit, pct: total === 0 ? 100 : (hit / total) * 100, byLayer };
}

const args = parseArgs(process.argv.slice(2));
if (!fs.existsSync(args.lcov)) {
  console.error(
    `[coverage] 找不到 ${path.relative(root, args.lcov)}；先运行 flutter test --coverage --exclude-tags golden,manual`,
  );
  process.exit(1);
}

const records = parseLcov(args.lcov);
const overall = summarize(records);
const handwritten = summarize(records, (file) => !isGenerated(file));
const domain = summarize(records, (file) => file.startsWith('lib/domain/'));

console.log(
  `[coverage] 整体 ${pct(overall.pct)}（${overall.hit}/${overall.total}，${overall.files} 文件）`,
);
console.log(
  `[coverage] 手写 ${pct(handwritten.pct)}（${handwritten.hit}/${handwritten.total}，${handwritten.files} 文件）`,
);
console.log(
  `[coverage] domain ${pct(domain.pct)}（${domain.hit}/${domain.total}，${domain.files} 文件）`,
);

const layers = ['domain', 'data', 'core', 'shared', 'features', 'app', 'l10n/generated', 'other'];
for (const layer of layers) {
  const summary = summarize(records, (file) => layerOf(file) === layer);
  if (summary.total === 0) continue;
  console.log(
    `  - ${layer.padEnd(14)} ${pct(summary.pct).padStart(6)}（${summary.hit}/${summary.total}）`,
  );
}

function uncoveredDomainFiles(limit) {
  const rows = [];
  for (const [file, lines] of records) {
    if (!file.startsWith('lib/domain/')) continue;
    let total = 0;
    let hit = 0;
    for (const hits of lines.values()) {
      total += 1;
      if (hits > 0) hit += 1;
    }
    if (total > hit) rows.push({ file, total, hit, missed: total - hit });
  }
  rows.sort((a, b) => b.missed - a.missed);
  return rows.slice(0, limit);
}

let failed = false;
if (domain.pct < args.minDomain) {
  console.error(
    `[coverage] domain 覆盖率 ${pct(domain.pct)} 低于阈值 ${args.minDomain.toFixed(1)}%`,
  );
  console.error('[coverage] 未覆盖行最多的 domain 文件：');
  for (const row of uncoveredDomainFiles(15)) {
    console.error(
      `  - ${row.file} 未覆盖 ${row.missed} 行（${row.hit}/${row.total}，${pct((row.hit / row.total) * 100)}）`,
    );
  }
  failed = true;
} else {
  console.log(
    `[coverage] domain ratchet 通过：${pct(domain.pct)} ≥ ${args.minDomain.toFixed(1)}%`,
  );
}

if (args.diffBase) {
  const changed = collectChangedLines(args.diffBase);
  if (changed) {
    const diff = computeDiffCoverage(changed, records);
    console.log(
      `[coverage] diff coverage（${args.diffBase}）${pct(diff.pct)}（${diff.hit}/${diff.total} 变更可执行行）`,
    );
    for (const [layer, summary] of [...diff.byLayer.entries()].sort()) {
      if (summary.total === 0) continue;
      const layerPct = (summary.hit / summary.total) * 100;
      console.log(
        `  - ${layer.padEnd(14)} ${pct(layerPct).padStart(6)}（${summary.hit}/${summary.total}）`,
      );
    }
    if (diff.total > 0 && diff.pct < args.diffMin) {
      const message = `[coverage] diff coverage ${pct(diff.pct)} 低于目标 ${args.diffMin.toFixed(1)}%`;
      if (args.diffFail) {
        console.error(`${message}（--diff-fail 阻断）`);
        failed = true;
      } else {
        console.warn(`${message}（告警；加 --diff-fail 可阻断）`);
      }
    }
  }
}

if (failed) process.exit(1);
