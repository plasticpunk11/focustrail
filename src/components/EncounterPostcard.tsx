import React from 'react';
import { Binoculars, Mountain } from 'lucide-react';
import { TrailEncounter, WildlifeMotif } from '../types/focustrail';

interface EncounterPostcardProps {
  encounter: TrailEncounter;
  routeName?: string;
  obtainedAt?: string;
  compact?: boolean;
}

const WildlifeSilhouette: React.FC<{ motif: WildlifeMotif; color: string }> = ({ motif, color }) => {
  if (motif === 'vista') {
    return (
      <g fill="none" stroke={color} strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
        <circle cx="242" cy="54" r="14" fill={color} fillOpacity="0.22" />
        <path d="M214 54h10M260 54h10M242 26v10M242 72v10" opacity="0.7" />
      </g>
    );
  }
  if (motif === 'chough' || motif === 'falcon' || motif === 'ptarmigan' || motif === 'vulture' || motif === 'stork' || motif === 'crane') {
    // Graceful soaring mountain bird silhouette
    return (
      <g transform="translate(205, 42)" fill={color}>
        <path d="M4 22 C16 8, 28 8, 38 18 C48 8, 60 8, 72 20 C58 16, 46 18, 38 25 C28 18, 16 16, 4 22 Z" opacity="0.92" />
        <circle cx="38" cy="23" r="3.2" />
        <path d="M41 23 L49 21 L41 25 Z" opacity="0.85" />
      </g>
    );
  }
  if (motif === 'ibex' || motif === 'bharal' || motif === 'gazelle' || motif === 'muskdeer') {
    // Horned alpine ungulate silhouette standing on ridge
    return (
      <g transform="translate(216, 86)" fill={color}>
        <ellipse cx="22" cy="18" rx="13" ry="7" />
        <path d="M12 22 L10 34 M18 22 L17 34 M27 22 L28 34 M33 22 L35 34" stroke={color} strokeWidth="2.6" strokeLinecap="round" />
        <path d="M31 15 L38 7 L43 9 L36 18 Z" />
        <path d="M36 7 C32 -4, 20 -6, 15 1" fill="none" stroke={color} strokeWidth="2.2" strokeLinecap="round" />
      </g>
    );
  }
  // Small forest/alpine mammals (squirrel, marmot, redpanda, snowleopard, hare, monkey, pheasant)
  return (
    <g transform="translate(218, 92)" fill={color}>
      <ellipse cx="20" cy="16" rx="11" ry="7.5" />
      <circle cx="31" cy="11" r="5.5" />
      <circle cx="30" cy="4.5" r="2" />
      <circle cx="34" cy="5.5" r="2" />
      <path d="M10 17 C2 11, 2 2, 10 3 C14 4, 13 11, 12 16 Z" opacity="0.9" />
      <path d="M14 21 L13 28 M26 21 L27 28" stroke={color} strokeWidth="2.5" strokeLinecap="round" />
    </g>
  );
};

export const EncounterPostcard: React.FC<EncounterPostcardProps> = ({
  encounter,
  routeName,
  obtainedAt,
  compact = false,
}) => {
  const { palette } = encounter;
  const gradId = `sky-${encounter.id}`;

  return (
    <div className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] overflow-hidden">
      {/* Illustrated Scenic Vector Artwork */}
      <div className={`relative w-full overflow-hidden ${compact ? 'h-32' : 'h-44'}`}>
        <svg
          viewBox="0 0 320 180"
          preserveAspectRatio="xMidYMid slice"
          className="w-full h-full block"
          role="img"
          aria-label={encounter.title}
        >
          <defs>
            <linearGradient id={gradId} x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor={palette.skyTop} />
              <stop offset="100%" stopColor={palette.skyBottom} />
            </linearGradient>
          </defs>
          <rect width="320" height="180" fill={`url(#${gradId})`} />

          {/* Sun / Moon disc */}
          <circle cx="68" cy="52" r="22" fill={palette.accent} fillOpacity="0.88" />
          <circle cx="68" cy="52" r="34" fill={palette.accent} fillOpacity="0.18" />

          {/* Distant Topographic Contour Lines */}
          <path
            d="M0 95 Q85 68 175 88 T320 76"
            fill="none"
            stroke="#ffffff"
            strokeOpacity="0.16"
            strokeWidth="1"
          />
          <path
            d="M0 108 Q95 82 185 102 T320 92"
            fill="none"
            stroke="#ffffff"
            strokeOpacity="0.12"
            strokeWidth="1"
          />

          {/* Back Ridge */}
          <path
            d="M0 180 L0 116 L58 84 L126 118 L194 74 L268 112 L320 92 L320 180 Z"
            fill={palette.ridgeBack}
          />

          {/* Front Ridge */}
          <path
            d="M0 180 L0 138 L44 122 L114 146 L176 114 L244 134 L320 118 L320 180 Z"
            fill={palette.ridgeFront}
          />

          {/* Wildlife or Vista Motif */}
          <WildlifeSilhouette motif={encounter.motif} color={palette.accent} />
        </svg>

        {/* Subtle Scrim & Elevation Postmark */}
        <div className="absolute inset-0 bg-gradient-to-t from-black/55 via-transparent to-black/20 pointer-events-none" />
        <div className="absolute top-3 left-3.5 right-3.5 flex items-center justify-between text-[11px] text-white/90">
          <span className="flex items-center gap-1.5 font-medium">
            {encounter.kind === 'wildlife' ? (
              <Binoculars className="w-3.5 h-3.5" />
            ) : (
              <Mountain className="w-3.5 h-3.5" />
            )}
            <span>{encounter.kind === 'wildlife' ? '沿途野生物' : '山野风光'}</span>
          </span>
          <span className="font-mono-tabular">{encounter.elevationM} m</span>
        </div>
        <div className="absolute bottom-3 left-3.5 right-3.5">
          <p className="text-[10px] text-white/80 font-mono-tabular">
            {encounter.milestoneName} · {encounter.subtitle}
          </p>
          <h3 className="font-serif-editorial text-lg font-semibold text-white leading-tight mt-0.5">
            {encounter.title}
          </h3>
        </div>
      </div>

      {/* Postcard Story Copy */}
      {!compact && (
        <div className="p-4 space-y-2.5">
          <p className="text-xs text-[var(--ink-secondary)] leading-relaxed">{encounter.story}</p>
          <div className="pt-2 border-t border-[var(--hairline)] flex items-center justify-between text-[11px] text-[var(--ink-muted)]">
            <span>{routeName ?? '山野路线'}</span>
            <span className="font-mono-tabular">
              {obtainedAt
                ? new Date(obtainedAt).toLocaleDateString('zh-CN')
                : '本次新收录'}
            </span>
          </div>
        </div>
      )}
    </div>
  );
};

export function renderPostcardDataUrl(
  encounter: TrailEncounter,
  routeName: string,
  nickname: string
): string | null {
  const canvas = document.createElement('canvas');
  canvas.width = 720;
  canvas.height = 900;
  const ctx = canvas.getContext('2d');
  if (!ctx) return null;

  // Paper frame
  ctx.fillStyle = '#f6f4ee';
  ctx.fillRect(0, 0, 720, 900);

  ctx.strokeStyle = 'rgba(17,17,18,0.12)';
  ctx.lineWidth = 2;
  ctx.strokeRect(28, 28, 664, 844);

  // Artwork canvas
  const { palette } = encounter;
  const skyGrad = ctx.createLinearGradient(52, 52, 52, 472);
  skyGrad.addColorStop(0, palette.skyTop);
  skyGrad.addColorStop(1, palette.skyBottom);
  ctx.fillStyle = skyGrad;
  ctx.fillRect(52, 52, 616, 420);

  // Accent sun/moon
  ctx.fillStyle = palette.accent;
  ctx.beginPath();
  ctx.arc(170, 160, 42, 0, Math.PI * 2);
  ctx.fill();

  // Back ridge
  ctx.fillStyle = palette.ridgeBack;
  ctx.beginPath();
  ctx.moveTo(52, 472);
  ctx.lineTo(52, 330);
  ctx.lineTo(175, 250);
  ctx.lineTo(310, 325);
  ctx.lineTo(445, 225);
  ctx.lineTo(580, 310);
  ctx.lineTo(668, 270);
  ctx.lineTo(668, 472);
  ctx.closePath();
  ctx.fill();

  // Front ridge
  ctx.fillStyle = palette.ridgeFront;
  ctx.beginPath();
  ctx.moveTo(52, 472);
  ctx.lineTo(52, 382);
  ctx.lineTo(145, 345);
  ctx.lineTo(285, 398);
  ctx.lineTo(410, 322);
  ctx.lineTo(545, 372);
  ctx.lineTo(668, 338);
  ctx.lineTo(668, 472);
  ctx.closePath();
  ctx.fill();

  // Circular postmark stamp
  ctx.strokeStyle = 'rgba(17,17,18,0.45)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.arc(590, 560, 44, 0, Math.PI * 2);
  ctx.stroke();
  ctx.fillStyle = '#111112';
  ctx.font = '600 13px monospace';
  ctx.textAlign = 'center';
  ctx.fillText(`${encounter.elevationM}M`, 590, 556);
  ctx.font = '400 11px sans-serif';
  ctx.fillText('FOCUSTRAIL', 590, 574);
  ctx.textAlign = 'left';

  // Text block
  ctx.fillStyle = '#6b6b72';
  ctx.font = '500 18px monospace';
  ctx.fillText(`${routeName} · ${encounter.milestoneName}`, 56, 540);

  ctx.fillStyle = '#111112';
  ctx.font = '600 40px serif';
  ctx.fillText(encounter.title, 56, 598);

  ctx.fillStyle = '#55555c';
  ctx.font = '400 18px monospace';
  ctx.fillText(encounter.subtitle, 56, 634);

  // Wrap story text
  ctx.fillStyle = '#2d2d32';
  ctx.font = '400 22px sans-serif';
  const chars = encounter.story.split('');
  let line = '';
  let y = 690;
  for (const ch of chars) {
    const test = line + ch;
    if (ctx.measureText(test).width > 590) {
      ctx.fillText(line, 56, y);
      line = ch;
      y += 34;
    } else {
      line = test;
    }
  }
  if (line) ctx.fillText(line, 56, y);

  // Footer
  ctx.fillStyle = '#7c7c84';
  ctx.font = '400 18px sans-serif';
  ctx.fillText(`采集者：${nickname}`, 56, 832);
  ctx.textAlign = 'right';
  ctx.fillText(new Date().toLocaleDateString('zh-CN'), 664, 832);
  ctx.textAlign = 'left';

  return canvas.toDataURL('image/png');
}
