const { DAY_MS } = require('../middleware/subscription');
const { purgeExpiredStores } = require('../modules/settings/settings.routes');

const STAGE_RANK = { none: 0, h3: 1, h1: 2, h0: 3 };

function resolveReminderStage(subscription, now) {
  const expiresMs = new Date(subscription.expiresAt).getTime();
  const graceEndsMs = expiresMs + Number(subscription.graceDays ?? 2) * DAY_MS;
  const nowMs = now.getTime();
  const msLeft = expiresMs - nowMs;

  if (nowMs >= expiresMs && nowMs <= graceEndsMs) return 'h0';
  if (msLeft > 0 && msLeft <= 1 * DAY_MS) return 'h1';
  if (msLeft > 1 * DAY_MS && msLeft <= 3 * DAY_MS) return 'h3';
  return null;
}

async function getOwnerDevices(prisma, storeId) {
  const owners = await prisma.user.findMany({
    where: { storeId, role: 'owner', status: 'active' }
  });
  const ownerIds = owners.map((o) => o.id);
  if (ownerIds.length === 0) return { owners, ownerIds, tokens: [] };
  const devices = await prisma.device.findMany({
    where: { storeId, revokedAt: null, userId: { in: ownerIds } }
  });
  return {
    owners,
    ownerIds,
    tokens: devices.map((d) => d.fcmToken).filter(Boolean)
  };
}

async function sendHourlyTransactionDigests({ prisma, fcm, now }) {
  if (!fcm) return 0;
  const hourlyStores = await prisma.storeSettings.findMany({
    where: { txNotifMode: 'hourly' }
  });
  if (hourlyStores.length === 0) return 0;

  const hourEndMs = Math.floor(now.getTime() / (60 * 60 * 1000)) * 60 * 60 * 1000;
  const hourEnd = new Date(hourEndMs);
  const hourStart = new Date(hourEndMs - 60 * 60 * 1000);
  let sentCount = 0;

  for (const settings of hourlyStores) {
    const store = await prisma.store.findUnique({ where: { id: settings.storeId } });
    if (!store || store.status !== 'active') continue;

    const bucketId = `${settings.storeId}:${hourStart.toISOString()}`;
    const already = await prisma.auditLog.findFirst({
      where: { storeId: settings.storeId, action: 'HOURLY_TX_DIGEST', entityId: bucketId }
    });
    if (already) continue;

    const orders = await prisma.order.findMany({
      where: {
        storeId: settings.storeId,
        status: 'completed',
        completedAt: { gte: hourStart, lt: hourEnd }
      }
    });
    if (orders.length === 0) continue;

    const { ownerIds, tokens } = await getOwnerDevices(prisma, settings.storeId);
    if (ownerIds.length === 0) continue;

    const totalAmount = orders.reduce((sum, o) => sum + Number(o.totalAmount || 0), 0);
    if (tokens.length > 0) {
      await fcm.sendToTokens(
        tokens,
        {
          title: `Ringkasan Per Jam - ${store.name}`,
          body: `${orders.length} transaksi selesai senilai Rp ${totalAmount.toLocaleString('id-ID')}`
        },
        {
          type: 'hourly_tx_digest',
          storeId: settings.storeId,
          count: String(orders.length),
          totalAmount: String(totalAmount)
        }
      );
    }

    await prisma.auditLog.create({
      data: {
        storeId: settings.storeId,
        userId: ownerIds[0],
        action: 'HOURLY_TX_DIGEST',
        entityType: 'store',
        entityId: bucketId,
        details: {
          count: orders.length,
          totalAmount,
          hourStart: hourStart.toISOString(),
          hourEnd: hourEnd.toISOString()
        },
        createdAt: now
      }
    });
    sentCount += 1;
  }

  return sentCount;
}

async function runScheduledTasks({ prisma, mailer, fcm, now = new Date() }) {
  const subscriptions = await prisma.subscription.findMany({
    include: { store: true }
  });

  let remindersSent = 0;
  for (const sub of subscriptions) {
    if (!sub.store || sub.store.status !== 'active') continue;

    const targetStage = resolveReminderStage(sub, now);
    if (!targetStage) continue;

    const currentRank = STAGE_RANK[sub.lastReminderStage || 'none'] ?? 0;
    if (STAGE_RANK[targetStage] <= currentRank) continue;

    const { owners, ownerIds, tokens } = await getOwnerDevices(prisma, sub.storeId);

    for (const owner of owners) {
      if (mailer) {
        await mailer.sendSubscriptionReminder({
          to: owner.email,
          storeName: sub.store.name,
          stage: targetStage,
          expiresAt: new Date(sub.expiresAt)
        });
      }
    }

    if (fcm && ownerIds.length > 0) {
      const label = targetStage === 'h3' ? '3 hari lagi' : targetStage === 'h1' ? 'besok' : 'hari ini';
      await fcm.sendToTokens(
        tokens,
        {
          title: 'Pengingat Langganan BobKasir',
          body: `Langganan ${sub.store.name} berakhir ${label}. Perpanjang agar kasir tetap aktif.`
        },
        { type: 'subscription_reminder', stage: targetStage, storeId: sub.storeId }
      );
    }

    await prisma.subscription.update({
      where: { id: sub.id },
      data: { lastReminderStage: targetStage }
    });
    remindersSent += 1;
  }

  const purgedStores = await purgeExpiredStores({ prisma, now });
  const hourlyDigestsSent = await sendHourlyTransactionDigests({ prisma, fcm, now });
  return { remindersSent, purgedStores, hourlyDigestsSent };
}

function startScheduler({ prisma, mailer, fcm, intervalMs = 15 * 60 * 1000 }) {
  const timer = setInterval(() => {
    runScheduledTasks({ prisma, mailer, fcm, now: new Date() }).catch((err) => {
      console.error('Scheduler error:', err);
    });
  }, intervalMs);
  if (typeof timer.unref === 'function') timer.unref();
  return () => clearInterval(timer);
}

module.exports = { runScheduledTasks, startScheduler };
