import 'dart:math';

import 'package:flutter/material.dart';

import '../data/kandungan.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import 'destinasi.dart';
import 'lawan_bos.dart';
import 'nota.dart';
import 'permainan.dart';

/// Kedudukan peringkat 1–14 tepat di atas batu bulat pada laluan yang
/// dilukis dalam peta (koordinat pentas 960 x 540). Peta memenuhi seluruh
/// skrin, tiada bingkai.
const kedudukanNod = <Offset>[
  // Tahap 1 · Padang Ceria: laluan padang bunga.
  Offset(73, 483), Offset(158, 443), Offset(224, 403), Offset(283, 369), Offset(293, 329),
  // Tahap 2 · Bukit Berangin: laluan salji dan jambatan pertama.
  Offset(385, 270), Offset(499, 314), Offset(558, 339), Offset(624, 340),
  // Tahap 3 · Puncak Petir: selepas jambatan kedua, naik tebing ke istana.
  Offset(748, 304), Offset(798, 279), Offset(806, 236), Offset(843, 213), Offset(869, 185),
];

/// Peringkat 15 (bos) pada batu terakhir di depan pintu istana.
const kedudukanBos = Offset(889, 109);

/// Kawasan peta yang mesti sentiasa kelihatan (semua nod, label & bos).
const kawasanNod = Rect.fromLTRB(45, 60, 930, 510);

const _dNod = 38.0, _dBos = 56.0;

/// Gambar peta penuh skrin (ElevenLabs, 1920 x 1080).
const gambarPeta = 'assets/images/peta_harta_karun.jpg';

/// Halangan selepas peringkat 3 dan 9 (di laluan & di jambatan kedua).
const kedudukanHalangan = <Offset>[Offset(254, 386), Offset(680, 322)];

/// Label tahap (gambar peta tiada papan tanda).
const _labelTahap = <(Offset, String)>[
  (Offset(120, 395), 'Tahap 1 · Padang Ceria'),
  (Offset(445, 228), 'Tahap 2 · Bukit Berangin'),
  (Offset(745, 360), 'Tahap 3 · Puncak Petir'),
];

/// Peta Harta Karun: 3 tahap, 14 peringkat + bos lanun (peringkat 15).
class SkrinPeta extends StatefulWidget {
  const SkrinPeta({super.key});

  @override
  State<SkrinPeta> createState() => _SkrinPetaState();
}

class _SkrinPetaState extends State<SkrinPeta> with SingleTickerProviderStateMixin {
  late final AnimationController _denyut =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _denyut.dispose();
    super.dispose();
  }

  void _buka(BuildContext context, int p) {
    final k = KemajuanScope.baca(context);
    if (!k.dibuka(p)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Tamatkan peringkat ${p - 1} dahulu untuk membuka peringkat $p.',
              style: Fon.rumi(16, c: Colors.white)),
        ));
      return;
    }
    if (p == peringkatBos) {
      pergi(context, const SkrinLawanBos());
    } else {
      pergi(context, SkrinPermainan(peringkat: senaraiPeringkat[p - 1]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF8FC5E8),
      body: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight;
        // Peta "cover": memenuhi skrin sampai ke hujung, tanpa bingkai atau
        // latar lain di belakang. Bahagian yang dipotong dihadkan supaya semua
        // nod (kawasanNod) sentiasa kelihatan; jika skrin terlalu jauh dari
        // 16:9 (cth. tablet 4:3) gambar diregang sedikit, bukan dibingkai.
        final cover = max(w / lebarPentas, h / tinggiPentas);
        final vw = (w / cover).clamp(kawasanNod.width, lebarPentas);
        final vh = (h / cover).clamp(kawasanNod.height, tinggiPentas);
        final sx = w / vw, sy = h / vh, u = min(sx, sy);
        final x0 = (kawasanNod.center.dx - vw / 2).clamp(0.0, lebarPentas - vw);
        final y0 = (kawasanNod.center.dy - vh / 2).clamp(0.0, tinggiPentas - vh);
        Offset ke(Offset o) => Offset((o.dx - x0) * sx, (o.dy - y0) * sy);

        // Letak [anak] pada titik peta [o]; [sauh] ialah titik anak (pecahan saiznya).
        Widget letak(Offset o, Widget anak, {Offset sauh = const Offset(-0.5, -0.5), Offset anjak = Offset.zero}) {
          final s = ke(o) + anjak * u;
          return Positioned(
            left: s.dx,
            top: s.dy,
            child: Transform.scale(
              scale: u,
              alignment: Alignment.topLeft,
              child: FractionalTranslation(translation: sauh, child: anak),
            ),
          );
        }

        // Bar atas & butang: saiz ikut skrin (seperti skrin lain), lebar penuh.
        final ui = min(w / lebarPentas, h / tinggiPentas);
        return Stack(
          children: [
            Positioned(
              left: -x0 * sx,
              top: -y0 * sy,
              width: lebarPentas * sx,
              height: tinggiPentas * sy,
              child: Image.asset(gambarPeta, fit: BoxFit.fill),
            ),
            // Penanda halangan.
            for (final o in kedudukanHalangan)
              letak(
                o,
                Container(
                  width: 30,
                  height: 30,
                  decoration: kotak(warna: W.kuning, radius: 8, sempadan: 2.5),
                  child: const Icon(Icons.warning_amber_rounded, size: 20, color: W.dakwat),
                ),
              ),
            for (final (o, teks) in _labelTahap)
              letak(
                o,
                Pil(
                  warna: W.kuningPucat,
                  sempadan: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  child: Text(teks, style: Fon.rumi(12, w: FontWeight.w800)),
                ),
              ),
            // Label peti harta (peti dilukis dalam gambar peta).
            letak(
              const Offset(800, 145),
              Pil(
                warna: W.kuningPucat,
                sempadan: 2,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                child: Text('Peti Harta Ilmu', style: Fon.rumi(12, w: FontWeight.w800)),
              ),
            ),
            for (var i = 0; i < kedudukanNod.length; i++)
              letak(kedudukanNod[i], _nod(context, k, i + 1), sauh: const Offset(-0.5, -_dNod / 2 / (_dNod + 10))),
            letak(kedudukanBos, _nodBos(context, k), sauh: const Offset(-1, -0.5), anjak: const Offset(_dBos / 2, 0)),
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox(width: w / ui, height: h / ui, child: _lapisanUi(context, k)),
              ),
            ),
          ],
        );
      }),
    );
  }

  /// Bar atas dan butang peti (di atas peta, tidak menghalang ketikan nod).
  Widget _lapisanUi(BuildContext context, Kemajuan k) {
    return Stack(
      children: [
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Row(
            children: [
              const ButangKembali(),
              const SizedBox(width: 12),
              Pil(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                child: Text('Peta Harta Karun', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
              const SizedBox(width: 8),
              Pil(
                warna: W.kuningPucat,
                sempadan: 2,
                child: Text('Bab 1 · Perkataan Berimbuhan', style: Fon.rumi(14)),
              ),
              const SizedBox(width: 8),
              Timbul(
                key: const ValueKey('butang_nota'),
                height: 44,
                radius: 12,
                bayang: 3,
                warna: W.kuning,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                label: 'Buka nota ringkas',
                onTap: () => pergi(context, const SkrinNota(dariPeta: true)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.menu_book_rounded, size: 20, color: W.dakwat),
                    const SizedBox(width: 4),
                    Text('Nota', style: Fon.rumi(16)),
                  ],
                ),
              ),
              const Spacer(),
              PilBintang(bintang: k.bintang),
            ],
          ),
        ),
        if (k.selesai >= peringkatBos)
          Positioned(
            right: 20,
            bottom: 18,
            child: Timbul(
              warna: W.kuning,
              radius: 16,
              height: 48,
              onTap: () => pergi(context, const SkrinDestinasi()),
              child: Text('Buka Peti Harta', style: Fon.rumi(18, w: FontWeight.w800)),
            ),
          ),
      ],
    );
  }

  Widget _nod(BuildContext context, Kemajuan k, int p) {
    final siap = p <= k.selesai;
    final kini = p == k.selesai + 1;
    final buka = k.dibuka(p);
    final adaBintang = k.masaPeringkat.containsKey(p);
    final warna = siap ? W.hijau : (kini ? W.oren : (buka ? W.ungu : W.kelabu));
    const d = _dNod;
    return Semantics(
      button: true,
      label: 'Peringkat $p${siap ? ', selesai' : buka ? '' : ', berkunci'}',
      child: GestureDetector(
        key: ValueKey('nod_$p'),
        onTap: () => _buka(context, p),
        child: SizedBox(
          width: d,
          height: d + 10,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              if (kini)
                AnimatedBuilder(
                  animation: _denyut,
                  builder: (context, _) => Transform.scale(
                    scale: 1 + _denyut.value * 0.5,
                    child: Container(
                      width: d,
                      height: d,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: W.oren.withValues(alpha: 1 - _denyut.value), width: 4),
                      ),
                    ),
                  ),
                ),
              Container(
                width: d,
                height: d,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: warna,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [BoxShadow(color: W.dakwat, offset: Offset(0, 3))],
                ),
                child: buka
                    ? Text('$p', style: Fon.rumi(18, c: Colors.white, h: 1))
                    : const Icon(Icons.lock_rounded, color: Colors.white, size: 17),
              ),
              // Satu bintang bagi setiap peringkat yang ditamatkan.
              if (adaBintang)
                const Positioned(
                  top: d - 8,
                  child: Icon(Icons.star_rounded,
                      size: 18, color: W.emas, shadows: [Shadow(color: W.dakwat, offset: Offset(0, 1.5))]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nodBos(BuildContext context, Kemajuan k) {
    final buka = k.dibuka(peringkatBos);
    final siap = k.selesai >= peringkatBos;
    const d = _dBos;
    // Label di sebelah kiri nod supaya tidak menutup tangga istana.
    return Semantics(
      button: true,
      label: 'Peringkat $peringkatBos, Bos Kapten Lanun${buka ? '' : ', berkunci'}',
      child: GestureDetector(
        key: const ValueKey('nod_$peringkatBos'),
        onTap: () => _buka(context, peringkatBos),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: kotak(warna: W.merah, radius: 999, sempadan: 2, garis: W.dakwat),
              child: Text('$peringkatBos · Bos: Kapten Lanun', style: Fon.rumi(12, c: Colors.white)),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: d,
              height: d,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _denyut,
                    builder: (context, _) => Transform.scale(
                      scale: 1 + _denyut.value * 0.45,
                      child: Container(
                        width: d,
                        height: d,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: W.merah.withValues(alpha: 0.35 * (1 - _denyut.value)),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: d,
                    height: d,
                    decoration: BoxDecoration(
                      color: siap ? W.hijau : W.merah,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [BoxShadow(color: W.dakwat, offset: Offset(0, 4))],
                    ),
                    child: CustomPaint(painter: _Tengkorak()),
                  ),
                  if (!buka)
                    const Positioned(
                      right: -4,
                      bottom: -4,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: W.dakwat,
                        child: Icon(Icons.lock_rounded, color: Colors.white, size: 14),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ikon tengkorak & tulang bersilang untuk nod bos.
class _Tengkorak extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final s = size.width / 62;
    final putih = Paint()..color = Colors.white;
    final tulang = Paint()
      ..color = Colors.white
      ..strokeWidth = 5 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c + Offset(-15, 10) * s, c + Offset(15, 22) * s, tulang);
    canvas.drawLine(c + Offset(15, 10) * s, c + Offset(-15, 22) * s, tulang);
    canvas.drawCircle(c + Offset(0, -4) * s, 13 * s, putih);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: c + Offset(0, 9) * s, width: 14 * s, height: 8 * s), Radius.circular(2 * s)),
        putih);
    final mata = Paint()..color = W.merah;
    canvas.drawCircle(c + Offset(-5, -4) * s, 3.6 * s, mata);
    canvas.drawCircle(c + Offset(5, -4) * s, 3.6 * s, mata);
    final hidung = Path()
      ..moveTo(c.dx, c.dy + 1 * s)
      ..lineTo(c.dx - 2 * s, c.dy + 4 * s)
      ..lineTo(c.dx + 2 * s, c.dy + 4 * s)
      ..close();
    canvas.drawPath(hidung, mata);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peti harta karun (dilukis dengan kod).
class PetiHarta extends StatelessWidget {
  const PetiHarta({super.key, this.saiz = 120, this.terbuka = false});

  final double saiz;
  final bool terbuka;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: saiz * 1.3,
      height: saiz,
      child: CustomPaint(painter: _Peti(terbuka)),
    );
  }
}

class _Peti extends CustomPainter {
  _Peti(this.terbuka);
  final bool terbuka;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final garis = Paint()
      ..color = W.dakwat
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2, w / 45);
    final kayu = Paint()..color = const Color(0xFF9A5B2A);
    final emas = Paint()..color = W.kuning;

    if (terbuka) {
      // Cahaya & syiling.
      final cahaya = Paint()
        ..shader = RadialGradient(colors: [W.kuningMuda, W.kuningMuda.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: Offset(w / 2, h * 0.42), radius: w * 0.6));
      canvas.drawCircle(Offset(w / 2, h * 0.42), w * 0.6, cahaya);
    }

    final badan =
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.08, h * 0.45, w * 0.84, h * 0.5), Radius.circular(w * 0.04));
    canvas.drawRRect(badan, kayu);
    canvas.drawRRect(badan, garis);

    if (terbuka) {
      for (var i = 0; i < 7; i++) {
        canvas.drawCircle(Offset(w * (0.2 + i * 0.1), h * (0.45 - (i % 2) * 0.05)), w * 0.06, emas);
        canvas.drawCircle(Offset(w * (0.2 + i * 0.1), h * (0.45 - (i % 2) * 0.05)), w * 0.06, garis);
      }
      final penutup = Path()
        ..moveTo(w * 0.1, h * 0.36)
        ..lineTo(w * 0.2, h * 0.02)
        ..lineTo(w * 0.8, h * 0.02)
        ..lineTo(w * 0.9, h * 0.36)
        ..close();
      canvas.drawPath(penutup, Paint()..color = const Color(0xFF7A431C));
      canvas.drawPath(penutup, garis);
    } else {
      final penutup = RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.84, h * 0.36),
          topLeft: Radius.circular(w * 0.3), topRight: Radius.circular(w * 0.3));
      canvas.drawRRect(penutup, Paint()..color = const Color(0xFF7A431C));
      canvas.drawRRect(penutup, garis);
    }
    // Jalur emas & kunci.
    for (final x in [0.22, 0.72]) {
      final r = Rect.fromLTWH(w * x, h * (terbuka ? 0.45 : 0.12), w * 0.06, h * (terbuka ? 0.5 : 0.83));
      canvas.drawRect(r, emas);
      canvas.drawRect(r, garis);
    }
    final kunci = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w / 2, h * 0.55), width: w * 0.14, height: h * 0.18), Radius.circular(w * 0.02));
    canvas.drawRRect(kunci, emas);
    canvas.drawRRect(kunci, garis);
  }

  @override
  bool shouldRepaint(covariant _Peti oldDelegate) => oldDelegate.terbuka != terbuka;
}
