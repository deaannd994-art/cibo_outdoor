# Cibo Outdoor — Aplikasi Rental & E-Commerce Peralatan Outdoor

Aplikasi **Cibo Outdoor** berbasis **Flutter & Dart** (Mobile Android & Desktop/Web responsif) yang dirancang mengikuti sistem desain Material 3 basecamp lokal Indonesia (`cibo_outdoor_design_system.md`).

## Fitur Utama

### 1. Autentikasi & Onboarding
- **Splash Screen** dengan animasi logo & auto-redirect
- **Onboarding** interaktif (slider + tombol Lewati/Mulai)
- **Masuk** adaptif (Mobile & Desktop split hero)
- **Daftar**, **Verifikasi OTP 6 digit** (dengan countdown resend), dan **Lupa & Atur Ulang Kata Sandi**

### 2. Pengalaman Pelanggan (Mobile & Desktop/Web)
- **Beranda** (pemilih tanggal sewa, kategori alat, banner Paket Pendakian, produk populer, pencarian cepat)
- **Katalog Adaptif** (Sidebar filter di Desktop, Modal Filter di Mobile, sort harga/popularitas, dan halaman **Pencarian Kosong**)
- **Detail Produk Adaptif** (spesifikasi teknis, kondisi toko, aturan denda, pilih tanggal & jumlah unit)
- **Keranjang & Checkout Adaptif** (update jumlah, hapus item, hitung subtotal + deposit jaminan)
- **Alur Pembayaran Lengkap**:
  - Metode Pembayaran (QRIS & Transfer Bank BRI)
  - Pembayaran QRIS (visual QR + countdown timer)
  - Transfer Bank BRI (salin rekening & nominal)
  - Upload Bukti Pembayaran adaptif menggunakan `image_picker`
  - Menunggu Verifikasi, Pembayaran Diverifikasi (Kode Ambil + QR), dan Bukti Ditolak (catatan admin + upload ulang)
- **Pesanan Saya**, **Detail Pesanan** (timeline 5 tahap + perpanjang sewa), **Invoice Digital** (siap salin/cetak), **Notifikasi**, dan **Profil**

### 3. Panel Admin (Mobile & Desktop/Web)
- **Login Admin** terpisah dengan guard `go_router`
- **Dashboard Operasional** dengan KPI harian & grafik pendapatan bulanan (`fl_chart`)
- **Daftar Pesanan & Detail Pesanan Admin** (serah terima barang + pencatatan identitas asli)
- **Verifikasi Pembayaran** (Approve / Reject bukti transfer yang langsung memperbarui status pesanan & notifikasi pelanggan)
- **Cek Pengembalian Barang** (checklist kondisi Baik/Kotor/Rusak, foto kerusakan, hitung denda otomatis & sisa deposit cair)
- **Inventaris Barang CRUD** (tambah, ubah, hapus barang dengan sinkronisasi langsung ke katalog pelanggan)
- **Data Pelanggan** & **Laporan Pendapatan** (grafik tren `fl_chart` + Ekspor CSV)

## Akun Uji Coba
- **Pelanggan**: `bagas.pratama@gmail.com` / `password123`
- **Admin Staf**: `staf.kuningan` / `admin123`

## Arsitektur & Teknologi
- **Flutter & Dart** (Sound Null Safety)
- **Feature-First Clean Architecture**: `lib/core/`, `lib/shared/`, `lib/features/`
- **State Management**: `flutter_riverpod` (Riverpod 2.x) + persistensi lokal `shared_preferences`
- **Routing**: `go_router` dengan auth guard user & admin
- **Grafik & Media**: `fl_chart`, `image_picker`, `google_fonts` (Plus Jakarta Sans)

## Menjalankan Aplikasi
```bash
flutter pub get
flutter analyze
flutter test
flutter build web --no-tree-shake-icons
```
