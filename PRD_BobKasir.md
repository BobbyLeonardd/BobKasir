# PRD BobKasir v0.4

**Produk:** BobKasir, aplikasi POS kasir untuk usaha umum (kedai F&B, resto, toko kelontong/retail, barbershop/jasa)
**Pembuat:** BobbyCompany
**Platform:** Android dulu (HP + tablet). iOS menyusul kalau Android sukses.
**Stack:** Flutter + SQLite lokal (app), Express.js (JavaScript) + PostgreSQL (server)
**Status:** siap eksekusi (menunggu perintah mulai ngoding).

### Yang berubah di v0.4

| Topik | Keputusan |
|---|---|
| Fleksibilitas usaha umum | **Saklar fitur F&B vs Retail/Jasa** (Meja, Tipe Pesanan, Struk Dapur, Reservasi bisa dinyalakan untuk kedai atau dimatikan untuk toko retail/jasa) |
| Fitur Toko / Retail & Jasa | **Scan Barcode** (kamera HP & scanner Bluetooth/USB), **Stok Sederhana**, **Harga Modal (HPP) & Laba Kotor**, **Satuan & Qty Desimal** (misal `1,5 kg`), serta **Harga Bebas di Kasir (Open Price)** masuk MVP |
| Operasional kasir & keamanan | **Kas Masuk / Kas Keluar** di shift, **proteksi hapus item di Open Bill** yang sudah disimpan/cetak dapur, **batas offline terkunci otomatis saat jam trial/langganan habis**, **ekspor file cadangan lokal**, dan **chunking gambar printer 58mm** |
| Akun DOKU | Merchant **BobKasir** milik lo sudah KYC dan siap pakai khusus buat owner toko bayar langganan aplikasi BobKasir |
| Bayar pembeli di kasir | Semua metode statis / pencatatan (Tunai, QRIS statis toko, Debit/Kredit EDC, Transfer, E-wallet, Gabungan), 100% jalan offline |
| Email OTP, Harga, & Tema | **Brevo**, paket **Rp45.000/minggu** & **Rp150.000/bulan**, **Tema 3: Terakota Hangat** (lengkap Mode Terang & Mode Gelap + responsif 3 ukuran layar HP/Tablet) |

---

## 0. Jawaban cepat

| Pertanyaan | Jawaban |
|---|---|
| Verifikasi email | Kode OTP 6 digit lewat email. Tes lokal pakai **Mailpit** (email gak keluar beneran, diintip di browser), produksi pakai **Brevo** lewat SMTP (Nodemailer). |
| Login Google | `google_sign_in` di Flutter ambil ID token, backend verifikasi pakai `google-auth-library`. Gak pakai Firebase Auth, akun tetap satu sumber di PostgreSQL. |
| Semua printer struk bisa? | Hampir semua printer thermal Bluetooth 58/80 mm, karena mayoritas pakai bahasa perintah ESC/POS (Xprinter, Panda, Iware, Zjiang, EPPOS, RPP02, dll). Mode cadangan: struk dicetak sebagai gambar kalau font printernya gak cocok. Janji yang jujur: "semua printer Bluetooth ESC/POS". |
| Cash drawer | Laci dicolok ke printer (kabel RJ11 ke port DK), bukan ke HP. App menyuruh printer buka laci. Ada saklar on/off. Detail di 10.3. |
| Internet mati | **Kasir tetap jalan 100%**, semua metode bayar pembeli di kasir tetap jalan offline. Data disimpan di SQLite, dikirim otomatis pas online (lihat 12). |
| Notif transaksi | Firebase Cloud Messaging (FCM), cuma untuk push notif. |

---

## 1. Ringkasan produk

BobKasir adalah aplikasi kasir Android untuk satu toko dengan banyak perangkat dan banyak karyawan. Owner daftar sendiri, dapat trial 7 hari, lalu wajib langganan mingguan atau bulanan. Owner bisa bikin akun manager dan kasir. Semua transaksi tercatat atas nama kasir yang pegang, bisa jalan tanpa internet, dan bisa cetak struk ke printer Bluetooth.

**Identitas BobbyCompany** muncul di:
- Splash screen: logo BobKasir, di bawahnya versi app dan "by BobbyCompany"
- Halaman Tentang Aplikasi (versi, kontak, kebijakan privasi, syarat layanan)
- Footer struk: "Dibuat dengan BobKasir" (default tampil, lihat 19)
- Nama developer di Play Store

> [!IMPORTANT]
> Logo BobKasir belum ada. Selama belum ada, splash pakai tulisan "BobKasir" sebagai placeholder.

---

## 2. Istilah

| Istilah | Siapa |
|---|---|
| **Owner** | Pemilik toko, yang daftar dan bayar langganan (di prompt: superadmin/owner/toko) |
| **Manager** | Admin toko, dibuat owner, bisa lebih dari satu |
| **Kasir** | Karyawan, dibuat owner, bisa banyak |
| **BobbyCompany** | Lo, pemilik platform dan pemilik akun DOKU |
| **Toko (tenant)** | Satu usaha. Semua data (produk, transaksi, akun) nempel ke satu toko |

---

## 3. Hak akses per role

| Fitur | Owner | Manager | Kasir |
|---|:-:|:-:|:-:|
| Kasir (jualan, open bill, reservasi, split bill, checkout) | ✅ | ✅ | ✅ |
| Cetak & cetak ulang struk (customer + dapur) | ✅ | ✅ | ✅ |
| Lihat riwayat pesanan | ✅ semua | ✅ semua | ✅ semua (bisa difilter, nama kasir tampil) |
| Batalkan pesanan langsung | ✅ | ✅ | ❌ |
| Ajukan pembatalan (wajib alasan) | (langsung batal) | (langsung batal) | ✅ nunggu persetujuan |
| Setujui / tolak pengajuan batal | ✅ | ✅ | ❌ |
| Kasir aktif hari ini & laporan shift | ✅ | ✅ | ❌ |
| Buka / tutup shift sendiri & catat kas masuk/keluar | ✅ | ✅ | ✅ |
| Hapus item dari Open Bill yang sudah disimpan | ✅ (wajib alasan) | ✅ (wajib alasan) | ✅ butuh PIN Manager/Owner + alasan |
| Kasih diskon | ✅ | ✅ | ✅ sampai batas yang diatur owner |
| Dashboard (omzet & laba kotor), cetak/ekspor | ✅ | ✅ | ❌ |
| CRUD kategori, produk, varian, stok, harga modal | ✅ | ✅ | ❌ |
| Kelola akun manager & kasir | ✅ | ❌ | ❌ |
| Langganan aplikasi BobKasir | ✅ | ❌ | ❌ |
| Pajak, service charge, pembulatan | ✅ | ✅ | ❌ |
| Printer & cash drawer | ✅ | ✅ | ✅ |
| Edit tampilan struk | ✅ | ✅ | ❌ |
| Kelola akun sendiri (nama, email, sandi, PIN) | ✅ | ✅ | ✅ |
| Log aktivitas | ✅ | ❌ | ❌ |
| Hapus toko | ✅ | ❌ | ❌ |
| Terima notif transaksi | ✅ | ✅ | ❌ |

Ganti email/nama/sandi oleh manager atau kasir **gak memutus hubungan dengan toko**: akun diikat pakai `user_id` (tetap) dan `store_id`, bukan email.

---

## 4. Login, daftar, verifikasi

### 4.1 Aturan verifikasi

| Aksi | Owner | Manager | Kasir |
|---|---|---|---|
| Daftar pakai email biasa | **OTP wajib** | Dibuat owner, **OTP wajib** saat aktivasi | Dibuat owner, **OTP wajib** saat aktivasi |
| Daftar pakai Google | **Langsung (tanpa OTP)** | ❌ (dibuat owner lewat email) | ❌ (dibuat owner lewat email) |
| Login pakai email biasa + sandi | **Langsung (tanpa OTP)** | **Langsung (tanpa OTP)** | **Langsung (tanpa OTP)** |
| Login pakai Google | **Langsung (tanpa OTP)** | **Langsung (tanpa OTP)** | **Langsung (tanpa OTP)** |
| Ganti kasir di perangkat yang sama | PIN | PIN | PIN |
| Lupa / reset sandi | **OTP wajib** | **OTP wajib** | **OTP wajib** |
| Ganti email | **OTP wajib** (ke email lama + baru) | sama | sama |

- **Ringkasnya:** verifikasi email (OTP Brevo) **hanya dipakai saat daftar akun baru pakai email biasa**, plus saat **lupa/reset sandi** dan **ganti email**. Saat login (baik pakai Google maupun email biasa + sandi), **semua role langsung masuk tanpa OTP**.
- **PIN 4-6 digit:** di tablet bersama, kasir ganti shift cukup tap nama + PIN, gak perlu ketik email & sandi.
- Manager/kasir login Google cuma berhasil kalau email Google = email yang didaftarkan owner.
- Owner yang daftar via Google bisa bikin sandi di pengaturan akun supaya bisa login via email biasa juga.

### 4.2 Alur owner baru

```mermaid
flowchart TD
    A["Buka app"] --> B["Splash: logo, versi, by BobbyCompany"]
    B --> C{"Sudah login?"}
    C -- Ya --> K["Halaman Kasir"]
    C -- Tidak --> D["Halaman Login"]
    D --> E["Daftar pakai email"]
    D --> F["Daftar / masuk pakai Google"]
    E --> G["Isi nama, email, sandi, nama toko"]
    G --> H["Masukkan OTP dari email"]
    H --> I["Popup trial 7 hari + pilihan paket"]
    F --> I
    I --> J["Panduan awal: produk, printer, struk"]
    J --> K
```

### 4.3 Alur manager & kasir baru

1. Owner: **Pengaturan > Kelola Akun > Tambah**, isi nama, email, role.
2. Brevo kirim email undangan berisi OTP.
3. Orangnya install BobKasir, pilih "Saya diundang", masukkan email + OTP, buat sandi dan PIN.
4. Akun aktif dan terhubung ke toko owner.

### 4.4 Aturan OTP

- 6 digit, berlaku 10 menit, hangus setelah 5 kali salah.
- Kirim ulang paling cepat 60 detik, maksimal 5 kali per jam per email (hemat kuota Brevo dan cegah spam).
- Disimpan di server dalam bentuk hash.

---

## 5. Langganan

### 5.1 Aturan dasar

- Trial 7 hari semua fitur, dihitung sejak owner daftar. Satu toko sekali trial, ditandai per email dan per perangkat.
- Langganan nempel ke toko, manager & kasir ikut status owner.
- Bayar **hanya lewat QRIS dinamis DOKU**. Gak ada bayar manual.

### 5.2 Harga

| Paket | Harga | Kalau dihitung per 30 hari |
|---|---|---|
| Bulanan | **Rp150.000** | Rp150.000 |
| Mingguan | **Rp45.000** (rekomendasi) | ± Rp192.900 |

Kenapa Rp45.000:
- Harga mingguan yang "adil" dari Rp150.000 itu Rp35.000. Dinaikin ke Rp45.000 supaya pelanggan mingguan bayar ± 29% lebih mahal per bulan. Dari sisi pelanggan: **paket bulanan hemat ± 22%**, alasan yang jelas buat pindah ke bulanan.
- Pelanggan mingguan bikin biaya lebih besar per rupiah: 4x lebih banyak transaksi QRIS, 4x lebih banyak email pengingat, dan lebih gampang berhenti.
- Rp45.000 masih terasa ringan buat warung yang mau coba setelah trial.

| Alternatif | Bulanan jadi hemat | Catatan |
|---|---|---|
| Rp40.000 | ± 13% | Selisih kecil, orang gak ada alasan pindah ke bulanan |
| Rp45.000 | ± 22% | Rekomendasi |
| Rp49.000 | ± 29% | Dorongan ke bulanan kuat, tapi bisa bikin orang batal di awal |

> [!NOTE]
> "Tetep untung" tergantung biaya server lo, yang belum gue tahu. Rumusnya: **untung per toko = harga paket − potongan DOKU per transaksi − (biaya server + Brevo + storage per bulan ÷ jumlah toko aktif)**. Potongan DOKU cek di kontrak lo. Di awal (toko masih sedikit), biaya server per toko paling berat. Begitu ada belasan toko, Rp150.000 per toko udah jauh di atas biaya VPS + database kecil.

### 5.3 Alur bayar langganan (QRIS dinamis DOKU)

```mermaid
sequenceDiagram
    participant O as Owner Toko (app)
    participant B as Backend Express
    participant D as DOKU (Merchant BobKasir)
    O->>B: Pilih paket (Rp45.000 / Rp150.000)
    B->>D: Buat QRIS dinamis (nominal + no. invoice)
    D-->>B: Data QR + batas waktu
    B-->>O: Tampilkan QR + hitung mundur
    O->>D: Scan & bayar pakai m-banking / e-wallet
    D->>B: Webhook: lunas
    B->>B: Cek tanda tangan webhook, perpanjang masa aktif toko
    B-->>O: Socket.IO + notif: langganan aktif
```

- Uang langganan langsung masuk ke akun merchant DOKU **BobKasir** milik lo.
- Webhook dicek keasliannya (signature DOKU) dan diproses **sekali saja** walau DOKU kirim berulang (cek nomor invoice).
- QR kedaluwarsa: tombol "Buat QR baru".
- Invoice bisa dilihat & diunduh di Pengaturan > Langganan.

### 5.4 Perpanjangan

- QRIS gak bisa narik saldo otomatis. Yang otomatis: **masa aktif langsung bertambah begitu bayar**.
- Pengingat notif + email Brevo: H-3, H-1, hari H.
- **Upgrade mingguan ke bulanan:** paket bulanan mulai setelah paket mingguan habis, sisa hari gak hilang.
- Bayar sebelum habis = masa aktif disambung dari tanggal habis, bukan dari tanggal bayar.

### 5.5 Kalau langganan habis

Status: `trial` > `aktif` > `masa tenggang 2 hari` (app jalan penuh, banner merah) > `terkunci`.

| Saat terkunci | |
|---|---|
| Masih bisa | Login, lihat riwayat & laporan, ekspor data, akun sendiri, printer, halaman langganan |
| Dikunci | Transaksi baru, tambah/edit produk, tambah akun |

Data gak dihapus. Bayar, semua balik normal.

---

## 6. Halaman Kasir (halaman utama semua role)

### 6.1 Isi layar & penyesuaian jenis usaha

- Status shift + nama kasir di header (contoh: "Linda · Shift sejak 08.02")
- Tab kategori + kotak cari produk + tombol **Scan Barcode** (kamera HP/tablet, sekaligus mendukung alat barcode scanner Bluetooth/USB untuk toko retail)
- Grid produk (gambar kalau ada, kalau gak ada inisial nama produk, plus sisa stok kalau fitur lacak stok produk dinyalakan)
- Keranjang: tablet di samping kanan, HP jadi panel bawah yang bisa ditarik
- Tombol **Simpan Bill** (open bill), **Bayar**, daftar **Bill Terbuka**, dan menu **Reservasi** (jika fitur reservasi diaktifkan)
- **Menyesuaikan jenis usaha (Kedai vs Toko Retail/Jasa):** elemen **Nomor Meja**, **Tipe Pesanan (Makan di Tempat / Bungkus / Delivery)**, tombol **Cetak Struk Dapur**, dan menu **Reservasi** otomatis tampil atau disembunyikan sesuai saklar di Pengaturan Toko (lihat 10.5). Jadi toko kelontong atau barbershop gak terganggu fitur dapur/meja.

Kasir harus **buka shift** dulu sebelum bisa jualan (lihat 7.3).

### 6.2 Varian, satuan desimal, harga bebas, & catatan

- Tap produk yang punya varian: muncul pilihan, misal **Ukuran** (Regular / Large +Rp5.000), **Gula** (Normal / Less / Tanpa), **Tambahan** (Extra shot +Rp6.000). Pilihan wajib ditandai jelas.
- Tap produk dengan **qty desimal** (misal laundry kiloan, buah, daging): muncul input angka desimal (contoh `1,5 kg`) dan harga dihitung proporsional.
- Tap produk dengan **harga bebas di kasir (Open Price)** (misal jasa servis, barang custom): kasir menginput nominal harga saat memasukkan ke keranjang.
- Tap produk biasa tanpa varian: langsung masuk keranjang (atau saat barcode di-scan langsung masuk keranjang +1).
- Tiap item bisa diberi catatan bebas ("es dipisah").

### 6.3 Alur checkout

```mermaid
flowchart LR
    A["Tap produk / Scan barcode"] --> B["Pilih varian / qty / catatan"]
    B --> C{"Pilihan"}
    C -- "Simpan Bill" --> D["Bill terbuka, belum bayar"]
    D --> B
    C -- "Bayar" --> E["Nama customer, tipe pesanan & meja (jika aktif), keterangan (opsional)"]
    E --> F["Diskon, pajak, service, pembulatan"]
    F --> G["Pilih pembayaran / split bill"]
    G --> H["Struk tampil di layar"]
    H --> I["Cetak Customer"]
    H --> J["Cetak Dapur (jika aktif)"]
    H --> L["Transaksi baru"]
```

- Cetak struk customer & dapur bisa diulang berapa kali saja. Cetakan ke-2 dan seterusnya bertulisan **"CETAK ULANG"**, tiap cetak tercatat di log.
- Struk dapur (jika fitur dapur aktif): tanpa harga, huruf besar, tipe pesanan (Makan di Tempat / Bungkus / Delivery), item + varian + catatan + meja + nama customer + jam.

### 6.4 Metode pembayaran pembeli di kasir

| Metode | Cara kerja |
|---|---|
| **Tunai** | Input uang diterima, kembalian otomatis, tombol nominal cepat (Uang Pas, 20rb, 50rb, 100rb). Laci terbuka kalau cash drawer aktif. |
| **QRIS toko** | Owner bisa unggah gambar QRIS statis milik tokonya sendiri di Pengaturan Toko. Saat kasir pilih QRIS, gambar QR toko + total bayar tampil di layar untuk di-scan pembeli, lalu kasir tap **Sudah Dibayar**. (Kalau toko belum unggah gambar QR, tetap bisa dipakai untuk mencatat pembayaran QRIS di meja kasir.) |
| **Debit / Kredit (EDC)** | Dicatat di app (kasir pilih metode + isi no. referensi opsional). |
| **Transfer bank** | Dicatat di app. |
| **E-wallet** (GoPay, OVO, Dana, ShopeePay) | Dicatat di app. |
| **Gabungan** | Satu bill dibayar pakai beberapa metode, misal Rp50.000 tunai + sisanya QRIS/transfer. |

Semua metode pembayaran di kasir **100% bisa jalan walau internet mati**, dan uang pembeli langsung masuk ke toko masing-masing tanpa mampir ke akun BobbyCompany.

### 6.5 Diskon, pajak, service, pembulatan

| Fitur | Aturan |
|---|---|
| Diskon | Per item atau per bill, nominal atau persen. Owner atur batas diskon kasir (misal maks 10%); lebih dari itu butuh PIN manager. |
| Pajak | Persen, nyala/mati, bisa "harga sudah termasuk pajak" atau "ditambahkan". |
| Service charge | Persen, nyala/mati. Dihitung sebelum pajak. |
| Pembulatan | Mati / ke Rp100 / ke Rp500 / ke Rp1.000. Selisih tampil di struk. |

Urutan hitung: subtotal > diskon > service > pajak > pembulatan.

### 6.6 Open bill

- Disimpan tanpa bayar, diberi nama customer / nomor meja, bisa ditambah item kapan saja.
- Tambahan item bisa cetak struk dapur khusus tambahan.
- **Proteksi hapus/kurangi item:** sebelum bill disimpan, item di keranjang bebas dihapus. Tapi kalau Open Bill **sudah disimpan / sudah cetak dapur**, menghapus atau mengurangi item wajib isi alasan + minta PIN Manager/Owner (atau ajukan persetujuan), tercatat di log aktivitas, dan bisa cetak **Struk Batal Dapur (VOID)** supaya dapur tahu.
- Daftar bill terbuka bisa dilihat semua perangkat toko (saat online).
- Bill terbuka saat tutup shift memunculkan peringatan.

### 6.7 Reservasi (booking meja, opsional)

Hanya muncul kalau saklar Reservasi di Pengaturan Toko dinyalakan. Isi: nama, no. HP, tanggal & jam, jumlah orang, meja, catatan, DP (opsional). Saat tamu datang, reservasi diubah jadi open bill; DP otomatis jadi potongan.

### 6.8 Split bill

1. **Per item**: tiap orang pilih item miliknya
2. **Bagi rata**: total dibagi N orang
3. **Nominal bebas**

Tiap bagian bisa beda metode bayar dan punya struk sendiri. Bill lunas kalau semua bagian sudah dibayar.

---

## 7. Riwayat Pesanan & Shift

### 7.1 Riwayat

- Filter: tanggal, kasir, shift, status, metode bayar, tipe pesanan. Cari pakai nomor struk atau nama customer.
- Detail: item + varian, diskon, pajak, total, metode bayar, **nama kasir**, perangkat, jam, berapa kali dicetak.
- Cetak struk customer & dapur (semua role, berulang).

### 7.2 Pembatalan

```mermaid
stateDiagram-v2
    [*] --> Selesai
    Selesai --> MenungguPersetujuan: Kasir ajukan batal + alasan
    Selesai --> Dibatalkan: Owner/Manager batalkan + alasan
    MenungguPersetujuan --> Dibatalkan: Disetujui
    MenungguPersetujuan --> Selesai: Ditolak, pesanan tetap ada
    Dibatalkan --> [*]
```

- Alasan wajib di semua jalur. Owner & manager dapat push notif tiap pengajuan, bisa setujui/tolak dari notif.
- Kasir dapat notif hasilnya.
- Pesanan batal gak dihapus, gak dihitung di penjualan, muncul di laporan pembatalan. Kalau produk memakai lacak stok, stok otomatis dikembalikan saat pembatalan disetujui.
- **Uang kembali:** pesanan tunai yang dibatalkan otomatis dicatat sebagai uang keluar di shift kasir. Pesanan non-tunai yang dibatalkan ditandai untuk dikembalikan oleh toko ke pembeli.
- MVP: batal satu pesanan penuh. Batal sebagian item setelah lunas masuk fase 2.

### 7.3 Shift kasir & kas masuk/keluar

```mermaid
flowchart LR
    A["Login / PIN"] --> B["Buka shift: isi modal awal laci"]
    B --> C["Jualan & catat kas masuk/keluar"]
    C --> D["Tutup shift: hitung uang di laci"]
    D --> E["Sistem bandingkan: uang seharusnya vs uang dihitung"]
    E --> F["Laporan shift + selisih, bisa dicetak"]
```

- **Catat Kas Masuk / Kas Keluar:** tombol khusus di menu Shift untuk mencatat uang laci yang diambil di luar penjualan (misal beli es batu, galon, plastik kresek, atau tambah uang kembalian), wajib isi nominal dan alasan.
- **Uang seharusnya** = modal awal + penjualan tunai + kas masuk − kas keluar − refund tunai.
- Selisih kas tampil ke owner & manager, plus notif kalau selisih di atas batas yang owner atur.
- **Kasir aktif hari ini** (owner & manager): daftar shift yang terbuka, misal **Izzul (Tablet Depan, sejak 08.02, 34 transaksi)**, **Bobby**, **Linda**. Tap nama = riwayat difilter ke kasir itu.

---

## 8. Dashboard (owner & manager)

- Ringkasan: **penjualan kotor (omzet), penjualan bersih, estimasi laba kotor (untung = penjualan bersih − total harga modal/HPP)**, jumlah transaksi, rata-rata per transaksi, diskon, pajak, service, pembatalan
- Grafik penjualan & laba kotor (`fl_chart`)
- Periode harian, mingguan, bulanan, tahunan, dibandingkan dengan periode sebelumnya (angka + persen)
- Perbandingan "hari ini vs kemarin" dihitung **sampai jam yang sama**
- Rincian: produk & varian terlaris, kategori, metode bayar, kasir, shift, jam ramai, daftar produk yang stoknya menipis/habis
- Semua laporan pakai **zona waktu toko** (WIB/WITA/WIT, diatur di pengaturan toko)

### 8.1 Cetak & ekspor

| Format | Isi |
|---|---|
| Printer Bluetooth | Ringkasan pendek |
| Gambar (PNG) | Ringkasan + grafik, buat dikirim ke WhatsApp |
| PDF | Laporan lengkap |
| Excel (.xlsx) | Data per transaksi (termasuk HPP & laba) + ringkasan |

Ekspor dibuat di HP, jadi tetap bisa offline untuk data yang sudah ada di HP.

---

## 9. Produk & Stok (owner & manager)

### 9.1 Kategori

Nama, urutan tampil. Kategori yang masih ada produknya gak bisa dihapus.

### 9.2 Produk

| Kolom | Wajib | Catatan |
|---|:-:|---|
| Kategori | ✅ | |
| Nama | ✅ | |
| Harga jual | ✅ | "Rp50.000", "50.000", "50000" semua dibaca 50000. Disimpan sebagai angka bulat rupiah. (Bisa disetel **Harga diisi di kasir / Open Price** untuk jasa/custom) |
| Harga modal (HPP) | | Opsional. Saat terjual, HPP saat itu disimpan di `order_items` supaya laporan laba kotor akurat walau besok HPP berubah |
| Kode barang / Barcode (SKU) | | Opsional. Bisa diketik atau di-scan pakai kamera/scanner |
| Satuan & tipe qty | | Default `pcs` (angka bulat). Bisa diganti (`porsi`, `cup`, `kg`, `gr`, `liter`, `jam`) dan diaktifkan **Boleh angka desimal** |
| Lacak stok & jumlah stok | | Opsional (saklar on/off per produk). Kalau aktif, stok berkurang otomatis tiap terjual, beri peringatan stok menipis, dan otomatis berstatus "Habis" saat 0 |
| Gambar | | Dikompres di HP (± 200 KB), disimpan lokal dan diunggah ke server |
| Keterangan | | |
| Grup varian | | Pilih dari grup yang sudah dibuat (lihat 9.3) |
| Status | | Tersedia / Habis |

Produk dihapus = disembunyikan (hapus lunak), supaya riwayat lama tetap menampilkan namanya.

### 9.3 Grup varian

Dibuat sekali, dipakai di banyak produk. Contoh grup **Gula**: Normal, Less, Tanpa. Tiap grup punya aturan: wajib/opsional, pilih satu/boleh banyak, harga jual tambahan & harga modal tambahan per pilihan.

---

## 10. Pengaturan

### 10.1 Kelola akun (owner)

Tambah, ubah role, nonaktifkan, aktifkan lagi, kirim ulang undangan, reset PIN. Manager dan kasir tanpa batas jumlah di MVP.

### 10.2 Langganan (owner)

Status paket, sisa hari, tombol bayar/perpanjang/ganti paket lewat QRIS dinamis DOKU (merchant **BobKasir**), riwayat pembayaran & invoice.

### 10.3 Printer & cash drawer (semua role)

**Printer:**
1. Pindai perangkat Bluetooth (Android 12+ minta izin "Perangkat terdekat")
2. Pilih printer, sambungkan
3. Atur: lebar kertas 58/80 mm, mode cetak teks/gambar, jumlah salinan
4. **Kompatibilitas printer 58mm murah:** saat cetak mode gambar atau cetak logo toko, pengiriman data gambar dipotong per beberapa baris (chunking) dengan jeda milidetik supaya buffer memori printer murah gak penuh/macet di tengah struk
5. **Tes cetak**
6. Opsional: printer kedua khusus dapur
7. Auto-sambung ulang saat app dibuka; kalau gagal, tombol **Sambungkan Ulang** muncul di halaman kasir

**Cash drawer:**
- Saklar **Aktif / Nonaktif** (default nonaktif)
- Buka otomatis: hanya bayar tunai (default) / semua pembayaran
- Tombol **Tes Buka Laci**
- **Buka laci manual** di halaman kasir, wajib alasan, tercatat di log
- Lanjutan: pin 2 / pin 5 (kalau tes gagal, coba yang satunya)

Cara kerja: app kirim perintah ESC/POS `ESC p` ke printer, printer mengalirkan arus ke laci lewat kabel RJ11, laci terbuka. Laci yang langsung USB/Bluetooth ke HP gak didukung.

### 10.4 Edit struk (owner & manager)

Logo toko (hitam putih, otomatis dikecilkan ke lebar kertas 384px/576px), nama toko, alamat, telepon, teks bawah bebas (contoh: "WiFi: KopiBob / pass: kopienak"), tampil/sembunyikan nama kasir, meja, tipe pesanan, nama customer, rincian pajak. **Pratinjau langsung** + tes cetak.

### 10.5 Pengaturan toko & mode usaha (owner & manager)

- **Saklar fitur sesuai jenis usaha (Kedai F&B vs Toko Retail/Jasa):**
  - **Fitur Meja & Tipe Pesanan (Makan di Tempat / Bungkus / Delivery):** Aktif / Nonaktif
  - **Tombol Cetak Struk Dapur:** Aktif / Nonaktif
  - **Fitur Reservasi:** Aktif / Nonaktif
- Nama toko, gambar QRIS statis toko (opsional, untuk ditampilkan saat kasir pilih bayar QRIS), zona waktu, pajak, service charge, pembulatan, batas diskon kasir, batas selisih kas untuk notif, batas stok menipis, pilihan notif transaksi.
- **Ekspor Cadangan Offline:** tombol untuk menyimpan file cadangan data lokal yang belum sempat sinkron ke memori HP / WhatsApp / kabel (jaga-jaga kalau HP rusak saat internet toko sedang mati).

### 10.6 Akun sendiri (semua role)

Nama, foto (opsional, default inisial), ganti email (OTP), ganti sandi (OTP), ganti PIN, buat sandi (untuk akun Google), daftar perangkat yang login + tombol keluarkan, keluar.

### 10.7 Log aktivitas (owner)

Siapa, kapan, dari perangkat mana: ubah harga/HPP/stok, hapus produk, hapus item dari Open Bill, buka laci manual, kas masuk/keluar, diskon besar, pembatalan, ubah pengaturan, tambah/nonaktifkan akun.

### 10.8 Hapus toko (owner)

- OTP + ketik nama toko
- Masa tunggu 14 hari (bisa dibatalkan), ditawari ekspor data dulu
- Menghapus toko menghapus semua akun manager & kasirnya
- Google Play mewajibkan hapus akun **di dalam app dan lewat link web**, jadi butuh satu halaman web permintaan hapus akun.

---

## 11. Notifikasi

| Kejadian | Penerima |
|---|---|
| Transaksi baru | Owner, Manager (sesuai pilihan notif) |
| Pengajuan pembatalan / hapus item Open Bill | Owner, Manager (selalu) |
| Hasil pengajuan | Kasir yang mengajukan |
| Selisih kas di atas batas | Owner, Manager |
| Stok produk menipis / habis | Owner, Manager |
| Langganan mau habis / habis / lunas | Owner |

Pilihan notif transaksi: **tiap transaksi / ringkasan per jam / hanya di atas nominal tertentu / mati**. Default: tiap transaksi.

---

## 12. Offline & sinkronisasi

| Tetap jalan offline | Butuh internet |
|---|---|
| Jualan, scan barcode, varian, diskon, pajak, stok lokal | Login pertama di perangkat baru, login Google, OTP |
| Semua metode bayar di kasir (Tunai, QRIS toko, Debit/Kredit, Transfer, E-wallet, Gabungan) | **Bayar langganan aplikasi BobKasir** (QRIS dinamis DOKU) |
| Cetak struk, buka laci | Setujui pembatalan dari perangkat lain |
| Open bill & split bill di perangkat yang sama | Lihat open bill perangkat lain |
| Buka/tutup shift, kas masuk/keluar, ganti kasir pakai PIN | Upload gambar produk |
| Riwayat, laporan omzet & laba kotor dari data di HP, ekspor cadangan lokal | |
| Ajukan pembatalan (antre dikirim) | |

Cara kerja:
- Tiap data diberi ID unik dari HP (UUID).
- Tiap perubahan masuk **antrean kirim (outbox)** di SQLite, dikirim berurutan saat online, lalu HP menarik perubahan perangkat lain.
- Nomor struk per perangkat, contoh `A-20261114-0042`.
- Transaksi gak pernah ditimpa. Kalau dua HP sedang sama-sama offline lalu menjual produk yang stoknya sisa 1, transaksi tetap diterima (stok boleh tercatat minus `-1` dan memberi peringatan ke Owner/Manager saat sinkron). Produk & pengaturan: perubahan terakhir menang.
- Indikator di header: **Online / Offline / Menyinkronkan (12 antre)**.
- **Proteksi masa aktif saat offline:** status langganan di HP disimpan dalam token bertanda tangan server. Kasir boleh offline maksimal 3 hari **selama belum melewati jam berakhirnya trial/langganan (`expires_at`)**. Begitu lewat `expires_at` (dicek terhadap jam server terakhir + penghitung waktu perangkat), app otomatis terkunci walau internet sengaja dimatikan.

---

## 13. Multi-perangkat & responsif (HP Friendly & Tablet Friendly)

- Satu toko bisa login di banyak perangkat sekaligus, owner bisa lihat dan mengeluarkan perangkat. Tanpa batas di MVP.
- Update antar perangkat (open bill, pengajuan batal, stok, langganan lunas) lewat **Socket.IO**.
- **3 Kondisi Layout Responsif (bukan cuma diperkecil):**
  1. **HP Potret (`< 600dp`, satu tangan):** navigasi utama berada di **Bottom Navigation Bar** di bawah jempol; katalog produk 2 kolom; keranjang menjadi **Bar Struk Ringkas** di atas navigasi bawah (`3 item · Rp68.200 [Rincian] [Bayar]`) yang kalau diketuk membuka lembaran rincian struk (Bottom Sheet).
  2. **Tablet Kecil / Tablet Potret / HP Lipat (`600dp – 960dp`):** tampilan 2 kolom proporsional, katalog produk 2–3 kolom di kiri (`58%`) dan kertas struk keranjang ramping di kanan (`42%`, lebar `320dp`) yang selalu terlihat.
  3. **Tablet Lanskap (`> 960dp`):** tampilan 2 kolom lega, katalog produk 3–4 kolom di kiri (`65%`) dan kertas struk keranjang di kanan (`35%`, lebar `390dp`).
- Android minimal 8.0 (API 26).
- Area tap minimal `48x48 dp` dengan jarak antar tombol minimal `8 dp`.
- Bahasa: Indonesia.

---

## 14. Arsitektur teknis

```mermaid
flowchart LR
    subgraph HP["Flutter App (Android)"]
        UI["UI"] --> Local["SQLite (drift)"]
        Local --> Sync["Sync engine (outbox)"]
        UI --> BT["Printer ESC/POS"]
    end
    Sync <-->|"REST + Socket.IO"| API["Express.js"]
    API --> DB[("PostgreSQL")]
    API --> Mail["Brevo SMTP"]
    API --> DK["DOKU QRIS (Merchant BobKasir)"]
    DK -->|"webhook langganan"| API
    API --> FCM["Firebase Cloud Messaging"]
    API --> Files["Penyimpanan gambar"]
```

**Flutter:** Riverpod, `drift` (SQLite), `print_bluetooth_thermal` + `esc_pos_utils_plus`, `mobile_scanner` (scan barcode kamera), `fl_chart`, `pdf`, `excel`, `google_sign_in`, `firebase_messaging`.

**Backend:** Express.js (JavaScript), PostgreSQL, Prisma, JWT (access token pendek + refresh token per perangkat), bcrypt, rate limit login & OTP, validasi zod, Socket.IO, Nodemailer ke Brevo. **Semua query wajib difilter `store_id`.** Webhook DOKU dicek signature-nya dan idempoten.

**Gambar:** folder lokal saat tes, storage S3-compatible (Cloudflare R2 / MinIO) saat produksi.

**Tabel inti:** `stores`, `users`, `devices`, `otp_codes`, `subscriptions`, `subscription_payments`, `categories`, `products`, `stock_movements`, `variant_groups`, `variant_options`, `product_variant_groups`, `orders`, `order_items`, `order_item_options`, `order_payments`, `cancel_requests`, `reservations`, `shifts`, `cash_movements`, `store_settings`, `receipt_settings`, `print_logs`, `audit_logs`, `sync_changes`.

**Panel admin BobbyCompany:** gak dibikin di MVP, karena bayar langganan sudah 100% otomatis lewat QRIS DOKU. Pantau pembayaran langganan lewat dashboard DOKU **BobKasir**, pantau toko lewat query database. Bikin panel kalau jumlah toko udah bikin repot.

---

## 15. Tes lokal sebelum Play Store

1. PostgreSQL + Mailpit pakai Docker Compose
2. Express di laptop (`localhost:3000`)
3. Emulator akses backend lewat `10.0.2.2:3000`; HP asli lewat IP laptop di WiFi yang sama
4. **Printer, cash drawer, Bluetooth, dan scan barcode kamera wajib dites di HP asli**
5. **DOKU sandbox / production** + **ngrok / Cloudflare Tunnel** supaya webhook DOKU untuk langganan bisa sampai ke laptop saat tes
6. Login Google: daftarkan SHA-1 debug keystore di Google Cloud Console
7. Brevo: tes kirim ke email asli sebelum rilis, set SPF/DKIM domain pengirim supaya OTP gak masuk spam
8. Rilis: Internal testing > Closed testing > Produksi (akun developer pribadi baru biasanya wajib closed testing dulu, cek aturan Play Console terbaru)

---

## 16. Status gap (semua sudah ditutup)

| # | Gap | Status |
|---|---|---|
| 1 | Panel admin BobbyCompany | Ditutup: bayar langganan otomatis via DOKU, panel ditunda (lihat 14) |
| 2 | DOKU vs Midtrans | Ditutup: DOKU (merchant **BobKasir**, khusus langganan app) |
| 3 | Harga paket | Ditutup: Rp150.000/bulan & Rp45.000/minggu |
| 4 | Pembayaran pembeli di kasir | Ditutup: Tunai + QRIS statis toko + pencatatan (Debit/Kredit/Transfer/E-wallet) + Gabungan (6.4) |
| 5 | Varian & topping | MVP (6.2, 9.3) |
| 6 | Pajak & service charge | MVP (6.5) |
| 7 | Shift & kas kasir | MVP (7.3) |
| 8 | Kebijakan privasi & syarat layanan | MVP, 2 halaman web + link di app |
| 9 | Diskon | MVP (6.5) |
| 10 | Pembulatan | MVP (6.5) |
| 11 | Batal sebagian setelah lunas | Fase 2 |
| 12 | Uang kembali saat batal | MVP (7.2) |
| 13 | Multi-cabang / kasir di dua toko | Fase 2. MVP: 1 akun = 1 toko |
| 14 | Zona waktu toko | MVP (8, 10.5) |
| 15 | Ganti kasir di satu tablet | MVP: PIN (4.1) |
| 16 | Stok produk | MVP: stok angka sederhana per produk (9.2). Stok resep/bahan baku di Fase 2 |
| 17 | Data customer | Fase 2 |
| 18 | Struk via WhatsApp | Fase 2 |
| 19 | Backup & HP hilang / rusak saat offline | MVP: server sumber utama + tombol **Ekspor Cadangan Offline** (10.5) |
| 20 | Log aktivitas | MVP (10.7) |
| 21 | Printer di iOS | Catatan: iPhone cuma bisa printer BLE, bukan Bluetooth Classic |
| 22 | Ganti email ke email yang sudah dipakai | MVP: ditolak |
| 23 | Akun Google mau login via email | MVP: buat sandi (10.6) |
| 24 | Manager batal sendiri | MVP: langsung batal, tercatat di log |
| 25 | Bahasa | Indonesia |
| 26 | Kapan OTP email dipakai | Ditutup: OTP hanya saat daftar pakai email biasa, lupa/reset sandi, & ganti email. Login langsung masuk tanpa OTP (4.1) |
| 27 | Saklar mode Kedai F&B vs Toko Retail/Jasa | MVP: Meja, Tipe Pesanan, Struk Dapur, Reservasi bisa on/off (6.1, 10.5) |
| 28 | Scan Barcode & Kode Barang (SKU) | MVP: kamera HP & scanner Bluetooth/USB (6.1, 9.2) |
| 29 | Harga Modal (HPP) & Laporan Laba Kotor | MVP (8, 9.2) |
| 30 | Satuan, Qty Desimal (`1,5 kg`), & Open Price | MVP (6.2, 9.2) |
| 31 | Tipe Pesanan (Makan di Tempat / Bungkus / Delivery) | MVP (6.1, 6.3) |
| 32 | Kas Masuk / Kas Keluar di luar penjualan | MVP (7.3) |
| 33 | Proteksi hapus item di Open Bill yang sudah disimpan | MVP: wajib alasan + PIN Manager/Owner + Struk Batal Dapur (6.6) |
| 34 | Celah matiin internet pas trial/langganan mau habis | MVP: toleransi offline gak boleh melewati `expires_at` (12) |
| 35 | Printer 58mm murah macet saat cetak gambar/logo | MVP: pengiriman gambar dipotong per beberapa baris / chunking (10.3) |

---

## 17. Prioritas rilis

| Fase | Isi |
|---|---|
| **MVP** | Auth (daftar Google / email + OTP Brevo, login langsung via Google / email + sandi, PIN ganti kasir), 3 role, saklar mode Kedai vs Toko Retail/Jasa, kasir + scan barcode + varian + satuan desimal + open price + diskon/pajak/service/pembulatan, open bill (dengan proteksi hapus item), reservasi, split bill, pembayaran kasir statis/pencatatan (tunai + QRIS toko + EDC + transfer + e-wallet + gabungan), struk customer & dapur (chunked printing), cash drawer, riwayat + pembatalan berjenjang + refund tunai, shift kas + kas masuk/keluar, dashboard omzet & laba kotor + ekspor, produk + HPP + stok sederhana, edit struk, pengaturan toko, log aktivitas, offline + sinkron + ekspor cadangan lokal, notif FCM, langganan + trial (QRIS dinamis DOKU ke merchant BobKasir), hapus toko, kebijakan privasi |
| **Fase 2** | Batal sebagian setelah lunas, stok bahan baku/resep, harga grosir bertingkat, data member/customer, struk via WhatsApp, multi-cabang, panel admin BobbyCompany |
| **Fase 3** | iOS, printer dapur via jaringan (LAN) |

---

## 18. Desain UI/UX: Tema "Terakota Hangat" (Mode Terang & Mode Gelap, HP & Tablet Friendly)

> **Design read:** aplikasi kasir Android untuk usaha umum, dipakai karyawan di HP maupun tablet berjam-jam dan sering buru-buru. Bahasa visual hangat, bersih, dan tenang, dial **ENERGY 1 / RHYTHM 1 / MOTION 1**.
> Alasan dial: posisi tombol harus selalu sama supaya tangan hafal (layout seragam itu disengaja), animasi cuma untuk umpan balik tap dan buka-tutup panel.

### 18.1 Palet Warna Tema 3: Terakota Hangat (Mode Terang & Mode Gelap, Teruji WCAG AA)

#### Mode Terang (Default)

| Peran | Warna | Kontras | Alasan |
|---|---|---|---|
| Latar utama | `#F6F1EA` krem hangat | | Hangat seperti kertas struk alami, gak bikin mata cepat lelah |
| Permukaan (kartu, keranjang) | `#FFFFFF` putih bersih | | Memisahkan kartu produk dan kertas struk dengan tegas |
| Permukaan sekunder | `#EBE3D8` krem tua | | Latar tombol kuantitas, chip kategori, dan kepala tabel |
| Teks utama | `#2B1D14` espresso gelap | 14.50 : 1 di latar | Tajam dan kontras tinggi di layar HP maupun tablet |
| Teks sekunder | `#635145` cokelat medium | 6.69 : 1 di latar | Keterangan, jam, SKU, dan nama kasir |
| Garis batas kontrol & input | `#806D60` | 4.37 : 1 di latar | Batas kotak isian dan tombol selalu jelas (lolos kontras non-teks 3:1) |
| **Aksen tunggal** | `#9E3E16` terakota | 6.66 : 1 dengan teks putih `#FFFFFF` | **Cuma dipakai di 1 tombol utama per layar** (tombol **Bayar**, status **Lunas**) |
| Bahaya | `#B42318` merah | 6.57 : 1 dengan teks putih `#FFFFFF` | Cuma untuk batalkan pesanan / hapus |

#### Mode Gelap (Terakota Malam)

| Peran | Warna | Kontras | Alasan |
|---|---|---|---|
| Latar utama | `#181310` espresso malam | | Tetap membawa karakter hangat Tema 3 di ruangan redup / shift malam |
| Permukaan (kartu, keranjang) | `#241D19` | | Kartu terangkat jelas dari latar gelap |
| Permukaan sekunder | `#302620` | | Latar kontrol sekunder dan badge |
| Teks utama | `#F5EDE4` krem terang | 15.90 : 1 di latar | Sangat jelas tanpa membuat mata silau di tempat gelap |
| Teks sekunder | `#B8A798` | 7.92 : 1 di latar | Keterangan, jam, SKU |
| Garis batas kontrol & input | `#948273` | 5.00 : 1 di latar | Garis batas tetap tegas di mode gelap |
| **Aksen tunggal** | `#F08A5D` terakota terang | 7.46 : 1 dengan teks gelap `#181310` | Tombol **Bayar** langsung menonjol di layar gelap |
| Bahaya | `#FF7A6B` | 7.24 : 1 dengan teks gelap `#181310` | Tombol batalkan pesanan / hapus di mode gelap |

Saklar **Mode Terang / Mode Gelap** bisa diakses cepat dengan 1 ketukan dari header maupun dari halaman Pengaturan.

### 18.2 Cara Menghindari "AI Slop" (Desain Generik Buatan AI)

1. **Nol gradasi ungu/biru, nol efek kaca (glassmorphism), nol pendaran cahaya (glow).** Semua permukaan padat dan bersih.
2. **Nol emoji di dalam UI** (gak ada ikon roket/api/centang hijau emoji di judul atau tombol).
3. **Bentuk sudut (border radius) punya hirarki, gak semuanya bulat kapsul:**
   - Kartu produk & panel: `12dp`
   - Tombol aksi & kotak input: `8dp` (tegas kayak tombol mesin kasir modern)
   - Label status (Lunas / Menunggu): `6dp` kotak tegas
4. **Warna terakota aksen gak boleh berceceran.** Ikon navigasi, garis pinggir kartu, dan latar badge gak boleh ikut-ikutan berwarna aksen. Kalau semuanya terakota, tombol **Bayar** malah tenggelam.
5. **Dashboard bukan template 4 kartu rata.** Angka terpenting (**Penjualan Bersih & Laba Kotor Hari Ini**) dibuat paling menonjol di atas, dan tiap grafik punya judul yang menjawab pertanyaan nyata (contoh: *"Jam Ramai Hari Ini"*, bukan *"Overview"*).

### 18.3 Supaya Minimalis tapi Tetap Keren & Punya Karakter Sendiri

1. **Motif identitas "Struk Kertas":** panel keranjang belanja dan layar bukti pembayaran memakai kepala ala kertas struk (Nomor Bill + Jam + Kasir) dan pinggiran gerigi kertas halus di bagian bawahnya. Begitu logo ditutup pun, orang tetap kenal ini BobKasir.
2. **Tipografi angka kasir yang presisi:** font **Plus Jakarta Sans** dengan fitur **angka tabular (`tabularFigures`)** wajib aktif di semua harga, qty, dan laporan. Angka `Rp 111.000` dan `Rp 888.000` punya lebar persis sama sehingga kolom harga lurus rapi dari atas ke bawah.
3. **Kartu produk tetap ganteng walau tanpa foto:** di lapangan, mayoritas toko/warung gak sempat foto ratusan barang. Kalau produk gak ada fotonya, kartu produk gak menampilkan kotak abu-abu "gambar kosong", melainkan otomatis berubah ke **Mode Kartu Teks Kompak** dengan inisial 2 huruf dan indikator stok, sehingga layar muat lebih banyak barang dan tetap sedap dipandang.

### 18.4 Aturan UX Supaya Gak Bikin Bingung di HP maupun Tablet

1. **Aturan "3 Ketukan Langsung Lunas" (untuk transaksi cepat):**
   - Ketuk produk (1) -> Ketuk bar terakota **Bayar Rp...** (2) -> Ketuk tombol cepat **Uang Pas / Rp50.000 / Rp100.000** (3) -> Selesai & struk tercetak.
2. **Numpad Kasir & Pecahan Rupiah Indonesia:** saat input uang tunai, diskon, atau PIN, pakai **papan angka (numpad) besar buatan sendiri di layar** lengkap dengan tombol cepat (**Uang Pas**, **Rp20.000**, **Rp50.000**, **Rp100.000**), bukan memunculkan keyboard huruf bawaan HP yang kecil.
3. **Desain Responsif 3 Ukuran Layar (HP Friendly & Tablet Friendly):**
   - **HP Potret (`< 600dp`, satu tangan):** navigasi utama pindah ke **Bottom Navigation Bar** di jangkauan jempol; katalog produk 2 kolom; di atas navigasi bawah menempel **Bar Struk Ringkas** (`3 item · Rp56.000 [Rincian] [Bayar]`). Tap **Rincian** untuk membuka lembaran keranjang (Bottom Sheet) tanpa meninggalkan halaman katalog, atau langsung tap **Bayar**.
   - **Tablet Kecil / Tablet Potret (`600dp – 960dp`):** 2 kolom proporsional (katalog 2–3 kolom di kiri, struk keranjang `320dp` di kanan).
   - **Tablet Lanskap (`> 960dp`):** 2 kolom lega (katalog 3–4 kolom di kiri, struk keranjang `390dp` di kanan).
4. **Menu & tombol yang gak relevan disembunyikan:**
   - Kasir cuma lihat 3 menu: **Kasir, Riwayat, Pengaturan**. Owner/Manager lihat 5: **Kasir, Riwayat, Dashboard, Produk, Pengaturan**.
   - Kalau saklar **Struk Dapur / Meja / Reservasi** dimatikan (untuk toko retail/jasa), tombol-tombol itu benar-benar hilang dari layar kasir.
5. **Semua ikon wajib ada teks labelnya,** area sentuh tombol minimal `48x48 dp` dengan jarak antar tombol minimal `8 dp` supaya gak salah pencet pas lagi antre panjang.
6. **Bahasa warung/toko sehari-hari:** pakai *"Bayar"*, *"Simpan Bill"*, *"Batalkan Pesanan"*, *"Sambungkan Ulang"*, *"Uang di Laci"*. Hindari istilah teknis seperti *"Void"*, *"Settle"*, *"Sync Queue"*.
7. **Status alat selalu kelihatan di bagian atas kasir:** indikator Printer (kalau putus bisa ditap langsung untuk sambung ulang), indikator Online/Offline, dan nama kasir yang sedang shift.

---

## 19. Default yang dipakai & kesiapan eksekusi

| # | Topik | Default |
|---|---|---|
| 1 | OTP email | Hanya saat daftar pakai email biasa, lupa/reset sandi, & ganti email. Login langsung masuk tanpa OTP |
| 2 | Upgrade mingguan > bulanan | Mulai setelah paket lama habis |
| 3 | Saat terkunci | Sesuai tabel 5.5 |
| 4 | Kasir lihat riwayat | Semua kasir |
| 5 | Reservasi | Booking meja + DP opsional |
| 6 | Footer "Dibuat dengan BobKasir" | Tampil, gak bisa dimatikan |
| 7 | Batas akun & perangkat | Tanpa batas |
| 8 | Harga paket | Rp45.000/minggu & Rp150.000/bulan |
| 9 | Panel admin | Ditunda ke fase 2 |
| 10 | Logo BobKasir | Placeholder teks "BobKasir" sampai file logo dari lo siap |

Semua kebutuhan dan keputusan arsitektur sudah lengkap. Begitu lo kasih aba-aba untuk eksekusi, kita bisa langsung mulai dari setup database + backend Express.js lalu lanjut ke aplikasi Flutter.
