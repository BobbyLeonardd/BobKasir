const express = require('express');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { calculateBillTotals } = require('../../lib/money');
const { appendSyncChange } = require('../../lib/syncAppend');
const { validate } = require('../../middleware/validate');
const { requireRole } = require('../../middleware/rbac');
const { recordAuditLog } = require('../auth/auth.service');
const {
  ORDER_INCLUDE,
  formatOrder,
  notifyStoreSupervisors,
  assertSupervisorApproval,
  checkDiscountGuard,
  deductStockForItem,
  resolveItemSnapshot,
  applyOrderPayments,
  createOrderWithTx,
  recalculateOrderFromActiveItems,
  cancelOrderWithTx
} = require('./orders.service');

const orderItemSchema = z.object({
  id: z.string().min(1).optional(),
  productId: z.string().min(1),
  qty: z.number().positive(),
  unitPrice: z.number().int().min(0).optional(),
  selectedOptionIds: z.array(z.string().min(1)).optional(),
  discountType: z.enum(['nominal', 'percent']).optional(),
  discountValue: z.number().min(0).optional(),
  notes: z.string().trim().max(200).optional()
});

const paymentSchema = z.object({
  method: z.enum(['cash', 'qris_static', 'store_qris', 'edc', 'transfer', 'ewallet']),
  amount: z.number().int().positive(),
  receivedAmount: z.number().int().min(0).optional(),
  splitLabel: z.string().trim().max(60).optional(),
  referenceNumber: z.string().trim().max(80).optional()
});

async function notifyCompletedTransaction({ prisma, fcm, settings, storeId, order, title, body }) {
  if (!order || order.status !== 'completed' || !settings) return;
  const mode = settings.txNotifMode || 'every';
  if (mode === 'off' || mode === 'hourly') return;
  const minAmount = Number(settings.txNotifMinAmount || 0);
  if (mode === 'every' || Number(order.totalAmount || 0) >= minAmount) {
    await notifyStoreSupervisors({
      prisma,
      fcm,
      storeId,
      title,
      body,
      data: { type: 'tx_completed', orderId: order.id }
    });
  }
}

function createOrdersRouter({ prisma, cfg, fcm, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const limit = Math.min(200, Math.max(1, Number(req.query.limit || 50)));
      const offset = Math.max(0, Number(req.query.offset || 0));
      const where = {
        storeId: req.auth.storeId,
        ...(req.query.status ? { status: String(req.query.status) } : {}),
        ...(req.query.shiftId ? { shiftId: String(req.query.shiftId) } : {})
      };
      const orders = await prisma.order.findMany({
        where,
        include: ORDER_INCLUDE,
        orderBy: { createdAt: 'desc' },
        skip: offset,
        take: limit
      });
      res.status(200).json({ orders: orders.map((o) => formatOrder(o, req.auth.role)) });
    })
  );

  router.get(
    '/:id',
    asyncHandler(async (req, res) => {
      const order = await prisma.order.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId },
        include: ORDER_INCLUDE
      });
      if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
      res.status(200).json({ order: formatOrder(order, req.auth.role) });
    })
  );

  router.post(
    '/',
    writableMiddleware,
    validate(
      z.object({
        items: z.array(orderItemSchema).min(1),
        orderType: z.enum(['dine_in', 'takeaway', 'take_away', 'delivery', 'reguler']).optional().nullable(),
        tableNumber: z.string().trim().max(30).optional().nullable(),
        customerName: z.string().trim().max(120).optional().nullable(),
        notes: z.string().trim().max(300).optional().nullable(),
        discountType: z.enum(['nominal', 'percent']).optional().nullable(),
        discountValue: z.number().min(0).optional(),
        dpDeduction: z.number().int().min(0).optional(),
        saveAsOpenBill: z.boolean().optional(),
        approvalToken: z.string().optional(),
        payments: z.array(paymentSchema).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });

      const result = await prisma.$transaction(async (tx) => {
        const created = await createOrderWithTx({
          tx,
          storeId: req.auth.storeId,
          user: req.currentUser,
          deviceId: req.auth.deviceId,
          deviceCode: req.auth.deviceCode,
          settings,
          cfg,
          now,
          payload: req.body
        });
        const fullOrder = await tx.order.findUnique({
          where: { id: created.order.id },
          include: ORDER_INCLUDE
        });
        return { order: fullOrder, warnings: created.warnings };
      });

      await notifyCompletedTransaction({
        prisma,
        fcm,
        settings,
        storeId: req.auth.storeId,
        order: result.order,
        title: 'Transaksi Selesai',
        body: `${result.order.receiptNumber} sebesar Rp ${result.order.totalAmount.toLocaleString('id-ID')}`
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
        warnings: result.warnings
      });
    })
  );

  router.patch(
    '/:id',
    writableMiddleware,
    validate(
      z.object({
        itemsToAdd: z.array(orderItemSchema).optional(),
        tableNumber: z.string().trim().max(30).optional().nullable(),
        customerName: z.string().trim().max(120).optional().nullable(),
        notes: z.string().trim().max(300).optional().nullable(),
        approvalToken: z.string().optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });

      const updated = await prisma.$transaction(async (tx) => {
        const order = await tx.order.findFirst({
          where: { id: req.params.id, storeId: req.auth.storeId },
          include: ORDER_INCLUDE
        });
        if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
        if (order.status !== 'open') {
          throw new AppError(400, 'ORDER_NOT_OPEN', 'Hanya pesanan open bill yang dapat diubah.');
        }

        if (req.body.itemsToAdd && req.body.itemsToAdd.length > 0) {
          const snaps = [];
          for (const inputItem of req.body.itemsToAdd) {
            snaps.push(await resolveItemSnapshot(tx, { storeId: req.auth.storeId, inputItem }));
          }
          const addTotals = calculateBillTotals(
            {
              items: snaps.map((s) => ({
                qty: s.qty,
                unitPrice: s.unitPrice,
                unitCostPrice: s.unitCostPrice,
                discountType: s.discountType,
                discountValue: s.discountValue,
                options: s.options
              }))
            },
            settings
          );
          checkDiscountGuard({
            user: req.currentUser,
            calculatedItems: addTotals.calculatedItems,
            subtotal: addTotals.subtotal,
            discountAmount: 0,
            approvalToken: req.body.approvalToken,
            storeId: req.auth.storeId,
            settings,
            cfg
          });

          const stockMap = new Map();
          for (let i = 0; i < snaps.length; i += 1) {
            const snap = snaps[i];
            const lineCalc = addTotals.calculatedItems[i];
            const createdItem = await tx.orderItem.create({
              data: {
                ...(snap.id ? { id: snap.id } : {}),
                storeId: req.auth.storeId,
                orderId: order.id,
                productId: snap.product.id,
                productName: snap.product.name,
                unit: snap.product.unit,
                qty: lineCalc.qty,
                unitPrice: lineCalc.unitPrice,
                unitCostPrice: lineCalc.unitCostPrice,
                discountType: snap.discountType,
                discountValue: snap.discountValue,
                discountAmount: lineCalc.discountAmount,
                lineTotal: lineCalc.lineTotal,
                lineCostTotal: lineCalc.lineCostTotal,
                notes: snap.notes,
                isVoided: false
              }
            });
            for (const opt of snap.options) {
              await tx.orderItemOption.create({
                data: { storeId: req.auth.storeId, orderItemId: createdItem.id, ...opt }
              });
            }
            await deductStockForItem(tx, {
              storeId: req.auth.storeId,
              orderId: order.id,
              userId: req.auth.userId,
              product: snap.product,
              qty: lineCalc.qty,
              reason: `Tambah item ${order.receiptNumber}`,
              now,
              stockMap
            });
          }
        }

        await tx.order.update({
          where: { id: order.id },
          data: {
            ...(req.body.tableNumber !== undefined ? { tableNumber: req.body.tableNumber } : {}),
            ...(req.body.customerName !== undefined ? { customerName: req.body.customerName } : {}),
            ...(req.body.notes !== undefined ? { notes: req.body.notes } : {}),
            updatedAt: now
          }
        });

        return recalculateOrderFromActiveItems(tx, { orderId: order.id, settings, now });
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'order',
        entityId: updated.id,
        action: 'upsert',
        payload: formatOrder(updated, 'owner'),
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('order:updated', { orderId: updated.id });
      res.status(200).json({ order: formatOrder(updated, req.auth.role) });
    })
  );

  router.post(
    '/:orderId/items/:itemId/void',
    writableMiddleware,
    validate(
      z.object({
        reason: z.string().trim().min(1).max(200),
        approvalToken: z.string().optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });

      const result = await prisma.$transaction(async (tx) => {
        const order = await tx.order.findFirst({
          where: { id: req.params.orderId, storeId: req.auth.storeId },
          include: ORDER_INCLUDE
        });
        if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
        if (order.status !== 'open') {
          throw new AppError(400, 'ORDER_NOT_OPEN', 'Void item hanya berlaku untuk pesanan yang masih terbuka.');
        }

        const item = (order.items || []).find((i) => i.id === req.params.itemId);
        if (!item) throw new AppError(404, 'ORDER_ITEM_NOT_FOUND', 'Item pesanan tidak ditemukan.');
        if (item.isVoided) throw new AppError(400, 'ITEM_ALREADY_VOIDED', 'Item sudah di-void.');

        let approverId = req.auth.userId;
        if (order.isSavedOpenBill || order.kitchenPrintedAt) {
          const checked = assertSupervisorApproval({
            user: req.currentUser,
            approvalToken: req.body.approvalToken,
            expectedAction: 'open_bill_void',
            storeId: req.auth.storeId,
            cfg
          });
          approverId = checked.approverId;
        }

        await tx.orderItem.update({
          where: { id: item.id },
          data: {
            isVoided: true,
            voidReason: req.body.reason,
            voidedById: approverId,
            voidedAt: now,
            updatedAt: now
          }
        });

        if (item.productId) {
          const prod = await tx.product.findUnique({ where: { id: item.productId } });
          if (prod && prod.trackStock) {
            const nextStock = Math.round((Number(prod.stockQty) + Number(item.qty)) * 1000) / 1000;
            await tx.product.update({
              where: { id: prod.id },
              data: { stockQty: nextStock, updatedAt: now }
            });
            await tx.stockMovement.create({
              data: {
                storeId: req.auth.storeId,
                productId: prod.id,
                userId: approverId,
                orderId: order.id,
                type: 'void_restore',
                deltaQty: Number(item.qty),
                balanceAfter: nextStock,
                reason: `Void ${item.productName}: ${req.body.reason}`,
                createdAt: now
              }
            });
          }
        }

        const existingVoidLogs = await tx.printLog.count({
          where: { orderId: order.id, printType: 'void_slip' }
        });
        const printLog = await tx.printLog.create({
          data: {
            storeId: req.auth.storeId,
            orderId: order.id,
            userId: req.auth.userId,
            deviceId: req.auth.deviceId,
            printType: 'void_slip',
            copyNumber: existingVoidLogs + 1,
            createdAt: now
          }
        });

        const updatedOrder = await recalculateOrderFromActiveItems(tx, {
          orderId: order.id,
          settings,
          now
        });

        await recordAuditLog(tx, {
          storeId: req.auth.storeId,
          userId: req.auth.userId,
          deviceId: req.auth.deviceId,
          action: 'ORDER_ITEM_VOIDED',
          entityType: 'order_item',
          entityId: item.id,
          details: { orderId: order.id, reason: req.body.reason, approverId },
          now
        });

        return { order: updatedOrder, printLog };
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

      res.status(200).json({
        order: formatOrder(result.order, req.auth.role),
        printLog: result.printLog
      });
    })
  );

  router.post(
    '/:id/payments',
    writableMiddleware,
    validate(paymentSchema),
    asyncHandler(async (req, res) => {
      const now = clock();
      const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });

      const result = await prisma.$transaction(async (tx) => {
        const order = await tx.order.findFirst({
          where: { id: req.params.id, storeId: req.auth.storeId }
        });
        if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
        if (order.status === 'cancelled') {
          throw new AppError(400, 'ORDER_CANCELLED', 'Pesanan sudah dibatalkan.');
        }
        if (order.status === 'pending_cancel') {
          throw new AppError(400, 'ORDER_PENDING_CANCEL', 'Pesanan sedang menunggu persetujuan pembatalan.');
        }

        const applied = await applyOrderPayments({
          tx,
          storeId: req.auth.storeId,
          order,
          payments: [req.body],
          cashierId: req.auth.userId,
          deviceId: req.auth.deviceId,
          now
        });
        const fullOrder = await tx.order.findUnique({ where: { id: order.id }, include: ORDER_INCLUDE });
        return { order: fullOrder, payment: applied.payments[0] };
      });

      await notifyCompletedTransaction({
        prisma,
        fcm,
        settings,
        storeId: req.auth.storeId,
        order: result.order,
        title: 'Pembayaran Selesai',
        body: `${result.order.receiptNumber} lunas Rp ${result.order.totalAmount.toLocaleString('id-ID')}`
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
        payment: result.payment,
        order: formatOrder(result.order, req.auth.role)
      });
    })
  );

  router.post(
    '/:id/print-logs',
    writableMiddleware,
    validate(
      z.object({
        printType: z.enum(['receipt', 'kitchen', 'void_slip'])
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const order = await prisma.order.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');

      const existingCopies = await prisma.printLog.count({
        where: { orderId: order.id, printType: req.body.printType }
      });
      const printLog = await prisma.printLog.create({
        data: {
          storeId: req.auth.storeId,
          orderId: order.id,
          userId: req.auth.userId,
          deviceId: req.auth.deviceId,
          printType: req.body.printType,
          copyNumber: existingCopies + 1,
          createdAt: now
        }
      });

      if (req.body.printType === 'kitchen' && !order.kitchenPrintedAt) {
        await prisma.order.update({
          where: { id: order.id },
          data: { kitchenPrintedAt: now, isSavedOpenBill: true, updatedAt: now }
        });
      }

      res.status(201).json({
        printLog,
        label: printLog.copyNumber > 1 ? `COPY KE-${printLog.copyNumber}` : 'ASLI'
      });
    })
  );

  router.post(
    '/:id/cancel',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(z.object({ reason: z.string().trim().min(1).max(200) })),
    asyncHandler(async (req, res) => {
      const now = clock();
      const result = await prisma.$transaction((tx) =>
        cancelOrderWithTx({
          tx,
          storeId: req.auth.storeId,
          orderId: req.params.id,
          approverUser: req.currentUser,
          deviceId: req.auth.deviceId,
          reason: req.body.reason,
          now
        })
      );
      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'order',
        entityId: result.order.id,
        action: 'upsert',
        payload: formatOrder(result.order, 'owner'),
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('order:cancelled', { orderId: result.order.id });
      res.status(200).json({
        order: formatOrder(result.order, req.auth.role),
        cashRefundAmount: result.cashRefundAmount
      });
    })
  );

  router.post(
    '/:id/cancel-request',
    writableMiddleware,
    validate(z.object({ reason: z.string().trim().min(1).max(200) })),
    asyncHandler(async (req, res) => {
      const now = clock();
      const { cancelRequest, order } = await prisma.$transaction(async (tx) => {
        const found = await tx.order.findFirst({
          where: { id: req.params.id, storeId: req.auth.storeId }
        });
        if (!found) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
        if (found.status === 'cancelled') throw new AppError(400, 'ALREADY_CANCELLED', 'Pesanan sudah dibatalkan.');
        if (found.status === 'pending_cancel') {
          throw new AppError(409, 'CANCEL_ALREADY_PENDING', 'Permintaan pembatalan sudah diajukan.');
        }

        const existingPending = await tx.cancelRequest.findFirst({
          where: { orderId: found.id, storeId: req.auth.storeId, status: 'pending' }
        });
        if (existingPending) {
          throw new AppError(409, 'CANCEL_ALREADY_PENDING', 'Permintaan pembatalan masih menunggu keputusan.');
        }

        const created = await tx.cancelRequest.create({
          data: {
            storeId: req.auth.storeId,
            orderId: found.id,
            requestedById: req.auth.userId,
            reason: req.body.reason,
            status: 'pending',
            createdAt: now
          }
        });

        const updatedOrder = await tx.order.update({
          where: { id: found.id },
          data: { status: 'pending_cancel', updatedAt: now },
          include: ORDER_INCLUDE
        });

        return { cancelRequest: created, order: updatedOrder };
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'order',
        entityId: order.id,
        action: 'upsert',
        payload: formatOrder(order, 'owner'),
        deviceId: req.auth.deviceId,
        now
      });
      await notifyStoreSupervisors({
        prisma,
        fcm,
        storeId: req.auth.storeId,
        title: 'Permintaan Pembatalan Transaksi',
        body: `${req.currentUser.name} meminta batal ${order.receiptNumber}: ${req.body.reason}`,
        data: { type: 'cancel_request', cancelRequestId: cancelRequest.id, orderId: order.id }
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('cancel_request:created', { cancelRequest });

      res.status(201).json({ cancelRequest, order: formatOrder(order, req.auth.role) });
    })
  );

  return router;
}

function createCancelRequestsRouter({ prisma, fcm, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware, requireRole('owner', 'manager'));

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const requests = await prisma.cancelRequest.findMany({
        where: {
          storeId: req.auth.storeId,
          ...(req.query.status ? { status: String(req.query.status) } : {})
        },
        include: {
          order: { include: ORDER_INCLUDE },
          requestedBy: { select: { id: true, name: true, role: true } },
          approvedBy: { select: { id: true, name: true, role: true } }
        },
        orderBy: { createdAt: 'desc' }
      });
      res.status(200).json({
        cancelRequests: requests.map((cr) => ({
          ...cr,
          order: formatOrder(cr.order, req.auth.role)
        }))
      });
    })
  );

  router.post(
    '/:id/decide',
    writableMiddleware,
    validate(
      z.object({
        decision: z.enum(['approve', 'reject']),
        decisionNote: z.string().trim().max(200).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const result = await prisma.$transaction(async (tx) => {
        const cr = await tx.cancelRequest.findFirst({
          where: { id: req.params.id, storeId: req.auth.storeId }
        });
        if (!cr) throw new AppError(404, 'CANCEL_REQUEST_NOT_FOUND', 'Permintaan pembatalan tidak ditemukan.');
        if (cr.status !== 'pending') {
          throw new AppError(400, 'ALREADY_DECIDED', 'Permintaan pembatalan sudah diproses.');
        }

        const updatedCr = await tx.cancelRequest.update({
          where: { id: cr.id },
          data: {
            status: req.body.decision === 'approve' ? 'approved' : 'rejected',
            approvedById: req.auth.userId,
            decisionNote: req.body.decisionNote || null,
            decidedAt: now
          }
        });

        let order = null;
        if (req.body.decision === 'approve') {
          const cancelled = await cancelOrderWithTx({
            tx,
            storeId: req.auth.storeId,
            orderId: cr.orderId,
            approverUser: req.currentUser,
            deviceId: req.auth.deviceId,
            reason: cr.reason,
            now
          });
          order = cancelled.order;
        } else {
          const existingOrder = await tx.order.findUnique({ where: { id: cr.orderId } });
          if (existingOrder && existingOrder.status === 'pending_cancel') {
            order = await tx.order.update({
              where: { id: existingOrder.id },
              data: {
                status: existingOrder.completedAt ? 'completed' : 'open',
                updatedAt: now
              },
              include: ORDER_INCLUDE
            });
          }
        }

        return { cancelRequest: updatedCr, order };
      });

      if (result.order) {
        await appendSyncChange(prisma, {
          storeId: req.auth.storeId,
          entityType: 'order',
          entityId: result.order.id,
          action: 'upsert',
          payload: formatOrder(result.order, 'owner'),
          deviceId: req.auth.deviceId,
          now
        });
      }

      if (fcm) {
        const requesterDevices = await prisma.device.findMany({
          where: { storeId: req.auth.storeId, userId: result.cancelRequest.requestedById, revokedAt: null }
        });
        const tokens = requesterDevices.map((d) => d.fcmToken).filter(Boolean);
        if (tokens.length > 0) {
          const approved = result.cancelRequest.status === 'approved';
          await fcm.sendToTokens(
            tokens,
            {
              title: approved ? 'Pembatalan Disetujui' : 'Pembatalan Ditolak',
              body: `Pengajuan batal pesanan Anda ${approved ? 'disetujui' : 'ditolak'}.`
            },
            {
              type: 'cancel_request_decided',
              cancelRequestId: result.cancelRequest.id,
              orderId: result.cancelRequest.orderId,
              status: result.cancelRequest.status
            }
          );
        }
      }

      if (io) io.to(`store:${req.auth.storeId}`).emit('cancel_request:decided', { cancelRequest: result.cancelRequest });

      res.status(200).json({
        cancelRequest: result.cancelRequest,
        order: result.order ? formatOrder(result.order, req.auth.role) : null
      });
    })
  );

  return router;
}

module.exports = { createOrdersRouter, createCancelRequestsRouter };
