// SilangJawi – latar pengembaraan harta karun (dipakai di setiap skrin).
//
// assets/images/latar_pengembaraan.jpg  (latar setiap halaman)
// assets/images/peta_harta_karun.jpg    (peta 3 tahap penuh skrin, dipakai skrin Peta)
// assets/images/latar_salji.jpg         (Tahap 2 Bukit Berangin)
// assets/images/latar_petir.jpg         (Tahap 3 Puncak Petir & Lawan Bos)

import 'package:flutter/material.dart';

/// Latar yang sama untuk setiap halaman.
/// [redup] = true untuk pop-up (Tetapan, Log Masuk).
class LatarPengembaraan extends StatelessWidget {
  const LatarPengembaraan({
    super.key,
    required this.child,
    this.redup = false,
    this.gambar = gambarAsal,
    this.lapisan,
  });

  static const gambarAsal = 'assets/images/latar_pengembaraan.jpg';

  final Widget child;
  final bool redup;
  final String gambar;

  /// Lapisan di atas gambar, di bawah kandungan (cth. kesan cuaca penuh skrin).
  final Widget? lapisan;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(gambar, fit: BoxFit.cover),
        if (lapisan != null) lapisan!,
        if (redup) Container(color: const Color(0x611D2B3A)),
        SafeArea(child: child),
      ],
    );
  }
}
