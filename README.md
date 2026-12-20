<p align="center">
  <img src="assets/icon/app_icon.png" alt="Logo Sales Tracker" width="96" />
</p>

<h1 align="center">Sales Tracker (Flutter + GetX + Supabase)</h1>

<p align="center">
  Aplikasi mobile pencatatan kunjungan lapangan sales, input data customer, pencatatan produk saingan &amp; produk <b>PIM / HELMIGS</b>, dashboard Top 5 produk terlaris, serta laporan rute &amp; ekspor PDF.
</p>

---

## Ruang Lingkup & Teknologi

| Aspek | Implementasi |
| :--- | :--- |
| **Platform** | Flutter (`3.29.3`) — target Android & iOS |
| **State Management & Routing** | GetX (`get`) dengan arsitektur **Feature-Modular** |
| **Backend API & Storage** | Supabase (`supabase_flutter`: Auth, PostgreSQL, Storage bucket `customer-photos`, RPC `get_top_5_products`) |
| **Lokasi & Peta** | Google Maps (`google_maps_flutter`) & GPS (`geolocator`) — koordinat Check-In & Check-Out dicatat langsung dari GPS/Google Maps |
| **Grafik & Laporan** | `fl_chart` (Top 5 Produk), rumus **Haversine** (jarak antar kunjungan A → B → C), serta ekspor & share **PDF Tabel** (`pdf`, `share_plus`) |
| **Desain UI/UX** | Ramah pengguna Senior / Boomers: dominan putih bersih (`#FFFFFF`), kontras tinggi (`#930031`, `#BEDEFF`, `#FFF2A7`, `#FFA500`), tipografi Open Sans besar, tombol min `52dp`, seluruh ikon disertai label teks Bahasa Indonesia |

---

## Fitur Utama

1. **Splash Screen & Login Persisten**
   - Splash screen dengan animasi shimmer halus yang otomatis mengecek sesi login Supabase.
   - Login menggunakan email & kata sandi dengan validasi ramah Bahasa Indonesia.
2. **Manajemen Customer**
   - Pencarian real-time berdasarkan **Nama Toko** atau **Kota**.
   - Tambah customer baru: Nama, Alamat Lengkap, Kota, Contact Person (PIC), dan Foto Tampak Depan Toko (Kamera / Galeri, otomatis diunggah ke Supabase Storage).
   - Tombol aksi cepat **"Kunjungi / Check-In"** langsung dari kartu customer.
3. **Check-In & Check-Out Kunjungan (Google Maps)**
   - Menampilkan peta Google Maps dengan marker lokasi saat ini, tombol **Perbarui Lokasi**, serta tanggal, jam, dan koordinat `Lat / Lng`.
   - Saat kunjungan aktif: banner peringatan mencolok, input **Produk Saingan** (free text), serta input **Produk PIM & HELMIGS** terjual dari `master_items` lengkap dengan kontrol jumlah (`-` / `+`).
   - Saat Check-Out: otomatis mengambil koordinat GPS terbaru dan menampilkan dialog konfirmasi jam & koordinat sebelum menyimpan final.
4. **Dashboard Top 5 Produk Terjual**
   - Filter cepat periode (`Hari Ini`, `7 Hari`, `30 Hari`, `Semua`) dan pemilih rentang tanggal kustom (`Pilih Tanggal`).
   - Grafik batang (`fl_chart`) + daftar peringkat #1–#5 lengkap dengan badge brand (`PIM` / `HELMIGS`) dan total unit terjual.
5. **Laporan Kunjungan, Peta Rute & Ekspor PDF**
   - Daftar kronologis kunjungan (`A`, `B`, `C`, ...) lengkap dengan alamat toko, waktu Check-In/Check-Out, koordinat, produk terjual, catatan saingan, serta **jarak antar kunjungan** (formula Haversine).
   - **Lihat Peta Rute**: peta layar penuh Google Maps dengan marker setiap kunjungan dihubungkan garis `Polyline` (A → B → C) dan auto-zoom.
   - **Unduh PDF & Bagikan PDF**: ekspor laporan berformat tabel (A4 Landscape) untuk disimpan di perangkat atau langsung dibagikan ke WhatsApp, Telegram, Email, dan media sosial lainnya.

---

## Alur Pemakaian Aplikasi

![Alur Pemakaian Aplikasi Sales Tracker](docs/images/user_flow.svg)

### Panduan Singkat Langkah demi Langkah

1. **Masuk Aplikasi (Login)**
   - Buka aplikasi **Sales Tracker**. Setelah animasi Splash Screen selesai, masukkan **Alamat Email** dan **Kata Sandi** akun sales Anda lalu tekan **Masuk**.
   - Selama belum menekan tombol **Keluar** di pojok kanan atas Beranda, sesi Anda tetap tersimpan saat aplikasi ditutup.
2. **Mengelola & Memilih Customer**
   - Buka tab **Customer** di navigasi bawah.
   - Gunakan kotak pencarian untuk mencari toko berdasarkan nama atau kota, atau tekan tombol **+ Tambah Customer** untuk mendaftarkan toko baru lengkap dengan foto kamera/galeri.
   - Tekan **Kunjungi / Check-In** pada toko tujuan untuk langsung berpindah ke tab Kunjungan dengan toko sudah terpilih otomatis.
3. **Check-In dengan Koordinat Google Maps**
   - Pada tab **Kunjungan**, pastikan toko tujuan di **Langkah 1** sudah benar dan titik posisi Anda di peta **Langkah 2** sudah muncul (tekan **Perbarui Lokasi** bila perlu).
   - Tekan tombol **CHECK-IN SEKARANG**. Tanggal, jam, dan koordinat GPS otomatis tercatat ke server.
4. **Mencatat Produk Saingan & Produk PIM / HELMIGS**
   - Selama kunjungan berlangsung, banner kuning **KUNJUNGAN SEDANG AKTIF** akan selalu tampil di atas sebagai pengingat.
   - Isi catatan **Produk Saingan** lalu tekan **Simpan Catatan Saingan**.
   - Tekan **+ Tambah Produk PIM / Helmigs**, cari kode/nama produk, atur jumlah terjual menggunakan tombol **Kurang / Tambah** atau ketik langsung, lalu tekan **Simpan Produk**.
5. **Check-Out Kunjungan**
   - Setelah kunjungan selesai, tekan **CHECK-OUT SEKARANG** di bagian bawah halaman.
   - Aplikasi akan memperbarui koordinat GPS terbaru dan menampilkan dialog konfirmasi waktu & koordinat Check-Out. Tekan **Ya, Check-Out Sekarang** untuk menyelesaikan kunjungan.
6. **Memantau Dashboard & Laporan Rute / PDF**
   - Buka tab **Dashboard** untuk melihat grafik & peringkat **Top 5 Produk Terjual** sesuai periode yang diinginkan.
   - Buka tab **Laporan** untuk melihat total kunjungan, total jarak tempuh, urutan kunjungan `A → B → C` beserta jarak antar titik, membuka **Lihat Peta Rute**, serta menekan **Unduh PDF** atau **Bagikan PDF**.

```mermaid
flowchart LR
  A[Splash & Login] --> B[Tab Customer]
  B --> C[Check-In GPS / Google Maps]
  C --> D[Input Saingan & Produk PIM/HELMIGS]
  D --> E[Check-Out GPS]
  E --> F[Dashboard Top 5]
  E --> G[Laporan Rute, Peta & PDF]
```

---

## Struktur Folder (Feature-Modular)

```text
lib/
├── core/
│   ├── config/        # AppConfig, SupabaseConfig, InitialBinding
│   ├── routes/        # AppRoutes & AppPages (GetX)
│   ├── services/      # ApiService, SupabaseApiService, MockApiService, Location, Media, PDF
│   ├── theme/         # AppColors & AppTheme (Open Sans, ramah senior)
│   └── utils/         # DistanceUtils (Haversine), AppDateUtils, AppValidators
├── global_widgets/    # AppButton, AppTextField, AppCard, AppBadge, AppSearchBar, dll.
├── modules/
│   ├── auth/          # Model, AuthController, SplashView, LoginView
│   ├── home/          # HomeController & HomeView (Bottom Navigation Bar)
│   ├── customer/      # Model, CustomerController, CustomerListView, CustomerFormView
│   ├── visit/         # Model, VisitController, VisitView, Picker Sheets
│   ├── dashboard/     # Model, DashboardController, DashboardView (fl_chart)
│   └── report/        # Model, ReportController, ReportView, ReportMapView
└── main.dart
```

---

## Cara Menjalankan & Build APK

### 1. Prasyarat
- Flutter SDK **3.29.3** (Dart `^3.7.2`)
- Android Studio / Android SDK (NDK `27.0.12077973`)
- API Key Google Maps (Maps SDK for Android aktif) di `android/app/src/main/AndroidManifest.xml`
- Konfigurasi URL & Publishable/Anon Key Supabase di `lib/core/config/supabase_config.dart` (atau lewat `--dart-define`)

### 2. Instalasi & Menjalankan di Perangkat
```bash
flutter pub get
flutter run
```

Atau menimpa konfigurasi Supabase melalui `--dart-define`:
```bash
flutter run --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

### 3. Build File APK (Release)
```bash
flutter build apk --release
```
Output APK siap instal akan berada di:
```text
build/app/outputs/flutter-apk/app-release.apk
```

### 4. Pengujian & Analisis Kode
```bash
flutter analyze
flutter test
```
