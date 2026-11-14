# BobKasir Backend Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Membangun backend Express.js (JavaScript) + Prisma PostgreSQL + Socket.IO untuk BobKasir v0.4 di `backend/`, lengkap dengan tes otomatis in-memory (`node --test`) tanpa Docker serta 3 halaman web publik bertema Terakota Hangat/Malam.

**Architecture:** Modular Express monolith dengan `createApp(deps)` yang menerima `prisma`, `mailer`, `doku`, `fcm`, `storage`, dan `googleVerifier` agar seluruh rute HTTP dapat diuji end-to-end dengan adapter in-memory saat PostgreSQL lokal belum terpasang, sekaligus siap langsung dipakai ke PostgreSQL asli via `prisma migrate`. Semua akses data tenant wajib difilter oleh `store_id` dari token JWT terverifikasi.

**Tech Stack:** Node.js 24, Express 4/5, Prisma (`@prisma/client` PostgreSQL), Socket.IO, Zod, bcrypt, jsonwebtoken, nodemailer, google-auth-library, firebase-admin, multer, `@aws-sdk/client-s3`, helmet, cors, `node --test`.

**Spec:** `docs/superpowers/specs/2026-11-14-bobkasir-backend-design.md` (merujuk `PRD_BobKasir.md` v0.4)

## Global Constraints

- **No Docker:** tidak boleh membuat `Dockerfile` maupun `docker-compose.yml`.
- **Multi-tenant strictness:** setiap query toko wajib menyertakan filter `store_id` dari `req.auth.storeId`, tidak pernah dari `req.body` atau `req.params`.
- **OTP rules (PRD 4.4):** 6 digit numerik, kadaluarsa 10 menit, hangus pada percobaan salah ke-5 (`attempts >= 5`), cooldown kirim ulang 60 detik, maksimal 5 pengiriman per jam per email, disimpan ter-hash (`HMAC-SHA256`).
- **Harga & satuan (PRD 5.2, 6.2, 9.2):** harga dalam rupiah integer (`Rp45.000` mingguan +7 hari, `Rp150.000` bulanan +30 hari), `qty` dan `stock_qty` mendukung desimal 3 angka (`Decimal(12,3)`).
- **Komentar kode & UI web (antislop DURING):** bebas em dash (`—`), bebas buzzword/klaim fiktif, komentar singkat hanya menjelaskan *why*, halaman web publik memakai Tema 3 Terakota Hangat + Mode Gelap Terakota Malam teruji WCAG AA dan responsif.
- **TDD & YAGNI:** tulis tes gagal dulu, amati gagal, tulis implementasi minimal untuk lulus, lalu jalankan full suite. Tidak membangun fitur Fase 2/3.

## Review Focus

1. **Cross-tenant data isolation:** user/token dari Toko A mencoba membaca/mengubah ID kategori, produk, order, reservasi, shift, atau perangkat milik Toko B (harus selalu `404`/`403` dan tidak membocorkan keberadaan record).
2. **Double-spend / idempotensi webhook & sync:** webhook DOKU `qr-mpm-notify` yang dikirim 2x atau paralel untuk `invoice_number` yang sama hanya boleh menambah masa aktif sekali; mutasi outbox `sync/push` dengan `mutation_id` duplikat tidak boleh menggandakan pembayaran atau pengurangan stok.
3. **Celah langganan & trial offline:** pendaftaran ulang dengan email atau `device_fingerprint` yang pernah klaim trial harus langsung masuk status `locked` (`grace_days = 0`); mutasi offline dengan `clientTimestamp > graceEndsAt` saat `sync/push` harus ditolak.
4. **Kalkulasi uang & shift:** kombinasi diskon item + diskon bill + `tax_inclusive` vs `tax_exclusive` + service charge + pembulatan + DP reservasi + refund tunai setelah shift asli ditutup tidak boleh menghasilkan pecahan mengambang (`NaN`/float drift) atau mengubah `expected_cash` shift yang sudah tutup.
5. **Proteksi Open Bill & RBAC Kasir:** kasir yang menghapus/mengurangi item pada `open` bill yang sudah tersimpan (`is_saved_open_bill = true`) atau memberi diskon melebihi `cashier_max_discount_pct` tanpa `supervisorPin`/`approvalToken` valid harus ditolak `403`, sedangkan Manager/Owner cukup menyertakan `reason`.

---

### Task 1: Scaffolding, Prisma Schema (26 Tabel), Config & Core Lib

**Files:**
- Create: `backend/package.json`
- Create: `backend/.env.example`
- Create: `backend/prisma/schema.prisma`
- Create: `backend/src/config/env.js`
- Create: `backend/src/lib/errors.js`
- Create: `backend/src/lib/crypto.js`
- Create: `backend/src/lib/money.js`
- Create: `backend/src/lib/timezone.js`
- Create: `backend/src/lib/rateLimit.js`
- Test: `backend/test/unit/core.test.js`

**Interfaces:**
- Produces:
  - `loadEnv(overrides?)` -> config object tervalidasi
  - `AppError(status, code, message, details?)`
  - `hashOtp(code, secret)`, `generateOtpCode()`, `hashSha256(value)`, `createOfflinePinVerifier(pin, salt)`, `verifyOfflinePinVerifier(pin, stored)`, `signAccessToken(payload, cfg)`, `verifyAccessToken(token, cfg)`, `signSubscriptionToken(payload, cfg)`, `verifySubscriptionToken(token, cfg)`, `signApprovalToken(payload, cfg)`, `verifyApprovalToken(token, cfg)`
  - `parseRupiah(input)` -> integer rupiah; `roundDecimalQty(qty)` -> number/Decimal3; `calculateBillTotals(input, settings)` -> `{ subtotal, itemDiscountTotal, billDiscountAmount, serviceAmount, taxAmount, taxInclusive, roundingAmount, totalAmount, totalCostAmount }`
  - `getPeriodRanges(period, referenceDate, timezone)` -> `{ startUtc, endUtc, prevStartUtc, prevEndUtc, hourOffsetMinutes }`
  - `createRateLimiter({ windowMs, max })` -> middleware / check function

- [ ] **Step 1: Inisialisasi `backend/package.json`, `.env.example`, dan `prisma/schema.prisma` (26 tabel lengkap sesuai desain)**
- [ ] **Step 2: Jalankan `npm install` di `backend/` dan `npx prisma validate` (Expected: exit 0)**
- [ ] **Step 3: Tulis tes gagal di `backend/test/unit/core.test.js` untuk `parseRupiah`, `calculateBillTotals` (eksklusif, inklusif+service, pembulatan 100/500/1000, DP reservasi), token langganan Ed25519/HMAC, verifier PIN offline, dan rentang waktu WIB/WITA/WIT jam-yang-sama**
- [ ] **Step 4: Jalankan `node --test test/unit/core.test.js` dan pastikan GAGAL (modul belum ada)**
- [ ] **Step 5: Implementasikan `env.js`, `errors.js`, `crypto.js`, `money.js`, `timezone.js`, `rateLimit.js`**
- [ ] **Step 6: Jalankan `node --test test/unit/core.test.js` dan pastikan SEMUA LULUS**

---

### Task 2: In-Memory Prisma Store & Adapters (`mailer`, `googleAuth`, `doku`, `fcm`, `storage`)

**Files:**
- Create: `backend/src/lib/inMemoryPrisma.js`
- Create: `backend/src/adapters/mailer.js`
- Create: `backend/src/adapters/googleAuth.js`
- Create: `backend/src/adapters/doku.js`
- Create: `backend/src/adapters/fcm.js`
- Create: `backend/src/adapters/storage.js`
- Test: `backend/test/unit/adapters.test.js`

**Interfaces:**
- Consumes: `crypto.js`, `errors.js`, `env.js`
- Produces:
  - `createInMemoryPrisma()` -> object kompatibel Prisma untuk semua 26 tabel + `$transaction`
  - `createMailer(cfg)` -> `{ sendOtpEmail({ to, purpose, code, name }), sendSubscriptionReminder({ to, storeName, stage, expiresAt }) }`
  - `createGoogleVerifier(cfg)` -> `{ verifyIdToken(idToken) -> { sub, email, emailVerified, name, picture } }`
  - `createDokuClient(cfg)` -> `{ createDynamicQris({ invoiceNumber, amount, validityMinutes }), verifyWebhookSignature({ headers, rawBody, endpointPath }) }`
  - `createFcmClient(cfg)` -> `{ sendToTokens(tokens, notification, data) }`
  - `createStorage(cfg)` -> `{ saveFile({ buffer, mimeType, originalName, folder }), deleteFile(urlOrKey) }`

- [ ] **Step 1: Tulis tes gagal di `backend/test/unit/adapters.test.js` untuk DOKU Direct API SNAP (`SHA256withRSA` stringToSign B2B token, `HMAC-SHA512` `qr-mpm-generate`, verifikasi `X-SIGNATURE` webhook valid vs body dimodifikasi, dan `storage` lokal + proteksi path traversal)**
- [ ] **Step 2: Jalankan `node --test test/unit/adapters.test.js` dan pastikan GAGAL**
- [ ] **Step 3: Implementasikan `inMemoryPrisma.js` dan kelima adapter (`mailer`, `googleAuth`, `doku`, `fcm`, `storage`)**
- [ ] **Step 4: Jalankan `node --test test/unit/*.test.js` dan pastikan SEMUA LULUS**

---

### Task 3: Middleware + Auth, Account, & Staff Modules

**Files:**
- Create: `backend/src/middleware/auth.js`
- Create: `backend/src/middleware/rbac.js`
- Create: `backend/src/middleware/validate.js`
- Create: `backend/src/middleware/subscription.js`
- Create: `backend/src/modules/auth/auth.service.js`
- Create: `backend/src/modules/auth/auth.routes.js`
- Create: `backend/src/modules/account/account.routes.js`
- Create: `backend/src/modules/staff/staff.routes.js`
- Create: `backend/src/app.js`
- Test: `backend/test/api/auth.test.js`

**Interfaces:**
- Consumes: `crypto.js`, `errors.js`, `rateLimit.js`, `mailer`, `googleVerifier`
- Produces:
  - `computeSubscriptionState(sub, now?)` -> `{ status, trialStartedAt, expiresAt, graceEndsAt, daysRemaining, isLocked }`
  - `issueSubscriptionToken(store, sub, cfg)` -> signed offline token string
  - `createApp(deps)` -> Express application instance
  - Routes `/api/auth/*`, `/api/account/*`, `/api/staff/*`, `/api/devices/*`

- [ ] **Step 1: Tulis tes gagal di `backend/test/api/auth.test.js` mencakup: register+OTP (6 digit, 5x salah hangus, cooldown 60s, max 5/jam), trial sekali per email/device (pendaftar ulang langsung `locked`), login Google (owner baru & manager/kasir yang diundang tanpa OTP), login email+sandi tanpa OTP, switch PIN di tablet sama, verifikasi supervisor PIN, ganti email 2 OTP (lama+baru + tolak duplikat), staff CRUD, revoke device langsung blokir refresh/access**
- [ ] **Step 2: Jalankan `node --test test/api/auth.test.js` dan pastikan GAGAL**
- [ ] **Step 3: Implementasikan middleware, `auth`, `account`, `staff`, dan skeleton `app.js`**
- [ ] **Step 4: Jalankan `node --test test/api/auth.test.js` dan pastikan SEMUA LULUS**

---

### Task 4: Subscriptions (DOKU Checkout + Webhook), Settings, Receipt, Uploads, Backup & Delete Store

**Files:**
- Create: `backend/src/modules/subscriptions/subscriptions.service.js`
- Create: `backend/src/modules/subscriptions/subscriptions.routes.js`
- Create: `backend/src/modules/settings/settings.routes.js`
- Create: `backend/src/modules/uploads/uploads.routes.js`
- Create: `backend/src/modules/audit/audit.routes.js`
- Modify: `backend/src/app.js`
- Test: `backend/test/api/subscriptions-settings.test.js`

**Interfaces:**
- Consumes: `doku`, `fcm`, `storage`, `auth`, `rbac`, `subscription`, `computeSubscriptionState`, `issueSubscriptionToken`
- Produces: Routes `/api/subscriptions/*`, `/api/webhooks/doku`, `/v1.0/qr/qr-mpm-notify`, `/api/settings/*`, `/api/backup/export`, `/api/uploads`, `/api/audit-logs`, `recordAuditLog(prisma, entry)`

- [ ] **Step 1: Tulis tes gagal di `backend/test/api/subscriptions-settings.test.js` mencakup: checkout mingguan/bulanan, webhook DOKU SNAP verifikasi signature + idempoten 2x call, upgrade mingguan ke bulanan menyambung sisa hari, locked state blokir mutasi (`402`) tapi izinkan baca laporan/backup/bayar langganan, saklar mode F&B vs Retail, receipt settings selalu pertahankan brand BobKasir, request/cancel hapus toko 14 hari, isolasi tenant `store_id`**
- [ ] **Step 2: Jalankan tes dan pastikan GAGAL**
- [ ] **Step 3: Implementasikan `subscriptions`, `settings`, `uploads`, `audit`, dan daftarkan di `app.js`**
- [ ] **Step 4: Jalankan tes dan pastikan SEMUA LULUS**

---

### Task 5: Catalog (Categories, Variant Groups & Options, Products, Barcode, Decimal Qty, Open Price, Stock)

**Files:**
- Create: `backend/src/modules/catalog/catalog.routes.js`
- Modify: `backend/src/app.js`
- Test: `backend/test/api/catalog.test.js`

**Interfaces:**
- Consumes: `money.js` (`parseRupiah`, `roundDecimalQty`), `recordAuditLog`, `syncAppend` (helper pencatat `sync_changes`)
- Produces: Routes `/api/categories/*`, `/api/variants/*`, `/api/products/*` (termasuk `GET /api/products/barcode/:sku` dan `POST /api/products/:id/stock-adjustment`)

- [ ] **Step 1: Tulis tes gagal di `backend/test/api/catalog.test.js` mencakup: RBAC (kasir tidak bisa CRUD produk/kategori), tolak hapus kategori yang masih punya produk (`409`), parsing `"Rp50.000"`, `cost_price` (HPP), `is_open_price`, `allow_decimal_qty`, scan barcode SKU unik per toko, stok auto `out_of_stock` saat 0, soft delete produk, dan isolasi antar toko**
- [ ] **Step 2: Jalankan tes dan pastikan GAGAL**
- [ ] **Step 3: Implementasikan `catalog.routes.js` dan pasang di `app.js`**
- [ ] **Step 4: Jalankan tes dan pastikan SEMUA LULUS**

---

### Task 6: POS Orders, Open Bill Protection, Split Bill, Reservations, Cancel Requests & Shifts

**Files:**
- Create: `backend/src/modules/shifts/shifts.routes.js`
- Create: `backend/src/modules/reservations/reservations.routes.js`
- Create: `backend/src/modules/orders/orders.service.js`
- Create: `backend/src/modules/orders/orders.routes.js`
- Modify: `backend/src/app.js`
- Test: `backend/test/api/pos-orders-shifts.test.js`

**Interfaces:**
- Consumes: `money.js`, `catalog`, `auth` (`verifyApprovalToken`), `fcm`, `recordAuditLog`
- Produces:
  - `processOrderCheckout(...)` dan `applyStockDelta(...)` (dipakai ulang oleh `sync/push`)
  - Routes `/api/shifts/*`, `/api/reservations/*`, `/api/orders/*`, `/api/cancel-requests/*`

- [ ] **Step 1: Tulis tes gagal di `backend/test/api/pos-orders-shifts.test.js` mencakup: buka shift + batas 1 shift open per device/user, `cash_in`/`cash_out`, tutup shift hitung `expected_cash` + peringatan Open Bill + alert selisih kas, Open Bill simpan & proteksi hapus/kurangi item (kasir ditolak tanpa alasan/PIN supervisor, sukses dengan PIN supervisor + catat audit + slip void dapur), batas diskon kasir, split bill bertahap multi-metode (`cash` + `store_qris` + `edc`), konversi reservasi DP ke Open Bill, pembatalan langsung oleh Owner/Manager vs pengajuan Kasir -> setujui (kembalikan stok + `cash_refund` tanpa merusak shift yang sudah tutup), cetak ulang (`copy_number >= 2`)**
- [ ] **Step 2: Jalankan tes dan pastikan GAGAL**
- [ ] **Step 3: Implementasikan `shifts`, `reservations`, `orders.service.js`, dan `orders.routes.js`**
- [ ] **Step 4: Jalankan tes dan pastikan SEMUA LULUS**

---

### Task 7: Sync Engine, Socket.IO Realtime, Dashboard Reports, & Scheduler

**Files:**
- Create: `backend/src/modules/sync/sync.routes.js`
- Create: `backend/src/modules/reports/reports.routes.js`
- Create: `backend/src/realtime/socket.js`
- Create: `backend/src/jobs/scheduler.js`
- Create: `backend/src/server.js`
- Modify: `backend/src/app.js`
- Test: `backend/test/api/sync-reports-scheduler.test.js`

**Interfaces:**
- Consumes: `orders.service.js`, `timezone.js`, `mailer`, `fcm`, `issueSubscriptionToken`
- Produces:
  - Routes `/api/sync/push`, `/api/sync/pull`, `/api/reports/dashboard`
  - `attachSocketIo(httpServer, { jwtSecret, prisma })`
  - `runScheduledJobs({ prisma, mailer, fcm, now? })` (dipanggil oleh interval di `server.js` dan langsung di tes)

- [ ] **Step 1: Tulis tes gagal di `backend/test/api/sync-reports-scheduler.test.js` mencakup: idempoten `sync/push`, toleransi offline sebelum `graceEndsAt` vs tolak setelah `graceEndsAt`, dua HP offline jual produk stok sisa 1 jadi `-1` + peringatan, order selesai tidak tertimpa + split payment baru di-append, `sync/pull` delta + `staffPinDirectory` tanpa `password_hash`, dashboard omzet & laba kotor + perbandingan jam-yang-sama hari ini vs kemarin sesuai timezone WITA/WIB, scheduler H-3/H-1/H-0 idempoten, ringkasan per jam, dan hapus toko permanen setelah 14 hari sambil mempertahankan `trial_claims`**
- [ ] **Step 2: Jalankan tes dan pastikan GAGAL**
- [ ] **Step 3: Implementasikan `sync`, `reports`, `socket.js`, `scheduler.js`, `server.js`**
- [ ] **Step 4: Jalankan tes dan pastikan SEMUA LULUS**

---

### Task 8: Halaman Web Publik (`/privacy`, `/terms`, `/delete-account`), Antislop Delivery Gate & Final Verification

**Files:**
- Create: `backend/src/modules/web/web.routes.js`
- Create: `backend/src/modules/web/templates.js`
- Modify: `backend/src/app.js`
- Test: `backend/test/api/web-pages.test.js`

**Interfaces:**
- Consumes: `auth.service.js` (OTP delete_store), `settings` (jadwal hapus 14 hari), Tema 3 Terakota Hangat & Terakota Malam
- Produces: Routes `GET /privacy`, `GET /terms`, `GET /delete-account`, `POST /delete-account/request`, `POST /delete-account/confirm`

- [ ] **Step 1: Tulis tes gagal di `backend/test/api/web-pages.test.js` mencakup: status 200 & struktur semantik HTML (`lang="id"`, landmarks, `<h1>`, tombol toggle terang/gelap, tanpa em dash `—`, tanpa klaim fiktif), serta alur 2 tahap permintaan hapus akun via form web (`request` kirim OTP ke email owner + `confirm` jadwalkan hapus 14 hari)**
- [ ] **Step 2: Jalankan tes dan pastikan GAGAL**
- [ ] **Step 3: Implementasikan `templates.js` & `web.routes.js` mengikuti aturan antislop DURING (Terakota Hangat/Malam, WCAG AA, keyboard navigable, mobile responsive)**
- [ ] **Step 4: Jalankan `contrast-check.py` pada pasangan warna web, `npx prisma validate`, dan seluruh suite `npm test` di `backend/`**
- [ ] **Step 5: Jalankan peninjauan akhir (`requesting-code-review`) dan perbaiki temuan Critical/Important bila ada**
