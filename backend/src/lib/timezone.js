const TIMEZONE_OFFSETS_MINUTES = {
  'Asia/Jakarta': 420,
  'Asia/Makassar': 480,
  'Asia/Jayapura': 540
};

function getOffsetMinutes(timezone = 'Asia/Jakarta') {
  return TIMEZONE_OFFSETS_MINUTES[timezone] ?? 420;
}

function toStoreLocalDate(date, timezone = 'Asia/Jakarta') {
  const offsetMs = getOffsetMinutes(timezone) * 60 * 1000;
  return new Date(date.getTime() + offsetMs);
}

function fromStoreLocalParts(year, monthIndex, day, hour = 0, minute = 0, second = 0, ms = 0, timezone = 'Asia/Jakarta') {
  const offsetMs = getOffsetMinutes(timezone) * 60 * 1000;
  return new Date(Date.UTC(year, monthIndex, day, hour, minute, second, ms) - offsetMs);
}

function formatStoreDateKey(date, timezone = 'Asia/Jakarta') {
  const local = toStoreLocalDate(date, timezone);
  const y = local.getUTCFullYear();
  const m = String(local.getUTCMonth() + 1).padStart(2, '0');
  const d = String(local.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

function toStoreHourBucket(date, timezone = 'Asia/Jakarta') {
  return toStoreLocalDate(date, timezone).getUTCHours();
}

function getPeriodRanges(period = 'daily', referenceDate = new Date(), timezone = 'Asia/Jakarta') {
  const local = toStoreLocalDate(referenceDate, timezone);
  const year = local.getUTCFullYear();
  const month = local.getUTCMonth();
  const day = local.getUTCDate();
  const hour = local.getUTCHours();
  const minute = local.getUTCMinutes();
  const second = local.getUTCSeconds();
  const ms = local.getUTCMilliseconds();

  if (period === 'daily') {
    const startUtc = fromStoreLocalParts(year, month, day, 0, 0, 0, 0, timezone);
    const endUtc = new Date(referenceDate.getTime());
    const prevStartUtc = new Date(startUtc.getTime() - 24 * 60 * 60 * 1000);
    // Daily comparison stops at the exact same time-of-day yesterday per PRD 8.
    const prevEndUtc = fromStoreLocalParts(year, month, day - 1, hour, minute, second, ms, timezone);
    return { startUtc, endUtc, prevStartUtc, prevEndUtc };
  }

  if (period === 'weekly') {
    const dayOfWeek = local.getUTCDay(); // 0=Sun..6=Sat
    const mondayOffset = dayOfWeek === 0 ? 6 : dayOfWeek - 1;
    const startUtc = fromStoreLocalParts(year, month, day - mondayOffset, 0, 0, 0, 0, timezone);
    const endUtc = new Date(referenceDate.getTime());
    const elapsedMs = endUtc.getTime() - startUtc.getTime();
    const prevStartUtc = new Date(startUtc.getTime() - 7 * 24 * 60 * 60 * 1000);
    const prevEndUtc = new Date(prevStartUtc.getTime() + elapsedMs);
    return { startUtc, endUtc, prevStartUtc, prevEndUtc };
  }

  if (period === 'monthly') {
    const startUtc = fromStoreLocalParts(year, month, 1, 0, 0, 0, 0, timezone);
    const endUtc = new Date(referenceDate.getTime());
    const prevStartUtc = fromStoreLocalParts(year, month - 1, 1, 0, 0, 0, 0, timezone);
    const elapsedMs = endUtc.getTime() - startUtc.getTime();
    const prevEndUtc = new Date(Math.min(startUtc.getTime(), prevStartUtc.getTime() + elapsedMs));
    return { startUtc, endUtc, prevStartUtc, prevEndUtc };
  }

  const startUtc = fromStoreLocalParts(year, 0, 1, 0, 0, 0, 0, timezone);
  const endUtc = new Date(referenceDate.getTime());
  const prevStartUtc = fromStoreLocalParts(year - 1, 0, 1, 0, 0, 0, 0, timezone);
  const elapsedMs = endUtc.getTime() - startUtc.getTime();
  const prevEndUtc = new Date(Math.min(startUtc.getTime(), prevStartUtc.getTime() + elapsedMs));
  return { startUtc, endUtc, prevStartUtc, prevEndUtc };
}

module.exports = {
  TIMEZONE_OFFSETS_MINUTES,
  getOffsetMinutes,
  toStoreLocalDate,
  formatStoreDateKey,
  toStoreHourBucket,
  getPeriodRanges
};
