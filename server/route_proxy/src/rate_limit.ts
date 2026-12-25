/**
 * 轻量固定窗口限流（B10b）。
 *
 * 说明：Cloudflare Worker 多 isolate 无共享内存，本限流是「单 isolate 尽力而为」，
 * 用于挡住单点突发/脚本滥用；生产级全局限流仍需 Cloudflare Rate Limiting 规则。
 */

export interface RateLimitDecision {
  allowed: boolean;
  remaining: number;
  retryAfterSeconds: number;
}

interface Bucket {
  windowStart: number;
  count: number;
}

export class FixedWindowRateLimiter {
  private readonly buckets = new Map<string, Bucket>();
  private readonly limitPerWindow: number;
  private readonly windowMs: number;

  constructor(limitPerWindow: number, windowMs = 60_000) {
    if (!Number.isFinite(limitPerWindow) || limitPerWindow < 1) {
      throw new Error('limitPerWindow must be >= 1');
    }
    this.limitPerWindow = limitPerWindow;
    this.windowMs = windowMs;
  }

  check(key: string, now = Date.now()): RateLimitDecision {
    const bucket = this.buckets.get(key);
    if (!bucket || now - bucket.windowStart >= this.windowMs) {
      this.buckets.set(key, { windowStart: now, count: 1 });
      this.prune(now);
      return {
        allowed: true,
        remaining: Math.max(0, this.limitPerWindow - 1),
        retryAfterSeconds: 0,
      };
    }
    if (bucket.count >= this.limitPerWindow) {
      const retryAfterSeconds = Math.max(
        1,
        Math.ceil((bucket.windowStart + this.windowMs - now) / 1000),
      );
      return { allowed: false, remaining: 0, retryAfterSeconds };
    }
    bucket.count += 1;
    return {
      allowed: true,
      remaining: Math.max(0, this.limitPerWindow - bucket.count),
      retryAfterSeconds: 0,
    };
  }

  private prune(now: number): void {
    if (this.buckets.size < 1024) return;
    for (const [key, bucket] of this.buckets) {
      if (now - bucket.windowStart >= this.windowMs) this.buckets.delete(key);
    }
  }
}
