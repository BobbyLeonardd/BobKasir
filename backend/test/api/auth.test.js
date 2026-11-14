const test = require('node:test');
const assert = require('node:assert/strict');

const { createTestContext } = require('../helpers/testApp');

test('owner email registration enforces OTP rules, activates 7-day trial, and blocks duplicate trial', async () => {
  const ctx = await createTestContext();
  try {
    const regRes = await ctx.request('POST', '/api/auth/register', {
      body: {
        name: 'Budi Pemilik',
        email: 'budi@warung.id',
        password: 'password123',
        storeName: 'Warung Budi',
        deviceName: 'HP Kasir 1',
        deviceFingerprint: 'dev-fp-1'
      }
    });
    assert.equal(regRes.status, 201);
    assert.equal(ctx.mailer.sent.length, 1);
    const otp1 = ctx.mailer.sent[0].meta.code;

    // Login before verification fails
    const earlyLogin = await ctx.request('POST', '/api/auth/login', {
      body: {
        email: 'budi@warung.id',
        password: 'password123',
        deviceName: 'HP Kasir 1',
        deviceFingerprint: 'dev-fp-1'
      }
    });
    assert.equal(earlyLogin.status, 403);

    // Resend within 60s fails with cooldown
    const fastResend = await ctx.request('POST', '/api/auth/resend-otp', {
      body: { email: 'budi@warung.id', purpose: 'register' }
    });
    assert.equal(fastResend.status, 429);

    // Advance 61s -> resend works and issues new OTP
    ctx.advanceMs(61 * 1000);
    const resendOk = await ctx.request('POST', '/api/auth/resend-otp', {
      body: { email: 'budi@warung.id', purpose: 'register' }
    });
    assert.equal(resendOk.status, 200);
    const otp2 = ctx.mailer.sent[1].meta.code;
    assert.notEqual(otp1, undefined);

    // 5 wrong attempts invalidate OTP
    for (let i = 0; i < 5; i += 1) {
      const wrongRes = await ctx.request('POST', '/api/auth/verify-register-otp', {
        body: {
          email: 'budi@warung.id',
          otp: '000000',
          deviceName: 'HP Kasir 1',
          deviceFingerprint: 'dev-fp-1'
        }
      });
      assert.equal(wrongRes.status, 400);
    }

    // Even valid otp2 is now invalidated after 5 failures
    const exhaustedRes = await ctx.request('POST', '/api/auth/verify-register-otp', {
      body: {
        email: 'budi@warung.id',
        otp: otp2,
        deviceName: 'HP Kasir 1',
        deviceFingerprint: 'dev-fp-1'
      }
    });
    assert.equal(exhaustedRes.status, 400);

    // Request fresh OTP after 61s and verify successfully
    ctx.advanceMs(61 * 1000);
    await ctx.request('POST', '/api/auth/resend-otp', {
      body: { email: 'budi@warung.id', purpose: 'register' }
    });
    const otp3 = ctx.mailer.sent[2].meta.code;

    const verifyRes = await ctx.request('POST', '/api/auth/verify-register-otp', {
      body: {
        email: 'budi@warung.id',
        otp: otp3,
        deviceName: 'HP Kasir 1',
        deviceFingerprint: 'dev-fp-1'
      }
    });
    assert.equal(verifyRes.status, 200);
    assert.ok(verifyRes.json.accessToken);
    assert.ok(verifyRes.json.refreshToken);
    assert.ok(verifyRes.json.subscriptionToken);
    assert.equal(verifyRes.json.subscription.status, 'trial');

    // Direct email+password login works without OTP
    const loginRes = await ctx.request('POST', '/api/auth/login', {
      body: {
        email: 'budi@warung.id',
        password: 'password123',
        deviceName: 'HP Kasir 1',
        deviceFingerprint: 'dev-fp-1'
      }
    });
    assert.equal(loginRes.status, 200);
    assert.ok(loginRes.json.accessToken);

    // Second account on same deviceFingerprint starts immediately locked (no extra trial or 2-day grace)
    const reg2 = await ctx.request('POST', '/api/auth/register', {
      body: {
        name: 'Budi Kedua',
        email: 'budi2@warung.id',
        password: 'password123',
        storeName: 'Warung Kedua',
        deviceName: 'HP Kasir 1',
        deviceFingerprint: 'dev-fp-1'
      }
    });
    assert.equal(reg2.status, 201);
    const otpSecond = ctx.mailer.sent.at(-1).meta.code;
    const verify2 = await ctx.request('POST', '/api/auth/verify-register-otp', {
      body: {
        email: 'budi2@warung.id',
        otp: otpSecond,
        deviceName: 'HP Kasir 1',
        deviceFingerprint: 'dev-fp-1'
      }
    });
    assert.equal(verify2.status, 200);
    assert.equal(verify2.json.subscription.status, 'locked');
    assert.equal(verify2.json.subscription.isLocked, true);
  } finally {
    await ctx.close();
  }
});

test('Google sign-in, staff invite/accept, PIN switch, supervisor PIN, dual-OTP change email, and device revocation', async () => {
  const ctx = await createTestContext();
  try {
    ctx.googleTokens.set('google-owner-tok', {
      sub: 'g-sub-owner',
      email: 'sari@kopi.id',
      emailVerified: true,
      name: 'Sari Owner'
    });

    const gOwner = await ctx.request('POST', '/api/auth/google', {
      body: {
        idToken: 'google-owner-tok',
        storeName: 'Kopi Sari',
        deviceName: 'Tablet Kasir',
        deviceFingerprint: 'tab-fp-1'
      }
    });
    assert.equal(gOwner.status, 200);
    assert.equal(gOwner.json.isNewStore, true);
    assert.equal(gOwner.json.user.role, 'owner');
    const ownerToken = gOwner.json.accessToken;

    // Google owner can set password so email+password login works too
    const setPwd = await ctx.request('POST', '/api/account/set-password', {
      token: ownerToken,
      body: { newPassword: 'ownerpass99' }
    });
    assert.equal(setPwd.status, 200);

    // Owner sets own PIN for supervisor verification
    const setOwnerPin = await ctx.request('POST', '/api/account/change-pin', {
      token: ownerToken,
      body: { pin: '9988' }
    });
    assert.equal(setOwnerPin.status, 200);

    // Owner invites Kasir
    const inviteRes = await ctx.request('POST', '/api/staff', {
      token: ownerToken,
      body: { name: 'Linda Kasir', email: 'linda@kopi.id', role: 'kasir' }
    });
    assert.equal(inviteRes.status, 201);
    const inviteOtp = ctx.mailer.sent.at(-1).meta.code;

    // Linda accepts invite on shared tablet
    const acceptRes = await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'linda@kopi.id',
        otp: inviteOtp,
        password: 'lindapass1',
        pin: '1234',
        deviceName: 'Tablet Kasir',
        deviceFingerprint: 'tab-fp-1'
      }
    });
    assert.equal(acceptRes.status, 200);
    assert.equal(acceptRes.json.user.role, 'kasir');
    assert.equal(acceptRes.json.user.storeId, gOwner.json.user.storeId);
    const lindaToken = acceptRes.json.accessToken;
    const lindaRefresh = acceptRes.json.refreshToken;

    // Invited Manager can also login directly via Google once email matches
    await ctx.request('POST', '/api/staff', {
      token: ownerToken,
      body: { name: 'Raka Manager', email: 'raka@kopi.id', role: 'manager' }
    });
    ctx.googleTokens.set('google-mgr-tok', {
      sub: 'g-sub-mgr',
      email: 'raka@kopi.id',
      emailVerified: true,
      name: 'Raka Manager'
    });
    const gMgr = await ctx.request('POST', '/api/auth/google', {
      body: {
        idToken: 'google-mgr-tok',
        deviceName: 'HP Manager',
        deviceFingerprint: 'mgr-fp-1'
      }
    });
    assert.equal(gMgr.status, 200);
    assert.equal(gMgr.json.user.role, 'manager');
    assert.equal(gMgr.json.user.storeId, gOwner.json.user.storeId);

    // Switch cashier via PIN on same device
    const badSwitch = await ctx.request('POST', '/api/auth/switch-pin', {
      token: ownerToken,
      body: { targetUserId: acceptRes.json.user.id, pin: '0000' }
    });
    assert.equal(badSwitch.status, 401);

    const okSwitch = await ctx.request('POST', '/api/auth/switch-pin', {
      token: ownerToken,
      body: { targetUserId: acceptRes.json.user.id, pin: '1234' }
    });
    assert.equal(okSwitch.status, 200);
    assert.equal(okSwitch.json.user.id, acceptRes.json.user.id);
    assert.equal(okSwitch.json.device.deviceCode, gOwner.json.device.deviceCode);

    // Supervisor PIN verification rejects cashier PIN and accepts owner PIN
    const supFail = await ctx.request('POST', '/api/auth/verify-supervisor-pin', {
      token: okSwitch.json.accessToken,
      body: { pin: '1234', action: 'open_bill_void' }
    });
    assert.equal(supFail.status, 403);

    const supOk = await ctx.request('POST', '/api/auth/verify-supervisor-pin', {
      token: okSwitch.json.accessToken,
      body: { pin: '9988', action: 'open_bill_void' }
    });
    assert.equal(supOk.status, 200);
    assert.ok(supOk.json.approvalToken);

    // Change email requires dual OTP (old + new) and rejects duplicate email
    const dupEmail = await ctx.request('POST', '/api/account/change-email/request-otp', {
      token: lindaToken,
      body: { newEmail: 'sari@kopi.id' }
    });
    assert.equal(dupEmail.status, 409);

    const mailCountBefore = ctx.mailer.sent.length;
    const chgReq = await ctx.request('POST', '/api/account/change-email/request-otp', {
      token: lindaToken,
      body: { newEmail: 'linda.baru@kopi.id' }
    });
    assert.equal(chgReq.status, 200);
    const oldOtp = ctx.mailer.sent[mailCountBefore].meta.code;
    const newOtp = ctx.mailer.sent[mailCountBefore + 1].meta.code;

    const chgConfirm = await ctx.request('POST', '/api/account/change-email/confirm', {
      token: lindaToken,
      body: { newEmail: 'linda.baru@kopi.id', oldEmailOtp: oldOtp, newEmailOtp: newOtp }
    });
    assert.equal(chgConfirm.status, 200);
    assert.equal(chgConfirm.json.user.email, 'linda.baru@kopi.id');
    assert.equal(chgConfirm.json.user.storeId, gOwner.json.user.storeId);

    // Refresh token rotation and device revocation
    const refRes = await ctx.request('POST', '/api/auth/refresh', {
      body: { refreshToken: lindaRefresh }
    });
    assert.equal(refRes.status, 200);
    assert.ok(refRes.json.accessToken);

    // Owner revokes manager device -> manager access immediately fails
    const delDev = await ctx.request('DELETE', `/api/devices/${gMgr.json.device.id}`, {
      token: ownerToken
    });
    assert.equal(delDev.status, 200);

    const mgrMeAfterRevoke = await ctx.request('GET', '/api/account/me', {
      token: gMgr.json.accessToken
    });
    assert.equal(mgrMeAfterRevoke.status, 401);
  } finally {
    await ctx.close();
  }
});

test('auth hardening: google activation clears pre-register password, public resend-otp restriction, change-password OTP, and owner-only staff endpoints', async () => {
  const ctx = await createTestContext();
  try {
    // Unverified register followed by Google sign-in clears unverified passwordHash
    await ctx.request('POST', '/api/auth/register', {
      body: {
        name: 'Pre Register',
        email: 'victim@kopi.id',
        password: 'attacker-password-123',
        storeName: 'Kopi Victim',
        deviceName: 'Attacker Device',
        deviceFingerprint: 'att-fp-1'
      }
    });

    ctx.googleTokens.set('google-tok-victim', {
      sub: 'victim-sub',
      email: 'victim@kopi.id',
      emailVerified: true,
      name: 'Korban Asli',
      picture: null
    });

    const googleRes = await ctx.request('POST', '/api/auth/google', {
      body: {
        idToken: 'google-tok-victim',
        storeName: 'Kopi Asli',
        deviceName: 'Tab Korban',
        deviceFingerprint: 'vic-fp-1'
      }
    });
    assert.equal(googleRes.status, 200);
    const victimToken = googleRes.json.accessToken;

    const attackerLogin = await ctx.request('POST', '/api/auth/login', {
      body: {
        email: 'victim@kopi.id',
        password: 'attacker-password-123',
        deviceName: 'Attacker Device',
        deviceFingerprint: 'att-fp-2'
      }
    });
    assert.equal(attackerLogin.status, 401);

    // resend-otp rejects non-public purposes (400) and hides nonexistent accounts on public purposes (200)
    const mailsBefore = ctx.mailer.sent.length;
    const resendInvite = await ctx.request('POST', '/api/auth/resend-otp', {
      body: { email: 'victim@kopi.id', purpose: 'invite' }
    });
    assert.equal(resendInvite.status, 400);
    const resendUnknown = await ctx.request('POST', '/api/auth/resend-otp', {
      body: { email: 'tidakada@kopi.id', purpose: 'reset_password' }
    });
    assert.equal(resendUnknown.status, 200);
    assert.equal(resendUnknown.json.sent, true);
    assert.equal(ctx.mailer.sent.length, mailsBefore);

    // Owner changes password via OTP and revokes secondary device refresh token
    const dev2 = await ctx.request('POST', '/api/auth/google', {
      body: {
        idToken: 'google-tok-victim',
        deviceName: 'Tab Kedua',
        deviceFingerprint: 'vic-fp-2'
      }
    });
    const dev2Refresh = dev2.json.refreshToken;

    const reqPassOtp = await ctx.request('POST', '/api/account/change-password/request-otp', { token: victimToken });
    assert.equal(reqPassOtp.status, 200);
    const passOtp = ctx.mailer.sent.at(-1).meta.code;
    const confirmPass = await ctx.request('POST', '/api/account/change-password/confirm', {
      token: victimToken,
      body: { otp: passOtp, newPassword: 'new-strong-password' }
    });
    assert.equal(confirmPass.status, 200);

    const dev2RefreshRetry = await ctx.request('POST', '/api/auth/refresh', {
      body: { refreshToken: dev2Refresh }
    });
    assert.equal(dev2RefreshRetry.status, 401);

    // Owner invites manager; manager is blocked from /api/staff; owner can resend-invite and reset-pin
    const invMgr = await ctx.request('POST', '/api/staff', {
      token: victimToken,
      body: { name: 'Mgr Satu', email: 'mgr1@kopi.id', role: 'manager' }
    });
    assert.equal(invMgr.status, 201);
    const mgrId = invMgr.json.staff.id;

    ctx.advanceMs(61 * 1000);
    const resendStaffInv = await ctx.request('POST', `/api/staff/${mgrId}/resend-invite`, { token: victimToken });
    assert.equal(resendStaffInv.status, 200);
    const mgrOtp = ctx.mailer.sent.at(-1).meta.code;

    const mgrAcc = await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'mgr1@kopi.id',
        otp: mgrOtp,
        password: 'mgrpassword1',
        pin: '2233',
        deviceName: 'HP Mgr',
        deviceFingerprint: 'mgr-fp-9'
      }
    });
    const mgrStaffDeny = await ctx.request('GET', '/api/staff', { token: mgrAcc.json.accessToken });
    assert.equal(mgrStaffDeny.status, 403);

    const resetPinRes = await ctx.request('POST', `/api/staff/${mgrId}/reset-pin`, {
      token: victimToken,
      body: { pin: '5566' }
    });
    assert.equal(resetPinRes.status, 200);
  } finally {
    await ctx.close();
  }
});
