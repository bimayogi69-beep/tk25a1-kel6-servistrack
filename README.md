# ServisTrack — Kelompok 6

**Aplikasi Pemantauan Status Servis Komputer dan Laptop Berbasis Web**

ServisTrack adalah aplikasi berbasis Flutter Web yang digunakan untuk membantu pelanggan memantau perkembangan proses perbaikan komputer atau laptop melalui kode servis. Aplikasi ini juga menyediakan halaman administrator untuk mengelola data servis, mulai dari menambahkan, mengubah, menghapus, hingga memperbarui status pengerjaan perangkat.

## Demo Aplikasi

- **Production URL:** https://tk25a1-kel6-servistrack-peach.vercel.app
- **GitHub Repository:** https://github.com/bimayogi69-beep/tk25a1-kel6-servistrack
- **Preview Branch:** `fitur-ui`

## Identitas Kelompok

**Kelompok 6 — Fakultas Ilmu Komputer**  
Universitas Duta Bangsa Surakarta

| NIM | Nama Anggota |
|---|---|
| 250104005 | Bimantara Yogie Pratama |
| 250104027 | Gusti Fardan |
| 250104010 | Yesi Mawardita |

## Teknologi yang Digunakan

- **Flutter:** Framework untuk membangun aplikasi web.
- **Dart:** Bahasa pemrograman aplikasi.
- **Supabase:** Database dan autentikasi administrator.
- **GoRouter:** Pengelolaan navigasi dan routing.
- **Vercel:** Platform deployment aplikasi.
- **Git & GitHub:** Pengelolaan kode sumber dan kolaborasi.

## Fitur Aplikasi

### 1. Halaman Pelanggan

- Menampilkan halaman utama ServisTrack.
- Mencari status servis menggunakan kode servis.
- Menampilkan detail perangkat.
- Menampilkan keluhan pelanggan.
- Menampilkan perkiraan biaya servis.
- Menampilkan tahapan perkembangan servis.
- Tidak menampilkan nama dan nomor telepon pelanggan untuk menjaga privasi.

### 2. Halaman Administrator

- Login administrator.
- Dashboard pengelolaan data servis.
- Menambahkan data servis.
- Mengubah informasi servis.
- Menghapus data servis.
- Memperbarui status pengerjaan perangkat.
- Menampilkan jumlah servis berdasarkan status.

### 3. Alur Status Servis

ServisTrack memiliki empat tahapan status pengerjaan:

1. **Diterima** — Perangkat telah diterima oleh tempat servis.
2. **Dikerjakan** — Perangkat sedang dalam proses perbaikan.
3. **Selesai** — Proses perbaikan telah selesai.
4. **Diambil** — Perangkat telah diambil oleh pelanggan.

Perubahan status dilakukan secara berurutan dan tidak dapat melompati tahapan.

### 4. Fitur Pendukung

- Tampilan dark mode.
- Desain responsif untuk berbagai ukuran layar.
- Navigasi menggunakan GoRouter.
- Halaman 404 untuk rute yang tidak ditemukan.
- Validasi kode servis.
- Validasi akses administrator.
- Pengelolaan data melalui Supabase.

## Struktur Folder Proyek

```text
servistrack/
├── docs/
│   └── screenshot/
│       ├── home.png
│       ├── detail.png
│       ├── admin.png
│       └── responsive.png
├── lib/
│   ├── models/
│   ├── pages/
│   ├── providers/
│   ├── services/
│   ├── widgets/
│   ├── app.dart
│   └── main.dart
├── test/
│   └── status_test.dart
├── web/
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
└── README.md
```

## Screenshots Aplikasi

### 1. Halaman Utama

![Halaman Utama](docs/screenshot/home.png)

### 2. Halaman Detail Servis

![Detail Servis](docs/screenshot/detail.png)

### 3. Dashboard Administrator

![Dashboard Admin](docs/screenshot/admin.png)

### 4. Tampilan Responsif

![Tampilan Responsif](docs/screenshot/responsive.png)

## Persiapan dan Konfigurasi Supabase

Aplikasi menggunakan Supabase sebagai layanan database dan autentikasi.

Langkah konfigurasi:

1. Buat project baru melalui [Supabase](https://supabase.com/).
2. Buka menu SQL Editor.
3. Jalankan script SQL database yang disediakan dalam proyek.
4. Buka menu Authentication.
5. Buat akun administrator melalui menu Users.
6. Salin UUID pengguna administrator.
7. Daftarkan UUID administrator pada tabel `admin_users` sesuai struktur database proyek.
8. Buka Project Settings → API Keys.
9. Salin Project URL dan anon/public key untuk konfigurasi aplikasi.

**Catatan keamanan:** Jangan memasukkan `service_role` key ke dalam aplikasi Flutter atau repository GitHub.

## Menjalankan Aplikasi Secara Lokal

### Persyaratan

Pastikan perangkat sudah memiliki:

- Flutter SDK.
- Dart SDK.
- Google Chrome.
- Git.
- Koneksi internet.

### 1. Clone Repository

```bash
git clone https://github.com/bimayogi69-beep/tk25a1-kel6-servistrack.git
```

### 2. Masuk ke Folder Proyek

```bash
cd tk25a1-kel6-servistrack
```

### 3. Instalasi Dependensi

```bash
flutter pub get
```

### 4. Menjalankan Aplikasi

Sesuaikan URL dan public key dengan konfigurasi Supabase milik masing-masing.

```powershell
flutter run -d chrome --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=SUPABASE_ANON_PUBLIC_KEY
```

## Pengujian Aplikasi

Pengujian dilakukan menggunakan Flutter Test.

Jalankan perintah berikut:

```bash
flutter test
```

Untuk memeriksa kesalahan analisis kode, jalankan:

```bash
flutter analyze
```

## Build Aplikasi Web

Untuk menghasilkan aplikasi Flutter Web versi produksi, jalankan:

```bash
flutter build web --release --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=SUPABASE_ANON_PUBLIC_KEY
```

Hasil build aplikasi akan tersimpan di folder:

```text
build/web/
```

## Deployment

Aplikasi ServisTrack telah di-deploy menggunakan Vercel.

- **Production:** https://tk25a1-kel6-servistrack-peach.vercel.app
- **Repository:** https://github.com/bimayogi69-beep/tk25a1-kel6-servistrack

Konfigurasi deployment perlu menggunakan environment variables yang sesuai dengan project Supabase.

## Penutup

ServisTrack dikembangkan sebagai solusi digital untuk mempermudah proses pemantauan status perbaikan komputer dan laptop. Dengan adanya sistem pencarian menggunakan kode servis dan halaman administrator, proses pengelolaan informasi servis diharapkan menjadi lebih terstruktur, mudah diakses, dan efisien.

---

**Kelompok 6**  
Fakultas Ilmu Komputer  
Universitas Duta Bangsa Surakarta