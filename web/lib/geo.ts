import type { Coord } from './types';

const EARTH_RADIUS_M = 6371000;
const toRad = (deg: number) => (deg * Math.PI) / 180;

export function haversineMeters(a: Coord, b: Coord): number {
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const sinLat = Math.sin(dLat / 2);
  const sinLng = Math.sin(dLng / 2);
  const h =
    sinLat * sinLat +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * sinLng * sinLng;
  return 2 * EARTH_RADIUS_M * Math.asin(Math.min(1, Math.sqrt(h)));
}

export type Cumulative = {
  points: Coord[];
  cum: number[];
  total: number;
};

export function buildCumulativeTrack(points: Coord[], distanceKm: number): Cumulative {
  if (points.length === 0) return { points, cum: [0], total: 0 };
  const raw: number[] = [0];
  for (let i = 1; i < points.length; i += 1) {
    raw.push(raw[i - 1] + haversineMeters(points[i - 1], points[i]));
  }
  const rawTotal = raw[raw.length - 1] === 0 ? 1 : raw[raw.length - 1];
  const scale = (distanceKm * 1000) / rawTotal;
  return {
    points,
    cum: raw.map((d) => d * scale),
    total: distanceKm * 1000,
  };
}

export type TrackPosition = {
  lat: number;
  lng: number;
  ele: number;
  index: number;
  bearing: number;
};

export function trackPositionAt(track: Cumulative, targetMeters: number): TrackPosition {
  const { points, cum } = track;
  if (points.length === 0) return { lat: 0, lng: 0, ele: 0, index: 0, bearing: 0 };
  if (targetMeters <= 0 || points.length === 1) {
    const p = points[0];
    return {
      lat: p.lat,
      lng: p.lng,
      ele: p.ele ?? 0,
      index: 0,
      bearing: bearingBetween(points[0], points[Math.min(1, points.length - 1)]),
    };
  }
  if (targetMeters >= cum[cum.length - 1]) {
    const p = points[points.length - 1];
    return {
      lat: p.lat,
      lng: p.lng,
      ele: p.ele ?? 0,
      index: points.length - 1,
      bearing: bearingBetween(points[points.length - 2] ?? p, p),
    };
  }

  let lo = 0;
  let hi = cum.length - 1;
  while (lo + 1 < hi) {
    const mid = (lo + hi) >> 1;
    if (cum[mid] <= targetMeters) lo = mid;
    else hi = mid;
  }
  const span = cum[hi] - cum[lo] || 1;
  const t = Math.min(1, Math.max(0, (targetMeters - cum[lo]) / span));
  const a = points[lo];
  const b = points[hi];
  return {
    lat: a.lat + (b.lat - a.lat) * t,
    lng: a.lng + (b.lng - a.lng) * t,
    ele: (a.ele ?? 0) + ((b.ele ?? 0) - (a.ele ?? 0)) * t,
    index: hi,
    bearing: bearingBetween(a, b),
  };
}

export function bearingBetween(a: Coord, b: Coord): number {
  if (Math.abs(a.lat - b.lat) < 1e-6 && Math.abs(a.lng - b.lng) < 1e-6) return 0;
  const dLng = toRad(b.lng - a.lng);
  const y = Math.sin(dLng) * Math.cos(toRad(b.lat));
  const x =
    Math.cos(toRad(a.lat)) * Math.sin(toRad(b.lat)) -
    Math.sin(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.cos(dLng);
  return ((Math.atan2(y, x) * 180) / Math.PI + 360) % 360;
}

export function splitAtMeters(
  track: Cumulative,
  walkedMeters: number,
): { walked: [number, number][]; remaining: [number, number][] } {
  const p = trackPositionAt(track, walkedMeters);
  const idx = p.index;
  const walkedCoords = track.points.slice(0, idx).map((c) => [c.lng, c.lat] as [number, number]);
  walkedCoords.push([p.lng, p.lat]);
  const remainingCoords: [number, number][] = [[p.lng, p.lat]];
  for (let i = idx; i < track.points.length; i += 1) {
    remainingCoords.push([track.points[i].lng, track.points[i].lat]);
  }
  return { walked: walkedCoords, remaining: remainingCoords };
}

export function boundsOf(coords: Coord[]): [[number, number], [number, number]] {
  let minLng = 180;
  let minLat = 90;
  let maxLng = -180;
  let maxLat = -90;
  for (const c of coords) {
    minLng = Math.min(minLng, c.lng);
    maxLng = Math.max(maxLng, c.lng);
    minLat = Math.min(minLat, c.lat);
    maxLat = Math.max(maxLat, c.lat);
  }
  return [
    [minLng, minLat],
    [maxLng, maxLat],
  ];
}

export function lineToLngLat(coords: Coord[]): [number, number][] {
  return coords.map((c) => [c.lng, c.lat] as [number, number]);
}