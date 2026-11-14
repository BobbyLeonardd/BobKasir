const { Server } = require('socket.io');
const { verifyAccessToken } = require('../lib/crypto');

function attachSocketServer(httpServer, { cfg, prisma }) {
  const io = new Server(httpServer, {
    cors: {
      origin: cfg.corsOrigins === '*' ? true : cfg.corsOrigins.split(',').map((s) => s.trim()),
      credentials: true
    }
  });

  io.use(async (socket, next) => {
    try {
      const rawAuth = socket.handshake.auth && socket.handshake.auth.token;
      const headerAuth = socket.handshake.headers && socket.handshake.headers.authorization;
      const token =
        rawAuth || (headerAuth && headerAuth.startsWith('Bearer ') ? headerAuth.slice(7).trim() : '');

      if (!token) return next(new Error('Token autentikasi dibutuhkan.'));
      const payload = verifyAccessToken(token, cfg);

      const user = await prisma.user.findUnique({ where: { id: payload.userId } });
      if (!user || user.status !== 'active' || user.storeId !== payload.storeId) {
        return next(new Error('Akun tidak aktif.'));
      }

      const device = payload.deviceId
        ? await prisma.device.findUnique({ where: { id: payload.deviceId } })
        : null;
      if (!device || device.revokedAt || device.storeId !== user.storeId) {
        return next(new Error('Perangkat telah dicabut.'));
      }

      const store = await prisma.store.findUnique({ where: { id: user.storeId } });
      if (!store || store.status === 'deleted') {
        return next(new Error('Toko tidak tersedia.'));
      }

      socket.data.auth = {
        userId: user.id,
        storeId: user.storeId,
        role: user.role,
        deviceId: device.id
      };
      return next();
    } catch {
      return next(new Error('Autentikasi socket gagal.'));
    }
  });

  io.on('connection', (socket) => {
    const { storeId, deviceId, userId } = socket.data.auth;
    socket.join(`store:${storeId}`);
    socket.join(`device:${deviceId}`);
    socket.join(`user:${userId}`);
  });

  return io;
}

module.exports = { attachSocketServer };
