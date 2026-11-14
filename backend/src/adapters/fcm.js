const fs = require('node:fs');
const admin = require('firebase-admin');

function createFcmClient(cfg) {
  let messaging = null;
  const sent = [];

  if (cfg.fcmServiceAccountJson) {
    const raw = cfg.fcmServiceAccountJson.trim().startsWith('{')
      ? JSON.parse(cfg.fcmServiceAccountJson)
      : JSON.parse(fs.readFileSync(cfg.fcmServiceAccountJson, 'utf8'));

    const app =
      admin.apps.find((a) => a.name === 'bobkasir') ||
      admin.initializeApp({ credential: admin.credential.cert(raw) }, 'bobkasir');
    messaging = admin.messaging(app);
  }

  async function sendToTokens(tokens, notification, data = {}) {
    const cleanTokens = [...new Set((tokens || []).filter(Boolean))];
    if (!cleanTokens.length) return { sent: 0 };

    const strData = Object.fromEntries(
      Object.entries(data).map(([k, v]) => [k, v === null || v === undefined ? '' : String(v)])
    );

    if (!messaging) {
      sent.push({ tokens: cleanTokens, notification, data: strData, createdAt: new Date() });
      return { sent: cleanTokens.length, skipped: true };
    }

    const result = await messaging.sendEachForMulticast({
      tokens: cleanTokens,
      notification,
      data: strData
    });
    return { sent: result.successCount, failed: result.failureCount };
  }

  return { sendToTokens, sent };
}

module.exports = { createFcmClient };
