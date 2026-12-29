# 🏕️ Cibo Outdoor — Aplikasi Rental & E-Commerce Peralatan Outdoor

![Flutter](https://img.shields.io/badge/Flutter-Stable-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-Sound_Null_Safety-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State_Management-Riverpod_2.x-2D3748?style=for-the-badge)
![Material 3](https://img.shields.io/badge/UI_System-Material_3-6750A4?style=for-the-badge&logo=materialdesign&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android_%7C_Web_%7C_Desktop-3DDC84?style=for-the-badge)

> Proyek aplikasi mobile dan web responsif untuk layanan penyewaan (rental) serta e-commerce peralatan pendakian dan aktivitas luar ruang (*basecamp lokal Indonesia*). Dibangun menggunakan **Flutter & Dart** dengan pendekatan **Feature-First Clean Architecture**.

---

## 👤 Identitas Pengembang (Tugas / Proyek)

| Keterangan | Detail |
| :--- | :--- |
| **Nama Mahasiswa** | [Nama Lengkap Anda] |
| **NIM** | [Nomor Induk Mahasiswa] |
| **Program Studi** | [Nama Program Studi / Jurusan] |
| **Mata Kuliah** | [Nama Mata Kuliah, misal: Pemrograman Perangkat Bergerak] |
| **Dosen Pengampu** | [Nama Dosen & Gelar] |
| **Repository GitHub** | [https://github.com/deaannd994-art/cibo_outdoor](https://github.com/deaannd994-art/cibo_outdoor) |

---

## 📌 Daftar Isi
1. [Latar Belakang & Tujuan](#-latar-belakang--tujuan)
2. [Fitur Utama Aplikasi](#-fitur-utama-aplikasi)
3. [Arsitektur & Teknologi](#-arsitektur--teknologi)
4. [Struktur Direktori Proyek](#-struktur-direktori-proyek)
5. [Sistem Desain (Design System)](#-sistem-desain-design-system)
6. [Akun Uji Coba (Demo Accounts)](#-akun-uji-coba-demo-accounts)
7. [Panduan Instalasi & Menjalankan Aplikasi](#-panduan-instalasi--menjalankan-aplikasi)
8. [Validasi & Pengujian](#-validasi--pengujian)

---

## 🎯 Latar Belakang & Tujuan

Pengelolaan penyewaan alat outdoor secara manual (pencatatan buku atau chat) sering menimbulkan kendala seperti bentrok jadwal sewa, lambatnya verifikasi bukti transfer, tidak transparannya perhitungan denda kerusakan/keterlambatan, serta kesulitan merekap laporan keuangan.

**Cibo Outdoor** hadir sebagai solusi digital terintegrasi yang menawarkan:
- **Pengalaman Pelanggan (Customer-Facing)**: Pemesanan alat yang mudah, transparan (subtotal + deposit jaminan), serta pelacakan status pesanan secara *real-time*.
- **Panel Operasional (Admin-Facing)**: Verifikasi pembayaran satu pintu, pencatatan serah terima & kondisi pengembalian barang, hitung denda otomatis, serta laporan pendapatan berbasis grafik.
- **Desain Adaptif (Responsive UI)**: Satu basis kode (*single codebase*) yang menyesuaikan tampilan secara otomatis untuk layar **Mobile (Android)** maupun **Desktop/Web**.

---

## ✨ Fitur Utama Aplikasi

### 1. Autentikasi & Onboarding
- **Splash Screen**: Animasi logo dengan *auto-redirect* cerdas sesuai status sesi pengguna.
- **Onboarding Interaktif**: Slider pengenalan fitur aplikasi dengan tombol **Lewati** dan **Mulai**.
- **Masuk (Login) Adaptif**: Tampilan ringkas di Mobile dan *split hero layout* di Desktop/Web.
- **Daftar & Keamanan Akun**: Registrasi akun baru, **Verifikasi OTP 6 digit** (dilengkapi *countdown timer* kirim ulang), serta fitur **Lupa & Atur Ulang Kata Sandi**.

### 2. Pengalaman Pelanggan (Mobile & Desktop/Web)
- **Beranda**: Pemilih tanggal sewa, navigasi kategori alat, banner **Paket Pendakian**, produk populer, dan pencarian cepat.
- **Katalog Adaptif**:
  - *Sidebar filter* permanen pada tampilan Desktop dan *Modal Bottom Sheet* pada tampilan Mobile.
  - Pengurutan berdasarkan harga/popularitas.
  - Halaman **Pencarian Kosong** (*empty state*) yang informatif.
- **Detail Produk Adaptif**: Informasi spesifikasi teknis, kondisi barang di toko, aturan denda, serta pemilih tanggal sewa dan jumlah unit.
- **Keranjang & Checkout Adaptif**: Pembaruan jumlah unit, hapus item, dan kalkulasi otomatis **Subtotal + Deposit Jaminan**.
- **Alur Pembayaran Lengkap**:
  - Pilihan **Metode Pembayaran**: QRIS & Transfer Bank BRI.
  - **Pembayaran QRIS**: Tampilan QR code visual beserta *countdown timer* batas waktu pembayaran.
  - **Transfer Bank BRI**: Fitur salin nomor rekening dan nominal tepat.
  - **Upload Bukti Pembayaran**: Mendukung unggah foto dari galeri/kamera menggunakan `image_picker`.
  - **Status Verifikasi**: Halaman *Menunggu Verifikasi*, *Pembayaran Diverifikasi* (lengkap dengan Kode Ambil + QR), dan *Bukti Ditolak* (catatan admin + tombol unggah ulang).
- **Manajemen Pesanan & Akun**: **Pesanan Saya**, **Detail Pesanan** (*timeline* 5 tahap + opsi perpanjang sewa), **Invoice Digital** (siap salin/cetak), **Notifikasi**, dan **Profil**.

### 3. Panel Admin (Mobile & Desktop/Web)
- **Login Admin Terpisah**: Akses khusus staf dengan proteksi *route guard* melalui `go_router`.
- **Dashboard Operasional**: Kartu KPI harian dan grafik pendapatan bulanan interaktif (`fl_chart`).
- **Manajemen Pesanan**: Daftar & detail pesanan admin dengan pencatatan serah terima barang serta verifikasi identitas asli penyewa.
- **Verifikasi Pembayaran**: Aksi *Approve* / *Reject* bukti transfer yang langsung menyinkronkan status pesanan dan mengirimkan notifikasi ke sisi pelanggan.
- **Cek Pengembalian Barang**: *Checklist* kondisi alat (**Baik / Kotor / Rusak**), unggah foto kerusakan, perhitungan denda otomatis, serta kalkulasi sisa deposit yang dicairkan.
- **Inventaris Barang (CRUD)**: Tambah, ubah, dan hapus data peralatan dengan sinkronisasi langsung ke katalog pelanggan.
- **Data Pelanggan & Laporan Pendapatan**: Rekap data penyewa, grafik tren pendapatan (`fl_chart`), dan fitur **Ekspor CSV**.

---

## 🛠️ Arsitektur & Teknologi

Proyek ini menerapkan pola **Feature-First Clean Architecture** agar kode mudah dirawat, diuji, dan dikembangkan secara modular.

| Kategori | Teknologi / Library | Kegunaan |
| :--- | :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart (Sound Null Safety) | Pengembangan aplikasi lintas platform (Mobile & Web/Desktop) |
| **State Management** | `flutter_riverpod` (Riverpod 2.x) | Manajemen state reaktif dan *dependency injection* |
| **Persistensi Lokal** | `shared_preferences` | Penyimpanan data sesi, keranjang, dan status transaksi lokal |
| **Navigasi & Routing** | `go_router` | Navigasi deklaratif, *deep linking*, dan *auth guard* (User/Admin) |
| **Visualisasi Data** | `fl_chart` | Grafik pendapatan bulanan & tren laporan pada Panel Admin |
| **Media & Gambar** | `image_picker` | Unggah bukti pembayaran dan foto kondisi pengembalian barang |
| **Tipografi & Desain** | `google_fonts` (Plus Jakarta Sans) & Material 3 | Konsistensi sistem desain sesuai `cibo_outdoor_design_system.md` |

---

## 📂 Struktur Direktori Proyek

```text
lib/
├── core/                  # Konfigurasi inti aplikasi
│   ├── router/            # Konfigurasi go_router & auth guard (User/Admin)
│   ├── theme/             # Token desain Material 3 (warna, tipografi, spacing)
│   └── utils/             # Helper format mata uang, tanggal, & validator
├── shared/                # Komponen & model yang digunakan lintas fitur
│   ├── models/            # Entitas data (Produk, Pesanan, User, Pembayaran, dll.)
│   ├── providers/         # Global Riverpod providers & local storage
│   └── widgets/           # Komponen UI reusable (Button, Card, Responsive Layout)
└── features/              # Modul fitur (Feature-First Architecture)
    ├── auth/              # Splash, Onboarding, Login, Register, OTP, Reset Password
    ├── customer/          # Beranda, Katalog, Detail Produk, Keranjang, Checkout
    ├── payment/           # Metode Bayar, QRIS, BRI, Upload Bukti, Status Verifikasi
    ├── orders/            # Pesanan Saya, Detail Pesanan, Invoice Digital
    ├── profile/           # Notifikasi & Profil Pengguna
    └── admin/             # Dashboard, Verifikasi, Pengembalian, CRUD, Laporan
