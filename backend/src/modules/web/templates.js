function escapeHtml(value) {
  return String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function resolveSupportEmail(cfg) {
  return (cfg && cfg.supportEmail && cfg.supportEmail.trim()) || '[EMAIL KONTAK RESMI BOBBYCOMPANY]';
}

function renderLayout({ title, activePath, description, contentHtml }) {
  const navItems = [
    { href: '/privacy', label: 'Kebijakan Privasi' },
    { href: '/terms', label: 'Syarat & Ketentuan' },
    { href: '/delete-account', label: 'Hapus Akun & Toko' }
  ];

  const navHtml = navItems
    .map((item) => {
      const current = activePath === item.href ? ' aria-current="page" class="nav-link is-active"' : ' class="nav-link"';
      return `<a href="${item.href}"${current}>${item.label}</a>`;
    })
    .join('\n          ');

  return `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="${escapeHtml(description)}">
  <title>${escapeHtml(title)} - BobKasir</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@500&family=Plus+Jakarta+Sans:wght@400;600;700&display=swap">
  <style>
    :root {
      --bg: #F6F1EA;
      --surface: #FFFFFF;
      --surface-alt: #EBE3D8;
      --text: #2B1D14;
      --muted: #635145;
      --border: #806D60;
      --accent: #9E3E16;
      --accent-text: #FFFFFF;
      --danger: #B42318;
      --danger-text: #FFFFFF;
      --err-bg: #FDECEA;
      --ok: #15603E;
      --ok-bg: #EAF5EF;
    }

    [data-theme="dark"] {
      --bg: #181310;
      --surface: #241D19;
      --surface-alt: #302620;
      --text: #F5EDE4;
      --muted: #B8A798;
      --border: #948273;
      --accent: #F08A5D;
      --accent-text: #181310;
      --danger: #FF7A6B;
      --danger-text: #181310;
      --err-bg: #361918;
      --ok: #74D69F;
      --ok-bg: #162E22;
    }

    *, *::before, *::after {
      box-sizing: border-box;
    }

    html {
      font-size: 16px;
      -webkit-text-size-adjust: 100%;
    }

    body {
      margin: 0;
      min-height: 100vh;
      background-color: var(--bg);
      color: var(--text);
      font-family: 'Plus Jakarta Sans', system-ui, -apple-system, sans-serif;
      line-height: 1.6;
      overflow-x: hidden;
      display: flex;
      flex-direction: column;
    }

    .skip-link {
      position: absolute;
      left: -9999px;
      top: 8px;
      background: var(--accent);
      color: var(--accent-text);
      padding: 12px 16px;
      border-radius: 8px;
      font-weight: 700;
      z-index: 100;
      text-decoration: none;
    }

    .skip-link:focus {
      left: 16px;
    }

    :focus-visible {
      outline: 3px solid var(--accent);
      outline-offset: 2px;
    }

    .site-header {
      background-color: var(--surface);
      border-bottom: 1px solid var(--border);
    }

    .wrap {
      width: 100%;
      max-width: 780px;
      margin: 0 auto;
      padding: 0 clamp(16px, 4vw, 28px);
    }

    .header-inner {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding: 14px 0;
    }

    .brand {
      display: inline-flex;
      align-items: center;
      gap: 10px;
      text-decoration: none;
      color: var(--text);
    }

    .brand-title {
      font-weight: 700;
      font-size: 1.125rem;
      line-height: 1.2;
    }

    .brand-sub {
      display: block;
      font-size: 0.8125rem;
      color: var(--muted);
      font-weight: 400;
    }

    .theme-btn {
      min-height: 48px;
      padding: 10px 16px;
      border-radius: 10px;
      border: 1.5px solid var(--border);
      background-color: var(--surface-alt);
      color: var(--text);
      font-family: inherit;
      font-size: 0.9375rem;
      font-weight: 600;
      cursor: pointer;
    }

    .site-nav {
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
      padding-bottom: 14px;
    }

    .nav-link {
      display: inline-flex;
      align-items: center;
      min-height: 48px;
      padding: 8px 14px;
      border-radius: 10px;
      border: 1px solid var(--border);
      background-color: var(--surface);
      color: var(--text);
      text-decoration: none;
      font-size: 0.9375rem;
      font-weight: 600;
    }

    .nav-link.is-active {
      background-color: var(--accent);
      border-color: var(--accent);
      color: var(--accent-text);
    }

    main {
      flex: 1;
      padding: clamp(20px, 4vw, 36px) 0;
    }

    .card {
      background-color: var(--surface);
      border: 1px solid var(--border);
      border-radius: 14px;
      padding: clamp(18px, 4vw, 32px);
    }

    h1 {
      margin: 0 0 8px 0;
      font-size: clamp(1.5rem, 3.2vw, 2rem);
      line-height: 1.25;
    }

    h2 {
      margin: 26px 0 8px 0;
      font-size: 1.1875rem;
      line-height: 1.35;
    }

    p, li {
      margin: 0 0 12px 0;
      max-width: 68ch;
    }

    ul, ol {
      padding-left: 22px;
      margin: 0 0 16px 0;
    }

    .meta-line {
      color: var(--muted);
      font-size: 0.9375rem;
      margin-bottom: 20px;
    }

    .mono {
      font-family: 'JetBrains Mono', ui-monospace, monospace;
      font-size: 0.9375rem;
    }

    .callout {
      background-color: var(--surface-alt);
      border-left: 4px solid var(--accent);
      border-radius: 8px;
      padding: 14px 16px;
      margin: 18px 0;
    }

    .alert {
      border-radius: 10px;
      padding: 14px 16px;
      margin: 16px 0;
      font-weight: 600;
      border: 1.5px solid;
    }

    .alert-error {
      background-color: var(--err-bg);
      color: var(--danger);
      border-color: var(--danger);
    }

    .alert-ok {
      background-color: var(--ok-bg);
      color: var(--ok);
      border-color: var(--ok);
    }

    .form-box {
      margin-top: 20px;
      padding-top: 20px;
      border-top: 1px solid var(--border);
    }

    .field {
      margin-bottom: 16px;
    }

    label {
      display: block;
      font-weight: 600;
      margin-bottom: 6px;
    }

    input[type="email"],
    input[type="text"] {
      width: 100%;
      min-height: 48px;
      padding: 10px 14px;
      border-radius: 10px;
      border: 1.5px solid var(--border);
      background-color: var(--bg);
      color: var(--text);
      font-family: inherit;
      font-size: 1rem;
    }

    .btn-primary {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      min-height: 48px;
      padding: 12px 22px;
      border: none;
      border-radius: 10px;
      background-color: var(--accent);
      color: var(--accent-text);
      font-family: inherit;
      font-size: 1rem;
      font-weight: 700;
      cursor: pointer;
    }

    .btn-danger {
      background-color: var(--danger);
      color: var(--danger-text);
    }

    a {
      color: var(--accent);
      font-weight: 600;
    }

    .site-footer {
      background-color: var(--surface-alt);
      border-top: 1px solid var(--border);
      padding: 18px 0;
      font-size: 0.9375rem;
      color: var(--muted);
    }

    @media (prefers-reduced-motion: reduce) {
      *, *::before, *::after {
        animation-duration: 0.01ms !important;
        transition-duration: 0.01ms !important;
      }
    }
  </style>
</head>
<body>
  <a class="skip-link" href="#main-content">Langsung ke isi utama</a>
  <header class="site-header">
    <div class="wrap">
      <div class="header-inner">
        <a href="/privacy" class="brand">
          <svg width="36" height="36" viewBox="0 0 36 36" aria-hidden="true">
            <rect width="36" height="36" rx="9" fill="#9E3E16"></rect>
            <path d="M10 11h9a4 4 0 0 1 0 8h-9zm0 8h10a4 4 0 0 1 0 8H10z" fill="#FFFFFF"></path>
          </svg>
          <span>
            <span class="brand-title">BobKasir</span>
            <span class="brand-sub">oleh BobbyCompany</span>
          </span>
        </a>
        <button type="button" class="theme-btn" id="theme-toggle" aria-pressed="false">Mode Malam</button>
      </div>
      <nav class="site-nav" aria-label="Navigasi dokumen">
          ${navHtml}
      </nav>
    </div>
  </header>

  <main id="main-content">
    <div class="wrap">
      <article class="card">
        ${contentHtml}
      </article>
    </div>
  </main>

  <footer class="site-footer">
    <div class="wrap">
      BobKasir oleh BobbyCompany &middot; Zona waktu Indonesia: WIB, WITA, WIT (default WIB / Asia/Jakarta)
    </div>
  </footer>

  <script>
    (function () {
      var btn = document.getElementById('theme-toggle');
      var root = document.documentElement;
      function applyTheme(dark) {
        if (dark) {
          root.setAttribute('data-theme', 'dark');
          btn.setAttribute('aria-pressed', 'true');
          btn.textContent = 'Mode Terang';
        } else {
          root.removeAttribute('data-theme');
          btn.setAttribute('aria-pressed', 'false');
          btn.textContent = 'Mode Malam';
        }
      }
      var saved = null;
      try { saved = localStorage.getItem('bobkasir_theme'); } catch (e) {}
      if (saved === 'dark') applyTheme(true);
      btn.addEventListener('click', function () {
        var nextDark = root.getAttribute('data-theme') !== 'dark';
        applyTheme(nextDark);
        try { localStorage.setItem('bobkasir_theme', nextDark ? 'dark' : 'light'); } catch (e) {}
      });
    })();
  </script>
</body>
</html>`;
}

function renderPrivacyPage(cfg) {
  const supportEmail = escapeHtml(resolveSupportEmail(cfg));
  const contentHtml = `
    <h1>Kebijakan Privasi BobKasir</h1>
    <p class="meta-line">Pengembang: BobbyCompany &middot; Berlaku mulai: 14 November 2026</p>
    <p>Kebijakan ini menjelaskan data apa yang dikumpulkan aplikasi kasir BobKasir, bagaimana data dipakai, serta cara mengelola atau menghapus akun Anda.</p>

    <h2>1. Data yang Kami Kumpulkan</h2>
    <ul>
      <li><strong>Data Akun & Staf:</strong> nama, alamat email, kata sandi terenkripsi, PIN kasir terenkripsi, peran akses (Owner, Manager, Kasir), dan kode pengenal perangkat toko.</li>
      <li><strong>Data Operasional Toko:</strong> daftar produk, kategori, stok, harga pokok (HPP), transaksi pesanan, pembayaran, reservasi, pergerakan kas shift, serta log aktivitas penting.</li>
      <li><strong>Unggahan Toko:</strong> logo toko, foto menu, dan gambar QRIS statis milik toko.</li>
      <li><strong>Anti-Penyalahgunaan Trial:</strong> hash satu arah dari email dan identitas perangkat untuk mencegah pengulangan uji coba gratis 7 hari.</li>
    </ul>

    <h2>2. Penggunaan & Penyimpanan Data</h2>
    <p>Data digunakan semata-mata untuk menjalankan aplikasi kasir, sinkronisasi multi-perangkat, pengiriman OTP email, pengingat masa aktif langganan, serta pencetakan struk. Kami tidak menjual data toko atau transaksi pengguna ke pihak ketiga.</p>

    <h2>3. Layanan Pihak Ketiga</h2>
    <ul>
      <li><strong>DOKU:</strong> memproses pembayaran langganan aplikasi BobKasir via QRIS (bukan dana transaksi toko Anda).</li>
      <li><strong>Google Sign-In & Firebase Cloud Messaging:</strong> autentikasi akun Google opsional dan pengiriman notifikasi toko.</li>
    </ul>

    <h2>4. Penghapusan Akun & Retensi</h2>
    <p>Pemilik toko dapat mengunduh cadangan data JSON kapan saja dan mengajukan penghapusan akun serta seluruh data toko melalui menu aplikasi atau halaman <a href="/delete-account">Hapus Akun &amp; Toko</a> dengan masa tenggang 14 hari.</p>

    <h2>5. Kontak Resmi</h2>
    <p>Untuk pertanyaan privasi atau bantuan data, hubungi BobbyCompany melalui email resmi: <span class="mono">${supportEmail}</span>.</p>
  `;

  return renderLayout({
    title: 'Kebijakan Privasi',
    activePath: '/privacy',
    description: 'Kebijakan privasi resmi aplikasi kasir BobKasir oleh BobbyCompany.',
    contentHtml
  });
}

function renderTermsPage(cfg) {
  const supportEmail = escapeHtml(resolveSupportEmail(cfg));
  const contentHtml = `
    <h1>Syarat & Ketentuan BobKasir</h1>
    <p class="meta-line">Pengembang: BobbyCompany &middot; Pembaruan terakhir: 14 November 2026</p>

    <h2>1. Ruang Lingkup Layanan</h2>
    <p>BobKasir menyediakan sistem kasir (POS) berbasis Android dengan mode offline-first dan sinkronisasi multi-perangkat untuk usaha F&amp;B dan retail. Aplikasi dapat menyimpan transaksi di perangkat dan menyinkronkannya saat koneksi internet tersedia.</p>

    <h2>2. Uji Coba & Langganan</h2>
    <ul>
      <li><strong>Uji Coba Gratis:</strong> 7 hari fitur penuh untuk akun toko baru (dibatasi 1 kali per kombinasi email dan perangkat).</li>
      <li><strong>Paket Mingguan:</strong> Rp 45.000 per 7 hari.</li>
      <li><strong>Paket Bulanan:</strong> Rp 150.000 per 30 hari.</li>
      <li><strong>Masa Tenggang & Mode Baca Saja:</strong> Setelah masa aktif habis, toko tetap dapat bertransaksi normal selama 2 hari tenggang. Lewat 2 hari, akun masuk ke mode baca saja sampai langganan diperpanjang.</li>
    </ul>

    <h2>3. Tanggung Jawab Data & Keamanan</h2>
    <p>Pemilik toko bertanggung jawab menjaga kerahasiaan akses Owner, Manager, dan PIN kasir di perangkat toko. Gunakan fitur ekspor cadangan data secara berkala sebelum mengganti perangkat atau menutup usaha.</p>

    <h2>4. Penghapusan Akun</h2>
    <p>Pengajuan hapus akun memicu masa tunggu pembatalan selama 14 hari kalender. Setelah 14 hari, seluruh data toko, staf, katalog, dan transaksi akan dihapus permanen.</p>

    <h2>5. Dukungan</h2>
    <p>Hubungi tim BobbyCompany di <span class="mono">${supportEmail}</span> jika membutuhkan bantuan teknis atau konfirmasi tagihan langganan.</p>
  `;

  return renderLayout({
    title: 'Syarat & Ketentuan',
    activePath: '/terms',
    description: 'Syarat dan ketentuan penggunaan BobKasir oleh BobbyCompany.',
    contentHtml
  });
}

function renderDeleteAccountPage(cfg, state = {}) {
  const supportEmail = escapeHtml(resolveSupportEmail(cfg));
  const emailVal = escapeHtml(state.email || '');
  const step = state.step || 'email';

  const alertHtml = state.errorMessage
    ? `<div class="alert alert-error" role="alert">${escapeHtml(state.errorMessage)}</div>`
    : state.successMessage
      ? `<div class="alert alert-ok" role="status">${escapeHtml(state.successMessage)}</div>`
      : '';

  let formHtml = '';
  if (step === 'done') {
    formHtml = `
      <div class="callout">
        <p><strong>Jadwal Penghapusan Permanen:</strong> <span class="mono">${escapeHtml(state.scheduledAtWib || '')}</span></p>
        <p>Anda memiliki waktu 14 hari sejak pengajuan ini untuk membatalkan penghapusan dengan masuk kembali sebagai Owner di aplikasi BobKasir.</p>
      </div>
    `;
  } else if (step === 'otp') {
    const storeNameVal = escapeHtml(state.storeName || '');
    formHtml = `
      <form method="POST" action="/delete-account/confirm" class="form-box">
        <div class="field">
          <label for="del-email-confirm">Email Pemilik Toko (Owner)</label>
          <input id="del-email-confirm" name="email" type="email" required value="${emailVal}" autocomplete="email">
        </div>
        <div class="field">
          <label for="del-store-name">Ketik Nama Toko untuk Konfirmasi</label>
          <input id="del-store-name" name="storeName" type="text" required value="${storeNameVal}" placeholder="Nama Toko Anda">
        </div>
        <div class="field">
          <label for="del-otp">Kode OTP 6 Digit (dari email)</label>
          <input id="del-otp" name="otp" type="text" inputmode="numeric" pattern="[0-9]{6}" maxlength="6" required placeholder="123456">
        </div>
        <button type="submit" class="btn-primary btn-danger">Konfirmasi Hapus Akun &amp; Toko</button>
      </form>
    `;
  } else {
    formHtml = `
      <form method="POST" action="/delete-account/request-otp" class="form-box">
        <div class="field">
          <label for="del-email">Email Akun Owner BobKasir</label>
          <input id="del-email" name="email" type="email" required value="${emailVal}" autocomplete="email" placeholder="owner@tokoanda.id">
        </div>
        <button type="submit" class="btn-primary">Kirim Kode OTP Verifikasi</button>
      </form>
    `;
  }

  const contentHtml = `
    <h1>Hapus Akun &amp; Data Toko</h1>
    <p class="meta-line">Layanan penghapusan akun resmi untuk pengguna aplikasi BobKasir</p>
    <p>Halaman ini memungkinkan pemilik toko (Owner) mengajukan penghapusan akun dan seluruh data toko tanpa harus membuka aplikasi kasir.</p>
    <ol>
      <li><strong>Data yang dihapus setelah 14 hari:</strong> akun staf, perangkat terdaftar, produk, kategori, stok, shift, reservasi, pesanan, dan log audit.</li>
      <li><strong>Data yang tetap disimpan sementara/terbatas:</strong> catatan faktur pembayaran langganan untuk kepatuhan pembukuan serta hash satu arah email dan perangkat guna mencegah penyalahgunaan uji coba gratis.</li>
      <li><strong>Masa tenggang 14 hari:</strong> pengajuan dapat dibatalkan kapan saja selama 14 hari sebelum penghapusan permanen berjalan.</li>
    </ol>
    ${alertHtml}
    ${formHtml}
    <p class="meta-line" style="margin-top: 20px;">Kendala akses email? Hubungi <span class="mono">${supportEmail}</span>.</p>
  `;

  return renderLayout({
    title: 'Hapus Akun & Toko',
    activePath: '/delete-account',
    description: 'Formulir pengajuan penghapusan akun dan data toko BobKasir.',
    contentHtml
  });
}

module.exports = {
  renderPrivacyPage,
  renderTermsPage,
  renderDeleteAccountPage
};
