const { AppError, asyncHandler } = require('../lib/errors');
const { signSubscriptionToken } = require('../lib/crypto');

const DAY_MS = 24 * 60 * 60 * 1000;

function computeSubscriptionState(subscription, now = new Date()) {
  if (!subscription) {
    return {
      plan: 'none',
      status: 'locked',
      trialStartedAt: null,
      expiresAt: now.toISOString(),
      graceEndsAt: now.toISOString(),
      daysRemaining: 0,
      isGrace: false,
      isLocked: true
    };
  }

  const expiresAt = new Date(subscription.expiresAt);
  const graceDays = Number(subscription.graceDays ?? 2);
  const graceEndsAt = new Date(expiresAt.getTime() + graceDays * DAY_MS);

  let status;
  if (now.getTime() <= expiresAt.getTime()) {
    status = subscription.plan === 'trial' ? 'trial' : 'active';
  } else if (now.getTime() <= graceEndsAt.getTime()) {
    status = 'grace';
  } else {
    status = 'locked';
  }

  const msLeft = Math.max(0, expiresAt.getTime() - now.getTime());
  const daysRemaining = Math.ceil(msLeft / DAY_MS);

  return {
    plan: subscription.plan,
    status,
    trialStartedAt: subscription.trialStartedAt ? new Date(subscription.trialStartedAt).toISOString() : null,
    expiresAt: expiresAt.toISOString(),
    graceEndsAt: graceEndsAt.toISOString(),
    daysRemaining,
    isGrace: status === 'grace',
    isLocked: status === 'locked'
  };
}

function issueSubscriptionToken(store, subscription, cfg, now = new Date()) {
  const state = computeSubscriptionState(subscription, now);
  return signSubscriptionToken(
    {
      storeId: store.id,
      plan: state.plan,
      status: state.status,
      trialStartedAt: state.trialStartedAt,
      expiresAt: state.expiresAt,
      graceEndsAt: state.graceEndsAt,
      maxOfflineDays: 3,
      issuedAt: now.toISOString()
    },
    cfg
  );
}

function requireWritableSubscription({ prisma, clock = () => new Date() }) {
  return asyncHandler(async (req, _res, next) => {
    const store = req.currentStore || (await prisma.store.findUnique({ where: { id: req.auth.storeId } }));
    if (!store) {
      throw new AppError(404, 'STORE_NOT_FOUND', 'Toko tidak ditemukan.');
    }
    if (store.status === 'pending_deletion') {
      throw new AppError(403, 'STORE_PENDING_DELETION', 'Toko sedang dalam masa tunggu penghapusan 14 hari.');
    }

    const sub = await prisma.subscription.findUnique({ where: { storeId: req.auth.storeId } });
    const state = computeSubscriptionState(sub, clock());
    if (state.isLocked) {
      throw new AppError(402, 'SUBSCRIPTION_LOCKED', 'Masa aktif trial atau langganan telah berakhir. Perpanjang langganan untuk melanjutkan.');
    }
    req.subscriptionState = state;
    next();
  });
}

module.exports = {
  DAY_MS,
  computeSubscriptionState,
  issueSubscriptionToken,
  requireWritableSubscription
};
