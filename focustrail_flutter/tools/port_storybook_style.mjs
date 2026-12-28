#!/usr/bin/env node
/**
 * 生成 Storybook 2D 底图的 4 语言静态样式资产。
 *
 * 真源是 `tools/storybook_style.mjs`；本脚本只负责落盘，保证资产与代码同源。
 * `storybook_light.json` 为简体基线，其余语言按 locale 后缀命名。
 * 用法：node tools/port_storybook_style.mjs
 */
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  buildStorybookStyle,
  STORYBOOK_LOCALE_VARIANTS,
} from './storybook_style.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const outDir = resolve(here, '../assets/mapstyles');
mkdirSync(outDir, { recursive: true });

for (const locale of STORYBOOK_LOCALE_VARIANTS) {
  const fileName =
    locale === 'zh' ? 'storybook_light.json' : `storybook_light_${locale}.json`;
  const target = resolve(outDir, fileName);
  const style = buildStorybookStyle(locale);
  writeFileSync(target, `${JSON.stringify(style, null, 2)}\n`, 'utf8');
  console.log(
    `[storybook] wrote ${target} · locale=${locale} · ${style.layers.length} layers · ` +
      `${Object.keys(style.sources).length} sources`,
  );
}
