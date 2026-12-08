# Lembar – Aplikasi Mobile (Flutter, MVVM)

Toko buku fiksi **Lembar** untuk Capstone Metro Institute Season 2. Tampilan mengikuti desain Figma (Hi-Fi Mobile M01–M30 dan Design System).

## Cara menjalankan
1. Pasang Flutter SDK (Dart >= 3.1).
2. Jalankan `flutter pub get`, lalu `flutter analyze` untuk memeriksa.
3. `flutter run`

Secara bawaan aplikasi memakai **data contoh (offline)**, jadi bisa dicoba tanpa backend.
Untuk memakai backend asli, buka `lib/core/api_config.dart`:
- `pakaiDataContoh = false`
<!-- - `baseUrl` = alamat API (emulator Android: `http://10.0.2.2:3000/api`) -->

### Akun demo (mode data contoh)
| Peran | Email | Kata sandi |
|---|---|---|
| Pengguna | nadia.putri@lembar.id | password123 |
| Admin (ditolak di mobile) | admin@lembar.id | password123 |

## Font Open Sauce Sans
Font tidak disertakan. Tambahkan file `.ttf` ke `assets/fonts/`, lalu di `pubspec.yaml`:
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
Tanpa font ini aplikasi tetap jalan memakai font bawaan.

## Struktur (MVVM)
```
lib/
  core/        warna & tema (design token), konfigurasi API, format, helper
  models/      data (User, Book, Cart, Order, Bonus, ...)
  services/    komunikasi API (ApiClient asli & contoh) + service per fitur
  viewmodels/  logika & state (ChangeNotifier): Auth, Book, BookDetail,
               Favorite, Cart, Order, Tab
  views/       layar; views/widgets/ = komponen bersama
```
Alur: **View** -> **ViewModel** -> **Service** -> **ApiClient**. View hanya menampilkan data & memanggil ViewModel.

## Fitur
Welcome, daftar, masuk, keluar, mode tamu (hanya lihat/cari), beranda + pelacak bonus, katalog (cari, filter genre, urutan, stok tersedia, skeleton/kosong/error, infinite scroll), detail buku (termasuk stok habis), favorit, keranjang (ubah jumlah, hapus), checkout simulasi + penanganan konflik stok, riwayat & detail pesanan, profil, info bonus. Admin ditolak di mobile.

Bonus merchandise (tertinggi saja): >= 3 buku Bookmark Eksklusif, >= 5 buku Canvas Tote Bag.

## Asumsi yang perlu dicek
- Format respons `{success, message, data}` dengan field snake_case; paginasi di level atas.
- Header `Authorization: Bearer <token>` (`pakaiAwalanBearer`).
- Filter genre satu pilihan; filter "hanya stok tersedia" dilakukan di sisi aplikasi.
- Tidak ada "Ubah Foto" / "Genre Favorit"; email di profil hanya-baca.
- "Pindah ke Keranjang" tidak menghapus favorit.
- Ikon memakai Material Icons (bukan Lucide).
- Kode belum pernah dikompilasi di lingkungan pembuatnya; kalau ada error saat `flutter analyze`, kirim pesannya agar diperbaiki.
