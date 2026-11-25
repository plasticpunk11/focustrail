import React, { createContext, useContext, useEffect, useMemo, useState } from 'react';
import { ROUTES } from '../data/routes';
import { ACHIEVEMENTS } from '../data/achievements';
import { DEFAULT_FOCUS_TAGS, getEncounterForMilestone, TRAIL_ENCOUNTERS } from '../data/encounters';
import { assembleMomentOutputs } from '../data/trailJournals';
import {
  ActiveFocusSnapshot,
  ConvertRate,
  DepartureConfig,
  FocusSession,
  FocusTag,
  JournalEntry,
  MapStyle,
  PendingMoment,
  Route,
  SettlementResult,
  TabKey,
  TimerMode,
  TrailEncounter,
  Trek,
  TripPhoto,
  UnlockedEncounter,
  UserSettings,
} from '../types/focustrail';

const STORAGE_KEY = 'focustrail_demo_state_v1';

interface PersistedState {
  hasSeenOnboarding: boolean;
  settings: UserSettings;
  treks: Trek[];
  sessions: FocusSession[];
  unlockedRouteIds: string[];
  isPro: boolean;
  obtainedSouvenirIds: string[];
  dailyMinutesByDate: Record<string, number>;
  streakDays: number;
  lastActiveDate: string;
  journalEntries: JournalEntry[];
  tripPhotos: TripPhoto[];
  focusTags: FocusTag[];
  unlockedEncounters: UnlockedEncounter[];
  lastTagId: string;
  lastTimerMode: TimerMode;
  activeFocusSnapshot: ActiveFocusSnapshot | null;
}

function getDateKeyOffset(daysAgo: number): string {
  const d = new Date(Date.now() - daysAgo * 86400000);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

function getTodayKey(): string {
  return getDateKeyOffset(0);
}

function getYesterdayKey(): string {
  return getDateKeyOffset(1);
}

function makePastIso(daysAgo: number, hour: number, minute = 15): string {
  const d = new Date(Date.now() - daysAgo * 86400000);
  d.setHours(hour, minute, 0, 0);
  return d.toISOString();
}

function createInitialState(): PersistedState {
  const today = getTodayKey();
  const threeDaysAgo = makePastIso(3, 17, 20);
  const twoDaysAgo = makePastIso(2, 10, 15);

  // Seed realistic multi-week sessions so Forest-grade heatmap, trends, tags & peak hours are immediately meaningful
  const seededSpecs: {
    id: string;
    trekId: string;
    routeId: string;
    daysAgo: number;
    hour: number;
    minutes: number;
    tagId: string;
    distractCount: number;
    timerMode: TimerMode;
  }[] = [
    { id: 'sess-demo-0', trekId: 'trek-wugong-demo', routeId: 'wugongshan-classic', daysAgo: 0, hour: 9, minutes: 25, tagId: 'tag-work', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-1', trekId: 'trek-wugong-demo', routeId: 'wugongshan-classic', daysAgo: 1, hour: 20, minutes: 48, tagId: 'tag-read', distractCount: 1, timerMode: 'countdown' },
    { id: 'sess-demo-2', trekId: 'trek-wugong-demo', routeId: 'wugongshan-classic', daysAgo: 2, hour: 9, minutes: 25, tagId: 'tag-work', distractCount: 0, timerMode: 'countup' },
    { id: 'sess-demo-3', trekId: 'trek-fuji-paused', routeId: 'fuji-yoshida', daysAgo: 3, hour: 21, minutes: 42, tagId: 'tag-study', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-4', trekId: 'trek-xiangshan-done', routeId: 'xiangshan-loop', daysAgo: 4, hour: 15, minutes: 60, tagId: 'tag-write', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-5', trekId: 'trek-xiangshan-done', routeId: 'xiangshan-loop', daysAgo: 6, hour: 10, minutes: 60, tagId: 'tag-work', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-6', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 9, hour: 9, minutes: 45, tagId: 'tag-study', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-7', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 11, hour: 14, minutes: 55, tagId: 'tag-read', distractCount: 1, timerMode: 'countup' },
    { id: 'sess-demo-8', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 14, hour: 10, minutes: 40, tagId: 'tag-work', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-9', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 18, hour: 20, minutes: 35, tagId: 'tag-write', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-10', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 23, hour: 9, minutes: 50, tagId: 'tag-study', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-11', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 29, hour: 16, minutes: 30, tagId: 'tag-explore', distractCount: 0, timerMode: 'countup' },
    { id: 'sess-demo-12', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 35, hour: 10, minutes: 65, tagId: 'tag-work', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-13', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 44, hour: 21, minutes: 45, tagId: 'tag-read', distractCount: 0, timerMode: 'countdown' },
    { id: 'sess-demo-14', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 56, hour: 9, minutes: 75, tagId: 'tag-study', distractCount: 1, timerMode: 'countdown' },
    { id: 'sess-demo-15', trekId: 'trek-gedisi-done', routeId: 'gedisi-canyon', daysAgo: 72, hour: 11, minutes: 50, tagId: 'tag-work', distractCount: 0, timerMode: 'countup' },
  ];

  const sessions: FocusSession[] = seededSpecs.map((spec) => {
    const startIso = makePastIso(spec.daysAgo, spec.hour, 0);
    const endIso = makePastIso(spec.daysAgo, spec.hour, spec.minutes);
    const effSec = spec.minutes * 60;
    return {
      id: spec.id,
      trekId: spec.trekId,
      routeId: spec.routeId,
      startedAt: startIso,
      endedAt: endIso,
      effectiveSeconds: effSec,
      metersEarned: spec.minutes * 100,
      pauseSeconds: 0,
      distractSeconds: spec.distractCount * 24,
      distractCount: spec.distractCount,
      convertRate: 100,
      tagId: spec.tagId,
      timerMode: spec.timerMode,
      plannedSeconds: spec.timerMode === 'countdown' ? effSec : undefined,
    };
  });

  const dailyMinutesByDate: Record<string, number> = {};
  sessions.forEach((s) => {
    const d = new Date(s.endedAt);
    const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
    dailyMinutesByDate[key] = (dailyMinutesByDate[key] ?? 0) + Math.round(s.effectiveSeconds / 60);
  });

  const unlockedEncounters: UnlockedEncounter[] = [
    // Xiangshan completed (3 milestones)
    { encounterId: 'enc-xiangshan-1', routeId: 'xiangshan-loop', obtainedAt: makePastIso(6, 10, 45), focusSecondsAtUnlock: 2700 },
    { encounterId: 'enc-xiangshan-2', routeId: 'xiangshan-loop', obtainedAt: makePastIso(4, 15, 35), focusSecondsAtUnlock: 5400 },
    { encounterId: 'enc-xiangshan-3', routeId: 'xiangshan-loop', obtainedAt: makePastIso(4, 16, 0), focusSecondsAtUnlock: 7200 },
    // Gedisi completed (2 milestones)
    { encounterId: 'enc-gedisi-1', routeId: 'gedisi-canyon', obtainedAt: makePastIso(14, 10, 40), focusSecondsAtUnlock: 3200 },
    { encounterId: 'enc-gedisi-2', routeId: 'gedisi-canyon', obtainedAt: makePastIso(9, 9, 45), focusSecondsAtUnlock: 6000 },
  ];

  return {
    hasSeenOnboarding: false,
    settings: {
      theme: 'dark',
      mapStyle: 'auto',
      convertRate: 100,
      dailyGoalMinutes: 60,
      graceSeconds: 20,
      lockScreenCountsAsDistraction: true,
      focusModeSync: true,
      dailyReminderEnabled: false,
      dailyReminderTime: '21:00',
      animationQuality: 'high',
      nickname: '山行者',
      cloudSyncedEmail: null,
      lastSyncedAt: null,
    },
    treks: [
      {
        id: 'trek-wugong-demo',
        routeId: 'wugongshan-classic',
        status: 'active',
        walkedMeters: 9800,
        focusSecondsTotal: 5880,
        distractionCount: 1,
        abandonCount: 0,
        startedAt: twoDaysAgo,
        updatedAt: new Date().toISOString(),
        hitMilestoneIndices: [0],
      },
      {
        id: 'trek-fuji-paused',
        routeId: 'fuji-yoshida',
        status: 'paused',
        walkedMeters: 4200,
        focusSecondsTotal: 2520,
        distractionCount: 0,
        abandonCount: 0,
        startedAt: threeDaysAgo,
        updatedAt: twoDaysAgo,
        hitMilestoneIndices: [0],
      },
      {
        id: 'trek-xiangshan-done',
        routeId: 'xiangshan-loop',
        status: 'finished',
        walkedMeters: 12000,
        focusSecondsTotal: 7200,
        distractionCount: 0,
        abandonCount: 0,
        startedAt: makePastIso(6, 9, 0),
        updatedAt: makePastIso(4, 16, 0),
        finishedAt: makePastIso(4, 16, 0),
        hitMilestoneIndices: [0, 1, 2, 3],
      },
      {
        id: 'trek-gedisi-done',
        routeId: 'gedisi-canyon',
        status: 'finished',
        walkedMeters: 10000,
        focusSecondsTotal: 6000,
        distractionCount: 2,
        abandonCount: 0,
        startedAt: makePastIso(72, 11, 0),
        updatedAt: makePastIso(9, 9, 45),
        finishedAt: makePastIso(9, 9, 45),
        hitMilestoneIndices: [0, 1, 2],
      },
    ],
    sessions,
    unlockedRouteIds: ROUTES.filter((r) => r.priceType === 'free').map((r) => r.id),
    isPro: false,
    obtainedSouvenirIds: ['souvenir-xiangshan', 'souvenir-gedisi'],
    dailyMinutesByDate,
    streakDays: 5,
    lastActiveDate: today,
    journalEntries: [
      {
        id: 'journal-demo-1',
        routeId: 'wugongshan-classic',
        title: '发云界的晨雾与草甸脊线',
        content:
          '今天连续专注了 50 分钟，轨迹正好越过龙山村后的竹林陡坡，踏上发云界的起伏草甸。屏幕里走完 5 公里的时候，刚好合上书页喝完一杯热茶，这种把注意力变成真实海拔爬升的感觉很安静、也很踏实。',
        mood: '沉静心流',
        weather: '山脊薄雾',
        createdAt: twoDaysAgo,
      },
      {
        id: 'journal-demo-2',
        routeId: 'xiangshan-loop',
        title: '西山松林的一日轻穿越',
        content:
          '用两段深度工作走完了香八拉全线 12 公里。穿过好汉坡和打鹰洼的时候把手机彻底放到一边，结束时基地柜子里多了第一枚「西山松果刻章」，像是替今天忙碌的下午留下一枚实体邮戳。',
        mood: '充实舒展',
        weather: '晴朗微风',
        createdAt: threeDaysAgo,
      },
      {
        id: 'journal-demo-3',
        routeId: 'fuji-yoshida',
        title: '五合目夜色下的断点扎营',
        content:
          '在海拔 2305 米林线边缘停了下来，走完 4.2 公里。虽然没有一口气爬到七合目，但把断点留在火山砾石坡上，明天打开电脑就能从原地继续向上。',
        mood: '从容蓄力',
        weather: '星夜清寒',
        createdAt: makePastIso(1, 22, 0),
      },
    ],
    tripPhotos: [
      {
        id: 'photo-demo-1',
        routeId: 'wugongshan-classic',
        imageUrl: '/src/assets/images/route_wugongshan_1795256401142.jpg',
        caption: '发云界向金顶延伸的高山草甸脊线，风把云海吹开一道光。',
        locationLabel: '江西 · 武功山发云界',
        elevationM: 1620,
        takenAt: twoDaysAgo,
      },
      {
        id: 'photo-demo-2',
        routeId: 'xiangshan-loop',
        imageUrl: '/src/assets/images/route_pilgrim_valley_1795256400874.jpg',
        caption: '穿过西山松林防火道时看到的安静山谷，秋叶把石阶铺得很软。',
        locationLabel: '北京 · 香八拉北线',
        elevationM: 520,
        takenAt: threeDaysAgo,
      },
      {
        id: 'photo-demo-3',
        routeId: 'fuji-yoshida',
        imageUrl: '/src/assets/images/route_alpine_snow_1795256401267.jpg',
        caption: '林线之上的火山砾石坡与远处的雪线轮廓，静待黎明御来光。',
        locationLabel: '山梨 · 富士吉田线五合目',
        elevationM: 2390,
        takenAt: makePastIso(1, 18, 0),
      },
      {
        id: 'photo-demo-4',
        routeId: 'gedisi-canyon',
        imageUrl: '/src/assets/images/splash_mist_forest_1795256401111.jpg',
        caption: '折多山背后的冷杉谷地，雾气漫过木桥时的寂静时刻。',
        locationLabel: '川西 · 格底斯峡谷',
        elevationM: 3210,
        takenAt: makePastIso(5, 16, 0),
      },
    ],
    focusTags: DEFAULT_FOCUS_TAGS,
    unlockedEncounters,
    lastTagId: 'tag-work',
    lastTimerMode: 'countdown',
    activeFocusSnapshot: null,
  };
}

interface AppContextValue {
  state: PersistedState;
  activeTab: TabKey;
  setActiveTab: (tab: TabKey) => void;
  activeTrek: Trek | null;
  activeRoute: Route | null;
  todayMinutes: number;
  totalFocusSeconds: number;
  totalWalkedMeters: number;
  completedTreks: Trek[];
  pausedTreks: Trek[];
  isRouteUnlocked: (route: Route) => boolean;
  completeOnboarding: () => void;
  replayOnboarding: () => void;
  updateSettings: (patch: Partial<UserSettings>) => void;
  selectOrResumeRoute: (routeId: string) => { ok: boolean; reason?: string };
  restartCompletedRoute: (routeId: string) => void;
  unlockRoute: (routeId: string) => void;
  activateProDemo: () => void;
  restorePurchasesDemo: () => number;
  settleFocusSession: (params: {
    routeId: string;
    effectiveSeconds: number;
    pauseSeconds: number;
    distractSeconds: number;
    distractCount: number;
    convertRate: ConvertRate;
    tagId?: string;
    timerMode?: TimerMode;
    plannedSeconds?: number;
    startedAtIso?: string;
    abandoned?: boolean;
    pendingMoments?: PendingMoment[];
  }) => SettlementResult;
  resetDemoData: () => void;
  achievementProgress: {
    id: string;
    current: number;
    target: number;
    unlocked: boolean;
  }[];
  // UI Navigation states
  detailRouteId: string | null;
  openRouteDetail: (routeId: string | null) => void;
  configRouteId: string | null;
  openDepartureConfig: (routeId: string | null) => void;
  runningFocus: { routeId: string; config: DepartureConfig; restoredSnapshot?: ActiveFocusSnapshot } | null;
  startFocusSession: (routeId: string, config: DepartureConfig) => void;
  resumeSavedFocusSnapshot: () => void;
  saveFocusSnapshot: (snapshot: ActiveFocusSnapshot) => void;
  clearFocusSnapshot: () => void;
  closeFocusSession: () => void;
  settlementResult: SettlementResult | null;
  setSettlementResult: (res: SettlementResult | null) => void;
  showStore: boolean;
  setShowStore: (v: boolean) => void;
  showSettings: boolean;
  setShowSettings: (v: boolean) => void;
  showSouvenirBook: boolean;
  setShowSouvenirBook: (v: boolean) => void;
  showAchievementBook: boolean;
  setShowAchievementBook: (v: boolean) => void;
  showEncounterBook: boolean;
  setShowEncounterBook: (v: boolean) => void;
  addJournalEntry: (entry: Omit<JournalEntry, 'id' | 'createdAt'>) => void;
  deleteJournalEntry: (id: string) => void;
  addTripPhoto: (photo: Omit<TripPhoto, 'id' | 'takenAt'>) => void;
  deleteTripPhoto: (id: string) => void;
  addFocusTag: (name: string) => FocusTag;
  deleteFocusTag: (id: string) => void;
  setLastDeparturePrefs: (tagId: string, timerMode: TimerMode) => void;
}

const AppContext = createContext<AppContextValue | null>(null);

function syncEncountersFromTreks(
  treks: Trek[],
  existing: UnlockedEncounter[]
): UnlockedEncounter[] {
  const seen = new Set(existing.map((e) => e.encounterId));
  const result = [...existing];
  treks.forEach((trek) => {
    const route = ROUTES.find((r) => r.id === trek.routeId);
    if (!route) return;
    route.milestones.forEach((m, idx) => {
      if (idx === 0) return;
      if (trek.walkedMeters >= m.km * 1000 - 1) {
        const enc = getEncounterForMilestone(route.id, idx);
        if (enc && !seen.has(enc.id)) {
          seen.add(enc.id);
          result.push({
            encounterId: enc.id,
            routeId: route.id,
            obtainedAt: trek.finishedAt || trek.updatedAt || new Date().toISOString(),
            focusSecondsAtUnlock: trek.focusSecondsTotal,
          });
        }
      }
    });
  });
  return result;
}

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [state, setState] = useState<PersistedState>(() => {
    const initial = createInitialState();
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw) as Partial<PersistedState>;
        const treks = Array.isArray(parsed.treks) ? parsed.treks : initial.treks;
        const focusTags =
          Array.isArray(parsed.focusTags) && parsed.focusTags.length > 0
            ? parsed.focusTags
            : initial.focusTags;
        const rawEncounters = Array.isArray(parsed.unlockedEncounters)
          ? parsed.unlockedEncounters
          : [];
        const syncedEncounters = syncEncountersFromTreks(treks, rawEncounters);

        return {
          ...initial,
          ...parsed,
          settings: {
            ...initial.settings,
            ...(parsed.settings ?? {}),
          },
          treks,
          focusTags,
          unlockedEncounters: syncedEncounters,
          lastTagId: parsed.lastTagId ?? initial.lastTagId,
          lastTimerMode: parsed.lastTimerMode ?? initial.lastTimerMode,
          activeFocusSnapshot: parsed.activeFocusSnapshot ?? null,
          journalEntries:
            Array.isArray(parsed.journalEntries) && parsed.journalEntries.length > 0
              ? parsed.journalEntries
              : initial.journalEntries,
          tripPhotos:
            Array.isArray(parsed.tripPhotos) && parsed.tripPhotos.length > 0
              ? parsed.tripPhotos
              : initial.tripPhotos,
        };
      }
    } catch {
      // ignore corrupted storage
    }
    return initial;
  });

  const [activeTab, setActiveTab] = useState<TabKey>(() => {
    if (typeof window !== 'undefined' && window.location.search.includes('tab=explore')) {
      return 'explore';
    }
    return 'home';
  });
  const [detailRouteId, setDetailRouteId] = useState<string | null>(null);
  const [configRouteId, setConfigRouteId] = useState<string | null>(null);
  const [runningFocus, setRunningFocus] = useState<{
    routeId: string;
    config: DepartureConfig;
    restoredSnapshot?: ActiveFocusSnapshot;
  } | null>(null);
  const [settlementResult, setSettlementResult] = useState<SettlementResult | null>(null);
  const [showStore, setShowStore] = useState(false);
  const [showSettings, setShowSettings] = useState(false);
  const [showSouvenirBook, setShowSouvenirBook] = useState(false);
  const [showAchievementBook, setShowAchievementBook] = useState(false);
  const [showEncounterBook, setShowEncounterBook] = useState(false);

  // Persist to localStorage
  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // ignore storage quota
    }
  }, [state]);

  // Sync Tailwind dark class on <html>
  useEffect(() => {
    const root = document.documentElement;
    if (state.settings.theme === 'dark') {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
  }, [state.settings.theme]);

  const activeTrek = useMemo(
    () => state.treks.find((t) => t.status === 'active') ?? null,
    [state.treks]
  );

  const activeRoute = useMemo(
    () => (activeTrek ? ROUTES.find((r) => r.id === activeTrek.routeId) ?? null : null),
    [activeTrek]
  );

  const completedTreks = useMemo(
    () =>
      state.treks
        .filter((t) => t.status === 'finished')
        .sort((a, b) => (b.finishedAt || b.updatedAt).localeCompare(a.finishedAt || a.updatedAt)),
    [state.treks]
  );

  const pausedTreks = useMemo(
    () => state.treks.filter((t) => t.status === 'paused'),
    [state.treks]
  );

  const todayMinutes = state.dailyMinutesByDate[getTodayKey()] ?? 0;

  const totalFocusSeconds = useMemo(
    () => state.treks.reduce((acc, t) => acc + t.focusSecondsTotal, 0),
    [state.treks]
  );

  const totalWalkedMeters = useMemo(
    () => state.treks.reduce((acc, t) => acc + t.walkedMeters, 0),
    [state.treks]
  );

  const isRouteUnlocked = (route: Route) => {
    if (route.priceType === 'free') return true;
    if (state.isPro) return true;
    return state.unlockedRouteIds.includes(route.id);
  };

  const completeOnboarding = () => {
    setState((prev) => ({ ...prev, hasSeenOnboarding: true }));
  };

  const replayOnboarding = () => {
    setShowSettings(false);
    setState((prev) => ({ ...prev, hasSeenOnboarding: false }));
  };

  const updateSettings = (patch: Partial<UserSettings>) => {
    setState((prev) => {
      const nextSettings = { ...prev.settings, ...patch };
      if (patch.theme && !patch.mapStyle) {
        if (patch.theme === 'dark' && prev.settings.mapStyle === 'carto_light') {
          nextSettings.mapStyle = 'carto_dark' as MapStyle;
        } else if (patch.theme === 'light' && prev.settings.mapStyle === 'carto_dark') {
          nextSettings.mapStyle = 'carto_light' as MapStyle;
        }
      }
      return { ...prev, settings: nextSettings };
    });
  };

  const selectOrResumeRoute = (routeId: string): { ok: boolean; reason?: string } => {
    const existingPaused = state.treks.find(
      (t) => t.routeId === routeId && (t.status === 'paused' || t.status === 'active')
    );
    const currentActive = state.treks.find((t) => t.status === 'active');

    if (
      !state.isPro &&
      currentActive &&
      currentActive.routeId !== routeId &&
      !existingPaused &&
      pausedTreks.length >= 3
    ) {
      return {
        ok: false,
        reason: '免费版最多同时搁置 3 条路线，请先完成或恢复一条搁置路线，或升级 Pro 解锁无限搁置。',
      };
    }

    setState((prev) => {
      const now = new Date().toISOString();
      let foundTarget = false;
      const updated = prev.treks.map((t) => {
        if (t.routeId === routeId && (t.status === 'paused' || t.status === 'active')) {
          foundTarget = true;
          return { ...t, status: 'active' as const, updatedAt: now };
        }
        if (t.status === 'active' && t.routeId !== routeId) {
          return { ...t, status: 'paused' as const, updatedAt: now };
        }
        return t;
      });

      if (!foundTarget) {
        updated.unshift({
          id: `trek-${Date.now()}`,
          routeId,
          status: 'active',
          walkedMeters: 0,
          focusSecondsTotal: 0,
          distractionCount: 0,
          abandonCount: 0,
          startedAt: now,
          updatedAt: now,
          hitMilestoneIndices: [0],
        });
      }
      return { ...prev, treks: updated };
    });

    return { ok: true };
  };

  const restartCompletedRoute = (routeId: string) => {
    setState((prev) => {
      const now = new Date().toISOString();
      const updated = prev.treks.map((t) =>
        t.status === 'active' ? { ...t, status: 'paused' as const, updatedAt: now } : t
      );
      updated.unshift({
        id: `trek-${Date.now()}`,
        routeId,
        status: 'active',
        walkedMeters: 0,
        focusSecondsTotal: 0,
        distractionCount: 0,
        abandonCount: 0,
        startedAt: now,
        updatedAt: now,
        hitMilestoneIndices: [0],
      });
      return { ...prev, treks: updated };
    });
  };

  const unlockRoute = (routeId: string) => {
    setState((prev) => ({
      ...prev,
      unlockedRouteIds: prev.unlockedRouteIds.includes(routeId)
        ? prev.unlockedRouteIds
        : [...prev.unlockedRouteIds, routeId],
    }));
  };

  const activateProDemo = () => {
    setState((prev) => ({
      ...prev,
      isPro: true,
      unlockedRouteIds: ROUTES.map((r) => r.id),
    }));
  };

  const restorePurchasesDemo = () => {
    return state.unlockedRouteIds.length;
  };

  const settleFocusSession: AppContextValue['settleFocusSession'] = ({
    routeId,
    effectiveSeconds,
    pauseSeconds,
    distractSeconds,
    distractCount,
    convertRate,
    tagId,
    timerMode = 'countdown',
    plannedSeconds,
    startedAtIso,
    abandoned = false,
    pendingMoments = [],
  }) => {
    const route = ROUTES.find((r) => r.id === routeId)!;
    const totalRouteMeters = route.distanceKm * 1000;
    const metersEarned = (effectiveSeconds / 60) * convertRate;
    const now = new Date().toISOString();
    const today = getTodayKey();

    let targetTrek = state.treks.find((t) => t.routeId === routeId && t.status === 'active');
    if (!targetTrek) {
      targetTrek = state.treks.find((t) => t.routeId === routeId && t.status === 'paused');
    }

    const prevWalkedMeters = targetTrek ? targetTrek.walkedMeters : 0;
    const rawNewMeters = prevWalkedMeters + metersEarned;
    const overflowMeters = Math.max(0, rawNewMeters - totalRouteMeters);
    const newWalkedMeters = Math.min(totalRouteMeters, rawNewMeters);
    const justFinished = prevWalkedMeters < totalRouteMeters && newWalkedMeters >= totalRouteMeters;

    const prevHits = targetTrek ? targetTrek.hitMilestoneIndices : [0];
    const newlyHitIndices: number[] = [];
    route.milestones.forEach((m, idx) => {
      if (!prevHits.includes(idx) && newWalkedMeters >= m.km * 1000 - 1) {
        newlyHitIndices.push(idx);
      }
    });

    // Discover newly unlocked milestone encounters
    const existingEncounterIds = new Set(state.unlockedEncounters.map((u) => u.encounterId));
    const newlyUnlockedEncounters: TrailEncounter[] = [];
    route.milestones.forEach((m, idx) => {
      if (idx === 0) return;
      if (newWalkedMeters >= m.km * 1000 - 1) {
        const enc = getEncounterForMilestone(route.id, idx);
        if (enc && !existingEncounterIds.has(enc.id)) {
          existingEncounterIds.add(enc.id);
          newlyUnlockedEncounters.push(enc);
        }
      }
    });

    const newSession: FocusSession = {
      id: `sess-${Date.now()}`,
      trekId: targetTrek ? targetTrek.id : `trek-${Date.now()}`,
      routeId,
      startedAt: startedAtIso || new Date(Date.now() - effectiveSeconds * 1000).toISOString(),
      endedAt: now,
      effectiveSeconds,
      metersEarned,
      pauseSeconds,
      distractSeconds,
      distractCount,
      convertRate,
      tagId: tagId || state.lastTagId,
      timerMode,
      plannedSeconds,
    };

    const resolvedTag = state.focusTags.find((t) => t.id === newSession.tagId);
    const { journals: newlyGeneratedJournals, photos: newlyCapturedPhotos } = assembleMomentOutputs({
      route,
      pendingMoments,
      focusTag: resolvedTag,
      effectiveSeconds,
      sessionId: newSession.id,
      abandoned,
    });

    setState((prev) => {
      const updatedTreks = prev.treks.map((t) => {
        if (targetTrek && t.id === targetTrek.id) {
          return {
            ...t,
            status: justFinished ? ('finished' as const) : ('active' as const),
            walkedMeters: newWalkedMeters,
            focusSecondsTotal: t.focusSecondsTotal + effectiveSeconds,
            distractionCount: t.distractionCount + distractCount,
            abandonCount: t.abandonCount + (abandoned ? 1 : 0),
            updatedAt: now,
            finishedAt: justFinished ? now : t.finishedAt,
            hitMilestoneIndices: Array.from(new Set([...t.hitMilestoneIndices, ...newlyHitIndices])),
          };
        }
        return t;
      });

      if (!targetTrek) {
        updatedTreks.unshift({
          id: newSession.trekId,
          routeId,
          status: justFinished ? 'finished' : 'active',
          walkedMeters: newWalkedMeters,
          focusSecondsTotal: effectiveSeconds,
          distractionCount: distractCount,
          abandonCount: abandoned ? 1 : 0,
          startedAt: newSession.startedAt,
          updatedAt: now,
          finishedAt: justFinished ? now : undefined,
          hitMilestoneIndices: Array.from(new Set([0, ...newlyHitIndices])),
        });
      }

      const prevTodayMins = prev.dailyMinutesByDate[today] ?? 0;
      const addedMins = Math.round(effectiveSeconds / 60);
      const nextDaily = {
        ...prev.dailyMinutesByDate,
        [today]: prevTodayMins + addedMins,
      };

      const nextSouvenirs =
        justFinished && !prev.obtainedSouvenirIds.includes(route.souvenir.id)
          ? [...prev.obtainedSouvenirIds, route.souvenir.id]
          : prev.obtainedSouvenirIds;

      const prevTotalSeconds = targetTrek ? targetTrek.focusSecondsTotal : 0;
      const newUnlockedRecords: UnlockedEncounter[] = newlyUnlockedEncounters.map((enc) => ({
        encounterId: enc.id,
        routeId: route.id,
        obtainedAt: now,
        focusSecondsAtUnlock: prevTotalSeconds + effectiveSeconds,
      }));

      const nextStreak =
        prev.lastActiveDate === today
          ? prev.streakDays
          : prev.lastActiveDate === getYesterdayKey()
          ? prev.streakDays + 1
          : 1;

      return {
        ...prev,
        treks: updatedTreks,
        sessions: [newSession, ...prev.sessions],
        obtainedSouvenirIds: nextSouvenirs,
        unlockedEncounters: [...newUnlockedRecords, ...prev.unlockedEncounters],
        journalEntries: [...newlyGeneratedJournals, ...prev.journalEntries],
        tripPhotos: [...newlyCapturedPhotos, ...prev.tripPhotos],
        dailyMinutesByDate: nextDaily,
        streakDays: nextStreak,
        lastActiveDate: today,
        activeFocusSnapshot: null,
      };
    });

    return {
      session: newSession,
      route,
      prevWalkedMeters,
      newWalkedMeters,
      newlyHitMilestones: newlyHitIndices.map((idx) => route.milestones[idx]),
      newlyUnlockedEncounters,
      newlyGeneratedJournals,
      newlyCapturedPhotos,
      justFinished,
      overflowMeters,
    };
  };

  const resetDemoData = () => {
    const fresh = createInitialState();
    fresh.hasSeenOnboarding = true;
    setState(fresh);
  };

  const achievementProgress = useMemo(() => {
    const totalHours = Math.floor(totalFocusSeconds / 3600);
    const totalKm = Math.floor(totalWalkedMeters / 1000);
    const zeroDistractCount = state.sessions.filter((s) => s.distractCount === 0).length;

    return ACHIEVEMENTS.map((a) => {
      let current = 0;
      if (a.id === 'ach-first-step') current = state.sessions.length;
      else if (a.id === 'ach-first-finish' || a.id === 'ach-three-peaks')
        current = completedTreks.length;
      else if (a.id === 'ach-ten-hours') current = totalHours;
      else if (a.id === 'ach-hundred-km') current = totalKm;
      else if (a.id === 'ach-zero-distract') current = zeroDistractCount;

      return {
        id: a.id,
        current: Math.min(a.target, current),
        target: a.target,
        unlocked: current >= a.target,
      };
    });
  }, [state.sessions, completedTreks.length, totalFocusSeconds, totalWalkedMeters]);

  const addJournalEntry = (entry: Omit<JournalEntry, 'id' | 'createdAt'>) => {
    const newEntry: JournalEntry = {
      ...entry,
      id: `journal-${Date.now()}`,
      createdAt: new Date().toISOString(),
    };
    setState((prev) => ({
      ...prev,
      journalEntries: [newEntry, ...prev.journalEntries],
    }));
  };

  const deleteJournalEntry = (id: string) => {
    setState((prev) => ({
      ...prev,
      journalEntries: prev.journalEntries.filter((j) => j.id !== id),
    }));
  };

  const addTripPhoto = (photo: Omit<TripPhoto, 'id' | 'takenAt'>) => {
    const newPhoto: TripPhoto = {
      ...photo,
      id: `photo-${Date.now()}`,
      takenAt: new Date().toISOString(),
    };
    setState((prev) => ({
      ...prev,
      tripPhotos: [newPhoto, ...prev.tripPhotos],
    }));
  };

  const deleteTripPhoto = (id: string) => {
    setState((prev) => ({
      ...prev,
      tripPhotos: prev.tripPhotos.filter((p) => p.id !== id),
    }));
  };

  const addFocusTag = (name: string): FocusTag => {
    const trimmed = name.trim().slice(0, 12);
    const existing = state.focusTags.find((t) => t.name === trimmed);
    if (existing) return existing;
    const created: FocusTag = {
      id: `tag-custom-${Date.now()}`,
      name: trimmed,
      iconKey: 'spark',
      isCustom: true,
    };
    setState((prev) => ({
      ...prev,
      focusTags: [...prev.focusTags, created],
      lastTagId: created.id,
    }));
    return created;
  };

  const deleteFocusTag = (id: string) => {
    setState((prev) => {
      const nextTags = prev.focusTags.filter((t) => !(t.id === id && t.isCustom));
      const fallbackId = nextTags[0]?.id ?? 'tag-work';
      return {
        ...prev,
        focusTags: nextTags,
        lastTagId: prev.lastTagId === id ? fallbackId : prev.lastTagId,
      };
    });
  };

  const setLastDeparturePrefs = (tagId: string, timerMode: TimerMode) => {
    setState((prev) => ({
      ...prev,
      lastTagId: tagId,
      lastTimerMode: timerMode,
    }));
  };

  const saveFocusSnapshot = (snapshot: ActiveFocusSnapshot) => {
    setState((prev) => ({
      ...prev,
      activeFocusSnapshot: snapshot,
    }));
  };

  const clearFocusSnapshot = () => {
    setState((prev) => ({
      ...prev,
      activeFocusSnapshot: null,
    }));
  };

  const resumeSavedFocusSnapshot = () => {
    const snap = state.activeFocusSnapshot;
    if (!snap) return;
    setRunningFocus({
      routeId: snap.routeId,
      config: snap.config,
      restoredSnapshot: snap,
    });
  };

  // Ensure TRAIL_ENCOUNTERS is referenced cleanly for tree-shaking clarity
  void TRAIL_ENCOUNTERS;

  const value: AppContextValue = {
    state,
    activeTab,
    setActiveTab,
    activeTrek,
    activeRoute,
    todayMinutes,
    totalFocusSeconds,
    totalWalkedMeters,
    completedTreks,
    pausedTreks,
    isRouteUnlocked,
    completeOnboarding,
    replayOnboarding,
    updateSettings,
    selectOrResumeRoute,
    restartCompletedRoute,
    unlockRoute,
    activateProDemo,
    restorePurchasesDemo,
    settleFocusSession,
    resetDemoData,
    achievementProgress,
    detailRouteId,
    openRouteDetail: setDetailRouteId,
    configRouteId,
    openDepartureConfig: setConfigRouteId,
    runningFocus,
    startFocusSession: (routeId, config) => {
      setDetailRouteId(null);
      setConfigRouteId(null);
      setRunningFocus({ routeId, config });
    },
    resumeSavedFocusSnapshot,
    saveFocusSnapshot,
    clearFocusSnapshot,
    closeFocusSession: () => setRunningFocus(null),
    settlementResult,
    setSettlementResult,
    showStore,
    setShowStore,
    showSettings,
    setShowSettings,
    showSouvenirBook,
    setShowSouvenirBook,
    showAchievementBook,
    setShowAchievementBook,
    showEncounterBook,
    setShowEncounterBook,
    addJournalEntry,
    deleteJournalEntry,
    addTripPhoto,
    deleteTripPhoto,
    addFocusTag,
    deleteFocusTag,
    setLastDeparturePrefs,
  };

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
};

export function useAppStore(): AppContextValue {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useAppStore must be used inside AppProvider');
  return ctx;
}
