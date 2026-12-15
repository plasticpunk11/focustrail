import type { ReactNode } from 'react';

const P: Record<string, ReactNode> = {
  search: (
    <>
      <circle cx="11" cy="11" r="7" />
      <path d="m21 21-4.3-4.3" />
    </>
  ),
  sliders: (
    <>
      <line x1="4" y1="6" x2="20" y2="6" />
      <line x1="7" y1="12" x2="17" y2="12" />
      <line x1="10" y1="18" x2="14" y2="18" />
    </>
  ),
  back: <path d="m15 18-6-6 6-6" />,
  arrowRight: (
    <>
      <path d="M5 12h14" />
      <path d="M13 6l6 6-6 6" />
    </>
  ),
  chevronRight: <path d="m9 18 6-6-6-6" />,
  chevronDown: <path d="m6 9 6 6 6-6" />,
  x: <path d="M18 6 6 18M6 6l12 12" />,
  star: (
    <path d="M12 2.6l2.9 6.1 6.7.9-4.9 4.6 1.2 6.6-5.9-3.2-5.9 3.2 1.2-6.6L2.4 9.6l6.7-.9z" />
  ),
  pin: (
    <>
      <path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z" />
      <circle cx="12" cy="10" r="3" />
    </>
  ),
  route: (
    <>
      <circle cx="6" cy="19" r="2.2" />
      <circle cx="18" cy="5" r="2.2" />
      <path d="M8 19h5a4 4 0 0 0 0-8h-2a4 4 0 0 1 0-8h5" />
    </>
  ),
  mountain: <path d="M3 18 9 6l4 8 3-5 5 9" />,
  flag: (
    <>
      <path d="M5 22V4" />
      <path d="M5 4h8l-1.2 3H21l-2.2 4.5L21 16h-8l-1.2-3H5" />
    </>
  ),
  tent: (
    <>
      <path d="M3.5 20 12 4l8.5 16" />
      <path d="M12 10v10" />
      <path d="M8.5 20h7" />
    </>
  ),
  house: (
    <>
      <path d="M3 10.5 12 3l9 7.5" />
      <path d="M5.5 9.5V21h13V9.5" />
    </>
  ),
  info: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="M12 11v5" />
      <path d="M12 8h.01" />
    </>
  ),
  download: (
    <>
      <path d="M12 3v12" />
      <path d="m7 11 5 5 5-5" />
      <path d="M4 19h16" />
    </>
  ),
  compass: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="m15.5 8.5-2 5-5 2 2-5z" />
    </>
  ),
  clock: (
    <>
      <circle cx="12" cy="13" r="8" />
      <path d="M12 9v4l2.4 2" />
      <path d="M9 2h6" />
    </>
  ),
  check: <path d="M20 6 9 17l-5-5" />,
  lock: (
    <>
      <rect x="5" y="11" width="14" height="10" rx="2" />
      <path d="M8 11V8a4 4 0 0 1 8 0v3" />
    </>
  ),
  play: <path d="M8 5v14l11-7z" />,
  pause: (
    <>
      <rect x="6" y="4" width="4" height="16" rx="1" />
      <rect x="14" y="4" width="4" height="16" rx="1" />
    </>
  ),
  stop: <rect x="5" y="5" width="14" height="14" rx="2" />,
  volume: (
    <>
      <path d="M11 5 6 9H2v6h4l5 4z" />
      <path d="M15.5 8.5a5 5 0 0 1 0 7" />
    </>
  ),
  plus: (
    <>
      <path d="M12 5v14" />
      <path d="M5 12h14" />
    </>
  ),
  minus: <path d="M5 12h14" />,
  wind: (
    <>
      <path d="M3 8h11a3 3 0 1 0-3-3" />
      <path d="M3 12h15a3 3 0 1 1-3 3" />
      <path d="M3 16h7" />
    </>
  ),
  waves: (
    <>
      <path d="M2 12c2.5 0 2.5-2 5-2s2.5 2 5 2 2.5-2 5-2 2.5 2 5 2" />
      <path d="M2 17c2.5 0 2.5-2 5-2s2.5 2 5 2 2.5-2 5-2 2.5 2 5 2" />
    </>
  ),
  flame: (
    <path d="M12 22c4 0 6.5-2.6 6.5-6.2 0-3.1-2-5.5-4.2-7.1C12.6 7.2 11 5.3 11 3c-2 1.6-3.7 4-4.6 6.3C5 10.8 5.5 13 5.5 15.8 5.5 19.4 8 22 12 22Z" />
  ),
  leaf: (
    <>
      <path d="M4 20c0-9 6-15 16-15 0 10-6 15-16 15Z" />
      <path d="M4 20 15 9" />
    </>
  ),
  rain: (
    <>
      <path d="M6 16a5 5 0 1 1 1.2-9.9A6 6 0 0 1 19 8.5 4.5 4.5 0 0 1 18 17H6" />
      <path d="M8 20l-1 2M12 20l-1 2M16 20l-1 2" />
    </>
  ),
  bird: (
    <>
      <path d="M16 7h.01" />
      <path d="M3 12c3 0 5-2 7-2s4 1.5 5 4c1 2.4-.5 5-3 5-4 0-6-3-9-7Z" />
      <path d="M9 12 7 8" />
    </>
  ),
  footprints: (
    <>
      <path d="M5 16c0-3 1.5-5 1.5-8a2.5 2.5 0 0 1 5 0c0 2-1 3-1 5 0 2 1 3 1 5a3 3 0 0 1-6 0Z" />
      <path d="M15 20c0-3 1.5-5 1.5-8a2.5 2.5 0 0 1 5 0c0 2-1 3-1 5 0 2 1 3 1 5a3 3 0 0 1-6 0Z" />
    </>
  ),
  snow: (
    <>
      <path d="M12 3v18" />
      <path d="m8 6 4 4 4-4M8 18l4-4 4 4" />
    </>
  ),
  bug: (
    <>
      <circle cx="12" cy="13" r="5" />
      <path d="M12 8V5M9 4l1.5 2M15 4l-1.5 2M7 11l-3-1M7 15l-3 1M17 11l3-1M17 15l3 1M10 19l-1 2M14 19l1 2" />
    </>
  ),
  timer: (
    <>
      <circle cx="12" cy="14" r="7" />
      <path d="M12 11v3l2 2M10 2h4M12 2v3" />
    </>
  ),
  playCircle: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="M10 8.5 16 12l-6 3.5z" />
    </>
  ),
};

export function Ico({
  name,
  size = 18,
  className = '',
  strokeWidth,
}: {
  name: keyof typeof P | string;
  size?: number;
  className?: string;
  strokeWidth?: number;
}) {
  return (
    <svg
      className={`ico ${className}`.trim()}
      width={size}
      height={size}
      viewBox="0 0 24 24"
      aria-hidden="true"
      style={strokeWidth ? { strokeWidth } : undefined}
    >
      {P[name] ?? P.info}
    </svg>
  );
}