import 'dart:math';

import 'api_client.dart';

/// Back-End "pura-pura" di dalam aplikasi.
/// Bentuk JSON-nya sama dengan kontrak API di dokumen Sprint 2
/// (success, message, data, snake_case, kode status), sehingga saat
/// Back-End asli siap cukup ubah ApiConfig.pakaiDataContoh menjadi false.
///
/// Akun demo Pengguna -> email: nadia.putri@lembar.id | kata sandi: password123
/// Akun Admin (untuk uji penolakan di Mobile) -> admin@lembar.id | password123
/// Data hanya tersimpan selama aplikasi berjalan.
class MockApiClient extends ApiClient {
  // Saat MockApiClient dibuat, langsung isi data contoh awal (akun, genre, buku)
  MockApiClient() {
    _isiDataAwal();
  }

  // Penyimpanan sementara di memori selama aplikasi berjalan
  final List<Map<String, dynamic>> _users = [];
  final List<Map<String, dynamic>> _genres = [];
  final List<Map<String, dynamic>> _books = [];
  final List<Map<String, dynamic>> _orders = [];
  final Map<int, List<int>> _favorites = {}; // userId -> daftar bookId
  final Map<int, List<Map<String, dynamic>>> _carts = {}; // userId -> baris keranjang
  // Daftar aturan bonus merchandise berdasarkan jumlah minimum buku yang dibeli
  final List<Map<String, dynamic>> _merchRules = [
    {'id': 1, 'min_quantity': 3, 'merch_name': 'Bookmark', 'stock': 100},
    {'id': 2, 'min_quantity': 5, 'merch_name': 'Tote bag', 'stock': 100},
  ];
  // Penghitung ID otomatis untuk user baru, item keranjang baru, dan pesanan baru
  int _nextUserId = 3;
  int _nextCartId = 1;
  int _nextOrderId = 1;

  // Warna latar sampul placeholder untuk masing-masing genre buku
  static const Map<String, String> _genreCoverColors = {
    'Romance': '7A1C32',
    'Fantasy': '5B2A86',
    'Mystery': '1F3A5F',
    'Thriller': '2C2A4A',
    'Action': '9A3412',
    'Horror': '221518',
    'Slice of Life': '1F5A44',
    'Comedy': 'CC8A14',
    'Science Fiction': '174B63',
  };

  // Membuat URL gambar sampul buku contoh memakai layanan placehold.co
  static String _generateCoverUrl(String title, String genre) {
    final bg = _genreCoverColors[genre] ?? '7A1C32';
    final text = Uri.encodeComponent(title.trim()).replaceAll('%20', '+');
    return 'https://placehold.co/400x600/$bg/FFFFFF.png?text=$text';
  }

  // ---------------------------------------------------------------- data awal
  // Mengisi data contoh akun demo, genre, dan daftar buku awal
  void _isiDataAwal() {
    // Tambahkan akun demo pengguna biasa dan akun demo admin
    _users.add({
      'id': 1,
      'name': 'Nadia Putri',
      'email': 'nadia.putri@lembar.id',
      'password': 'password123',
      'role': 'user',
    });
    _users.add({
      'id': 2,
      'name': 'Admin Lembar',
      'email': 'admin@lembar.id',
      'password': 'password123',
      'role': 'admin',
    });

    // Daftar nama genre yang akan dimasukkan ke penyimpanan sementara
    const namaGenre = [
      'Romance',
      'Fantasy',
      'Mystery',
      'Thriller',
      'Action',
      'Horror',
      'Slice of Life',
      'Comedy',
      'Science Fiction',
    ];
    for (var i = 0; i < namaGenre.length; i++) {
      _genres.add({'id': i + 1, 'name': namaGenre[i]});
    }

    // Data demo diselaraskan dengan seed backend & database, lengkap dengan
    // cover_url placehold.co 400x600 dan nama field persis mengikuti backend.
    // Urutan: [title, author, genre_id, category, price, stock, synopsis]
    final data = <List<dynamic>>[
      ['Senja di Peron Tujuh', 'Nara Wijaya', 1, 'novel', 78000, 12,
        'Dua penumpang rutin bertemu saat senja dan perlahan saling mengenal.'],
      ['Peta untuk Langit Kedua', 'Raka Anindya', 2, 'novel', 92000, 8,
        'Seorang pembuat peta menemukan negeri yang hanya muncul dalam mimpi.'],
      ['Surat dari Rumah Kaca', 'Mira Pradipta', 3, 'novel', 85000, 10,
        'Surat tanpa nama membawa seorang penjaga rumah kaca pada rahasia lama.'],
      ['Jam yang Berhenti Pukul Tiga', 'Dimas Aruna', 4, 'novel', 89000, 7,
        'Sebuah jam rusak menjadi petunjuk dalam rangkaian kejadian ganjil.'],
      ['Penjaga Mercusuar Utara', 'Sena Mahardika', 5, 'novel', 97000, 9,
        'Penjaga mercusuar berusaha menyelamatkan kota pesisir dari ancaman.'],
      ['Lorong Tanpa Jendela', 'Alya Paramita', 6, 'novel', 81000, 6,
        'Renovasi sebuah gedung tua membuka lorong yang tidak ada di denah.'],
      ['Kedai Roti Hari Minggu', 'Tara Kusuma', 7, 'novel', 72000, 14,
        'Kisah hangat para pelanggan yang singgah di kedai roti kecil.'],
      ['Klub Detektif Kucing', 'Bima Satya', 8, 'komik', 68000, 16,
        'Sekelompok tetangga membentuk klub penyelidikan yang selalu kacau.'],
      ['Hutan yang Mengingat Nama', 'Laras Wening', 2, 'novel', 94000, 5,
        'Dua saudara mencari jalan pulang di hutan yang menyimpan ingatan.'],
      ['Toko Musik Tengah Malam', 'Reno Baskara', 3, 'novel', 88000, 11,
        'Piringan hitam langka mengungkap jejak pemilik toko sebelumnya.'],
      ['Operasi Pulau Kecil', 'Niko Prasetya', 5, 'komik', 90000, 10,
        'Tim penyelamat berpacu dengan waktu di pulau terpencil.'],
      ['Rumah di Ujung Gang', 'Sari Laksmi', 6, 'novel', 76000, 8,
        'Penghuni baru mendengar suara langkah dari rumah yang kosong.'],
      ['Kopi, Hujan, dan Kita', 'Intan Pertiwi', 1, 'novel', 83000, 13,
        'Dua sahabat lama bertemu kembali di sebuah kedai saat musim hujan.'],
      ['Robot Penjaga Kebun', 'Galih Pramana', 9, 'komik', 99000, 7,
        'Robot perawat tanaman belajar memahami arti merawat kehidupan.'],
      ['Festival Layang-Layang', 'Dewi Anggara', 7, 'komik', 70000, 18,
        'Persiapan festival menyatukan warga dari berbagai generasi.'],
      ['Pencuri Bayangan', 'Arman Satria', 4, 'novel', 86000, 6,
        'Seorang fotografer menemukan bayangan asing di setiap hasil fotonya.'],
      ['Akademi Penyihir Pemula', 'Tio Mahesa', 2, 'komik', 96000, 9,
        'Murid baru belajar sihir sambil menghadapi ujian yang tak terduga.'],
      ['Misi: Menyelamatkan Bekal', 'Citra Nirmala', 8, 'komik', 65000, 15,
        'Tiga teman menjalankan misi besar untuk menemukan kotak makan hilang.'],
      ['Bintang di Atas Kota', 'Rafi Kurnia', 9, 'novel', 91000, 8,
        'Sinyal dari observatorium kecil mengubah kehidupan seorang teknisi.'],
      ['Kamar Nomor Delapan', 'Nadia Putri', 3, 'novel', 84000, 7,
        'Penginapan keluarga menyimpan daftar tamu dengan satu nama yang sama.'],
    ];

    // Ubah setiap baris data mentah di atas menjadi map buku lengkap
    for (var i = 0; i < data.length; i++) {
      final d = data[i];
      // Cari nama genre sesuai genre_id buku
      final genre = _genres.firstWhere((g) => g['id'] == d[2]);
      final genreName = genre['name'] as String;
      // Buat tanggal dibuat berurutan agar urutan "terbaru" terlihat jelas
      final timestamp =
          DateTime.utc(2026, 11, 1).add(Duration(days: i)).toIso8601String();
      _books.add({
        'id': i + 1,
        'title': d[0],
        'author': d[1],
        'category': d[3],
        'genre_id': d[2],
        'genre': genreName,
        'synopsis': d[6],
        'price': d[4],
        'stock': d[5],
        'cover_url': _generateCoverUrl(d[0] as String, genreName),
        'created_at': timestamp,
        'updated_at': timestamp,
      });
    }
  }

  // ------------------------------------------------------------------ pintu masuk
  // Meneruskan permintaan GET, POST, PUT, PATCH, DELETE ke fungsi _tangani
  @override
  Future<ApiResponse> get(String path, {Map<String, String>? query}) =>
      _tangani('GET', path, query: query);

  @override
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body}) =>
      _tangani('POST', path, body: body);

  @override
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body}) =>
      _tangani('PUT', path, body: body);

  @override
  Future<ApiResponse> patch(String path, {Map<String, dynamic>? body}) =>
      _tangani('PATCH', path, body: body);

  @override
  Future<ApiResponse> delete(String path) => _tangani('DELETE', path);

  // Mock selalu menganggap server lokal dalam keadaan sehat
  @override
  Future<bool> cekKesehatan() async => true;

  // Mengarahkan setiap path endpoint palsu ke fungsi penangan yang sesuai
  Future<ApiResponse> _tangani(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350)); // meniru jaringan

    // Pecah path URL menjadi bagian-bagian, misalnya '/books/1' -> ['books', '1']
    final seg = path.split('/').where((s) => s.isNotEmpty).toList();
    final b = body ?? <String, dynamic>{};
    final id = seg.length > 1 ? int.tryParse(seg[1]) : null;

    // Arahkan berdasarkan segmen pertama path
    switch (seg.first) {
      case 'auth':
        return _auth(method, seg, b);
      case 'books':
        if (method == 'GET' && seg.length == 1) return _daftarBuku(query ?? {});
        if (method == 'GET' && id != null) return _detailBuku(id);
        break;
      case 'genres':
        if (method == 'GET') return _ok(_genres);
        break;
      case 'favorites':
        return _favorit(method, seg, b);
      case 'cart':
        return _keranjang(method, seg, b);
      case 'merch-rules':
        if (method == 'GET') return _ok(_merchRules);
        break;
      case 'checkout':
        if (method == 'POST') return _checkout();
        break;
      case 'orders':
        return _pesanan(method, seg, query ?? {});
    }
    // Jika rute tidak cocok dengan endpoint mana pun, lempar error 404
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }

  // ------------------------------------------------------------------ pembantu
  // Membungkus data menjadi format respons API standar yang sukses
  ApiResponse _ok(dynamic data,
      {String message = 'Berhasil', Map<String, dynamic> tambahan = const {}}) {
    return ApiResponse.fromJson({
      'success': true,
      'message': message,
      'data': data,
      ...tambahan,
    });
  }

  /// Mengambil id pengguna dari token. Token palsu bentuknya "mock-token-<id>".
  int _userId() {
    final t = token;
    // Pastikan format token valid dan ID pengguna masih terdaftar
    if (t != null && t.startsWith('mock-token-')) {
      final id = int.tryParse(t.substring('mock-token-'.length));
      if (id != null && _users.any((u) => u['id'] == id)) return id;
    }
    // Jika tidak ada token atau token tidak valid, lempar error 401
    throw ApiException('Silakan login terlebih dahulu.', statusCode: 401);
  }

  // Mengembalikan data pengguna tanpa menyertakan password
  Map<String, dynamic> _userPublik(Map<String, dynamic> u) => {
        'id': u['id'],
        'name': u['name'],
        'email': u['email'],
        'role': u['role'],
      };

  // Mencari data buku berdasarkan ID; jika tidak ditemukan, lempar error 404
  Map<String, dynamic> _cariBuku(int id) {
    return _books.firstWhere(
      (b) => b['id'] == id,
      orElse: () => throw ApiException('Buku tidak ditemukan.', statusCode: 404),
    );
  }

  // ------------------------------------------------------------------ auth
  // Menangani seluruh endpoint autentikasi (/auth/register, login, logout, me)
  ApiResponse _auth(String method, List<String> seg, Map<String, dynamic> b) {
    final aksi = seg.length > 1 ? seg[1] : '';

    // Proses pendaftaran akun baru
    if (method == 'POST' && aksi == 'register') {
      final name = (b['name'] ?? '').toString().trim();
      final email = (b['email'] ?? '').toString().trim().toLowerCase();
      final password = (b['password'] ?? '').toString();
      // Kumpulkan error validasi input dari pengguna
      final errors = <Map<String, String>>[];
      if (name.isEmpty) errors.add({'field': 'name', 'message': 'Nama wajib diisi'});
      if (!email.contains('@')) {
        errors.add({'field': 'email', 'message': 'Format email tidak valid'});
      }
      if (password.length < 8) {
        errors.add({'field': 'password', 'message': 'Kata sandi minimal 8 karakter'});
      }
      // Jika ada input yang tidak valid, kembalikan status 422
      if (errors.isNotEmpty) {
        throw ApiException('Validasi gagal.',
            statusCode: 422,
            fieldErrors: ApiException.bacaErrors(errors));
      }
      // Tolak pendaftaran jika email sudah dipakai user lain
      if (_users.any((u) => u['email'] == email)) {
        throw ApiException('Email sudah terdaftar.', statusCode: 409);
      }
      // Simpan pengguna baru dengan role selalu 'user'
      final user = {
        'id': _nextUserId++,
        'name': name,
        'email': email,
        'password': password,
        'role': 'user', // field role dari klien tidak pernah dipakai
      };
      _users.add(user);
      return _ok(_userPublik(user), message: 'Registrasi berhasil');
    }

    // Proses login pengguna
    if (method == 'POST' && aksi == 'login') {
      final email = (b['email'] ?? '').toString().trim().toLowerCase();
      final password = (b['password'] ?? '').toString();
      // Cocokkan email dan kata sandi pada daftar user
      final cocok = _users
          .where((u) => u['email'] == email && u['password'] == password);
      if (cocok.isEmpty) {
        throw ApiException('Email atau kata sandi salah.', statusCode: 401);
      }
      final user = cocok.first;
      // Buat token palsu dan kirimkan bersama info user
      return _ok({
        'token': 'mock-token-${user['id']}',
        'role': user['role'],
        'user': _userPublik(user),
      }, message: 'Login berhasil');
    }

    // Proses logout (cukup pastikan token valid lalu kembalikan sukses)
    if (method == 'POST' && aksi == 'logout') {
      _userId();
      return _ok(null, message: 'Logout berhasil');
    }

    // Ambil atau ubah profil pengguna yang sedang login (/auth/me)
    if (aksi == 'me') {
      final user = _users.firstWhere((u) => u['id'] == _userId());
      if (method == 'GET') return _ok(_userPublik(user));
      if (method == 'PUT') {
        final name = (b['name'] ?? '').toString().trim();
        // Validasi nama tidak boleh kosong
        if (name.isEmpty) {
          throw ApiException('Validasi gagal.',
              statusCode: 422,
              fieldErrors: {'name': 'Nama wajib diisi'});
        }
        user['name'] = name;
        return _ok(_userPublik(user), message: 'Profil diperbarui');
      }
    }
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }

  // ------------------------------------------------------------------ buku
  // Menangani pencarian, filter genre, pengurutan, dan pembagian halaman buku
  ApiResponse _daftarBuku(Map<String, String> q) {
    // Baca parameter query dari klien
    final kata = (q['q'] ?? '').toLowerCase().trim();
    final genre = int.tryParse(q['genre'] ?? '');
    final sort = q['sort'] ?? 'newest';
    final page = max(1, int.tryParse(q['page'] ?? '') ?? 1);
    final limit = min(50, max(1, int.tryParse(q['limit'] ?? '') ?? 10));

    // Saring daftar buku berdasarkan genre dan kata kunci judul/penulis
    final hasil = _books.where((b) {
      if (genre != null && b['genre_id'] != genre) return false;
      if (kata.isEmpty) return true;
      return b['title'].toString().toLowerCase().contains(kata) ||
          b['author'].toString().toLowerCase().contains(kata);
    }).toList();

    // Fungsi pembanding tanggal pembuatan buku
    int bandingTanggal(a, b) =>
        a['created_at'].toString().compareTo(b['created_at'].toString());

    // Urutkan hasil sesuai pilihan sort
    switch (sort) {
      case 'oldest':
        hasil.sort(bandingTanggal);
        break;
      case 'price_asc':
        hasil.sort((a, b) => (a['price'] as int).compareTo(b['price'] as int));
        break;
      case 'price_desc':
        hasil.sort((a, b) => (b['price'] as int).compareTo(a['price'] as int));
        break;
      case 'title_asc':
        hasil.sort((a, b) => a['title'].toString().compareTo(b['title'].toString()));
        break;
      default: // newest
        hasil.sort((a, b) => bandingTanggal(b, a));
    }

    // Potong daftar buku sesuai halaman (page) dan batas per halaman (limit)
    final total = hasil.length;
    final totalPage = max(1, (total / limit).ceil());
    final awal = (page - 1) * limit;
    final potong = awal >= total
        ? <Map<String, dynamic>>[]
        : hasil.sublist(awal, min(awal + limit, total));

    // Kembalikan buku untuk halaman ini beserta informasi pagination
    return _ok(potong, tambahan: {
      'pagination': {
        'page': page,
        'limit': limit,
        'total': total,
        'total_page': totalPage,
      },
    });
  }

  // Mengambil detail satu buku berdasarkan ID
  ApiResponse _detailBuku(int id) => _ok(_cariBuku(id));

  // ------------------------------------------------------------------ favorit
  // Menangani daftar buku favorit per pengguna (GET, POST, DELETE)
  ApiResponse _favorit(String method, List<String> seg, Map<String, dynamic> b) {
    final uid = _userId();
    // Ambil daftar bookId favorit milik user ini (buat list kosong jika belum ada)
    final daftar = _favorites.putIfAbsent(uid, () => []);

    // Ambil semua buku favorit beserta detail bukunya
    if (method == 'GET') {
      return _ok(daftar
          .map((bookId) => {'book_id': bookId, 'book': _cariBuku(bookId)})
          .toList());
    }
    // Tambahkan buku ke daftar favorit
    if (method == 'POST') {
      final bookId = int.tryParse((b['book_id'] ?? '').toString());
      if (bookId == null) {
        throw ApiException('Validasi gagal.',
            statusCode: 422, fieldErrors: {'book_id': 'book_id wajib diisi'});
      }
      // Pastikan buku memang ada
      _cariBuku(bookId);
      // Jika sudah ada di favorit, kembalikan status konflik 409
      if (daftar.contains(bookId)) {
        throw ApiException('Buku sudah ada di favorit.', statusCode: 409);
      }
      daftar.add(bookId);
      return _ok({'book_id': bookId}, message: 'Ditambahkan ke favorit');
    }
    // Hapus buku dari daftar favorit
    if (method == 'DELETE' && seg.length > 1) {
      daftar.remove(int.tryParse(seg[1]));
      return _ok(null, message: 'Dihapus dari favorit');
    }
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }

  // ------------------------------------------------------------------ keranjang
  // Menentukan bonus merchandise tertinggi yang berhak didapat dari totalQty
  Map<String, dynamic>? _merchUntuk(int totalQty) {
    Map<String, dynamic>? terpilih;
    for (final r in _merchRules) {
      if (totalQty >= (r['min_quantity'] as int)) {
        if (terpilih == null ||
            (r['min_quantity'] as int) > (terpilih['min_quantity'] as int)) {
          terpilih = r; // hanya hadiah tertinggi yang berlaku
        }
      }
    }
    return terpilih == null
        ? null
        : {
            'id': terpilih['id'],
            'min_quantity': terpilih['min_quantity'],
            'merch_name': terpilih['merch_name'],
          };
  }

  // Menyusun respons isi keranjang lengkap dengan detail buku, total harga, dan bonus
  Map<String, dynamic> _bentukKeranjang(int uid) {
    final baris = _carts[uid] ?? [];
    var totalQty = 0;
    var totalHarga = 0;
    final items = <Map<String, dynamic>>[];
    // Hitung total jumlah buku dan total harga seluruh item di keranjang
    for (final it in baris) {
      final buku = _cariBuku(it['book_id'] as int);
      final qty = it['quantity'] as int;
      totalQty += qty;
      totalHarga += (buku['price'] as int) * qty;
      items.add({
        'item_id': it['id'],
        'book_id': it['book_id'],
        'quantity': qty,
        'title': buku['title'],
        'author': buku['author'],
        'category': buku['category'],
        'genre_id': buku['genre_id'],
        'genre': buku['genre'],
        'price': '${buku['price']}.00',
        'stock': buku['stock'],
        'cover_url': buku['cover_url'],
      });
    }
    return {
      'items': items,
      'total_quantity': totalQty,
      'total_price': '$totalHarga.00',
      'merchandise': _merchUntuk(totalQty),
    };
  }

  // Menangani aksi keranjang: lihat, tambah, ubah jumlah, dan hapus item
  ApiResponse _keranjang(String method, List<String> seg, Map<String, dynamic> b) {
    final uid = _userId();
    final baris = _carts.putIfAbsent(uid, () => []);

    // Lihat isi keranjang
    if (method == 'GET') return _ok(_bentukKeranjang(uid));

    // Tambah buku ke keranjang
    if (method == 'POST') {
      final bookId = int.tryParse((b['book_id'] ?? '').toString());
      final qty = int.tryParse((b['quantity'] ?? '1').toString()) ?? 1;
      if (bookId == null || qty < 1) {
        throw ApiException('Validasi gagal.',
            statusCode: 422,
            fieldErrors: {'quantity': 'Jumlah minimal 1'});
      }
      final buku = _cariBuku(bookId);
      // Cek apakah buku ini sudah ada di keranjang user
      final ada = baris.where((r) => r['book_id'] == bookId);
      final jumlahBaru = (ada.isEmpty ? 0 : ada.first['quantity'] as int) + qty;
      // Pastikan jumlah total tidak melebihi stok buku
      if (jumlahBaru > (buku['stock'] as int)) {
        throw ApiException('Jumlah melebihi stok (${buku['stock']}).',
            statusCode: 409);
      }
      if (ada.isEmpty) {
        baris.add({'id': _nextCartId++, 'book_id': bookId, 'quantity': qty});
      } else {
        ada.first['quantity'] = jumlahBaru;
      }
      return _ok(_bentukKeranjang(uid),
          message: 'Ditambahkan ke keranjang');
    }

    // Untuk PATCH dan DELETE, cari item keranjang berdasarkan itemId di URL
    final itemId = seg.length > 1 ? int.tryParse(seg[1]) : null;
    final cocok = baris.where((r) => r['id'] == itemId);
    if (cocok.isEmpty) {
      throw ApiException('Item keranjang tidak ditemukan.', statusCode: 404);
    }

    // Ubah jumlah pembelian item tertentu
    if (method == 'PATCH') {
      final qty = int.tryParse((b['quantity'] ?? '').toString()) ?? 0;
      final buku = _cariBuku(cocok.first['book_id'] as int);
      if (qty < 1) {
        throw ApiException('Validasi gagal.',
            statusCode: 422, fieldErrors: {'quantity': 'Jumlah minimal 1'});
      }
      if (qty > (buku['stock'] as int)) {
        throw ApiException('Jumlah melebihi stok (${buku['stock']}).',
            statusCode: 409);
      }
      cocok.first['quantity'] = qty;
      return _ok(_bentukKeranjang(uid), message: 'Jumlah diperbarui');
    }
    // Hapus item tertentu dari keranjang
    if (method == 'DELETE') {
      baris.removeWhere((r) => r['id'] == itemId);
      return _ok(_bentukKeranjang(uid), message: 'Item dihapus');
    }
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }

  // ------------------------------------------------------------------ checkout & pesanan
  // Memproses checkout keranjang pengguna menjadi pesanan baru
  ApiResponse _checkout() {
    final uid = _userId();
    final baris = _carts[uid] ?? [];
    // Tolak checkout jika keranjang kosong
    if (baris.isEmpty) {
      throw ApiException('Keranjang masih kosong.', statusCode: 400);
    }

    // 1) cek stok semua item dulu (kalau ada yang kurang, tidak ada yang berubah)
    for (final r in baris) {
      final buku = _cariBuku(r['book_id'] as int);
      if ((r['quantity'] as int) > (buku['stock'] as int)) {
        throw ApiException('Stok "${buku['title']}" tidak cukup.',
            statusCode: 409);
      }
    }

    // 2) simpan pesanan (judul & harga disalin), kurangi stok
    var totalQty = 0;
    var totalHarga = 0;
    final items = <Map<String, dynamic>>[];
    for (final r in baris) {
      final buku = _cariBuku(r['book_id'] as int);
      final qty = r['quantity'] as int;
      totalQty += qty;
      totalHarga += (buku['price'] as int) * qty;
      items.add({
        'book_id': buku['id'],
        'book_title': buku['title'],
        'price': '${buku['price']}.00',
        'quantity': qty,
      });
      // Kurangi stok buku di penyimpanan sementara
      buku['stock'] = (buku['stock'] as int) - qty;
    }
    // Hitung bonus merchandise yang didapat dari total jumlah buku
    final merch = _merchUntuk(totalQty);
    final pesanan = {
      'id': _nextOrderId++,
      'user_id': uid,
      'total_price': '$totalHarga.00',
      'total_quantity': totalQty,
      'merch_name': merch?['merch_name'],
      'created_at': DateTime.now().toIso8601String(),
      'items': items,
    };
    _orders.add(pesanan);

    // 3) kosongkan keranjang
    _carts[uid] = [];
    return _ok(pesanan, message: 'Pesanan berhasil dibuat');
  }

  // Mengambil riwayat daftar pesanan atau detail satu pesanan milik pengguna
  ApiResponse _pesanan(String method, List<String> seg, Map<String, String> q) {
    final uid = _userId();
    // Ambil pesanan milik user saat ini lalu urutkan dari yang paling baru
    final milikku = _orders.where((o) => o['user_id'] == uid).toList();
    milikku.sort((a, b) => (b['id'] as int).compareTo(a['id'] as int));

    // Kembalikan seluruh riwayat pesanan
    if (method == 'GET' && seg.length == 1) return _ok(milikku);
    // Kembalikan detail satu pesanan berdasarkan ID
    if (method == 'GET' && seg.length > 1) {
      final id = int.tryParse(seg[1]);
      final cocok = milikku.where((o) => o['id'] == id);
      if (cocok.isEmpty) {
        throw ApiException('Pesanan tidak ditemukan.', statusCode: 404);
      }
      return _ok(cocok.first);
    }
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }
}
