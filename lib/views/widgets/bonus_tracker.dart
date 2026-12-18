import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/bonus_model.dart';
import 'common_widgets.dart';

/// Pelacak bonus merchandise (3 state: belum dapat, Tier 1, tier tertinggi).
/// [gelap] = selalu burgundy (dipakai di Beranda).
class BonusTracker extends StatelessWidget {
  final BonusStatus status;
  final bool gelap;
  final VoidCallback? onAturan;

  const BonusTracker({
    super.key,
    required this.status,
    this.gelap = false,
    this.onAturan,
  });

  @override
  Widget build(BuildContext context) {
    // Tentukan apakah kartu memakai tema gelap burgundy (mode gelap atau tier tertinggi)
    final burgundy = gelap || status.tertinggi;
    // Sesuaikan warna teks utama dan catatan berdasarkan warna latar kartu
    final warnaTeks = burgundy ? Colors.white : AppColors.textInk;
    final warnaCatatan = burgundy ? Colors.white70 : AppColors.textMuted;
    // Cek apakah pengguna sudah mencapai minimal bonus tier 1
    final adaBonus = status.tier > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        // Gunakan warna burgundy jika gelap/tertinggi, selain itu putih
        color: burgundy ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          // Sorot garis tepi dengan warna emas jika sudah mendapat bonus pada mode terang
          color: burgundy
              ? AppColors.primary
              : (adaBonus ? AppColors.accent : AppColors.border),
          width: adaBonus && !burgundy ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris atas berisi judul bonus dan tombol aturan atau lencana status tier
          Row(
            children: [
              Expanded(
                child: Text(status.judul,
                    style: TextStyle(
                        color: warnaTeks,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ),
              const SizedBox(width: 8),
              // Jika tombol aturan disediakan dan tidak dalam mode burgundy, tampilkan link "Aturan"
              if (onAturan != null && !burgundy)
                GestureDetector(
                  onTap: onAturan,
                  child: const Text('Aturan ⓘ',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                )
              else
                // Selain itu tampilkan pill status bonus saat ini
                Pill(
                  status.chip,
                  latar: adaBonus ? AppColors.accent : AppColors.subtle,
                  warnaTeks:
                      adaBonus ? AppColors.textInk : AppColors.textMuted,
                  ukuranFont: 10,
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Bilah progres memanjang yang menunjukkan kemajuan menuju bonus berikutnya
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 7,
              color: burgundy
                  ? Colors.white.withValues(alpha: 0.2)
                  : AppColors.subtle,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                // Isi progres emas dibatasi antara 0% sampai 100%
                widthFactor: status.progres.clamp(0.0, 1.0),
                child: Container(color: AppColors.accent),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Pesan penjelasan pencapaian atau kekurangan belanja untuk bonus
          Text(status.pesan,
              style: TextStyle(color: warnaTeks, fontSize: 12, height: 1.35)),
          // Tampilkan catatan tambahan di bawah jika tersedia
          if (status.catatan != null) ...[
            const SizedBox(height: 2),
            Text(status.catatan!,
                style: TextStyle(color: warnaCatatan, fontSize: 10.5)),
          ],
        ],
      ),
    );
  }
}
