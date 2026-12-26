// 保守的「按改动选测」：只在改动局限在单个 feature 内时选测，其余情况回退全量。
// 供 run_gates.mjs --changed 使用；CI 始终跑全量兜底。

import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';

const IMPORT_RE = /^\s*(?:import|export)\s+['"]([^'"]+)['"]/gm;

function listDartFiles(dir, out) {
  if (!existsSync(dir)) return;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, entry.name);
    if (entry.isDirectory()) listDartFiles(p, out);
    else if (entry.isFile() && entry.name.endsWith('.dart')) out.push(p);
  }
}

function resolveImport(fromFile, spec, flutterRoot) {
  if (spec.startsWith('package:focustrail_flutter/')) {
    return path.normalize(
      path.join(flutterRoot, 'lib', spec.slice('package:focustrail_flutter/'.length)),
    );
  }
  if (spec.startsWith('dart:') || spec.startsWith('package:')) return null;
  return path.normalize(path.resolve(path.dirname(fromFile), spec));
}

function buildImportGraph(flutterRoot) {
  const libFiles = [];
  const testFiles = [];
  listDartFiles(path.join(flutterRoot, 'lib'), libFiles);
  listDartFiles(path.join(flutterRoot, 'test'), testFiles);
  const imports = new Map();
  const reverse = new Map();
  const libRoot = path.join(flutterRoot, 'lib');
  for (const file of [...libFiles, ...testFiles]) {
    const src = readFileSync(file, 'utf8');
    const set = new Set();
    for (const match of src.matchAll(IMPORT_RE)) {
      const resolved = resolveImport(file, match[1], flutterRoot);
      if (resolved && existsSync(resolved)) set.add(resolved);
    }
    imports.set(file, set);
    if (file.startsWith(libRoot)) {
      for (const dep of set) {
        if (!reverse.has(dep)) reverse.set(dep, new Set());
        reverse.get(dep).add(file);
      }
    }
  }
  return { testFiles, imports, reverse };
}

export function getChangedFiles(repoRoot) {
  const run = (args) => {
    const r = spawnSync('git', args, { cwd: repoRoot, encoding: 'utf8' });
    return r.status === 0 ? r.stdout : '';
  };
  const paths = new Set();
  for (const line of run(['status', '--porcelain']).split('\n')) {
    if (!line.trim()) continue;
    let p = line.slice(3).trim();
    if (p.includes(' -> ')) p = p.split(' -> ').pop();
    paths.add(p.replace(/^"|"$/g, ''));
  }
  for (const line of run(['diff', '--name-only', 'HEAD']).split('\n')) {
    if (line.trim()) paths.add(line.trim());
  }
  if (paths.size === 0) {
    for (const line of run(['diff', '--name-only', 'origin/master...HEAD']).split('\n')) {
      if (line.trim()) paths.add(line.trim());
    }
  }
  return [...paths];
}

export function selectChangedTests(flutterRoot, changedFiles) {
  const prefix = 'focustrail_flutter/';
  const rel = changedFiles.map((p) => (p.startsWith(prefix) ? p.slice(prefix.length) : p));
  const features = new Set();
  for (const p of rel) {
    const m = /^(?:lib|test)\/features\/([^/]+)\//.exec(p);
    if (!m) return { fallback: true, reason: `改动不在单个 feature 内：${p}` };
    features.add(m[1]);
  }
  if (features.size !== 1) {
    return { fallback: true, reason: `改动跨多个 feature：${[...features].join(', ')}` };
  }
  const feature = [...features][0];
  const { testFiles, imports, reverse } = buildImportGraph(flutterRoot);
  const changedLib = rel
    .filter((p) => p.startsWith('lib/'))
    .map((p) => path.normalize(path.join(flutterRoot, p)));
  const affected = new Set(changedLib);
  const queue = [...changedLib];
  while (queue.length) {
    const cur = queue.shift();
    for (const dep of reverse.get(cur) ?? []) {
      if (!affected.has(dep)) {
        affected.add(dep);
        queue.push(dep);
      }
    }
  }
  const selected = new Set();
  for (const file of testFiles) {
    const relTest = path.relative(flutterRoot, file).replace(/\\/g, '/');
    if (!relTest.endsWith('_test.dart')) continue;
    if (relTest.startsWith(`test/features/${feature}/`)) {
      selected.add(relTest);
      continue;
    }
    for (const dep of imports.get(file) ?? []) {
      if (affected.has(dep)) {
        selected.add(relTest);
        break;
      }
    }
  }
  if (selected.size === 0) {
    return { fallback: true, reason: `feature ${feature} 没有匹配到测试` };
  }
  return { fallback: false, feature, tests: [...selected].sort() };
}
