# Desain Frontend Flutter BobKasir v0.4 (MVP)

**Tanggal:** 2026-11-15
**Basis spesifikasi:** `PRD_BobKasir.md` (v0.4), `mockup-tema-bobkasir.html`, dan kontrak API aktual di `backend/`
**Pemilik produk:** BobbyCompany
**Pendekatan dipilih:** Opsi 1 (Offline-First SQLite Canonical via `drift` + Hybrid Outbox + Adapter Platform/Hardware)
**Lokasi kode:** `app/` (sejajar dengan `backend/`) + patch prasyarat terarah di `backend/`
**Status:** Disetujui user (siap masuk tahap planning & implementasi)

---

## 1. Tujuan, Konteks, dan Non-Goals

### Tujuan
Membangun aplikasi POS Android **BobKasir** berbasis Flutter di `app/` untuk usaha umum (F&B/kedai maupun toko retail/jasa) dengan pola **offline-first multi-perangkat**:
- Kasir, manager, dan owner dapat melakukan transaksi jualan, open bill, split bill, buka/tutup shift, catat kas masuk/keluar, scan barcode, cetak struk thermal Bluetooth (termasuk chunked bitmap 58mm + buka cash drawer RJ11), serta melihat riwayat dan laporan dashboard lokal meskipun internet putus total.
- Terhubung penuh ke `backend/` Express + Prisma + PostgreSQL lewat REST API, batch sync `/api/sync/push` & `/api/sync/pull`, dan Socket.IO realtime.
- Mengimplementasikan visual **Tema 3: Terakota Hangat** (Mode Terang & Mode Gelap Terakota Malam), tipografi `Plus Jakarta Sans` dengan `tabularFigures`, motif "Struk Kertas" bergerigi bawah, dial antislop `ENERGY 1 / RHYTHM 1 / MOTION 1`, dan 3 layout responsif nyata untuk HP potret (`< 600dp`), tablet kecil/potret (`600dp - 960dp`), serta tablet lanskap (`> 960dp`).

### Ruang Lingkup Tambahan Prasyarat (`backend/` Patch Terarah) & Non-Goals
- **Patch prasyarat terarah di `backend/` (disetujui user sebelum build Flutter):**
  - `POST /api/sync/push`: tambah isolasi error per-mutasi (`try/catch`) dengan array `results[]` (`applied` | `needs_approval` | `error`), dukung `entityType: 'variant_group'` (beserta opsi & client UUID), `variantGroupIds` pada `product`, serta hormati optional client UUID `id` untuk `OrderItem` pada `order:create`.
  - Endpoint REST yang dapat dipakai lintas sync/replay (`POST /api/variant-groups`, `POST /api/variant-groups/:id/options`, `POST /api/products`, `POST /api/reservations`, `POST /api/reservations/:id/check-in`, `PATCH /api/orders/:id`): hormati optional client UUID `id` dan emit `sync_changes` pada perubahan opsi varian serta `cash_movements`.
  - Audit `Buka Laci Manual`: tambah `POST /api/shifts/:id/drawer-open` (alasan wajib, menulis `AuditLog` `'cash_drawer.manual_open'`) agar tampil di Log Aktivitas Owner.
  - Paginasi riwayat & shift: tambah parameter paginasi opsional (seperti `offset`/`before` dan opsi `includeMovements` pada `/api/shifts`) pada `GET /api/orders` & `GET /api/shifts` tanpa mengubah perilaku default yang sudah ada.
  - **Tanpa partial-qty void di backend:** pengurangan/penghapusan item Open Bill memakai **Void Baris Penuh** (`POST /api/orders/:orderId/items/:itemId/void`).
- **Tanpa Docker** (`Dockerfile` atau `docker-compose.yml` dilarang di repo).
- **Tidak membangun fitur Fase 2/3:** batal sebagian setelah lunas, stok bahan baku/resep, harga grosir bertingkat, data member/customer, kirim struk via WhatsApp, multi-cabang, panel admin BobbyCompany, build iOS, maupun printer jaringan LAN.
- **Tidak menginventarisasi aset grafis akhir atau data fiktif:** logo tetap memakai teks placeholder `"BobKasir"` + `"by BobbyCompany"` sesuai PRD bagian 1 & 19; tidak ada angka statistik dummy di tampilan produksi.

---

## 2. Kendala & Penyelarasan dengan Backend Aktual

Hasil inspeksi `backend/src/` dan lingkungan lokal menemukan beberapa fakta teknis penting yang langsung menentukan desain frontend:

1. **Lingkungan Flutter Lokal:** Flutter `3.47.9` (Dart `3.13.7`), Android SDK `37.0.0`, dan Java 25 lolos `flutter doctor` tanpa error. Target Android diset ke `minSdk = 26` (Android 8.0) sesuai PRD bagian 13.
2. **Perbedaan `/api/sync/push` vs Endpoint REST Lainnya (`backend/src/modules/sync/sync.routes.js`):**
   - `POST /api/sync/push` mendukung `entityType`: `order` (`action: 'create'` saja), `shift`, `product`, `category`, `variant_group` (ditambahkan pada patch prasyarat beserta `variantGroupIds` di `product` & client UUID `OrderItem.id`), `store_settings`, dan `receipt_settings`, dengan hasil per-item `results[]`.
   - Aksi seperti `cash-movements` (`POST /api/shifts/:id/cash-movements`), `drawer-open` (`POST /api/shifts/:id/drawer-open`), `cancel-request` (`POST /api/orders/:id/cancel-request`), edit/tambah item open bill (`PATCH /api/orders/:id`), void baris item open bill (`POST /api/orders/:orderId/items/:itemId/void`), cicilan/pelunasan open bill (`POST /api/orders/:id/payments`), pencatatan log cetak (`POST /api/orders/:id/print-logs`), manajemen reservasi (`/api/reservations*`), dan penyesuaian stok manual (`/api/products/:id/stock-adjust`) berjalan sebagai endpoint REST replay.
   - **Solusi di Flutter:** Satu antrean FIFO kronologis (`sync_outbox`) menampung mutasi `/api/sync/push` maupun aksi REST replay. Saat shift dibuka (`shift:create`), ada order + kas masuk/keluar di shift tersebut, lalu shift ditutup (`shift:upsert closed`), seluruh item dikirim berurutan sesuai `created_at` lokal agar saat `order:create` dan `cash-movements` diproses server, status shift di PostgreSQL masih `open` (mencegah error `SHIFT_REQUIRED` atau `SHIFT_CLOSED`). Client UUID konsisten dipakai lintas lokal & server sehingga tidak perlu temp-to-server ID remapping yang rapuh.
3. **Hak Akses HPP (`costPrice`) & Laba Kotor (`grossProfit`) di Backend:**
   - Backend (`catalog.routes.js`, `orders.service.js`, `reports.routes.js`) mengizinkan `owner` dan `manager` membuka katalog dan laporan dashboard, tetapi **menghapus field HPP (`costPrice`, `totalCostAmount`, `grossProfit`) untuk role selain `owner`**.
   - **Solusi di Flutter:** Tab Dashboard & Produk tetap tampil untuk `owner` dan `manager` sesuai PRD bagian 3. Jika tablet di-bootstrap sebagai `kasir`/`manager` lalu `owner` masuk via `Ganti Kasir (PIN)` saat online, client memaksa full sync `sinceSeq=0` untuk memuat HPP. Saat offline, kolom HPP, input HPP, dan estimasi laba kotor hanya ditampilkan jika `role == 'owner'` DAN data HPP lokal terhidrasi (bukan null), sehingga tidak pernah menghitung laba palsu 100% dari `0`.
4. **Kredensial Firebase / Google / Kunci Ed25519 Offline Token:**
   - Belum ada `google-services.json`, `GOOGLE_CLIENT_IDS`, maupun `backend/.env` aktif.
   - **Solusi di Flutter:** Inisialisasi Firebase (`firebase_core` / `firebase_messaging`) dan `google_sign_in` dibungkus *graceful guard* dan adapter interface. Aplikasi tetap berjalan normal tanpa crash bila `google-services.json` belum dipasang, dan menampilkan pesan jujur ketika pengguna menekan tombol Google Sign-In sebelum konfigurasi siap.
   - Kunci publik Ed25519 verifikasi `subscriptionToken` disuntik lewat `--dart-define=BOBKASIR_SUBSCRIPTION_PUBLIC_KEY_B64=...`. Pada build **release** (`kReleaseMode`), bila kunci kosong atau verifikasi tanda tangan Ed25519 gagal maka sistem fail-closed (`isLocked = true`). Fallback validasi `expiresAt`/`graceEndsAt` tanpa tanda tangan hanya aktif pada build **debug/dev** ketika kunci env belum diisi.
5. **Verifikasi PIN Offline (`scrypt`) & Aturan `Ganti Kasir (PIN)`:**
   - Backend mengirim `staffPinDirectory` berisi `pinOfflineVerifier` berformat `scrypt$<salt_hex>$<derived_hex>` (`crypto.scryptSync(pin, salt, 32)` di `backend/src/lib/crypto.js`).
   - Flutter menggunakan derivasi `scrypt` (via `pointycastle`) yang kompatibel byte-per-byte dengan `Node.js crypto.scryptSync` (N=16384, r=8, p=1, dkLen=32) plus *constant-time comparison*.
   - **Aturan `Ganti Kasir (PIN)` & Keamanan Sesi:** Tablet bersama mewajibkan **Tutup Shift terlebih dahulu** sebelum `Ganti Kasir (PIN)` (1 shift = 1 kasir penanggung jawab laci). Pergantian user akun via PIN (`POST /api/auth/switch-pin`) membutuhkan koneksi **online** agar JWT & refresh token server dirotasi secara sah (mencegah pemalsuan `cashierId`/`role` saat sync). Saat **offline**, verifikasi `scrypt` tetap dipakai untuk **otorisasi Supervisor PIN** (diskon di atas batas kasir & void baris Open Bill) dan penguncian layar lokal tanpa merotasi akun user.
6. **Penyelarasan Enum Kontrak Backend Aktual:**
   - `VariantGroup.selectionType`: `'single' | 'multi'` (bukan `'multiple'`).
   - `OrderPrintLog.printType`: `'receipt' | 'kitchen' | 'void_slip'`.
   - `StoreSettings.txNotifMode`: `'every' | 'min_amount' | 'hourly' | 'off'` (`'min_amount'` dipakai untuk ambang nominal).
   - `User.status`: `'active' | 'invited' | 'pending_verification' | 'suspended' | 'revoked'`.
   - `Order.orderType`: `'dine_in' | 'takeaway' | 'delivery' | 'reguler'`.
   - `OrderPayment.method`: `'cash' | 'store_qris' | 'edc' | 'transfer' | 'ewallet'`.

---

## 3. Pendekatan Arsitektur yang Dipertimbangkan

1. **Opsi 1 (Dipilih): Offline-First SQLite Canonical (`drift`) + Hybrid Outbox & Adapter Hardware/Platform**
   - Semua layar membaca stream reaktif dari database lokal `drift`. Operasi tulis kasir, shift, katalog, open bill, dan laporan berjalan penuh secara lokal terlebih dahulu, lalu masuk ke `sync_outbox` FIFO kronologis. Plugin hardware & layanan eksternal (printer ESC/POS, kamera barcode, FCM, Google Sign-In, file export) diabstraksikan melalui interface tipis di `core/platform/`.
   - *Trade-off:* Membutuhkan sinkronisasi skema lokal yang lengkap dan kesamaan rumus aritmetika dengan `backend/src/lib/money.js` serta `backend/src/lib/timezone.js`, tetapi merupakan satu-satunya pendekatan yang memenuhi seluruh skenario offline PRD (termasuk dashboard & ekspor laporan saat offline).
2. **Opsi 2 (Ditolak): API-First + Cache Tipis + Antrean `order:create` Saja**
   - *Mengapa ditolak:* Tidak memenuhi PRD bagian 8.1 dan 12 untuk manajemen open bill, kas masuk/keluar, edit katalog, serta laporan omzet/laba kotor dan ekspor saat internet mati.
3. **Opsi 3 (Ditolak): Offline-First Monolitik Tanpa Adapter Hardware/Platform**
   - *Mengapa ditolak:* Startup berisiko crash bila `google-services.json` absen, dan logika kasir/checkout tidak dapat diuji dengan `flutter test` tanpa perangkat Android + printer fisik.

---

## 4. Struktur Direktori & Arsitektur Modul (`app/`)

```text
app/
  pubspec.yaml
  assets/
    fonts/                      # PlusJakartaSans Regular, Medium, SemiBold, Bold, ExtraBold + JetBrainsMono
  android/                      # minSdk 26, izin Bluetooth (Android 12+), Camera, Internet, Storage/Media
  lib/
    main.dart
    app.dart                    # Root MaterialApp + theme mode + router auth/subscription guard
    core/
      config/
        app_config.dart         # --dart-define API_BASE_URL, SUBSCRIPTION_PUBLIC_KEY, env flags
      theme/
        bobkasir_theme.dart     # Tema 3 Terakota Hangat & Terakota Malam, Plus Jakarta Sans tabularFigures, radius 12/8/6
        receipt_motif.dart      # CustomPainter pinggiran kertas struk bergerigi (identity motif)
      utils/
        money.dart              # parseRupiah, formatRupiah, roundDecimalQty, computeDiscount, calculateBillTotals
        timezone.dart           # WIB (Asia/Jakarta), WITA (Asia/Makassar), WIT (Asia/Jayapura) & getPeriodRanges
        crypto_offline.dart     # Verifikasi PIN scrypt & Ed25519 subscriptionToken + rule max 3 hari offline <= graceEndsAt
      network/
        api_client.dart         # HTTP client + auto JWT refresh + device fingerprint header + AppError parser
        socket_service.dart     # Socket.IO room store:<id> listener (order, catalog, shift, cancel_request, subscription)
      database/
        app_database.dart       # Drift SQLite database (mirror entitas toko + sync_outbox + sync_meta + app_prefs)
        tables.dart             # Definisi tabel Drift lengkap
      sync/
        sync_engine.dart        # Hybrid FIFO outbox push + /api/sync/pull delta & snapshot + conflict/approval handler
      platform/
        printer_service.dart    # Interface + implementasi print_bluetooth_thermal + esc_pos_utils_plus (chunked 58/80mm + RJ11)
        barcode_service.dart    # Interface + mobile_scanner + keyboard HID listener USB/Bluetooth scanner
        auth_google_port.dart   # Wrapper aman google_sign_in
        push_notif_port.dart    # Wrapper aman firebase_messaging (FCM token + foreground/tap handler)
        export_service.dart     # Generator PNG (chart/ringkasan), PDF, Excel (.xlsx), dan JSON Backup Offline
        device_info_port.dart   # Device fingerprint persisten + deviceName
    features/
      auth/                     # Splash, Login (Email+Sandi / Google), Register+OTP, Staff Invite+OTP, Lupa Sandi, Panduan Awal
      subscription/             # Popup trial, status langganan, banner masa tenggang, layar terkunci, DOKU QRIS dinamis + countdown
      pos/                      # Halaman Kasir utama (katalog kompak/gambar, barcode, varian, qty desimal, open price, keranjang struk, open bill, split bill, pembayaran, struk layar & cetak)
      reservations/             # CRUD reservasi meja + DP + konversi ke Open Bill (muncul hanya jika saklar reservasi aktif)
      shifts/                   # Buka shift, kas masuk/keluar, tutup shift & hitung uang laci, daftar kasir aktif hari ini (Owner/Manager)
      orders/                   # Riwayat pesanan, filter kasir/shift/status/metode/tipe/tanggal, cetak ulang, batal & persetujuan batal
      dashboard/                # Ringkasan Penjualan Bersih & Laba Kotor, periode perbandingan jam-sama, grafik fl_chart, rincian, ekspor
      catalog/                  # CRUD Kategori, Grup Varian, Produk (harga modal HPP, SKU/barcode, satuan desimal, open price, kompres foto ~200KB, stok & penyesuaian stok)
      settings/                 # Kelola Akun Staf (Owner), Printer & Cash Drawer (Semua), Edit Struk + Pratinjau (Owner/Manager), Pengaturan Toko & Saklar Mode Usaha, Akun Sendiri & Perangkat, Log Aktivitas (Owner), Ekspor Cadangan Offline, Hapus Toko (14 hari + OTP), Tentang Aplikasi (Privacy/Terms)
      shared/
        widgets/                # AppShell responsif 3 breakpoint, NumpadKasir, PinPadModal, StateViews (empty/loading/error), StatusStrip
  test/
    unit/                       # money_parity_test, timezone_test, offline_crypto_test, sync_engine_test, escpos_chunker_test
    widget/                     # responsive_layout_test (phone/tablet-compact/tablet-wide), theme_contrast_test, pos_checkout_test, role_visibility_test, open_bill_protection_test
```

---

## 5. Skema Database Lokal (`drift`) & Sinkronisasi

### Tabel Inti SQLite (`drift`)
Database lokal menyimpan seluruh data aktif satu toko terpasang (dibersihkan jika ganti toko/logout total) dengan kolom `store_id` yang eksplisit:
- `local_sessions`: metadata sesi aktif (`user_id`, `store_id`, `store_name`, `store_status`, `role`, `device_id`, `device_code`, `access_token`, `refresh_token`, `subscription_token`, `last_server_time_iso`, `last_online_at_iso`, `last_sync_seq`). (Token sensitif seperti `accessToken` dan `refreshToken` disimpan di `flutter_secure_storage`, sedangkan metadata sesi & `subscriptionToken` bertanda tangan juga disimpan persisten untuk verifikasi offline).
- `staff_directory`: `id`, `name`, `role`, `status`, `pin_offline_verifier` (untuk ganti kasir PIN & verifikasi atasan offline).
- `store_settings_local` & `receipt_settings_local`: seluruh kolom konfigurasi mode usaha (`enableTablesOrderType`, `enableKitchenReceipt`, `enableReservations`), zona waktu (`Asia/Jakarta`, `Asia/Makassar`, `Asia/Jayapura`), pajak (`taxEnabled`, `taxRate`, `taxInclusive`), service (`serviceEnabled`, `serviceRate`), pembulatan (`roundingUnit`), batas diskon kasir, batas selisih kas, batas stok menipis, QRIS statis toko (URL + cache file lokal), serta pengaturan struk (`logoUrl` + cache biner hitam-putih, header, alamat, telepon, footer, toggle tampilan, watermark wajib `"Dibuat dengan BobKasir"`).
- `categories`, `variant_groups`, `variant_options`, `product_variant_groups`, `products`: katalog lokal lengkap (termasuk `costPrice` bila role `owner`, `imageUrl` + `localImagePath` untuk antrean upload foto saat online).
- `shifts` & `cash_movements`: shift aktif di perangkat, riwayat shift toko, dan catatan kas masuk/keluar/refund tunai.
- `reservations`: reservasi meja beserta DP dan tautan `order_id`.
- `orders`, `order_items`, `order_item_options`, `order_payments`, `cancel_requests`, `print_logs`: transaksi lunas, open bill tersimpan (`isSavedOpenBill`, `kitchenPrintedAt`), void item (`isVoided`, `voidReason`, `voidedById`), split bill/pembayaran bertahap, serta pengajuan batal.
- `sync_outbox`: `id` (autoinc urutan FIFO), `mutation_id` (UUID idempoten), `kind` (`sync_push` | `rest_replay` | `file_upload`), `entity_type`, `entity_id`, `action`, `endpoint`, `method`, `payload_json`, `client_updated_at`, `status` (`pending` | `needs_approval` | `failed`), `error_code`, `error_message`, `retry_count`, `created_at`.

### Aturan Sinkronisasi & Proteksi Offline
1. **Nomor Struk Per Perangkat:** Dibentuk deterministik di lokal menggunakan `POS-DDMMYY-<deviceCode>-<4digitSeq>` memakai `timezone` toko dan `deviceCode` perangkat dari sesi server (`A`, `B`, `C`, ...) agar selaras dengan `generateReceiptNumber` di backend dan unik antar-perangkat saat offline.
2. **Hidrasi Awal & Delta Pull:** Setelah login/bootstrap, sinkronisasi memanggil `GET /api/sync/pull?sinceSeq=0` lalu melakukan hidrasi riwayat order (`GET /api/orders` terpaginasi) & riwayat shift beserta `cashMovements` (`GET /api/shifts` terpaginasi) ke SQLite lokal sehingga Dashboard & Riwayat langsung terisi untuk mode offline. Delta pull berikutnya menginkrementasi `sinceSeq`.
3. **Urutan Outbox Hybrid & Pemulihan Approval:**
   - Upload foto lokal (`kind = 'file_upload'`) berjalan lebih dulu sebelum produk/setting memakai `imageUrl` hasil upload; jika sedang offline, foto tetap tampil dari `localImagePath` di perangkat pembuat.
   - Mutasi berurutan (`sync_push` dikelompokkan per run yang terputus oleh `rest_replay` agar urutan waktu tidak terbalik; respons `results[]` per-mutasi menentukan item mana yang sukses atau gagal satu per satu tanpa kehilangan mutasi sebelumnya).
   - **Otorisasi Sinkron (`needs_approval`):** Jika kasir menyetujui diskon di atas `cashierMaxDiscountPct` (`discount_override`) ATAU mem-void baris Open Bill yang sudah tersimpan (`open_bill_void`) memakai PIN atasan secara offline, lalu saat sinkron server mengembalikan `SUPERVISOR_APPROVAL_REQUIRED`, item ditandai `needs_approval`. Banner status memunculkan tombol *"Otorisasi Sinkron"* agar Manager/Owner memasukkan PIN secara online ke `POST /api/auth/verify-supervisor-pin` untuk mendapat `approvalToken`, lalu mutasi dikirim ulang tanpa kehilangan transaksi.
4. **Proteksi Masa Aktif Saat Offline (PRD 12):**
   - `subscriptionToken` Ed25519 diverifikasi saat app dibuka dan sebelum transaksi baru.
   - Penghitung `offlineAnchor`: mencatat `lastServerTime` dan `maxMonotonicElapsed` (waktu berjalan perangkat atau selisih waktu terakhir online).
   - Status dianggap **terkunci (`isLocked`)** apabila:
     - Token tidak valid/tidak ada saat mode offline aktif, ATAU
     - `estimatedNow > graceEndsAt` (melewati masa aktif + masa tenggang 2 hari), ATAU
     - `elapsedOffline > 3 hari` (72 jam sejak koneksi server terakhir), ATAU
     - Terdeteksi jam perangkat dimundurkan (`deviceWallTime < lastObservedWallTime - 5 menit`).
   - Saat terkunci, UI tetap mengizinkan login, lihat riwayat & dashboard lokal, ekspor PDF/PNG/Excel, ekspor cadangan JSON offline, pengaturan printer, akun sendiri, dan halaman bayar langganan DOKU (jika online), tetapi mengunci transaksi baru, buka shift, tambah/edit produk, dan tambah staf.

---

## 6. Desain UI/UX & Navigasi (Tema 3 Terakota Hangat + Antislop DURING)

### Design Read & Token Visual
- **Design Read:** Aplikasi POS kasir Android untuk pemakaian kerja berjam-jam di HP maupun tablet, dengan bahasa visual hangat, bersih, dan tenang pada dial `ENERGY 1 / RHYTHM 1 / MOTION 1`.
- **Palet Warna (sesuai PRD 18.1 & `mockup-tema-bobkasir.html`):**
  - **Mode Terang:** Background `#F6F1EA`, Surface `#FFFFFF`, Surface Alt `#EBE3D8`, Text `#2B1D14`, Muted `#635145`, Border `#806D60`, Divider `#DFD5C8`, Accent tunggal `#9E3E16` (teks `#FFFFFF`), Danger `#B42318` (teks `#FFFFFF`).
  - **Mode Gelap (Terakota Malam):** Background `#181310`, Surface `#241D19`, Surface Alt `#302620`, Text `#F5EDE4`, Muted `#B8A798`, Border `#948273`, Divider `#3B3029`, Accent tunggal `#F08A5D` (teks `#181310`), Danger `#FF7A6B` (teks `#181310`).
  - Saklar Mode Terang/Gelap tersedia **1 ketukan** di header bar maupun di menu Pengaturan.
- **Tipografi & Hierarki Bentuk:**
  - `Plus Jakarta Sans` sebagai font utama dengan `FontFeature.tabularFigures()` wajib aktif pada seluruh nominal rupiah, qty, hitung kembalian, struk, dan tabel laporan.
  - Radius berhirarki: kartu & panel `12dp`, tombol & input `8dp`, badge status `6dp`.
  - Tanpa gradasi biru/ungu, tanpa glassmorphism, tanpa glow, tanpa emoji di teks UI.
  - Warna aksen terakota hanya dipakai untuk aksi utama per layar (tombol **Bayar**, status **Lunas**, CTA submit utama), tidak dipakai sebagai warna ikon navigasi atau bingkai kartu.
- **Motif Identitas "Struk Kertas":**
  - Panel keranjang belanja di layar Kasir dan tampilan bukti transaksi memakai header struk (`No. Struk`, tanggal/jam zona toko, nama kasir) dan pinggiran bawah bergerigi kertas halus (`CustomPainter`), plus footer `"Dibuat dengan BobKasir"` pada pratinjau & cetakan.
- **Kartu Produk Kompak Tanpa Gambar:**
  - Produk tanpa foto tidak menampilkan kotak kosong abu-abu, melainkan otomatis merender **Mode Kartu Teks Kompak** berisi badge inisial 2 huruf + indikator stok (jika `trackStock` aktif) + nama + satuan + harga.

### 3 Kondisi Layout Responsif & Navigasi Role
- **Navigasi per Role:**
  - **Kasir (3 menu):** `Kasir`, `Riwayat`, `Pengaturan`.
  - **Owner & Manager (5 menu):** `Kasir`, `Riwayat`, `Dashboard`, `Produk`, `Pengaturan`.
- **Header Status Alat Global (selalu terlihat di atas):**
  - Nama toko + kasir & status shift aktif + role, chip status koneksi (`Online` / `Offline` / `Menyinkronkan (N antre)`), chip status printer (`Siap` / `Putus: Sambungkan Ulang`), tombol 1-tap `Ganti Kasir (PIN)` (mewajibkan `Tutup Shift` terlebih dulu bila ada shift aktif dan membutuhkan koneksi online), dan tombol 1-tap toggle `Terang/Gelap`.
- **3 Breakpoint Nyata:**
  1. **HP Potret (`< 600dp`):** Bottom Navigation Bar di bagian bawah jangkauan jempol; katalog 2 kolom; tepat di atas Bottom Nav menempel **Bar Struk Ringkas** (`3 item · Rp68.200 [Rincian] [Bayar]`) yang membuka Bottom Sheet rincian struk bila diketuk.
  2. **Tablet Kecil / Potret / HP Lipat (`600dp - 960dp`):** Rail/tab navigasi ringkas di atas/kiri; katalog 2-3 kolom di kiri (`~58%`) dan kertas struk keranjang `320dp` di kanan yang selalu terlihat.
  3. **Tablet Lanskap (`> 960dp`):** Katalog 3-4 kolom di kiri (`~65%`) dan kertas struk keranjang `390dp` di kanan.
- **Saklar Mode Usaha (Kedai F&B vs Retail/Jasa):**
  - Mengikuti `storeSettings`: elemen **Nomor Meja & Tipe Pesanan**, tombol **Cetak Struk Dapur**, dan menu **Reservasi** otomatis disembunyikan total dari layar Kasir & Riwayat jika saklarnya dimatikan.
- **Ketentuan Aksesibilitas & Anti-Bloat UX:**
  - Target tap minimum `48x48 dp` dengan jarak antar tombol minimal `8 dp`.
  - Semua ikon aksi utama memakai teks label yang jelas.
  - Setiap layar data memiliki state **Memuat (Loading)** dengan keterangan apa yang dimuat, **Kosong (Empty)** dengan sebab dan 1 aksi lanjut, dan **Gagal (Error)** dengan pesan jelas + tombol **Coba Lagi**.
  - Numpad buatan sendiri berukuran besar untuk input tunai (dengan tombol cepat `Uang Pas`, `Rp20.000`, `Rp50.000`, `Rp100.000`), input qty desimal, open price, diskon, dan PIN 4-6 digit.

---

## 7. Detail Fitur Per Modul

1. **Auth, Undangan, & Panduan Awal (`features/auth`):**
   - Splash screen dengan teks `"BobKasir"`, versi aplikasi, dan `"by BobbyCompany"` + pengecekan sesi lokal & token langganan.
   - Halaman Masuk (Email + Sandi langsung masuk tanpa OTP, Masuk dengan Google, Lupa/Reset Sandi via OTP 6 digit, dan mode `"Saya diundang sebagai Manager/Kasir"` untuk aktivasi akun via email + OTP + buat sandi & PIN).
   - Halaman Daftar Owner (Nama, Email, Sandi, Nama Toko -> layar input OTP 6 digit dengan timer kirim ulang 60 detik dan batas tampilan error attempt).
   - Popup Trial 7 Hari + Pilihan Paket saat Owner pertama kali aktif, dilanjutkan Panduan Awal ringkas (Tambah Produk, Atur Printer, Edit Struk) yang bisa dilewati.
2. **Langganan & DOKU QRIS (`features/subscription`):**
   - Halaman Status Paket & Sisa Hari (`trial`, `aktif`, `masa tenggang 2 hari`, `terkunci`), pilihan **Paket Mingguan (Rp45.000)** dan **Paket Bulanan (Rp150.000 · Hemat 22%)**.
   - Layar Bayar QRIS Dinamis DOKU (`Merchant: BobKasir`): merender QR EMVCo langsung dari `qrisString` dengan `qr_flutter`, menampilkan nomor invoice `BOB-...`, hitung mundur kedaluwarsa, tombol `Buat QR Baru` bila habis waktu, serta refresh status otomatis lewat Socket.IO (`subscription:updated`) dan tombol cek manual `/api/subscriptions/current`.
   - Riwayat pembayaran & tampilan detail invoice langganan.
3. **Kasir, Open Bill, Split Bill, & Pembayaran (`features/pos`):**
   - Wajib memiliki shift `open` sebelum dapat masuk transaksi (jika belum buka shift, layar menampilkan kartu prompt langsung untuk **Buka Shift** dengan input modal awal laci via numpad).
   - Pencarian produk instan (nama atau SKU), filter kategori, tombol **Scan Barcode Kamera** (`mobile_scanner`) dan input otomatis dari **Scanner USB/Bluetooth HID** (karakter cepat diakhiri Enter langsung menambahkan produk `+1` ke keranjang atau membuka modal varian/open price/desimal).
   - Modal item: pilih grup varian (wajib ditandai jelas, pilih satu atau banyak), input qty desimal (`1,5 kg` dengan koma/titik), input **Harga Bebas (Open Price)**, diskon item, dan catatan item.
   - **Open Bill:** Simpan bill terbuka (isi nama tamu / nomor meja jika aktif), daftar Bill Terbuka lokal + dari perangkat lain (via sync/Socket.IO), tambah item + cetak struk dapur tambahan. **Proteksi hapus/kurangi item:** pada item yang sudah tersimpan atau dicetak ke dapur, tombol `-` tidak bisa mengurangi sebagian qty secara langsung; pengurangan dilakukan lewat aksi **Void Baris Penuh** (`POST /api/orders/:orderId/items/:itemId/void`) yang mewajibkan alasan + PIN Manager/Owner (untuk kasir), mencetak **Struk Batal Dapur (VOID)** untuk seluruh qty baris tsb (lalu kasir menambahkan ulang item qty baru jika masih diperlukan), serta mencatat log aktivitas.
   - **Split Bill:** 3 mode lengkap sesuai PRD 6.8 (Per Item, Bagi Rata N orang, Nominal Bebas), masing-masing bagian dapat memilih metode pembayaran berbeda dan mencetak struk tersendiri hingga sisa tagihan `Rp0`.
   - **Metode Bayar Statis/Pencatatan:** Tunai (hitung kembalian + buka cash drawer RJ11), QRIS Statis Toko (menampilkan gambar QR statis toko jika diunggah owner + tombol `Sudah Dibayar`), Debit/Kredit EDC (+ no. referensi opsional), Transfer Bank, E-Wallet, dan Pembayaran Gabungan.
   - **Layar Struk Pasca-Bayar:** Menampilkan struk di layar lengkap dengan tombol `Cetak Struk Customer`, `Cetak Struk Dapur` (bila aktif), dan `Transaksi Baru`. Cetakan ke-2 dst otomatis berlabel `"CETAK ULANG"` dan tercatat di `print_logs` (`printType`: `'receipt' | 'kitchen' | 'void_slip'`).
4. **Printer ESC/POS & Cash Drawer (`core/platform/printer_service.dart`):**
   - Pindai Bluetooth (meminta izin `BLUETOOTH_SCAN` & `BLUETOOTH_CONNECT` Android 12+), pilih printer utama + opsional printer dapur kedua, atur lebar kertas `58mm` (`384px`) / `80mm` (`576px`), mode cetak `Teks ESC/POS` atau `Mode Gambar` (fallback font printer murah), jumlah salinan, dan tombol **Tes Cetak**.
   - **Chunking Gambar 58mm:** Konversi logo hitam-putih / bitmap struk mode gambar ke raster ESC/POS `GS v 0` dipecah per strip beberapa baris (mis. 24-32 baris per chunk) dengan jeda milidetik antar chunk agar buffer printer thermal 58mm murah tidak macet di tengah struk.
   - **Cash Drawer RJ11:** Kirim perintah `ESC p` (pin 2 atau pin 5 yang bisa dipilih), saklar aktif/nonaktif, pilihan `Hanya Bayar Tunai` vs `Semua Pembayaran`, tombol `Tes Buka Laci`, dan tombol `Buka Laci Manual` di menu kasir yang mewajibkan alasan serta mengirim log ke server lewat `POST /api/shifts/:id/drawer-open` (antre outbox jika offline) agar muncul di Log Aktivitas Owner.
5. **Shift, Kas Masuk/Keluar, & Riwayat (`features/shifts`, `features/orders`):**
   - Menu Shift: buka shift (modal awal), catat **Kas Masuk / Kas Keluar** (wajib nominal + alasan), ringkasan kas berjalan, dan **Tutup Shift** (peringatan bila masih ada Open Bill terbuka, hitung uang fisik laci via numpad, tampilkan perbandingan `Uang Seharusnya` vs `Uang Dihitung` + selisih, serta cetak laporan shift ke printer thermal).
   - **Kasir Aktif Hari Ini (Owner/Manager):** Daftar shift terbuka di semua perangkat toko + jumlah transaksi; tap salah satu nama memfilter daftar Riwayat Pesanan ke kasir/shift tersebut.
   - **Riwayat Pesanan:** Filter tanggal, kasir, shift, status, metode bayar, tipe pesanan, serta pencarian nomor struk/nama tamu. Cetak ulang struk customer & dapur.
   - **Pembatalan Berjenjang:** Owner/Manager batalkan langsung + alasan; Kasir ajukan batal + alasan -> masuk daftar **Menunggu Persetujuan** di halaman Owner/Manager -> Setujui/Tolak (dengan update stok lokal/server & pencatatan refund tunai).
6. **Dashboard & Ekspor Offline (`features/dashboard`, `core/platform/export_service.dart`):**
   - Periode `Hari Ini vs Kemarin (Jam Sama)`, `Minggu Ini`, `Bulan Ini`, `Tahun Ini` memakai zona waktu toko (`WIB` / `WITA` / `WIT`).
   - Saat online mengambil ringkasan teragregasi dari `/api/reports/dashboard`; saat offline (atau sebagai sumber konsisten data lokal) menghitung laporan langsung dari SQLite lokal memakai fungsi yang sama persis dengan backend (dan menampilkan penanda jika backfill riwayat awal masih berjalan).
   - Hierarki visual sesuai PRD 18.2: kartu hero utama **Penjualan Bersih & Estimasi Laba Kotor** (laba kotor tampil untuk `owner` selama data HPP lokal terhidrasi; disembunyikan aman bila belum tersinkron sebagai Owner), perbandingan selisih + persen, grafik batang/garis `fl_chart` dengan judul operasional nyata (*"Jam Ramai Transaksi Hari Ini"* / *"Tren Penjualan Periode Ini"*), rincian produk & varian terlaris, kategori, metode bayar, kasir, shift, serta daftar stok menipis/habis.
   - **Ekspor 4 Format (100% jalan offline dari data lokal):** Cetak Ringkasan ke Printer Bluetooth, Simpan/Bagikan **Gambar PNG** (kartu ringkasan + grafik untuk WhatsApp), **PDF** laporan lengkap, dan **Excel (`.xlsx`)** berisi sheet ringkasan + detail per transaksi (kolom HPP & laba disertakan khusus `owner` saat data HPP terhidrasi).
7. **Produk, Kategori, Varian, & Stok (`features/catalog`):**
   - CRUD Kategori (blokir hapus jika masih dipakai produk aktif), CRUD Grup Varian + Opsi Varian (wajib/opsional, `single`/`multi`, ekstra harga jual & ekstra HPP), CRUD Produk (dukung input nominal `"Rp50.000"` / `"50.000"` / `"50000"`, Open Price, scan barcode SKU ke field produk, satuan & toggle `Boleh angka desimal`, saklar `Lacak stok` + penyesuaian stok masuk/keluar/opname + riwayat pergerakan stok, kompres gambar lokal `~200 KB`).
8. **Reservasi & Pengaturan Lengkap (`features/reservations`, `features/settings`):**
   - Reservasi (hanya muncul jika `enableReservations` aktif): buat, ubah status, catat DP (jika tunai wajib ada shift aktif), dan tombol **Check-in ke Open Bill** dengan potongan DP otomatis.
   - Pengaturan terstruktur sesuai role: Kelola Akun Staf (Owner), Langganan (Owner), Printer & Cash Drawer (Semua), Edit Struk + Pratinjau Langsung (Owner/Manager), Pengaturan Toko & Mode Usaha (Owner/Manager, termasuk unggah gambar QRIS statis toko dan 3 zona waktu Indonesia), **Ekspor Cadangan Offline (`.json`)** untuk **semua role termasuk Kasir** mengekspor antrean `sync_outbox` serta data lokal yang belum tersinkron (Export-only pada MVP, tanpa fitur Import di aplikasi; sedangkan backup penuh toko tetap khusus Owner), Akun Sendiri & Daftar Perangkat Login (Semua), Log Aktivitas (Owner), Hapus Toko dengan OTP + ketik nama toko + status masa tunggu 14 hari & batal hapus (Owner), serta Tentang Aplikasi (versi, kontak, link `/privacy`, `/terms`, `/delete-account`).

---

## 8. Strategi Pengujian & Verifikasi

- **Patch Backend Prerequisite Tests (`cd backend && npm test`):**
  - Pastikan 24 test yang sudah ada tetap lulus + tambah test terarah untuk: isolasi error per-mutasi & `results[]` pada `POST /api/sync/push`, `entityType: 'variant_group'` & `variantGroupIds` serta client UUID `OrderItem.id`, `POST /api/shifts/:id/drawer-open`, emit `sync_changes` pada opsi varian/`cash_movements`, serta paginasi `GET /api/orders` & `GET /api/shifts`.
- **Unit Tests (`flutter test test/unit/`):**
  - Kesesuaian aritmetika `money.dart` (`parseRupiah`, diskon item + bill, pajak eksklusif vs inklusif + service, pembulatan 100/500/1000, DP reservasi, HPP, qty desimal) dengan kasus uji `backend/test/unit/core.test.js`.
  - Perhitungan rentang waktu `timezone.dart` untuk `Asia/Jakarta`, `Asia/Makassar`, dan `Asia/Jayapura` (termasuk perbandingan harian jam-yang-sama).
  - Verifikasi `scrypt` offline PIN kompatibel terhadap output Node.js (`scrypt$<salt>$<hash>`), verifikasi tanda tangan Ed25519 `subscriptionToken`, batas 3 hari offline & deteksi jam mundur.
  - Urutan outbox FIFO hybrid (`sync_push` + `rest_replay`), idempotensi `mutationId`, dan handling `needs_approval`.
  - Generator byte ESC/POS termasuk pemotongan raster bitmap per chunk untuk printer 58mm dan perintah `ESC p` cash drawer.
- **Widget & State Tests (`flutter test test/widget/`):**
  - Verifikasi 3 ukuran layar (`412x915`, `768x1024`, `1280x800`) tanpa overflow (`RenderFlex overflow`) dan target tap >= 48dp.
  - Verifikasi Mode Terang (`Terakota Hangat`) & Mode Gelap (`Terakota Malam`) + kontras AA.
  - Verifikasi menyembunyikan menu berdasarkan role (Kasir 3 tab vs Owner/Manager 5 tab) dan saklar F&B vs Retail (Meja/Tipe Pesanan/Dapur/Reservasi hilang saat dimatikan).
  - Verifikasi alur Checkout 3 ketukan, Open Bill proteksi hapus item (kasir wajib PIN atasan + alasan), Split Bill, serta Empty/Loading/Error states.
- **Static & Build Check:**
  - `flutter analyze` zero errors/warnings.
  - `flutter build apk --debug` (memastikan kompilasi penuh Android `minSdk 26` + seluruh dependensi native lulus).

---

## 9. Yang Ditinggalkan ke Builder / Pelaksana Rencana

- Penamaan widget/file internal di tiap subfolder `features/` selama mengikuti pemisahan layer (`data`, `state`, `presentation`) dan batas role/adapter pada dokumen ini.
- Urutan pemecahan task implementasi di `writing-plans` (fondasi core/database/sync dulu lalu tiap fitur UI) dan konfigurasi detail Gradle/AndroidManifest untuk izin plugin Flutter stabil terbaru.
