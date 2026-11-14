const express = require('express');
const { z } = require('zod');
const { createRateLimiter } = require('../../lib/rateLimit');
const { DAY_MS } = require('../../middleware/subscription');
const { issueOtp, verifyAndConsumeOtp, recordAuditLog } = require('../auth/auth.service');
const { renderPrivacyPage, renderTermsPage, renderDeleteAccountPage } = require('./templates');

function formatWibDateTime(date) {
  const offsetMs = 7 * 60 * 60 * 1000;
  const local = new Date(date.getTime() + offsetMs);
  const y = local.getUTCFullYear();
  const m = String(local.getUTCMonth() + 1).padStart(2, '0');
  const d = String(local.getUTCDate()).padStart(2, '0');
  const hh = String(local.getUTCHours()).padStart(2, '0');
  const mm = String(local.getUTCMinutes()).padStart(2, '0');
  return `${d}-${m}-${y} ${hh}:${mm} WIB`;
}

function createWebRouter({ prisma, cfg, mailer, io, clock = () => new Date() }) {
  const router = express.Router();
  const deleteLimiter = createRateLimiter({
    windowMs: 15 * 60 * 1000,
    max: 20,
    message: 'Terlalu banyak percobaan penghapusan akun. Coba lagi sebentar.'
  });

  router.get('/privacy', (_req, res) => {
    res.status(200).type('html').send(renderPrivacyPage(cfg));
  });

  router.get('/terms', (_req, res) => {
    res.status(200).type('html').send(renderTermsPage(cfg));
  });

  router.get('/delete-account', (_req, res) => {
    res.status(200).type('html').send(renderDeleteAccountPage(cfg, { step: 'email' }));
  });

  router.post('/delete-account/request-otp', async (req, res) => {
    const parsed = z.object({ email: z.string().trim().email() }).safeParse(req.body || {});
    if (!parsed.success) {
      return res.status(400).type('html').send(
        renderDeleteAccountPage(cfg, {
          step: 'email',
          email: (req.body && req.body.email) || '',
          errorMessage: 'Masukkan alamat email yang valid.'
        })
      );
    }

    const email = parsed.data.email.toLowerCase();
    try {
      deleteLimiter.consume(`otp:${req.ip}:${email}`, clock().getTime());
      const user = await prisma.user.findUnique({ where: { email } });
      if (user && user.role === 'owner' && user.status === 'active') {
        await issueOtp(prisma, {
          storeId: user.storeId,
          userId: user.id,
          email,
          purpose: 'delete_account',
          name: user.name,
          cfg,
          mailer,
          now: clock()
        });
      }
      return res.status(200).type('html').send(
        renderDeleteAccountPage(cfg, {
          step: 'otp',
          email,
          successMessage:
            'Jika email tersebut terdaftar sebagai Owner aktif di BobKasir, kode OTP 6 digit telah dikirim.'
        })
      );
    } catch (err) {
      const status = err.status || 429;
      return res.status(status).type('html').send(
        renderDeleteAccountPage(cfg, {
          step: 'email',
          email,
          errorMessage: err.message || 'Gagal mengirim OTP. Coba lagi sebentar.'
        })
      );
    }
  });

  router.post('/delete-account/confirm', async (req, res) => {
    const parsed = z
      .object({
        email: z.string().trim().email(),
        storeName: z.string().trim().min(1),
        otp: z.string().trim().length(6)
      })
      .safeParse(req.body || {});

    const rawEmail = (req.body && req.body.email) || '';
    const rawStoreName = (req.body && req.body.storeName) || '';
    if (!parsed.success) {
      return res.status(400).type('html').send(
        renderDeleteAccountPage(cfg, {
          step: 'otp',
          email: rawEmail,
          storeName: rawStoreName,
          errorMessage: 'Masukkan email, nama toko, dan kode OTP 6 digit dengan benar.'
        })
      );
    }

    const now = clock();
    const email = parsed.data.email.toLowerCase();

    try {
      deleteLimiter.consume(`confirm:${req.ip}:${email}`, now.getTime());
      await verifyAndConsumeOtp(prisma, {
        email,
        purpose: 'delete_account',
        code: parsed.data.otp,
        cfg,
        now
      });

      const user = await prisma.user.findUnique({ where: { email } });
      if (!user || user.role !== 'owner' || user.status !== 'active') {
        return res.status(400).type('html').send(
          renderDeleteAccountPage(cfg, {
            step: 'otp',
            email,
            storeName: rawStoreName,
            errorMessage: 'Hanya pemilik toko (Owner) aktif yang dapat menghapus toko.'
          })
        );
      }

      const store = await prisma.store.findUnique({ where: { id: user.storeId } });
      if (!store || String(store.name || '').trim() !== parsed.data.storeName) {
        return res.status(400).type('html').send(
          renderDeleteAccountPage(cfg, {
            step: 'otp',
            email,
            storeName: rawStoreName,
            errorMessage: 'Nama toko konfirmasi tidak cocok.'
          })
        );
      }

      const deletionScheduledAt = new Date(now.getTime() + 14 * DAY_MS);
      await prisma.store.update({
        where: { id: user.storeId },
        data: {
          status: 'pending_deletion',
          deletionRequestedAt: now,
          deletionScheduledAt
        }
      });

      await recordAuditLog(prisma, {
        storeId: user.storeId,
        userId: user.id,
        action: 'STORE_DELETE_REQUESTED_WEB',
        entityType: 'store',
        entityId: user.storeId,
        details: { deletionScheduledAt: deletionScheduledAt.toISOString(), channel: 'web' },
        now
      });

      if (io) {
        io.to(`store:${user.storeId}`).emit('store:pending_deletion', {
          deletionScheduledAt: deletionScheduledAt.toISOString()
        });
      }

      return res.status(200).type('html').send(
        renderDeleteAccountPage(cfg, {
          step: 'done',
          email,
          scheduledAtWib: formatWibDateTime(deletionScheduledAt),
          successMessage: 'Permintaan penghapusan toko diterima dan dijadwalkan dalam 14 hari.'
        })
      );
    } catch (err) {
      return res.status(400).type('html').send(
        renderDeleteAccountPage(cfg, {
          step: 'otp',
          email,
          errorMessage: err.message || 'Kode OTP tidak valid atau sudah kedaluwarsa.'
        })
      );
    }
  });

  return router;
}

module.exports = { createWebRouter };
