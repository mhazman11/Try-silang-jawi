// SilangJawi – watak budak pengembara (lelaki) untuk Home.
//
// Dahulu WebP beranimasi 15 fps (kurang licin). Kini dianimasikan secara
// langsung pada 60 fps dengan jaringan segi tiga yang sama seperti watak
// perempuan (lihat watak_perempuan.dart), daripada assets/images/ikon_lelaki.webp.

import 'package:flutter/material.dart';

import 'watak_perempuan.dart';

class WatakPengembara extends StatelessWidget {
  const WatakPengembara({super.key, this.lebar = 200});

  /// Lebar dalam reka bentuk 960 x 540.
  final double lebar;

  @override
  Widget build(BuildContext context) => WatakPerempuan(lebar: lebar, cermin: false, lelaki: true);
}
