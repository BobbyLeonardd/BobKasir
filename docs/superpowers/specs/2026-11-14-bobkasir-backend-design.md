# Desain Backend BobKasir v0.4 (MVP)

**Tanggal:** 2026-11-14
**Basis spesifikasi:** `PRD_BobKasir.md` (v0.4)
**Pemilik produk:** BobbyCompany
**Status:** Finalisasi desain (menunggu persetujuan user sebelum penulisan rencana implementasi & kode).

---

## 1. Tujuan, Batasan, dan Non-Goals

### Tujuan
Membangun backend API, sinkronisasi real-time, penjadwalan pengingat/penghapusan, penyimpanan berkas, serta 3 halaman web publik untuk aplikasi kasir Android BobKasir di folder `backend/`.

### Non-Goals (Fase 2 / Fase 3 atau di luar permintaan)
- **Tanpa Docker** (sesuai permintaan user: tidak membuat `Dockerfile` maupun `docker-compose.yml`).
- Tidak membuat panel admin BobbyCompany (monitoring memakai dashboard DOKU dan query PostgreSQL).
- Tidak mengimplementasikan fitur Fase 2/3: batal sebagian setelah lunas, stok bahan baku/resep, harga grosir bertingkat, data member/customer, kirim struk via WhatsApp, atau multi-cabang.
- Tidak mengimplementasikan aplikasi Flutter (dikerjakan terpisah setelah backend).

### Kendala Lingkungan Saat Ini
- Mesin lokal saat ini memiliki Node.js `v24.14.1` dan npm `11.11.0`, tetapi belum memiliki PostgreSQL maupun Mailpit lokal.
- **Keputusan arsitektur untuk tes tanpa Postgres lokal:** `createApp(deps)` menerima dependensi (`prisma`, `mailer`, `doku`, `fcm`, `storage`, `googleVerifier`) secara eksplisit. Saat dijalankan di server sungguhan, dependensi memakai Prisma PostgreSQL, Nodemailer SMTP (Brevo/Mailpit), Google Auth, DOKU QRIS, FCM, dan disk/S3. Saat menjalankan `npm test` sekarang, suite tes memakai in-memory Prisma-compatible store dan mock provider sehingga seluruh alur HTTP, auth, sinkronisasi, kalkulasi pajak/diskon/shift/dashboard, webhook idempoten, dan halaman web terverifikasi otomatis dengan `node --test`, dan migrasi Prisma tetap siap dijalankan begitu `DATABASE_URL` PostgreSQL tersedia.

---

## 2. Pendekatan Arsitektur yang Dipilih

**Pilihan yang dipakai:** Modular Express.js monolith (JavaScript, CommonJS atau ESM konsisten — kita pakai CommonJS di Node 24 agar kompatibel langsung dengan ekosistem Prisma/Express tanpa loader tambahan) di `backend/src/` dengan modul per domain (`auth`, `subscriptions`, `catalog`, `orders`, `shifts`, `reservations`, `reports`, `sync`, `settings`, `uploads`, `web-pages`) yang berbagi Prisma Client dan middleware multi-tenant.

**Mengapa bukan alternatif lain:**
- *Microservices:* terlalu kompleks untuk skala awal satu developer/tim kecil dan melanggar prinsip kesederhanaan MVP.
- *Raw `pg` SQL tanpa Prisma:* melenceng dari stack yang sudah ditetapkan PRD bagian 14 (`Express.js + PostgreSQL + Prisma`).
- *Repository abstraction berlapis:* boilerplate berlebih yang tidak dibutuhkan ketika service domain langsung menerima instance `prisma`.

---

## 3. Struktur Direktori `backend/`

```text
backend/
  package.json
  .env.example
  prisma/
    schema.prisma
  src/
    config/
      env.js
    lib/
      crypto.js           # hash OTP, JWT access/refresh, Ed25519/RS256 token langganan offline
      money.js            # parser nominal ("Rp50.000" -> 50000), kalkulasi pajak/service/pembulatan, desimal qty
      timezone.js         # konversi rentang tanggal & jam ramai ke WIB/WITA/WIT
      errors.js           # AppError & error handler konsisten
      rateLimit.js        # rate limiter login, OTP, PIN
      inMemoryPrisma.js   # adapter in-memory kompatibel Prisma untuk npm test tanpa Postgres
    adapters/
      mailer.js           # Nodemailer (Brevo SMTP / Mailpit / in-memory spy untuk tes)
      googleAuth.js       # google-auth-library verifyIdToken
      doku.js             # DOKU Direct API (SNAP QRIS MPM: B2B OAuth RSA + qr-mpm-generate + webhook HMAC-SHA512) + mock mode dev
      fcm.js              # firebase-admin messaging (aman no-op jika kredensial belum diisi)
      storage.js          # local disk (uploads/) atau S3-compatible (R2/MinIO) via env
    middleware/
      auth.js             # verifikasi JWT, user aktif, device belum dicabut, inject storeId
      rbac.js             # requireRole(['owner', 'manager'])
      subscription.js     # requireWritableSubscription (blokir mutasi saat status locked)
      validate.js         # validasi Zod
    modules/
      auth/               # register, OTP, Google, login, refresh, logout, PIN switch, supervisor PIN, reset password
      account/            # profil sendiri, ganti email (2 OTP), ganti sandi (OTP), buat sandi akun Google, perangkat
      staff/              # kelola manager & kasir (undang, ubah role, nonaktif/aktif, kirim ulang, reset PIN)
      subscriptions/      # status langganan, token offline bertanda tangan, checkout DOKU, webhook, riwayat & invoice
      settings/           # store_settings (saklar F&B vs Retail, pajak, QRIS toko, notif), receipt_settings, backup export, hapus toko
      catalog/            # categories, variant_groups, variant_options, products, stock_movements
      orders/             # checkout, open bill, proteksi hapus item open bill, split bill, cancel requests, print logs
      reservations/       # CRUD reservasi + konversi reservasi menjadi open bill dengan potongan DP
      shifts/             # buka/tutup shift, kas masuk/keluar, kasir aktif hari ini, peringatan selisih kas
      reports/            # dashboard omzet & laba kotor, perbandingan jam-yang-sama, rincian terlaris/jam ramai/stok menipis
      sync/               # push outbox idempoten, pull delta cursor sync_changes, Socket.IO room per store_id
      uploads/            # upload gambar produk, logo struk, QRIS statis toko
      audit/              # baca audit_logs (owner only)
      web/                # /privacy, /terms, /delete-account (+ endpoint request/confirm hapus akun)
    jobs/
      scheduler.js        # pengingat H-3/H-1/H-0, ringkasan notif transaksi per jam, eksekusi hapus toko lewat 14 hari
    realtime/
      socket.js           # setup Socket.IO dengan auth JWT & room store:<storeId>
    app.js                # createApp(deps) -> Express app + webhook rawBody + routes
    server.js             # bootstrap HTTP + Socket.IO + Prisma + scheduler
  test/
    ...                   # unit & integration tests (node --test)
```

---

## 4. Desain Skema Database (`prisma/schema.prisma`)

Seluruh 25 tabel inti PRD bagian 14 dimasukkan ke schema PostgreSQL, ditambah `trial_claims` untuk menjaga aturan "1 trial per email & per perangkat" meski toko dihapus:

1. **`stores`**: `id` (UUID), `name`, `status` (`active` | `pending_deletion` | `deleted`), `deletion_requested_at`, `deletion_scheduled_at`, `created_at`, `updated_at`.
2. **`users`**: `id` (UUID), `store_id`, `name`, `email` (unique di antara akun aktif), `password_hash` (nullable untuk user Google murni), `pin_hash` (nullable, bcrypt untuk verifikasi online), `pin_offline_verifier` (nullable, hash SHA-256 bersalt unik per user khusus verifikasi PIN offline di perangkat terotorisasi), `google_sub` (nullable unique), `avatar_url`, `role` (`owner` | `manager` | `kasir`), `status` (`invited` | `active` | `inactive`), `email_verified_at`, `created_at`, `updated_at`.
3. **`devices`**: `id` (UUID), `store_id`, `user_id`, `device_name`, `device_code` (`A`, `B`, `C`... melekat ke fisik perangkat), `device_fingerprint` (unique per `store_id`), `refresh_token_hash`, `fcm_token`, `last_seen_at`, `revoked_at`, `created_at`, `updated_at`.
4. **`otp_codes`**: `id` (UUID), `store_id` (nullable saat pra-daftar), `user_id` (nullable), `email`, `purpose` (`register` | `staff_invite` | `reset_password` | `change_email_old` | `change_email_new` | `delete_store`), `code_hash`, `attempts` (int default 0), `expires_at`, `consumed_at`, `created_at`.
5. **`trial_claims`**: `id` (UUID), `email_hash` (unique nullable), `device_fingerprint_hash` (unique nullable), `claimed_at`. (Dipakai untuk mencegah trial ulang tanpa menyimpan PII setelah akun dihapus.)
6. **`subscriptions`**: `id` (UUID), `store_id` (unique), `plan` (`trial` | `weekly` | `monthly`), `trial_started_at`, `expires_at`, `grace_days` (default 2, atau 0 jika sudah pernah klaim trial), `last_reminder_stage` (`none` | `h3` | `h1` | `h0`), `updated_at`, `created_at`.
7. **`subscription_payments`**: `id` (UUID), `store_id` (nullable setelah toko dihapus permanen demi pembukuan invoice), `invoice_number` (unique), `plan` (`weekly` | `monthly`), `amount` (int: 45000 / 150000), `status` (`pending` | `paid` | `expired` | `failed`), `qris_string`, `qris_url`, `doku_raw` (Json), `expires_at`, `paid_at`, `created_at`.
8. **`categories`**: `id` (UUID), `store_id`, `name`, `sort_order`, `created_at`, `updated_at`.
9. **`variant_groups`**: `id` (UUID), `store_id`, `name`, `is_required`, `selection_type` (`single` | `multiple`), `sort_order`, `created_at`, `updated_at`.
10. **`variant_options`**: `id` (UUID), `store_id`, `group_id`, `name`, `extra_price` (int), `extra_cost_price` (int), `is_available`, `sort_order`, `created_at`, `updated_at`.
11. **`products`**: `id` (UUID), `store_id`, `category_id`, `name`, `sell_price` (int), `cost_price` (int nullable), `is_open_price` (boolean), `sku` (string nullable), `unit` (string default `pcs`), `allow_decimal_qty` (boolean), `track_stock` (boolean), `stock_qty` (Decimal(12,3)), `status` (`available` | `out_of_stock`), `image_url`, `description`, `deleted_at`, `created_at`, `updated_at`.
12. **`product_variant_groups`**: `id` (UUID), `store_id`, `product_id`, `variant_group_id`, `sort_order`.
13. **`stock_movements`**: `id` (UUID), `store_id`, `product_id`, `user_id`, `order_id` (nullable), `type` (`initial` | `adjustment` | `sale` | `cancel_restore`), `delta_qty` (Decimal(12,3)), `balance_after` (Decimal(12,3)), `reason`, `created_at`.
14. **`shifts`**: `id` (UUID), `store_id`, `user_id`, `device_id`, `opening_cash` (int), `opened_at`, `closed_at`, `counted_cash` (int nullable), `expected_cash` (int nullable), `cash_difference` (int nullable), `status` (`open` | `closed`), `notes`.
15. **`cash_movements`**: `id` (UUID), `store_id`, `shift_id`, `user_id`, `order_id` (nullable), `type` (`cash_in` | `cash_out` | `cash_refund`), `amount` (int), `reason`, `created_at`.
16. **`reservations`**: `id` (UUID), `store_id`, `customer_name`, `phone`, `reserved_at`, `party_size` (int), `table_number`, `notes`, `dp_amount` (int default 0), `dp_payment_method` (`cash` | `store_qris` | `edc` | `transfer` | `ewallet` nullable), `dp_shift_id` (nullable), `status` (`pending` | `seated` | `cancelled` | `completed`), `order_id` (nullable), `created_at`, `updated_at`.
17. **`orders`**: `id` (UUID dari klien), `store_id`, `shift_id`, `cashier_id`, `device_id`, `reservation_id` (nullable), `receipt_number` (unique per store), `status` (`open` | `completed` | `pending_cancel` | `cancelled`), `order_type` (`dine_in` | `takeaway` | `delivery` | `retail` nullable), `table_number`, `customer_name`, `notes`, `is_saved_open_bill` (boolean), `kitchen_printed_at`, `subtotal` (int), `discount_type` (`nominal` | `percent` nullable), `discount_value` (int default 0), `discount_amount` (int default 0), `dp_deduction` (int default 0), `service_amount` (int default 0), `tax_amount` (int default 0), `tax_inclusive` (boolean default false), `rounding_amount` (int default 0), `total_amount` (int), `paid_amount` (int default 0), `total_cost_amount` (int default 0), `completed_at`, `cancelled_at`, `created_at`, `updated_at`.
18. **`order_items`**: `id` (UUID), `store_id`, `order_id`, `product_id`, `product_name`, `unit`, `qty` (Decimal(12,3)), `unit_price` (int), `unit_cost_price` (int default 0), `discount_type`, `discount_value` (int default 0), `discount_amount` (int default 0), `line_total` (int), `line_cost_total` (int default 0), `notes`, `is_voided` (boolean default false), `void_reason`, `voided_by_id`, `voided_at`, `updated_at`.
19. **`order_item_options`**: `id` (UUID), `store_id`, `order_item_id`, `variant_group_name`, `variant_option_name`, `extra_price` (int), `extra_cost_price` (int default 0).
20. **`order_payments`**: `id` (UUID), `store_id`, `order_id`, `shift_id` (nullable, shift saat bagian pembayaran diterima), `cashier_id`, `part_index` (int default 1), `split_label`, `method` (`cash` | `store_qris` | `edc` | `transfer` | `ewallet`), `amount` (int), `received_amount` (int nullable), `change_amount` (int default 0), `reference_number`, `paid_at`.
21. **`cancel_requests`**: `id` (UUID), `store_id`, `order_id`, `requested_by_id`, `approved_by_id`, `reason`, `status` (`pending` | `approved` | `rejected`), `decision_note`, `decided_at`, `created_at`.
22. **`store_settings`**: `store_id` (PK & FK), `enable_tables_order_type` (default true), `enable_kitchen_receipt` (default true), `enable_reservations` (default false), `store_qris_image_url`, `timezone` (`Asia/Jakarta`), `tax_enabled` (false), `tax_rate` (Decimal(5,2) default 11), `tax_inclusive` (false), `service_enabled` (false), `service_rate` (Decimal(5,2) default 5), `rounding_unit` (int default 0), `cashier_max_discount_pct` (Decimal(5,2) default 10), `cash_diff_alert_threshold` (int default 10000), `low_stock_threshold` (Decimal(12,3) default 5), `tx_notif_mode` (`every` | `hourly` | `min_amount` | `off`, default `every`), `tx_notif_min_amount` (int default 0), `updated_at`.
23. **`receipt_settings`**: `store_id` (PK & FK), `logo_url`, `header_store_name`, `address`, `phone`, `footer_text`, `show_cashier_name` (true), `show_table_number` (true), `show_order_type` (true), `show_customer_name` (true), `show_tax_detail` (true), `updated_at`.
24. **`print_logs`**: `id` (UUID), `store_id`, `order_id` (nullable), `shift_id` (nullable), `user_id`, `device_id`, `print_type` (`customer` | `kitchen` | `kitchen_void` | `shift`), `copy_number` (int), `created_at`.
25. **`audit_logs`**: `id` (UUID), `store_id`, `user_id`, `device_id`, `action`, `entity_type`, `entity_id`, `details` (Json), `created_at`.
26. **`sync_changes`**: `seq` (BigInt/Int autoincrement), `store_id`, `mutation_id` (unique per store untuk idempotensi), `device_id`, `entity_type`, `entity_id`, `action`, `payload` (Json), `created_at`.

**Aturan isolasi multi-tenant:** Setiap query data toko wajib menyertakan filter `store_id: req.auth.storeId` dari token JWT terverifikasi, bukan dari input request.

---

## 5. Rincian Alur Penting & Endpoint API

### 5.1 Auth, OTP, Google, & Akun (`/api/auth`, `/api/account`, `/api/staff`)
- **Aturan OTP (bagian 4.4):** 6 digit numerik, berlaku 10 menit, hangus setelah 5 kali salah tebak (`attempts >= 5`), jeda kirim ulang minimal 60 detik, maksimal 5 kali kirim per jam per email, disimpan ter-hash (`HMAC-SHA256`).
- **Daftar Owner via Email:** `POST /api/auth/register` -> validasi, buat store + user `status: 'invited'` (belum aktif) + kirim OTP `register`. Setelah `POST /api/auth/verify-register-otp`, akun aktif dan mendapat trial 7 hari (jika `email_hash` & `device_fingerprint_hash` belum ada di `trial_claims`, lalu dicatat di `trial_claims`). *Keputusan desain:* jika email atau `device_fingerprint` sudah pernah mengklaim trial sebelumnya, akun tetap dibuat tetapi `subscriptions.expires_at = now` dan `grace_days = 0` sehingga langsung berstatus `locked` (mencegah celah gratis 2 hari masa tenggang).
- **Daftar / Login Google:** `POST /api/auth/google` -> verifikasi ID token via `google-auth-library`. Jika email cocok dengan user aktif/invited di toko yang sudah ada (termasuk manager/kasir yang diundang owner), langsung login tanpa OTP. Jika belum terdaftar, buat toko + owner baru (tanpa sandi) + trial 7 hari (atau langsung `locked` jika sudah pernah klaim trial).
- **Login Email + Sandi:** `POST /api/auth/login` -> semua role langsung masuk tanpa OTP. Rate-limited per IP & email.
- **Lupa / Reset Sandi:** `POST /api/auth/forgot-password` (kirim OTP) -> `POST /api/auth/reset-password` (verifikasi OTP, ubah sandi).
- **Ganti Kasir di Perangkat Sama via PIN & Offline PIN (bagian 4.1 & 12):**
  - Online: `POST /api/auth/switch-pin` memverifikasi `targetUserId` berada di `storeId` yang sama dan PIN 4-6 digit cocok, memperbarui `devices.user_id` pada perangkat fisik tersebut (`device_code` tetap), serta menerbitkan access & refresh token baru. Target notifikasi FCM Owner/Manager mengecek perangkat dengan sesi aktif ber-role `owner`/`manager` sehingga tablet kasir tidak memunculkan notif owner setelah diganti ke kasir.
  - Offline (PRD bagian 12): `GET /api/sync/pull` menyertakan direktori staf aktif (`id`, `name`, `role`, `status`, `pin_offline_verifier` bersalt unik per user, tanpa pernah mengirim `password_hash` maupun `pin_hash` bcrypt) khusus untuk perangkat toko yang sudah terautentikasi agar tablet tetap bisa ganti kasir dan verifikasi PIN Manager/Owner saat offline.
- **Verifikasi PIN Manager/Owner:** `POST /api/auth/verify-supervisor-pin` -> mengeluarkan token approval berumur pendek (5 menit) untuk hapus item Open Bill atau diskon melebihi batas kasir saat online.
- **Akun Sendiri (`/api/account`):**
  - `GET/PATCH /api/account/me` (ubah nama, foto).
  - `POST /api/account/set-password` (khusus akun Google yang belum punya sandi).
  - `POST /api/account/change-password/request-otp` + `POST /api/account/change-password/confirm` (OTP wajib sesuai PRD 10.6).
  - `POST /api/account/change-pin` (memperbarui `pin_hash` sekaligus `pin_offline_verifier`).
  - `POST /api/account/change-email/request-otp` + `POST /api/account/change-email/confirm` -> tolak jika `newEmail` sudah dipakai akun aktif lain, kirim **2 OTP sekaligus** (ke email lama dan email baru sesuai PRD 4.1), dan wajib validasi keduanya sebelum mengganti `user.email`. Hubungan ke toko tidak putus karena terikat `user.id` dan `store_id`.
  - `GET /api/devices`, `DELETE /api/devices/:id` (keluarkan perangkat).
- **Kelola Staff (Owner only, `/api/staff`):** undang Manager/Kasir (kirim OTP `staff_invite`), aktivasi via `POST /api/auth/accept-invite` (OTP + buat sandi + PIN), ubah role, nonaktifkan/aktifkan kembali, kirim ulang undangan, reset PIN staff.

### 5.2 Langganan, DOKU QRIS, & Token Offline (`/api/subscriptions`, `/api/webhooks/doku`)
- **Paket:** `weekly` (`Rp45.000`, +7 hari) dan `monthly` (`Rp150.000`, +30 hari).
- **Status dinamis:** `trial` -> `aktif` (`active`) -> `masa tenggang 2 hari` (`grace`) -> `terkunci` (`locked`).
- **Token Offline Bertanda Tangan:** Ditandatangani dengan private key asimetris (`Ed25519` atau fallback dev key terkonfigurasi di env) memuat `{ storeId, plan, status, expiresAt, graceEndsAt, maxOfflineDays: 3, serverTime }`. Saat refresh atau sinkronisasi, token diperbarui. Di sisi app, offline hanya diizinkan maksimal 3 hari dan tidak boleh melewati `expiresAt`/`graceEndsAt`.
- **Checkout DOKU QRIS Dinamis (Owner):** `POST /api/subscriptions/checkout` menghasilkan `invoice_number` unik dan memanggil **DOKU Direct API SNAP QRIS MPM** (`https://developers.doku.com/accept-payments/direct-api`):
  1. Ambil token B2B lewat `POST /authorization/v1/access-token/b2b` dengan Asymmetric Signature `SHA256withRSA` (`X-CLIENT-KEY`, `X-TIMESTAMP`, `X-SIGNATURE = Base64(RSA-SHA256(clientId + "|" + timestamp))`).
  2. Generate QRIS dinamis lewat `POST /snap-adapter/b2b/v1.0/qr/qr-mpm-generate` dengan `Authorization: Bearer <token>`, `X-PARTNER-ID`, `X-EXTERNAL-ID`, `X-TIMESTAMP`, `CHANNEL-ID: H2H`, `X-SIGNATURE` (`HMAC-SHA512`), `partnerReferenceNo` (= `invoice_number`), `amount: { value: "45000.00"|"150000.00", currency: "IDR" }`, `merchantId`, `terminalId`, dan `validityPeriod`.
  3. Respons menyimpan `qris_string` (`qrContent` EMVCo agar aplikasi Flutter bisa langsung merender QR + hitung mundur di layar sendiri) dan `referenceNo`. Saat `DOKU_CLIENT_ID`/`DOKU_SECRET_KEY`/`DOKU_PRIVATE_KEY` belum diisi di env lokal, adapter otomatis memakai mode mock deterministik agar dev & tes tetap berjalan.
- **Webhook DOKU (`POST /api/webhooks/doku` dan alias SNAP `POST /v1.0/qr/qr-mpm-notify`):** membaca raw JSON body, memverifikasi `X-SIGNATURE` SNAP (`HMAC-SHA512` terhadap string-to-sign SNAP atau verifikasi kunci publik DOKU bila dikonfigurasi), lalu memproses secara **idempoten** berdasarkan `originalPartnerReferenceNo` (= `invoice_number`) saat `latestTransactionStatus === '00'`. Bila status pembayaran masih `pending`, ubah ke `paid`, balas format JSON sukses SNAP, dan sambung masa aktif:
  - Jika `subscriptions.expires_at > now`, perpanjang dari `subscriptions.expires_at` (sehingga upgrade mingguan -> bulanan menambah +30 hari setelah mingguan habis).
  - Jika sudah lewat, mulai dari `now`.
  - Kirim Socket.IO `subscription:updated` dan push FCM ke Owner.
- **Catatan aktivasi merchant:** Pada dasbor DOKU merchant BobKasir (`dashboard.doku.com/bo`), menu `Integrations` menyediakan pilihan **Direct API**, dan di `Settings -> Service` layanan `QRIS` saat ini berstatus `Updating`. Untuk produksi, unggah RSA Public Key ke menu `Integrations`, salin `Client-Id`, `Secret-Key`, `Merchant-Id`, serta atur Notification URL ke endpoint webhook setelah `QRIS` berstatus `ACTIVE`.
- **Saat `locked`:** Middleware `requireWritableSubscription` menolak mutasi produk/kategori/varian/order/shift/reservasi/staff dengan HTTP `402`, sedangkan login, baca riwayat/laporan, ekspor cadangan, akun sendiri, pengaturan printer, dan pembayaran langganan tetap berjalan.

### 5.3 Katalog, Stok, & Harga Modal (`/api/categories`, `/api/variants`, `/api/products`)
- Parser nominal menerima `"Rp50.000"`, `"50.000"`, maupun `50000` menjadi bilangan bulat rupiah `50000`.
- Kategori yang masih memiliki produk aktif (`deleted_at IS NULL`) ditolak saat dihapus (`409`).
- Produk mendukung `cost_price` (HPP), `is_open_price`, `sku` (barcode), `unit` + `allow_decimal_qty`, `track_stock` + `stock_qty` (`Decimal(12,3)`), serta soft delete (`deleted_at`).
- Saat `track_stock` aktif dan `stock_qty <= 0`, `status` otomatis menjadi `out_of_stock`. Perubahan stok dicatat di `stock_movements` dan perubahan harga/HPP/stok/hapus dicatat ke `audit_logs` + `sync_changes`.

### 5.4 Kasir, Open Bill, Split Bill, Reservasi, Pembatalan, & Shift
- **Urutan hitung bill & akuntansi (bagian 6.5 & 8, *keputusan desain eksplisit*):**
  - Item subtotal = `sum(qty * (unit_price + sum(option.extra_price)) - item_discount)`.
  - `afterDiscount = max(0, itemsSubtotal - billDiscount)`.
  - Bila `tax_inclusive = false` (pajak ditambahkan): `service = round(afterDiscount * serviceRate / 100)` (jika aktif); `tax = round((afterDiscount + service) * taxRate / 100)` (jika aktif); `preRoundTotal = afterDiscount + service + tax`.
  - Bila `tax_inclusive = true` (harga sudah termasuk pajak): `afterDiscount` sudah mengandung pajak; bila service aktif, dasar sebelum pajak diekstrak terlebih dulu `baseExclTax = round(afterDiscount / (1 + taxRate / 100))`, `service = round(baseExclTax * serviceRate / 100)`, `tax = round((baseExclTax + service) * taxRate / 100)`, `preRoundTotal = baseExclTax + service + tax` (bila service mati, `preRoundTotal = afterDiscount` dan `tax = afterDiscount - round(afterDiscount / (1 + taxRate / 100))`).
  - Pembulatan (`0` / `100` / `500` / `1000`): `roundedTotal = roundToNearest(preRoundTotal, roundingUnit)`, `roundingAmount = roundedTotal - preRoundTotal`.
  - **Potongan DP Reservasi:** diperlakukan sebagai uang muka/kredit pembayaran setelah pajak & service (`amountDue = max(0, roundedTotal - dp_deduction)`), sehingga omzet & laba barang tetap utuh di laporan. Bila reservasi dengan DP tunai dibuat saat shift aktif, DP masuk ke `dp_shift_id` agar laci kas tetap seimbang.
- **Open Bill & Proteksi Hapus Item (bagian 6.6):**
  - Simpan Open Bill (`status: 'open'`, `is_saved_open_bill: true`). Tambah item bebas.
  - Menghapus atau mengurangi qty item pada Open Bill yang sudah disimpan/cetak dapur wajib mengirim `reason`, dan bila role pemohon adalah `kasir`, wajib disertai `supervisorPin` atau `approvalToken` dari Manager/Owner. Tercatat di `audit_logs` dan mengembalikan data struk batal dapur.
- **Split Bill & Pembayaran (bagian 6.4 & 6.8):**
  - Mendukung pembayaran tunggal maupun gabungan/split (`cash`, `store_qris`, `edc`, `transfer`, `ewallet`) termasuk pembayaran bertahap per bagian pada Open Bill sebelum lunas penuh (setiap `order_payments` menyimpan `shift_id` tempat pembayaran diterima). Saat `paid_amount + dp_deduction >= total_amount`, status menjadi `completed`, `unit_cost_price` & `total_cost_amount` tersimpan sebagai snapshot HPP, dan stok berkurang otomatis (boleh minus `-1` dengan peringatan stok habis/minus ke Owner & Manager).
- **Reservasi (bagian 6.7):** CRUD reservasi + `POST /api/reservations/:id/convert-to-bill` membuat Open Bill dengan `dp_deduction` otomatis.
- **Pembatalan Berjenjang (bagian 7.2):**
  - Owner/Manager langsung membatalkan dengan alasan wajib.
  - Kasir mengajukan batal dengan alasan wajib (`pending_cancel`), menunggu persetujuan Owner/Manager.
  - Saat disetujui: status order `cancelled`, stok produk berpelacak dikembalikan via `stock_movements`. Untuk pembayaran tunai (dan DP tunai jika ada), dibuat `cash_refund` di `cash_movements`: bila shift asli masih `open` dicatat di shift itu; bila shift asli sudah `closed`, dicatat ke shift `open` milik penyetuju/toko saat ini (atau `shift_id: null` jika belum ada shift terbuka) agar rekonsiliasi shift yang sudah ditutup tidak berubah surut.
- **Shift & Kas Masuk/Keluar (bagian 7.3):**
  - Satu perangkat fisik (`device_id`) dan satu user hanya boleh memiliki paling banyak 1 shift `open` sekaligus (mencegah dua shift mengklaim laci yang sama secara bersamaan).
  - Buka shift (`opening_cash`), catat `cash_in` / `cash_out` dengan nominal dan alasan wajib.
  - Tutup shift menghitung `expected_cash = opening_cash + cash_payments_in_this_shift + cash_in - cash_out - cash_refund_in_this_shift` dan `cash_difference = counted_cash - expected_cash`. Jika ada Open Bill terbuka, respons mengembalikan peringatan/daftar bill terbuka. Jika `|cash_difference| > cash_diff_alert_threshold`, kirim notifikasi ke Owner & Manager.
  - `GET /api/shifts/active` untuk Owner/Manager menampilkan shift terbuka hari ini beserta jumlah transaksi.

### 5.5 Sync Engine & Socket.IO (`/api/sync`)
- `POST /api/sync/push` memproses array mutasi outbox secara berurutan dan idempoten via `mutation_id` di `sync_changes`.
  - **Validasi langganan saat sync offline (*keputusan desain*):** `sync/push` tidak diblokir langsung oleh middleware `locked`, melainkan memeriksa `clientTimestamp` tiap mutasi: mutasi yang dibuat sebelum `graceEndsAt` tetap diterima agar transaksi offline sah tidak hilang, sedangkan mutasi dengan `clientTimestamp > graceEndsAt` ditolak per-item dengan kode `SUBSCRIPTION_LOCKED`. Mutasi juga memvalidasi bahwa `cashier_id` / `approved_by_id` milik `store_id` yang sama.
  - **Konflik pesanan:** Transaksi `completed` tidak pernah ditimpa; pembayaran tambahan (`order_payments`) yang punya UUID baru tetap di-append bila belum ada, sedangkan edit item Open Bill yang datang terlambat setelah bill selesai ditolak dengan status konflik di respons dan dicatat ke `audit_logs`. Dua edit `open` sebelum selesai digabung di level `order_items` (LWW per `item.id` berbasis `updated_at`). Stok diproses dan boleh minus (`-1`) saat dua perangkat offline menjual barang terakhir secara bersamaan, disertai notifikasi peringatan.
  - Produk, kategori, varian, dan pengaturan memakai last-write-wins berbasis timestamp.
- `GET /api/sync/pull?cursor=...` mengembalikan delta `sync_changes` milik `store_id`, `staffPinDirectory` (hanya `pin_offline_verifier`), `nextCursor`, dan `subscriptionToken` terbaru.
- Socket.IO mengautentikasi JWT di handshake, memasukkan socket ke room `store:<storeId>`, dan menyiarkan pembaruan open bill, stok, pengajuan pembatalan, shift, dan status langganan.

### 5.6 Dashboard & Laporan (`/api/reports/dashboard`)
- Akses khusus `owner` & `manager`.
- Menghitung batas hari/minggu/bulan/tahun berdasarkan zona waktu toko (`Asia/Jakarta`, `Asia/Makassar`, `Asia/Jayapura`).
- Periode harian membandingkan "hari ini vs kemarin" **sampai jam-menit-detik yang sama** sesuai waktu toko saat ini.
- Mengembalikan `grossSales` (`sum(subtotal)`), `discounts` (`sum(discount_amount)`), `netSales` (`sum(subtotal - discount_amount - inclusive_tax_extracted)`), `totalCost` (`sum(total_cost_amount)`), `grossProfit` (`netSales - totalCost`), `txCount`, `avgPerTx`, `taxTotal`, `serviceTotal`, `cancelledCount`, `cancelledAmount`, `comparison` (selisih angka + persen), `timeSeries`, `topProducts`, `topVariants`, `byCategory`, `byPaymentMethod`, `byCashier`, `byShift`, `busyHours`, dan `lowStockProducts`.

### 5.7 Scheduler & Notifikasi
- **Notifikasi transaksi:** mode `every` (kirim FCM langsung ke Owner/Manager), `min_amount` (kirim jika `total_amount >= tx_notif_min_amount`), `hourly` (scheduler mengirim ringkasan per jam), `off`.
- **Pengingat langganan:** scheduler memeriksa toko pada H-3, H-1, dan hari H (sekali per tahap memakai `last_reminder_stage`) dan mengirim email Brevo + FCM ke Owner.
- **Hapus toko (bagian 10.8):** setelah konfirmasi OTP + ketik nama toko, toko masuk status `pending_deletion` dengan `deletion_scheduled_at = now + 14 hari` (selama masa tunggu, mutasi toko dibekukan kecuali pembatalan hapus toko dan ekspor cadangan). Selama masa tunggu, Owner dapat membatalkan lewat `POST /api/settings/delete-store/cancel`. Setelah 14 hari lewat, scheduler menghapus permanen data operasional toko dan seluruh akun stafnya (demi kepatuhan hapus akun Google Play), sambil mempertahankan `trial_claims` ter-hash dan catatan ledger `subscription_payments` tanpa PII (`store_id = null`).

### 5.8 Halaman Web Publik (`/privacy`, `/terms`, `/delete-account`)
- Menggunakan **Tema 3: Terakota Hangat** (`#F6F1EA` / `#FFFFFF` / `#2B1D14` / `#9E3E16`) lengkap dengan **Mode Gelap (Terakota Malam)** (`#181310` / `#241D19` / `#F5EDE4` / `#F08A5D`) yang dapat diganti dengan tombol toggle, memenuhi WCAG AA, tipografi `Plus Jakarta Sans`, responsif mobile-desktop, aksesibel keyboard, dan tanpa AI slop.
- `/privacy` dan `/terms` menampilkan informasi jujur sesuai fitur yang benar-benar ada di aplikasi serta placeholder eksplisit `[EMAIL KONTAK RESMI BOBBYCOMPANY]` jika email dukungan belum diisi melalui env `SUPPORT_EMAIL`.
- `/delete-account` menyediakan alur interaktif dua tahap (kirim email owner + nama toko -> kirim OTP ke email owner -> verifikasi OTP + konfirmasi nama toko untuk menjadwalkan penghapusan 14 hari, lengkap dengan state loading/empty/error dan validasi).

---

## 6. Keamanan & Pengujian

- JWT access token berumur pendek (mis. 15 menit) + refresh token per perangkat (mis. 30 hari, disimpan sebagai hash SHA-256 di `devices`).
- Password & PIN di-hash dengan `bcrypt` (cost 10 di produksi; boleh diturunkan lewat env hanya pada tes agar cepat).
- Rate limiter pada login, switch PIN, request OTP, dan verifikasi OTP.
- `helmet`, CORS terkonfigurasi, batas ukuran JSON body, validasi Zod di semua endpoint mutasi, serta sanitasi ekstensi/MIME upload.
- Pengujian memakai `node --test` dengan in-memory Prisma adapter yang menguji seluruh kontrak HTTP, RBAC, multi-tenant isolation, idempotensi webhook DOKU & sync outbox, kalkulasi rupiah/pajak/diskon/pembulatan/HPP/shift, dan respons HTML 3 halaman web.
