const test = require('node:test');
const assert = require('node:assert/strict');

const { AppError } = require('../../src/lib/errors');
const { parseRupiah, roundDecimalQty, calculateBillTotals } = require('../../src/lib/money');
const {
  generateOtpCode,
  hashOtp,
  createOfflinePinVerifier,
  verifyOfflinePinVerifier,
  signAccessToken,
  verifyAccessToken,
  signSubscriptionToken,
  verifySubscriptionToken,
  signApprovalToken,
  verifyApprovalToken
} = require('../../src/lib/crypto');
const { getOffsetMinutes, getPeriodRanges, toStoreHourBucket, formatStoreDateKey } = require('../../src/lib/timezone');
const { loadEnv } = require('../../src/config/env');

test('parseRupiah parses formatted Indonesian currency strings and rejects invalid values', () => {
  assert.equal(parseRupiah('Rp50.000'), 50000);
  assert.equal(parseRupiah('Rp 150.000'), 150000);
  assert.equal(parseRupiah('50.000'), 50000);
  assert.equal(parseRupiah('50000'), 50000);
  assert.equal(parseRupiah(0), 0);
  assert.throws(() => parseRupiah(''), AppError);
  assert.throws(() => parseRupiah('-100'), AppError);
  assert.throws(() => parseRupiah('abc'), AppError);
});

test('roundDecimalQty supports dot and comma decimals without float drift', () => {
  assert.equal(roundDecimalQty('1,5'), 1.5);
  assert.equal(roundDecimalQty(0.1 + 0.2), 0.3);
  assert.equal(roundDecimalQty(1.2345), 1.235);
});

test('calculateBillTotals computes exclusive tax, service before tax, rounding, and HPP', () => {
  const result = calculateBillTotals(
    {
      items: [
        {
          qty: 2,
          unitPrice: 20000,
          unitCostPrice: 12000,
          options: [{ extraPrice: 5000, extraCostPrice: 2000 }],
          discountType: 'nominal',
          discountValue: 2000
        }
      ],
      discountType: 'percent',
      discountValue: 10,
      dpDeduction: 10000
    },
    {
      taxEnabled: true,
      taxRate: 11,
      taxInclusive: false,
      serviceEnabled: true,
      serviceRate: 5,
      roundingUnit: 500
    }
  );

  // (2 * (20000 + 5000)) - 2000 = 48000; 10% bill discount = 4800 -> afterDiscount = 43200
  // service 5% of 43200 = 2160; tax 11% of (43200 + 2160) = 4990 (4989.6)
  // preRound = 50350 -> rounded to 500 = 50500 (+150)
  assert.equal(result.subtotal, 48000);
  assert.equal(result.discountAmount, 4800);
  assert.equal(result.serviceAmount, 2160);
  assert.equal(result.taxAmount, 4990);
  assert.equal(result.roundingAmount, 150);
  assert.equal(result.totalAmount, 50500);
  assert.equal(result.amountDue, 40500);
  assert.equal(result.netSales, 43200);
  assert.equal(result.totalCostAmount, 28000);
});

test('calculateBillTotals extracts tax when taxInclusive is true and strips tax from netSales', () => {
  const result = calculateBillTotals(
    {
      items: [{ qty: 1, unitPrice: 111000, unitCostPrice: 50000, options: [] }],
      dpDeduction: 0
    },
    {
      taxEnabled: true,
      taxRate: 11,
      taxInclusive: true,
      serviceEnabled: false,
      serviceRate: 0,
      roundingUnit: 0
    }
  );

  assert.equal(result.subtotal, 111000);
  assert.equal(result.taxAmount, 11000);
  assert.equal(result.totalAmount, 111000);
  assert.equal(result.netSales, 100000);
});

test('crypto helpers handle OTP, offline PIN verifier, JWT, approval, and Ed25519 subscription tokens', () => {
  const cfg = loadEnv({ NODE_ENV: 'test' });
  const otp = generateOtpCode();
  assert.match(otp, /^\d{6}$/);
  assert.notEqual(hashOtp(otp, cfg.otpSecret), otp);
  assert.equal(hashOtp(otp, cfg.otpSecret), hashOtp(otp, cfg.otpSecret));

  const verifier = createOfflinePinVerifier('123456');
  assert.equal(verifyOfflinePinVerifier('123456', verifier), true);
  assert.equal(verifyOfflinePinVerifier('654321', verifier), false);

  const access = signAccessToken({ userId: 'u1', storeId: 's1', role: 'owner', deviceId: 'd1' }, cfg);
  assert.equal(verifyAccessToken(access, cfg).storeId, 's1');

  const approval = signApprovalToken({ storeId: 's1', supervisorId: 'm1', action: 'open_bill_void' }, cfg);
  assert.equal(verifyApprovalToken(approval, cfg).supervisorId, 'm1');

  const subToken = signSubscriptionToken(
    { storeId: 's1', plan: 'trial', status: 'trial', expiresAt: '2026-11-21T00:00:00.000Z' },
    cfg
  );
  const decodedSub = verifySubscriptionToken(subToken, cfg);
  assert.equal(decodedSub.storeId, 's1');
  const tampered = subToken.slice(0, -4) + 'AAAA';
  assert.throws(() => verifySubscriptionToken(tampered, cfg));
});

test('timezone helpers support WIB, WITA, and WIT with WIB as default', () => {
  const ref = new Date('2026-11-14T06:30:15.000Z'); // 13:30:15 WIB on 2026-11-14
  const ranges = getPeriodRanges('daily', ref);
  assert.equal(ranges.startUtc.toISOString(), '2026-11-13T17:00:00.000Z');
  assert.equal(ranges.endUtc.toISOString(), '2026-11-14T06:30:15.000Z');
  assert.equal(ranges.prevStartUtc.toISOString(), '2026-11-12T17:00:00.000Z');
  assert.equal(ranges.prevEndUtc.toISOString(), '2026-11-13T06:30:15.000Z');
  assert.equal(getOffsetMinutes('Asia/Jakarta'), 420);
  assert.equal(getOffsetMinutes('Asia/Makassar'), 480);
  assert.equal(getOffsetMinutes('Asia/Jayapura'), 540);
  assert.equal(toStoreHourBucket(ref, 'Asia/Jakarta'), 13);
  assert.equal(toStoreHourBucket(ref, 'Asia/Makassar'), 14);
  assert.equal(toStoreHourBucket(ref, 'Asia/Jayapura'), 15);
  assert.equal(formatStoreDateKey(ref), '2026-11-14');
});
