import React, { useMemo, useRef, useState } from 'react';
import {
  Award,
  Binoculars,
  BookOpen,
  Calendar,
  Camera,
  Check,
  Edit3,
  Flame,
  ImagePlus,
  MapPin,
  Mountain,
  Plus,
  Sparkles,
  Trash2,
  X,
} from 'lucide-react';
import { ROUTES } from '../data/routes';
import { TRAIL_ENCOUNTERS } from '../data/encounters';
import { useAppStore } from '../store/useAppStore';
import { TripPhoto } from '../types/focustrail';
import { formatDurationCompact } from '../utils/geo';

interface ModalProps {
  open: boolean;
  onClose: () => void;
}

const MOOD_PRESETS = ['沉静心流', '充实舒展', '从容蓄力', '豁然开朗', '微倦扎营'];
const WEATHER_PRESETS = ['晴朗微风', '山脊薄雾', '云海初开', '星夜清寒', '林间细雨'];

const PRESET_IMAGES = [
  { label: '武功山草甸', url: '/src/assets/images/route_wugongshan_1795256401142.jpg' },
  { label: '山谷秋林', url: '/src/assets/images/route_pilgrim_valley_1795256400874.jpg' },
  { label: '雪线砾石', url: '/src/assets/images/route_alpine_snow_1795256401267.jpg' },
  { label: '冷杉晨雾', url: '/src/assets/images/splash_mist_forest_1795256401111.jpg' },
];

function formatDateLabel(iso: string): string {
  try {
    const d = new Date(iso);
    return d.toLocaleDateString('zh-CN', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
    });
  } catch {
    return iso.slice(0, 10);
  }
}

/* -------------------------------------------------------------------------- */
/* 1. 书桌日记本弹窗 (Desk -> JournalModal)                                    */
/* -------------------------------------------------------------------------- */
export const JournalModal: React.FC<ModalProps> = ({ open, onClose }) => {
  const { state, addJournalEntry, deleteJournalEntry, openRouteDetail } = useAppStore();
  const [routeFilter, setRouteFilter] = useState<string>('all');
  const [composing, setComposing] = useState(false);
  const [routeId, setRouteId] = useState<string>(ROUTES[0].id);
  const [title, setTitle] = useState('');
  const [mood, setMood] = useState(MOOD_PRESETS[0]);
  const [weather, setWeather] = useState(WEATHER_PRESETS[0]);
  const [content, setContent] = useState('');
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const filteredEntries = useMemo(() => {
    if (routeFilter === 'all') return state.journalEntries;
    return state.journalEntries.filter((e) => e.routeId === routeFilter);
  }, [state.journalEntries, routeFilter]);

  if (!open) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const cleanTitle = title.trim();
    const cleanContent = content.trim();
    if (!cleanTitle || !cleanContent) {
      setErrorMsg('请填写日记标题和正文内容');
      return;
    }
    addJournalEntry({
      routeId,
      title: cleanTitle,
      content: cleanContent,
      mood,
      weather,
    });
    setTitle('');
    setContent('');
    setErrorMsg(null);
    setComposing(false);
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/70 flex items-end justify-center"
      onClick={onClose}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[88dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between gap-3">
          <div>
            <p className="text-[11px] text-[var(--ink-muted)]">书桌 · 旅途日记本</p>
            <h2 className="font-serif-editorial text-lg font-semibold">
              山行日记 ({state.journalEntries.length})
            </h2>
          </div>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => {
                setComposing((v) => !v);
                setErrorMsg(null);
              }}
              className="min-h-[40px] px-3.5 rounded-full bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium flex items-center gap-1.5 whitespace-nowrap shrink-0 active:scale-95 transition-transform"
            >
              <Plus className="w-3.5 h-3.5" />
              <span>{composing ? '返回阅读' : '写一篇日记'}</span>
            </button>
            <button
              type="button"
              onClick={onClose}
              aria-label="关闭日记本"
              className="w-10 h-10 rounded-full border border-[var(--hairline)] flex items-center justify-center shrink-0"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </header>

        <div className="flex-1 overflow-y-auto p-5 space-y-4">
          {composing ? (
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="space-y-1.5">
                <label className="text-xs font-medium text-[var(--ink-muted)] block">关联路线</label>
                <select
                  value={routeId}
                  onChange={(e) => setRouteId(e.target.value)}
                  className="w-full min-h-[44px] px-3.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-sm focus:outline-none"
                >
                  {ROUTES.map((r) => (
                    <option key={r.id} value={r.id}>
                      {r.name} · {r.region}
                    </option>
                  ))}
                </select>
              </div>

              <div className="space-y-1.5">
                <label className="text-xs font-medium text-[var(--ink-muted)] block">日记标题</label>
                <input
                  type="text"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  maxLength={40}
                  placeholder="例如：翻过山脊后的静谧黄昏"
                  className="w-full min-h-[44px] px-3.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-sm focus:outline-none"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-1.5">
                  <label className="text-xs font-medium text-[var(--ink-muted)] block">心境</label>
                  <select
                    value={mood}
                    onChange={(e) => setMood(e.target.value)}
                    className="w-full min-h-[44px] px-3 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs focus:outline-none"
                  >
                    {MOOD_PRESETS.map((m) => (
                      <option key={m} value={m}>
                        {m}
                      </option>
                    ))}
                  </select>
                </div>
                <div className="space-y-1.5">
                  <label className="text-xs font-medium text-[var(--ink-muted)] block">天气</label>
                  <select
                    value={weather}
                    onChange={(e) => setWeather(e.target.value)}
                    className="w-full min-h-[44px] px-3 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs focus:outline-none"
                  >
                    {WEATHER_PRESETS.map((w) => (
                      <option key={w} value={w}>
                        {w}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              <div className="space-y-1.5">
                <label className="text-xs font-medium text-[var(--ink-muted)] block">日记正文</label>
                <textarea
                  value={content}
                  onChange={(e) => setContent(e.target.value)}
                  rows={5}
                  maxLength={500}
                  placeholder="写下这段专注旅程的心绪、断点时刻或灵感片段…"
                  className="w-full p-3.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-sm leading-relaxed resize-none focus:outline-none"
                />
              </div>

              {errorMsg && <p className="text-xs text-amber-500">{errorMsg}</p>}

              <button
                type="submit"
                className="w-full min-h-[46px] rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-sm font-medium active:scale-[0.99] transition-transform"
              >
                合上日记本并保存
              </button>
            </form>
          ) : (
            <>
              {/* Route filter strip */}
              <div className="flex items-center gap-2 overflow-x-auto pb-1">
                <button
                  type="button"
                  onClick={() => setRouteFilter('all')}
                  className={`min-h-[36px] px-3 rounded-full border text-xs whitespace-nowrap shrink-0 transition-colors ${
                    routeFilter === 'all'
                      ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent font-medium'
                      : 'border-[var(--hairline)] text-[var(--ink-muted)]'
                  }`}
                >
                  全部日记
                </button>
                {ROUTES.filter((r) =>
                  state.journalEntries.some((entry) => entry.routeId === r.id)
                ).map((r) => (
                  <button
                    key={r.id}
                    type="button"
                    onClick={() => setRouteFilter(r.id)}
                    className={`min-h-[36px] px-3 rounded-full border text-xs whitespace-nowrap shrink-0 transition-colors ${
                      routeFilter === r.id
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent font-medium'
                        : 'border-[var(--hairline)] text-[var(--ink-muted)]'
                    }`}
                  >
                    {r.name}
                  </button>
                ))}
              </div>

              {filteredEntries.length === 0 ? (
                <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-8 text-center space-y-2">
                  <BookOpen className="w-6 h-6 mx-auto text-[var(--ink-muted)]" />
                  <p className="text-sm font-medium">书桌上还没有这一线的笔记</p>
                  <p className="text-xs text-[var(--ink-muted)]">
                    点击右上角「写一篇日记」，记录每次专注走过的山路。
                  </p>
                </div>
              ) : (
                <div className="space-y-3">
                  {filteredEntries.map((entry) => {
                    const route = ROUTES.find((r) => r.id === entry.routeId);
                    return (
                      <article
                        key={entry.id}
                        className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 space-y-2.5"
                      >
                        <div className="flex items-start justify-between gap-3">
                          <div className="min-w-0">
                            <p className="text-[11px] text-[var(--ink-muted)] truncate">
                              {formatDateLabel(entry.createdAt)} · {entry.mood} · {entry.weather}
                            </p>
                            <h3 className="font-serif-editorial text-base font-semibold mt-0.5">
                              {entry.title}
                            </h3>
                          </div>
                          <button
                            type="button"
                            onClick={() => deleteJournalEntry(entry.id)}
                            aria-label="删除此篇日记"
                            className="w-9 h-9 rounded-xl border border-[var(--hairline)] flex items-center justify-center text-[var(--ink-muted)] hover:text-[var(--ink-primary)] shrink-0"
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                          </button>
                        </div>

                        <p className="text-[13px] text-[var(--ink-secondary)] leading-relaxed whitespace-pre-line">
                          {entry.content}
                        </p>

                        {route && (
                          <div className="pt-1 flex items-center justify-between border-t border-[var(--hairline)] text-[11px]">
                            <button
                              type="button"
                              onClick={() => {
                                onClose();
                                openRouteDetail(route.id);
                              }}
                              className="text-[var(--ink-muted)] hover:text-[var(--ink-primary)] transition-colors"
                            >
                              路线：{route.name} →
                            </button>
                            <span className="font-mono-tabular text-[var(--ink-muted)]">
                              {route.region}
                            </span>
                          </div>
                        )}
                      </article>
                    );
                  })}
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* 2. 照片墙影集弹窗 (Photo Wall -> PhotoAlbumModal)                            */
/* -------------------------------------------------------------------------- */
const PhotoThumb: React.FC<{ photo: TripPhoto }> = ({ photo }) => {
  const [failed, setFailed] = useState(false);
  if (failed || !photo.imageUrl) {
    return (
      <div className="w-full h-36 bg-[var(--bg-elevated)] flex flex-col items-center justify-center gap-1.5 text-[var(--ink-muted)]">
        <Mountain className="w-5 h-5" />
        <span className="text-[10px]">山野记忆定格</span>
      </div>
    );
  }
  return (
    <img
      src={photo.imageUrl}
      alt={photo.caption}
      referrerPolicy="no-referrer"
      onError={() => setFailed(true)}
      className="w-full h-36 object-cover block"
    />
  );
};

export const PhotoAlbumModal: React.FC<ModalProps> = ({ open, onClose }) => {
  const { state, addTripPhoto, deleteTripPhoto, openRouteDetail } = useAppStore();
  const [selectedPhoto, setSelectedPhoto] = useState<TripPhoto | null>(null);
  const [adding, setAdding] = useState(false);

  const [routeId, setRouteId] = useState<string>(ROUTES[0].id);
  const [imageUrl, setImageUrl] = useState<string>(PRESET_IMAGES[0].url);
  const [locationLabel, setLocationLabel] = useState('');
  const [elevationInput, setElevationInput] = useState('');
  const [caption, setCaption] = useState('');
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  if (!open) return null;

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      const img = new Image();
      img.onload = () => {
        const maxSide = 960;
        const scale = Math.min(1, maxSide / Math.max(img.width, img.height));
        const w = Math.max(1, Math.round(img.width * scale));
        const h = Math.max(1, Math.round(img.height * scale));
        const canvas = document.createElement('canvas');
        canvas.width = w;
        canvas.height = h;
        const ctx = canvas.getContext('2d');
        if (ctx) {
          ctx.drawImage(img, 0, 0, w, h);
          setImageUrl(canvas.toDataURL('image/jpeg', 0.82));
        }
      };
      img.src = String(reader.result);
    };
    reader.readAsDataURL(file);
  };

  const handleSavePhoto = (e: React.FormEvent) => {
    e.preventDefault();
    const cleanCaption = caption.trim();
    const cleanLocation = locationLabel.trim();
    if (!cleanCaption || !cleanLocation) {
      setErrorMsg('请填写拍摄地点与照片配文');
      return;
    }
    const parsedEle = Number(elevationInput);
    addTripPhoto({
      routeId,
      imageUrl,
      caption: cleanCaption,
      locationLabel: cleanLocation,
      elevationM: Number.isFinite(parsedEle) && parsedEle > 0 ? Math.round(parsedEle) : undefined,
    });
    setLocationLabel('');
    setElevationInput('');
    setCaption('');
    setErrorMsg(null);
    setAdding(false);
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/70 flex items-end justify-center"
      onClick={onClose}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[88dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between gap-3">
          <div>
            <p className="text-[11px] text-[var(--ink-muted)]">照片墙 · 记忆定格</p>
            <h2 className="font-serif-editorial text-lg font-semibold">
              山野影集 ({state.tripPhotos.length})
            </h2>
          </div>
          <div className="flex items-center gap-2">
            {!selectedPhoto && (
              <button
                type="button"
                onClick={() => {
                  setAdding((v) => !v);
                  setErrorMsg(null);
                }}
                className="min-h-[40px] px-3.5 rounded-full bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium flex items-center gap-1.5 whitespace-nowrap shrink-0 active:scale-95 transition-transform"
              >
                <ImagePlus className="w-3.5 h-3.5" />
                <span>{adding ? '返回影集' : '挂上新照片'}</span>
              </button>
            )}
            <button
              type="button"
              onClick={onClose}
              aria-label="关闭影集"
              className="w-10 h-10 rounded-full border border-[var(--hairline)] flex items-center justify-center shrink-0"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </header>

        <div className="flex-1 overflow-y-auto p-5">
          {selectedPhoto ? (
            <div className="space-y-4">
              <div className="flex items-center justify-between">
                <button
                  type="button"
                  onClick={() => setSelectedPhoto(null)}
                  className="min-h-[36px] text-xs text-[var(--ink-muted)] hover:text-[var(--ink-primary)]"
                >
                  ← 返回照片墙
                </button>
                <button
                  type="button"
                  onClick={() => {
                    deleteTripPhoto(selectedPhoto.id);
                    setSelectedPhoto(null);
                  }}
                  className="min-h-[36px] px-3 rounded-xl border border-[var(--hairline)] text-xs text-[var(--ink-muted)] flex items-center gap-1.5"
                >
                  <Trash2 className="w-3.5 h-3.5" />
                  <span>取下照片</span>
                </button>
              </div>

              <div className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] overflow-hidden">
                <img
                  src={selectedPhoto.imageUrl}
                  alt={selectedPhoto.caption}
                  referrerPolicy="no-referrer"
                  className="w-full max-h-[320px] object-cover block"
                />
                <div className="p-4 space-y-2.5">
                  <div className="flex items-center justify-between text-[11px] text-[var(--ink-muted)]">
                    <span className="flex items-center gap-1">
                      <MapPin className="w-3 h-3" />
                      <span>{selectedPhoto.locationLabel}</span>
                    </span>
                    <span className="font-mono-tabular">
                      {selectedPhoto.elevationM ? `${selectedPhoto.elevationM}m · ` : ''}
                      {formatDateLabel(selectedPhoto.takenAt)}
                    </span>
                  </div>
                  <p className="text-sm text-[var(--ink-primary)] leading-relaxed">
                    {selectedPhoto.caption}
                  </p>
                  {(() => {
                    const r = ROUTES.find((item) => item.id === selectedPhoto.routeId);
                    if (!r) return null;
                    return (
                      <button
                        type="button"
                        onClick={() => {
                          onClose();
                          openRouteDetail(r.id);
                        }}
                        className="text-xs text-[var(--ink-muted)] hover:text-[var(--ink-primary)] pt-1"
                      >
                        所属路线：{r.name} →
                      </button>
                    );
                  })()}
                </div>
              </div>
            </div>
          ) : adding ? (
            <form onSubmit={handleSavePhoto} className="space-y-4">
              <div className="space-y-2">
                <div className="flex items-center justify-between">
                  <span className="text-xs font-medium text-[var(--ink-muted)]">选择照片画面</span>
                  <button
                    type="button"
                    onClick={() => fileInputRef.current?.click()}
                    className="text-xs underline text-[var(--ink-primary)]"
                  >
                    从本地相册上传
                  </button>
                  <input
                    ref={fileInputRef}
                    type="file"
                    accept="image/*"
                    onChange={handleFileChange}
                    className="hidden"
                  />
                </div>

                <div className="rounded-2xl overflow-hidden border border-[var(--hairline)] bg-[var(--bg-surface)]">
                  <img
                    src={imageUrl}
                    alt="新照片预览"
                    referrerPolicy="no-referrer"
                    className="w-full h-44 object-cover block"
                  />
                </div>

                <div className="grid grid-cols-4 gap-2">
                  {PRESET_IMAGES.map((preset) => (
                    <button
                      key={preset.url}
                      type="button"
                      onClick={() => setImageUrl(preset.url)}
                      className={`rounded-xl overflow-hidden border text-[10px] pb-1 transition-all ${
                        imageUrl === preset.url
                          ? 'border-[var(--ink-primary)] ring-1 ring-[var(--ink-primary)]'
                          : 'border-[var(--hairline)] opacity-75'
                      }`}
                    >
                      <img
                        src={preset.url}
                        alt={preset.label}
                        referrerPolicy="no-referrer"
                        className="w-full h-11 object-cover block mb-1"
                      />
                      <span className="block truncate px-1">{preset.label}</span>
                    </button>
                  ))}
                </div>
              </div>

              <div className="space-y-1.5">
                <label className="text-xs font-medium text-[var(--ink-muted)] block">关联路线</label>
                <select
                  value={routeId}
                  onChange={(e) => setRouteId(e.target.value)}
                  className="w-full min-h-[44px] px-3.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-sm focus:outline-none"
                >
                  {ROUTES.map((r) => (
                    <option key={r.id} value={r.id}>
                      {r.name}
                    </option>
                  ))}
                </select>
              </div>

              <div className="grid grid-cols-3 gap-2.5">
                <div className="col-span-2 space-y-1.5">
                  <label className="text-xs font-medium text-[var(--ink-muted)] block">地点标注</label>
                  <input
                    type="text"
                    value={locationLabel}
                    onChange={(e) => setLocationLabel(e.target.value)}
                    placeholder="例如：四姑娘山 · 长坪沟"
                    maxLength={28}
                    className="w-full min-h-[44px] px-3 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs focus:outline-none"
                  />
                </div>
                <div className="space-y-1.5">
                  <label className="text-xs font-medium text-[var(--ink-muted)] block">海拔 (m)</label>
                  <input
                    type="number"
                    value={elevationInput}
                    onChange={(e) => setElevationInput(e.target.value)}
                    placeholder="3400"
                    className="w-full min-h-[44px] px-3 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs font-mono-tabular focus:outline-none"
                  />
                </div>
              </div>

              <div className="space-y-1.5">
                <label className="text-xs font-medium text-[var(--ink-muted)] block">照片配文</label>
                <textarea
                  value={caption}
                  onChange={(e) => setCaption(e.target.value)}
                  rows={3}
                  maxLength={180}
                  placeholder="写下这张照片背后的风景与时刻…"
                  className="w-full p-3.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-sm resize-none focus:outline-none"
                />
              </div>

              {errorMsg && <p className="text-xs text-amber-500">{errorMsg}</p>}

              <button
                type="submit"
                className="w-full min-h-[46px] rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-sm font-medium active:scale-[0.99] transition-transform"
              >
                挂到基地照片墙
              </button>
            </form>
          ) : state.tripPhotos.length === 0 ? (
            <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-8 text-center space-y-2">
              <Camera className="w-6 h-6 mx-auto text-[var(--ink-muted)]" />
              <p className="text-sm font-medium">照片墙还是空的</p>
              <p className="text-xs text-[var(--ink-muted)]">
                点击右上角「挂上新照片」，收藏沿途定格的山野光影。
              </p>
            </div>
          ) : (
            <div className="grid grid-cols-2 gap-3">
              {state.tripPhotos.map((photo) => (
                <button
                  key={photo.id}
                  type="button"
                  onClick={() => setSelectedPhoto(photo)}
                  className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] overflow-hidden text-left flex flex-col active:scale-[0.98] transition-transform"
                >
                  <PhotoThumb photo={photo} />
                  <div className="p-3 space-y-1 flex-1 flex flex-col justify-between">
                    <p className="text-xs font-medium line-clamp-2 leading-snug">
                      {photo.caption}
                    </p>
                    <p className="text-[10px] text-[var(--ink-muted)] truncate">
                      {photo.locationLabel}
                    </p>
                  </div>
                </button>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* 3. 沙发基地手账弹窗 (Sofa -> BaseStatsModal)                                 */
/* -------------------------------------------------------------------------- */
interface BaseStatsModalProps extends ModalProps {
  onOpenJournal: () => void;
  onOpenPhotos: () => void;
  onOpenSouvenirs: () => void;
  onOpenAchievements: () => void;
  onOpenEncounters?: () => void;
}

export const BaseStatsModal: React.FC<BaseStatsModalProps> = ({
  open,
  onClose,
  onOpenJournal,
  onOpenPhotos,
  onOpenSouvenirs,
  onOpenAchievements,
  onOpenEncounters,
}) => {
  const {
    state,
    totalFocusSeconds,
    totalWalkedMeters,
    completedTreks,
    achievementProgress,
    updateSettings,
  } = useAppStore();

  const [editingName, setEditingName] = useState(false);
  const [nameInput, setNameInput] = useState(state.settings.nickname);

  if (!open) return null;

  const totalHours = Math.floor(totalFocusSeconds / 3600);
  const baseTier = completedTreks.length >= 5 ? 3 : completedTreks.length >= 2 ? 2 : 1;
  const fireLevel = totalHours >= 100 ? 3 : totalHours >= 10 ? 2 : 1;
  const unlockedAchievements = achievementProgress.filter((a) => a.unlocked).length;

  const baseTitle =
    baseTier === 1 ? '林间基地' : baseTier === 2 ? '山脊基地' : '云端基地';

  const saveName = () => {
    const trimmed = nameInput.trim() || '山行者';
    updateSettings({ nickname: trimmed });
    setEditingName(false);
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/70 flex items-end justify-center"
      onClick={onClose}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[85dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between">
          <div>
            <p className="text-[11px] text-[var(--ink-muted)]">沙发休整 · 基地档案</p>
            <h2 className="font-serif-editorial text-lg font-semibold">
              {state.settings.nickname}的基地
            </h2>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="关闭基地手账"
            className="w-10 h-10 rounded-full border border-[var(--hairline)] flex items-center justify-center"
          >
            <X className="w-4 h-4" />
          </button>
        </header>

        <div className="flex-1 overflow-y-auto p-5 space-y-5">
          {/* Nickname & Base Level */}
          <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 space-y-3">
            <div className="flex items-center justify-between gap-3">
              <div>
                <p className="text-[11px] text-[var(--ink-muted)]">当前基地规格</p>
                <p className="font-serif-editorial text-base font-semibold mt-0.5">
                  Lv.{baseTier} · {baseTitle}
                </p>
              </div>
              <div className="flex items-center gap-1.5 text-xs font-mono-tabular text-[var(--ink-secondary)]">
                <Flame className="w-4 h-4 text-amber-500" />
                <span>壁炉 Lv.{fireLevel}</span>
              </div>
            </div>

            <div className="pt-2.5 border-t border-[var(--hairline)] flex items-center justify-between gap-2">
              <span className="text-xs text-[var(--ink-muted)]">基地主人称呼</span>
              {editingName ? (
                <div className="flex items-center gap-1.5">
                  <input
                    type="text"
                    value={nameInput}
                    onChange={(e) => setNameInput(e.target.value)}
                    maxLength={12}
                    autoFocus
                    onKeyDown={(e) => e.key === 'Enter' && saveName()}
                    className="w-28 min-h-[36px] px-2.5 rounded-lg border border-[var(--hairline)] bg-[var(--bg-canvas)] text-xs focus:outline-none"
                  />
                  <button
                    type="button"
                    onClick={saveName}
                    className="w-9 h-9 rounded-lg bg-[var(--cta-bg)] text-[var(--cta-ink)] flex items-center justify-center"
                  >
                    <Check className="w-3.5 h-3.5" />
                  </button>
                </div>
              ) : (
                <button
                  type="button"
                  onClick={() => {
                    setNameInput(state.settings.nickname);
                    setEditingName(true);
                  }}
                  className="min-h-[36px] flex items-center gap-1.5 text-xs font-medium"
                >
                  <span>{state.settings.nickname}</span>
                  <Edit3 className="w-3.5 h-3.5 text-[var(--ink-muted)]" />
                </button>
              )}
            </div>
          </div>

          {/* Core Totals */}
          <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-4 py-4 grid grid-cols-4 divide-x divide-[var(--hairline)] text-center">
            <div>
              <p className="font-mono-tabular text-sm font-semibold">
                {formatDurationCompact(totalFocusSeconds)}
              </p>
              <p className="text-[10px] text-[var(--ink-muted)] mt-1">累计专注</p>
            </div>
            <div>
              <p className="font-mono-tabular text-sm font-semibold">
                {(totalWalkedMeters / 1000).toFixed(1)} km
              </p>
              <p className="text-[10px] text-[var(--ink-muted)] mt-1">累计里程</p>
            </div>
            <div>
              <p className="font-mono-tabular text-sm font-semibold">{completedTreks.length}</p>
              <p className="text-[10px] text-[var(--ink-muted)] mt-1">完成路线</p>
            </div>
            <div>
              <p className="font-mono-tabular text-sm font-semibold">{state.streakDays} 天</p>
              <p className="text-[10px] text-[var(--ink-muted)] mt-1">连续专注</p>
            </div>
          </div>

          {/* Quick Jump Grid to Other Base Objects */}
          <div className="space-y-2">
            <p className="text-xs font-medium text-[var(--ink-muted)]">室内物件索引</p>
            <div className="grid grid-cols-2 gap-2.5">
              <button
                type="button"
                onClick={() => {
                  onClose();
                  onOpenJournal();
                }}
                className="min-h-[52px] rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-3.5 flex items-center justify-between text-xs font-medium active:scale-[0.98] transition-transform"
              >
                <span className="flex items-center gap-2">
                  <BookOpen className="w-4 h-4 text-[var(--ink-muted)]" />
                  <span>书桌 · 日记</span>
                </span>
                <span className="font-mono-tabular text-[var(--ink-muted)]">
                  {state.journalEntries.length}
                </span>
              </button>

              <button
                type="button"
                onClick={() => {
                  onClose();
                  onOpenPhotos();
                }}
                className="min-h-[52px] rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-3.5 flex items-center justify-between text-xs font-medium active:scale-[0.98] transition-transform"
              >
                <span className="flex items-center gap-2">
                  <Camera className="w-4 h-4 text-[var(--ink-muted)]" />
                  <span>照片墙 · 影集</span>
                </span>
                <span className="font-mono-tabular text-[var(--ink-muted)]">
                  {state.tripPhotos.length}
                </span>
              </button>

              <button
                type="button"
                onClick={() => {
                  onClose();
                  onOpenSouvenirs();
                }}
                className="min-h-[52px] rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-3.5 flex items-center justify-between text-xs font-medium active:scale-[0.98] transition-transform"
              >
                <span className="flex items-center gap-2">
                  <Sparkles className="w-4 h-4 text-[var(--ink-muted)]" />
                  <span>陈列柜 · 纪念品</span>
                </span>
                <span className="font-mono-tabular text-[var(--ink-muted)]">
                  {state.obtainedSouvenirIds.length}/{ROUTES.length}
                </span>
              </button>

              <button
                type="button"
                onClick={() => {
                  onClose();
                  onOpenAchievements();
                }}
                className="min-h-[52px] rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-3.5 flex items-center justify-between text-xs font-medium active:scale-[0.98] transition-transform"
              >
                <span className="flex items-center gap-2">
                  <Award className="w-4 h-4 text-[var(--ink-muted)]" />
                  <span>壁炉 · 成就</span>
                </span>
                <span className="font-mono-tabular text-[var(--ink-muted)]">
                  {unlockedAchievements}/{achievementProgress.length}
                </span>
              </button>

              {onOpenEncounters && (
                <button
                  type="button"
                  onClick={() => {
                    onClose();
                    onOpenEncounters();
                  }}
                  className="col-span-2 min-h-[52px] rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-3.5 flex items-center justify-between text-xs font-medium active:scale-[0.98] transition-transform"
                >
                  <span className="flex items-center gap-2">
                    <Binoculars className="w-4 h-4 text-[var(--ink-muted)]" />
                    <span>明信片架 · 沿途野生物与风景奇遇</span>
                  </span>
                  <span className="font-mono-tabular text-[var(--ink-muted)]">
                    {state.unlockedEncounters.length}/{TRAIL_ENCOUNTERS.length}
                  </span>
                </button>
              )}
            </div>
          </div>

          <p className="text-[11px] text-[var(--ink-muted)] flex items-center justify-center gap-1.5 pt-1">
            <Calendar className="w-3.5 h-3.5" />
            <span>每完成 2 条或 5 条徒步路线，基地将解锁更高阶的室内陈设</span>
          </p>
        </div>
      </div>
    </div>
  );
};
