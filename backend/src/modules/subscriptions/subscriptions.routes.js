const express = require('express');
const { z } = require('zod');
const { asyncHandler } = require('../../lib/errors');
const { validate } = require('../../middleware/validate');
const { requireRole } = require('../../middleware/rbac');
const { computeSubscriptionState, issueSubscriptionToken } = require('../../middleware/subscription');
const { checkoutSubscription, processDokuWebhook } = require('./subscriptions.service');

function createSubscriptionsRouter({ prisma, cfg, doku, clock = () => new Date(), authMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/current',
    asyncHandler(async (req, res) => {
      const now = clock();
      const sub = await prisma.subscription.findUnique({ where: { storeId: req.auth.storeId } });
      res.status(200).json({
        subscription: computeSubscriptionState(sub, now),
        subscriptionToken: issueSubscriptionToken(req.currentStore, sub, cfg, now)
      });
    })
  );

  router.get(
    '/payments',
    requireRole('owner'),
    asyncHandler(async (req, res) => {
      const payments = await prisma.subscriptionPayment.findMany({
        where: { storeId: req.auth.storeId },
        orderBy: { createdAt: 'desc' }
      });
      res.status(200).json({ payments });
    })
  );

  router.post(
    '/checkout',
    requireRole('owner'),
    validate(z.object({ plan: z.enum(['weekly', 'monthly']) })),
    asyncHandler(async (req, res) => {
      const result = await checkoutSubscription({
        prisma,
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        plan: req.body.plan,
        doku,
        cfg,
        now: clock()
      });
      res.status(201).json(result);
    })
  );

  return router;
}

function createDokuWebhookRouter({ prisma, cfg, doku, fcm, io, clock = () => new Date() }) {
  const router = express.Router();

  router.post(
    '/',
    asyncHandler(async (req, res) => {
      const rawBody = req.rawBody !== undefined ? req.rawBody : JSON.stringify(req.body || {});
      const endpointPath = req.originalUrl.split('?')[0];
      const result = await processDokuWebhook({
        prisma,
        doku,
        cfg,
        headers: req.headers,
        rawBody,
        endpointPath,
        body: req.body || {},
        fcm,
        io,
        now: clock()
      });
      res.status(200).json({
        responseCode: '2005200',
        responseMessage: 'Successful',
        alreadyProcessed: Boolean(result.alreadyProcessed)
      });
    })
  );

  return router;
}

module.exports = { createSubscriptionsRouter, createDokuWebhookRouter };
