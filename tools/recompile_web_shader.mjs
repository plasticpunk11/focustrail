#!/usr/bin/env node
/**
 * 快速重编译 Web shader 产物（跳过 4–5 分钟全量 flutter build web）。
 * 参数与 flutter_tools/lib/src/build_system/tools/shader_compiler.dart:247-259 完全一致。
 *
 * 用法：node tools/recompile_web_shader.mjs [earth_cinematic cloud_cinematic ...]
 * 不传参数时编译全部已接入的 shader。
 */
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const FLUTTER = process.env.FOCUSTRAIL_FLUTTER_SDK || 'D:\\flutter-3.47.9';
const IMPELLERC = path.join(FLUTTER, 'bin/cache/artifacts/engine/windows-x64/impellerc.exe');
const SHADER_LIB = path.join(FLUTTER, 'bin/cache/artifacts/engine/windows-x64/shader_lib');
const SRC_DIR = path.join(REPO_ROOT, 'focustrail_flutter/shaders');
const OUT_DIR = path.join(REPO_ROOT, 'focustrail_flutter/build/web/assets/shaders');

const names = process.argv.slice(2).filter((a) => !a.startsWith('--'));
const targets = names.length
  ? names
  : [
      'earth_cinematic',
      'cloud_cinematic',
      'atmosphere_cinematic',
      'aurora_cinematic',
      'ring_cinematic',
      'space_cinematic',
      'vignette_cinematic',
    ];

if (!fs.existsSync(IMPELLERC)) throw new Error(`impellerc 不存在: ${IMPELLERC}`);
if (!fs.existsSync(OUT_DIR)) throw new Error(`请先执行一次 flutter build web: ${OUT_DIR}`);

for (const name of targets) {
  const src = path.join(SRC_DIR, `${name}.frag`);
  const out = path.join(OUT_DIR, `${name}.frag`);
  if (!fs.existsSync(src)) throw new Error(`源 shader 不存在: ${src}`);
  execFileSync(IMPELLERC, [
    '--sksl', '--iplr', '--json',
    `--sl=${out}`,
    `--spirv=${out}.spirv`,
    `--input=${src}`,
    '--input-type=frag',
    `--include=${SRC_DIR}`,
    `--include=${SHADER_LIB}`,
  ], { stdio: 'inherit' });
  const json = JSON.parse(fs.readFileSync(out, 'utf8'));
  console.log(`重编译完成: ${name}.frag (${json.sksl.uniforms.length} uniforms)`);
}
