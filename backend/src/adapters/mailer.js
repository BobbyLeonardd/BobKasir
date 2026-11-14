const nodemailer = require('nodemailer');

function createMailer(cfg, { capture = false } = {}) {
  const sent = [];

  const transporter =
    !capture && cfg.smtp.host
      ? nodemailer.createTransport({
          host: cfg.smtp.host,
          port: cfg.smtp.port,
          secure: cfg.smtp.secure,
          ...(cfg.smtp.user ? { auth: { user: cfg.smtp.user, pass: cfg.smtp.pass } } : {})
        })
      : null;

  async function sendMail({ to, subject, text, html, meta = {} }) {
    if (capture || !transporter) {
      sent.push({ to, subject, text, html, meta, sentAt: new Date() });
      return { captured: true };
    }
    return transporter.sendMail({
      from: cfg.smtp.from,
      to,
      subject,
      text,
      html
    });
  }

  async function sendOtpEmail({ to, purpose, code, name = 'Pengguna BobKasir' }) {
    const purposeLabels = {
      register: 'Verifikasi pendaftaran toko BobKasir',
      staff_invite: 'Undangan bergabung ke toko di BobKasir',
      reset_password: 'Reset kata sandi BobKasir',
      change_email_old: 'Konfirmasi ganti email (email lama)',
      change_email_new: 'Konfirmasi ganti email (email baru)',
      delete_store: 'Konfirmasi penghapusan toko BobKasir'
    };
    const title = purposeLabels[purpose] || 'Kode OTP BobKasir';
    const text = `Halo ${name},\n\nKode OTP Anda adalah: ${code}\nBerlaku 10 menit. Jangan bagikan kode ini kepada siapa pun.\n\nBobKasir by BobbyCompany`;
    return sendMail({
      to,
      subject: `${title}: ${code}`,
      text,
      meta: { type: 'otp', purpose, code }
    });
  }

  async function sendSubscriptionReminder({ to, storeName, stage, expiresAt }) {
    const labelMap = {
      h3: '3 hari lagi',
      h1: 'besok',
      h0: 'hari ini'
    };
    const when = labelMap[stage] || 'segera';
    const text = `Masa aktif langganan BobKasir untuk toko "${storeName}" berakhir ${when} (${expiresAt.toISOString()}). Segera perpanjang lewat menu Pengaturan > Langganan agar kasir tetap aktif.`;
    return sendMail({
      to,
      subject: `Pengingat Langganan BobKasir: ${storeName}`,
      text,
      meta: { type: 'subscription_reminder', stage, storeName }
    });
  }

  return { sendMail, sendOtpEmail, sendSubscriptionReminder, sent };
}

module.exports = { createMailer };
