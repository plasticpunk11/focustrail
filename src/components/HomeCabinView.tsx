import React, { useEffect, useMemo, useState } from 'react';
import {
  Armchair,
  Binoculars,
  BookOpen,
  Camera,
  Flame,
  Map as MapIcon,
  ShoppingBag,
  Sparkles,
  Tag,
} from 'lucide-react';
import { TRAIL_ENCOUNTERS } from '../data/encounters';
import { useAppStore } from '../store/useAppStore';
import { CabinPropKey } from '../types/focustrail';
import { BaseObjectId } from '../utils/baseSceneBuilder';
import { BaseDiorama3D } from './BaseDiorama3D';
import { BaseStatsModal, JournalModal, PhotoAlbumModal } from './BaseModals';

type LocalModalType = 'journal' | 'photos' | 'stats' | null;

const DOCK_ITEMS: {
  id: BaseObjectId;
  label: string;
  Icon: React.FC<{ className?: string }>;
}[] = [
  { id: 'desk', label: '书桌·日记', Icon: BookOpen },
  { id: 'cabinet', label: '陈列柜·收集品', Icon: Sparkles },
  { id: 'postcardrack', label: '明信片架·奇遇', Icon: Binoculars },
  { id: 'photos', label: '照片墙·影集', Icon: Camera },
  { id: 'sofa', label: '沙发·手账', Icon: Armchair },
  { id: 'fireplace', label: '壁炉·成就', Icon: Flame },
  { id: 'maptable', label: '地图桌·足迹', Icon: MapIcon },
];

export const HomeCabinView: React.FC = () => {
  const {
    state,
    totalFocusSeconds,
    completedTreks,
    setActiveTab,
    setShowStore,
    setShowSouvenirBook,
    setShowAchievementBook,
    setShowEncounterBook,
  } = useAppStore();

  const [activeModal, setActiveModal] = useState<LocalModalType>(null);
  const [showLabels, setShowLabels] = useState(true);
  const [localHour, setLocalHour] = useState(() => new Date().getHours());

  // Sync Base Day/Night scene automatically with user's real local clock
  useEffect(() => {
    const timer = window.setInterval(() => {
      setLocalHour(new Date().getHours());
    }, 60_000);
    return () => window.clearInterval(timer);
  }, []);

  const unlockedPropKeys = useMemo<CabinPropKey[]>(() => {
    const keys = new Set<CabinPropKey>();
    const unlockedIds = new Set(state.unlockedEncounters.map((u) => u.encounterId));
    TRAIL_ENCOUNTERS.forEach((enc) => {
      if (unlockedIds.has(enc.id)) {
        keys.add(enc.cabinPropKey);
      }
    });
    return Array.from(keys);
  }, [state.unlockedEncounters]);

  const totalHours = Math.floor(totalFocusSeconds / 3600);
  const baseTier = completedTreks.length >= 5 ? 3 : completedTreks.length >= 2 ? 2 : 1;
  const fireLevel = totalHours >= 100 ? 3 : totalHours >= 10 ? 2 : 1;

  const isNight = localHour >= 18 || localHour < 6;
  const highAnim = state.settings.animationQuality === 'high';

  const handleSelectObject = (id: BaseObjectId) => {
    switch (id) {
      case 'desk':
        setActiveModal('journal');
        break;
      case 'cabinet':
        setShowSouvenirBook(true);
        break;
      case 'postcardrack':
        setShowEncounterBook(true);
        break;
      case 'photos':
        setActiveModal('photos');
        break;
      case 'sofa':
        setActiveModal('stats');
        break;
      case 'fireplace':
        setShowAchievementBook(true);
        break;
      case 'maptable':
        setActiveTab('archive');
        break;
    }
  };

  const getDockBadge = (id: BaseObjectId): string | null => {
    if (id === 'desk') return String(state.journalEntries.length);
    if (id === 'cabinet') return String(state.obtainedSouvenirIds.length);
    if (id === 'postcardrack') return String(state.unlockedEncounters.length);
    if (id === 'photos') return String(state.tripPhotos.length);
    if (id === 'maptable') return String(completedTreks.length);
    return null;
  };

  const hudSurfaceClass = isNight
    ? 'bg-[#181c28]/92 text-[#f5f5f3] border-white/15'
    : 'bg-[#fcfaf5]/94 text-[#23211e] border-[#23211e]/15';

  return (
    <div className="relative w-full h-[100dvh] overflow-hidden">
      {/* Fullscreen Fixed 2.5D Isometric Corner Diorama */}
      <BaseDiorama3D
        isNight={isNight}
        highAnim={highAnim}
        souvenirCount={state.obtainedSouvenirIds.length}
        completedCount={completedTreks.length}
        fireLevel={fireLevel}
        journalCount={state.journalEntries.length}
        photoCount={state.tripPhotos.length}
        encounterCount={state.unlockedEncounters.length}
        unlockedPropKeys={unlockedPropKeys}
        showLabels={showLabels}
        onSelectObject={handleSelectObject}
      />

      {/* Minimal Floating Header (no backdrop-blur over WebGL) */}
      <header className="pointer-events-none absolute top-0 left-0 right-0 z-20 px-4 pt-4 flex items-start justify-between gap-2">
        <button
          type="button"
          onClick={() => setActiveModal('stats')}
          className={`pointer-events-auto min-h-[44px] px-3.5 py-2 rounded-2xl border shadow-sm text-left transition-transform active:scale-[0.98] ${hudSurfaceClass}`}
        >
          <p className="font-serif-editorial text-base font-semibold leading-tight">
            {state.settings.nickname}的基地
          </p>
          <p className="text-[11px] opacity-65 mt-0.5 whitespace-nowrap">
            Lv.{baseTier} · {isNight ? '星夜微光' : '山间日光'}
          </p>
        </button>

        <div className="pointer-events-auto flex items-center gap-1.5">
          <button
            type="button"
            onClick={() => setShowLabels((v) => !v)}
            aria-label={showLabels ? '隐藏物件标签' : '显示物件标签'}
            title={showLabels ? '隐藏物件标签' : '显示物件标签'}
            className={`min-h-[44px] min-w-[44px] px-2.5 rounded-2xl border shadow-sm flex items-center justify-center gap-1 text-xs font-medium whitespace-nowrap shrink-0 active:scale-95 transition-transform ${
              showLabels
                ? hudSurfaceClass
                : isNight
                ? 'bg-[#f5f5f3] text-[#111112] border-[#f5f5f3]'
                : 'bg-[#181715] text-[#f8f6f0] border-[#181715]'
            }`}
          >
            <Tag className="w-3.5 h-3.5" />
            <span className="hidden sm:inline">标签</span>
          </button>

          <button
            type="button"
            onClick={() => setShowStore(true)}
            aria-label="打开路线商店"
            className={`min-h-[44px] px-3 rounded-2xl border shadow-sm flex items-center gap-1.5 text-xs font-medium whitespace-nowrap shrink-0 active:scale-95 transition-transform ${hudSurfaceClass}`}
          >
            <ShoppingBag className="w-3.5 h-3.5" />
            <span>{state.isPro ? 'Pro' : '商店'}</span>
          </button>
        </div>
      </header>

      {/* Bottom Compact Object Shortcut Dock (thumb-zone accessibility above BottomNav) */}
      <div
        className="pointer-events-none absolute left-0 right-0 z-20 px-3"
        style={{ bottom: 'calc(env(safe-area-inset-bottom, 0px) + 74px)' }}
      >
        <div className="pointer-events-auto flex items-center gap-1.5 overflow-x-auto pb-1 no-scrollbar">
          {DOCK_ITEMS.map(({ id, label, Icon }) => {
            const badge = getDockBadge(id);
            return (
              <button
                key={id}
                type="button"
                onClick={() => handleSelectObject(id)}
                className={`min-h-[44px] px-3 rounded-2xl border shadow-sm flex items-center gap-1.5 text-xs font-medium whitespace-nowrap shrink-0 active:scale-95 transition-transform ${hudSurfaceClass}`}
              >
                <Icon className="w-3.5 h-3.5 opacity-80" />
                <span>{label}</span>
                {badge !== null && (
                  <span className="font-mono-tabular text-[11px] opacity-60">{badge}</span>
                )}
              </button>
            );
          })}
        </div>
      </div>

      {/* Indoor Object Feature Modals */}
      <JournalModal open={activeModal === 'journal'} onClose={() => setActiveModal(null)} />
      <PhotoAlbumModal open={activeModal === 'photos'} onClose={() => setActiveModal(null)} />
      <BaseStatsModal
        open={activeModal === 'stats'}
        onClose={() => setActiveModal(null)}
        onOpenJournal={() => setActiveModal('journal')}
        onOpenPhotos={() => setActiveModal('photos')}
        onOpenSouvenirs={() => setShowSouvenirBook(true)}
        onOpenAchievements={() => setShowAchievementBook(true)}
        onOpenEncounters={() => setShowEncounterBook(true)}
      />
    </div>
  );
};

