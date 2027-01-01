# ServisTrack — Kelompok 6

**Aplikasi Pemantauan Status Servis Komputer dan Laptop Berbasis Web**

ServisTrack merupakan aplikasi berbasis Flutter Web yang dirancang untuk membantu pelanggan memantau perkembangan proses perbaikan komputer atau laptop berdasarkan kode servis. Aplikasi ini juga menyediakan halaman administrasi bagi petugas untuk mengelola data servis dan memperbarui status pengerjaan secara terstruktur.

## Demo Aplikasi

- **Production:** https://tk25a1-kel6-servistrack-peach.vercel.app
- **GitHub Repository:** https://github.com/bimayogi69-beep/tk25a1-kel6-servistrack
- **Preview Branch:** `fitur-ui`

## Identitas Kelompok

**Kelompok 6 — Universitas Duta Bangsa Surakarta**

| NIM | Nama Anggota |
|---|---|
| 250104005 | Bimantara Yogie Pratama |
| 250104027 | Gusti Fardan |
| 250104010 | Yesi Mawardita |

## Teknologi yang Digunakan

- **Flutter:** Framework pengembangan antarmuka aplikasi.
- **Dart:** Bahasa pemrograman utama.
- **Supabase:** Database, autentikasi, dan pengelolaan data.
- **GoRouter:** Pengaturan navigasi dan routing aplikasi.
- **Vercel:** Platform deployment aplikasi web.
- **Git & GitHub:** Pengelolaan versi dan kolaborasi kode.

## Fitur Aplikasi

### 1. Halaman Pelanggan
- Menampilkan halaman utama ServisTrack.
- Pencarian status servis menggunakan kode servis.
- Menampilkan detail perangkat dan keluhan.
- Menampilkan perkiraan biaya servis.
- Menampilkan tahapan perkembangan pengerjaan.
- Melindungi privasi pelanggan dengan tidak menampilkan nama dan nomor telepon.

### 2. Halaman Administrator
- Login administrator menggunakan Supabase Authentication.
- Dashboard untuk melihat seluruh data servis.
- Menambahkan data servis baru.
- Mengedit informasi servis.
- Menghapus data servis.
- Memperbarui status pengerjaan servis.

### 3. Alur Status Servis

Status pengerjaan terdiri dari empat tahapan:

1. Diterima
2. Dikerjakan
3. Selesai
4. Diambil

### 4. Fitur Pendukung
- Tampilan dark mode.
- Navigasi menggunakan GoRouter.
- Halaman 404 untuk rute yang tidak ditemukan.
- Validasi akses administrator.
- Pengelolaan data menggunakan Supabase.

## Persiapan dan Konfigurasi Supabase

Sebelum menjalankan aplikasi, siapkan project Supabase dengan langkah berikut:

1. Buat project baru di Supabase.
2. Buka menu SQL Editor.
3. Jalankan seluruh perintah SQL yang terdapat pada file `supabase.sql`.
4. Buka menu Authentication → Users.
5. Buat akun administrator menggunakan email dan password.
6. Salin UUID pengguna administrator.
7. Jalankan perintah SQL berikut dengan mengganti UUID sesuai akun administrator:

```sql
INSERT INTO public.admin_users (user_id)
VALUES ('UUID-USER-ADMIN');
```

8. Buka Project Settings → API Keys.
9. Salin Project URL dan anon/public key untuk konfigurasi aplikasi.

**Catatan:** Jangan menggunakan atau memasukkan `service_role` key ke dalam aplikasi Flutter.

## Menjalankan Aplikasi Secara Lokal

### Persyaratan
- Flutter SDK.
- Dart SDK.
- Google Chrome.
- Git.

### Instalasi Dependensi

```bash
flutter pub get
```

### Menjalankan Aplikasi

Gunakan perintah berikut dan sesuaikan URL serta public key Supabase:

```powershell
flutter run -d chrome --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=SUPABASE_ANON_PUBLIC_KEY
```

## Pengujian Aplikasi

Pengujian dilakukan menggunakan Flutter Test.

Jalankan perintah:

```bash
flutter test
```

Pengujian digunakan untuk memeriksa fungsi aplikasi dan memastikan bagian yang diuji berjalan sesuai harapan.

## Build Aplikasi Web

Untuk membuat versi produksi Flutter Web, jalankan:

```bash
flutter build web --release --dart-define=SUPABASE_URL=https://PROJECT_ID.sup