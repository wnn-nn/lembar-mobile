import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'widgets/common_widgets.dart';
import 'widgets/session_helper.dart';

/// Layar Daftar Akun Baru (M03). Akun selalu berperan sebagai Pengguna.
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  // Kunci form untuk menjalankan validasi input pendaftaran
  final _formKey = GlobalKey<FormState>();
  // Controller untuk masing-masing kolom input
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiController = TextEditingController();
  // Status tampil/sembunyi karakter kata sandi
  bool _sembunyikanPassword = true;

  @override
  void initState() {
    super.initState();
    // Bersihkan pesan error lama saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().hapusError();
    });
  }

  @override
  void dispose() {
    // Lepas semua controller input saat halaman ditutup
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiController.dispose();
    super.dispose();
  }

  // Fungsi untuk memproses pendaftaran akun baru
  Future<void> _daftar() async {
    // Validasi seluruh kolom form terlebih dahulu
    if (!_formKey.currentState!.validate()) return;
    // Tutup keyboard di layar
    FocusScope.of(context).unfocus();

    // Kirim permintaan daftar ke AuthViewModel
    final auth = context.read<AuthViewModel>();
    final berhasil = await auth.register(
      _namaController.text,
      _emailController.text,
      _passwordController.text,
    );

    // Hentikan jika halaman sudah ditutup atau pendaftaran gagal
    if (!mounted || !berhasil) return;
    // Muat data favorit, keranjang, dan pesanan untuk akun yang baru terdaftar
    sinkronkanSetelahLogin(context);
    // Kembali ke halaman utama aplikasi
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  // Widget bantuan untuk membuat label di atas kolom input
  Widget _label(String teks) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(teks,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      );

  @override
  Widget build(BuildContext context) {
    // Pantau perubahan status loading dan pesan error dari AuthViewModel
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun Baru'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: KartuPutih(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Gabung di Lembar',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Simpan novel favorit & kumpulkan bonus buku',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
                  const SizedBox(height: 18),
                  // Kolom input nama lengkap
                  _label('Nama Lengkap'),
                  TextFormField(
                    controller: _namaController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) {
                      final teks = (v ?? '').trim();
                      if (teks.isEmpty) return 'Nama wajib diisi';
                      if (teks.length < 2) return 'Nama minimal 2 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Kolom input alamat email
                  _label('Email'),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final teks = (v ?? '').trim();
                      if (teks.isEmpty) return 'Email wajib diisi';
                      if (!emailValid(teks)) {
                        return 'Format alamat email belum valid (.id / .com)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Kolom input kata sandi dengan tombol lihat/sembunyi
                  _label('Kata Sandi'),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _sembunyikanPassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      suffixIcon: TextButton(
                        onPressed: () => setState(() =>
                            _sembunyikanPassword = !_sembunyikanPassword),
                        child:
                            Text(_sembunyikanPassword ? 'Lihat' : 'Sembunyi'),
                      ),
                    ),
                    validator: (v) {
                      if ((v ?? '').isEmpty) return 'Kata sandi wajib diisi';
                      if (v!.length < 8) {
                        return 'Kata sandi wajib minimal 8 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Kolom konfirmasi kata sandi agar cocok dengan kata sandi utama
                  _label('Konfirmasi Kata Sandi'),
                  TextFormField(
                    controller: _konfirmasiController,
                    obscureText: _sembunyikanPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _daftar(),
                    validator: (v) => v != _passwordController.text
                        ? 'Kata sandi tidak sama'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  // Tampilkan kotak error merah jika proses pendaftaran gagal
                  if (auth.pesanError != null) ...[
                    InfoBox(
                      jenis: JenisInfo.error,
                      judul: auth.judulError,
                      pesan: auth.pesanError!,
                    ),
                    const SizedBox(height: 14),
                  ],
                  // Kotak informasi bahwa akun baru otomatis terdaftar sebagai Pengguna
                  const InfoBox(
                    jenis: JenisInfo.info,
                    judul: 'Akun otomatis terdaftar sebagai Pengguna',
                    pesan: 'Akun yang didaftarkan otomatis aktif sebagai Pengguna.',
                  ),
                  const SizedBox(height: 18),
                  // Tombol Daftar Sekarang (nonaktif saat loading)
                  FilledButton(
                    onPressed: auth.isLoading ? null : _daftar,
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.white),
                          )
                        : const Text('Daftar Sekarang'),
                  ),
                  const SizedBox(height: 14),
                  // Tautan kembali ke halaman masuk jika sudah punya akun
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Sudah punya akun? ',
                          style: TextStyle(fontSize: 13)),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text('Masuk',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 13)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
