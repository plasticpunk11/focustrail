import { test } from 'node:test';
import assert from 'node:assert/strict';
import worker, { langOf, parsePlanRequest, parseRateLimit, preferInformative, type Env } from './index.ts';

const originalFetch = globalThis.fetch;

test.afterEach(() => {
  globalThis.fetch = originalFetch;
});

const BASE_ENV: Env = {
  ORS_API_KEY: 'test-key',
  FEATURE_ENABLED: 'true',
};

let ipCounter = 0;
function nextIp(): string {
  ipCounter += 1;
  return `10.0.0.${ipCounter}`;
}

function request(path: string, init: RequestInit = {}, ip = nextIp()): Request {
  const headers = new Headers(init.headers);
  headers.set('CF-Connecting-IP', ip);
  return new Request(`https://route-proxy.example${path}`, { ...init, headers });
}

test('parsePlanRequest: 合法请求与 locale 截断', () => {
  const parsed = parsePlanRequest(
    JSON.stringify({
      start: { lat: 30, lon: 120 },
      end: { lat: 30.1, lon: 120.1 },
      locale: 'zh-Hans-CN-extra-long',
    }),
  );
  assert.deepEqual(parsed, {
    start: { lat: 30, lon: 120 },
    end: { lat: 30.1, lon: 120.1 },
    locale: 'zh-Hans-CN-e',
  });
});

test('parsePlanRequest: 非法输入返回 null', () => {
  assert.equal(parsePlanRequest(null), null);
  assert.equal(parsePlanRequest(''), null);
  assert.equal(parsePlanRequest('not json'), null);
  assert.equal(parsePlanRequest(JSON.stringify({ start: { lat: 30, lon: 120 } })), null);
  assert.equal(
    parsePlanRequest(JSON.stringify({ start: { lat: 91, lon: 120 }, end: { lat: 30, lon: 120 } })),
    null,
  );
  const huge = JSON.stringify({
    start: { lat: 30, lon: 120 },
    end: { lat: 30.1, lon: 120.1 },
    pad: 'x'.repeat(9000),
  });
  assert.equal(parsePlanRequest(huge), null);
});

test('parseRateLimit: 默认 30，非法回退，上限 600', () => {
  assert.equal(parseRateLimit(undefined), 30);
  assert.equal(parseRateLimit('abc'), 30);
  assert.equal(parseRateLimit('0'), 30);
  assert.equal(parseRateLimit('10'), 10);
  assert.equal(parseRateLimit('9999'), 600);
});

test('preferInformative: 优先返回信息量更大的错误码', () => {
  assert.equal(preferInformative('provider_unavailable', 'no_walkable_network'), 'no_walkable_network');
  assert.equal(preferInformative('no_path', 'timeout'), 'no_path');
  assert.equal(preferInformative(undefined, undefined), 'provider_unavailable');
});

test('langOf: 归一化语言', () => {
  assert.equal(langOf(null), 'zh');
  assert.equal(langOf('ja-JP'), 'ja');
  assert.equal(langOf('zh-Hant'), 'zh');
  assert.equal(langOf('en-US'), 'en');
  assert.equal(langOf('fr'), 'fr');
});

test('OPTIONS: 白名单来源回显 ACAO，非白名单不回显', async () => {
  const allowed = await worker.fetch(
    request('/v1/plan', { method: 'OPTIONS', headers: { Origin: 'https://focustrail-web.pages.dev' } }),
    BASE_ENV,
  );
  assert.equal(allowed.status, 204);
  assert.equal(allowed.headers.get('Access-Control-Allow-Origin'), 'https://focustrail-web.pages.dev');

  const denied = await worker.fetch(
    request('/v1/plan', { method: 'OPTIONS', headers: { Origin: 'https://evil.example' } }),
    BASE_ENV,
  );
  assert.equal(denied.status, 204);
  assert.equal(denied.headers.get('Access-Control-Allow-Origin'), null);
});

test('/health: 返回 featureEnabled 状态', async () => {
  const on = await worker.fetch(request('/health'), { FEATURE_ENABLED: 'true' });
  assert.equal(on.status, 200);
  assert.deepEqual(await on.json(), { ok: true, featureEnabled: true });

  const off = await worker.fetch(request('/health'), { FEATURE_ENABLED: 'false' });
  assert.deepEqual(await off.json(), { ok: true, featureEnabled: false });
});

test('FEATURE_ENABLED=false: /v1/* 返回 503 feature_disabled', async () => {
  const res = await worker.fetch(
    request('/v1/plan', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Origin: 'https://focustrail-web.pages.dev' },
      body: JSON.stringify({ start: { lat: 30, lon: 120 }, end: { lat: 30.1, lon: 120.1 } }),
    }),
    { FEATURE_ENABLED: 'false' },
  );
  assert.equal(res.status, 503);
  assert.deepEqual(await res.json(), { error: { code: 'feature_disabled', message: 'feature_disabled' } });
  assert.equal(res.headers.get('Access-Control-Allow-Origin'), 'https://focustrail-web.pages.dev');
});

test('缺少 ORS_API_KEY 返回 503 provider_unavailable', async () => {
  const res = await worker.fetch(request('/v1/geocode?q=test'), { FEATURE_ENABLED: 'true' });
  assert.equal(res.status, 503);
  assert.equal(((await res.json()) as any).error.code, 'provider_unavailable');
});

test('未知路径返回 404 not_found', async () => {
  const res = await worker.fetch(request('/v1/unknown'), BASE_ENV);
  assert.equal(res.status, 404);
  assert.equal(((await res.json()) as any).error.code, 'not_found');
});

test('/v1/plan: 非法 body 返回 400 invalid_request', async () => {
  const res = await worker.fetch(
    request('/v1/plan', { method: 'POST', body: '{"start":1}' }),
    BASE_ENV,
  );
  assert.equal(res.status, 400);
  assert.equal(((await res.json()) as any).error.code, 'invalid_request');
});

test('/v1/plan: 同一点与超长距离本地拦截', async () => {
  const same = await worker.fetch(
    request('/v1/plan', {
      method: 'POST',
      body: JSON.stringify({ start: { lat: 30, lon: 120 }, end: { lat: 30.001, lon: 120.001 } }),
    }),
    BASE_ENV,
  );
  assert.equal(same.status, 422);
  assert.equal(((await same.json()) as any).error.code, 'same_point');

  const tooLong = await worker.fetch(
    request('/v1/plan', {
      method: 'POST',
      body: JSON.stringify({ start: { lat: 30, lon: 120 }, end: { lat: 31.5, lon: 120 } }),
    }),
    BASE_ENV,
  );
  assert.equal(tooLong.status, 422);
  assert.equal(((await tooLong.json()) as any).error.code, 'route_too_long');
});

test('/v1/plan: 成功路径返回规划结果', async () => {
  globalThis.fetch = (async () =>
    new Response(
      JSON.stringify({
        features: [
          {
            geometry: {
              coordinates: [
                [120.1, 30.1, 100],
                [120.2, 30.2, 200],
              ],
            },
            properties: {
              summary: { distance: 1500 },
              ascent: 120,
              descent: 80,
              extras: { waytype: { summary: [{ value: 4, distance: 1500 }] } },
              segments: [{ steps: [{ name: 'Trail', distance: 1500, way_points: [0, 1] }] }],
            },
          },
        ],
      }),
      { status: 200 },
    )) as typeof fetch;

  const res = await worker.fetch(
    request('/v1/plan', {
      method: 'POST',
      headers: { Origin: 'https://focustrail-web.pages.dev' },
      body: JSON.stringify({ start: { lat: 30.1, lon: 120.1 }, end: { lat: 30.2, lon: 120.2 } }),
    }),
    BASE_ENV,
  );
  assert.equal(res.status, 200);
  const body = (await res.json()) as any;
  assert.equal(body.selected_profile, 'foot-hiking');
  assert.equal(body.distance_meters, 1500);
  assert.deepEqual(body.geometry.coordinates, [
    [30.1, 120.1, 100],
    [30.2, 120.2, 200],
  ]);
  assert.equal(body.start.snap_meters, 0);
  assert.equal(body.attribution, 'openrouteservice · OpenStreetMap contributors');
  assert.equal(res.headers.get('Access-Control-Allow-Origin'), 'https://focustrail-web.pages.dev');
});

test('限流: 超过每分钟上限返回 429 rate_limited', async () => {
  const env: Env = { ...BASE_ENV, RATE_LIMIT_PER_MINUTE: '2' };
  const ip = '10.9.9.9';
  const first = await worker.fetch(request('/v1/unknown', {}, ip), env);
  assert.equal(first.status, 404);
  const second = await worker.fetch(request('/v1/unknown', {}, ip), env);
  assert.equal(second.status, 404);
  const third = await worker.fetch(request('/v1/unknown', {}, ip), env);
  assert.equal(third.status, 429);
  assert.equal(((await third.json()) as any).error.code, 'rate_limited');
});
