const http = require('node:http');
const { PrismaClient } = require('@prisma/client');

const { loadEnv } = require('./config/env');
const { createApp } = require('./app');
const { createMailer } = require('./adapters/mailer');
const { createDokuClient } = require('./adapters/doku');
const { createFcmClient } = require('./adapters/fcm');
const { createStorage } = require('./adapters/storage');
const { createGoogleVerifier } = require('./adapters/googleAuth');
const { attachSocketServer } = require('./realtime/socket');
const { startScheduler } = require('./jobs/scheduler');

async function bootstrap() {
  const cfg = loadEnv();
  const prisma = new PrismaClient();
  const mailer = createMailer(cfg);
  const doku = createDokuClient(cfg);
  const fcm = createFcmClient(cfg);
  const storage = createStorage(cfg);
  const googleVerifier = createGoogleVerifier(cfg);

  const server = http.createServer();
  const io = attachSocketServer(server, { cfg, prisma });
  const app = createApp({
    cfg,
    prisma,
    mailer,
    doku,
    fcm,
    storage,
    googleVerifier,
    io
  });
  server.on('request', app);

  const stopScheduler = startScheduler({ prisma, mailer, fcm });

  server.listen(cfg.port, () => {
    console.log(`BobKasir backend berjalan di port ${cfg.port} (WIB / Asia/Jakarta)`);
  });

  const shutdown = async () => {
    stopScheduler();
    io.close();
    server.close(async () => {
      await prisma.$disconnect();
      process.exit(0);
    });
  };
  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

if (require.main === module) {
  bootstrap().catch((err) => {
    console.error('Gagal memulai BobKasir server:', err);
    process.exit(1);
  });
}

module.exports = { bootstrap };
