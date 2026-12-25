import { test } from 'node:test';
import assert from 'node:assert/strict';
import { DEFAULT_ALLOWED_ORIGINS, corsHeaders, isAllowedOrigin, parseAllowedOrigins } from './cors.ts';

test('parseAllowedOrigins: 未配置时回退默认上线域名', () => {
  assert.deepEqual(parseAllowedOrigins(undefined), [...DEFAULT_ALLOWED_ORIGINS]);
  assert.deepEqual(parseAllowedOrigins(''), [...DEFAULT_ALLOWED_ORIGINS]);
  assert.deepEqual(parseAllowedOrigins('  ,  '), [...DEFAULT_ALLOWED_ORIGINS]);
});

test('parseAllowedOrigins: 逗号分隔并去空白', () => {
  assert.deepEqual(parseAllowedOrigins('https://a.example, https://b.example '), [
    'https://a.example',
    'https://b.example',
  ]);
});

test('isAllowedOrigin: 白名单与本地开发预览', () => {
  const allowed = ['https://focustrail-web.pages.dev'];
  assert.equal(isAllowedOrigin('https://focustrail-web.pages.dev', allowed), true);
  assert.equal(isAllowedOrigin('http://localhost:3000', allowed), true);
  assert.equal(isAllowedOrigin('http://localhost', allowed), true);
  assert.equal(isAllowedOrigin('http://127.0.0.1:8080', allowed), true);
  assert.equal(isAllowedOrigin('https://evil.example', allowed), false);
  assert.equal(isAllowedOrigin('http://localhost.evil.example', allowed), false);
  assert.equal(isAllowedOrigin('https://localhost:3000', allowed), false);
});

test('corsHeaders: 允许来源回显 origin，拒绝来源不返回 ACAO', () => {
  const allowed = ['https://focustrail-web.pages.dev'];
  const ok = corsHeaders('https://focustrail-web.pages.dev', allowed);
  assert.equal(ok['Access-Control-Allow-Origin'], 'https://focustrail-web.pages.dev');
  assert.equal(ok.Vary, 'Origin');

  const denied = corsHeaders('https://evil.example', allowed);
  assert.equal(denied['Access-Control-Allow-Origin'], undefined);
  assert.equal(denied.Vary, 'Origin');

  const noOrigin = corsHeaders(null, allowed);
  assert.equal(noOrigin['Access-Control-Allow-Origin'], undefined);
});
