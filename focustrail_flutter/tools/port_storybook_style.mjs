#!/usr/bin/env node
/**
 * 生成 `assets/mapstyles/storybook_light.json`。
 *
 * 真源是 `tools/storybook_style.mjs`；本脚本只负责落盘，保证资产与代码同源。
 * 用法：node tools/port_storybook_style.mjs
 */
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { buildStorybookStyle } from './storybook_style.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const target = resolve(here, '../assets/mapstyles/storybook_light.json');

const style = buildStorybookStyle();
mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, `${JSON.stringify(style, null, 2)}\n`, 'utf8');

console.log(
  `[storybook] wrote ${target} · ${style.layers.length} layers · ` +
    `${Object.keys(style.sources).length} sources`,
);
