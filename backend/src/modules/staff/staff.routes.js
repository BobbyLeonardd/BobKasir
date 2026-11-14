const express = require('express');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { validate } = require('../../middleware/validate');
const { requireRole } = require('../../middleware/rbac');
const { sanitizeUser, sanitizeDevice, recordAuditLog, issueOtp, setPasswordAndPinData } = require('../auth/auth.service');

function createStaffRouter({ prisma, cfg, mailer, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware, requireRole('owner'));

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const users = await prisma.user.findMany({
        where: { storeId: req.auth.storeId },
        orderBy: { createdAt: 'asc' }
      });
      res.status(200).json({ staff: users.map(sanitizeUser) });
    })
  );

  router.post(
    '/',
    writableMiddleware,
    validate(
      z.object({
        name: z.string().trim().min(1).max(120),
        email: z.string().trim().email(),
        role: z.enum(['manager', 'kasir'])
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const email = req.body.email.toLowerCase();
      const existing = await prisma.user.findUnique({ where: { email } });
      if (existing) {
        throw new AppError(409, 'EMAIL_EXISTS', 'Email sudah terdaftar.');
      }

      const created = await prisma.user.create({
        data: {
          storeId: req.auth.storeId,
          name: req.body.name,
          email,
          role: req.body.role,
          status: 'invited'
        }
      });

      await issueOtp(prisma, {
        storeId: req.auth.storeId,
        userId: created.id,
        email,
        purpose: 'invite',
        name: created.name,
        cfg,
        mailer,
        now
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STAFF_INVITED',
        entityType: 'user',
        entityId: created.id,
        details: { role: created.role, email },
        now
      });

      res.status(201).json({ staff: sanitizeUser(created) });
    })
  );

  router.patch(
    '/:id',
    writableMiddleware,
    validate(
      z.object({
        name: z.string().trim().min(1).max(120).optional(),
        role: z.enum(['manager', 'kasir']).optional(),
        status: z.enum(['active', 'suspended']).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const target = await prisma.user.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!target) {
        throw new AppError(404, 'STAFF_NOT_FOUND', 'Staf tidak ditemukan.');
      }
      if (target.role === 'owner') {
        throw new AppError(403, 'FORBIDDEN', 'Peran Owner tidak dapat diubah melalui menu staf.');
      }

      const updated = await prisma.user.update({
        where: { id: target.id },
        data: {
          ...(req.body.name !== undefined ? { name: req.body.name } : {}),
          ...(req.body.role !== undefined ? { role: req.body.role } : {}),
          ...(req.body.status !== undefined ? { status: req.body.status } : {})
        }
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STAFF_UPDATED',
        entityType: 'user',
        entityId: updated.id,
        details: req.body,
        now: clock()
      });

      res.status(200).json({ staff: sanitizeUser(updated) });
    })
  );

  router.delete(
    '/:id',
    writableMiddleware,
    asyncHandler(async (req, res) => {
      const now = clock();
      const target = await prisma.user.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!target) {
        throw new AppError(404, 'STAFF_NOT_FOUND', 'Staf tidak ditemukan.');
      }
      if (target.role === 'owner' || target.id === req.auth.userId) {
        throw new AppError(403, 'FORBIDDEN', 'Akun ini tidak dapat dicabut dari sini.');
      }

      const updated = await prisma.user.update({
        where: { id: target.id },
        data: { status: 'revoked' }
      });

      const userDevices = await prisma.device.findMany({
        where: { storeId: req.auth.storeId, userId: target.id, revokedAt: null }
      });
      await prisma.device.updateMany({
        where: { storeId: req.auth.storeId, userId: target.id, revokedAt: null },
        data: { revokedAt: now, refreshTokenHash: null }
      });

      if (io) {
        for (const dev of userDevices) {
          io.to(`device:${dev.id}`).emit('device:revoked', { deviceId: dev.id });
        }
      }

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STAFF_REVOKED',
        entityType: 'user',
        entityId: target.id,
        now
      });

      res.status(200).json({ staff: sanitizeUser(updated) });
    })
  );

  router.post(
    '/:id/resend-invite',
    writableMiddleware,
    asyncHandler(async (req, res) => {
      const now = clock();
      const target = await prisma.user.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!target) {
        throw new AppError(404, 'STAFF_NOT_FOUND', 'Staf tidak ditemukan.');
      }
      if (target.status !== 'invited') {
        throw new AppError(400, 'INVALID_STAFF_STATUS', 'Undangan hanya dapat dikirim ulang untuk staf berstatus invited.');
      }

      await issueOtp(prisma, {
        storeId: req.auth.storeId,
        userId: target.id,
        email: target.email,
        purpose: 'invite',
        name: target.name,
        cfg,
        mailer,
        now
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STAFF_INVITE_RESENT',
        entityType: 'user',
        entityId: target.id,
        now
      });

      res.status(200).json({ sent: true });
    })
  );

  router.post(
    '/:id/reset-pin',
    writableMiddleware,
    validate(z.object({ pin: z.string().regex(/^\d{4,6}$/) })),
    asyncHandler(async (req, res) => {
      const now = clock();
      const target = await prisma.user.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!target) {
        throw new AppError(404, 'STAFF_NOT_FOUND', 'Staf tidak ditemukan.');
      }
      if (target.role === 'owner' && target.id !== req.auth.userId) {
        throw new AppError(403, 'FORBIDDEN', 'PIN Owner tidak dapat direset oleh akun lain.');
      }

      const cred = await setPasswordAndPinData({ pin: req.body.pin, rounds: cfg.bcryptRounds });
      const updated = await prisma.user.update({ where: { id: target.id }, data: cred });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STAFF_PIN_RESET',
        entityType: 'user',
        entityId: target.id,
        now
      });

      res.status(200).json({ ok: true, staff: sanitizeUser(updated) });
    })
  );

  return router;
}

function createDevicesRouter({ prisma, io, clock = () => new Date(), authMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const devices = await prisma.device.findMany({
        where: { storeId: req.auth.storeId },
        orderBy: { createdAt: 'asc' }
      });
      let visibleDevices = devices;
      if (req.auth.role === 'kasir') {
        visibleDevices = devices.filter((d) => d.userId === req.auth.userId);
      } else if (req.auth.role === 'manager') {
        const users = await prisma.user.findMany({ where: { storeId: req.auth.storeId } });
        const roleByUserId = new Map(users.map((u) => [u.id, u.role]));
        visibleDevices = devices.filter((d) => roleByUserId.get(d.userId) !== 'owner');
      }
      res.status(200).json({ devices: visibleDevices.map(sanitizeDevice) });
    })
  );

  router.delete(
    '/:id',
    asyncHandler(async (req, res) => {
      const now = clock();
      const device = await prisma.device.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!device) {
        throw new AppError(404, 'DEVICE_NOT_FOUND', 'Perangkat tidak ditemukan.');
      }
      if (req.auth.role === 'kasir' && device.userId !== req.auth.userId) {
        throw new AppError(403, 'FORBIDDEN', 'Kasir hanya dapat mencabut perangkat miliknya sendiri.');
      }
      if (req.auth.role === 'manager') {
        const targetUser = await prisma.user.findUnique({ where: { id: device.userId } });
        if (targetUser && targetUser.role === 'owner') {
          throw new AppError(403, 'FORBIDDEN', 'Manager tidak dapat mencabut perangkat Owner.');
        }
      }

      const updated = await prisma.device.update({
        where: { id: device.id },
        data: { revokedAt: now, refreshTokenHash: null }
      });

      if (io) {
        io.to(`device:${device.id}`).emit('device:revoked', { deviceId: device.id });
        io.to(`store:${req.auth.storeId}`).emit('device:revoked', { deviceId: device.id });
      }

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'DEVICE_REVOKED',
        entityType: 'device',
        entityId: device.id,
        now
      });

      res.status(200).json({ device: sanitizeDevice(updated) });
    })
  );

  return router;
}

module.exports = { createStaffRouter, createDevicesRouter };
