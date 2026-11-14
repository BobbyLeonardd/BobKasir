const { AppError } = require('./errors');

function createRateLimiter({ windowMs, max, message = 'Terlalu banyak percobaan. Coba lagi nanti.' }) {
  const buckets = new Map();

  function consume(key, now = Date.now()) {
    if (buckets.size > 1000) {
      for (const [k, entry] of buckets.entries()) {
        if (entry.resetAt <= now) buckets.delete(k);
      }
    }
    const existing = buckets.get(key);
    if (!existing || existing.resetAt <= now) {
      buckets.set(key, { count: 1, resetAt: now + windowMs });
      return;
    }
    if (existing.count >= max) {
      throw new AppError(429, 'RATE_LIMITED', message);
    }
    existing.count += 1;
  }

  function middleware(keyFn = (req) => req.ip, nowFn = () => Date.now()) {
    return function rateLimitMiddleware(req, _res, next) {
      try {
        consume(keyFn(req), nowFn());
        next();
      } catch (err) {
        next(err);
      }
    };
  }

  function reset() {
    buckets.clear();
  }

  return { consume, middleware, reset };
}

module.exports = { createRateLimiter };
