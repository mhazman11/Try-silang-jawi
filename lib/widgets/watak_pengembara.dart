// SilangJawi – watak budak pengembara (dari gambar rujukan) untuk Home.
//
// assets/images/watak_pengembara.webp = WebP beranimasi, latar telus,
//   400 x 600, 36 bingkai (15 fps, gelung 2.4 s): tangan melambai, skarf
//   berkibar, kepala condong, badan bernafas & bergoyang.
//   Flutter memainkan WebP beranimasi terus melalui Image.asset.
//
// Untuk ubah gerakan: tools/watak_3d/web/hidup.html (lihat fungsi deform).

import 'package:flutter/material.dart';

class WatakPengembara extends StatelessWidget {
  const WatakPengembara({super.key, this.lebar = 200});

  /// Lebar dalam reka bentuk 960 x 540 (sama seperti storyboard).
  final double lebar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Budak pengembara memegang buku sambil melambai tangan',
      image: true,
      child: Image.asset(
        'assets/images/watak_pengembara.webp',
        width: lebar,
        height: lebar * 1.5,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

// Contoh di Home (dalam Stack di atas LatarPengembaraan):
//
// Positioned(
//   left: 6,
//   bottom: 8,
//   child: const WatakPengembara(lebar: 200),
// ),
