import type { HikingDestination } from '../globe/styles';
import { DestinationArtwork } from './DestinationArtwork';

interface DestinationPinCardProps {
  destination: HikingDestination;
  isSelected: boolean;
  isExtHovered: boolean;
  isLightTheme: boolean;
  onSelect: (id: string) => void;
  buttonRef?: (el: HTMLButtonElement | null) => void;
}

/**
 * Shared Polaroid photo-card pin marker rendered identically on both the
 * 3D globe and the 2D flat MapLibre map for seamless spatial continuity.
 */
export function DestinationPinCard({
  destination,
  isSelected,
  isExtHovered,
  isLightTheme,
  onSelect,
  buttonRef,
}: DestinationPinCardProps) {
  const routeCount = destination.routes.length;

  return (
    <button
      type="button"
      ref={buttonRef}
      onClick={() => onSelect(destination.id)}
      style={{ opacity: 0, willChange: 'transform, opacity' }}
      aria-label={`查看 ${destination.name} 的 ${routeCount} 条徒步路线`}
      className="group absolute top-0 left-0 flex flex-col items-center cursor-pointer select-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-amber-300/80 rounded-[10px]"
    >
      <div className="relative">
        {routeCount > 1 && (
          <span
            aria-hidden="true"
            className={`pointer-events-none absolute -top-[2px] -right-[3px] w-full h-full rounded-[9px] bg-[#f3f0e5] border border-slate-900/8 transition-transform duration-200 shadow-[0_4px_12px_rgba(0,0,0,0.28)] ${
              isExtHovered ? 'rotate-[7deg]' : 'rotate-[4deg] group-hover:rotate-[7deg]'
            }`}
          />
        )}

        <div
          className={`relative bg-white p-[3px] rounded-[9px] border transition-colors duration-150 ${
            isSelected || isExtHovered
              ? 'border-amber-400/95 shadow-[0_10px_28px_rgba(8,18,32,0.45)]'
              : isLightTheme
                ? 'border-slate-900/12 shadow-[0_6px_16px_rgba(30,48,64,0.20)]'
                : 'border-white/65 shadow-[0_7px_20px_rgba(8,18,28,0.42)] group-hover:shadow-[0_10px_24px_rgba(8,18,28,0.52)]'
          }`}
        >
          <div
            className={`relative rounded-[6px] overflow-hidden bg-[#dcebf0] transition-all duration-200 ${
              isSelected ? 'w-[54px] h-[54px]' : 'w-[46px] h-[46px]'
            }`}
          >
            <DestinationArtwork destination={destination} />
          </div>

          <div className="flex items-baseline justify-between gap-1 px-0.5 pt-[3px] pb-[1px] leading-none whitespace-nowrap">
            <span className="text-[10px] font-semibold text-slate-800 tracking-tight truncate max-w-[38px]">
              {destination.shortName}
            </span>
            <span className="text-[9px] font-medium text-slate-400 tabular-nums shrink-0">
              {routeCount}线
            </span>
          </div>
        </div>
      </div>

      <span
        aria-hidden="true"
        className={`relative z-10 w-[9px] h-[9px] bg-white rotate-45 -mt-[5px] rounded-[1px] border-r border-b ${
          isSelected || isExtHovered
            ? 'border-amber-400/95'
            : isLightTheme
              ? 'border-slate-900/10'
              : 'border-white/65'
        }`}
      />
    </button>
  );
}
