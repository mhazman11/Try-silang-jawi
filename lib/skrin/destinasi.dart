import 'dart:math';

import 'package:flutter/material.dart';

import '../keadaan.dart';
import '../tema.dart';
import '../widgets/watak_pemain.dart';
import '../widgets/kunci.dart';
import '../widgets/ui.dart';
import 'home.dart';
import 'peta.dart';
import 'peta_bab2.dart';
import 'peta_bab3.dart';

/// Destinasi akhir: Peti Harta Ilmu (Bab 1), Mahkota Kristal (Bab 2) atau Menara Harta (Bab 3).
class SkrinDestinasi extends StatefulWidget {
  const SkrinDestinasi({super.key, this.bab = 1});

  final int bab;

  @override
  State<SkrinDestinasi> createState() => _SkrinDestinasiState();
}

class _SkrinDestinasiState extends State<SkrinDestinasi> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    final bab = widget.bab;
    return Pentas(
      latar: switch (bab) { 2 => 'assets/images/bab2_bos.jpg', 3 => 'assets/images/bab3_bos_gurita.jpg', _ => null },
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(animation: _a, builder: (context, _) => CustomPaint(painter: _Konfeti(_a.value))),
          ),
          Positioned(left: 40, bottom: 20, child: const SorakPemain(tinggi: 300)),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(left: 180),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('دستيناسي اخير', textDirection: TextDirection.rtl, style: Fon.jawi(26, c: W.oren, skala: false)),
                  Text(switch (bab) { 2 => 'Mahkota Kristal Ditemui!', 3 => 'Menara Harta Ditemui!', _ => 'Harta Ilmu Ditemui!' },
                      style: Fon.rumi(48, w: FontWeight.w800, h: 1.05)
                          .copyWith(shadows: const [Shadow(color: Colors.white, offset: Offset(0, 3))])),
                  const SizedBox(height: 6),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.4, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (context, s, c) => Transform.scale(scale: s, child: c),
                    child: PetiHarta(saiz: k.petiBoleh ? 150 : 120, terbuka: k.petiBoleh),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BarisKunci(saiz: 30),
                      const SizedBox(width: 10),
                      if (k.petiBoleh)
                        Timbul(
                          key: const ValueKey('butang_buka_peti_destinasi'),
                          height: 46,
                          radius: 14,
                          warna: W.kuning,
                          onTap: () => bukaPetiHarta(context),
                          child: Text('Buka Peti Harta Karun!', style: Fon.rumi(18, w: FontWeight.w800)),
                        )
                      else
                        Pil(
                          warna: W.kuningPucat,
                          child: Text('${k.kunci}/3 kunci · kumpul semua untuk buka peti',
                              style: Fon.rumi(15, w: FontWeight.w700)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                    decoration: kotak(warna: W.krim, radius: 18, sempadan: 3, bayang: 4),
                    child: Column(
                      children: [
                        Text('Tahniah${k.logMasuk ? ', ${k.nama}' : ''}!', style: Fon.rumi(24, w: FontWeight.w800)),
                        Text(
                            switch (bab) {
                              2 => 'Kamu telah menguasai Diftong, Vokal Berganding & Kata Ganda.',
                              3 => 'Kamu telah menguasai Kata Serapan Inggeris & Arab.',
                              _ => 'Kamu telah menguasai Pelajaran 1: Perkataan Imbuhan.',
                            },
                            style: Fon.rumi(16, w: FontWeight.w600)),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: W.emas, size: 28),
                            Text(' ${k.bintang} bintang · ${k.mata} mata · masa ${formatMasa(k.jumlahSaat)}', style: Fon.rumi(18)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Timbul(
                        height: 52,
                        radius: 16,
                        onTap: () => Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => switch (bab) { 2 => const SkrinPetaBab2(), 3 => const SkrinPetaBab3(), _ => const SkrinPeta() }),
                          (r) => r.isFirst,
                        ),
                        child: Text('Lihat Peta', style: Fon.rumi(19)),
                      ),
                      const SizedBox(width: 12),
                      Timbul(
                        height: 52,
                        radius: 16,
                        warna: W.kuning,
                        onTap: () => Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const SkrinHome()),
                          (r) => false,
                        ),
                        child: Text('Laman Utama', style: Fon.rumi(20, w: FontWeight.w800)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Konfeti extends CustomPainter {
  _Konfeti(this.t);
  final double t;

  static const _warna = [W.kuning, W.oren, W.hijau, W.ungu, W.merahHati, W.emas];

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(7);
    for (var i = 0; i < 60; i++) {
      final x = r.nextDouble() * size.width;
      final laju = 0.6 + r.nextDouble() * 0.8;
      final y = ((r.nextDouble() + t * laju) % 1.0) * (size.height + 20) - 10;
      final sudut = (t * laju * 2 * pi * 3) + i;
      canvas.save();
      canvas.translate(x + sin(sudut) * 8, y);
      canvas.rotate(sudut);
      canvas.drawRect(const Rect.fromLTWH(-4, -2.5, 8, 5), Paint()..color = _warna[i % _warna.length]);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _Konfeti old) => old.t != t;
}
