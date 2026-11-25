import { AmbientMixLevels, AmbientSoundChannel, AmbientSoundType } from '../types/focustrail';

export const DEFAULT_AMBIENT_MIX: AmbientMixLevels = {
  wind: 0,
  stream: 0,
  campfire: 0,
  rain: 0,
};

/**
 * Procedural Web Audio API soundscape mixer + gentle singing-bowl chimes
 * (zero external audio file dependencies).
 */
class AmbientAudioEngine {
  private ctx: AudioContext | null = null;
  private masterGain: GainNode | null = null;
  private channelGains: Partial<Record<AmbientSoundChannel, GainNode>> = {};
  private activeNodes: AudioNode[] = [];
  private crackleTimer: number | null = null;
  private mix: AmbientMixLevels = { ...DEFAULT_AMBIENT_MIX };

  private ensureContext(): AudioContext | null {
    if (this.ctx) {
      if (this.ctx.state === 'suspended') {
        this.ctx.resume().catch(() => {});
      }
      return this.ctx;
    }
    const AudioCtx =
      window.AudioContext ||
      (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
    if (!AudioCtx) return null;

    try {
      this.ctx = new AudioCtx();
      this.masterGain = this.ctx.createGain();
      this.masterGain.gain.setValueAtTime(0.28, this.ctx.currentTime);
      this.masterGain.connect(this.ctx.destination);
      return this.ctx;
    } catch {
      return null;
    }
  }

  public start(type: AmbientSoundType) {
    if (type === 'none') {
      this.stop();
      return;
    }
    this.setMix({
      wind: type === 'wind' ? 0.85 : 0,
      stream: type === 'stream' ? 0.85 : 0,
      campfire: type === 'campfire' ? 0.85 : 0,
      rain: type === 'rain' ? 0.85 : 0,
    });
  }

  public setMix(nextMix: AmbientMixLevels) {
    this.mix = { ...nextMix };
    const hasAny =
      nextMix.wind > 0.01 ||
      nextMix.stream > 0.01 ||
      nextMix.campfire > 0.01 ||
      nextMix.rain > 0.01;

    if (!hasAny) {
      this.stopChannels();
      return;
    }

    const ctx = this.ensureContext();
    if (!ctx || !this.masterGain) return;

    if (this.activeNodes.length === 0) {
      this.buildAllChannels(ctx, this.masterGain);
    }

    const now = ctx.currentTime;
    (['wind', 'stream', 'campfire', 'rain'] as AmbientSoundChannel[]).forEach((ch) => {
      const g = this.channelGains[ch];
      if (g) {
        g.gain.cancelScheduledValues(now);
        g.gain.setTargetAtTime(Math.max(0, Math.min(1, nextMix[ch])) * 0.45, now, 0.12);
      }
    });
  }

  public getMix(): AmbientMixLevels {
    return { ...this.mix };
  }

  public playCompletionChime() {
    const ctx = this.ensureContext();
    if (!ctx) return;
    try {
      const now = ctx.currentTime;
      const freqs = [528, 792, 1056];
      freqs.forEach((f, idx) => {
        const osc = ctx.createOscillator();
        const gain = ctx.createGain();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(f, now + idx * 0.14);
        gain.gain.setValueAtTime(0.001, now + idx * 0.14);
        gain.gain.exponentialRampToValueAtTime(0.14 / (idx + 1), now + idx * 0.14 + 0.04);
        gain.gain.exponentialRampToValueAtTime(0.0005, now + idx * 0.14 + 2.1);
        osc.connect(gain);
        gain.connect(ctx.destination);
        osc.start(now + idx * 0.14);
        osc.stop(now + idx * 0.14 + 2.2);
      });
    } catch {
      // ignore audio restrictions
    }
  }

  public playMilestoneChime() {
    const ctx = this.ensureContext();
    if (!ctx) return;
    try {
      const now = ctx.currentTime;
      [660, 880].forEach((f, idx) => {
        const osc = ctx.createOscillator();
        const gain = ctx.createGain();
        osc.type = 'triangle';
        osc.frequency.setValueAtTime(f, now + idx * 0.09);
        gain.gain.setValueAtTime(0.001, now + idx * 0.09);
        gain.gain.exponentialRampToValueAtTime(0.09, now + idx * 0.09 + 0.02);
        gain.gain.exponentialRampToValueAtTime(0.0005, now + idx * 0.09 + 0.9);
        osc.connect(gain);
        gain.connect(ctx.destination);
        osc.start(now + idx * 0.09);
        osc.stop(now + idx * 0.09 + 0.95);
      });
    } catch {
      // ignore
    }
  }

  private buildAllChannels(ctx: AudioContext, master: GainNode) {
    const brownNoise = this.createBrownPinkNoiseBuffer(ctx, 4);
    const whiteNoise = this.createWhiteNoiseBuffer(ctx, 4);

    // 1. Alpine Wind
    {
      const src = ctx.createBufferSource();
      src.buffer = brownNoise;
      src.loop = true;
      const filter = ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.value = 340;
      filter.Q.value = 1.4;
      const lfo = ctx.createOscillator();
      lfo.frequency.value = 0.11;
      const lfoGain = ctx.createGain();
      lfoGain.gain.value = 180;
      lfo.connect(lfoGain);
      lfoGain.connect(filter.frequency);
      const chGain = ctx.createGain();
      chGain.gain.value = 0;
      src.connect(filter);
      filter.connect(chGain);
      chGain.connect(master);
      src.start();
      lfo.start();
      this.channelGains.wind = chGain;
      this.activeNodes.push(src, filter, lfo, lfoGain, chGain);
    }

    // 2. Mountain Stream
    {
      const src = ctx.createBufferSource();
      src.buffer = brownNoise;
      src.loop = true;
      const hp = ctx.createBiquadFilter();
      hp.type = 'highpass';
      hp.frequency.value = 500;
      const lp = ctx.createBiquadFilter();
      lp.type = 'lowpass';
      lp.frequency.value = 2400;
      const lfo = ctx.createOscillator();
      lfo.frequency.value = 0.35;
      const lfoGain = ctx.createGain();
      lfoGain.gain.value = 350;
      lfo.connect(lfoGain);
      lfoGain.connect(lp.frequency);
      const chGain = ctx.createGain();
      chGain.gain.value = 0;
      src.connect(hp);
      hp.connect(lp);
      lp.connect(chGain);
      chGain.connect(master);
      src.start();
      lfo.start();
      this.channelGains.stream = chGain;
      this.activeNodes.push(src, hp, lp, lfo, lfoGain, chGain);
    }

    // 3. Campfire
    {
      const src = ctx.createBufferSource();
      src.buffer = brownNoise;
      src.loop = true;
      const lp = ctx.createBiquadFilter();
      lp.type = 'lowpass';
      lp.frequency.value = 260;
      const chGain = ctx.createGain();
      chGain.gain.value = 0;
      src.connect(lp);
      lp.connect(chGain);
      chGain.connect(master);
      src.start();
      this.channelGains.campfire = chGain;
      this.activeNodes.push(src, lp, chGain);

      this.crackleTimer = window.setInterval(() => {
        if (!this.ctx || !this.channelGains.campfire || this.mix.campfire <= 0.05) return;
        if (Math.random() > 0.45) return;
        const osc = this.ctx.createOscillator();
        const gain = this.ctx.createGain();
        osc.type = 'triangle';
        osc.frequency.setValueAtTime(900 + Math.random() * 1400, this.ctx.currentTime);
        gain.gain.setValueAtTime(0.12 * this.mix.campfire, this.ctx.currentTime);
        gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + 0.035);
        osc.connect(gain);
        gain.connect(this.channelGains.campfire);
        osc.start();
        osc.stop(this.ctx.currentTime + 0.04);
      }, 380);
    }

    // 4. Forest Rain
    {
      const src = ctx.createBufferSource();
      src.buffer = whiteNoise;
      src.loop = true;
      const hp = ctx.createBiquadFilter();
      hp.type = 'highpass';
      hp.frequency.value = 950;
      const lp = ctx.createBiquadFilter();
      lp.type = 'lowpass';
      lp.frequency.value = 4200;
      const chGain = ctx.createGain();
      chGain.gain.value = 0;
      src.connect(hp);
      hp.connect(lp);
      lp.connect(chGain);
      chGain.connect(master);
      src.start();
      this.channelGains.rain = chGain;
      this.activeNodes.push(src, hp, lp, chGain);
    }
  }

  private stopChannels() {
    if (this.crackleTimer !== null) {
      clearInterval(this.crackleTimer);
      this.crackleTimer = null;
    }
    this.activeNodes.forEach((n) => {
      try {
        if ('stop' in n && typeof (n as AudioScheduledSourceNode).stop === 'function') {
          (n as AudioScheduledSourceNode).stop();
        }
        n.disconnect();
      } catch {
        // ignore
      }
    });
    this.activeNodes = [];
    this.channelGains = {};
  }

  public stop() {
    this.mix = { ...DEFAULT_AMBIENT_MIX };
    this.stopChannels();
    if (this.ctx) {
      this.ctx.close().catch(() => {});
      this.ctx = null;
    }
    this.masterGain = null;
  }

  private createBrownPinkNoiseBuffer(ctx: AudioContext, seconds: number): AudioBuffer {
    const bufferSize = ctx.sampleRate * seconds;
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    let lastOut = 0;
    for (let i = 0; i < bufferSize; i++) {
      const white = Math.random() * 2 - 1;
      lastOut = (lastOut + 0.02 * white) / 1.02;
      data[i] = lastOut * 3.2;
    }
    return buffer;
  }

  private createWhiteNoiseBuffer(ctx: AudioContext, seconds: number): AudioBuffer {
    const bufferSize = ctx.sampleRate * seconds;
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) {
      data[i] = (Math.random() * 2 - 1) * 0.45;
    }
    return buffer;
  }
}

export const ambientAudio = new AmbientAudioEngine();
