const { AppError, asyncHandler } = require('../lib/errors');
const { verifyAccessToken } = require('../lib/crypto');

function createAuthMiddleware({ cfg, prisma, clock = () => new Date() }) {
  return asyncHandler(async (req, _res, next) => {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7).trim() : '';
    if (!token) {
      throw new AppError(401, 'UNAUTHORIZED', 'Token autentikasi wajib dikirim.');
    }

    let payload;
    try {
      payload = verifyAccessToken(token, cfg);
    } catch {
      throw new AppError(401, 'INVALID_TOKEN', 'Sesi tidak valid atau sudah kedaluwarsa.');
    }

    const user = await prisma.user.findUnique({ where: { id: payload.userId } });
    if (!user || user.storeId !== payload.storeId || user.status !== 'active') {
      throw new AppError(401, 'ACCOUNT_INACTIVE', 'Akun tidak aktif atau sudah dicabut.');
    }

    const device = payload.deviceId
      ? await prisma.device.findUnique({ where: { id: payload.deviceId } })
      : null;
    if (!device || device.storeId !== user.storeId || device.revokedAt) {
      throw new AppError(401, 'DEVICE_REVOKED', 'Perangkat telah dikeluarkan. Silakan login ulang.');
    }

    const store = await prisma.store.findUnique({ where: { id: user.storeId } });
    if (!store || store.status === 'deleted') {
      throw new AppError(401, 'STORE_UNAVAILABLE', 'Toko tidak ditemukan.');
    }

    await prisma.device.update({
      where: { id: device.id },
      data: { lastSeenAt: clock() }
    });

    req.auth = {
      userId: user.id,
      storeId: user.storeId,
      role: user.role,
      deviceId: device.id,
      deviceCode: device.deviceCode
    };
    req.currentUser = user;
    req.currentDevice = device;
    req.currentStore = store;
    next();
  });
}

module.exports = { createAuthMiddleware };
