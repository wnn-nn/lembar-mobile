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
  MockApiClient() {
    _isiDataAwal();
  }

  final List<Map<String, dynamic>> _users = [];
  final List<Map<String, dynamic>> _genres = [];
  final List<Map<String, dynamic>> _books = [];
  final List<Map<String, dynamic>> _orders = [];
  final Map<int, List<int>> _favorites = {}; // userId -> daftar bookId
  final Map<int, List<Map<String, dynamic>>> _carts = {}; // userId -> baris keranjang
  final List<Map<String, dynamic>> _merchRules = [
    {'id': 1, 'min_quantity': 3, 'merch_name': 'Bookmark Eksklusif Lembar'},
    {'id': 2, 'min_quantity': 5, 'merch_name': 'Canvas Tote Bag Lembar'},
  ];
  int _nextUserId = 3;
  int _nextCartId = 1;
  int _nextOrderId = 1;

  // ---------------------------------------------------------------- data awal
  void _isiDataAwal() {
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

    const namaGenre = [
      'Fiksi Sejarah', 'Fantasi', 'Romansa', 'Misteri',
      'Sci-Fi', 'Sastra Fiksi', 'Drama',
    ];
    for (var i = 0; i < namaGenre.length; i++) {
      _genres.add({'id': i + 1, 'name': namaGenre[i]});
    }

    // Data demo mengikuti contoh di desain Figma. Cover dikosongkan,
    // aplikasi membuat cover placeholder sendiri (tanpa gambar berhak cipta).
    // Urutan: [judul, penulis, genre_id, kategori, harga, stok, sinopsis]
    final data = <List<dynamic>>[
      ['Laut Bercerita', 'Leila S. Chudori', 1, 'Novel', 95000, 14,
        'Jakarta, Maret 1998. Di sebuah tempat gelap, Biru Laut dan kawan-kawannya menghadapi ketidakpastian. Sementara di rumah, keluarga terus menyiapkan harapan di meja makan setiap Minggu sore.'],
      ['Serial Bumi', 'Tere Liye', 2, 'Novel', 89000, 8,
        'Petualangan seorang remaja yang menemukan bahwa ada dunia lain yang berdampingan dengan dunia yang ia kenal.'],
      ['Serial Bulan', 'Tere Liye', 2, 'Novel', 94000, 10,
        'Perjalanan lanjutan melintasi dunia paralel, penuh persahabatan dan rahasia yang perlahan terungkap.'],
      ['Cantik Itu Luka', 'Eka Kurniawan', 6, 'Novel', 115000, 6,
        'Kisah keluarga lintas generasi yang dibungkus sejarah, mitos, dan nasib yang saling bertaut.'],
      ['Hujan', 'Tere Liye', 5, 'Novel', 92000, 2,
        'Di masa depan yang berubah oleh bencana, dua orang muda belajar tentang kehilangan dan melupakan.'],
      ['Pulang', 'Tere Liye', 7, 'Novel', 99000, 0,
        'Perjalanan seorang pemuda dengan masa lalu yang kelam untuk menemukan arti rumah.'],
      ['Senja di Kota Tua', 'Alya Pramesti', 3, 'Novel', 68000, 12,
        'Dua orang asing bertemu di sebuah toko buku tua dan menemukan surat yang mengubah hidup mereka.'],
      ['Jejak di Rumah Biru', 'Nadira Lestari', 4, 'Novel', 75000, 15,
        'Setiap malam ada satu benda hilang dari rumah biru. Seorang detektif muda mulai menyelidiki.'],
      ['Kerajaan di Balik Kabut', 'Raka Wirandi', 2, 'Novel', 89000, 9,
        'Seorang penjaga perpustakaan menemukan peta menuju kerajaan yang hilang ditelan kabut.'],
      ['Surat untuk Hujan', 'Alya Pramesti', 3, 'Novel', 72000, 10,
        'Setiap hujan turun, ia menulis satu surat yang tidak pernah dikirim.'],
      ['Secangkir Pagi', 'Dewi Anggraini', 7, 'Novel', 64000, 18,
        'Kisah hangat tentang pemilik kedai kecil dan para pelanggan yang datang membawa cerita.'],
      ['Teka-Teki Perpustakaan', 'Nadira Lestari', 4, 'Novel', 77000, 13,
        'Buku-buku di perpustakaan kota menyimpan kode yang menuntun ke satu harta karun.'],
      ['Penjaga Gerbang Langit', 'Raka Wirandi', 2, 'Komik', 59000, 14,
        'Tiga sahabat ditugaskan menjaga gerbang antara dunia manusia dan dunia awan.'],
      ['Rumah di Ujung Dermaga', 'Dewi Anggraini', 6, 'Novel', 66000, 16,
        'Seorang nelayan tua, cucunya, dan musim yang berganti di sebuah dermaga kecil.'],
      ['Bayangan yang Mengikuti', 'Satria Nugraha', 4, 'Novel', 84000, 6,
        'Bayangannya mulai bergerak sendiri. Hanya ia yang menyadarinya.'],
    ];

    for (var i = 0; i < data.length; i++) {
      final d = data[i];
      final genre = _genres.firstWhere((g) => g['id'] == d[2]);
      _books.add({
        'id': i + 1,
        'title': d[0],
        'author': d[1],
        'genre_id': d[2],
        'genre': genre['name'],
        'category': d[3],
        'price': d[4],
        'stock': d[5],
        'synopsis': d[6],
        'cover_url': null,
        'created_at':
            DateTime(2026, 11, 1).add(Duration(days: i)).toIso8601String(),
      });
    }
  }

  // ------------------------------------------------------------------ pintu masuk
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

  Future<ApiResponse> _tangani(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350)); // meniru jaringan

    final seg = path.split('/').where((s) => s.isNotEmpty).toList();
    final b = body ?? <String, dynamic>{};
    final id = seg.length > 1 ? int.tryParse(seg[1]) : null;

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
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }

  // ------------------------------------------------------------------ pembantu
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
    if (t != null && t.startsWith('mock-token-')) {
      final id = int.tryParse(t.substring('mock-token-'.length));
      if (id != null && _users.any((u) => u['id'] == id)) return id;
    }
    throw ApiException('Silakan login terlebih dahulu.', statusCode: 401);
  }

  Map<String, dynamic> _userPublik(Map<String, dynamic> u) => {
        'id': u['id'],
        'name': u['name'],
        'email': u['email'],
        'role': u['role'],
      };

  Map<String, dynamic> _cariBuku(int id) {
    return _books.firstWhere(
      (b) => b['id'] == id,
      orElse: () => throw ApiException('Buku tidak ditemukan.', statusCode: 404),
    );
  }

  // ------------------------------------------------------------------ auth
  ApiResponse _auth(String method, List<String> seg, Map<String, dynamic> b) {
    final aksi = seg.length > 1 ? seg[1] : '';

    if (method == 'POST' && aksi == 'register') {
      final name = (b['name'] ?? '').toString().trim();
      final email = (b['email'] ?? '').toString().trim().toLowerCase();
      final password = (b['password'] ?? '').toString();
      final errors = <Map<String, String>>[];
      if (name.isEmpty) errors.add({'field': 'name', 'message': 'Nama wajib diisi'});
      if (!email.contains('@')) {
        errors.add({'field': 'email', 'message': 'Format email tidak valid'});
      }
      if (password.length < 6) {
        errors.add({'field': 'password', 'message': 'Kata sandi minimal 6 karakter'});
      }
      if (errors.isNotEmpty) {
        throw ApiException('Validasi gagal.',
            statusCode: 422,
            fieldErrors: ApiException.bacaErrors(errors));
      }
      if (_users.any((u) => u['email'] == email)) {
        throw ApiException('Email sudah terdaftar.', statusCode: 409);
      }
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

    if (method == 'POST' && aksi == 'login') {
      final email = (b['email'] ?? '').toString().trim().toLowerCase();
      final password = (b['password'] ?? '').toString();
      final cocok = _users
          .where((u) => u['email'] == email && u['password'] == password);
      if (cocok.isEmpty) {
        throw ApiException('Email atau kata sandi salah.', statusCode: 401);
      }
      final user = cocok.first;
      return _ok({
        'token': 'mock-token-${user['id']}',
        'role': user['role'],
        'user': _userPublik(user),
      }, message: 'Login berhasil');
    }

    if (method == 'POST' && aksi == 'logout') {
      _userId();
      return _ok(null, message: 'Logout berhasil');
    }

    if (aksi == 'me') {
      final user = _users.firstWhere((u) => u['id'] == _userId());
      if (method == 'GET') return _ok(_userPublik(user));
      if (method == 'PUT') {
        final name = (b['name'] ?? '').toString().trim();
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
  ApiResponse _daftarBuku(Map<String, String> q) {
    final kata = (q['q'] ?? '').toLowerCase().trim();
    final genre = int.tryParse(q['genre'] ?? '');
    final sort = q['sort'] ?? 'newest';
    final page = max(1, int.tryParse(q['page'] ?? '') ?? 1);
    final limit = min(50, max(1, int.tryParse(q['limit'] ?? '') ?? 10));

    final hasil = _books.where((b) {
      if (genre != null && b['genre_id'] != genre) return false;
      if (kata.isEmpty) return true;
      return b['title'].toString().toLowerCase().contains(kata) ||
          b['author'].toString().toLowerCase().contains(kata);
    }).toList();

    int bandingTanggal(a, b) =>
        a['created_at'].toString().compareTo(b['created_at'].toString());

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

    final total = hasil.length;
    final totalPage = max(1, (total / limit).ceil());
    final awal = (page - 1) * limit;
    final potong = awal >= total
        ? <Map<String, dynamic>>[]
        : hasil.sublist(awal, min(awal + limit, total));

    return _ok(potong, tambahan: {
      'pagination': {
        'page': page,
        'limit': limit,
        'total': total,
        'total_page': totalPage,
      },
    });
  }

  ApiResponse _detailBuku(int id) => _ok(_cariBuku(id));

  // ------------------------------------------------------------------ favorit
  ApiResponse _favorit(String method, List<String> seg, Map<String, dynamic> b) {
    final uid = _userId();
    final daftar = _favorites.putIfAbsent(uid, () => []);

    if (method == 'GET') {
      return _ok(daftar
          .map((bookId) => {'book_id': bookId, 'book': _cariBuku(bookId)})
          .toList());
    }
    if (method == 'POST') {
      final bookId = int.tryParse((b['book_id'] ?? '').toString());
      if (bookId == null) {
        throw ApiException('Validasi gagal.',
            statusCode: 422, fieldErrors: {'book_id': 'book_id wajib diisi'});
      }
      _cariBuku(bookId);
      if (daftar.contains(bookId)) {
        throw ApiException('Buku sudah ada di favorit.', statusCode: 409);
      }
      daftar.add(bookId);
      return _ok({'book_id': bookId}, message: 'Ditambahkan ke favorit');
    }
    if (method == 'DELETE' && seg.length > 1) {
      daftar.remove(int.tryParse(seg[1]));
      return _ok(null, message: 'Dihapus dari favorit');
    }
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }

  // ------------------------------------------------------------------ keranjang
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
    return terpilih == null ? null : {'name': terpilih['merch_name']};
  }

  Map<String, dynamic> _bentukKeranjang(int uid) {
    final baris = _carts[uid] ?? [];
    var totalQty = 0;
    var totalHarga = 0;
    final items = <Map<String, dynamic>>[];
    for (final it in baris) {
      final buku = _cariBuku(it['book_id'] as int);
      final qty = it['quantity'] as int;
      totalQty += qty;
      totalHarga += (buku['price'] as int) * qty;
      items.add({
        'id': it['id'],
        'book_id': it['book_id'],
        'quantity': qty,
        'book': buku,
      });
    }
    return {
      'items': items,
      'total_quantity': totalQty,
      'total_price': totalHarga,
      'merch': _merchUntuk(totalQty),
    };
  }

  ApiResponse _keranjang(String method, List<String> seg, Map<String, dynamic> b) {
    final uid = _userId();
    final baris = _carts.putIfAbsent(uid, () => []);

    if (method == 'GET') return _ok(_bentukKeranjang(uid));

    if (method == 'POST') {
      final bookId = int.tryParse((b['book_id'] ?? '').toString());
      final qty = int.tryParse((b['quantity'] ?? '1').toString()) ?? 1;
      if (bookId == null || qty < 1) {
        throw ApiException('Validasi gagal.',
            statusCode: 422,
            fieldErrors: {'quantity': 'Jumlah minimal 1'});
      }
      final buku = _cariBuku(bookId);
      final ada = baris.where((r) => r['book_id'] == bookId);
      final jumlahBaru = (ada.isEmpty ? 0 : ada.first['quantity'] as int) + qty;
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

    final itemId = seg.length > 1 ? int.tryParse(seg[1]) : null;
    final cocok = baris.where((r) => r['id'] == itemId);
    if (cocok.isEmpty) {
      throw ApiException('Item keranjang tidak ditemukan.', statusCode: 404);
    }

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
    if (method == 'DELETE') {
      baris.removeWhere((r) => r['id'] == itemId);
      return _ok(_bentukKeranjang(uid), message: 'Item dihapus');
    }
    throw ApiException('Endpoint tidak ditemukan.', statusCode: 404);
  }

  // ------------------------------------------------------------------ checkout & pesanan
  ApiResponse _checkout() {
    final uid = _userId();
    final baris = _carts[uid] ?? [];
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
        'title': buku['title'],
        'price': buku['price'],
        'quantity': qty,
      });
      buku['stock'] = (buku['stock'] as int) - qty;
    }
    final merch = _merchUntuk(totalQty);
    final pesanan = {
      'id': _nextOrderId++,
      'user_id': uid,
      'total_price': totalHarga,
      'total_quantity': totalQty,
      'merch_name': merch?['name'],
      'created_at': DateTime.now().toIso8601String(),
      'items': items,
    };
    _orders.add(pesanan);

    // 3) kosongkan keranjang
    _carts[uid] = [];
    return _ok(pesanan, message: 'Pesanan berhasil dibuat');
  }

  ApiResponse _pesanan(String method, List<String> seg, Map<String, String> q) {
    final uid = _userId();
    final milikku = _orders.where((o) => o['user_id'] == uid).toList();
    milikku.sort((a, b) => (b['id'] as int).compareTo(a['id'] as int));

    if (method == 'GET' && seg.length == 1) return _ok(milikku);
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
