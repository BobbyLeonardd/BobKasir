const express = require('express');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { appendSyncChange } = require('../../lib/syncAppend');
const { validate } = require('../../middleware/validate');
const { requireRole } = require('../../middleware/rbac');
const { DAY_MS } = require('../../middleware/subscription');
const { recordAuditLog, issueOtp, verifyAndConsumeOtp } = require('../auth/auth.service');

const POWERED_BY_WATERMARK = 'Dibuat dengan BobKasir';

function formatReceiptSettings(row) {
  return {
    ...row,
    showPoweredBy: true,
    poweredByText: POWERED_BY_WATERMARK
  };
}

function createSettingsRouter({ prisma, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });
      res.status(200).json({ settings });
    })
  );

  router.patch(
    '/',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        enableTablesOrderType: z.boolean().optional(),
        enableKitchenReceipt: z.boolean().optional(),
        enableReservations: z.boolean().optional(),
        storeQrisImageUrl: z.string().trim().max(500).nullable().optional(),
        timezone: z.enum(['Asia/Jakarta', 'Asia/Makassar', 'Asia/Jayapura']).optional(),
        taxEnabled: z.boolean().optional(),
        taxRate: z.number().min(0).max(100).optional(),
        taxInclusive: z.boolean().optional(),
        serviceEnabled: z.boolean().optional(),
        serviceRate: z.number().min(0).max(100).optional(),
        roundingUnit: z.union([z.literal(0), z.literal(100), z.literal(500), z.literal(1000)]).optional(),
        cashierMaxDiscountPct: z.number().min(0).max(100).optional(),
        cashDiffAlertThreshold: z.number().int().min(0).optional(),
        lowStockThreshold: z.number().min(0).optional(),
        txNotifMode: z.enum(['every', 'above_threshold', 'min_amount', 'hourly', 'off']).optional(),
        txNotifMinAmount: z.number().int().min(0).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const updated = await prisma.storeSettings.upsert({
        where: { storeId: req.auth.storeId },
        update: { ...req.body, updatedAt: now },
        create: { storeId: req.auth.storeId, ...req.body }
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'store_settings',
        entityId: req.auth.storeId,
        action: 'upsert',
        payload: updated,
        deviceId: req.auth.deviceId,
        now
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'SETTINGS_UPDATED',
        entityType: 'store_settings',
        entityId: req.auth.storeId,
        details: req.body,
        now
      });

      if (io) {
        io.to(`store:${req.auth.storeId}`).emit('settings:updated', { settings: updated });
      }

      res.status(200).json({ settings: updated });
    })
  );

  return router;
}

function createReceiptSettingsRouter({ prisma, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const receiptSettings = await prisma.receiptSettings.findUnique({ where: { storeId: req.auth.storeId } });
      res.status(200).json({ receiptSettings: formatReceiptSettings(receiptSettings) });
    })
  );

  router.patch(
    '/',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        logoUrl: z.string().trim().max(500).nullable().optional(),
        headerStoreName: z.string().trim().max(120).nullable().optional(),
        address: z.string().trim().max(300).nullable().optional(),
        phone: z.string().trim().max(40).nullable().optional(),
        footerText: z.string().trim().max(300).nullable().optional(),
        showCashierName: z.boolean().optional(),
        showTableNumber: z.boolean().optional(),
        showOrderType: z.boolean().optional(),
        showCustomerName: z.boolean().optional(),
        showTaxDetail: z.boolean().optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const updated = await prisma.receiptSettings.upsert({
        where: { storeId: req.auth.storeId },
        update: { ...req.body, updatedAt: now },
        create: { storeId: req.auth.storeId, ...req.body }
      });

      const formatted = formatReceiptSettings(updated);
      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'receipt_settings',
        entityId: req.auth.storeId,
        action: 'upsert',
        payload: formatted,
        deviceId: req.auth.deviceId,
        now
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'RECEIPT_SETTINGS_UPDATED',
        entityType: 'receipt_settings',
        entityId: req.auth.storeId,
        details: req.body,
        now
      });

      if (io) {
        io.to(`store:${req.auth.storeId}`).emit('receipt_settings:updated', { receiptSettings: formatted });
      }

      res.status(200).json({ receiptSettings: formatted });
    })
  );

  return router;
}

function createStoreRouter({ prisma, cfg, mailer, io, clock = () => new Date(), authMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/backup',
    requireRole('owner'),
    asyncHandler(async (req, res) => {
      const storeId = req.auth.storeId;
      const [
        store,
        storeSettings,
        receiptSettings,
        categories,
        variantGroups,
        variantOptions,
        products,
        productVariantGroups,
        shifts,
        reservations,
        orders
      ] = await Promise.all([
        prisma.store.findUnique({ where: { id: storeId } }),
        prisma.storeSettings.findUnique({ where: { storeId } }),
        prisma.receiptSettings.findUnique({ where: { storeId } }),
        prisma.category.findMany({ where: { storeId }, orderBy: { sortOrder: 'asc' } }),
        prisma.variantGroup.findMany({ where: { storeId }, orderBy: { sortOrder: 'asc' } }),
        prisma.variantOption.findMany({ where: { storeId }, orderBy: { sortOrder: 'asc' } }),
        prisma.product.findMany({ where: { storeId }, orderBy: { createdAt: 'asc' } }),
        prisma.productVariantGroup.findMany({ where: { storeId } }),
        prisma.shift.findMany({ where: { storeId }, orderBy: { openedAt: 'desc' } }),
        prisma.reservation.findMany({ where: { storeId }, orderBy: { reservedAt: 'asc' } }),
        prisma.order.findMany({
          where: { storeId },
          include: { items: { include: { options: true } }, payments: true },
          orderBy: { createdAt: 'desc' }
        })
      ]);

      res.status(200).json({
        exportedAt: clock().toISOString(),
        store,
        storeSettings,
        receiptSettings: receiptSettings ? formatReceiptSettings(receiptSettings) : null,
        categories,
        variantGroups,
        variantOptions,
        products,
        productVariantGroups,
        shifts,
        reservations,
        orders
      });
    })
  );

  router.post(
    '/delete-request/otp',
    requireRole('owner'),
    asyncHandler(async (req, res) => {
      await issueOtp(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        email: req.currentUser.email,
        purpose: 'delete_account',
        name: req.currentUser.name,
        cfg,
        mailer,
        now: clock()
      });
      res.status(200).json({ sent: true });
    })
  );

  router.post(
    '/delete-request',
    requireRole('owner'),
    validate(z.object({ otp: z.string().trim().length(6), storeName: z.string().trim().min(1) })),
    asyncHandler(async (req, res) => {
      const now = clock();
      if (req.body.storeName !== String(req.currentStore.name || '').trim()) {
        throw new AppError(400, 'INVALID_STORE_NAME', 'Nama toko konfirmasi tidak cocok.');
      }
      await verifyAndConsumeOtp(prisma, {
        email: req.currentUser.email,
        purpose: 'delete_account',
        code: req.body.otp,
        cfg,
        now
      });

      const deletionScheduledAt = new Date(now.getTime() + 14 * DAY_MS);
      const updated = await prisma.store.update({
        where: { id: req.auth.storeId },
        data: {
          status: 'pending_deletion',
          deletionRequestedAt: now,
          deletionScheduledAt
        }
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STORE_DELETE_REQUESTED',
        entityType: 'store',
        entityId: req.auth.storeId,
        details: { deletionScheduledAt: deletionScheduledAt.toISOString() },
        now
      });

      if (io) {
        io.to(`store:${req.auth.storeId}`).emit('store:pending_deletion', {
          deletionScheduledAt: deletionScheduledAt.toISOString()
        });
      }

      res.status(200).json({ store: updated });
    })
  );

  router.post(
    '/cancel-delete',
    requireRole('owner'),
    asyncHandler(async (req, res) => {
      const now = clock();
      if (req.currentStore.status !== 'pending_deletion') {
        throw new AppError(400, 'NOT_PENDING_DELETION', 'Toko tidak sedang dalam jadwal penghapusan.');
      }

      const updated = await prisma.store.update({
        where: { id: req.auth.storeId },
        data: {
          status: 'active',
          deletionRequestedAt: null,
          deletionScheduledAt: null
        }
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STORE_DELETE_CANCELLED',
        entityType: 'store',
        entityId: req.auth.storeId,
        now
      });

      res.status(200).json({ store: updated });
    })
  );

  return router;
}

async function purgeExpiredStores({ prisma, now = new Date() }) {
  const dueStores = await prisma.store.findMany({
    where: {
      status: 'pending_deletion',
      deletionScheduledAt: { lte: now }
    }
  });

  for (const store of dueStores) {
    // Delete children leaf-to-root so RESTRICT user/device FKs never block purge; keep trial_claims & nullify payment storeId.
    await prisma.$transaction(async (tx) => {
      await tx.subscriptionPayment.updateMany({ where: { storeId: store.id }, data: { storeId: null } });
      await tx.syncChange.deleteMany({ where: { storeId: store.id } });
      await tx.auditLog.deleteMany({ where: { storeId: store.id } });
      await tx.printLog.deleteMany({ where: { storeId: store.id } });
      await tx.cancelRequest.deleteMany({ where: { storeId: store.id } });
      await tx.orderPayment.deleteMany({ where: { storeId: store.id } });
      await tx.orderItemOption.deleteMany({ where: { storeId: store.id } });
      await tx.orderItem.deleteMany({ where: { storeId: store.id } });
      await tx.order.deleteMany({ where: { storeId: store.id } });
      await tx.reservation.deleteMany({ where: { storeId: store.id } });
      await tx.cashMovement.deleteMany({ where: { storeId: store.id } });
      await tx.stockMovement.deleteMany({ where: { storeId: store.id } });
      await tx.shift.deleteMany({ where: { storeId: store.id } });
      await tx.productVariantGroup.deleteMany({ where: { storeId: store.id } });
      await tx.product.deleteMany({ where: { storeId: store.id } });
      await tx.variantOption.deleteMany({ where: { storeId: store.id } });
      await tx.variantGroup.deleteMany({ where: { storeId: store.id } });
      await tx.category.deleteMany({ where: { storeId: store.id } });
      await tx.receiptSettings.deleteMany({ where: { storeId: store.id } });
      await tx.storeSettings.deleteMany({ where: { storeId: store.id } });
      await tx.subscription.deleteMany({ where: { storeId: store.id } });
      await tx.otpCode.deleteMany({ where: { storeId: store.id } });
      await tx.device.deleteMany({ where: { storeId: store.id } });
      await tx.user.deleteMany({ where: { storeId: store.id } });
      await tx.store.delete({ where: { id: store.id } });
    });
  }
  return dueStores.length;
}

module.exports = {
  createSettingsRouter,
  createReceiptSettingsRouter,
  createStoreRouter,
  purgeExpiredStores
};
