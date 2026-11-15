const express = require('express');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { appendSyncChange } = require('../../lib/syncAppend');
const { validate } = require('../../middleware/validate');
const {
  getOpenShiftForDevice,
  createOrderWithTx,
  formatOrder,
  ORDER_INCLUDE
} = require('../orders/orders.service');

function createReservationsRouter({ prisma, cfg, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  async function ensureReservationsEnabled(storeId) {
    const settings = await prisma.storeSettings.findUnique({ where: { storeId } });
    if (settings && !settings.enableReservations) {
      throw new AppError(400, 'FEATURE_DISABLED', 'Fitur reservasi sedang dinonaktifkan di pengaturan toko.');
    }
    return settings;
  }

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const reservations = await prisma.reservation.findMany({
        where: {
          storeId: req.auth.storeId,
          ...(req.query.status ? { status: String(req.query.status) } : {})
        },
        orderBy: { reservedAt: 'asc' }
      });
      res.status(200).json({ reservations });
    })
  );

  router.post(
    '/',
    writableMiddleware,
    validate(
      z.object({
        id: z.string().min(1).optional(),
        customerName: z.string().trim().min(1).max(120),
        phone: z.string().trim().min(4).max(30),
        reservedAt: z.string().datetime(),
        partySize: z.number().int().min(1),
        tableNumber: z.string().trim().max(30).optional().nullable(),
        notes: z.string().trim().max(300).optional().nullable(),
        dpAmount: z.number().int().min(0).default(0),
        dpPaymentMethod: z.enum(['cash', 'qris_static', 'store_qris', 'edc', 'transfer', 'ewallet']).optional().nullable()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      await ensureReservationsEnabled(req.auth.storeId);

      const reservation = await prisma.$transaction(async (tx) => {
        let dpShiftId = null;
        if (req.body.dpAmount > 0 && req.body.dpPaymentMethod === 'cash') {
          const openShift = await getOpenShiftForDevice(tx, {
            storeId: req.auth.storeId,
            deviceId: req.auth.deviceId
          });
          if (!openShift) {
            throw new AppError(400, 'SHIFT_REQUIRED', 'Buka shift kasir terlebih dahulu untuk menerima DP tunai.');
          }
          dpShiftId = openShift.id;
        }

        const created = await tx.reservation.create({
          data: {
            ...(req.body.id ? { id: req.body.id } : {}),
            storeId: req.auth.storeId,
            customerName: req.body.customerName,
            phone: req.body.phone,
            reservedAt: new Date(req.body.reservedAt),
            partySize: req.body.partySize,
            tableNumber: req.body.tableNumber || null,
            notes: req.body.notes || null,
            dpAmount: req.body.dpAmount,
            dpPaymentMethod: req.body.dpAmount > 0 ? req.body.dpPaymentMethod || 'cash' : null,
            dpShiftId,
            status: 'pending'
          }
        });

        if (dpShiftId && req.body.dpAmount > 0) {
          await tx.cashMovement.create({
            data: {
              storeId: req.auth.storeId,
              shiftId: dpShiftId,
              userId: req.auth.userId,
              type: 'cash_in',
              amount: req.body.dpAmount,
              reason: `DP Reservasi: ${created.customerName}`,
              createdAt: now
            }
          });
        }
        return created;
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'reservation',
        entityId: reservation.id,
        action: 'upsert',
        payload: reservation,
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('reservation:updated', { reservation });
      res.status(201).json({ reservation });
    })
  );

  router.patch(
    '/:id',
    writableMiddleware,
    validate(
      z.object({
        status: z.enum(['pending', 'confirmed', 'seated', 'completed', 'cancelled', 'no_show']).optional(),
        tableNumber: z.string().trim().max(30).optional().nullable(),
        notes: z.string().trim().max(300).optional().nullable()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const existing = await prisma.reservation.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!existing) throw new AppError(404, 'RESERVATION_NOT_FOUND', 'Reservasi tidak ditemukan.');

      const updated = await prisma.reservation.update({
        where: { id: existing.id },
        data: { ...req.body, updatedAt: now }
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'reservation',
        entityId: updated.id,
        action: 'upsert',
        payload: updated,
        deviceId: req.auth.deviceId,
        now
      });
      res.status(200).json({ reservation: updated });
    })
  );

  router.post(
    '/:id/check-in',
    writableMiddleware,
    validate(
      z.object({
        items: z
          .array(
            z.object({
              id: z.string().min(1).optional(),
              productId: z.string().min(1),
              qty: z.number().positive(),
              unitPrice: z.number().int().min(0).optional(),
              selectedOptionIds: z.array(z.string().min(1)).optional(),
              discountType: z.enum(['nominal', 'percent']).optional(),
              discountValue: z.number().min(0).optional(),
              notes: z.string().trim().max(200).optional()
            })
          )
          .min(1),
        tableNumber: z.string().trim().max(30).optional(),
        notes: z.string().trim().max(300).optional(),
        approvalToken: z.string().optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const settings = await ensureReservationsEnabled(req.auth.storeId);

      const result = await prisma.$transaction(async (tx) => {
        const reservation = await tx.reservation.findFirst({
          where: { id: req.params.id, storeId: req.auth.storeId }
        });
        if (!reservation) throw new AppError(404, 'RESERVATION_NOT_FOUND', 'Reservasi tidak ditemukan.');
        if (reservation.orderId) {
          throw new AppError(409, 'ALREADY_CHECKED_IN', 'Reservasi sudah di-check-in ke pesanan.');
        }

        const created = await createOrderWithTx({
          tx,
          storeId: req.auth.storeId,
          user: req.currentUser,
          deviceId: req.auth.deviceId,
          deviceCode: req.auth.deviceCode,
          settings,
          cfg,
          now,
          payload: {
            items: req.body.items,
            orderType: 'dine_in',
            tableNumber: req.body.tableNumber || reservation.tableNumber || null,
            customerName: reservation.customerName,
            notes: req.body.notes || reservation.notes || null,
            reservationId: reservation.id,
            dpDeduction: reservation.dpAmount,
            saveAsOpenBill: true,
            approvalToken: req.body.approvalToken
          }
        });

        const updatedResv = await tx.reservation.update({
          where: { id: reservation.id },
          data: { status: 'seated', orderId: created.order.id, updatedAt: now }
        });

        const hydratedOrder = await tx.order.findUnique({
          where: { id: created.order.id },
          include: ORDER_INCLUDE
        });
        return { order: hydratedOrder, reservation: updatedResv, warnings: created.warnings };
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'order',
        entityId: result.order.id,
        action: 'upsert',
        payload: formatOrder(result.order, 'owner'),
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('order:updated', { orderId: result.order.id });

      res.status(201).json({
        order: formatOrder(result.order, req.auth.role),
        reservation: result.reservation,
        warnings: result.warnings
      });
    })
  );

  return router;
}

module.exports = { createReservationsRouter };
