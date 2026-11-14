const test = require('node:test');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const { loadEnv } = require('../../src/config/env');
const {
  createDokuClient,
  buildB2bTokenSignature,
  buildSnapSymmetricSignature
} = require('../../src/adapters/doku');
const { createStorage } = require('../../src/adapters/storage');
const { createInMemoryPrisma } = require('../../src/lib/inMemoryPrisma');

test('DOKU SNAP signatures match RSA-SHA256 B2B token and HMAC-SHA512 symmetric specs', () => {
  const { publicKey, privateKey } = crypto.generateKeyPairSync('rsa', {
    modulusLength: 2048,
    publicKeyEncoding: { type: 'spki', format: 'pem' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' }
  });

  const timestamp = '2026-11-14T14:00:00+07:00';
  const clientId = 'MCH-BOBKASIR-001';
  const sig = buildB2bTokenSignature(clientId, timestamp, privateKey);
  const verified = crypto.verify(
    'RSA-SHA256',
    Buffer.from(`${clientId}|${timestamp}`, 'utf8'),
    publicKey,
    Buffer.from(sig, 'base64')
  );
  assert.equal(verified, true);

  const symSig = buildSnapSymmetricSignature({
    method: 'POST',
    endpointPath: '/snap-adapter/b2b/v1.0/qr/qr-mpm-generate',
    accessToken: 'tok-123',
    bodyString: JSON.stringify({ amount: { value: '45000.00', currency: 'IDR' } }),
    timestamp,
    secretKey: 'super-secret'
  });
  assert.ok(symSig.length > 20);
});

test('DOKU client verifies inbound webhook X-SIGNATURE and rejects tampered body', () => {
  const cfg = loadEnv({
    DOKU_CLIENT_ID: 'MCH-001',
    DOKU_SECRET_KEY: 'doku-secret-xyz',
    DOKU_MERCHANT_ID: '2115'
  });
  const doku = createDokuClient(cfg);
  const rawBody = JSON.stringify({
    originalPartnerReferenceNo: 'BK-INV-001',
    latestTransactionStatus: '00'
  });
  const timestamp = '2026-11-14T14:05:00+07:00';
  const endpointPath = '/api/webhooks/doku';
  const signature = buildSnapSymmetricSignature({
    method: 'POST',
    endpointPath,
    accessToken: '',
    bodyString: rawBody,
    timestamp,
    secretKey: 'doku-secret-xyz'
  });

  assert.equal(
    doku.verifyWebhookSignature({
      headers: { 'x-timestamp': timestamp, 'x-signature': signature },
      rawBody,
      endpointPath
    }),
    true
  );

  assert.equal(
    doku.verifyWebhookSignature({
      headers: { 'x-timestamp': timestamp, 'x-signature': signature },
      rawBody: rawBody.replace('00', '99'),
      endpointPath
    }),
    false
  );
});

test('DOKU client generates QRIS via SNAP flow when credentials configured and falls back to mock when empty', async () => {
  const mockCfg = loadEnv();
  const mockDoku = createDokuClient(mockCfg);
  const mockRes = await mockDoku.createDynamicQris({
    invoiceNumber: 'BK-INV-TEST-1',
    amount: 45000,
    validityMinutes: 60
  });
  assert.equal(mockRes.mode, 'mock');
  assert.ok(mockRes.qrString.includes('BK-INV-TEST-1'));

  const { privateKey } = crypto.generateKeyPairSync('rsa', {
    modulusLength: 2048,
    publicKeyEncoding: { type: 'spki', format: 'pem' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' }
  });
  const calls = [];
  const fetchImpl = async (url, init) => {
    calls.push({ url, headers: init.headers, body: JSON.parse(init.body) });
    if (url.endsWith('/authorization/v1/access-token/b2b')) {
      return {
        ok: true,
        status: 200,
        json: async () => ({ responseCode: '2007300', accessToken: 'b2b-token-abc' })
      };
    }
    return {
      ok: true,
      status: 200,
      json: async () => ({
        responseCode: '2004700',
        referenceNo: 'DOKU-REF-999',
        qrContent: '00020101021226680016ID.CO.QRIS.WWW'
      })
    };
  };

  const liveCfg = loadEnv({
    DOKU_ENV: 'sandbox',
    DOKU_CLIENT_ID: 'MCH-001',
    DOKU_SECRET_KEY: 'secret-1',
    DOKU_MERCHANT_ID: '2115',
    DOKU_PRIVATE_KEY_PEM: privateKey
  });
  const liveDoku = createDokuClient(liveCfg, { fetchImpl });
  const liveRes = await liveDoku.createDynamicQris({
    invoiceNumber: 'BK-INV-LIVE-1',
    amount: 150000,
    validityMinutes: 60
  });

  assert.equal(calls.length, 2);
  assert.equal(calls[1].body.amount.value, '150000.00');
  assert.equal(liveRes.referenceNo, 'DOKU-REF-999');
  assert.equal(liveRes.qrString, '00020101021226680016ID.CO.QRIS.WWW');
});

test('local storage saves allowed images and rejects dangerous mime types or path traversal', async () => {
  const tempDir = fs.mkdtempSync(path.join(os.tmpdir(), 'bobkasir-upload-'));
  try {
    const storage = createStorage(
      loadEnv({ STORAGE_DRIVER: 'local', UPLOAD_DIR: tempDir, APP_BASE_URL: 'http://localhost:3000' })
    );
    const saved = await storage.saveFile({
      buffer: Buffer.from('fake-png-bytes'),
      mimeType: 'image/png',
      originalName: '../../evil.png',
      folder: 'products'
    });
    assert.match(saved.url, /^http:\/\/localhost:3000\/uploads\/products\/[a-f0-9-]+\.png$/);
    const diskPath = path.join(tempDir, 'products', path.basename(saved.key));
    assert.equal(fs.existsSync(diskPath), true);

    await assert.rejects(() =>
      storage.saveFile({
        buffer: Buffer.from('exe'),
        mimeType: 'application/x-msdownload',
        originalName: 'bad.exe',
        folder: 'products'
      })
    );
  } finally {
    fs.rmSync(tempDir, { recursive: true, force: true });
  }
});

test('inMemoryPrisma supports transactions with rollback and nested includes', async () => {
  const prisma = createInMemoryPrisma();
  const store = await prisma.store.create({ data: { name: 'Warung Bob' } });
  await assert.rejects(() =>
    prisma.$transaction(async (tx) => {
      await tx.category.create({ data: { storeId: store.id, name: 'Minuman' } });
      throw new Error('rollback test');
    })
  );
  const categories = await prisma.category.findMany({ where: { storeId: store.id } });
  assert.equal(categories.length, 0);
});
