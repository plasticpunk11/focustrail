import { test } from 'node:test';
import assert from 'node:assert/strict';
import { PLAN_MAX_METERS, PLAN_MIN_METERS, haversineMeters, isValidPoint } from './geo.ts';

test('haversineMeters: 同一点距离为 0', () => {
  assert.equal(haversineMeters({ lat: 30, lon: 120 }, { lat: 30, lon: 120 }), 0);
});

test('haversineMeters: 赤道 1 度经度约 111.19km', () => {
  const d = haversineMeters({ lat: 0, lon: 0 }, { lat: 0, lon: 1 });
  assert.ok(Math.abs(d - 111194.93) < 1, `unexpected ${d}`);
});

test('haversineMeters: 对称', () => {
  const a = { lat: 30.25, lon: 120.15 };
  const b = { lat: 30.3, lon: 120.2 };
  assert.ok(Math.abs(haversineMeters(a, b) - haversineMeters(b, a)) < 1e-6);
});

test('isValidPoint: 合法坐标', () => {
  assert.equal(isValidPoint({ lat: 0, lon: 0 }), true);
  assert.equal(isValidPoint({ lat: -90, lon: 180 }), true);
  assert.equal(isValidPoint({ lat: 90, lon: -180 }), true);
});

test('isValidPoint: 越界/非法值', () => {
  assert.equal(isValidPoint(null), false);
  assert.equal(isValidPoint(undefined), false);
  assert.equal(isValidPoint({ lat: 91, lon: 0 }), false);
  assert.equal(isValidPoint({ lat: 0, lon: 181 }), false);
  assert.equal(isValidPoint({ lat: Number.NaN, lon: 0 }), false);
  assert.equal(isValidPoint({ lat: '30', lon: 120 }), false);
  assert.equal(isValidPoint({ lat: 30 }), false);
});

test('距离上下限常量', () => {
  assert.equal(PLAN_MIN_METERS, 500);
  assert.equal(PLAN_MAX_METERS, 80_000);
});
