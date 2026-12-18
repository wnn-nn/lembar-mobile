import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'widgets/common_widgets.dart';
import 'widgets/session_helper.dart';

/// Edit Profil Pengguna (M13): ubah nama (PUT /api/auth/me).
/// Email dan peran akun hanya ditampilkan (terkunci).
class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  // Kunci form untuk memvalidasi input nama sebelum disimpan
  final _formKey = GlobalKey<FormState>();
  // Pengontrol input teks nama lengkap
  late final TextEditingController _namaController;

  @override
  void initState() {
    super.initState();
    // Isi kolom nama dengan nama pengguna yang sedang login saat ini
    final user = context.read<AuthViewModel>().user;
    _namaController = TextEditingController(text: user?.name ?? '');
    // Bersihkan pesan error lama setelah frame pertama selesai dibangun
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().hapusError();
    });
  }

  @override
  void dispose() {
    // Bebaskan controller saat halaman ditutup
    _namaController.dispose();
    super.dispose();
  }

  /// Validasi form lalu kirim pembaruan nama profil ke server.
  Future<void> _simpan() async {
    // Hentikan jika validasi nama gagal
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthViewModel>();
    // Kirim nama baru ke server lewat AuthViewModel
    final berhasil = await auth.ubahProfil(_namaController.text);
    if (!mounted || !berhasil) return;
    // Tampilkan pesan sukses dan kembali ke halaman Profil
    tampilkanSukses(context, 'Profil berhasil diperbarui');
    Navigator.pop(context);
  }

  /// Helper label judul di atas setiap kolom input.
  Widget _label(String teks) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(teks,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      );

  @override
  Widget build(BuildContext context) {
    // Pantau status loading, error, dan data pengguna terbaru
    final auth = context.watch<AuthViewModel>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil Pengguna'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Lingkaran avatar dengan inisial nama pengguna
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.primary,
              child: Text(user?.inisial ?? '?',
                  style: const TextStyle(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 18),
            // Kartu putih berisi form ubah nama dan info akun terkunci
            KartuPutih(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Kolom Nama Lengkap yang bisa diedit
                    _label('Nama Lengkap'),
                    TextFormField(
                      controller: _namaController,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) {
                        final teks = (v ?? '').trim();
                        if (teks.isEmpty) return 'Nama wajib diisi';
                        if (teks.length < 2) return 'Nama minimal 2 karakter';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    // Kolom Email Akun (hanya baca / tidak bisa diubah)
                    _label('Email Akun'),
                    TextFormField(
                      initialValue: user?.email ?? '',
                      enabled: false,
                    ),
                    const SizedBox(height: 14),
                    // Kolom Peran Akun (terkunci sebagai Pengguna)
                    _label('Peran Akun (Terkunci)'),
                    TextFormField(
                      initialValue: 'Pengguna',
                      enabled: false,
                    ),
                    // Tampilkan kotak error jika gagal menyimpan profil ke server
                    if (auth.pesanError != null) ...[
                      const SizedBox(height: 14),
                      InfoBox(
                        jenis: JenisInfo.error,
                        pesan: auth.pesanError!,
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Tombol simpan perubahan profil (tampilkan spinner saat proses)
                    FilledButton(
                      onPressed: auth.isLoading ? null : _simpan,
                      child: auth.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : const Text('Simpan Perubahan Profil'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
