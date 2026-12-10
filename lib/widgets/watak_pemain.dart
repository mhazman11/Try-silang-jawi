import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../keadaan.dart';
import 'watak_pengembara.dart';
import 'watak_perempuan.dart';

/// Watak yang dipilih murid semasa Log Masuk (0 = lelaki, 1 = perempuan),
/// memandang ke kanan (ke arah bos).
class WatakPemain extends StatelessWidget {
  const WatakPemain({super.key, this.lebar = 100});

  final double lebar;

  @override
  Widget build(BuildContext context) {
    final perempuan = KemajuanScope.of(context).avatar == 1;
    return perempuan ? WatakPerempuan(lebar: lebar, cermin: false) : WatakPengembara(lebar: lebar);
  }
}

/// Watak pemain bersorak selepas menang.
/// Lelaki: gambar budak bersorak. Perempuan: watak melompat gembira.
class SorakPemain extends StatelessWidget {
  const SorakPemain({super.key, required this.tinggi});

  final double tinggi;

  @override
  Widget build(BuildContext context) {
    if (KemajuanScope.of(context).avatar != 1) return Image.asset('assets/images/budak_sorak.png', height: tinggi);
    return _Lompat(child: WatakPerempuan(lebar: tinggi / 1.5, cermin: false));
  }
}

class _Lompat extends StatefulWidget {
  const _Lompat({required this.child});
  final Widget child;

  @override
  State<_Lompat> createState() => _LompatState();
}

class _LompatState extends State<_Lompat> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    if (WatakPerempuan.animasi) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = math.sin(_c.value * math.pi); // 0 → 1 → 0
        return Transform.translate(
          offset: Offset(0, -14 * t),
          child: Transform.scale(scaleY: 1 - 0.03 * (1 - t), alignment: Alignment.bottomCenter, child: child),
        );
      },
    );
  }
}
