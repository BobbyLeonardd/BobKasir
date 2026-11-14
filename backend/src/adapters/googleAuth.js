const { OAuth2Client } = require('google-auth-library');
const { AppError } = require('../lib/errors');

function createGoogleVerifier(cfg) {
  const client = new OAuth2Client();

  async function verifyIdToken(idToken) {
    if (!idToken) {
      throw new AppError(400, 'INVALID_GOOGLE_TOKEN', 'Token Google wajib dikirim.');
    }
    try {
      const ticket = await client.verifyIdToken({
        idToken,
        ...(cfg.googleClientIds.length ? { audience: cfg.googleClientIds } : {})
      });
      const payload = ticket.getPayload();
      if (!payload || !payload.email || !payload.email_verified) {
        throw new AppError(401, 'GOOGLE_EMAIL_UNVERIFIED', 'Akun Google tidak memiliki email terverifikasi.');
      }
      return {
        sub: payload.sub,
        email: payload.email.toLowerCase(),
        emailVerified: Boolean(payload.email_verified),
        name: payload.name || payload.email.split('@')[0],
        picture: payload.picture || null
      };
    } catch (err) {
      if (err instanceof AppError) throw err;
      throw new AppError(401, 'INVALID_GOOGLE_TOKEN', 'Verifikasi akun Google gagal.');
    }
  }

  return { verifyIdToken };
}

module.exports = { createGoogleVerifier };
