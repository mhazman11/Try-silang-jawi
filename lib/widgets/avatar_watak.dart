import 'package:flutter/material.dart';

import '../tema.dart';

/// Watak pemain: 0 = budak lelaki, 1 = budak perempuan.
class Watak {
  const Watak(this.nama, this.gambar, this.wajahX, this.wajahY, this.warna);

  final String nama, gambar;

  /// Pusat wajah dalam gambar 1024 x 1536 (untuk ikon bulat).
  final double wajahX, wajahY;
  final Color warna;

  static const senarai = [
    Watak('Lelaki', 'assets/images/ikon_lelaki.webp', 530, 290, Color(0xFFFFE7B8)),
    Watak('Perempuan', 'assets/images/watak_perempuan.webp', 572, 262, Color(0xFFCDEFEF)),
  ];

  static Watak dari(int i) => senarai[i.clamp(0, senarai.length - 1)];
}

/// Ikon bulat wajah watak pemain.
class AvatarWatak extends StatelessWidget {
  const AvatarWatak({super.key, required this.avatar, this.saiz = 40, this.sempadan = 2});

  final int avatar;
  final double saiz, sempadan;

  @override
  Widget build(BuildContext context) {
    final w = Watak.dari(avatar);
    const potong = 430.0; // lebar kawasan wajah dalam piksel gambar
    final k = saiz / potong;
    return Semantics(
      label: 'Watak ${w.nama.toLowerCase()}',
      image: true,
      child: Container(
        width: saiz + sempadan * 2,
        height: saiz + sempadan * 2,
        decoration: BoxDecoration(
          color: w.warna,
          shape: BoxShape.circle,
          border: Border.all(color: W.dakwat, width: sempadan),
        ),
        child: ClipOval(
          child: Stack(
            children: [
              Positioned(
                left: -(w.wajahX - potong / 2) * k,
                top: -(w.wajahY - potong / 2) * k,
                width: 1024 * k,
                height: 1536 * k,
                child: Image.asset(w.gambar, fit: BoxFit.fill, filterQuality: FilterQuality.medium),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
