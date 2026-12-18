import '../core/json_helper.dart';
import '../models/user_model.dart';
import 'api_client.dart';

/// Hasil login: token + data pengguna.
class LoginResult {
  // Token autentikasi dari server
  final String token;
  // Data profil pengguna yang berhasil login
  final UserModel user;
  const LoginResult(this.token, this.user);
}

/// Endpoint autentikasi: /api/auth/...
class AuthService {
  // Client API untuk mengirim permintaan ke server atau mock
  final ApiClient _api;
  AuthService(this._api);

  /// POST /api/auth/register  (field role tidak dikirim, selalu jadi "user")
  Future<void> register(String name, String email, String password) async {
    // Kirim data pendaftaran akun baru ke server
    await _api.post('/auth/register', body: {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  /// POST /api/auth/login
  Future<LoginResult> login(String email, String password) async {
    // Kirim email dan password untuk proses login
    final res = await _api
        .post('/auth/login', body: {'email': email, 'password': password});
    // Ubah isi data respons menjadi Map
    final data = toMap(res.data);

    // Ambil token dari respons login; jika kosong, lempar error
    final token = toStr(data['token']);
    if (token.isEmpty) {
      throw ApiException('Token tidak ditemukan pada respons login.');
    }

    // Kalau Back-End mengirim objek user, pakai. Kalau hanya token + role,
    // buat data sementara lalu lengkapi lewat GET /auth/me.
    UserModel user = data['user'] is Map
        ? UserModel.fromJson(toMap(data['user']))
        : UserModel(
            id: 0,
            name: email.split('@').first,
            email: email,
            role: toStr(data['role'], 'user'),
          );

    // Jika objek user belum lengkap dari respons login, coba ambil profil lewat /auth/me
    if (data['user'] is! Map) {
      _api.token = token; // supaya /auth/me bisa dipanggil
      try {
        user = await ambilProfil();
      } catch (_) {
        // abaikan: pakai data sementara
      }
    }
    // Kembalikan token dan data user hasil login
    return LoginResult(token, user);
  }

  /// POST /api/auth/logout (token dihapus di sisi aplikasi)
  Future<void> logout() async {
    // Beri tahu server bahwa pengguna keluar dari sesi
    await _api.post('/auth/logout');
  }

  /// GET /api/auth/me
  Future<UserModel> ambilProfil() async {
    // Ambil data profil pengguna yang sedang login
    final res = await _api.get('/auth/me');
    return UserModel.fromJson(toMap(res.data));
  }

  /// PUT /api/auth/me
  Future<UserModel> ubahProfil(String name, String email) async {
    // Kirim pembaruan nama dan email pengguna ke server
    final res = await _api.put('/auth/me', body: {
      'name': name,
      'email': email,
    });
    return UserModel.fromJson(toMap(res.data));
  }
}
