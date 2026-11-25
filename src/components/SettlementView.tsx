import React, { useState } from 'react';
import {
  Award,
  Binoculars,
  BookOpen,
  Camera,
  CheckCircle2,
  Download,
  Home,
  Mountain,
  RotateCcw,
  Share2,
  X,
} from 'lucide-react';
import { useAppStore } from '../store/useAppStore';
import { TripPhoto } from '../types/focustrail';
import { formatDistance, formatTimerMMSS } from '../utils/geo';
import { ElevationProfile } from './ElevationProfile';
import { EncounterPostcard, renderPostcardDataUrl } from './EncounterPostcard';

const SnapshotImage: React.FC<{ photo: TripPhoto }> = ({ photo }) => {
  const [failed, setFailed] = useState(false);
  if (failed || !photo.imageUrl) {
    return (
      <div className="w-full h-48 bg-[var(--bg-elevated)] flex flex-col items-center justify-center gap-1.5 text-[var(--ink-muted)]">
        <Mountain className="w-6 h-6" />
        <span className="text-xs">{photo.locationLabel}</span>
      </div>
    );
  }
  return (
    <img
      src={photo.imageUrl}
      alt={photo.caption}
      referrerPolicy="no-referrer"
      onError={() => setFailed(true)}
      className="w-full h-52 object-cover block"
    />
  );
};

export const SettlementView: React.FC = () => {
  const {
    state,
    settlementResult,
    setSettlementResult,
    openDepartureConfig,
    setActiveTab,
    setShowEncounterBook,
    todayMinutes,
  } = useAppStore();

  const [cardFlipped, setCardFlipped] = useState(false);
  const [sharePreviewUrl, setSharePreviewUrl] = useState<string | null>(null);
  const [shareLabel, setShareLabel] = useState('专注行程卡片');
  const [lightboxPhoto, setLightboxPhoto] = useState<TripPhoto | null>(null);

  if (!settlementResult) return null;

  const {
    session,
    route,
    newWalkedMeters,
    newlyHitMilestones,
    newlyUnlockedEncounters,
    newlyGeneratedJournals,
    newlyCapturedPhotos,
    justFinished,
    overflowMeters,
  } = settlementResult;

  const progressPct = Math.min(100, (newWalkedMeters / (route.distanceKm * 1000)) * 100);
  const sessionTag =
    state.focusTags.find((t) => t.id === session.tagId)?.name ?? '静心探索';
  const hasMoments = newlyGeneratedJournals.length > 0 || newlyCapturedPhotos.length > 0;

  const generateSharePoster = () => {
    const canvas = document.createElement('canvas');
    canvas.width = 720;
    canvas.height = 960;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    ctx.fillStyle = '#0B0B0C';
    ctx.fillRect(0, 0, 720, 960);

    ctx.strokeStyle = 'rgba(255,255,255,0.16)';
    ctx.lineWidth = 2;
    ctx.strokeRect(36, 36, 648, 888);

    ctx.fillStyle = '#8C8C92';
    ctx.font = '500 20px sans-serif';
    ctx.fillText(`FOCUSTRAIL · ${sessionTag}`, 72, 108);

    ctx.fillStyle = '#F5F5F3';
    ctx.font = '600 46px serif';
    ctx.fillText(route.name, 72, 188);

    ctx.fillStyle = '#A1A1A8';
    ctx.font = '400 22px sans-serif';
    ctx.fillText(`${route.region}  ·  ${route.englishName}`, 72, 232);

    ctx.fillStyle = '#F5F5F3';
    ctx.font = '600 92px monospace';
    ctx.fillText(`+${formatDistance(session.metersEarned)}`, 72, 430);

    ctx.fillStyle = '#8C8C92';
    ctx.font = '400 24px sans-serif';
    ctx.fillText(
      `有效专注 ${Math.max(1, Math.round(session.effectiveSeconds / 60))} 分钟 · 路线总进度 ${progressPct.toFixed(1)}%`,
      72,
      486
    );

    if (newlyGeneratedJournals[0]) {
      ctx.fillStyle = '#E4E4E7';
      ctx.font = '500 24px serif';
      ctx.fillText(`「${newlyGeneratedJournals[0].title}」`, 72, 620);
      ctx.fillStyle = '#A1A1A8';
      ctx.font = '400 20px sans-serif';
      const excerpt = newlyGeneratedJournals[0].content.replace(/\n+/g, ' ').slice(0, 62);
      ctx.fillText(excerpt.slice(0, 28), 72, 668);
      if (excerpt.length > 28) {
        ctx.fillText(excerpt.slice(28, 56) + '…', 72, 704);
      }
    }

    ctx.fillStyle = '#222226';
    ctx.fillRect(72, 540, 576, 8);
    ctx.fillStyle = '#F5F5F3';
    ctx.fillRect(72, 540, Math.max(12, (576 * progressPct) / 100), 8);

    ctx.fillStyle = '#8C8C92';
    ctx.font = '400 20px sans-serif';
    ctx.fillText(
      new Date().toLocaleDateString('zh-CN', { year: 'numeric', month: 'long', day: 'numeric' }),
      72,
      860
    );
    ctx.fillText(state.settings.nickname, 560, 860);

    setShareLabel('专注行程卡片');
    setSharePreviewUrl(canvas.toDataURL('image/png'));
  };

  return (
    <div className="fixed inset-0 z-50 flex justify-center bg-[var(--bg-canvas)]">
      <div className="relative w-full max-w-[430px] h-[100dvh] flex flex-col overflow-y-auto px-5 py-8 space-y-5">
        {/* Top Camp Header */}
        <div className="space-y-2 text-center pt-2">
          <div className="w-12 h-12 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] mx-auto flex items-center justify-center">
            <CheckCircle2 className="w-6 h-6" />
          </div>
          <p className="text-[11px] tracking-[0.12em] text-[var(--ink-muted)]">
            {justFinished ? '抵达路线终点' : '今日扎营休息'} · {sessionTag}
          </p>
          <h1 className="font-serif-editorial text-2xl font-semibold">{route.name}</h1>
        </div>

        {/* Core Earned Distance & Time */}
        <div className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-5">
          <div className="grid grid-cols-2 gap-4 text-center">
            <div>
              <p className="text-[11px] text-[var(--ink-muted)]">有效专注</p>
              <p className="font-mono-tabular text-2xl font-semibold mt-1">
                {formatTimerMMSS(session.effectiveSeconds)}
              </p>
            </div>
            <div>
              <p className="text-[11px] text-[var(--ink-muted)]">本次行进</p>
              <p className="font-mono-tabular text-2xl font-semibold mt-1">
                +{formatDistance(session.metersEarned)}
              </p>
            </div>
          </div>

          <div className="space-y-1.5">
            <div className="flex justify-between text-xs font-mono-tabular">
              <span className="text-[var(--ink-muted)]">累计进度</span>
              <span className="font-semibold">{progressPct.toFixed(1)}%</span>
            </div>
            <div className="w-full h-1.5 rounded-full bg-[var(--bg-elevated)] overflow-hidden">
              <div
                className="h-full bg-[var(--ink-primary)] transition-all duration-700"
                style={{ width: `${progressPct}%` }}
              />
            </div>
          </div>

          <ElevationProfile route={route} walkedMeters={newWalkedMeters} height={88} />

          {overflowMeters > 0 && (
            <p className="text-[11px] text-[var(--ink-muted)] text-center">
              超出终点的 {formatDistance(overflowMeters)} 已计入你的累计总里程
            </p>
          )}
        </div>

        {/* Post-Session Field Journal & Captured Hiking Photos Reveal */}
        {hasMoments && (
          <section className="space-y-4">
            <div className="flex items-center justify-between px-1">
              <span className="text-xs font-medium text-[var(--ink-secondary)]">
                本程沿途拾光 · 随笔与拍摄
              </span>
              <span className="text-[11px] text-[var(--ink-muted)]">
                已自动保存至基地
              </span>
            </div>

            {/* Captured Hiking Snapshots */}
            {newlyCapturedPhotos.map((photo) => (
              <div
                key={photo.id}
                className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] overflow-hidden"
              >
                <button
                  type="button"
                  onClick={() => setLightboxPhoto(photo)}
                  className="relative w-full text-left block group"
                >
                  <SnapshotImage photo={photo} />
                  <div className="absolute inset-0 bg-gradient-to-t from-black/65 via-transparent to-black/15 pointer-events-none" />
                  <div className="absolute top-3 left-3.5 right-3.5 flex items-center justify-between text-[11px] text-white/90">
                    <span className="flex items-center gap-1.5 font-medium">
                      <Camera className="w-3.5 h-3.5" />
                      <span>徒步途拍</span>
                    </span>
                    <span className="font-mono-tabular">
                      {photo.elevationM ? `${photo.elevationM} m` : ''}
                    </span>
                  </div>
                  <div className="absolute bottom-3 left-3.5 right-3.5">
                    <p className="text-[11px] text-white/90 font-medium">
                      {photo.locationLabel}
                    </p>
                  </div>
                </button>
                <div className="p-4 space-y-2">
                  <p className="text-[13px] text-[var(--ink-primary)] leading-relaxed">
                    {photo.caption}
                  </p>
                  <p className="text-[11px] text-[var(--ink-muted)]">
                    {new Date(photo.takenAt).toLocaleTimeString('zh-CN', {
                      hour: '2-digit',
                      minute: '2-digit',
                    })}{' '}
                    · 已挂入基地照片墙
                  </p>
                </div>
              </div>
            ))}

            {/* Generated Field Journal Essays */}
            {newlyGeneratedJournals.map((entry) => (
              <article
                key={entry.id}
                className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-3"
              >
                <div className="space-y-1">
                  <p className="text-[11px] text-[var(--ink-muted)] flex items-center gap-1.5">
                    <BookOpen className="w-3.5 h-3.5" />
                    <span>
                      {entry.locationLabel ?? route.name}
                      {entry.elevationM ? ` · ${entry.elevationM}m` : ''} · {entry.weather} ·{' '}
                      {entry.mood}
                    </span>
                  </p>
                  <h3 className="font-serif-editorial text-lg font-semibold leading-snug">
                    {entry.title}
                  </h3>
                </div>
                <p className="text-[13px] text-[var(--ink-secondary)] leading-relaxed whitespace-pre-line">
                  {entry.content}
                </p>
                <p className="text-[11px] text-[var(--ink-muted)] pt-2 border-t border-[var(--hairline)]">
                  已收录进基地书桌「山行日记」
                </p>
              </article>
            ))}
          </section>
        )}

        {/* Newly Unlocked Wildlife / Vista Encounter Postcards */}
        {newlyUnlockedEncounters.length > 0 && (
          <div className="space-y-3">
            <div className="flex items-center justify-between px-1">
              <span className="text-xs font-medium text-[var(--ink-secondary)] flex items-center gap-1.5">
                <Binoculars className="w-3.5 h-3.5" />
                <span>沿途奇遇明信片 ({newlyUnlockedEncounters.length})</span>
              </span>
              <button
                type="button"
                onClick={() => {
                  const first = newlyUnlockedEncounters[0];
                  const url = renderPostcardDataUrl(first, route.name, state.settings.nickname);
                  if (url) {
                    setShareLabel(`${first.title} 明信片`);
                    setSharePreviewUrl(url);
                  }
                }}
                className="text-[11px] underline text-[var(--ink-muted)] hover:text-[var(--ink-primary)]"
              >
                导出明信片
              </button>
            </div>
            {newlyUnlockedEncounters.map((enc) => (
              <EncounterPostcard key={enc.id} encounter={enc} routeName={route.name} />
            ))}
          </div>
        )}

        {/* Fallback Milestone Hit Card if no encounter bound */}
        {newlyHitMilestones.length > 0 && newlyUnlockedEncounters.length === 0 && (
          <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-[var(--cta-bg)] text-[var(--cta-ink)] flex items-center justify-center shrink-0">
              <Award className="w-5 h-5" />
            </div>
            <div>
              <p className="text-xs font-semibold">
                解锁新里程碑：{newlyHitMilestones.map((m) => m.name).join(' · ')}
              </p>
              <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">
                {newlyHitMilestones[newlyHitMilestones.length - 1].note}
              </p>
            </div>
          </div>
        )}

        {/* Finish Souvenir Card-Flip Reveal */}
        {justFinished && (
          <button
            type="button"
            onClick={() => setCardFlipped((f) => !f)}
            className="w-full rounded-3xl border border-[var(--ink-primary)]/40 bg-[var(--bg-surface)] p-5 text-center space-y-2.5 transition-transform active:scale-[0.98]"
          >
            {!cardFlipped ? (
              <>
                <p className="text-[11px] tracking-[0.2em] text-[var(--ink-muted)]">
                  路线纪念品已送达
                </p>
                <p className="font-serif-editorial text-xl font-semibold">
                  轻触翻开纪念卡
                </p>
                <p className="text-xs text-[var(--ink-muted)]">将自动陈列于「基地」陈列柜中</p>
              </>
            ) : (
              <>
                <p className="text-[11px] font-mono-tabular text-[var(--ink-muted)]">
                  {route.souvenir.subtitle}
                </p>
                <p className="font-serif-editorial text-xl font-semibold">
                  {route.souvenir.name}
                </p>
                <p className="text-xs text-[var(--ink-secondary)] leading-relaxed">
                  {route.souvenir.story}
                </p>
              </>
            )}
          </button>
        )}

        {/* Streak & Daily Note */}
        <p className="text-center text-xs text-[var(--ink-muted)] font-mono-tabular">
          今日累计专注 {todayMinutes} 分钟 · 连续专注 {state.streakDays} 天
        </p>

        {/* Photo Lightbox Modal */}
        {lightboxPhoto && (
          <div
            className="fixed inset-0 z-50 bg-black/85 backdrop-blur-sm flex flex-col items-center justify-center p-5 gap-4"
            onClick={() => setLightboxPhoto(null)}
          >
            <div
              onClick={(e) => e.stopPropagation()}
              className="w-full max-w-[380px] rounded-3xl border border-white/15 bg-[#121316] overflow-hidden text-white shadow-2xl"
            >
              <img
                src={lightboxPhoto.imageUrl}
                alt={lightboxPhoto.caption}
                referrerPolicy="no-referrer"
                className="w-full max-h-[360px] object-cover block"
              />
              <div className="p-4 space-y-2">
                <p className="text-[11px] text-white/65 font-mono-tabular">
                  {lightboxPhoto.locationLabel}
                  {lightboxPhoto.elevationM ? ` · ${lightboxPhoto.elevationM}m` : ''}
                </p>
                <p className="text-sm leading-relaxed text-white/95">
                  {lightboxPhoto.caption}
                </p>
              </div>
            </div>
            <button
              type="button"
              onClick={() => setLightboxPhoto(null)}
              aria-label="关闭大图"
              className="w-11 h-11 rounded-full border border-white/25 text-white flex items-center justify-center"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        )}

        {/* Share Card Preview Modal */}
        {sharePreviewUrl && (
          <div
            className="fixed inset-0 z-50 bg-black/75 backdrop-blur-sm flex flex-col items-center justify-center p-6 gap-4"
            onClick={() => setSharePreviewUrl(null)}
          >
            <img
              src={sharePreviewUrl}
              alt={shareLabel}
              className="w-full max-w-[300px] rounded-2xl border border-white/20 shadow-2xl"
            />
            <div className="flex gap-3">
              <a
                href={sharePreviewUrl}
                download={`focustrail-${route.id}.png`}
                onClick={(e) => e.stopPropagation()}
                className="px-4 py-2.5 rounded-full bg-white text-black text-xs font-medium flex items-center gap-1.5"
              >
                <Download className="w-3.5 h-3.5" />
                <span>保存卡片</span>
              </a>
              <button
                type="button"
                onClick={() => setSharePreviewUrl(null)}
                className="px-4 py-2.5 rounded-full border border-white/25 text-white text-xs"
              >
                关闭
              </button>
            </div>
          </div>
        )}

        {/* Bottom Actions */}
        <div className="mt-auto space-y-2.5 pt-2 pb-4">
          <div className="grid grid-cols-2 gap-2.5">
            <button
              type="button"
              onClick={() => {
                setSettlementResult(null);
                openDepartureConfig(route.id);
              }}
              className="h-12 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs font-medium flex items-center justify-center gap-1.5"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>再来一次</span>
            </button>

            <button
              type="button"
              onClick={generateSharePoster}
              className="h-12 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs font-medium flex items-center justify-center gap-1.5"
            >
              <Share2 className="w-3.5 h-3.5" />
              <span>生成分享卡</span>
            </button>
          </div>

          <button
            type="button"
            onClick={() => {
              const goCabin =
                justFinished || newlyUnlockedEncounters.length > 0 || hasMoments;
              const openPostcards = !justFinished && newlyUnlockedEncounters.length > 0;
              setSettlementResult(null);
              setActiveTab(goCabin ? 'cabin' : 'home');
              if (openPostcards) {
                setShowEncounterBook(true);
              }
            }}
            className="w-full h-12 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-sm font-medium flex items-center justify-center gap-2"
          >
            <Home className="w-4 h-4" />
            <span>
              {justFinished
                ? '去「基地」陈列纪念品'
                : newlyUnlockedEncounters.length > 0
                ? '去「基地」查看新奇遇明信片'
                : hasMoments
                ? '去「基地」翻阅旅途手记与照片'
                : '回到首页'}
            </span>
          </button>
        </div>
      </div>
    </div>
  );
};

