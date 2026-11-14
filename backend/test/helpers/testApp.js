const fs = require('node:fs');
const http = require('node:http');
const os = require('node:os');
const path = require('node:path');

const { loadEnv } = require('../../src/config/env');
const { createInMemoryPrisma } = require('../../src/lib/inMemoryPrisma');
const { createMailer } = require('../../src/adapters/mailer');
const { createDokuClient } = require('../../src/adapters/doku');
const { createFcmClient } = require('../../src/adapters/fcm');
const { createStorage } = require('../../src/adapters/storage');
const { createApp } = require('../../src/app');

async function createTestContext(overrides = {}) {
  let currentTime = overrides.initialNow ? new Date(overrides.initialNow) : new Date('2026-11-14T10:00:00.000Z');
  const tempUploadDir = fs.mkdtempSync(path.join(os.tmpdir(), 'bobkasir-test-up-'));

  const cfg = loadEnv({
    NODE_ENV: 'test',
    UPLOAD_DIR: tempUploadDir,
    BCRYPT_ROUNDS: '4',
    ...(overrides.env || {})
  });

  const prisma = createInMemoryPrisma();
  const mailer = createMailer(cfg, { capture: true });
  const doku = createDokuClient(cfg, overrides.dokuOptions);
  const fcm = createFcmClient(cfg);
  const storage = createStorage(cfg);
  const googleTokens = new Map();
  const googleVerifier = overrides.googleVerifier || {
    async verifyIdToken(token) {
      const entry = googleTokens.get(token);
      if (!entry) throw new Error('Invalid test google token');
      return entry;
    }
  };
  const emittedEvents = [];
  const io = {
    to(room) {
      return {
        emit(event, payload) {
          emittedEvents.push({ room, event, payload });
        }
      };
    }
  };

  const clock = () => new Date(currentTime.getTime());
  const app = createApp({
    cfg,
    prisma,
    mailer,
    doku,
    fcm,
    storage,
    googleVerifier,
    io,
    clock
  });

  const server = http.createServer(app);
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const addr = server.address();
  const baseUrl = `http://127.0.0.1:${addr.port}`;

  async function request(method, pathname, { body, token, headers = {} } = {}) {
    const reqHeaders = { ...headers };
    if (token) reqHeaders.Authorization = `Bearer ${token}`;
    let payload;
    if (body instanceof FormData) {
      payload = body;
    } else if (body !== undefined) {
      reqHeaders['Content-Type'] = 'application/json';
      payload = typeof body === 'string' ? body : JSON.stringify(body);
    }

    const res = await fetch(`${baseUrl}${pathname}`, {
      method,
      headers: reqHeaders,
      body: payload
    });
    const text = await res.text();
    let json = null;
    try {
      json = JSON.parse(text);
    } catch {
      json = null;
    }
    return { status: res.status, headers: res.headers, text, json };
  }

  function advanceMs(ms) {
    currentTime = new Date(currentTime.getTime() + ms);
  }

  function setNow(date) {
    currentTime = new Date(date);
  }

  async function close() {
    await new Promise((resolve) => server.close(resolve));
    fs.rmSync(tempUploadDir, { recursive: true, force: true });
  }

  return {
    cfg,
    prisma,
    mailer,
    doku,
    fcm,
    storage,
    googleTokens,
    emittedEvents,
    app,
    baseUrl,
    request,
    clock,
    advanceMs,
    setNow,
    close
  };
}

module.exports = { createTestContext };
