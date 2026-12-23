#!/usr/bin/env node
/**
 * 快速重编译 Web shader 产物（跳过 4–5 分钟全量 flutter build web）。
 * 参数与 flutter_tools/lib/src/build_system/tools/shader_compiler.dart:247-259 完全一致。
 *
 * 用法：node tools/recompile_web_shader.mjs
 */
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const FLUTTER = process.env.FOCUSTRAIL_FLUTTER_SDK || 'D:\\flutter-3.47.9';
const IMPELLERC = path.join(FLUTTER, 'bin/cache/artifacts/engine/windows-x64/impellerc.exe');
const SHADER_LIB = path.join(FLUTTER, 'bin/cache/artifacts/engine/windows-x64/shader_lib');
const SRC = path.join(REPO_ROOT, 'focustrail_flutter/shaders/earth_cinematic.frag');
const OUT = path.join(REPO_ROOT, 'focustrail_flutter/build/web/assets/shaders/earth_cinematic.frag');

if (!fs.existsSync(IMPELLERC)) throw new Error(`impellerc 不存在: ${IMPELLERC}`);
if (!fs.existsSync(OUT)) throw new Error(`请先执行一次 flutter build web: ${OUT}`);

execFileSync(IMPELLERC, [
  '--sksl', '--iplr', '--json',
  `--sl=${OUT}`,
  `--spirv=${OUT}.spirv`,
  `--input=${SRC}`,
  '--input-type=frag',
  `--include=${path.dirname(SRC)}`,
  `--include=${SHADER_LIB}`,
], { stdio: 'inherit' });

const json = JSON.parse(fs.readFileSync(OUT, 'utf8'));
console.log(`重编译完成: ${OUT} (${json.sksl.uniforms.length} uniforms)`);
