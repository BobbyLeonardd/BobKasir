const express = require('express');
const bcrypt = require('bcrypt');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { hashSha256, signRefreshToken, verifyRefreshToken, signApprovalToken } = require('../../lib/crypto');
const { createRateLimiter } = require('../../lib/rateLimit');
const { validate } = require('../../middleware/validate');
const {
  sanitizeUser,
  recordAuditLog,
  issueOtp,
  verifyAndConsumeOtp,
  registerOrUpdateDevice,
  grantTrialOrLocked,
  ensureStoreDefaults,
  buildSessionResponse,
  setPasswordAndPinData
} = require('./auth.service');

const PUBLIC_OTP_PURPOSES = ['register', 'reset_password'];

const deviceFields = {
  deviceName: z.string().trim().min(1).max(120),
  deviceFingerprint: z.string().trim().min(1).max(200),
  fcmToken: z.string().trim().optional().nullable()
};

function createAuthRouter({ prisma, cfg, mailer, googleVerifier, clock = () => new Date(), authMiddleware }) {
  const router = express.Router();
  const nowMs = () => clock().getTime();
  const authLimiter = createRateLimiter({ windowMs: 15 * 60 * 1000, max: 30 });
  const pinLimiter = createRateLimiter({ windowMs: 5 * 60 * 1000, max: 20 });
  const limitByEmailOrIp = authLimiter.middleware(
    (req) => `${req.ip}:${req.path}:${String((req.body && req.body.email) || '').toLowerCase()}`,
    nowMs
  );
  const limitPin = pinLimiter.middleware(
    (req) => `${(req.auth && req.auth.deviceId) || req.ip}:${req.path}`,
    nowMs
  );

  router.post(
    '/register',
    validate(
      z.object({
        name: z.string().trim().min(1).max(120),
        email: z.string().trim().email(),
        password: z.string().min(8).max(128),
        storeName: z.string().trim().min(1).max(120),
        ...deviceFields
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      const existing = await prisma.user.findUnique({ where: { email } });

      if (existing && existing.status !== 'pending_verification') {
        throw new AppError(409, 'EMAIL_EXISTS', 'Email sudah terdaftar.');
      }

      const passwordHash = await bcrypt.hash(req.body.password, cfg.bcryptRounds);
      let user = existing;
      let storeId = existing ? existing.storeId : null;

      if (existing) {
        user = await prisma.user.update({
          where: { id: existing.id },
          data: { name: req.body.name, passwordHash }
        });
        await prisma.store.update({
          where: { id: storeId },
          data: { name: req.body.storeName }
        });
      } else {
        const created = await prisma.$transaction(async (tx) => {
          const store = await tx.store.create({
            data: { name: req.body.storeName, status: 'active' }
          });
          await ensureStoreDefaults(tx, { storeId: store.id, storeName: store.name });
          const owner = await tx.user.create({
            data: {
              storeId: store.id,
              name: req.body.name,
              email,
              passwordHash,
              role: 'owner',
              status: 'pending_verification'
            }
          });
          return { store, owner };
        });
        user = created.owner;
        storeId = created.store.id;
      }

      await issueOtp(prisma, {
        storeId,
        userId: user.id,
        email,
        purpose: 'register',
        name: req.body.name,
        cfg,
        mailer,
        now
      });

      res.status(201).json({ email, verificationRequired: true });
    })
  );

  router.post(
    '/verify-register-otp',
    validate(
      z.object({
        email: z.string().trim().email(),
        otp: z.string().trim().length(6),
        ...deviceFields
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      await verifyAndConsumeOtp(prisma, { email, purpose: 'register', code: req.body.otp, cfg, now });

      const user = await prisma.user.findUnique({ where: { email } });
      if (!user) {
        throw new AppError(404, 'USER_NOT_FOUND', 'Akun tidak ditemukan.');
      }

      const updatedUser = await prisma.user.update({
        where: { id: user.id },
        data: { status: 'active', emailVerifiedAt: user.emailVerifiedAt || now }
      });

      const store = await prisma.store.findUnique({ where: { id: updatedUser.storeId } });
      await ensureStoreDefaults(prisma, { storeId: store.id, storeName: store.name });

      const existingSub = await prisma.subscription.findUnique({ where: { storeId: store.id } });
      if (!existingSub) {
        await grantTrialOrLocked(prisma, {
          storeId: store.id,
          email,
          deviceFingerprint: req.body.deviceFingerprint,
          now
        });
      }

      const { device, refreshToken } = await registerOrUpdateDevice(prisma, {
        storeId: store.id,
        userId: updatedUser.id,
        deviceName: req.body.deviceName,
        deviceFingerprint: req.body.deviceFingerprint,
        fcmToken: req.body.fcmToken,
        cfg,
        now
      });

      await recordAuditLog(prisma, {
        storeId: store.id,
        userId: updatedUser.id,
        deviceId: device.id,
        action: 'REGISTER_VERIFIED',
        entityType: 'user',
        entityId: updatedUser.id,
        now
      });

      const session = await buildSessionResponse(prisma, {
        store,
        user: updatedUser,
        device,
        refreshToken,
        cfg,
        now
      });
      res.status(200).json(session);
    })
  );

  router.post(
    '/resend-otp',
    limitByEmailOrIp,
    validate(
      z.object({
        email: z.string().trim().email(),
        purpose: z.enum(PUBLIC_OTP_PURPOSES)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      const user = await prisma.user.findUnique({ where: { email } });

      const eligible =
        user &&
        ((req.body.purpose === 'register' && user.status === 'pending_verification') ||
          (req.body.purpose === 'reset_password' && user.status === 'active'));
      if (!eligible) {
        return res.status(200).json({ sent: true });
      }

      await issueOtp(prisma, {
        storeId: user.storeId,
        userId: user.id,
        email,
        purpose: req.body.purpose,
        name: user.name,
        cfg,
        mailer,
        now
      });
      return res.status(200).json({ sent: true });
    })
  );

  router.post(
    '/login',
    limitByEmailOrIp,
    validate(
      z.object({
        email: z.string().trim().email(),
        password: z.string().min(1),
        ...deviceFields
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      const user = await prisma.user.findUnique({ where: { email } });

      if (!user || !user.passwordHash) {
        throw new AppError(401, 'INVALID_CREDENTIALS', 'Email atau kata sandi salah.');
      }
      const ok = await bcrypt.compare(req.body.password, user.passwordHash);
      if (!ok) {
        throw new AppError(401, 'INVALID_CREDENTIALS', 'Email atau kata sandi salah.');
      }
      if (user.status === 'pending_verification') {
        throw new AppError(403, 'EMAIL_NOT_VERIFIED', 'Verifikasi email dengan OTP sebelum masuk.');
      }
      if (user.status !== 'active') {
        throw new AppError(403, 'ACCOUNT_INACTIVE', 'Akun tidak aktif atau akses telah dicabut.');
      }

      const store = await prisma.store.findUnique({ where: { id: user.storeId } });
      if (!store || store.status === 'deleted') {
        throw new AppError(403, 'STORE_DELETED', 'Toko sudah tidak tersedia.');
      }

      const existingSub = await prisma.subscription.findUnique({ where: { storeId: store.id } });
      if (!existingSub) {
        await grantTrialOrLocked(prisma, {
          storeId: store.id,
          email,
          deviceFingerprint: req.body.deviceFingerprint,
          now
        });
      }

      const { device, refreshToken } = await registerOrUpdateDevice(prisma, {
        storeId: store.id,
        userId: user.id,
        deviceName: req.body.deviceName,
        deviceFingerprint: req.body.deviceFingerprint,
        fcmToken: req.body.fcmToken,
        cfg,
        now
      });

      await recordAuditLog(prisma, {
        storeId: store.id,
        userId: user.id,
        deviceId: device.id,
        action: 'LOGIN_PASSWORD',
        entityType: 'device',
        entityId: device.id,
        now
      });

      const session = await buildSessionResponse(prisma, { store, user, device, refreshToken, cfg, now });
      res.status(200).json(session);
    })
  );

  router.post(
    '/google',
    validate(
      z.object({
        idToken: z.string().min(1),
        storeName: z.string().trim().min(1).max(120).optional(),
        ...deviceFields
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      let gUser;
      try {
        gUser = await googleVerifier.verifyIdToken(req.body.idToken);
      } catch (err) {
        if (err && err.status) throw err;
        throw new AppError(401, 'INVALID_GOOGLE_TOKEN', 'Token Google tidak valid atau kedaluwarsa.');
      }
      if (!gUser.email || !gUser.emailVerified) {
        throw new AppError(403, 'GOOGLE_EMAIL_UNVERIFIED', 'Email akun Google belum terverifikasi.');
      }

      const email = gUser.email.toLowerCase();
      let user =
        (gUser.sub ? await prisma.user.findFirst({ where: { googleSub: gUser.sub } }) : null) ||
        (await prisma.user.findUnique({ where: { email } }));

      let isNewStore = false;
      let store;

      if (user) {
        if (user.status === 'revoked' || user.status === 'suspended') {
          throw new AppError(403, 'ACCOUNT_INACTIVE', 'Akun tidak aktif atau akses telah dicabut.');
        }
        store = await prisma.store.findUnique({ where: { id: user.storeId } });
        if (!store || store.status === 'deleted') {
          throw new AppError(403, 'STORE_DELETED', 'Toko sudah tidak tersedia.');
        }

        const activateStatus = user.status === 'invited' || user.status === 'pending_verification';
        user = await prisma.user.update({
          where: { id: user.id },
          data: {
            googleSub: gUser.sub,
            status: activateStatus ? 'active' : user.status,
            // Clear any pre-registered attacker password when an unverified account activates via Google.
            ...(activateStatus ? { passwordHash: null } : {}),
            emailVerifiedAt: user.emailVerifiedAt || now,
            avatarUrl: user.avatarUrl || gUser.picture || null
          }
        });
        if (activateStatus) {
          await prisma.otpCode.updateMany({
            where: { email, purpose: { in: ['register', 'invite'] }, consumedAt: null },
            data: { consumedAt: now }
          });
        }
      } else {
        isNewStore = true;
        const storeName = req.body.storeName || `Toko ${gUser.name || email.split('@')[0]}`;
        const created = await prisma.$transaction(async (tx) => {
          const newStore = await tx.store.create({ data: { name: storeName, status: 'active' } });
          await ensureStoreDefaults(tx, { storeId: newStore.id, storeName: newStore.name });
          const owner = await tx.user.create({
            data: {
              storeId: newStore.id,
              name: gUser.name || email.split('@')[0],
              email,
              googleSub: gUser.sub,
              avatarUrl: gUser.picture || null,
              role: 'owner',
              status: 'active',
              emailVerifiedAt: now
            }
          });
          return { newStore, owner };
        });
        store = created.newStore;
        user = created.owner;
      }

      const existingSub = await prisma.subscription.findUnique({ where: { storeId: store.id } });
      if (!existingSub) {
        await grantTrialOrLocked(prisma, {
          storeId: store.id,
          email,
          deviceFingerprint: req.body.deviceFingerprint,
          now
        });
      }

      const { device, refreshToken } = await registerOrUpdateDevice(prisma, {
        storeId: store.id,
        userId: user.id,
        deviceName: req.body.deviceName,
        deviceFingerprint: req.body.deviceFingerprint,
        fcmToken: req.body.fcmToken,
        cfg,
        now
      });

      await recordAuditLog(prisma, {
        storeId: store.id,
        userId: user.id,
        deviceId: device.id,
        action: 'LOGIN_GOOGLE',
        entityType: 'device',
        entityId: device.id,
        now
      });

      const session = await buildSessionResponse(prisma, { store, user, device, refreshToken, cfg, now });
      res.status(200).json({ isNewStore, ...session });
    })
  );

  router.post(
    '/accept-invite',
    validate(
      z.object({
        email: z.string().trim().email(),
        otp: z.string().trim().length(6),
        password: z.string().min(8).max(128).optional(),
        pin: z.string().regex(/^\d{4,6}$/),
        ...deviceFields
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      await verifyAndConsumeOtp(prisma, { email, purpose: 'invite', code: req.body.otp, cfg, now });

      const user = await prisma.user.findUnique({ where: { email } });
      if (!user || user.status !== 'invited') {
        throw new AppError(404, 'INVITE_NOT_FOUND', 'Undangan staf tidak ditemukan atau sudah dipakai.');
      }

      const store = await prisma.store.findUnique({ where: { id: user.storeId } });
      if (!store || store.status === 'deleted') {
        throw new AppError(403, 'STORE_DELETED', 'Toko sudah tidak tersedia.');
      }

      const credData = await setPasswordAndPinData({
        password: req.body.password,
        pin: req.body.pin,
        rounds: cfg.bcryptRounds
      });

      const updatedUser = await prisma.user.update({
        where: { id: user.id },
        data: { ...credData, status: 'active', emailVerifiedAt: now }
      });

      const { device, refreshToken } = await registerOrUpdateDevice(prisma, {
        storeId: store.id,
        userId: updatedUser.id,
        deviceName: req.body.deviceName,
        deviceFingerprint: req.body.deviceFingerprint,
        fcmToken: req.body.fcmToken,
        cfg,
        now
      });

      await recordAuditLog(prisma, {
        storeId: store.id,
        userId: updatedUser.id,
        deviceId: device.id,
        action: 'INVITE_ACCEPTED',
        entityType: 'user',
        entityId: updatedUser.id,
        now
      });

      const session = await buildSessionResponse(prisma, {
        store,
        user: updatedUser,
        device,
        refreshToken,
        cfg,
        now
      });
      res.status(200).json(session);
    })
  );

  router.post(
    '/forgot-password',
    limitByEmailOrIp,
    validate(z.object({ email: z.string().trim().email() })),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      const user = await prisma.user.findUnique({ where: { email } });
      if (user && user.status === 'active') {
        await issueOtp(prisma, {
          storeId: user.storeId,
          userId: user.id,
          email,
          purpose: 'reset_password',
          name: user.name,
          cfg,
          mailer,
          now
        });
      }
      res.status(200).json({ sent: true });
    })
  );

  router.post(
    '/reset-password',
    limitByEmailOrIp,
    validate(
      z.object({
        email: z.string().trim().email(),
        otp: z.string().trim().length(6),
        newPassword: z.string().min(8).max(128)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      await verifyAndConsumeOtp(prisma, { email, purpose: 'reset_password', code: req.body.otp, cfg, now });

      const user = await prisma.user.findUnique({ where: { email } });
      if (!user) {
        throw new AppError(404, 'USER_NOT_FOUND', 'Akun tidak ditemukan.');
      }

      const passwordHash = await bcrypt.hash(req.body.newPassword, cfg.bcryptRounds);
      await prisma.user.update({ where: { id: user.id }, data: { passwordHash } });
      await prisma.device.updateMany({ where: { userId: user.id }, data: { refreshTokenHash: null } });

      await recordAuditLog(prisma, {
        storeId: user.storeId,
        userId: user.id,
        action: 'PASSWORD_RESET',
        entityType: 'user',
        entityId: user.id,
        now
      });
      res.status(200).json({ ok: true });
    })
  );

  router.post(
    '/refresh',
    validate(z.object({ refreshToken: z.string().min(1) })),
    asyncHandler(async (req, res) => {
      const now = clock();
      let payload;
      try {
        payload = verifyRefreshToken(req.body.refreshToken, cfg);
      } catch {
        throw new AppError(401, 'INVALID_REFRESH_TOKEN', 'Refresh token tidak valid.');
      }

      const device = await prisma.device.findUnique({ where: { id: payload.deviceId } });
      if (!device || device.revokedAt || device.refreshTokenHash !== hashSha256(req.body.refreshToken)) {
        throw new AppError(401, 'INVALID_REFRESH_TOKEN', 'Sesi perangkat telah berakhir.');
      }

      const user = await prisma.user.findUnique({ where: { id: payload.userId } });
      if (!user || user.storeId !== device.storeId || user.status !== 'active') {
        throw new AppError(401, 'ACCOUNT_INACTIVE', 'Akun tidak aktif.');
      }

      const store = await prisma.store.findUnique({ where: { id: user.storeId } });
      if (!store || store.status === 'deleted') {
        throw new AppError(401, 'STORE_UNAVAILABLE', 'Toko tidak ditemukan.');
      }

      const newRefreshToken = signRefreshToken({ userId: user.id, storeId: store.id, deviceId: device.id }, cfg);
      const updatedDevice = await prisma.device.update({
        where: { id: device.id },
        data: { refreshTokenHash: hashSha256(newRefreshToken), lastSeenAt: now }
      });

      const session = await buildSessionResponse(prisma, {
        store,
        user,
        device: updatedDevice,
        refreshToken: newRefreshToken,
        cfg,
        now
      });
      res.status(200).json(session);
    })
  );

  router.post(
    '/logout',
    authMiddleware,
    asyncHandler(async (req, res) => {
      await prisma.device.update({
        where: { id: req.auth.deviceId },
        data: { refreshTokenHash: null }
      });
      res.status(200).json({ ok: true });
    })
  );

  router.post(
    '/switch-pin',
    authMiddleware,
    limitPin,
    validate(
      z.object({
        targetUserId: z.string().min(1),
        pin: z.string().regex(/^\d{4,6}$/)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const targetUser = await prisma.user.findFirst({
        where: { id: req.body.targetUserId, storeId: req.auth.storeId, status: 'active' }
      });
      if (!targetUser || !targetUser.pinHash) {
        throw new AppError(401, 'INVALID_PIN', 'PIN kasir tidak valid.');
      }

      const ok = await bcrypt.compare(req.body.pin, targetUser.pinHash);
      if (!ok) {
        throw new AppError(401, 'INVALID_PIN', 'PIN kasir salah.');
      }

      const newRefreshToken = signRefreshToken(
        { userId: targetUser.id, storeId: req.auth.storeId, deviceId: req.auth.deviceId },
        cfg
      );
      // Update userId in-place so shared-tablet deviceCode remains unchanged across shift switches.
      const updatedDevice = await prisma.device.update({
        where: { id: req.auth.deviceId },
        data: {
          userId: targetUser.id,
          refreshTokenHash: hashSha256(newRefreshToken),
          lastSeenAt: now
        }
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: targetUser.id,
        deviceId: updatedDevice.id,
        action: 'SWITCH_PIN',
        entityType: 'device',
        entityId: updatedDevice.id,
        details: { fromUserId: req.auth.userId, toUserId: targetUser.id },
        now
      });

      const session = await buildSessionResponse(prisma, {
        store: req.currentStore,
        user: targetUser,
        device: updatedDevice,
        refreshToken: newRefreshToken,
        cfg,
        now
      });
      res.status(200).json(session);
    })
  );

  router.post(
    '/verify-supervisor-pin',
    authMiddleware,
    limitPin,
    validate(
      z.object({
        pin: z.string().regex(/^\d{4,6}$/),
        action: z.string().trim().min(1).max(80)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const supervisors = await prisma.user.findMany({
        where: {
          storeId: req.auth.storeId,
          status: 'active',
          role: { in: ['owner', 'manager'] }
        }
      });

      let matched = null;
      for (const sup of supervisors) {
        if (sup.pinHash && (await bcrypt.compare(req.body.pin, sup.pinHash))) {
          matched = sup;
          break;
        }
      }

      if (!matched) {
        throw new AppError(403, 'SUPERVISOR_PIN_REQUIRED', 'PIN Owner atau Manager tidak valid.');
      }

      const approvalToken = signApprovalToken(
        {
          storeId: req.auth.storeId,
          approverId: matched.id,
          approverRole: matched.role,
          action: req.body.action
        },
        cfg
      );

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: matched.id,
        deviceId: req.auth.deviceId,
        action: 'SUPERVISOR_PIN_VERIFIED',
        entityType: 'store',
        entityId: req.auth.storeId,
        details: { requestedBy: req.auth.userId, action: req.body.action },
        now
      });

      res.status(200).json({ approvalToken, approver: sanitizeUser(matched) });
    })
  );

  router.get(
    '/offline-pin-directory',
    authMiddleware,
    asyncHandler(async (req, res) => {
      const users = await prisma.user.findMany({
        where: { storeId: req.auth.storeId, status: 'active' }
      });
      res.status(200).json({
        users: users
          .filter((u) => Boolean(u.pinOfflineVerifier))
          .map((u) => ({
            userId: u.id,
            name: u.name,
            role: u.role,
            verifier: u.pinOfflineVerifier
          }))
      });
    })
  );

  return router;
}

module.exports = { createAuthRouter };
