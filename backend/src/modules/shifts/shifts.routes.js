const express = require('express');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { appendSyncChange } = require('../../lib/syncAppend');
const { validate } = require('../../middleware/validate');
const { requireRole } = require('../../middleware/rbac');
const { recordAuditLog } = require('../auth/auth.service');
const { computeShiftExpectedCash, notifyStoreSupervisors } = require('../orders/orders.service');

function createShiftsRouter({ prisma, fcm, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    requireRole('owner', 'manager'),
    asyncHandler(async (req, res) => {
      const limit = Math.min(100, Math.max(1, Number(req.query.limit || 30)));
      const offset = Math.max(0, Number(req.query.offset || 0));
      const includeMovements = req.query.includeMovements === 'true';
      const where = {
        storeId: req.auth.storeId,
        ...(req.query.status ? { status: String(req.query.status) } : {}),
        ...(req.query.deviceId ? { deviceId: String(req.query.deviceId) } : {})
      };
      const include = {
        user: { select: { id: true, name: true, role: true } },
        device: { select: { id: true, deviceName: true, deviceCode: true } },
        ...(includeMovements ? { cashMovements: { orderBy: { createdAt: 'asc' } } } : {})
      };
      const shifts = await prisma.shift.findMany({
        where,
        include,
        orderBy: { openedAt: 'desc' },
        skip: offset,
        take: limit
      });
      res.status(200).json({ shifts });
    })
  );

  router.get(
    '/active',
    requireRole('owner', 'manager'),
    asyncHandler(async (req, res) => {
      const activeShifts = await prisma.shift.findMany({
        where: { storeId: req.auth.storeId, status: 'open' },
        include: {
          user: { select: { id: true, name: true, role: true } },
          device: { select: { id: true, deviceName: true, deviceCode: true } }
        },
        orderBy: { openedAt: 'desc' }
      });

      const shiftIds = activeShifts.map((s) => s.id);
      const orders = shiftIds.length
        ? await prisma.order.findMany({
            where: { storeId: req.auth.storeId, shiftId: { in: shiftIds } }
          })
        : [];

      const shifts = await Promise.all(
        activeShifts.map(async (shift) => {
          const shiftOrders = orders.filter((o) => o.shiftId === shift.id);
          const summary = await computeShiftExpectedCash(prisma, shift);
          return {
            ...shift,
            txCount: shiftOrders.filter((o) => o.status === 'completed').length,
            openBillsCount: shiftOrders.filter((o) => o.status === 'open' || o.status === 'pending_cancel').length,
            summary
          };
        })
      );

      res.status(200).json({ shifts });
    })
  );

  router.get(
    '/current',
    asyncHandler(async (req, res) => {
      const shift = await prisma.shift.findFirst({
        where: {
          storeId: req.auth.storeId,
          deviceId: req.auth.deviceId,
          status: 'open'
        },
        include: {
          user: { select: { id: true, name: true, role: true } },
          cashMovements: { orderBy: { createdAt: 'asc' } }
        }
      });
      if (!shift) {
        return res.status(200).json({ shift: null, summary: null });
      }
      const summary = await computeShiftExpectedCash(prisma, shift);
      return res.status(200).json({ shift, summary });
    })
  );

  router.post(
    '/open',
    writableMiddleware,
    validate(
      z.object({
        openingCash: z.number().int().min(0),
        notes: z.string().trim().max(300).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const existingOpen = await prisma.shift.findFirst({
        where: {
          storeId: req.auth.storeId,
          deviceId: req.auth.deviceId,
          status: 'open'
        }
      });
      if (existingOpen) {
        throw new AppError(409, 'SHIFT_ALREADY_OPEN', 'Shift kasir masih aktif di perangkat ini.');
      }

      const shift = await prisma.shift.create({
        data: {
          storeId: req.auth.storeId,
          userId: req.auth.userId,
          deviceId: req.auth.deviceId,
          openingCash: req.body.openingCash,
          openedAt: now,
          status: 'open',
          notes: req.body.notes || null
        }
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'shift',
        entityId: shift.id,
        action: 'upsert',
        payload: shift,
        deviceId: req.auth.deviceId,
        now
      });
      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'SHIFT_OPENED',
        entityType: 'shift',
        entityId: shift.id,
        details: { openingCash: shift.openingCash },
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('shift:updated', { shift });
      res.status(201).json({ shift });
    })
  );

  router.post(
    '/:id/cash-movements',
    writableMiddleware,
    validate(
      z.object({
        id: z.string().min(1).optional(),
        type: z.enum(['cash_in', 'cash_out']),
        amount: z.number().int().positive(),
        reason: z.string().trim().min(1).max(200)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const shift = await prisma.shift.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!shift) throw new AppError(404, 'SHIFT_NOT_FOUND', 'Shift tidak ditemukan.');
      if (req.auth.role === 'kasir' && shift.userId !== req.auth.userId && shift.deviceId !== req.auth.deviceId) {
        throw new AppError(403, 'FORBIDDEN', 'Kasir hanya dapat mencatat kas pada shift miliknya.');
      }
      if (shift.status !== 'open') throw new AppError(400, 'SHIFT_CLOSED', 'Shift sudah ditutup.');

      const movement = await prisma.cashMovement.create({
        data: {
          ...(req.body.id ? { id: req.body.id } : {}),
          storeId: req.auth.storeId,
          shiftId: shift.id,
          userId: req.auth.userId,
          type: req.body.type,
          amount: req.body.amount,
          reason: req.body.reason,
          createdAt: now
        }
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'cash_movement',
        entityId: movement.id,
        action: 'upsert',
        payload: movement,
        deviceId: req.auth.deviceId,
        now
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'CASH_MOVEMENT_RECORDED',
        entityType: 'cash_movement',
        entityId: movement.id,
        details: { shiftId: shift.id, type: req.body.type, amount: req.body.amount, reason: req.body.reason },
        now
      });
      res.status(201).json({ movement });
    })
  );

  router.post(
    '/:id/drawer-open',
    writableMiddleware,
    validate(
      z.object({
        reason: z.string().trim().min(1).max(200)
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const shift = await prisma.shift.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!shift) throw new AppError(404, 'SHIFT_NOT_FOUND', 'Shift tidak ditemukan.');
      if (req.auth.role === 'kasir' && shift.userId !== req.auth.userId && shift.deviceId !== req.auth.deviceId) {
        throw new AppError(403, 'FORBIDDEN', 'Kasir hanya dapat membuka laci pada shift miliknya.');
      }
      if (shift.status !== 'open') throw new AppError(400, 'SHIFT_CLOSED', 'Shift sudah ditutup.');

      const log = await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'cash_drawer.manual_open',
        entityType: 'shift',
        entityId: shift.id,
        details: { reason: req.body.reason },
        now
      });

      res.status(201).json({ logged: true, auditId: log.id });
    })
  );

  router.post(
    '/:id/close',
    writableMiddleware,
    validate(
      z.object({
        countedCash: z.number().int().min(0),
        notes: z.string().trim().max(300).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const shift = await prisma.shift.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!shift) throw new AppError(404, 'SHIFT_NOT_FOUND', 'Shift tidak ditemukan.');
      if (req.auth.role === 'kasir' && shift.userId !== req.auth.userId && shift.deviceId !== req.auth.deviceId) {
        throw new AppError(403, 'FORBIDDEN', 'Kasir hanya dapat menutup shift miliknya.');
      }
      if (shift.status !== 'open') throw new AppError(400, 'SHIFT_ALREADY_CLOSED', 'Shift sudah ditutup.');

      const openBills = await prisma.order.findMany({
        where: {
          storeId: req.auth.storeId,
          shiftId: shift.id,
          status: { in: ['open', 'pending_cancel'] }
        }
      });
      const openBillsCount = openBills.length;
      const openBillsWarning =
        openBillsCount > 0 ? `Masih terdapat ${openBillsCount} open bill yang belum selesai pada shift ini.` : null;

      const summary = await computeShiftExpectedCash(prisma, shift);
      const cashDifference = req.body.countedCash - summary.expectedCash;
      const closed = await prisma.shift.update({
        where: { id: shift.id },
        data: {
          closedAt: now,
          countedCash: req.body.countedCash,
          expectedCash: summary.expectedCash,
          cashDifference,
          status: 'closed',
          notes: req.body.notes ?? shift.notes
        }
      });

      const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });
      const threshold = Number(settings ? settings.cashDiffAlertThreshold : 10000);
      const varianceAlertTriggered = Math.abs(cashDifference) >= threshold && threshold > 0;

      if (varianceAlertTriggered) {
        await notifyStoreSupervisors({
          prisma,
          fcm,
          storeId: req.auth.storeId,
          title: 'Peringatan Selisih Kas Shift',
          body: `Selisih kas sebesar Rp ${cashDifference.toLocaleString('id-ID')} saat tutup shift.`,
          data: { type: 'shift_variance', shiftId: closed.id, cashDifference }
        });
      }

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'shift',
        entityId: closed.id,
        action: 'upsert',
        payload: closed,
        deviceId: req.auth.deviceId,
        now
      });
      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: varianceAlertTriggered ? 'SHIFT_CLOSED_VARIANCE_ALERT' : 'SHIFT_CLOSED',
        entityType: 'shift',
        entityId: closed.id,
        details: { ...summary, countedCash: req.body.countedCash, cashDifference },
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('shift:closed', { shift: closed, varianceAlertTriggered });

      res.status(200).json({ shift: closed, summary, varianceAlertTriggered, openBillsCount, openBillsWarning });
    })
  );

  router.get(
    '/:id',
    requireRole('owner', 'manager', 'kasir'),
    asyncHandler(async (req, res) => {
      const shift = await prisma.shift.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId },
        include: {
          user: { select: { id: true, name: true, role: true } },
          cashMovements: { orderBy: { createdAt: 'asc' } },
          orderPayments: true
        }
      });
      if (!shift) throw new AppError(404, 'SHIFT_NOT_FOUND', 'Shift tidak ditemukan.');
      if (req.auth.role === 'kasir' && shift.userId !== req.auth.userId && shift.deviceId !== req.auth.deviceId) {
        throw new AppError(403, 'FORBIDDEN', 'Kasir hanya dapat melihat detail shift miliknya.');
      }
      const summary = await computeShiftExpectedCash(prisma, shift);
      res.status(200).json({ shift, summary });
    })
  );

  return router;
}

module.exports = { createShiftsRouter };
