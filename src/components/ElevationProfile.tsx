import React, { useMemo } from 'react';
import { Route } from '../types/focustrail';
import { buildCumulativeTrack, getPositionAtMeters } from '../utils/geo';

interface ElevationProfileProps {
  route: Route;
  walkedMeters: number;
  height?: number;
}

export const ElevationProfile: React.FC<ElevationProfileProps> = ({
  route,
  walkedMeters,
  height = 104,
}) => {
  const width = 320;
  const padX = 12;
  const padY = 18;

  const { pathD, fillD, walkedX, walkedY, milestoneCoords, minEle, maxEle } = useMemo(() => {
    const track = buildCumulativeTrack(route.coordinates, route.distanceKm);
    const totalM = route.distanceKm * 1000 || 1;
    const eles = route.coordinates.map((c) => c.ele);
    const minE = Math.min(...eles);
    const maxE = Math.max(...eles);
    const spanE = Math.max(100, maxE - minE);

    const toX = (m: number) => padX + (m / totalM) * (width - padX * 2);
    const toY = (e: number) =>
      height - padY - ((e - minE) / spanE) * (height - padY * 2);

    const pts = route.coordinates.map((c, idx) => ({
      x: toX(track.cumMeters[idx]),
      y: toY(c.ele),
    }));

    const line = pts
      .map((p, i) => `${i === 0 ? 'M' : 'L'} ${p.x.toFixed(1)} ${p.y.toFixed(1)}`)
      .join(' ');

    const area = `${line} L ${pts[pts.length - 1].x.toFixed(1)} ${height - padY} L ${pts[0].x.toFixed(1)} ${height - padY} Z`;

    const curPos = getPositionAtMeters(track, walkedMeters);
    const clampedM = Math.max(0, Math.min(totalM, walkedMeters));

    const milestones = route.milestones.map((m) => {
      const mPos = getPositionAtMeters(track, m.km * 1000);
      return {
        name: m.name,
        x: toX(m.km * 1000),
        y: toY(mPos.ele),
        reached: walkedMeters >= m.km * 1000 - 1,
      };
    });

    return {
      pathD: line,
      fillD: area,
      walkedX: toX(clampedM),
      walkedY: toY(curPos.ele),
      milestoneCoords: milestones,
      minEle: minE,
      maxEle: maxE,
    };
  }, [route, walkedMeters, height]);

  return (
    <div className="w-full">
      <div className="flex items-center justify-between text-[11px] text-[var(--ink-muted)] font-mono-tabular mb-1.5">
        <span>海拔剖面 · {minEle}m – {maxEle}m</span>
        <span>+{route.elevationGainM}m 爬升</span>
      </div>
      <div className="w-full rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-2 py-1.5">
        <svg viewBox={`0 0 ${width} ${height}`} className="w-full h-auto overflow-visible">
          <defs>
            <linearGradient id={`eleGrad-${route.id}`} x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor="currentColor" stopOpacity="0.18" />
              <stop offset="100%" stopColor="currentColor" stopOpacity="0.01" />
            </linearGradient>
            <clipPath id={`walkedClip-${route.id}`}>
              <rect x="0" y="0" width={walkedX} height={height} />
            </clipPath>
          </defs>

          {/* Subtle baseline */}
          <line
            x1={padX}
            y1={height - padY}
            x2={width - padX}
            y2={height - padY}
            stroke="currentColor"
            strokeOpacity="0.12"
            strokeWidth="1"
          />

          {/* Unwalked profile */}
          <path
            d={pathD}
            fill="none"
            stroke="currentColor"
            strokeOpacity="0.25"
            strokeWidth="1.5"
            strokeDasharray="3 3"
          />

          {/* Walked filled area + crisp line */}
          <g clipPath={`url(#walkedClip-${route.id})`}>
            <path d={fillD} fill={`url(#eleGrad-${route.id})`} />
            <path d={pathD} fill="none" stroke="currentColor" strokeWidth="2.2" />
          </g>

          {/* Milestone markers */}
          {milestoneCoords.map((m, i) => (
            <g key={i}>
              <line
                x1={m.x}
                y1={m.y}
                x2={m.x}
                y2={height - padY}
                stroke="currentColor"
                strokeOpacity={m.reached ? 0.35 : 0.14}
                strokeWidth="1"
              />
              <circle
                cx={m.x}
                cy={m.y}
                r={m.reached ? 3 : 2.2}
                fill={m.reached ? 'currentColor' : 'var(--bg-surface)'}
                stroke="currentColor"
                strokeWidth="1.3"
              />
            </g>
          ))}

          {/* Current breakpoint flag */}
          {walkedMeters > 0 && (
            <g transform={`translate(${walkedX}, ${walkedY})`}>
              <line x1="0" y1="0" x2="0" y2="-13" stroke="currentColor" strokeWidth="1.5" />
              <polygon points="0,-13 8,-9.5 0,-6" fill="currentColor" />
              <circle cx="0" cy="0" r="3.5" fill="var(--bg-surface)" stroke="currentColor" strokeWidth="1.8" />
            </g>
          )}
        </svg>
      </div>
    </div>
  );
};
