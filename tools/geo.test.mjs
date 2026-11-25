import test from 'node:test';
import assert from 'node:assert/strict';

import {
  haversineMeters,
  buildCumulativeTrack,
  getPositionAtMeters,
  splitTrackAtMeters,
  formatDistance,
} from '../src/utils/geo.ts';

const p = (lat, lng, ele = 0) => ({ lat, lng, ele });

test('haversineMeters: 1 degree of latitude is ~111 km', () => {
  const d = haversineMeters(p(0, 0), p(1, 0));
  assert.ok(Math.abs(d - 111195) < 200, `got ${d}`);
});

test('haversineMeters: 1 degree of longitude at equator is ~111 km', () => {
  const d = haversineMeters(p(0, 0), p(0, 1));
  assert.ok(Math.abs(d - 111319) < 300, `got ${d}`);
});

test('haversineMeters: same point is zero', () => {
  assert.equal(haversineMeters(p(27.4, 114.2), p(27.4, 114.2)), 0);
});

test('buildCumulativeTrack normalizes total length to official distance', () => {
  const track = buildCumulativeTrack([p(0, 0), p(0, 0.01), p(0.01, 0.01)], 10);
  const total = track.cumMeters[track.cumMeters.length - 1];
  assert.ok(Math.abs(total - 10000) < 1e-6, `total ${total}`);
  assert.equal(track.cumMeters.length, 3);
  assert.equal(track.cumMeters[0], 0);
  assert.ok(track.rawTotalMeters > 0);
});

test('buildCumulativeTrack handles a single point', () => {
  const track = buildCumulativeTrack([p(1, 2, 3)], 5);
  assert.deepEqual(track.cumMeters, [0]);
  // 实现用 `rawTotal || 1` 避免除零，所以单点时为占位值 1
  assert.ok(track.rawTotalMeters >= 0 && Number.isFinite(track.rawTotalMeters));
});

test('getPositionAtMeters returns start and end at the boundaries', () => {
  const track = buildCumulativeTrack([p(0, 0), p(0, 0.02)], 10);
  const start = getPositionAtMeters(track, 0);
  const end = getPositionAtMeters(track, 10000);
  assert.equal(start.lat, 0);
  assert.equal(start.lng, 0);
  assert.equal(end.lat, 0);
  assert.ok(Math.abs(end.lng - 0.02) < 1e-9);
});

test('getPositionAtMeters interpolates at the midpoint', () => {
  const track = buildCumulativeTrack([p(0, 0), p(0, 0.02)], 10);
  const mid = getPositionAtMeters(track, 5000);
  assert.ok(Math.abs(mid.lng - 0.01) < 1e-6, `lng ${mid.lng}`);
});

test('splitTrackAtMeters keeps every vertex and splits once', () => {
  const track = buildCumulativeTrack([p(0, 0), p(0, 0.01), p(0, 0.02), p(0, 0.03)], 30);
  const { walked, remaining } = splitTrackAtMeters(track, 5000);
  assert.equal(walked.length, 2);
  assert.ok(walked[walked.length - 1][1] > 0.004 && walked[walked.length - 1][1] < 0.006);
  assert.ok(remaining.length >= 3);
  const firstRemain = remaining[0];
  assert.ok(Math.abs(firstRemain[1] - walked[walked.length - 1][1]) < 1e-9);
});

test('splitTrackAtMeters handles 0 and beyond total', () => {
  const track = buildCumulativeTrack([p(0, 0), p(0, 0.02)], 10);
  const none = splitTrackAtMeters(track, 0);
  assert.equal(none.walked.length, 0);
  assert.equal(none.remaining.length, 2);

  const all = splitTrackAtMeters(track, 99999);
  assert.equal(all.walked.length, 2);
  assert.equal(all.remaining.length, 0);
});

test('formatDistance switches units at 1 km', () => {
  assert.equal(formatDistance(999), '999 m');
  assert.equal(formatDistance(1000), '1.00 km');
  assert.equal(formatDistance(24600), '24.60 km');
});