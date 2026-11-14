const express = require('express');
const bcrypt = require('bcrypt');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { validate } = require('../../middleware/validate');
const { computeSubscriptionState } = require('../../middleware/subscription');
const {
  sanitizeUser,
  sanitizeDevice,
  recordAuditLog,
  issueOtp,
  verifyAndConsumeOtp,
  setPasswordAndPinData
} = require('../auth/auth.service');

function createAccountRouter({ prisma, cfg, mailer, clock = () => new Date(), authMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/me',
    asyncHandler(async (req, res) => {
      const subscription = await prisma.subscription.findUnique({ where: { storeId: req.auth.storeId } });
      res.status(200).json({
        user: sanitizeUser(req.currentUser),
        store: {
          id: req.currentStore.id,
          name: req.currentStore.name,
          status: req.currentStore.status,
          deletionRequestedAt: req.currentStore.deletionRequestedAt || null,
          deletionScheduledAt: req.currentStore.deletionScheduledAt || null
        },
        device: sanitizeDevice(req.currentDevice),
        subscription: computeSubscriptionState(subscription, clock())
      });
    })
  );

  router.patch(
    '/me',
    validate(
      z.object({
        name: z.string().trim().min(1).max(120).optional(),
        avatarUrl: z.string().trim().max(500).nullable().optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const updated = await prisma.user.update({
        where: { id: req.auth.userId },
        data: {
          ...(req.body.name !== undefined ? { name: req.body.name } : {}),
          ...(req.body.avatarUrl !== undefined ? { avatarUrl: req.body.avatarUrl } : {})
        }
      });
      res.status(200).json({ user: sanitizeUser(updated) });
    })
  );

  router.post(
    '/set-password',
    validate(
      z.object({
        currentPassword: z.string().min(1).optional(),
        newPassword: z.string().min(8).max(128)
      })
    ),
    asyncHandler(async (req, res) => {
      if (req.currentUser.passwordHash) {
        if (!req.body.currentPassword) {
          throw new AppError(401, 'CURRENT_PASSWORD_REQUIRED', 'Kata sandi saat ini wajib diisi.');
        }
        const ok = await bcrypt.compare(req.body.currentPassword, req.currentUser.passwordHash);
        if (!ok) {
          throw new AppError(401, 'INVALID_CREDENTIALS', 'Kata sandi saat ini salah.');
        }
      }

      const cred = await setPasswordAndPinData({ password: req.body.newPassword, rounds: cfg.bcryptRounds });
      const updated = await prisma.user.update({ where: { id: req.auth.userId }, data: cred });
      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'PASSWORD_UPDATED',
        entityType: 'user',
        entityId: req.auth.userId,
        now: clock()
      });
      res.status(200).json({ ok: true, user: sanitizeUser(updated) });
    })
  );

  router.post(
    '/change-password/request-otp',
    asyncHandler(async (req, res) => {
      await issueOtp(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        email: req.currentUser.email,
        purpose: 'change_password',
        name: req.currentUser.name,
        cfg,
        mailer,
        now: clock()
      });
      res.status(200).json({ sent: true });
    })
  );

  router.post(
    '/change-password/confirm',
    validate(
      z.object({
        otp: z.string().trim().length(6),
        newPassword: z.string().min(8).max(128)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const cred = await setPasswordAndPinData({ password: req.body.newPassword, rounds: cfg.bcryptRounds });
      const updated = await prisma.$transaction(async (tx) => {
        await verifyAndConsumeOtp(tx, {
          email: req.currentUser.email,
          purpose: 'change_password',
          code: req.body.otp,
          cfg,
          now
        });
        const user = await tx.user.update({
          where: { id: req.auth.userId },
          data: cred
        });
        await tx.device.updateMany({
          where: {
            storeId: req.auth.storeId,
            userId: req.auth.userId,
            id: { not: req.auth.deviceId },
            revokedAt: null
          },
          data: { refreshTokenHash: null }
        });
        return user;
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'PASSWORD_CHANGED',
        entityType: 'user',
        entityId: req.auth.userId,
        now
      });
      res.status(200).json({ ok: true, user: sanitizeUser(updated) });
    })
  );

  router.post(
    '/change-pin',
    validate(z.object({ pin: z.string().regex(/^\d{4,6}$/) })),
    asyncHandler(async (req, res) => {
      const cred = await setPasswordAndPinData({ pin: req.body.pin, rounds: cfg.bcryptRounds });
      const updated = await prisma.user.update({ where: { id: req.auth.userId }, data: cred });
      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'PIN_UPDATED',
        entityType: 'user',
        entityId: req.auth.userId,
        now: clock()
      });
      res.status(200).json({ ok: true, user: sanitizeUser(updated) });
    })
  );

  router.post(
    '/change-email/request-otp',
    validate(z.object({ newEmail: z.string().trim().email() })),
    asyncHandler(async (req, res) => {
      const now = clock();
      const newEmail = req.body.newEmail.toLowerCase();
      if (newEmail === req.currentUser.email.toLowerCase()) {
        throw new AppError(400, 'SAME_EMAIL', 'Email baru sama dengan email saat ini.');
      }

      const existing = await prisma.user.findUnique({ where: { email: newEmail } });
      if (existing) {
        throw new AppError(409, 'EMAIL_EXISTS', 'Email baru sudah dipakai akun lain.');
      }

      await issueOtp(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        email: req.currentUser.email,
        purpose: 'change_email_old',
        name: req.currentUser.name,
        cfg,
        mailer,
        now
      });
      await issueOtp(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        email: newEmail,
        purpose: 'change_email_new',
        name: req.currentUser.name,
        cfg,
        mailer,
        now
      });

      res.status(200).json({ sent: true });
    })
  );

  router.post(
    '/change-email/confirm',
    validate(
      z.object({
        newEmail: z.string().trim().email(),
        oldEmailOtp: z.string().trim().length(6),
        newEmailOtp: z.string().trim().length(6)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const newEmail = req.body.newEmail.toLowerCase();
      const existing = await prisma.user.findUnique({ where: { email: newEmail } });
      if (existing && existing.id !== req.auth.userId) {
        throw new AppError(409, 'EMAIL_EXISTS', 'Email baru sudah dipakai akun lain.');
      }

      const updated = await prisma.$transaction(async (tx) => {
        await verifyAndConsumeOtp(tx, {
          email: req.currentUser.email,
          purpose: 'change_email_old',
          code: req.body.oldEmailOtp,
          cfg,
          now
        });
        await verifyAndConsumeOtp(tx, {
          email: newEmail,
          purpose: 'change_email_new',
          code: req.body.newEmailOtp,
          cfg,
          now
        });
        return tx.user.update({
          where: { id: req.auth.userId },
          data: { email: newEmail, emailVerifiedAt: now }
        });
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'EMAIL_CHANGED',
        entityType: 'user',
        entityId: req.auth.userId,
        details: { oldEmail: req.currentUser.email, newEmail },
        now
      });

      res.status(200).json({ user: sanitizeUser(updated) });
    })
  );

  return router;
}

module.exports = { createAccountRouter };
