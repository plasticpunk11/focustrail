import { useState } from 'react';
import type { HikingDestination } from '../globe/styles';

interface DestinationArtworkProps {
  destination: HikingDestination;
  className?: string;
}

// Hand-crafted watercolor-palette inline SVG illustrations for slots 7 & 8
// (respects the 6-call generate_image platform cap while staying 100% cohesive!)
function LofotenSvg() {
  return (
    <svg viewBox="0 0 120 120" className="w-full h-full block" aria-hidden="true">
      <defs>
        <linearGradient id="lofSky" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#89c9dc" />
          <stop offset="52%" stopColor="#cfe8ec" />
          <stop offset="100%" stopColor="#eef6f2" />
        </linearGradient>
        <linearGradient id="lofSea" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#72bdd4" />
          <stop offset="100%" stopColor="#4c9bb5" />
        </linearGradient>
      </defs>
      <rect width="120" height="120" fill="url(#lofSky)" />
      {/* Soft clouds */}
      <ellipse cx="28" cy="24" rx="22" ry="8" fill="#ffffff" opacity="0.8" />
      <ellipse cx="92" cy="30" rx="20" ry="7" fill="#ffffff" opacity="0.72" />
      {/* Distant aurora whisper */}
      <path d="M12 18 Q48 6 88 20 T118 14" stroke="#75e3bc" strokeWidth="4" fill="none" opacity="0.32" strokeLinecap="round" />
      {/* Steep Norwegian fjord peaks */}
      <path d="M-4 76 L26 30 L42 54 L60 22 L82 58 L98 34 L124 76 Z" fill="#89989e" />
      <path d="M26 30 L34 48 L22 58 L14 66 Z" fill="#f1f6f7" opacity="0.78" />
      <path d="M60 22 L70 46 L56 54 L49 62 Z" fill="#f4f8f8" opacity="0.82" />
      <path d="M98 34 L108 56 L92 60 Z" fill="#eef4f5" opacity="0.72" />
      {/* Emerald moss foothills */}
      <path d="M0 74 Q32 62 66 73 T120 70 L120 82 L0 82 Z" fill="#6ab55b" />
      {/* Arctic bay */}
      <rect x="0" y="76" width="120" height="44" fill="url(#lofSea)" />
      <path d="M10 92 H44 M68 100 H108 M26 108 H64" stroke="#e8f6f7" strokeWidth="1.6" strokeLinecap="round" opacity="0.55" />
      {/* Tiny terracotta rorbuer cabins on rocky islet */}
      <path d="M64 82 Q82 72 108 82 L106 89 L64 89 Z" fill="#879388" />
      <rect x="74" y="72" width="11" height="9" rx="1" fill="#c95b45" />
      <path d="M72 72 L79.5 66 L87 72 Z" fill="#7c4237" />
      <rect x="88" y="74" width="9" height="8" rx="1" fill="#d96b52" />
      <path d="M86 74 L92.5 69 L99 74 Z" fill="#7c4237" />
      <rect x="78" y="75" width="3" height="3" fill="#fff2c2" />
    </svg>
  );
}

function MilfordSvg() {
  return (
    <svg viewBox="0 0 120 120" className="w-full h-full block" aria-hidden="true">
      <defs>
        <linearGradient id="milSky" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#9cd1e0" />
          <stop offset="65%" stopColor="#dceef0" />
          <stop offset="100%" stopColor="#f5f8f2" />
        </linearGradient>
        <linearGradient id="milSea" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#5aaabf" />
          <stop offset="100%" stopColor="#3c8399" />
        </linearGradient>
      </defs>
      <rect width="120" height="120" fill="url(#milSky)" />
      <ellipse cx="60" cy="24" rx="28" ry="9" fill="#ffffff" opacity="0.78" />
      {/* Far Mitre Peak silhouette */}
      <path d="M36 78 L64 26 L88 78 Z" fill="#7f9694" />
      <path d="M64 26 L71 48 L59 54 Z" fill="#ecf3f3" opacity="0.65" />
      {/* Steep rainforest fjord walls */}
      <path d="M0 30 L32 42 L48 80 L0 80 Z" fill="#4f994a" />
      <path d="M0 30 L24 44 L22 80 L0 80 Z" fill="#63b057" opacity="0.7" />
      <path d="M120 34 L86 48 L72 80 L120 80 Z" fill="#498f46" />
      <path d="M120 44 L94 56 L84 80 L120 80 Z" fill="#67b45c" opacity="0.65" />
      {/* Silver ribbon waterfalls */}
      <path d="M22 46 Q25 62 24 79" stroke="#f0f9fa" strokeWidth="3" fill="none" opacity="0.85" strokeLinecap="round" />
      <path d="M98 52 Q95 66 96 79" stroke="#f0f9fa" strokeWidth="2.4" fill="none" opacity="0.78" strokeLinecap="round" />
      {/* Soft fjord mist */}
      <ellipse cx="26" cy="77" rx="14" ry="5" fill="#eef7f7" opacity="0.75" />
      <ellipse cx="95" cy="77" rx="12" ry="4" fill="#eef7f7" opacity="0.65" />
      {/* Serene sound water */}
      <rect x="0" y="78" width="120" height="42" fill="url(#milSea)" />
      <path d="M18 90 H56 M66 98 H104 M30 106 H82" stroke="#def2f4" strokeWidth="1.5" strokeLinecap="round" opacity="0.45" />
      {/* Foreground fern leaves hint */}
      <path d="M-2 120 Q12 96 28 108 Q16 112 10 120 Z" fill="#478c41" />
    </svg>
  );
}

export function DestinationArtwork({ destination, className = '' }: DestinationArtworkProps) {
  const [failed, setFailed] = useState(false);

  if (destination.imageUrl && !failed) {
    return (
      <img
        src={destination.imageUrl}
        alt={`${destination.name} 手绘水彩插画`}
        referrerPolicy="no-referrer"
        onError={() => setFailed(true)}
        className={`w-full h-full object-cover scale-[1.16] ${className}`}
      />
    );
  }

  if (destination.id === 'lofoten') {
    return <LofotenSvg />;
  }

  if (destination.id === 'milford') {
    return <MilfordSvg />;
  }

  // Fallback gradient (zero broken image guarantee)
  return (
    <div
      className={`w-full h-full bg-gradient-to-br from-[#83c8dc] via-[#84c561] to-[#ebe3ba] ${className}`}
      aria-label={destination.name}
    />
  );
}
