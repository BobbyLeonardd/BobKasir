const bcrypt = require('bcrypt');
const { AppError } = require('../../lib/errors');
const {
  generateOtpCode,
  hashOtp,
  hashSha256,
  createOfflinePinVerifier,
  signAccessToken,
  signRefreshToken
} = require('../../lib/crypto');
const { computeSubscriptionState, issueSubscriptionToken, DAY_MS } = require('../../middleware/subscription');

const OTP_TTL_MS = 10 * 60 * 1000;
const OTP_COOLDOWN_MS = 60 * 1000;
const OTP_MAX_PER_HOUR = 5;
const OTP_MAX_ATTEMPTS = 5;

function sanitizeUser(user) {
  if (!user) return null;
  return {
    id: user.id,
    storeId: user.storeId,
    name: user.name,
    email: user.email,
    role: user.role,
    status: user.status,
    avatarUrl: user.avatarUrl || null,
    hasPassword: Boolean(user.passwordHash),
    hasPin: Boolean(user.pinHash),
    emailVerifiedAt: user.emailVerifiedAt || null
  };
}

function sanitizeDevice(device) {
  if (!device) return null;
  return {
    id: device.id,
    storeId: device.storeId,
    userId: device.userId,
    deviceName: device.deviceName,
    deviceCode: device.deviceCode,
    lastSeenAt: device.lastSeenAt,
    revokedAt: device.revokedAt || null
  };
}

function indexToDeviceCode(index) {
  let n = index;
  let code = '';
  do {
    code = String.fromCharCode(65 + (n % 26)) + code;
    n = Math.floor(n / 26) - 1;
  } while (n >= 0);
  return code;
}

async function recordAuditLog(prisma, { storeId, userId, deviceId = null, action, entityType, entityId, details = {}, now = new Date() }) {
  return prisma.auditLog.create({
    data: {
      storeId,
      userId,
      deviceId,
      action,
      entityType,
      entityId: String(entityId),
      details,
      createdAt: now
    }
  });
}

async function issueOtp(prisma, { storeId = null, userId = null, email, purpose, name, cfg, mailer, now = new Date() }) {
  const normalizedEmail = email.toLowerCase();
  const oneHourAgo = new Date(now.getTime() - 60 * 60 * 1000);

  const recent = await prisma.otpCode.findMany({
    where: {
      email: normalizedEmail,
      createdAt: { gte: oneHourAgo }
    },
    orderBy: { createdAt: 'desc' }
  });

  if (recent.length >= OTP_MAX_PER_HOUR) {
    throw new AppError(429, 'OTP_HOURLY_LIMIT', 'Batas kirim OTP maksimal 5 kali per jam tercapai.');
  }

  const latestSamePurpose = recent.find((o) => o.purpose === purpose);
  if (latestSamePurpose && now.getTime() - new Date(latestSamePurpose.createdAt).getTime() < OTP_COOLDOWN_MS) {
    throw new AppError(429, 'OTP_COOLDOWN', 'Tunggu 60 detik sebelum mengirim ulang OTP.');
  }

  const code = generateOtpCode();
  await prisma.otpCode.create({
    data: {
      storeId,
      userId,
      email: normalizedEmail,
      purpose,
      codeHash: hashOtp(code, cfg.otpSecret),
      attempts: 0,
      expiresAt: new Date(now.getTime() + OTP_TTL_MS),
      createdAt: now
    }
  });

  await mailer.sendOtpEmail({ to: normalizedEmail, purpose, code, name });
  return { sent: true };
}

async function verifyAndConsumeOtp(prisma, { email, purpose, code, cfg, now = new Date() }) {
  const normalizedEmail = email.toLowerCase();
  const latest = await prisma.otpCode.findFirst({
    where: {
      email: normalizedEmail,
      purpose,
      consumedAt: null
    },
    orderBy: { createdAt: 'desc' }
  });

  if (!latest) {
    throw new AppError(400, 'OTP_NOT_FOUND', 'Kode OTP tidak ditemukan atau sudah dipakai.');
  }
  if (new Date(latest.expiresAt).getTime() < now.getTime()) {
    throw new AppError(400, 'OTP_EXPIRED', 'Kode OTP sudah kedaluwarsa.');
  }
  if (latest.attempts >= OTP_MAX_ATTEMPTS) {
    throw new AppError(400, 'OTP_MAX_ATTEMPTS', 'Kode OTP hangus karena 5 kali salah.');
  }

  const candidateHash = hashOtp(code, cfg.otpSecret);
  if (candidateHash !== latest.codeHash) {
    const updated = await prisma.otpCode.updateMany({
      where: { id: latest.id, consumedAt: null, attempts: { lt: OTP_MAX_ATTEMPTS } },
      data: { attempts: { increment: 1 } }
    });
    if (updated.count === 0) {
      throw new AppError(400, 'OTP_MAX_ATTEMPTS', 'Kode OTP hangus karena 5 kali salah.');
    }
    throw new AppError(400, 'OTP_INVALID', 'Kode OTP salah.');
  }

  const consumed = await prisma.otpCode.updateMany({
    where: { id: latest.id, consumedAt: null, attempts: { lt: OTP_MAX_ATTEMPTS } },
    data: { consumedAt: now }
  });
  if (consumed.count === 0) {
    throw new AppError(400, 'OTP_NOT_FOUND', 'Kode OTP tidak ditemukan atau sudah dipakai.');
  }
  return latest;
}

async function registerOrUpdateDevice(prisma, { storeId, userId, deviceName, deviceFingerprint, fcmToken = null, cfg, now = new Date() }) {
  const existing = await prisma.device.findFirst({
    where: { storeId, deviceFingerprint }
  });

  let device;
  if (existing) {
    device = await prisma.device.update({
      where: { id: existing.id },
      data: {
        userId,
        deviceName,
        revokedAt: null,
        lastSeenAt: now,
        ...(fcmToken !== undefined && fcmToken !== null ? { fcmToken } : {})
      }
    });
  } else {
    const storeDevices = await prisma.device.findMany({ where: { storeId } });
    const deviceCode = indexToDeviceCode(storeDevices.length);
    device = await prisma.device.create({
      data: {
        storeId,
        userId,
        deviceName,
        deviceCode,
        deviceFingerprint,
        fcmToken,
        lastSeenAt: now
      }
    });
  }

  const refreshToken = signRefreshToken(
    { userId, storeId, deviceId: device.id },
    cfg
  );
  device = await prisma.device.update({
    where: { id: device.id },
    data: { refreshTokenHash: hashSha256(refreshToken) }
  });

  return { device, refreshToken };
}

async function grantTrialOrLocked(prisma, { storeId, email, deviceFingerprint, now = new Date() }) {
  const emailHash = hashSha256(email.toLowerCase());
  const fpHash = hashSha256(deviceFingerprint);

  const claimed = await prisma.trialClaim.findFirst({
    where: {
      OR: [{ emailHash }, { deviceFingerprintHash: fpHash }]
    }
  });

  if (claimed) {
    const [hasEmail, hasDevice] = await Promise.all([
      prisma.trialClaim.findFirst({ where: { emailHash } }),
      prisma.trialClaim.findFirst({ where: { deviceFingerprintHash: fpHash } })
    ]);
    if (!hasEmail) {
      await prisma.trialClaim.create({ data: { emailHash, deviceFingerprintHash: null, claimedAt: now } });
    } else if (!hasDevice) {
      await prisma.trialClaim.create({ data: { emailHash: null, deviceFingerprintHash: fpHash, claimedAt: now } });
    }

    // Returning email or device starts with expired zero grace so trial cannot be re-claimed.
    return prisma.subscription.create({
      data: {
        storeId,
        plan: 'trial',
        trialStartedAt: now,
        expiresAt: new Date(now.getTime() - 1000),
        graceDays: 0
      }
    });
  }

  await prisma.trialClaim.create({ data: { emailHash, deviceFingerprintHash: fpHash, claimedAt: now } });

  return prisma.subscription.create({
    data: {
      storeId,
      plan: 'trial',
      trialStartedAt: now,
      expiresAt: new Date(now.getTime() + 7 * DAY_MS),
      graceDays: 2
    }
  });
}

async function ensureStoreDefaults(prisma, { storeId, storeName }) {
  await prisma.storeSettings.upsert({
    where: { storeId },
    update: {},
    create: { storeId }
  });
  await prisma.receiptSettings.upsert({
    where: { storeId },
    update: {},
    create: { storeId, headerStoreName: storeName }
  });
}

async function buildSessionResponse(prisma, { store, user, device, refreshToken, cfg, now = new Date() }) {
  const subscription = await prisma.subscription.findUnique({ where: { storeId: store.id } });
  const accessToken = signAccessToken(
    {
      userId: user.id,
      storeId: store.id,
      role: user.role,
      deviceId: device.id
    },
    cfg
  );
  const subState = computeSubscriptionState(subscription, now);
  const subscriptionToken = issueSubscriptionToken(store, subscription, cfg, now);

  return {
    user: sanitizeUser(user),
    store: {
      id: store.id,
      name: store.name,
      status: store.status
    },
    device: sanitizeDevice(device),
    accessToken,
    refreshToken,
    subscription: subState,
    subscriptionToken
  };
}

async function setPasswordAndPinData({ password, pin, rounds }) {
  const out = {};
  if (password) out.passwordHash = await bcrypt.hash(password, rounds);
  if (pin) {
    out.pinHash = await bcrypt.hash(pin, rounds);
    out.pinOfflineVerifier = createOfflinePinVerifier(pin);
  }
  return out;
}

module.exports = {
  sanitizeUser,
  sanitizeDevice,
  recordAuditLog,
  issueOtp,
  verifyAndConsumeOtp,
  registerOrUpdateDevice,
  grantTrialOrLocked,
  ensureStoreDefaults,
  buildSessionResponse,
  setPasswordAndPinData
};
