export type TrackEvent =
  | 'download_click'
  | 'focus_start'
  | 'focus_complete'
  | 'share_card'
  | 'web_share';

export type TrackProps = Record<string, unknown>;
export type Attribution = Record<string, string>;

const ATTR_KEY = 'ft.attribution.v1';
const TRACK_KEYS = [
  'utm_source',
  'utm_medium',
  'utm_campaign',
  'utm_content',
  'utm_term',
  'ref',
  'src',
  'channel',
];

function readStored(): Attribution {
  if (typeof window === 'undefined') return {};
  try {
    const raw = window.localStorage.getItem(ATTR_KEY);
    return raw ? (JSON.parse(raw) as Attribution) : {};
  } catch {
    return {};
  }
}

function writeStored(attr: Attribution): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(ATTR_KEY, JSON.stringify(attr));
  } catch {
    /* storage unavailable */
  }
}

function parseFromUrl(): Attribution {
  if (typeof window === 'undefined') return {};
  const out: Attribution = {};
  try {
    const params = new URLSearchParams(window.location.search);
    for (const key of TRACK_KEYS) {
      const value = params.get(key);
      if (value) out[key] = value.slice(0, 120);
    }
  } catch {
    /* ignore */
  }
  return out;
}

export function captureAttribution(): Attribution {
  const stored = readStored();
  const fromUrl = parseFromUrl();
  const merged: Attribution = { ...stored, ...fromUrl };
  if (Object.keys(fromUrl).length > 0) writeStored(merged);
  return merged;
}

export function getAttribution(): Attribution {
  const stored = readStored();
  if (Object.keys(stored).length > 0) return stored;
  return captureAttribution();
}

function endpoint(): string {
  return process.env.NEXT_PUBLIC_TRACK_ENDPOINT || '/api/track';
}

export function track(event: TrackEvent, props: TrackProps = {}): void {
  if (typeof window === 'undefined') return;
  const payload = {
    event,
    ts: Date.now(),
    path: window.location.pathname,
    referrer: document.referrer || '',
    lang: navigator.language || '',
    screen: `${window.screen?.width ?? 0}x${window.screen?.height ?? 0}`,
    ...getAttribution(),
    ...props,
  };
  const body = JSON.stringify(payload);
  try {
    if (typeof navigator !== 'undefined' && typeof navigator.sendBeacon === 'function') {
      const blob = new Blob([body], { type: 'application/json' });
      navigator.sendBeacon(endpoint(), blob);
    } else {
      void fetch(endpoint(), {
        method: 'POST',
        body,
        keepalive: true,
        headers: { 'content-type': 'application/json' },
      }).catch(() => {});
    }
  } catch {
    /* tracking must never break UI */
  }
  if (process.env.NODE_ENV !== 'production') {
    // eslint-disable-next-line no-console
    console.debug('[track]', event, payload);
  }
}

export function isWeChat(): boolean {
  if (typeof navigator === 'undefined') return false;
  return /micromessenger/i.test(navigator.userAgent || '');
}

export function isMobile(): boolean {
  if (typeof navigator === 'undefined') return false;
  return /android|iphone|ipad|ipod|mobile/i.test(navigator.userAgent || '');
}