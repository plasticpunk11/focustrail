import {
  AMBIENT_CHANNELS,
  emptyMix,
  type AmbientChannel,
  type AmbientMix,
} from './focus-protocol';

const AMBIENT_BASE = '/audio/ambient';
const CHIME_BASE = '/audio/chimes';

export class AmbientEngine {
  private ctx: AudioContext | null = null;
  private master: GainNode | null = null;
  private buffers = new Map<string, AudioBuffer>();
  private loading = new Map<string, Promise<AudioBuffer | null>>();
  private sources = new Map<AmbientChannel, AudioBufferSourceNode>();
  private gains = new Map<AmbientChannel, GainNode>();
  private muted = false;

  private ensure(): AudioContext | null {
    if (typeof window === 'undefined') return null;
    if (!this.ctx) {
      const Ctx =
        window.AudioContext ||
        (window as unknown as { webkitAudioContext?: typeof AudioContext })
          .webkitAudioContext;
      if (!Ctx) return null;
      this.ctx = new Ctx();
      this.master = this.ctx.createGain();
      this.master.gain.value = 0.9;
      this.master.connect(this.ctx.destination);
    }
    return this.ctx;
  }

  async unlock(): Promise<void> {
    const ctx = this.ensure();
    if (ctx && ctx.state === 'suspended') {
      try {
        await ctx.resume();
      } catch {
        /* ignore */
      }
    }
  }

  private async load(url: string): Promise<AudioBuffer | null> {
    const ctx = this.ensure();
    if (!ctx) return null;
    if (this.buffers.has(url)) return this.buffers.get(url) ?? null;
    if (this.loading.has(url)) return this.loading.get(url) ?? null;
    const task = (async () => {
      try {
        const res = await fetch(url);
        if (!res.ok) throw new Error(String(res.status));
        const arr = await res.arrayBuffer();
        const buffer = await ctx.decodeAudioData(arr);
        this.buffers.set(url, buffer);
        return buffer;
      } catch {
        return null;
      } finally {
        this.loading.delete(url);
      }
    })();
    this.loading.set(url, task);
    return task;
  }

  private startChannel(channel: AmbientChannel, buffer: AudioBuffer): void {
    const ctx = this.ensure();
    if (!ctx || !this.master) return;
    if (this.sources.has(channel)) return;
    const source = ctx.createBufferSource();
    source.buffer = buffer;
    source.loop = true;
    const gain = ctx.createGain();
    gain.gain.value = 0;
    source.connect(gain);
    gain.connect(this.master);
    source.start();
    this.sources.set(channel, source);
    this.gains.set(channel, gain);
  }

  async setMix(mix: AmbientMix): Promise<void> {
    const ctx = this.ensure();
    if (!ctx) return;
    for (const channel of AMBIENT_CHANNELS) {
      const key = channel.key;
      const level = this.muted ? 0 : Math.min(1, Math.max(0, mix[key] || 0));
      if (level <= 0.001) {
        const gain = this.gains.get(key);
        if (gain && ctx) gain.gain.setTargetAtTime(0, ctx.currentTime, 0.15);
        continue;
      }
      if (!this.sources.has(key)) {
        const buffer = await this.load(`${AMBIENT_BASE}/${key}.ogg`);
        if (buffer) this.startChannel(key, buffer);
      }
      const gain = this.gains.get(key);
      if (gain && ctx) {
        gain.gain.setTargetAtTime(level * 0.85, ctx.currentTime, 0.2);
      }
    }
  }

  setMuted(muted: boolean): void {
    this.muted = muted;
    const ctx = this.ensure();
    if (!ctx) return;
    for (const [, gain] of this.gains) {
      const current = gain.gain.value;
      if (!muted && current < 0.001) continue;
    }
    if (muted) {
      for (const [, gain] of this.gains) gain.gain.setTargetAtTime(0, ctx.currentTime, 0.15);
    }
  }

  stop(): void {
    for (const [, source] of this.sources) {
      try {
        source.stop();
      } catch {
        /* noop */
      }
    }
    this.sources.clear();
    this.gains.clear();
    this.muted = false;
  }

  async chime(kind: 'milestone' | 'completion'): Promise<void> {
    const ctx = this.ensure();
    if (!ctx || !this.master) return;
    const buffer = await this.load(`${CHIME_BASE}/${kind}.ogg`);
    if (!buffer) return;
    const source = ctx.createBufferSource();
    source.buffer = buffer;
    const gain = ctx.createGain();
    gain.gain.value = 0.7;
    source.connect(gain);
    gain.connect(this.master);
    source.start();
  }

  reset(): void {
    this.stop();
    this.buffers.clear();
    this.loading.clear();
    this.muted = false;
  }

  static silentMix(): AmbientMix {
    return emptyMix();
  }
}

let singleton: AmbientEngine | null = null;

export function getAmbientEngine(): AmbientEngine {
  if (!singleton) singleton = new AmbientEngine();
  return singleton;
}