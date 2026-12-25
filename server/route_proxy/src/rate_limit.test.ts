import { test } from 'node:test';
import assert from 'node:assert/strict';
import { FixedWindowRateLimiter } from './rate_limit.ts';

test('FixedWindowRateLimiter: 窗口内超过上限后拒绝并给出重试秒数', () => {
  const limiter = new FixedWindowRateLimiter(2, 60_000);
  const t0 = 1_000_000;
  assert.deepEqual(limiter.check('ip-1', t0), { allowed: true, remaining: 1, retryAfterSeconds: 0 });
  assert.deepEqual(limiter.check('ip-1', t0 + 100), { allowed: true, remaining: 0, retryAfterSeconds: 0 });
  const blocked = limiter.check('ip-1', t0 + 10_000);
  assert.equal(blocked.allowed, false);
  assert.equal(blocked.remaining, 0);
  assert.equal(blocked.retryAfterSeconds, 50);
});

test('FixedWindowRateLimiter: 窗口结束后重置', () => {
  const limiter = new FixedWindowRateLimiter(1, 60_000);
  const t0 = 1_000_000;
  assert.equal(limiter.check('ip-1', t0).allowed, true);
  assert.equal(limiter.check('ip-1', t0 + 59_999).allowed, false);
  assert.equal(limiter.check('ip-1', t0 + 60_000).allowed, true);
});

test('FixedWindowRateLimiter: 不同 key 互不影响', () => {
  const limiter = new FixedWindowRateLimiter(1, 60_000);
  const t0 = 1_000_000;
  assert.equal(limiter.check('ip-1', t0).allowed, true);
  assert.equal(limiter.check('ip-2', t0).allowed, true);
  assert.equal(limiter.check('ip-1', t0 + 1).allowed, false);
});

test('FixedWindowRateLimiter: 非法上限抛错', () => {
  assert.throws(() => new FixedWindowRateLimiter(0));
  assert.throws(() => new FixedWindowRateLimiter(Number.NaN));
});
