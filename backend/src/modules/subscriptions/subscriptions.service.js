const crypto = require('node:crypto');
const { AppError } = require('../../lib/errors');
const { formatStoreDateKey } = require('../../lib/timezone');
const { DAY_MS, computeSubscriptionState, issueSubscriptionToken } = require('../../middleware/subscription');
const { recordAuditLog } = require('../auth/auth.service');

const SUBSCRIPTION_PLANS = {
  weekly: { plan: 'weekly', amount: 45000, durationDays: 7 },
  monthly: { plan: 'monthly', amount: 150000, durationDays: 30 }
};

async function checkoutSubscription({ prisma, storeId, userId, deviceId, plan, doku, cfg, now = new Date() }) {
  const planCfg = SUBSCRIPTION_PLANS[plan];
  if (!planCfg) {
    throw new AppError(400, 'INVALID_PLAN', 'Paket langganan harus weekly atau monthly.');
  }

  const dateKey = formatStoreDateKey(now, 'Asia/Jakarta').replace(/-/g, '');
  const suffix = crypto.randomBytes(3).toString('hex').toUpperCase();
  const invoiceNumber = `BOB-${dateKey}-${suffix}`;

  const qris = await doku.createDynamicQris({
    invoiceNumber,
    amount: planCfg.amount,
    validityMinutes: 60,
    now
  });

  const payment = await prisma.subscriptionPayment.create({
    data: {
      storeId,
      invoiceNumber,
      plan: planCfg.plan,
      amount: planCfg.amount,
      status: 'pending',
      referenceNo: qris.referenceNo,
      qrisString: qris.qrString,
      qrisUrl: qris.qrisUrl,
      dokuRaw: qris.raw,
      expiresAt: qris.expiresAt,
      createdAt: now
    }
  });

  await recordAuditLog(prisma, {
    storeId,
    userId,
    deviceId,
    action: 'SUBSCRIPTION_CHECKOUT',
    entityType: 'subscription_payment',
    entityId: payment.id,
    details: { plan: planCfg.plan, amount: planCfg.amount, invoiceNumber },
    now
  });

  return { payment };
}

async function processDokuWebhook({ prisma, doku, cfg, headers, rawBody, endpointPath, body, fcm, io, now = new Date() }) {
  const validSig = doku.verifyWebhookSignature({ headers, rawBody, endpointPath });
  if (!validSig) {
    throw new AppError(401, 'INVALID_WEBHOOK_SIGNATURE', 'Tanda tangan webhook DOKU tidak valid.');
  }

  const invoiceNumber = body.originalPartnerReferenceNo || body.partnerReferenceNo;
  if (!invoiceNumber) {
    throw new AppError(400, 'MISSING_INVOICE', 'originalPartnerReferenceNo wajib dikirim.');
  }

  const txStatus = String(body.latestTransactionStatus || body.transactionStatus || '');
  const isSuccess = txStatus === '00' || txStatus.toUpperCase() === 'SUCCESS';

  const result = await prisma.$transaction(async (tx) => {
    const payment = await tx.subscriptionPayment.findUnique({ where: { invoiceNumber } });
    if (!payment) {
      throw new AppError(404, 'PAYMENT_NOT_FOUND', 'Tagihan langganan tidak ditemukan.');
    }

    if (payment.status === 'paid') {
      const sub = payment.storeId
        ? await tx.subscription.findUnique({ where: { storeId: payment.storeId } })
        : null;
      return { alreadyProcessed: true, payment, subscription: sub };
    }

    if (!isSuccess) {
      const failedStatus = ['05', '06', 'FAILED', 'EXPIRED'].includes(txStatus.toUpperCase())
        ? 'failed'
        : payment.status;
      const updatedPay = await tx.subscriptionPayment.update({
        where: { id: payment.id },
        data: { status: failedStatus, dokuRaw: body }
      });
      return { alreadyProcessed: false, ignored: true, payment: updatedPay, subscription: null };
    }

    if (body.amount && body.amount.value !== undefined && body.amount.value !== null) {
      const receivedAmount = Number(body.amount.value);
      if (!Number.isFinite(receivedAmount) || Math.round(receivedAmount) !== Number(payment.amount)) {
        throw new AppError(400, 'AMOUNT_MISMATCH', 'Nominal pembayaran DOKU tidak sesuai tagihan.');
      }
    }

    const claimed = await tx.subscriptionPayment.updateMany({
      where: { id: payment.id, status: { not: 'paid' } },
      data: {
        status: 'paid',
        paidAt: now,
        referenceNo: body.originalReferenceNo || payment.referenceNo,
        dokuRaw: body
      }
    });
    if (claimed.count === 0) {
      const sub = payment.storeId
        ? await tx.subscription.findUnique({ where: { storeId: payment.storeId } })
        : null;
      return { alreadyProcessed: true, payment, subscription: sub };
    }

    const planCfg = SUBSCRIPTION_PLANS[payment.plan] || SUBSCRIPTION_PLANS.monthly;
    const paidPayment = await tx.subscriptionPayment.findUnique({ where: { id: payment.id } });

    let updatedSub = null;
    if (payment.storeId) {
      const currentSub = await tx.subscription.findUnique({ where: { storeId: payment.storeId } });
      const baseMs = currentSub
        ? Math.max(now.getTime(), new Date(currentSub.expiresAt).getTime())
        : now.getTime();
      const nextExpiresAt = new Date(baseMs + planCfg.durationDays * DAY_MS);

      updatedSub = await tx.subscription.upsert({
        where: { storeId: payment.storeId },
        update: {
          plan: planCfg.plan,
          expiresAt: nextExpiresAt,
          graceDays: 2,
          lastReminderStage: 'none'
        },
        create: {
          storeId: payment.storeId,
          plan: planCfg.plan,
          trialStartedAt: now,
          expiresAt: nextExpiresAt,
          graceDays: 2,
          lastReminderStage: 'none'
        }
      });
    }

    return { alreadyProcessed: false, ignored: false, payment: paidPayment, subscription: updatedSub };
  });

  if (!result.alreadyProcessed && !result.ignored && result.payment.storeId && result.subscription) {
    const store = await prisma.store.findUnique({ where: { id: result.payment.storeId } });
    const subState = computeSubscriptionState(result.subscription, now);
    const subscriptionToken = store ? issueSubscriptionToken(store, result.subscription, cfg, now) : null;

    if (io) {
      io.to(`store:${result.payment.storeId}`).emit('subscription:updated', {
        subscription: subState,
        subscriptionToken,
        invoiceNumber: result.payment.invoiceNumber
      });
    }

    if (fcm) {
      const owners = await prisma.user.findMany({
        where: { storeId: result.payment.storeId, role: 'owner', status: 'active' }
      });
      const ownerIds = owners.map((u) => u.id);
      if (ownerIds.length > 0) {
        const devices = await prisma.device.findMany({
          where: { storeId: result.payment.storeId, userId: { in: ownerIds }, revokedAt: null }
        });
        const tokens = devices.map((d) => d.fcmToken).filter(Boolean);
        await fcm.sendToTokens(
          tokens,
          {
            title: 'Langganan BobKasir Aktif',
            body: `Pembayaran ${result.payment.invoiceNumber} berhasil diverifikasi.`
          },
          {
            type: 'SUBSCRIPTION_ACTIVATED',
            storeId: result.payment.storeId,
            invoiceNumber: result.payment.invoiceNumber,
            expiresAt: result.subscription.expiresAt.toISOString()
          }
        );
      }
    }
  }

  return result;
}

module.exports = {
  SUBSCRIPTION_PLANS,
  checkoutSubscription,
  processDokuWebhook
};
