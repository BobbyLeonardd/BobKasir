# BobKasir v0.4 Frontend & Prerequisite Sync Patch Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver the prerequisite targeted sync/pagination/audit patches in `backend/` and the complete offline-first Flutter Android POS application in `app/` matching `PRD_BobKasir.md` (v0.4), `mockup-tema-bobkasir.html`, and the approved frontend design spec.

**Architecture:** `backend/` keeps its existing Express + Prisma + Socket.IO architecture with small targeted fixes for per-mutation `/api/sync/push` error isolation, `variant_group` + client UUID support, manual drawer-open auditing, and history pagination. `app/` is structured as an offline-first Drift SQLite + Riverpod application with a chronological FIFO `sync_outbox` (`sync/push` + REST replay + file upload), thin `core/platform/` hardware/SDK adapters, Tema 3 Terakota Hangat/Malam styling, and 3 responsive layouts (`< 600dp`, `600-960dp`, `> 960dp`).

**Tech Stack:** Node.js + Express + Prisma + `node:test` (`backend/`); Flutter `3.47.9` / Dart `3.13.7`, `drift`, `flutter_riverpod`, `go_router`, `dio`, `socket_io_client`, `pointycastle`, `cryptography`, `fl_chart`, `qr_flutter`, `print_bluetooth_thermal`, `esc_pos_utils_plus`, `mobile_scanner`, `image`, `pdf`, `excel`, `flutter_secure_storage`, `google_sign_in`, `firebase_messaging` (`app/`).

**Spec:** `docs/superpowers/specs/2026-11-15-bobkasir-frontend-design.md`

## Global Constraints

- **No Docker:** Never add `Dockerfile` or `docker-compose.yml`. Run Node and Flutter natively.
- **No UTF-8 em dashes (`\u2014`):** Zero `\u2014` characters in code, comments, templates, docs, or UI copy.
- **Local commits on `master` only:** Never push to a remote unless the user explicitly asks.
- **Indonesian Timezones (3 zones):** `Asia/Jakarta` (WIB, default), `Asia/Makassar` (WITA), `Asia/Jayapura` (WIT).
- **Android Platform Floor:** `minSdk = 26`, target Android SDK `37`, clean startup without `google-services.json`.
- **Visual & Accessibility Floor (Tema 3 + Antislop DURING):** `ENERGY 1 / RHYTHM 1 / MOTION 1`; Light `#F6F1EA` / `#FFFFFF` / `#EBE3D8` / `#2B1D14` / `#635145` / `#806D60` / `#DFD5C8` / `#9E3E16` / `#B42318`; Dark `#181310` / `#241D19` / `#302620` / `#F5EDE4` / `#B8A798` / `#948273` / `#3B3029` / `#F08A5D` / `#FF7A6B`; `Plus Jakarta Sans` + `tabularFigures()`; radius `12dp`/`8dp`/`6dp`; minimum `48x48 dp` tap targets with `8dp` gap; zero emojis, zero gradients, zero fake placeholder stats, logo text `"BobKasir"` + `"by BobbyCompany"`.
- **Exact Backend Contract Enums:** `VariantGroup.selectionType` `'single' | 'multi'`; `OrderPrintLog.printType` `'receipt' | 'kitchen' | 'void_slip'`; `StoreSettings.txNotifMode` `'every' | 'min_amount' | 'hourly' | 'off'`; `User.status` `'active' | 'invited' | 'pending_verification' | 'suspended' | 'revoked'`; `Order.orderType` `'dine_in' | 'takeaway' | 'delivery' | 'reguler'`; `OrderPayment.method` `'cash' | 'store_qris' | 'edc' | 'transfer' | 'ewallet'`.
- **Shared Tablet & Open Bill Rules:** `Ganti Kasir (PIN)` requires closing active shift first and online connection; reducing a saved/kitchen-printed Open Bill item uses full-line Void (`POST /api/orders/:orderId/items/:itemId/void`) with no partial-qty void in backend; Offline `.json` backup exports unsynced/outbox data for all roles (export-only in MVP).

## Review Focus

1. **Batch sync partial failure & offline approval recovery:** A mid-batch `SUPERVISOR_APPROVAL_REQUIRED` or `SHIFT_REQUIRED` in `/api/sync/push` must return per-item `results[]` (`needs_approval` / `error`) without rolling back earlier valid mutations, and both `discount_override` and `open_bill_void` must recover online via `"Otorisasi Sinkron"`. Owned by **Task 1** (`backend/`) and **Task 8** (`SyncEngine`).
2. **JS vs Dart rounding & inclusive tax + service parity:** Inclusive tax combined with service charge (`baseExclTax`, `roundingAmount = totalAmount - preRoundTotal`) and half-up vs negative zero rounding must match `backend/src/lib/money.js` to the exact rupiah. Owned by **Task 4** (`money.dart` + `money_parity_test.dart`).
3. **Offline subscription anti-tamper & release fail-closed policy:** Empty `--dart-define` Ed25519 key in release (`kReleaseMode`), tampered signatures, `> 72h` offline, or wall-clock rollback `> 5m` must lock transactions immediately. Owned by **Task 5** (`crypto_offline.dart` + `offline_crypto_test.dart`).
4. **Role/shift HPP leakage & mid-shift kasir switching:** Bootstrapping as `kasir` strips `costPrice`; an `owner` PIN switch online must trigger `sinceSeq=0` refresh, offline Dashboard must hide HPP if unhydrated (never show 100% fake profit), and `Ganti Kasir (PIN)` must block while shift is open or offline. Owned by **Task 8**, **Task 11**, and **Task 15**.
5. **58mm thermal raster buffer stall & saved Open Bill `-` decrement guard:** Large receipt logos/images on cheap 58mm Bluetooth printers must slice `GS v 0` raster commands into `<= 24`-row chunks, and saved Open Bill lines must block direct `-` decrement below saved qty cleanly in favor of full-line Void + Supervisor PIN. Owned by **Task 9** (`escpos_chunker_test.dart`) and **Task 12** (`pos_checkout_and_open_bill_test.dart`).

---

## Milestone A: Targeted `backend/` Prerequisite Patch

### Task 1: Sync Push Error Isolation, Variant Sync, & Client UUID Support (`backend/`)

**Files:**
- Modify: `backend/src/modules/sync/sync.routes.js:16-88,163-389,487-513`
- Modify: `backend/src/modules/orders/orders.routes.js:23-31,188-245`
- Modify: `backend/src/modules/orders/orders.service.js:115-188,374-406`
- Modify: `backend/src/modules/catalog/catalog.routes.js:196-319,419-507`
- Modify: `backend/src/modules/reservations/reservations.routes.js:39-101,152-215`
- Test: `backend/test/api/sync-reports-scheduler.test.js` & `backend/test/api/catalog.test.js`

**Interfaces:**
- Produces HTTP contract extensions:
  - `POST /api/sync/push` accepts `entityType: 'variant_group'`, optional `variantGroupIds: string[]` on `product`, optional `id` on `syncOrderPayloadSchema.items[]`, and catches per-mutation `AppError` inside the loop to emit `{ mutationId, status: 'needs_approval' | 'error', entityId, code, message, httpStatus }` in `results[]`.
  - `POST /api/variant-groups`, `/:id/options`, `POST /api/products`, `POST /api/reservations`, `/:id/check-in` accept optional client UUID `id` and append `sync_changes` when variant options change.

- [ ] **Step 1: Write failing API tests in `backend/test/api/sync-reports-scheduler.test.js` and `backend/test/api/catalog.test.js`**

Add test cases asserting:
1. Batch `POST /api/sync/push` containing `[validShift, kasirOverDiscountOrder, validSecondOrder]` returns HTTP `200` with `results.length === 3`, where `results[0].status === 'applied'`, `results[1]` has `status === 'needs_approval'` and `code === 'SUPERVISOR_APPROVAL_REQUIRED'`, and `results[2].status === 'applied'`.
2. `POST /api/sync/push` with `variant_group` (`id: clientGrpId`, `selectionType: 'multi'`, options with client `id`) followed by `product` referencing `variantGroupIds: [clientGrpId]` and `order:create` passing client `items[0].id` persists exact IDs so `POST /api/orders/:orderId/items/:clientItemId/void` succeeds immediately.
3. `POST /api/variant-groups/:id/options` and `PATCH /api/variant-groups/:groupId/options/:optionId` advance `sync/pull?sinceSeq=...` sequence with `entityType: 'variant_group'`.

- [ ] **Step 2: Run backend tests to verify the new cases fail**

Run: `cd backend && npm test`
Expected: New test assertions FAIL (`500`/`403` batch abort on `sync/push`, `'variant_group'` validation error, `ORDER_ITEM_NOT_FOUND` on client item ID).

- [ ] **Step 3: Implement backend sync isolation, variant sync, and client UUID propagation**

- In `sync.routes.js`: extend `entityType` enum with `'variant_group'`; add optional `id` to `syncOrderPayloadSchema.items[]`, optional `variantGroupIds` to `syncProductPatchSchema`; wrap each `prisma.$transaction(...)` iteration in `try/catch (err)` mapping `AppError` (`SUPERVISOR_APPROVAL_REQUIRED` -> `status: 'needs_approval'`, others -> `status: 'error'`); add `mut.entityType === 'variant_group'` upsert/delete handler syncing options and emitting `appendSyncChange`; sync `productVariantGroup` links when `patch.variantGroupIds !== undefined`.
- In `orders.service.js` & `orders.routes.js`: allow optional `id` in `orderItemSchema`, attach `id: inputItem.id || null` on `resolveItemSnapshot` result, and spread `...(snap.id ? { id: snap.id } : {})` in `tx.orderItem.create` (`createOrderWithTx` and `PATCH /api/orders/:id`).
- In `catalog.routes.js` & `reservations.routes.js`: allow optional `id` on create schemas (`variantGroup`, `option`, `product`, `reservation`, `check-in` items) and emit `appendSyncChange` (`entityType: 'variant_group'`) after option create/patch.

- [ ] **Step 4: Run full backend test suite**

Run: `cd backend && npm test`
Expected: ALL backend tests PASS (`>= 27` tests, 0 failures).

- [ ] **Step 5: Commit Task 1**

```powershell
git add backend/src/modules/sync/sync.routes.js backend/src/modules/orders/orders.routes.js backend/src/modules/orders/orders.service.js backend/src/modules/catalog/catalog.routes.js backend/src/modules/reservations/reservations.routes.js backend/test/api/sync-reports-scheduler.test.js backend/test/api/catalog.test.js
git commit -m "feat(backend): isolate sync push errors and support variant sync and client ids"
```

---

### Task 2: Manual Drawer Audit Endpoint, Cash Movement Sync, & History Pagination (`backend/`)

**Files:**
- Modify: `backend/src/modules/shifts/shifts.routes.js:14-35,154-200`
- Modify: `backend/src/modules/orders/orders.routes.js:62-80`
- Test: `backend/test/api/pos-orders-shifts.test.js`

**Interfaces:**
- Produces HTTP endpoints/params:
  - `POST /api/shifts/:id/drawer-open` `{ reason: string }` -> `201 { logged: true, auditId: string }` writing `AuditLog` `action: 'cash_drawer.manual_open'`, `entityType: 'shift'`.
  - `POST /api/shifts/:id/cash-movements` accepts optional `id?: string` and calls `appendSyncChange` (`entityType: 'cash_movement'`).
  - `GET /api/shifts` accepts `offset` (`skip`) and `includeMovements=true`; `GET /api/orders` accepts `offset` (`skip`).

- [ ] **Step 1: Write failing tests in `backend/test/api/pos-orders-shifts.test.js`**

Assert:
1. `POST /api/shifts/:id/drawer-open` with `{ reason: 'Tukar uang kembalian' }` returns `201`, rejects empty reason with `400`, and appears in `GET /api/audit-logs?action=cash_drawer.manual_open` for Owner.
2. `POST /api/shifts/:id/cash-movements` with client `id` persists that `id` and appears in `GET /api/sync/pull?sinceSeq=...`.
3. `GET /api/orders?limit=2&offset=2` and `GET /api/shifts?limit=1&offset=1&includeMovements=true` paginate cleanly and hydrate `cashMovements`.

- [ ] **Step 2: Run backend tests to verify failure**

Run: `cd backend && npm test`
Expected: New tests FAIL (`404` on `/drawer-open`, ignored `offset` / missing `cashMovements`).

- [ ] **Step 3: Implement endpoints & pagination cleanly**

- In `shifts.routes.js`: parse `const offset = Math.max(0, Number(req.query.offset || 0))`, conditionally include `cashMovements: { orderBy: { createdAt: 'asc' } }` when `req.query.includeMovements === 'true'`, pass `skip: offset` to `findMany`; add `id: z.string().min(1).optional()` to `cash-movements` + `appendSyncChange(..., entityType: 'cash_movement', ...)`; add `POST /:id/drawer-open` validating `{ reason: z.string().trim().min(1).max(200) }`, verifying shift ownership/open status, calling `recordAuditLog(..., action: 'cash_drawer.manual_open', entityType: 'shift', entityId: shift.id, details: { reason })`.
- In `orders.routes.js`: parse `const offset = Math.max(0, Number(req.query.offset || 0))` and pass `skip: offset` to `prisma.order.findMany`.

- [ ] **Step 4: Run full backend test suite**

Run: `cd backend && npm test`
Expected: ALL backend tests PASS (0 failures).

- [ ] **Step 5: Commit Task 2**

```powershell
git add backend/src/modules/shifts/shifts.routes.js backend/src/modules/orders/orders.routes.js backend/test/api/pos-orders-shifts.test.js
git commit -m "feat(backend): add drawer-open audit log, cash movement sync, and history pagination"
```

---

## Milestone B: Flutter Scaffold, Theme, & Deterministic Core

### Task 3: Scaffold `app/`, Bundle Fonts, Configure Android `minSdk = 26`, & Implement Tema 3

**Files:**
- Create: `app/pubspec.yaml`, `app/assets/fonts/*` (`PlusJakartaSans-*`, `JetBrainsMono-Regular.ttf`), `app/android/app/build.gradle.kts`, `app/android/app/src/main/AndroidManifest.xml`
- Create: `app/lib/core/config/app_config.dart`
- Create: `app/lib/core/theme/bobkasir_theme.dart`
- Create: `app/lib/core/theme/receipt_motif.dart`
- Test: `app/test/widget/theme_contrast_test.dart`

**Interfaces:**
- Produces:
  - `AppConfig.fromEnv()` (`apiBaseUrl`, `subscriptionPublicKeyB64`, `isReleaseMode`).
  - `BobKasirColors` (`ThemeExtension<BobKasirColors>`): `bg`, `surface`, `surfaceAlt`, `text`, `muted`, `border`, `divider`, `accent`, `onAccent`, `danger`, `onDanger`, `success`, `warning`; `BobKasirTheme.light()` & `BobKasirTheme.dark()`; `BobKasirTextStyles.tabular(TextStyle?)`.
  - `SerratedReceiptCard` & `ReceiptFooterStamp` widgets (`"Dibuat dengan BobKasir"`).

- [ ] **Step 1: Scaffold Flutter Android project and install verified packages**

Run in `C:\project\BobKasir`:
- `flutter create --org com.bobbycompany --project-name bobkasir --platforms=android app`
- Configure `app/android/app/build.gradle.kts` (`minSdk = 26`, Java 17 / Kotlin JVM target cleanly matching Gradle toolchain, desugaring if needed) and `AndroidManifest.xml` permissions (`INTERNET`, `CAMERA`, `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, `BLUETOOTH` maxSdk 30, `BLUETOOTH_ADMIN` maxSdk 30).
- Bundle `Plus Jakarta Sans` (400, 500, 600, 700, 800) and `JetBrains Mono` (400, 600) `.ttf` files into `app/assets/fonts/` and register in `pubspec.yaml` along with core dependencies (`flutter_riverpod`, `go_router`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `dio`, `socket_io_client`, `flutter_secure_storage`, `pointycastle`, `cryptography`, `uuid`, `intl`, `fl_chart`, `qr_flutter`, `print_bluetooth_thermal`, `esc_pos_utils_plus`, `mobile_scanner`, `image`, `pdf`, `printing`, `excel`, `share_plus`, `image_picker`, `firebase_core`, `firebase_messaging`, `google_sign_in`, `url_launcher`, `connectivity_plus`, dev: `drift_dev`, `build_runner`). Verify `flutter pub get` exits 0.

- [ ] **Step 2: Write failing contrast & motif test `app/test/widget/theme_contrast_test.dart`**

Write widget + WCAG contrast ratio unit test verifying:
1. All light & dark token pairs (`text/bg`, `text/surface`, `muted/surface`, `onAccent/accent`, `onDanger/danger`) meet `>= 4.5` WCAG AA contrast ratio.
2. `SerratedReceiptCard` renders child content + `"Dibuat dengan BobKasir"` footer in both Light (`#F6F1EA`) and Dark (`#181310`) themes with zero overflow errors.

- [ ] **Step 3: Run test to verify failure**

Run: `cd app && flutter test test/widget/theme_contrast_test.dart`
Expected: FAIL because `bobkasir_theme.dart` / `receipt_motif.dart` do not exist yet.

- [ ] **Step 4: Implement `app_config.dart`, `bobkasir_theme.dart`, and `receipt_motif.dart`**

Implement exact Tema 3 Terakota Hangat/Malam tokens, `FontFeature.tabularFigures()`, hierarchy radii (`12`, `8`, `6`), zero emojis/gradients, and `CustomPainter` serrated bottom paper edge.

- [ ] **Step 5: Run test, contrast script check, and commit**

Run: `cd app && flutter test test/widget/theme_contrast_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

```powershell
git add app/
git commit -m "chore(app): scaffold Flutter Android project with Tema 3 Terakota theme and fonts"
```

---

### Task 4: Parity Money Arithmetic (`money.dart`) & Indonesian Timezones (`timezone.dart`)

**Files:**
- Create: `app/lib/core/utils/money.dart`
- Create: `app/lib/core/utils/timezone.dart`
- Test: `app/test/unit/money_parity_test.dart`
- Test: `app/test/unit/timezone_test.dart`

**Interfaces:**
- Produces in `money.dart`:
  - `int parseRupiah(Object? input)` (throws `FormatException` on empty/negative/invalid, parses `'Rp50.000'`, `'50.000'`, `50000`, `0`).
  - `String formatRupiah(int amount, {bool withPrefix = true})` (e.g. `'Rp50.000'`, `'-Rp5.000'`).
  - `double roundDecimalQty(Object? input)` (handles `'1,5'`, `0.1 + 0.2 -> 0.3`, rounds to 3 decimals).
  - `BillTotals calculateBillTotals(BillCalcInput input, TaxServiceSettings settings)` returning `{ subtotal, discountAmount, serviceAmount, taxAmount, taxInclusive, roundingAmount, totalAmount, amountDue, netSales, totalCostAmount, calculatedItems }`.
- Produces in `timezone.dart`:
  - `const kIndonesianTimezones = ['Asia/Jakarta', 'Asia/Makassar', 'Asia/Jayapura']`.
  - `int getOffsetMinutes(String tz)` (`420`, `480`, `540`, default `420`).
  - `({DateTime startUtc, DateTime endUtc, DateTime prevStartUtc, DateTime prevEndUtc}) getPeriodRanges(ReportPeriod period, DateTime nowUtc, {String timezone = 'Asia/Jakarta'})`.
  - `int toStoreHourBucket(DateTime dtUtc, String timezone)` & `String formatStoreDateKey(DateTime dtUtc, String timezone)` & `String buildReceiptNumber(DateTime nowUtc, String timezone, String deviceCode, int sequence)`.

- [ ] **Step 1: Write failing parity unit tests (`money_parity_test.dart` and `timezone_test.dart`)**

Port exact assertions from `backend/test/unit/core.test.js`:
- Exclusive tax + 5% service before 11% tax + 500 rounding + Rp10.000 DP deduction -> `subtotal=48000`, `discountAmount=4800`, `serviceAmount=2160`, `taxAmount=4990`, `roundingAmount=150`, `totalAmount=50500`, `amountDue=40500`, `netSales=43200`, `totalCostAmount=28000`.
- Inclusive 11% tax (`111000` -> `taxAmount=11000`, `netSales=100000`, plus inclusive tax + service interaction case and negative half-rounding case `preRound=10249` with `roundingUnit=500 -> roundingAmount=-249` and midpoint `-0.5` matching JS `Math.round`).
- Timezone test (`2026-11-14T06:30:15.000Z` -> `getPeriodRanges` daily & hour buckets `13/14/15`, plus WIT midnight boundary crossing UTC date and `POS-141126-A-0001`).

- [ ] **Step 2: Run tests to verify failure**

Run: `cd app && flutter test test/unit/money_parity_test.dart test/unit/timezone_test.dart`
Expected: FAIL (`Target of URI hasn't been built`).

- [ ] **Step 3: Implement `money.dart` and `timezone.dart`**

Implement exact formulas from `backend/src/lib/money.js` (including JS-compatible `roundJs(num)` where negative `.5` rounds toward `+infinity`, i.e., `(x + 0.5).floor()`!) and fixed-offset UTC calculations matching `backend/src/lib/timezone.js`.

- [ ] **Step 4: Run tests to verify pass**

Run: `cd app && flutter test test/unit/money_parity_test.dart test/unit/timezone_test.dart`
Expected: ALL assertions PASS.

- [ ] **Step 5: Commit Task 4**

```powershell
git add app/lib/core/utils/money.dart app/lib/core/utils/timezone.dart app/test/unit/money_parity_test.dart app/test/unit/timezone_test.dart
git commit -m "feat(app): add backend-parity rupiah math and 3 Indonesian timezone utilities"
```

---

### Task 5: Offline Security (`scrypt` PIN Verifier, Ed25519 Subscription Token, & Anti-Rollback)

**Files:**
- Create: `app/lib/core/utils/crypto_offline.dart`
- Test: `app/test/unit/offline_crypto_test.dart`

**Interfaces:**
- Produces:
  - `bool verifyOfflinePinVerifier(String pin, String? storedVerifier)` (supports `scrypt$<saltHex>$<derivedHex>` matching `backend/src/lib/crypto.js`, encoding exact salt input checked in Step 1).
  - `Future<SubscriptionTokenPayload?> verifyEd25519SubscriptionToken(String token, {required String publicKeyB64, required bool isReleaseMode})`.
  - `OfflineSubDecision evaluateOfflineSubscription({required SubscriptionTokenPayload? payload, required bool signatureValid, required DateTime lastOnlineAtUtc, required DateTime lastObservedWallUtc, required DateTime deviceNowUtc, required DateTime? lastServerTimeUtc})` returning `{ isLocked, isGrace, lockReason }`.

- [ ] **Step 1: Verify exact salt encoding in `backend/src/lib/crypto.js` (`createOfflinePinVerifier`) and write failing test vector**

Read lines 1-60 of `backend/src/lib/crypto.js` to confirm exact `scryptSync` parameters (`salt` string UTF-8 vs hex buffer and `base64url` Ed25519 key SPKI vs raw), generate a deterministic Node test vector into `offline_crypto_test.dart`, and assert:
1. Node-generated `scrypt$...` verifier matches `'123456'` = `true`, `'654321'` = `false`.
2. Real Ed25519 token verifies in release mode when valid key supplied, fails closed (`null`) if tampered OR if `publicKeyB64` is empty in `isReleaseMode: true`, and validates debug fallback when `isReleaseMode: false && publicKeyB64.isEmpty`.
3. `evaluateOfflineSubscription` locks on: missing payload, elapsed `> 72h`, estimated server time `> graceEndsAt`, or `deviceNowUtc < lastObservedWallUtc - 5m`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/unit/offline_crypto_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `crypto_offline.dart`**

Use `pointycastle` `Scrypt` (`N=16384, r=8, p=1, dkLen=32`) + constant-time byte compare, `cryptography` `Ed25519` SPKI DER public key parser (`SimplePublicKey` extracting last 32 bytes from Ed25519 SubjectPublicKeyInfo PEM/base64!), and strict release fail-closed policy.

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/unit/offline_crypto_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 5**

```powershell
git add app/lib/core/utils/crypto_offline.dart app/test/unit/offline_crypto_test.dart
git commit -m "feat(app): add Node-compatible scrypt PIN verification and Ed25519 subscription guard"
```

---

### Task 6: Drift SQLite Schema, Secure Token Storage, & DAOs

**Files:**
- Create: `app/lib/core/database/tables.dart`
- Create: `app/lib/core/database/app_database.dart`
- Create: `app/lib/core/database/app_database.g.dart` (generated via `dart run build_runner build`)
- Create: `app/lib/core/database/session_secure_store.dart`
- Test: `app/test/unit/database_dao_test.dart`

**Interfaces:**
- Produces `AppDatabase(QueryExecutor)` with reactive streams and DAO methods:
  - `watchActiveSession()`, `upsertSession(...)`, `clearAllStoreTables()`
  - `watchCategories()`, `watchVariantGroups()`, `watchProducts({categoryId, query})`, `findProductByBarcode(sku)`, `watchStoreSettings()`, `watchReceiptSettings()`
  - `watchActiveShiftForDevice(deviceId)`, `watchShifts()`, `watchOrders(...)`, `watchPendingCancelRequests()`, `watchReservations()`
  - `upsertOrderGraph(...)`, `voidOrderItemLocally(...)`, `addPaymentLocally(...)`, `enqueueOutboxItem(...)`, `getPendingOutboxFifo()`, `updateOutboxStatus(...)`, `buildOfflineOutboxBackupJson(...)`

- [ ] **Step 1: Write `tables.dart`, `app_database.dart`, generate `.g.dart`, and write failing DAO test `database_dao_test.dart`**

Write `database_dao_test.dart` using `NativeDatabase.memory()` testing:
1. FIFO `sync_outbox` returns `shift:create -> order:create -> cash_movement -> shift:close` in exact ascending autoinc order.
2. Nullable `costPrice` on `Products` stays `null` (not `0`) when hydrated by `kasir`/`manager`.
3. `clearAllStoreTables()` wipes all tenant rows cleanly when switching accounts.
4. `buildOfflineOutboxBackupJson()` serializes pending/needs_approval/failed outbox entries + unsynced local orders without requiring owner role.

- [ ] **Step 2: Run test to verify failure before DAO helpers are finished**

Run: `cd app && flutter test test/unit/database_dao_test.dart`
Expected: FAIL until DAO helpers are complete.

- [ ] **Step 3: Implement complete Drift tables, generated database, DAOs, & `SessionSecureStore`**

Run `dart run build_runner build --delete-conflicting-outputs` inside `app/` and implement clean transactional DAO methods + JSON backup builder.

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/unit/database_dao_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 6**

```powershell
git add app/lib/core/database/ app/test/unit/database_dao_test.dart
git commit -m "feat(app): add Drift SQLite offline schema, DAOs, and secure token store"
```

---

## Milestone C: Networking, Hybrid FIFO Sync Engine, & Hardware/Platform Ports

### Task 7: REST `ApiClient` (Auto-Refresh & Error Mapping) & Socket.IO Service

**Files:**
- Create: `app/lib/core/network/api_error.dart`
- Create: `app/lib/core/network/api_client.dart`
- Create: `app/lib/core/network/socket_service.dart`
- Test: `app/test/unit/api_client_test.dart`

**Interfaces:**
- Produces:
  - `AppApiException(int statusCode, String code, String message, {Map<String, dynamic>? details, bool isNetworkError})`
  - `ApiClient` (`get`, `post`, `patch`, `delete`, `uploadFile`) + `onSessionRevoked` callback + single-flight `Completer` refresh lock on `401` (`POST /api/auth/refresh`) + retry original request once.
  - `SocketService` (`connect({baseUrl, accessToken})`, `disconnect()`, `Stream<SocketEvent> events`).

- [ ] **Step 1: Write failing unit tests in `app/test/unit/api_client_test.dart`**

Using a mock Dio `HttpClientAdapter`, assert:
1. Two concurrent `GET` requests receiving `401` trigger only **1** `POST /api/auth/refresh` call and both retry and succeed with the new token.
2. Backend JSON `{ code: 'SUPERVISOR_APPROVAL_REQUIRED', message: '...' }` parses cleanly into `AppApiException` (`403`).
3. Refresh token failure (`401`) triggers `onSessionRevoked` callback cleanly.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/unit/api_client_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `api_error.dart`, `api_client.dart`, and `socket_service.dart`**

Implement Dio interceptors, error mapper, timeout configuration (`connectTimeout: 8s, receiveTimeout: 15s`), and Socket.IO reconnection/event stream forwarding all 14 server events.

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/unit/api_client_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 7**

```powershell
git add app/lib/core/network/ app/test/unit/api_client_test.dart
git commit -m "feat(app): add Dio ApiClient with single-flight JWT refresh and Socket.IO service"
```

---

### Task 8: Hybrid Chronological FIFO `SyncEngine` & Historical Hydration

**Files:**
- Create: `app/lib/core/sync/sync_engine.dart`
- Test: `app/test/unit/sync_engine_test.dart`

**Interfaces:**
- Produces `SyncEngine` (Riverpod-exposed state `SyncStatus`: `{ connectivity, isSyncing, pendingCount, needsApprovalCount, isBackfillingHistory, lastSyncAt, lastError }`):
  - `Future<void> syncNow()` (upload images -> chronological FIFO batching of `sync_push` runs + individual `rest_replay` calls -> stop FIFO tail on transient network error -> pull deltas `sinceSeq` -> update `subscriptionToken` & `staffPinDirectory`).
  - `Future<void> hydrateInitialHistory()` (`pull?sinceSeq=0` + paginated `GET /api/orders?offset=...` & `GET /api/shifts?offset=...&includeMovements=true` while setting `isBackfillingHistory`).
  - `Future<void> resolveNeedsApproval(int outboxId, String supervisorPin)` (online calls `POST /api/auth/verify-supervisor-pin` for `discount_override` or `open_bill_void`, injects `approvalToken`, resets row to `pending`, calls `syncNow()`).
  - `Future<void> onRoleChangedRefreshIfNeeded(String newRole)` (if `newRole == 'owner'` and local HPP unhydrated, forces `sinceSeq = 0` full sync).

- [ ] **Step 1: Write failing unit tests in `app/test/unit/sync_engine_test.dart`**

Test with in-memory `AppDatabase` + fake `ApiClient`:
1. Outbox sequence `[shift:create, order:create, cash_movement rest_replay, shift:close]` sends Group 1 (`sync/push` `[shift:create, order:create]`), THEN `POST /api/shifts/:id/cash-movements`, THEN `sync/push` `[shift:close]` in exact chronological order.
2. When `POST /api/sync/push` returns `results: [{status: 'applied'}, {status: 'needs_approval', code: 'SUPERVISOR_APPROVAL_REQUIRED'}, {status: 'applied'}]`, items 1 & 3 are removed and item 2 is marked `needs_approval`; calling `resolveNeedsApproval` injects `approvalToken` and finishes item 2.
3. Offline `rest_replay` void on open bill (`POST /api/orders/:o/items/:i/void`) returning `403 SUPERVISOR_APPROVAL_REQUIRED` similarly enters `needs_approval` (`open_bill_void`) and resolves via `"Otorisasi Sinkron"`.
4. `pull?sinceSeq=0` followed by `hydrateInitialHistory()` paginates orders/shifts into Drift and forces `sinceSeq=0` reload when switching from `kasir` to `owner`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/unit/sync_engine_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `sync_engine.dart`**

Implement mutual-exclusion `Future` lock on `syncNow()`, file-upload URL patch resolution, hybrid run chunker, per-result status reconciler, anti-tamper wall-clock observer update, and paginated backfill.

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/unit/sync_engine_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 8**

```powershell
git add app/lib/core/sync/ app/test/unit/sync_engine_test.dart
git commit -m "feat(app): implement hybrid chronological FIFO SyncEngine and approval recovery"
```

---

### Task 9: Hardware & Platform Adapter Ports (`core/platform/`)

**Files:**
- Create: `app/lib/core/platform/printer_service.dart`
- Create: `app/lib/core/platform/barcode_service.dart`
- Create: `app/lib/core/platform/auth_google_port.dart`
- Create: `app/lib/core/platform/push_notif_port.dart`
- Create: `app/lib/core/platform/device_info_port.dart`
- Create: `app/lib/core/platform/export_service.dart`
- Test: `app/test/unit/escpos_chunker_test.dart`
- Test: `app/test/unit/hid_scanner_and_export_test.dart`

**Interfaces:**
- Produces clean interfaces & implementations:
  - `EscPosChunkBuilder.encodeRasterChunks(img.Image image, {required int paperWidthPx, int chunkRows = 24})` returning `List<List<int>>` (each chunk starts with `GS v 0` `1D 76 30` and height <= `chunkRows`), `EscPosDrawerCommand.pulse(int pin)` (`[0x1B, 0x70, pin == 5 ? 1 : 0, 25, 250]`), `PrinterService` (`scanPairedDevices`, `connect`, `printBytes`, `openCashDrawer`, receipt/kitchen/void/shift/summary formatters enforcing `"CETAK ULANG"` when `isReprint`, `"Dibuat dengan BobKasir"` footer, Indonesian Rupiah).
  - `HidScannerBuffer.feedKey(String charOrEnter, DateTime at)` returning completed barcode on rapid sequence (`<= 80ms` inter-key) terminated by Enter.
  - `ExportService` (`generateReportPdfBytes`, `generateReportExcelBytes({required bool includeHpp})`, `generateOfflineBackupJson(...)`, `shareFile(...)`).
  - `AuthGooglePort` & `PushNotifPort` returning safe unavailable status if `google-services.json` / FirebaseApp / OAuth Client ID is absent.

- [ ] **Step 1: Write failing tests `escpos_chunker_test.dart` and `hid_scanner_and_export_test.dart`**

Assert:
1. Encoding a `384x100` monochrome image with `chunkRows = 24` emits `5` `GS v 0` (`0x1D 0x76 0x30`) raster strips (`24, 24, 24, 24, 4` rows) cleanly; `openCashDrawer` emits exact Pin 2 (`0x00`) and Pin 5 (`0x01`) ESC `p` sequences; reprint order receipt bytes contain ASCII `"CETAK ULANG"` and `"Dibuat dengan BobKasir"`.
2. `HidScannerBuffer` detects `"8991234567890"` when keys arrive 15ms apart + Enter, and ignores human typing arriving 250ms apart.
3. `ExportService.generateReportExcelBytes(includeHpp: false)` omits HPP/Laba Kotor columns, whereas `includeHpp: true` includes them; `generateOfflineBackupJson` contains outbox items cleanly.

- [ ] **Step 2: Run tests to verify failure**

Run: `cd app && flutter test test/unit/escpos_chunker_test.dart test/unit/hid_scanner_and_export_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement all 6 files in `app/lib/core/platform/`**

Implement pure-Dart ESC/POS raster chunker + `print_bluetooth_thermal` transport, `HidScannerBuffer`, `google_sign_in` + `firebase_messaging` safe try/catch wrappers, persistent `DeviceInfoPort`, and `pdf` / `excel` / `share_plus` exporters.

- [ ] **Step 4: Run tests to verify pass**

Run: `cd app && flutter test test/unit/escpos_chunker_test.dart test/unit/hid_scanner_and_export_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 9**

```powershell
git add app/lib/core/platform/ app/test/unit/escpos_chunker_test.dart app/test/unit/hid_scanner_and_export_test.dart
git commit -m "feat(app): add ESC/POS chunked printer, HID barcode, offline export, and safe Google/FCM adapters"
```

---

## Milestone D: Shared Responsive Shell & All Feature Modules

### Task 10: Shared Widgets, Custom Numpad, PinPad, StateViews, & 3-Breakpoint `AppShell` + Router

**Files:**
- Create: `app/lib/features/shared/widgets/app_shell.dart`
- Create: `app/lib/features/shared/widgets/numpad_kasir.dart`
- Create: `app/lib/features/shared/widgets/pin_pad_modal.dart`
- Create: `app/lib/features/shared/widgets/state_views.dart`
- Create: `app/lib/app_router.dart`
- Create: `app/lib/app.dart` & modify `app/lib/main.dart`
- Test: `app/test/widget/responsive_layout_test.dart`

**Interfaces:**
- Produces:
  - `AppShell` adapting cleanly at `< 600dp` (Bottom Navigation), `600-960dp` (compact rail + persistent header), `> 960dp` (landscape rail + wide workspace), showing global status strip (`storeName`, active kasir + shift pill, sync/offline + `"Otorisasi Sinkron"` banner, printer status chip, 1-tap `Ganti Kasir (PIN)`, 1-tap theme switcher).
  - Role tabs: Kasir `[Kasir, Riwayat, Pengaturan]`; Owner/Manager `[Kasir, Riwayat, Dashboard, Produk, Pengaturan]`; conditional `Reservasi` access only when `enableReservations == true`.
  - `NumpadKasir` (quick cash `Uang Pas`, `Rp20.000`, `Rp50.000`, `Rp100.000`, comma/decimal support, `>= 48dp` keys), `PinPadModal.show(...)`, and `LoadingStateView` / `EmptyStateView` / `ErrorStateView`.

- [ ] **Step 1: Write failing widget test `responsive_layout_test.dart`**

Pump `AppShell` + status strip + sample body across `(412x915)`, `(768x1024)`, `(1280x800)` and assert:
1. Zero `RenderFlex overflow` exceptions across all 3 sizes and both light/dark themes.
2. Nav items equal 3 for `kasir` and 5 for `owner`/`manager`; `Reservasi` nav entry appears only when `enableReservations == true`.
3. `NumpadKasir` buttons report semantic/box size `>= 48x48`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/widget/responsive_layout_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement shared widgets, `app_router.dart`, `app.dart`, and `main.dart`**

Wire `ProviderScope`, safe `PushNotifPort.tryInit()` in `main.dart`, responsive `LayoutBuilder` breakpoints in `AppShell`, and `GoRouter` redirect guards.

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/widget/responsive_layout_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 10**

```powershell
git add app/lib/features/shared/ app/lib/app_router.dart app/lib/app.dart app/lib/main.dart app/test/widget/responsive_layout_test.dart
git commit -m "feat(app): add 3-breakpoint AppShell, Numpad, PinPad, state views, and router guards"
```

---

### Task 11: Auth, Onboarding, Invitations, & Subscription / DOKU QRIS Module

**Files:**
- Create: `app/lib/features/auth/data/auth_repository.dart`
- Create: `app/lib/features/auth/state/auth_controller.dart`
- Create: `app/lib/features/auth/presentation/splash_screen.dart`, `login_screen.dart`, `register_screen.dart`, `accept_invite_screen.dart`, `forgot_password_screen.dart`, `onboarding_dialog.dart`, `switch_cashier_modal.dart`
- Create: `app/lib/features/subscription/data/subscription_repository.dart`
- Create: `app/lib/features/subscription/state/subscription_controller.dart`
- Create: `app/lib/features/subscription/presentation/subscription_screen.dart`, `qris_checkout_screen.dart`, `subscription_banners.dart`
- Test: `app/test/widget/auth_and_subscription_test.dart`

**Interfaces:**
- Produces `AuthRepository.switchCashierPin(targetUserId, pin)` (checks online + no active open shift -> calls `POST /api/auth/switch-pin` -> rotates session & triggers `sinceSeq=0` refresh if new role is `owner`), `AuthController`, `SubscriptionController` (computes live online/offline `SubscriptionGuardState` using Task 5 `evaluateOfflineSubscription`).

- [ ] **Step 1: Write failing widget test `auth_and_subscription_test.dart`**

Assert:
1. Tapping `Ganti Kasir (PIN)` while a shift is `open` refuses account switch with explicit `"Tutup Shift terlebih dahulu"` dialog; closing the shift while offline shows `"Hubungkan internet untuk ganti akun kasir"`.
2. When `subscription` is `locked`, navigating to Subscription/Settings/Export works while POS Checkout displays the lock CTA (`"Perpanjang Paket"`).
3. `QrisCheckoutScreen` renders `QrImageView` from mock `qrisString`, displays invoice `BOB-...`, shows `"Merchant: BobKasir"`, and counts down expiration.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/widget/auth_and_subscription_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `features/auth/` and `features/subscription/`**

Implement all 7 auth screens (including 60s resend cooldown + Google graceful error banner + 7-day trial popup) and full DOKU QRIS checkout/status/invoice history screens.

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/widget/auth_and_subscription_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 11**

```powershell
git add app/lib/features/auth/ app/lib/features/subscription/ app/test/widget/auth_and_subscription_test.dart
git commit -m "feat(app): implement auth flows, PIN cashier switch guard, and DOKU QRIS subscription"
```

---

### Task 12: Kasir POS Workspace, Compact/Image Catalog, Variants, & Open Bill Void Protection

**Files:**
- Create: `app/lib/features/pos/state/pos_controller.dart`
- Create: `app/lib/features/pos/presentation/pos_screen.dart`, `product_grid.dart`, `variant_item_modal.dart`, `cart_receipt_panel.dart`, `open_bills_sheet.dart`
- Test: `app/test/widget/pos_checkout_and_open_bill_test.dart`

**Interfaces:**
- Produces `PosController` (`addProductToCart`, `updateDraftLineQty`, `voidSavedOpenBillItem({itemId, reason, supervisorPin})`, `saveOpenBill(...)`, `appendToOpenBill(...)`) checking:
  - Open shift required before adding/paying items (otherwise renders inline **Buka Shift** prompt card).
  - `cashierMaxDiscountPct` check (offline verifies Supervisor PIN via `verifyOfflinePinVerifier`; sets `needsApproval` flag if offline so outbox triggers `"Otorisasi Sinkron"`).
  - Saved/kitchen-printed Open Bill line decrement `-` blocked cleanly; line Void enforces reason + Supervisor PIN (for kasir) + triggers `"Struk Batal Dapur (VOID)"` print & restock locally + queues `POST /api/orders/:orderId/items/:itemId/void` in FIFO outbox.

- [ ] **Step 1: Write failing widget tests in `pos_checkout_and_open_bill_test.dart`**

Assert:
1. Product without `imageUrl` renders Compact Text Card (2-letter initial + stock badge if `trackStock` + name + unit + tabular Rupiah price), never an empty grey box; turning off `enableTablesOrderType` and `enableKitchenReceipt` hides table/order-type chips and kitchen print buttons completely.
2. Attempting to lower qty with `-` on a saved Open Bill line (`qty = 3`) is disabled/blocked; tapping `Void Item` opens the Reason + Supervisor PIN modal for `kasir`, confirms void, sets item `isVoided = true`, recalculates bill total with `money.dart`, and records a `'void_slip'` print call.
3. On `< 600dp` width, bottom compact receipt bar appears (`"2 item · Rp40.000 [Rincian] [Bayar]"`) and opens full receipt sheet on tap.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/widget/pos_checkout_and_open_bill_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement POS catalog, variant/decimal/open-price modal, cart receipt motif, camera/HID barcode integration, and Open Bill flows**

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/widget/pos_checkout_and_open_bill_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 12**

```powershell
git add app/lib/features/pos/ app/test/widget/pos_checkout_and_open_bill_test.dart
git commit -m "feat(app): add POS workspace, variant/decimal modals, compact cards, and Open Bill void guard"
```

---

### Task 13: Payment Sheet, 3-Mode Split Bill, & Post-Payment Screen Receipt

**Files:**
- Create: `app/lib/features/pos/presentation/payment_sheet.dart`
- Create: `app/lib/features/pos/presentation/split_bill_sheet.dart`
- Create: `app/lib/features/pos/presentation/post_payment_receipt_screen.dart`
- Test: `app/test/widget/split_bill_and_payment_test.dart`

**Interfaces:**
- Produces `PaymentSheet` (Tunai + Numpad + kembalian + RJ11 drawer trigger, QRIS Statis Toko showing `storeQrisImageUrl` + `Sudah Dibayar`, EDC + ref, Transfer Bank, E-Wallet, Gabungan), `SplitBillSheet` (modes: `per_item`, `equal_split`, `custom_amount`), and `PostPaymentReceiptScreen` (`printCount` tracks `"CETAK ULANG"` on 2nd+ print & queues `POST /api/orders/:id/print-logs`).

- [ ] **Step 1: Write failing tests in `split_bill_and_payment_test.dart`**

Assert:
1. 3-ketukan Tunai flow (tap `Bayar`, tap `Rp50.000`, tap `Selesai`) calculates exact change, commits `order` to Drift + `sync_outbox`, and invokes `PrinterService.openCashDrawer`.
2. Split Bill **Bagi Rata 3 orang** on `Rp100.000` allocates `[33334, 33333, 33333]` totaling exact `100000`, allowing Part 1 Cash (`33334`) and Parts 2-3 QRIS/EDC until remaining balance reaches `Rp0`.
3. `PostPaymentReceiptScreen` prints clean customer receipt on tap 1 (`printCount = 1`), and stamps `"CETAK ULANG"` on tap 2.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/widget/split_bill_and_payment_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `payment_sheet.dart`, `split_bill_sheet.dart`, and `post_payment_receipt_screen.dart`**

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/widget/split_bill_and_payment_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 13**

```powershell
git add app/lib/features/pos/presentation/payment_sheet.dart app/lib/features/pos/presentation/split_bill_sheet.dart app/lib/features/pos/presentation/post_payment_receipt_screen.dart app/test/widget/split_bill_and_payment_test.dart
git commit -m "feat(app): implement multi-method payment, 3-mode split bill, and post-payment receipt"
```

---

### Task 14: Shifts, Kas Masuk/Keluar, Reservations, & Riwayat Pesanan + Tiered Cancel

**Files:**
- Create: `app/lib/features/shifts/` (`shifts_controller.dart`, `shifts_screen.dart`, `open_shift_dialog.dart`, `close_shift_dialog.dart`)
- Create: `app/lib/features/reservations/` (`reservations_controller.dart`, `reservations_screen.dart`)
- Create: `app/lib/features/orders/` (`orders_controller.dart`, `orders_history_screen.dart`, `order_detail_sheet.dart`, `cancel_approval_sheet.dart`)
- Test: `app/test/widget/shifts_reservations_orders_test.dart`

**Interfaces:**
- Produces shift open/close/cash-movement/manual-drawer-open flows (`POST /api/shifts/:id/drawer-open`), active cashiers list filtering History for Owner/Manager, reservation CRUD + cash-DP open shift check + Check-in to Open Bill, and Riwayat multi-filter + tiered cancel (`cancel` for Owner/Manager vs `cancel-request` for Kasir + approve/reject with stock restoration & cash refund tracking).

- [ ] **Step 1: Write failing tests in `shifts_reservations_orders_test.dart`**

Assert:
1. Closing shift when an Open Bill exists displays warning Banner naming open bills; `Buka Laci Manual` requires non-empty reason and enqueues `POST /api/shifts/:id/drawer-open`.
2. `Kasir` viewing completed order sees `Ajukan Pembatalan` (not `Batalkan Langsung`), whereas `Owner` sees `Batalkan` + pending approval queue to Approve/Reject.
3. Reservation Check-in converts DP into Open Bill with `dpDeduction` applied cleanly.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/widget/shifts_reservations_orders_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `features/shifts/`, `features/reservations/`, and `features/orders/`**

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/widget/shifts_reservations_orders_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 14**

```powershell
git add app/lib/features/shifts/ app/lib/features/reservations/ app/lib/features/orders/ app/test/widget/shifts_reservations_orders_test.dart
git commit -m "feat(app): add shift cash management, reservations, and order history tiered cancel"
```

---

### Task 15: Dashboard Analytics (`fl_chart`), HPP Guard, & 4-Format Offline Export

**Files:**
- Create: `app/lib/features/dashboard/data/dashboard_repository.dart`
- Create: `app/lib/features/dashboard/state/dashboard_controller.dart`
- Create: `app/lib/features/dashboard/presentation/dashboard_screen.dart`
- Create: `app/lib/features/dashboard/presentation/report_chart_card.dart`
- Test: `app/test/widget/dashboard_export_test.dart`

**Interfaces:**
- Produces `DashboardRepository.loadDashboard(period, {required bool isOnline, required String timezone, required String role})`: fetches `/api/reports/dashboard` online OR aggregates Drift SQLite using `getPeriodRanges` + `money.dart` offline, exposing `hasHydratedHpp` and `isPartialHistory` flags so Manager or unhydrated Owner never sees fake `100%` profit from `0` HPP.

- [ ] **Step 1: Write failing tests in `dashboard_export_test.dart`**

Assert:
1. Offline aggregator computes exact `netSales`, `totalCostAmount`, `grossProfit`, hourly chart buckets in `Asia/Makassar` (`WITA`), and low-stock list from seeded Drift orders/products.
2. When `role == 'manager'` OR `role == 'owner'` with unhydrated `null` product `costPrice`, `Laba Kotor` metric card stays hidden with `"Sinkronkan data Owner untuk lihat Laba Kotor"`.
3. `DashboardScreen` renders all 4 export actions (`Cetak Ringkasan`, `Gambar PNG`, `PDF`, `Excel .xlsx`) and `fl_chart` chart without overflow in dark/light themes.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/widget/dashboard_export_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `features/dashboard/` with `RepaintBoundary` PNG capture & `ExportService` wiring**

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/widget/dashboard_export_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 15**

```powershell
git add app/lib/features/dashboard/ app/test/widget/dashboard_export_test.dart
git commit -m "feat(app): implement Dashboard analytics with fl_chart, HPP guard, and offline exports"
```

---

### Task 16: Catalog CRUD (Categories, Variants, Products, Stock Opname) & Complete Settings

**Files:**
- Create: `app/lib/features/catalog/` (`catalog_controller.dart`, `catalog_screen.dart`, `product_form_sheet.dart`, `variant_groups_sheet.dart`, `stock_adjust_sheet.dart`)
- Create: `app/lib/features/settings/` (`settings_hub_screen.dart`, `staff_screen.dart`, `printer_settings_screen.dart`, `receipt_editor_screen.dart`, `store_settings_screen.dart`, `account_devices_screen.dart`, `activity_logs_screen.dart`, `delete_store_screen.dart`, `about_screen.dart`)
- Test: `app/test/widget/catalog_and_settings_test.dart`

**Interfaces:**
- Produces full catalog CRUD (`parseRupiah` input, `~200 KB` JPEG compression via `image` package + `file_upload` outbox item, `single`/`multi` variant groups, stock `in`/`out`/`opname`), and role-filtered Settings Hub ensuring **all roles including Kasir** see `Printer & Cash Drawer`, `Akun Sendiri`, `Ekspor Cadangan Offline (.json)`, and `Tentang Aplikasi` (`/privacy`, `/terms`, `/delete-account`), while Owner/Manager manage store/receipt and Owner-only owns Staff/Subscription/Audit/Delete Store.

- [ ] **Step 1: Write failing tests in `catalog_and_settings_test.dart`**

Assert:
1. Product form parses `"Rp50.000"` to `50000` cleanly, hides `Harga Modal (HPP)` field for `manager`, and validates `VariantGroup.selectionType` as `'single' | 'multi'`.
2. Settings Hub renders `Ekspor Cadangan Offline (.json)` for `kasir`, hides `Kelola Akun Staf` / `Log Aktivitas` / `Hapus Toko` from `kasir` and `manager`, and shows live `"Dibuat dengan BobKasir"` preview in Receipt Editor.
3. Store Settings sends exact backend `txNotifMode` (`'every' | 'min_amount' | 'hourly' | 'off'`) and supports `'Asia/Jakarta'`, `'Asia/Makassar'`, `'Asia/Jayapura'`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app && flutter test test/widget/catalog_and_settings_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `features/catalog/` and `features/settings/`**

- [ ] **Step 4: Run test to verify pass**

Run: `cd app && flutter test test/widget/catalog_and_settings_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit Task 16**

```powershell
git add app/lib/features/catalog/ app/lib/features/settings/ app/test/widget/catalog_and_settings_test.dart
git commit -m "feat(app): add complete Catalog CRUD and role-scoped Settings module"
```

---

## Milestone E: Verification, APK Compile, & Antislop Delivery Gate

### Task 17: Full Test Suites, Android Debug APK Build, & Antislop Delivery Gate

**Files:**
- Modify (only if fixes surface): any failing test/widget/contrast issue uncovered during verification.

- [ ] **Step 1: Run complete backend test suite**

Run: `cd backend && npm test`
Expected: 100% pass (all existing + Task 1-2 tests).

- [ ] **Step 2: Run Flutter static analyzer and full unit + widget test suite**

Run: `cd app && flutter analyze && flutter test`
Expected: `No issues found!`, zero failed or skipped tests.

- [ ] **Step 3: Compile Android Debug APK (`minSdk 26`)**

Run: `cd app && flutter build apk --debug`
Expected: `Built build\app\outputs\flutter-apk\app-debug.apk`.

- [ ] **Step 4: Execute Antislop & Clean-Text Delivery Gate checks**

Run:
- Em-dash (`\u2014`) & emoji scan across `backend/` and `app/lib/`.
- Verify contrast ratios via `contrast-check.py` on all active pairs in `bobkasir_theme.dart`.
- Verify Antislop UI/Copywriting/Human/LayoutMobile/Code checklist items (48dp tap targets, loading/empty/error states, zero fake stats, Indonesian microcopy, clean comments).

- [ ] **Step 5: Final verification commit on `master` (if any gate cleanup landed)**

Run `git status` to ensure clean working tree and zero untracked temporary artifacts (`Dockerfile`, test logs, etc.).

---

## Self-Review Results (Ran Against Spec)

1. **Spec Coverage:** Every section of `docs/superpowers/specs/2026-11-15-bobkasir-frontend-design.md` maps directly to Tasks 1-17 (Backend patch -> Auth/Subscription -> POS/Open Bill/Split Bill/Static Payments -> ESC/POS 58mm Chunking + RJ11 -> Shifts/Reservations/Riwayat/Cancel -> Dashboard/4 Exports -> Catalog/Settings/Backup/Delete).
2. **Type & Enum Consistency:** `selectionType` (`'single' | 'multi'`), `printType` (`'receipt' | 'kitchen' | 'void_slip'`), `txNotifMode` (`'min_amount'`), `User.status` (`'active' | 'invited' | 'pending_verification' | 'suspended' | 'revoked'`), and Indonesian timezones (`Asia/Jakarta`, `Asia/Makassar`, `Asia/Jayapura`) are aligned cleanly across Tasks 1-16.
3. **Review Focus Pinned:** All 5 failure modes have concrete unit/widget assertions in Tasks 1, 4, 5, 8, 9, 11, 12, and 15.
