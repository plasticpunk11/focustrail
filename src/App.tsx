import React from 'react';
import { AppProvider, useAppStore } from './store/useAppStore';
import { BottomNav } from './components/BottomNav';
import { OnboardingFlow } from './components/OnboardingFlow';
import { HomeView } from './components/HomeView';
import { ExploreMapView } from './components/ExploreMapView';
import { ArchiveView } from './components/ArchiveView';
import { HomeCabinView } from './components/HomeCabinView';
import { RouteDetailSheet } from './components/RouteDetailSheet';
import { DepartureConfigSheet } from './components/DepartureConfigSheet';
import { FocusSessionView } from './components/FocusSessionView';
import { SettlementView } from './components/SettlementView';
import { StoreModal } from './components/StoreModal';
import { SettingsModal } from './components/SettingsModal';
import { AchievementBookModal, EncounterBookModal, SouvenirBookModal } from './components/CollectionModals';

const FocusTrailShell: React.FC = () => {
  const {
    state,
    activeTab,
    setActiveTab,
    completeOnboarding,
    detailRouteId,
    configRouteId,
    runningFocus,
    settlementResult,
    showStore,
    showSettings,
    showSouvenirBook,
    showAchievementBook,
    showEncounterBook,
  } = useAppStore();

  return (
    <div className="min-h-[100dvh] w-full bg-[var(--bg-canvas)] text-[var(--ink-primary)] flex justify-center">
      {/* Mobile-first constrained frame (full-bleed on phones, centered clean frame on wider screens) */}
      <main className="relative w-full max-w-[430px] min-h-[100dvh] bg-[var(--bg-canvas)] sm:border-x sm:border-[var(--hairline)] overflow-x-hidden">
        {!state.hasSeenOnboarding &&
          !(typeof window !== 'undefined' && window.location.search.includes('tab=explore')) && (
            <OnboardingFlow onFinish={completeOnboarding} />
          )}

        {activeTab === 'home' && <HomeView />}
        {activeTab === 'explore' && <ExploreMapView />}
        {activeTab === 'archive' && <ArchiveView />}
        {activeTab === 'cabin' && <HomeCabinView />}

        <BottomNav
          activeTab={activeTab}
          onSelect={setActiveTab}
          floating={activeTab === 'explore'}
        />

        {/* Route Flow & Fullscreen Overlays */}
        {detailRouteId && <RouteDetailSheet />}
        {configRouteId && <DepartureConfigSheet />}
        {runningFocus && (
          <FocusSessionView
            key={`${runningFocus.routeId}-${runningFocus.config.timerMode}-${runningFocus.config.tagId}-${runningFocus.config.durationMinutes}-${runningFocus.config.demoSpeedMultiplier}-${runningFocus.restoredSnapshot?.savedAtMs ?? 'new'}`}
          />
        )}
        {settlementResult && <SettlementView />}

        {/* Secondary Modals */}
        {showStore && <StoreModal />}
        {showSettings && <SettingsModal />}
        {showSouvenirBook && <SouvenirBookModal />}
        {showAchievementBook && <AchievementBookModal />}
        {showEncounterBook && <EncounterBookModal />}
      </main>
    </div>
  );
};

export default function App() {
  return (
    <AppProvider>
      <FocusTrailShell />
    </AppProvider>
  );
}
