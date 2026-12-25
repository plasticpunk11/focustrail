import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  UpstreamError,
  mapUpstreamStatus,
  orsDirections,
  peliasReverse,
  peliasSearch,
  snapMeters,
  trailLikeShare,
  urbanShare,
  type OrsPlan,
} from './providers.ts';

const originalFetch = globalThis.fetch;

function stubFetch(handler: (input: RequestInfo | URL, init?: RequestInit) => Promise<Response>): void {
  globalThis.fetch = handler as typeof fetch;
}

test.afterEach(() => {
  globalThis.fetch = originalFetch;
});

test('mapUpstreamStatus: 业务错误码优先于 HTTP 状态', () => {
  assert.equal(mapUpstreamStatus(404, '{"error":{"code":2010}}'), 'no_walkable_network');
  assert.equal(mapUpstreamStatus(400, '{"error":{"code":2004}}'), 'route_too_long');
  assert.equal(mapUpstreamStatus(404, '{"error":{"code":2009}}'), 'no_path');
  assert.equal(mapUpstreamStatus(400, '{"error":{"code":2003}}'), 'no_path');
  assert.equal(mapUpstreamStatus(429, ''), 'rate_limited');
  assert.equal(mapUpstreamStatus(403, ''), 'quota_exhausted');
  assert.equal(mapUpstreamStatus(500, ''), 'provider_unavailable');
});

test('snapMeters: 取起终点到几何首尾的较小距离', () => {
  const coords: [number, number, number][] = [
    [30.0, 120.0, 0],
    [30.1, 120.1, 0],
  ];
  assert.equal(snapMeters({ lat: 30.0, lon: 120.0 }, coords), 0);
  assert.ok(snapMeters({ lat: 30.1, lon: 120.1 }, coords) < 1);
  assert.equal(snapMeters({ lat: 30.0, lon: 120.0 }, []), Number.POSITIVE_INFINITY);
});

test('urbanShare / trailLikeShare 读取 plan 字段', () => {
  const plan = { urbanShareValue: 0.25, trailLikeShare: 0.75 } as OrsPlan;
  assert.equal(urbanShare(plan), 0.25);
  assert.equal(trailLikeShare(plan), 0.75);
});

test('orsDirections: 坐标归一化为 [lat, lng, ele] 并计算占比', async () => {
  let capturedUrl = '';
  stubFetch(async (input) => {
    capturedUrl = String(input);
    return new Response(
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
              summary: { distance: 1234.5 },
              ascent: 100.4,
              descent: 50.6,
              extras: {
                waytype: {
                  summary: [
                    { value: 4, distance: 800 },
                    { value: 2, distance: 200 },
                  ],
                },
              },
              segments: [
                {
                  steps: [
                    { name: 'Trail', distance: 1000.4, way_points: [0, 1] },
                    { name: '-', distance: 10, way_points: [1, 2] },
                  ],
                },
              ],
            },
          },
        ],
      }),
      { status: 200 },
    );
  });

  const plan = await orsDirections('foot-hiking', { lat: 30.1, lon: 120.1 }, { lat: 30.2, lon: 120.2 }, 'key');
  assert.ok(capturedUrl.endsWith('/foot-hiking/geojson'));
  assert.deepEqual(plan.coordinates, [
    [30.1, 120.1, 100],
    [30.2, 120.2, 200],
  ]);
  assert.equal(plan.distanceMeters, 1235);
  assert.equal(plan.ascentMeters, 100);
  assert.equal(plan.descentMeters, 51);
  assert.ok(Math.abs(plan.trailLikeShare - 0.8) < 1e-9);
  assert.ok(Math.abs(plan.urbanShareValue - 0.2) < 1e-9);
  assert.deepEqual(plan.steps, [{ name: 'Trail', distanceMeters: 1000, wayPoints: [0, 1] }]);
});

test('orsDirections: 上游错误映射为 UpstreamError', async () => {
  stubFetch(async () => new Response('{"error":{"code":2010}}', { status: 404 }));
  await assert.rejects(
    () => orsDirections('foot-hiking', { lat: 30, lon: 120 }, { lat: 30.1, lon: 120.1 }, 'key'),
    (error: unknown) => {
      assert.ok(error instanceof UpstreamError);
      assert.equal(error.code, 'no_walkable_network');
      assert.equal(error.status, 404);
      return true;
    },
  );
});

test('orsDirections: 超时与网络错误归一化', async () => {
  stubFetch(async () => {
    const error = new Error('timeout');
    error.name = 'TimeoutError';
    throw error;
  });
  await assert.rejects(
    () => orsDirections('foot-hiking', { lat: 30, lon: 120 }, { lat: 30.1, lon: 120.1 }, 'key'),
    (error: unknown) => error instanceof UpstreamError && error.code === 'timeout' && error.status === 504,
  );

  stubFetch(async () => {
    throw new Error('network down');
  });
  await assert.rejects(
    () => orsDirections('foot-hiking', { lat: 30, lon: 120 }, { lat: 30.1, lon: 120.1 }, 'key'),
    (error: unknown) => error instanceof UpstreamError && error.code === 'offline' && error.status === 502,
  );
});

test('orsDirections: 空几何返回 no_path', async () => {
  stubFetch(async () => new Response(JSON.stringify({ features: [] }), { status: 200 }));
  await assert.rejects(
    () => orsDirections('foot-hiking', { lat: 30, lon: 120 }, { lat: 30.1, lon: 120.1 }, 'key'),
    (error: unknown) => error instanceof UpstreamError && error.code === 'no_path',
  );
});

test('peliasSearch: 映射结果字段', async () => {
  let capturedUrl = '';
  stubFetch(async (input) => {
    capturedUrl = String(input);
    return new Response(
      JSON.stringify({
        features: [
          {
            geometry: { coordinates: [120.15, 30.25] },
            properties: {
              gid: 'whosonfirst:locality:1',
              name: '黄山',
              label: '黄山, 中国',
              country_code: 'cn',
              region: '安徽',
              layer: 'locality',
            },
          },
        ],
      }),
      { status: 200 },
    );
  });

  const results = await peliasSearch('黄山', 'zh', 6, 'key');
  assert.ok(capturedUrl.includes('/search?'));
  assert.ok(capturedUrl.includes('text='));
  assert.ok(capturedUrl.includes('lang=zh'));
  assert.ok(capturedUrl.includes('size=6'));
  assert.deepEqual(results, [
    {
      placeId: 'whosonfirst:locality:1',
      name: '黄山',
      label: '黄山, 中国',
      lat: 30.25,
      lon: 120.15,
      countryCode: 'CN',
      region: '安徽',
      category: 'locality',
    },
  ]);
});

test('peliasReverse: 无结果返回 null', async () => {
  stubFetch(async () => new Response(JSON.stringify({ features: [] }), { status: 200 }));
  const result = await peliasReverse({ lat: 30, lon: 120 }, 'zh', 'key');
  assert.equal(result, null);
});
