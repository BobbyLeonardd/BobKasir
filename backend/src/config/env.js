const crypto = require('node:crypto');

let cachedDevEd25519Keys = null;

function getDevEd25519Keys() {
  if (!cachedDevEd25519Keys) {
    cachedDevEd25519Keys = crypto.generateKeyPairSync('ed25519', {
      publicKeyEncoding: { type: 'spki', format: 'pem' },
      privateKeyEncoding: { type: 'pkcs8', format: 'pem' }
    });
  }
  return cachedDevEd25519Keys;
}

function normalizePem(value) {
  if (!value) return '';
  return value.includes('\\n') ? value.replace(/\\n/g, '\n') : value;
}

function loadEnv(overrides = {}) {
  const source = { ...process.env, ...overrides };
  const nodeEnv = source.NODE_ENV || 'development';
  const isProd = nodeEnv === 'production';

  const accessSecret = source.JWT_ACCESS_SECRET || (isProd ? '' : 'dev-access-secret');
  const refreshSecret = source.JWT_REFRESH_SECRET || (isProd ? '' : 'dev-refresh-secret');
  const otpSecret = source.OTP_SECRET || (isProd ? '' : 'dev-otp-secret');
  const approvalSecret = source.APPROVAL_TOKEN_SECRET || (isProd ? '' : 'dev-approval-secret');

  let subscriptionPrivateKeyPem = normalizePem(source.SUBSCRIPTION_PRIVATE_KEY_PEM);
  let subscriptionPublicKeyPem = normalizePem(source.SUBSCRIPTION_PUBLIC_KEY_PEM);

  if (!subscriptionPrivateKeyPem || !subscriptionPublicKeyPem) {
    if (isProd) {
      throw new Error('SUBSCRIPTION_PRIVATE_KEY_PEM dan SUBSCRIPTION_PUBLIC_KEY_PEM wajib diisi di produksi.');
    }
    const devKeys = getDevEd25519Keys();
    subscriptionPrivateKeyPem = devKeys.privateKey;
    subscriptionPublicKeyPem = devKeys.publicKey;
  }

  if (isProd && (!accessSecret || !refreshSecret || !otpSecret || !approvalSecret)) {
    throw new Error('Secret JWT dan OTP wajib diisi di produksi.');
  }

  return {
    nodeEnv,
    isProd,
    port: Number(source.PORT || 3000),
    appBaseUrl: source.APP_BASE_URL || 'http://localhost:3000',
    supportEmail: source.SUPPORT_EMAIL || '',
    databaseUrl: source.DATABASE_URL || '',
    jwtAccessSecret: accessSecret,
    jwtRefreshSecret: refreshSecret,
    otpSecret,
    approvalTokenSecret: approvalSecret,
    subscriptionPrivateKeyPem,
    subscriptionPublicKeyPem,
    googleClientIds: (source.GOOGLE_CLIENT_IDS || '')
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean),
    smtp: {
      host: source.SMTP_HOST || '',
      port: Number(source.SMTP_PORT || 1025),
      secure: String(source.SMTP_SECURE || 'false') === 'true',
      user: source.SMTP_USER || '',
      pass: source.SMTP_PASS || '',
      from: source.SMTP_FROM || 'BobKasir <no-reply@bobkasir.local>'
    },
    doku: {
      env: source.DOKU_ENV || 'sandbox',
      clientId: source.DOKU_CLIENT_ID || '',
      secretKey: source.DOKU_SECRET_KEY || '',
      merchantId: source.DOKU_MERCHANT_ID || '',
      terminalId: source.DOKU_TERMINAL_ID || 'A01',
      privateKeyPem: normalizePem(source.DOKU_PRIVATE_KEY_PEM)
    },
    allowUnsignedWebhooks: String(source.ALLOW_UNSIGNED_WEBHOOKS || (nodeEnv === 'test' ? 'true' : 'false')) === 'true',
    fcmServiceAccountJson: source.FCM_SERVICE_ACCOUNT_JSON || '',
    storage: {
      driver: source.STORAGE_DRIVER || 'local',
      uploadDir: source.UPLOAD_DIR || 'uploads',
      s3Endpoint: source.S3_ENDPOINT || '',
      s3Region: source.S3_REGION || 'auto',
      s3Bucket: source.S3_BUCKET || '',
      s3AccessKeyId: source.S3_ACCESS_KEY_ID || '',
      s3SecretAccessKey: source.S3_SECRET_ACCESS_KEY || '',
      s3PublicBaseUrl: source.S3_PUBLIC_BASE_URL || ''
    },
    bcryptRounds: Number(source.BCRYPT_ROUNDS || (nodeEnv === 'test' ? 4 : 10)),
    corsOrigins: source.CORS_ORIGINS || '*'
  };
}

module.exports = { loadEnv };
