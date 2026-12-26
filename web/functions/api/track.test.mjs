import assert from 'node:assert/strict';
import { test } from 'node:test';
import { onRequest, onRequestOptions, onRequestPost } from './track.js';

function makeRequest({ method = 'POST', body, headers = {} } = {}) {
  const h = new Headers({ 'content-type': 'application/json', ...headers });
  return {
    method,
    headers: h,
    cf: { country: 'CN', colo: 'HKG' },
    text: async () => body ?? '',
  };
}

test('允许来源的合法事件返回 204 并带上 CORS 头', async () => {
  const res = await onRequestPost({
    request: makeRequest({
      headers: { origin: 'https://focustrail-web.pages.dev', 'user-agent': 'Mozilla/5.0 iPhone' },
      body: JSON.stringify({
        event: 'focus_start',
        ts: 123,
        path: '/app/',
        referrer: 'https://example.com/search?q=secret',
        lang: 'zh-CN',
        screen: '390x844',
        utm_source: 'weibo',
        routeId: 'wugongshan-classic',
        mode: 'pomodoro',
        tag: '自由文本不应记录',
      }),
    }),
    env: {},
  });
  assert.equal(res.status, 204);
  assert.equal(res.headers.get('access-control-allow-origin'), 'https://focustrail-web.pages.dev');
});

test('未知来源被 403 拒绝', async () => {
  const res = await onRequestPost({
    request: makeRequest({ headers: { origin: 'https://evil.example' }, body: '{}' }),
    env: {},
  });
  assert.equal(res.status, 403);
  assert.equal(res.headers.get('access-control-allow-origin'), null);
});

test('超过大小上限返回 413', async () => {
  const res = await onRequestPost({
    request: makeRequest({ body: 'x'.repeat(5000) }),
    env: {},
  });
  assert.equal(res.status, 413);
});

test('未知事件返回 400', async () => {
  const res = await onRequestPost({
    request: makeRequest({ body: JSON.stringify({ event: 'hack' }) }),
    env: {},
  });
  assert.equal(res.status, 400);
});

test('自定义允许来源可通过 env 覆盖', async () => {
  const res = await onRequestOptions({
    request: makeRequest({ method: 'OPTIONS', headers: { origin: 'https://preview.example' } }),
    env: { TRACK_ALLOWED_ORIGINS: 'https://preview.example' },
  });
  assert.equal(res.status, 204);
  assert.equal(res.headers.get('access-control-allow-origin'), 'https://preview.example');
});

test('非 POST/OPTIONS 返回 405', async () => {
  const res = await onRequest({ request: makeRequest({ method: 'GET' }), env: {} });
  assert.equal(res.status, 405);
});

test('日志脱敏：不记原始 UA / 自由文本 / referrer 查询串', async () => {
  const logs = [];
  const original = console.log;
  console.log = (...args) => logs.push(args.join(' '));
  try {
    const res = await onRequestPost({
      request: makeRequest({
        headers: {
          origin: 'https://focustrail-web.pages.dev',
          'user-agent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)',
        },
        body: JSON.stringify({
          event: 'focus_start',
          ts: 1,
          path: '/app/',
          referrer: 'https://example.com/search?q=secret',
          routeId: 'wugongshan-classic',
          mode: 'pomodoro',
          tag: '我的私人标签',
          hasTag: true,
          unknownField: 'should be dropped',
        }),
      }),
      env: {},
    });
    assert.equal(res.status, 204);
  } finally {
    console.log = original;
  }
  const line = logs.join('\n');
  assert.match(line, /"hasTag":true/);
  assert.match(line, /"uaClass":"ios"/);
  assert.ok(line.includes('"referrer":"https://example.com"'));
  assert.doesNotMatch(line, /我的私人标签/);
  assert.doesNotMatch(line, /unknownField/);
  assert.doesNotMatch(line, /iPhone; CPU/);
  assert.doesNotMatch(line, /q=secret/);
});
