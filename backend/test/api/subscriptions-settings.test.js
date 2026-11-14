const crypto = require('node:crypto');
const test = require('node:test');
const assert = require('node:assert/strict');

const { createTestContext } = require('../helpers/testApp');
const { verifySubscriptionToken } = require('../../src/lib/crypto');
const { buildSnapSymmetricSignature, formatSnapTimestamp } = require('../../src/adapters/doku');
const { DAY_MS } = require('../../src/middleware/subscription');

async function createVerifiedOwner(ctx, { email = 'owner@warung.id', fp = 'owner-fp-1', storeName = 'Warung Maju' } = {}) {
  await ctx.request('POST', '/api/auth/register', {
    body: {
      name: 'Owner Test',
      email,
      password: 'password123',
      storeName,
      deviceName: 'Tab Utama',
      deviceFingerprint: fp
    }
  });
  const otp = ctx.mailer.sent.at(-1).meta.code;
  const verify = await ctx.request('POST', '/api/auth/verify-register-otp', {
    body: {
      email,
      otp,
      deviceName: 'Tab Utama',
      deviceFingerprint: fp
    }
  });
  return verify.json;
}

test('subscription checkout, DOKU SNAP webhook idempotency, grace/locked enforcement, and backup', async () => {
  const ctx = await createTestContext({
    env: {
      DOKU_SECRET_KEY: 'test-doku-secret-key',
      DOKU_CLIENT_ID: '',
      DOKU_MERCHANT_ID: ''
    }
  });
  try {
    const session = await createVerifiedOwner(ctx);
    const ownerToken = session.accessToken;

    const currentRes = await ctx.request('GET', '/api/subscriptions/current', { token: ownerToken });
    assert.equal(currentRes.status, 200);
    assert.equal(currentRes.json.subscription.status, 'trial');
    assert.equal(currentRes.json.subscription.daysRemaining, 7);
    const decodedSub = verifySubscriptionToken(currentRes.json.subscriptionToken, ctx.cfg);
    assert.equal(decodedSub.maxOfflineDays, 3);
    assert.equal(decodedSub.storeId, session.store.id);

    // Checkout weekly plan (Rp 45.000)
    const checkout = await ctx.request('POST', '/api/subscriptions/checkout', {
      token: ownerToken,
      body: { plan: 'weekly' }
    });
    assert.equal(checkout.status, 201);
    assert.equal(checkout.json.payment.amount, 45000);
    assert.ok(checkout.json.payment.invoiceNumber);
    assert.ok(checkout.json.payment.qrisString);

    const webhookBody = JSON.stringify({
      originalPartnerReferenceNo: checkout.json.payment.invoiceNumber,
      originalReferenceNo: 'DOKU-REF-100',
      latestTransactionStatus: '00',
      transactionStatusDesc: 'Success',
      amount: { value: '45000.00', currency: 'IDR' }
    });
    const ts = formatSnapTimestamp(ctx.clock());

    // Tampered webhook signature rejected
    const badHook = await ctx.request('POST', '/api/webhooks/doku', {
      body: webhookBody,
      headers: {
        'X-TIMESTAMP': ts,
        'X-SIGNATURE': 'wrong-signature'
      }
    });
    assert.equal(badHook.status, 401);

    // Valid SNAP webhook signature activates paid period
    const validSig = buildSnapSymmetricSignature({
      method: 'POST',
      endpointPath: '/api/webhooks/doku',
      accessToken: '',
      bodyString: webhookBody,
      timestamp: ts,
      secretKey: 'test-doku-secret-key'
    });
    const okHook = await ctx.request('POST', '/api/webhooks/doku', {
      body: webhookBody,
      headers: {
        'X-TIMESTAMP': ts,
        'X-SIGNATURE': validSig
      }
    });
    assert.equal(okHook.status, 200);

    const afterPaid = await ctx.request('GET', '/api/subscriptions/current', { token: ownerToken });
    assert.equal(afterPaid.json.subscription.status, 'active');
    assert.equal(afterPaid.json.subscription.plan, 'weekly');
    const paidExpiresMs = new Date(afterPaid.json.subscription.expiresAt).getTime();
    // Paid from trial: stacks +7 days onto current expiry (~14 days total)
    assert.ok(paidExpiresMs - ctx.clock().getTime() >= 13 * DAY_MS);

    // Re-delivering the same webhook is idempotent and does not double-extend expiry
    const dupHook = await ctx.request('POST', '/api/webhooks/doku', {
      body: webhookBody,
      headers: {
        'X-TIMESTAMP': ts,
        'X-SIGNATURE': validSig
      }
    });
    assert.equal(dupHook.status, 200);
    const afterDup = await ctx.request('GET', '/api/subscriptions/current', { token: ownerToken });
    assert.equal(new Date(afterDup.json.subscription.expiresAt).getTime(), paidExpiresMs);

    // Advance past expiresAt into 2-day grace -> writes still allowed
    ctx.setNow(new Date(paidExpiresMs + 12 * 60 * 60 * 1000));
    const graceState = await ctx.request('GET', '/api/subscriptions/current', { token: ownerToken });
    assert.equal(graceState.json.subscription.status, 'grace');
    assert.equal(graceState.json.subscription.isGrace, true);
    const rejectForeignTz = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { timezone: 'Asia/Tokyo' }
    });
    assert.equal(rejectForeignTz.status, 400);

    const patchWita = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { timezone: 'Asia/Makassar' }
    });
    assert.equal(patchWita.status, 200);
    assert.equal(patchWita.json.settings.timezone, 'Asia/Makassar');

    const patchWit = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { timezone: 'Asia/Jayapura' }
    });
    assert.equal(patchWit.status, 200);
    assert.equal(patchWit.json.settings.timezone, 'Asia/Jayapura');

    const patchWib = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { timezone: 'Asia/Jakarta' }
    });
    assert.equal(patchWib.status, 200);

    // Advance past grace (+3 days after expiresAt) -> locked
    ctx.setNow(new Date(paidExpiresMs + 3 * DAY_MS));
    const lockedPatch = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { timezone: 'Asia/Jakarta' }
    });
    assert.equal(lockedPatch.status, 402);

    // Locked mode still allows read-only settings, backup export, and monthly checkout
    const readLocked = await ctx.request('GET', '/api/settings', { token: ownerToken });
    assert.equal(readLocked.status, 200);
    const backupLocked = await ctx.request('GET', '/api/store/backup', { token: ownerToken });
    assert.equal(backupLocked.status, 200);
    assert.equal(backupLocked.json.store.id, session.store.id);

    const monthlyCheckout = await ctx.request('POST', '/api/subscriptions/checkout', {
      token: ownerToken,
      body: { plan: 'monthly' }
    });
    assert.equal(monthlyCheckout.status, 201);
    assert.equal(monthlyCheckout.json.payment.amount, 150000);
  } finally {
    await ctx.close();
  }
});

test('settings, receipt customization, image uploads, audit logs, and 14-day store deletion request/cancel', async () => {
  const ctx = await createTestContext();
  try {
    const session = await createVerifiedOwner(ctx, { email: 'sari@cafe.id', fp: 'cafe-fp-1', storeName: 'Cafe Sari' });
    const ownerToken = session.accessToken;

    // Invite kasir to verify RBAC blocks kasir from modifying settings
    await ctx.request('POST', '/api/staff', {
      token: ownerToken,
      body: { name: 'Kasir Uji', email: 'kasir@cafe.id', role: 'kasir' }
    });
    const invOtp = ctx.mailer.sent.at(-1).meta.code;
    const acc = await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'kasir@cafe.id',
        otp: invOtp,
        password: 'kasirpass1',
        pin: '1122',
        deviceName: 'HP Kasir',
        deviceFingerprint: 'cafe-fp-2'
      }
    });
    const kasirToken = acc.json.accessToken;

    const kasirDeny = await ctx.request('PATCH', '/api/settings', {
      token: kasirToken,
      body: { enableTablesOrderType: false }
    });
    assert.equal(kasirDeny.status, 403);

    const patchSettings = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: {
        enableTablesOrderType: false,
        enableKitchenReceipt: false,
        enableReservations: false,
        taxEnabled: true,
        taxRate: 11,
        taxInclusive: true,
        roundingUnit: 500
      }
    });
    assert.equal(patchSettings.status, 200);
    assert.equal(patchSettings.json.settings.enableTablesOrderType, false);
    assert.equal(patchSettings.json.settings.taxInclusive, true);
    assert.equal(patchSettings.json.settings.roundingUnit, 500);

    // Upload image via multipart form-data and fetch it from /uploads/...
    const form = new FormData();
    form.append('folder', 'qris');
    form.append('file', new Blob([Buffer.from('fake-png-bytes')], { type: 'image/png' }), 'qris.png');
    const uploadRes = await ctx.request('POST', '/api/uploads', {
      token: ownerToken,
      body: form
    });
    assert.equal(uploadRes.status, 201);
    assert.ok(uploadRes.json.url.includes('/uploads/qris/'));

    const qrisPatch = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { storeQrisImageUrl: uploadRes.json.url }
    });
    assert.equal(qrisPatch.status, 200);
    assert.equal(qrisPatch.json.settings.storeQrisImageUrl, uploadRes.json.url);

    // Update receipt settings; watermark poweredBy stays active and locked
    const patchReceipt = await ctx.request('PATCH', '/api/receipt-settings', {
      token: ownerToken,
      body: {
        headerStoreName: 'Cafe Sari Pusat',
        footerText: 'Terima kasih banyak!',
        showTaxDetail: true
      }
    });
    assert.equal(patchReceipt.status, 200);
    assert.equal(patchReceipt.json.receiptSettings.headerStoreName, 'Cafe Sari Pusat');
    assert.equal(patchReceipt.json.receiptSettings.showPoweredBy, true);
    assert.equal(patchReceipt.json.receiptSettings.poweredByText, 'Dibuat dengan BobKasir');

    const auditRes = await ctx.request('GET', '/api/audit-logs', { token: ownerToken });
    assert.equal(auditRes.status, 200);
    assert.ok(auditRes.json.logs.length >= 2);

    // Request 14-day store deletion via OTP + storeName confirmation then cancel within grace window
    const otpReq = await ctx.request('POST', '/api/store/delete-request/otp', { token: ownerToken });
    assert.equal(otpReq.status, 200);
    const delOtp = ctx.mailer.sent.at(-1).meta.code;

    const wrongNameDel = await ctx.request('POST', '/api/store/delete-request', {
      token: ownerToken,
      body: { otp: delOtp, storeName: 'Salah Nama' }
    });
    assert.equal(wrongNameDel.status, 400);

    const delReq = await ctx.request('POST', '/api/store/delete-request', {
      token: ownerToken,
      body: { otp: delOtp, storeName: 'Cafe Sari' }
    });
    assert.equal(delReq.status, 200);
    assert.equal(delReq.json.store.status, 'pending_deletion');

    // Writes blocked during pending deletion
    const blockedDuringDel = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { enableTablesOrderType: true }
    });
    assert.equal(blockedDuringDel.status, 403);

    const cancelDel = await ctx.request('POST', '/api/store/cancel-delete', { token: ownerToken });
    assert.equal(cancelDel.status, 200);
    assert.equal(cancelDel.json.store.status, 'active');

    const okAfterCancel = await ctx.request('PATCH', '/api/settings', {
      token: ownerToken,
      body: { enableTablesOrderType: true }
    });
    assert.equal(okAfterCancel.status, 200);

    // Uploaded QRIS asset is served over /uploads
    const uploadedPath = new URL(uploadRes.json.url).pathname;
    const imgFetch = await ctx.request('GET', uploadedPath);
    assert.equal(imgFetch.status, 200);
    assert.equal(imgFetch.text, 'fake-png-bytes');

    // Re-request deletion, advance past 14d grace, purge store while keeping trial_claims intact
    ctx.advanceMs(61 * 1000);
    await ctx.request('POST', '/api/store/delete-request/otp', { token: ownerToken });
    const delOtp2 = ctx.mailer.sent.at(-1).meta.code;
    await ctx.request('POST', '/api/store/delete-request', {
      token: ownerToken,
      body: { otp: delOtp2, storeName: 'Cafe Sari' }
    });
    ctx.advanceMs(14 * DAY_MS + 1000);
    const { purgeExpiredStores } = require('../../src/modules/settings/settings.routes');
    const purgedCount = await purgeExpiredStores({ prisma: ctx.prisma, now: ctx.clock() });
    assert.equal(purgedCount, 1);

    const claims = await ctx.prisma.trialClaim.findMany({});
    assert.equal(claims.length, 1);

    // Re-registering deleted email receives zero trial and starts locked
    await ctx.request('POST', '/api/auth/register', {
      body: {
        name: 'Sari Lagi',
        email: 'sari@cafe.id',
        password: 'password123',
        storeName: 'Cafe Baru',
        deviceName: 'HP Baru',
        deviceFingerprint: 'cafe-fp-new'
      }
    });
    const reRegOtp = ctx.mailer.sent.at(-1).meta.code;
    const reVerify = await ctx.request('POST', '/api/auth/verify-register-otp', {
      body: {
        email: 'sari@cafe.id',
        otp: reRegOtp,
        deviceName: 'HP Baru',
        deviceFingerprint: 'cafe-fp-new'
      }
    });
    assert.equal(reVerify.status, 200);
    assert.equal(reVerify.json.subscription.isLocked, true);
  } finally {
    await ctx.close();
  }
});

test('owner-only backup/payments RBAC and DOKU amount mismatch protection', async () => {
  const ctx = await createTestContext();
  try {
    const owner = await createVerifiedOwner(ctx, { email: 'own-rbac@cafe.id', fp: 'rbac-fp-1', storeName: 'Kopi RBAC' });
    const ownerToken = owner.accessToken;

    await ctx.request('POST', '/api/staff', {
      token: ownerToken,
      body: { name: 'Manager RBAC', email: 'mgr-rbac@cafe.id', role: 'manager' }
    });
    const invOtp = ctx.mailer.sent.at(-1).meta.code;
    const mgrAcc = await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'mgr-rbac@cafe.id',
        otp: invOtp,
        password: 'password123',
        pin: '4321',
        deviceName: 'HP Mgr',
        deviceFingerprint: 'rbac-fp-2'
      }
    });
    const mgrToken = mgrAcc.json.accessToken;

    const mgrBackupDeny = await ctx.request('GET', '/api/store/backup', { token: mgrToken });
    assert.equal(mgrBackupDeny.status, 403);
    const mgrPaymentsDeny = await ctx.request('GET', '/api/subscriptions/payments', { token: mgrToken });
    assert.equal(mgrPaymentsDeny.status, 403);

    const checkout = await ctx.request('POST', '/api/subscriptions/checkout', {
      token: ownerToken,
      body: { plan: 'weekly' }
    });
    assert.equal(checkout.status, 201);

    const mismatchHook = await ctx.request('POST', '/api/webhooks/doku', {
      body: {
        originalPartnerReferenceNo: checkout.json.payment.invoiceNumber,
        latestTransactionStatus: '00',
        amount: { value: '100.00', currency: 'IDR' }
      }
    });
    assert.equal(mismatchHook.status, 400);
  } finally {
    await ctx.close();
  }
});
