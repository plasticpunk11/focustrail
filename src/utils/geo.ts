import type { LatLngPoint } from '../types/focustrail';

const EARTH_RADIUS_M = 6371000;

export function haversineMeters(a: LatLngPoint, b: LatLngPoint): number {
  const toRad = (deg: number) => (deg * Math.PI) / 180;
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const sinLat = Math.sin(dLat / 2);
  const sinLng = Math.sin(dLng / 2);
  const h =
    sinLat * sinLat +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * sinLng * sinLng;
  return 2 * EARTH_RADIUS_M * Math.asin(Math.min(1, Math.sqrt(h)));
}

export interface CumulativeTrack {
  points: LatLngPoint[];
  cumMeters: number[];
  rawTotalMeters: number;
}

/**
 * Builds cumulative distance table normalized to the route's official distanceKm
 * so milestone km markers align 1:1 with polyline interpolation.
 */
export function buildCumulativeTrack(
  points: LatLngPoint[],
  officialDistanceKm: number
): CumulativeTrack {
  if (points.length === 0) {
    return { points: [], cumMeters: [0], rawTotalMeters: 0 };
  }
  const rawCum: number[] = [0];
  for (let i = 1; i < points.length; i++) {
    rawCum.push(rawCum[i - 1] + haversineMeters(points[i - 1], points[i]));
  }
  const rawTotal = rawCum[rawCum.length - 1] || 1;
  const targetTotal = officialDistanceKm * 1000;
  const scale = targetTotal / rawTotal;
  const cumMeters = rawCum.map((d) => d * scale);
  return { points, cumMeters, rawTotalMeters: rawTotal };
}

/**
 * Binary-search interpolation along polyline by cumulative distance (meters).
 */
export function getPositionAtMeters(
  track: CumulativeTrack,
  targetMeters: number
): { lat: number; lng: number; ele: number; segmentIndex: number } {
  const { points, cumMeters } = track;
  if (points.length === 0) {
    return { lat: 0, lng: 0, ele: 0, segmentIndex: 0 };
  }
  if (targetMeters <= 0 || points.length === 1) {
    return { ...points[0], segmentIndex: 0 };
  }
  const total = cumMeters[cumMeters.length - 1];
  if (targetMeters >= total) {
    return { ...points[points.length - 1], segmentIndex: points.length - 1 };
  }

  let lo = 0;
  let hi = cumMeters.length - 1;
  while (lo + 1 < hi) {
    const mid = (lo + hi) >> 1;
    if (cumMeters[mid] <= targetMeters) {
      lo = mid;
    } else {
      hi = mid;
    }
  }

  const segStart = cumMeters[lo];
  const segEnd = cumMeters[hi];
  const span = segEnd - segStart || 1;
  const t = Math.max(0, Math.min(1, (targetMeters - segStart) / span));

  const p0 = points[lo];
  const p1 = points[hi];
  return {
    lat: p0.lat + (p1.lat - p0.lat) * t,
    lng: p0.lng + (p1.lng - p0.lng) * t,
    ele: Math.round(p0.ele + (p1.ele - p0.ele) * t),
    segmentIndex: lo,
  };
}

/**
 * Splits a route polyline into walked and remaining segments at walkedMeters.
 */
export function splitTrackAtMeters(
  track: CumulativeTrack,
  walkedMeters: number
): { walked: [number, number][]; remaining: [number, number][] } {
  const { points, cumMeters } = track;
  if (points.length === 0) return { walked: [], remaining: [] };

  const total = cumMeters[cumMeters.length - 1];
  if (walkedMeters <= 0) {
    return {
      walked: [],
      remaining: points.map((p) => [p.lat, p.lng]),
    };
  }
  if (walkedMeters >= total) {
    return {
      walked: points.map((p) => [p.lat, p.lng]),
      remaining: [],
    };
  }

  const pos = getPositionAtMeters(track, walkedMeters);
  const walked: [number, number][] = [];
  const remaining: [number, number][] = [[pos.lat, pos.lng]];

  for (let i = 0; i < points.length; i++) {
    if (i <= pos.segmentIndex) {
      walked.push([points[i].lat, points[i].lng]);
    } else {
      remaining.push([points[i].lat, points[i].lng]);
    }
  }
  walked.push([pos.lat, pos.lng]);

  return { walked, remaining };
}

export function formatDistance(meters: number): string {
  if (meters < 1000) {
    return `${Math.round(meters)} m`;
  }
  return `${(meters / 1000).toFixed(2)} km`;
}

export function formatDurationCompact(totalSeconds: number): string {
  const hrs = Math.floor(totalSeconds / 3600);
  const mins = Math.floor((totalSeconds % 3600) / 60);
  if (hrs > 0) {
    return `${hrs}h ${mins}m`;
  }
  return `${mins} min`;
}

export function formatTimerMMSS(totalSeconds: number): string {
  const s = Math.max(0, Math.floor(totalSeconds));
  const hrs = Math.floor(s / 3600);
  const mins = Math.floor((s % 3600) / 60);
  const secs = s % 60;
  const pad = (n: number) => String(n).padStart(2, '0');
  if (hrs > 0) {
    return `${pad(hrs)}:${pad(mins)}:${pad(secs)}`;
  }
  return `${pad(mins)}:${pad(secs)}`;
}
