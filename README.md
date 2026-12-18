# Lembar – Aplikasi Mobile (Flutter, MVVM)

Aplikasi mobile toko buku fiksi **Lembar** untuk Capstone Metro Institute Season 2. Tampilan mengikuti desain Figma (Hi-Fi Mobile M01–M30 dan Design System).

## Prasyarat & Cara Menjalankan

1. Pasang Flutter SDK (Dart `^3.13.3`, sesuai `pubspec.yaml`).
2. Masuk ke folder `lembar-mobile`, lalu pasang dependensi:
   ```powershell
   flutter pub get
   ```
3. Periksa analisis statis dan jalankan unit test:
   ```powershell
   dart analyze lib test
   flutter test
   ```
4. Jalankan aplikasi:
   - **Android / Emulator / Perangkat Fisik:**
     ```powershell
     flutter run
     ```
   - **Web (Chrome):** jalankan pada port `5173` agar sesuai dengan konfigurasi CORS backend (`CLIENT_ORIGIN`):
     ```powershell
     flutter run -d chrome --web-port=5173
     ```

## Konfigurasi Koneksi Backend

Pengaturan API berada di `lib/core/api_config.dart`:

- **Mode default (Online / Backend Railway):**
  - `pakaiDataContoh = false`
  - `baseUrl = 'https://lembar-api-production.up.railway.app/api'`
  - `healthUrl = 'https://lembar-api-production.up.railway.app/health'`
- **Mode Backend Lokal:** ubah `baseUrl` menjadi:
  - Emulator Android: `http://10.0.2.2:3000/api`
  - HP fisik (satu WiFi): `http://<IP-LAPTOP>:3000/api`
- **Mode Data Contoh (Offline):** ubah `pakaiDataContoh = true` untuk memakai `MockApiClient` tanpa koneksi server.

### Akun Demo (khusus mode `pakaiDataContoh = true`)

| Peran | Email | Kata Sandi |
|---|---|---|
| Pengguna | `wann@gmail.com` | `pass1234` |

## Struktur Proyek (MVVM)

```text
lib/
  main.dart        titik masuk aplikasi & setup Provider
  core/            design token warna/tema, konfigurasi API, formatter, helper JSON & error
  models/          model data (User, Book, Genre, Cart, Order, Bonus, Pagination)
  services/        ApiClient (HttpApiClient & MockApiClient), SessionService, dan service per fitur
  viewmodels/      state & logika bisnis (ChangeNotifier): Auth, Book, BookDetail, Favorite, Cart, Order, Tab
  views/           halaman UI; views/widgets/ untuk komponen bersama
```

Alur data: **View** -> **ViewModel** -> **Service** -> **ApiClient**.

## Fitur Utama

- **Autentikasi & Mode Tamu:** Welcome, Daftar Akun Baru (minimal nama 2 karakter & kata sandi 8 karakter, otomatis role `user`), Masuk, Keluar, serta Mode Tamu (hanya lihat & cari buku). Akun `admin` ditolak masuk di mobile.
- **Beranda & Katalog:** Pencarian judul/penulis, filter genre, filter stok tersedia, urutan (**Harga Termurah**, **Harga Termahal**, **Judul A–Z**), infinite scroll, serta state loading/skeleton, kosong, dan error.
- **Detail Buku, Favorit, & Keranjang:** Simpan/hapus favorit, tambah ke keranjang, ubah jumlah, hapus item, dan pelacak bonus merchandise otomatis (hanya hadiah tier tertinggi yang berlaku: `>= 3` buku **Bookmark**, `>= 5` buku **Tote bag**).
- **Checkout Simulasi & Riwayat Pesanan:** Validasi stok sebelum checkout, ringkasan pesanan sukses, riwayat pesanan, dan detail pesanan.
- **Sampul Buku:** Menampilkan `cover_url` dari backend (`placehold.co/400x600` sesuai warna genre) dengan fallback sampul berwarna lokal bila gagal dimuat atau kosong.

## Font Open Sauce Sans (Opsional)

File font belum disertakan. Jika ingin mengaktifkan, tambahkan file `.ttf` ke `assets/fonts/` lalu daftarkan di `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: OpenSauceSans
      fonts:
        - asset: assets/fonts/OpenSauceSans-Regular.ttf
        - asset: assets/fonts/OpenSauceSans-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/OpenSauceSans-Bold.ttf
          weight: 700
```

Tanpa font ini aplikasi tetap berjalan menggunakan font bawaan sistem.

## Catatan Teknis

- Kontrak API mengikuti spesifikasi OpenAPI backend (`{success, message, data}` dengan field `snake_case` dan `pagination` di level atas).
- Header autentikasi menggunakan `Authorization: Bearer <token>` (`ApiConfig.pakaiAwalanBearer = true`).
- Filter "Hanya tampilkan buku stok tersedia" diterapkan di sisi aplikasi pada daftar buku yang dimuat.
- Halaman Edit Profil hanya mengubah nama (`PUT /api/auth/me`); email dan peran akun bersifat hanya-baca.
- Ikon aplikasi menggunakan Material Icons.
