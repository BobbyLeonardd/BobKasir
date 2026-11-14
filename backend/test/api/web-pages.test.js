const test = require('node:test');
const assert = require('node:assert/strict');

const { createTestContext } = require('../helpers/testApp');

test('public /privacy, /terms, and /delete-account pages follow Tema 3, support email fallback, and 2-step deletion flow', async () => {
  const ctx = await createTestContext();
  try {
    // Default placeholder when SUPPORT_EMAIL env is unset
    const privacyRes = await ctx.request('GET', '/privacy');
    assert.equal(privacyRes.status, 200);
    assert.ok(privacyRes.headers.get('content-type').includes('text/html'));
    assert.ok(privacyRes.text.includes('lang="id"'));
    assert.ok(privacyRes.text.includes('BobKasir'));
    assert.ok(privacyRes.text.includes('BobbyCompany'));
    assert.ok(privacyRes.text.includes('#F6F1EA'));
    assert.ok(privacyRes.text.includes('#9E3E16'));
    assert.ok(privacyRes.text.includes('[EMAIL KONTAK RESMI BOBBYCOMPANY]'));
    assert.equal(privacyRes.text.includes('\u2014'), false);

    const termsRes = await ctx.request('GET', '/terms');
    assert.equal(termsRes.status, 200);
    assert.ok(termsRes.text.includes('Rp 45.000'));
    assert.ok(termsRes.text.includes('Rp 150.000'));
    assert.ok(termsRes.text.includes('14 hari'));
    assert.equal(termsRes.text.includes('\u2014'), false);

    const delPage = await ctx.request('GET', '/delete-account');
    assert.equal(delPage.status, 200);
    assert.ok(delPage.text.includes('/delete-account/request-otp'));
    assert.equal(delPage.text.includes('\u2014'), false);

    // Seed verified owner store to exercise 2-step web deletion flow
    await ctx.request('POST', '/api/auth/register', {
      body: {
        name: 'Owner Web Delete',
        email: 'hapus@warung.id',
        password: 'password123',
        storeName: 'Warung Hapus',
        deviceName: 'Tab 1',
        deviceFingerprint: 'del-fp-1'
      }
    });
    const regOtp = ctx.mailer.sent.at(-1).meta.code;
    const ownerSession = (
      await ctx.request('POST', '/api/auth/verify-register-otp', {
        body: {
          email: 'hapus@warung.id',
          otp: regOtp,
          deviceName: 'Tab 1',
          deviceFingerprint: 'del-fp-1'
        }
      })
    ).json;

    // Step 1: request deletion OTP via web form
    const step1 = await fetch(`${ctx.baseUrl}/delete-account/request-otp`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ email: 'hapus@warung.id' }).toString()
    });
    assert.equal(step1.status, 200);
    const step1Html = await step1.text();
    assert.ok(step1Html.includes('hapus@warung.id'));
    assert.ok(step1Html.includes('name="storeName"'));
    assert.ok(step1Html.includes('/delete-account/confirm'));
    const delOtp = ctx.mailer.sent.at(-1).meta.code;

    // Step 2: wrong OTP fails cleanly with 400 HTML
    const badConfirm = await fetch(`${ctx.baseUrl}/delete-account/confirm`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ email: 'hapus@warung.id', storeName: 'Warung Hapus', otp: '000000' }).toString()
    });
    assert.equal(badConfirm.status, 400);

    // Step 2b: wrong storeName rejected cleanly with 400 HTML
    const wrongStoreConfirm = await fetch(`${ctx.baseUrl}/delete-account/confirm`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ email: 'hapus@warung.id', storeName: 'Warung Lain', otp: delOtp }).toString()
    });
    assert.equal(wrongStoreConfirm.status, 400);

    ctx.advanceMs(61 * 1000);
    await fetch(`${ctx.baseUrl}/delete-account/request-otp`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ email: 'hapus@warung.id' }).toString()
    });
    const delOtp2 = ctx.mailer.sent.at(-1).meta.code;

    // Step 2: valid OTP + storeName marks store as pending_deletion (14-day schedule)
    const okConfirm = await fetch(`${ctx.baseUrl}/delete-account/confirm`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ email: 'hapus@warung.id', storeName: 'Warung Hapus', otp: delOtp2 }).toString()
    });
    assert.equal(okConfirm.status, 200);
    const okHtml = await okConfirm.text();
    assert.ok(okHtml.includes('14 hari'));
    assert.ok(okHtml.includes('WIB'));

    const storeAfter = await ctx.prisma.store.findUnique({ where: { id: ownerSession.store.id } });
    assert.equal(storeAfter.status, 'pending_deletion');
    assert.ok(storeAfter.deletionScheduledAt);
  } finally {
    await ctx.close();
  }
});

test('public pages display configured SUPPORT_EMAIL when provided', async () => {
  const ctx = await createTestContext({
    env: { SUPPORT_EMAIL: 'cs@bobbycompany.id' }
  });
  try {
    const res = await ctx.request('GET', '/privacy');
    assert.equal(res.status, 200);
    assert.ok(res.text.includes('cs@bobbycompany.id'));
    assert.equal(res.text.includes('[EMAIL KONTAK RESMI BOBBYCOMPANY]'), false);
  } finally {
    await ctx.close();
  }
});
