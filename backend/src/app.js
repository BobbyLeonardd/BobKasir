const path = require('node:path');
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');

const { loadEnv } = require('./config/env');
const { AppError, errorMiddleware } = require('./lib/errors');
const { createAuthMiddleware } = require('./middleware/auth');
const { requireWritableSubscription } = require('./middleware/subscription');
const { createAuthRouter } = require('./modules/auth/auth.routes');
const { createAccountRouter } = require('./modules/account/account.routes');
const { createStaffRouter, createDevicesRouter } = require('./modules/staff/staff.routes');
const {
  createSubscriptionsRouter,
  createDokuWebhookRouter
} = require('./modules/subscriptions/subscriptions.routes');
const {
  createSettingsRouter,
  createReceiptSettingsRouter,
  createStoreRouter
} = require('./modules/settings/settings.routes');
const { createUploadsRouter } = require('./modules/uploads/uploads.routes');
const { createAuditRouter } = require('./modules/audit/audit.routes');
const {
  createCategoriesRouter,
  createVariantGroupsRouter,
  createProductsRouter
} = require('./modules/catalog/catalog.routes');
const { createShiftsRouter } = require('./modules/shifts/shifts.routes');
const { createReservationsRouter } = require('./modules/reservations/reservations.routes');
const { createOrdersRouter, createCancelRequestsRouter } = require('./modules/orders/orders.routes');
const { createSyncRouter } = require('./modules/sync/sync.routes');
const { createReportsRouter } = require('./modules/reports/reports.routes');
const { createWebRouter } = require('./modules/web/web.routes');

function createApp(deps = {}) {
  const cfg = deps.cfg || loadEnv();
  const clock = deps.clock || (() => new Date());
  const prisma = deps.prisma;
  const mailer = deps.mailer;
  const doku = deps.doku;
  const fcm = deps.fcm;
  const googleVerifier = deps.googleVerifier;
  const storage = deps.storage;
  const io = deps.io || null;

  const app = express();
  app.use(
    helmet({
      contentSecurityPolicy: {
        directives: {
          defaultSrc: ["'self'"],
          styleSrc: ["'self'", "'unsafe-inline'", 'https://fonts.googleapis.com'],
          fontSrc: ["'self'", 'https://fonts.gstatic.com'],
          scriptSrc: ["'self'", "'unsafe-inline'"],
          imgSrc: ["'self'", 'data:']
        }
      }
    })
  );
  app.use(
    cors({
      origin: cfg.corsOrigins === '*' ? true : cfg.corsOrigins.split(',').map((s) => s.trim()),
      credentials: cfg.corsOrigins !== '*'
    })
  );
  app.use(
    express.json({
      limit: '2mb',
      verify: (req, _res, buf) => {
        req.rawBody = buf.toString('utf8');
      }
    })
  );
  app.use(express.urlencoded({ extended: false }));

  if (storage && storage.localBaseDir) {
    app.use('/uploads', express.static(path.resolve(storage.localBaseDir)));
  }

  app.get('/health', (_req, res) => {
    res.status(200).json({ ok: true, timezone: 'Asia/Jakarta', time: clock().toISOString() });
  });

  const authMiddleware = createAuthMiddleware({ cfg, prisma, clock });
  const writableMiddleware = requireWritableSubscription({ prisma, clock });

  app.use('/api/auth', createAuthRouter({ prisma, cfg, mailer, googleVerifier, clock, authMiddleware }));
  app.use('/api/account', createAccountRouter({ prisma, cfg, mailer, clock, authMiddleware }));
  app.use('/api/staff', createStaffRouter({ prisma, cfg, mailer, io, clock, authMiddleware, writableMiddleware }));
  app.use('/api/devices', createDevicesRouter({ prisma, io, clock, authMiddleware }));
  app.use('/api/subscriptions', createSubscriptionsRouter({ prisma, cfg, doku, clock, authMiddleware }));
  app.use('/api/settings', createSettingsRouter({ prisma, io, clock, authMiddleware, writableMiddleware }));
  app.use(
    '/api/receipt-settings',
    createReceiptSettingsRouter({ prisma, io, clock, authMiddleware, writableMiddleware })
  );
  app.use('/api/store', createStoreRouter({ prisma, cfg, mailer, io, clock, authMiddleware }));
  app.use('/api/uploads', createUploadsRouter({ storage, authMiddleware, writableMiddleware }));
  app.use('/api/audit-logs', createAuditRouter({ prisma, authMiddleware }));
  app.use('/api/categories', createCategoriesRouter({ prisma, io, clock, authMiddleware, writableMiddleware }));
  app.use(
    '/api/variant-groups',
    createVariantGroupsRouter({ prisma, io, clock, authMiddleware, writableMiddleware })
  );
  app.use('/api/products', createProductsRouter({ prisma, io, clock, authMiddleware, writableMiddleware }));
  app.use('/api/shifts', createShiftsRouter({ prisma, fcm, io, clock, authMiddleware, writableMiddleware }));
  app.use(
    '/api/reservations',
    createReservationsRouter({ prisma, cfg, io, clock, authMiddleware, writableMiddleware })
  );
  app.use('/api/orders', createOrdersRouter({ prisma, cfg, fcm, io, clock, authMiddleware, writableMiddleware }));
  app.use(
    '/api/cancel-requests',
    createCancelRequestsRouter({ prisma, fcm, io, clock, authMiddleware, writableMiddleware })
  );
  app.use('/api/sync', createSyncRouter({ prisma, cfg, fcm, io, clock, authMiddleware }));
  app.use('/api/reports', createReportsRouter({ prisma, clock, authMiddleware }));

  const dokuWebhookRouter = createDokuWebhookRouter({ prisma, cfg, doku, fcm, io, clock });
  app.use('/api/webhooks/doku', dokuWebhookRouter);
  app.use('/v1.0/qr/qr-mpm-notify', dokuWebhookRouter);
  app.use('/', createWebRouter({ prisma, cfg, mailer, io, clock }));

  app.use((_req, _res, next) => {
    next(new AppError(404, 'NOT_FOUND', 'Endpoint tidak ditemukan.'));
  });
  app.use(errorMiddleware);

  return app;
}

module.exports = { createApp };
