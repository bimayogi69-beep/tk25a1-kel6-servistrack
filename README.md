# ServisTrack — Kelompok 6
Aplikasi pemantauan status servis komputer berbasis Flutter Web, Supabase, dan GoRouter.

## Anggota
- 250104005 — Bimantara Yogie Pratama
- 250104027 — Gusti Fardan
- 250104010 — Yesi Mawardita

## Fitur
- Beranda dan pencarian kode servis.
- Detail servis tanpa menampilkan nama/nomor HP pelanggan.
- Login admin melalui Supabase Auth.
- Dashboard, tambah, edit, dan hapus data servis.
- Perubahan status berurutan: diterima → dikerjakan → selesai → diambil.
- Tema dark mode dan halaman 404.

## Persiapan Supabase
1. Buat project di Supabase.
2. Buka SQL Editor dan jalankan seluruh isi `supabase.sql`.
3. Buka Authentication > Users, buat akun admin (email dan password).
4. Salin UUID user admin, lalu jalankan `INSERT INTO public.admin_users (user_id) VALUES ('UUID-USER-ADMIN');`.
5. Salin Project URL dan anon/public key dari Project Settings > API.

## Menjalankan lokal
Pastikan Flutter SDK dan Chrome tersedia.

```bash
flutter pub get
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUPABASE_ANON_PUBLIC_KEY
```

## Build web
```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUPABASE_ANON_PUBLIC_KEY
```
Hasil build berada di `build/web`.

## Deployment Vercel via GitHub
1. Push repository ke GitHub dengan nama `tk25a1-kel6-servistrack` dan visibility Public.
2. Hubungkan repository tersebut ke Vercel.
3. Untuk konfigurasi build, gunakan Flutter SDK yang tersedia pada build environment atau build Flutter Web di pipeline sebelum deployment.
4. Build command: `flutter build web --release --dart-define=SUPABASE_URL=$SUPABASE_URL --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY`.
5. Output Directory: `build/web`.
6. Tambahkan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` sebagai environment variables di Vercel. Pastikan perintah build meneruskan keduanya melalui `--dart-define`.
7. `vercel.json` mengarahkan seluruh route aplikasi ke `index.html` agar route GoRouter tidak 404 saat halaman di-refresh.

Catatan: Flutter SDK tidak otomatis tersedia pada semua build image Vercel. Gunakan build pipeline GitHub Actions yang memasang Flutter, lalu deploy folder `build/web` ke Vercel, atau gunakan build image yang telah dipastikan memiliki Flutter SDK.

## Struktur
- `lib/main.dart` — halaman, routing, autentikasi, dan CRUD.
- `supabase.sql` — enum, tabel, RLS, trigger status, dan data contoh.
- `vercel.json` — rewrite untuk Flutter Web SPA.

## Keamanan
- Jangan pernah memasukkan `service_role` key ke aplikasi Flutter.
- Gunakan hanya Supabase anon/public key di sisi klien.
- RLS membatasi insert/update/delete hanya untuk user yang terdaftar di `admin_users`.
- Tabel servis tidak menyimpan nama maupun nomor HP pelanggan.

## Pengembangan Fitur

Branch: fitur-ui

Pengembangan dan pengujian fitur ServisTrack
dilakukan melalui branch fitur-ui.