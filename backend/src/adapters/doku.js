const crypto = require('node:crypto');

function formatSnapTimestamp(date = new Date()) {
  const offsetMs = 7 * 60 * 60 * 1000;
  const local = new Date(date.getTime() + offsetMs);
  const y = local.getUTCFullYear();
  const m = String(local.getUTCMonth() + 1).padStart(2, '0');
  const d = String(local.getUTCDate()).padStart(2, '0');
  const hh = String(local.getUTCHours()).padStart(2, '0');
  const mm = String(local.getUTCMinutes()).padStart(2, '0');
  const ss = String(local.getUTCSeconds()).padStart(2, '0');
  return `${y}-${m}-${d}T${hh}:${mm}:${ss}+07:00`;
}

function buildB2bTokenSignature(clientId, timestamp, privateKeyPem) {
  const stringToSign = `${clientId}|${timestamp}`;
  return crypto.sign('RSA-SHA256', Buffer.from(stringToSign, 'utf8'), privateKeyPem).toString('base64');
}

function buildSnapSymmetricSignature({ method, endpointPath, accessToken = '', bodyString = '', timestamp, secretKey }) {
  const minified = bodyString ? JSON.stringify(JSON.parse(bodyString)) : '';
  const bodyHashHex = crypto.createHash('sha256').update(minified, 'utf8').digest('hex').toLowerCase();
  const stringToSign = `${method.toUpperCase()}:${endpointPath}:${accessToken}:${bodyHashHex}:${timestamp}`;
  return crypto.createHmac('sha512', secretKey).update(stringToSign, 'utf8').digest('base64');
}

function createDokuClient(cfg, { fetchImpl = globalThis.fetch } = {}) {
  const baseUrl =
    cfg.doku.env === 'production' ? 'https://api.doku.com' : 'https://api-sandbox.doku.com';
  const hasLiveCreds = Boolean(cfg.doku.clientId && cfg.doku.secretKey && cfg.doku.privateKeyPem && cfg.doku.merchantId);

  async function fetchB2bToken(now = new Date()) {
    const timestamp = formatSnapTimestamp(now);
    const signature = buildB2bTokenSignature(cfg.doku.clientId, timestamp, cfg.doku.privateKeyPem);
    const res = await fetchImpl(`${baseUrl}/authorization/v1/access-token/b2b`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CLIENT-KEY': cfg.doku.clientId,
        'X-TIMESTAMP': timestamp,
        'X-SIGNATURE': signature
      },
      body: JSON.stringify({ grantType: 'client_credentials' })
    });
    const data = await res.json();
    if (!res.ok || !data.accessToken) {
      throw new Error(`DOKU B2B token gagal: ${data.responseMessage || res.status}`);
    }
    return data.accessToken;
  }

  async function createDynamicQris({ invoiceNumber, amount, validityMinutes = 60, now = new Date() }) {
    const expiresAt = new Date(now.getTime() + validityMinutes * 60 * 1000);

    if (!hasLiveCreds) {
      return {
        mode: 'mock',
        referenceNo: `MOCK-${invoiceNumber}`,
        qrString: `00020101021226680016ID.CO.QRIS.WWW0215${invoiceNumber}540${amount}5802ID5908BobKasir6304MOCK`,
        qrisUrl: null,
        expiresAt,
        raw: { mock: true, invoiceNumber, amount }
      };
    }

    const accessToken = await fetchB2bToken(now);
    const timestamp = formatSnapTimestamp(now);
    const endpointPath = '/snap-adapter/b2b/v1.0/qr/qr-mpm-generate';
    const externalId = `${String(now.getTime()).slice(-8)}${crypto.randomInt(1000, 9999)}`;
    const payload = {
      partnerReferenceNo: invoiceNumber,
      amount: {
        value: `${Number(amount).toFixed(2)}`,
        currency: 'IDR'
      },
      merchantId: cfg.doku.merchantId,
      terminalId: cfg.doku.terminalId || 'A01',
      validityPeriod: formatSnapTimestamp(expiresAt)
    };
    const bodyString = JSON.stringify(payload);
    const signature = buildSnapSymmetricSignature({
      method: 'POST',
      endpointPath,
      accessToken,
      bodyString,
      timestamp,
      secretKey: cfg.doku.secretKey
    });

    const res = await fetchImpl(`${baseUrl}${endpointPath}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${accessToken}`,
        'X-PARTNER-ID': cfg.doku.clientId,
        'X-EXTERNAL-ID': externalId,
        'X-TIMESTAMP': timestamp,
        'X-SIGNATURE': signature,
        'CHANNEL-ID': 'H2H'
      },
      body: bodyString
    });
    const data = await res.json();
    if (!res.ok || !data.qrContent) {
      throw new Error(`DOKU qr-mpm-generate gagal: ${data.responseMessage || res.status}`);
    }

    return {
      mode: 'snap',
      referenceNo: data.referenceNo || null,
      qrString: data.qrContent,
      qrisUrl: null,
      expiresAt,
      raw: data
    };
  }

  function verifyWebhookSignature({ headers, rawBody, endpointPath }) {
    const signature = headers['x-signature'] || headers['X-SIGNATURE'] || '';
    const timestamp = headers['x-timestamp'] || headers['X-TIMESTAMP'] || '';
    const authHeader = headers.authorization || headers.Authorization || '';
    const accessToken = authHeader.startsWith('Bearer ') ? authHeader.slice(7) : '';

    if (!cfg.doku.secretKey) {
      return Boolean(cfg.allowUnsignedWebhooks);
    }
    if (!signature || !timestamp) return false;

    try {
      const expected = buildSnapSymmetricSignature({
        method: 'POST',
        endpointPath,
        accessToken,
        bodyString: typeof rawBody === 'string' ? rawBody : rawBody.toString('utf8'),
        timestamp,
        secretKey: cfg.doku.secretKey
      });
      const a = Buffer.from(signature, 'utf8');
      const b = Buffer.from(expected, 'utf8');
      if (a.length !== b.length) return false;
      return crypto.timingSafeEqual(a, b);
    } catch {
      return false;
    }
  }

  return { createDynamicQris, verifyWebhookSignature };
}

module.exports = {
  formatSnapTimestamp,
  buildB2bTokenSignature,
  buildSnapSymmetricSignature,
  createDokuClient
};
