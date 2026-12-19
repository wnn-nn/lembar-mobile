import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'register_view.dart';
import 'widgets/common_widgets.dart';
import 'widgets/lembar_logo.dart';
import 'widgets/session_helper.dart';

/// Layar Login (M02) dengan state error (M24) dan penolakan Admin (M20).
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _sembunyikanPassword = true;

  @override
  void initState() {
    super.initState();
    // bersihkan sisa pesan error dari layar sebelumnya
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().hapusError();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthViewModel>();
    final berhasil =
        await auth.login(_emailController.text, _passwordController.text);

    if (!mounted || !berhasil) return;
    sinkronkanSetelahLogin(context);
    // kembali ke layar awal; SplashView otomatis menampilkan kerangka utama
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _lanjutTamu() {
    context.read<AuthViewModel>().masukSebagaiTamu();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const LembarMark(tinggi: 52, warnaTegak: Colors.white),
            const SizedBox(height: 6),
            const Text('Lembar',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            const Text('Masuk untuk melanjutkan bacaanmu',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 18),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Masuk Akun Pengguna',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        const Text(
                            'Gunakan email & kata sandi akun Pengguna',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                        const SizedBox(height: 16),
                        if (auth.pesanError != null) ...[
                          InfoBox(
                            jenis: JenisInfo.error,
                            judul: auth.judulError,
                            pesan: auth.pesanError!,
                          ),
                          const SizedBox(height: 14),
                        ],
                        const Text('Email',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                              hintText: 'nama@email.com'),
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
                        const Text('Kata Sandi',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _sembunyikanPassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _masuk(),
                          decoration: InputDecoration(
                            hintText: 'Masukkan kata sandi',
                            suffixIcon: TextButton(
                              onPressed: () => setState(() =>
                                  _sembunyikanPassword = !_sembunyikanPassword),
                              child: Text(
                                  _sembunyikanPassword ? 'Lihat' : 'Sembunyi'),
                            ),
                          ),
                          validator: (v) {
                            if ((v ?? '').isEmpty) {
                              return 'Kata sandi wajib diisi';
                            }
                            if (v!.length < 8) {
                              return 'Kata sandi wajib minimal 8 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: auth.isLoading ? null : _masuk,
                          child: auth.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white),
                                )
                              : Text(auth.pesanError != null
                                  ? 'Coba Masuk Lagi'
                                  : 'Masuk'),
                        ),
                        const SizedBox(height: 14),
                        const Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text('atau',
                                  style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12)),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: _lanjutTamu,
                          child: const Text('Jelajahi sebagai Tamu'),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Belum punya akun? ',
                                style: TextStyle(fontSize: 13)),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const RegisterView()),
                              ),
                              child: const Text('Daftar Pengguna',
                                  style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const InfoBox(
                          jenis: JenisInfo.peringatan,
                          judul: 'Info Peran Aplikasi Mobile',
                          pesan:
                              'Akun Admin hanya dapat login melalui versi Web',
                          ikon: Icons.info_outline,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
