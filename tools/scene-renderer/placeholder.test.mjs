import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

test('scene-renderer 占位子项目元数据可读', () => {
  const pkg = JSON.parse(
    readFileSync(new URL('./package.json', import.meta.url), 'utf8'),
  );
  assert.equal(pkg.name, 'scene-renderer');
  assert.equal(typeof pkg.dependencies?.pngjs, 'string');
});
