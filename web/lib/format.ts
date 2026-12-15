export function pad2(value: number): string {
  return String(Math.trunc(value)).padStart(2, '0');
}

export function formatDistance(meters: number): string {
  if (!Number.isFinite(meters)) return '0 m';
  if (meters < 1000) return `${Math.round(meters)} m`;
  return `${(meters / 1000).toFixed(2)} km`;
}

export function formatDurationCompact(totalSeconds: number): string {
  if (!Number.isFinite(totalSeconds) || totalSeconds <= 0) return '0 min';
  const hours = Math.floor(totalSeconds / 3600);
  const minutes = Math.floor((totalSeconds % 3600) / 60);
  if (hours > 0) return `${hours}h ${minutes}m`;
  return `${minutes} min`;
}

export function formatTimer(totalSeconds: number): string {
  const safe = Math.max(0, Math.floor(totalSeconds));
  const hours = Math.floor(safe / 3600);
  const minutes = Math.floor((safe % 3600) / 60);
  const seconds = safe % 60;
  if (hours > 0) return `${pad2(hours)}:${pad2(minutes)}:${pad2(seconds)}`;
  return `${pad2(minutes)}:${pad2(seconds)}`;
}

export function formatKm(km: number): string {
  const fixed = km.toFixed(1);
  return fixed.endsWith('.0') ? fixed.slice(0, -2) : fixed;
}

export function difficultyLabel(difficulty: number): string {
  const labels = ['轻松', '入门', '适中', '挑战', '极限'];
  return labels[Math.min(Math.max(difficulty - 1, 0), labels.length - 1)];
}

export function coverSrc(id: string, size: 480 | 960 = 480): string {
  return `/img/routes/${id}-${size}.webp`;
}

export function focusSecondsForKm(distanceKm: number): number {
  return (distanceKm * 1000) / 100 * 60;
}