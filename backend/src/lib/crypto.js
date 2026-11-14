const crypto = require('node:crypto');
const jwt = require('jsonwebtoken');

function generateOtpCode() {
  return String(crypto.randomInt(0, 1000000)).padStart(6, '0');
}

function hashOtp(code, secret) {
  return crypto.createHmac('sha256', secret).update(String(code)).digest('hex');
}

function hashSha256(value) {
  return crypto.createHash('sha256').update(String(value)).digest('hex');
}

function createOfflinePinVerifier(pin) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(String(pin), salt, 32).toString('hex');
  return `scrypt$${salt}$${derived}`;
}

function verifyOfflinePinVerifier(pin, stored) {
  if (!stored || typeof stored !== 'string') return false;
  const parts = stored.split('$');
  if (parts.length !== 3 || parts[0] !== 'scrypt') return false;
  const [, salt, expectedHex] = parts;
  const derived = crypto.scryptSync(String(pin), salt, 32);
  const expected = Buffer.from(expectedHex, 'hex');
  if (derived.length !== expected.length) return false;
  return crypto.timingSafeEqual(derived, expected);
}

function signAccessToken(payload, cfg) {
  return jwt.sign(payload, cfg.jwtAccessSecret, { expiresIn: '15m' });
}

function verifyAccessToken(token, cfg) {
  return jwt.verify(token, cfg.jwtAccessSecret);
}

function signRefreshToken(payload, cfg) {
  return jwt.sign(payload, cfg.jwtRefreshSecret, { expiresIn: '30d' });
}

function verifyRefreshToken(token, cfg) {
  return jwt.verify(token, cfg.jwtRefreshSecret);
}

function signApprovalToken(payload, cfg) {
  return jwt.sign(payload, cfg.approvalTokenSecret, { expiresIn: '5m' });
}

function verifyApprovalToken(token, cfg) {
  return jwt.verify(token, cfg.approvalTokenSecret);
}

// Ed25519 keeps the offline subscription verification key safe inside the Flutter app.
function signSubscriptionToken(payload, cfg) {
  const encodedPayload = Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
  const signature = crypto
    .sign(null, Buffer.from(encodedPayload, 'utf8'), cfg.subscriptionPrivateKeyPem)
    .toString('base64url');
  return `${encodedPayload}.${signature}`;
}

function verifySubscriptionToken(token, cfg) {
  if (!token || typeof token !== 'string') {
    throw new Error('Token langganan tidak valid.');
  }
  const parts = token.split('.');
  if (parts.length !== 2) {
    throw new Error('Format token langganan tidak valid.');
  }
  const [encodedPayload, sigB64] = parts;
  const ok = crypto.verify(
    null,
    Buffer.from(encodedPayload, 'utf8'),
    cfg.subscriptionPublicKeyPem,
    Buffer.from(sigB64, 'base64url')
  );
  if (!ok) {
    throw new Error('Tanda tangan token langganan tidak cocok.');
  }
  return JSON.parse(Buffer.from(encodedPayload, 'base64url').toString('utf8'));
}

module.exports = {
  generateOtpCode,
  hashOtp,
  hashSha256,
  createOfflinePinVerifier,
  verifyOfflinePinVerifier,
  signAccessToken,
  verifyAccessToken,
  signRefreshToken,
  verifyRefreshToken,
  signApprovalToken,
  verifyApprovalToken,
  signSubscriptionToken,
  verifySubscriptionToken
};
