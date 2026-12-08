import 'dart:math';

import 'package:flutter/material.dart';

import '../data/bab2.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/haiwan_bab2.dart';
import '../widgets/ui.dart';
import 'destinasi.dart';
import 'lawan_kelawar.dart';
import 'nota.dart';
import 'permainan.dart';

/// Warna utama Bab 2 (ungu gua).
const warnaBab2 = Color(0xFF6D28D9);

/// Peta gua, gunung berapi dan hutan Bab 2 (1280 x 720).
const gambarPetaBab2 = 'assets/images/bab2_peta.jpg';

/// Warna nod bagi setiap kawasan: gua, gunung berapi, hutan, sarang bos.
const warnaKawasanBab2 = [Color(0xFF6D28D9), Color(0xFFC2410C), Color(0xFF15803D), Color(0xFF7F1D1D)];

/// Kedudukan peringkat 1–14 (koordinat pentas 960 x 540).
const kedudukanNodBab2 = <Offset>[
  // Gua Kelawar: P1–4 (diftong).
  Offset(175, 425), Offset(265, 435), Offset(350, 420), Offset(365, 345),
  // Gunung Berapi: P5–9 (vokal berganding).
  Offset(310, 265), Offset(280, 190), Offset(360, 135), Offset(480, 145), Offset(650, 175),
  // Hutan Rimba: P10–14 (kata ganda).
  Offset(585, 380), Offset(615, 425), Offset(700, 445), Offset(790, 455), Offset(870, 300),
];

/// Peringkat 15 (Raja Kelawar) di kubu sarang.
const kedudukanBosBab2 = Offset(845, 95);

/// Halangan Kelawar Penjaga selepas peringkat 4 dan 9.
const kedudukanHalanganBab2 = <Offset>[Offset(400, 300), Offset(720, 250)];

const _kawasanNod = Rect.fromLTRB(80, 40, 945, 505);
const _dNod = 38.0, _dBos = 58.0;

/// Peta Bab 2: gua, gunung berapi dan hutan — 14 peringkat + bos Raja Kelawar.
class SkrinPetaBab2 extends StatefulWidget {
  const SkrinPetaBab2({super.key});

  @override
  State<SkrinPetaBab2> createState() => _SkrinPetaBab2State();
}

class _SkrinPetaBab2State extends State<SkrinPetaBab2> with SingleTickerProviderStateMixin {
  late final AnimationController _denyut =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _denyut.dispose();
    super.dispose();
  }

  void _buka(BuildContext context, int p) {
    final k = KemajuanScope.baca(context);
    if (!k.dibuka(p, bab: 2)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Tamatkan peringkat ${p - 1} dahulu untuk membuka peringkat $p.',
              style: Fon.rumi(16, c: Colors.white)),
        ));
      return;
    }
    if (p == peringkatBosBab2) {
      pergi(context, const SkrinLawanKelawar());
    } else {
      pergi(context, SkrinPermainan(peringkat: senaraiPeringkatBab2[p - 1]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF2A1B3D),
      body: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight;
        // Peta "cover" seperti peta Bab 1: penuh skrin, semua nod sentiasa kelihatan.
        final cover = max(w / lebarPentas, h / tinggiPentas);
        final vw = (w / cover).clamp(_kawasanNod.width, lebarPentas);
        final vh = (h / cover).clamp(_kawasanNod.height, tinggiPentas);
        final sx = w / vw, sy = h / vh, u = min(sx, sy);
        final x0 = (_kawasanNod.center.dx - vw / 2).clamp(0.0, lebarPentas - vw);
        final y0 = (_kawasanNod.center.dy - vh / 2).clamp(0.0, tinggiPentas - vh);
        Offset ke(Offset o) => Offset((o.dx - x0) * sx, (o.dy - y0) * sy);

        Widget letak(Offset o, Widget anak, {Offset sauh = const Offset(-0.5, -0.5)}) {
          final s = ke(o);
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

        final ui = min(w / lebarPentas, h / tinggiPentas);
        return Stack(
          children: [
            Positioned(
              left: -x0 * sx,
              top: -y0 * sy,
              width: lebarPentas * sx,
              height: tinggiPentas * sy,
              child: Image.asset(gambarPetaBab2, fit: BoxFit.fill),
            ),
            for (final (i, o) in kedudukanHalanganBab2.indexed)
              letak(
                o,
                Semantics(
                  label: 'Halangan ${i + 1}: Kelawar Penjaga',
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: kotak(warna: W.kuning, radius: 8, sempadan: 2.5),
                    child: const Icon(Icons.flutter_dash_rounded, size: 19, color: W.dakwat),
                  ),
                ),
              ),
            // Label pulau.
            for (final (nama, o, wr) in const [
              ('Gua Kelawar', Offset(150, 490), 0),
              ('Gunung Berapi', Offset(470, 95), 1),
              ('Hutan Rimba', Offset(720, 500), 2),
            ])
              letak(
                o,
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                  decoration: kotak(warna: warnaKawasanBab2[wr], radius: 12, sempadan: 2.5, bayang: 2),
                  child: Text(nama, style: Fon.rumi(13, c: Colors.white, w: FontWeight.w800)),
                ),
              ),
            for (var i = 0; i < kedudukanNodBab2.length; i++)
              letak(kedudukanNodBab2[i], _nod(context, k, i + 1), sauh: const Offset(-0.5, -_dNod / 2 / (_dNod + 10))),
            letak(kedudukanBosBab2, _nodBos(context, k)),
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
                child: Text('Peta Gua & Gunung Berapi', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
              const SizedBox(width: 8),
              Pil(
                warna: const Color(0xFFEDE9FE),
                sempadan: 2,
                child: Text('Bab 2 · Diftong & Kata Ganda', style: Fon.rumi(14)),
              ),
              const SizedBox(width: 8),
              Timbul(
                key: const ValueKey('butang_nota'),
                height: 44,
                radius: 12,
                bayang: 3,
                warna: W.kuning,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                label: 'Buka nota ringkas Bab 2',
                onTap: () => pergi(context, const SkrinNota(dariPeta: true, bab: 2)),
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
        if (k.selesaiBab2 >= peringkatBosBab2)
          Positioned(
            right: 20,
            bottom: 18,
            child: Timbul(
              warna: W.kuning,
              radius: 16,
              height: 48,
              onTap: () => pergi(context, const SkrinDestinasi(bab: 2)),
              child: Text('Buka Mahkota Kristal', style: Fon.rumi(18, w: FontWeight.w800)),
            ),
          ),
      ],
    );
  }

  Widget _nod(BuildContext context, Kemajuan k, int p) {
    final siap = p <= k.selesaiBab2;
    final kini = p == k.selesaiBab2 + 1;
    final buka = k.dibuka(p, bab: 2);
    final adaBintang = k.masaBab2.containsKey(p);
    final pulau = senaraiPeringkatBab2[p - 1].tahap - 1;
    final warna = siap ? W.hijau : (buka ? warnaKawasanBab2[pulau] : const Color(0xFF8A8F98));
    const d = _dNod;
    return Semantics(
      button: true,
      label: 'Peringkat $p${siap ? ', selesai' : buka ? '' : ', berkunci'}',
      child: GestureDetector(
        key: ValueKey('nod2_$p'),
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
                        border: Border.all(color: Colors.white.withValues(alpha: 1 - _denyut.value), width: 4),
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
    final buka = k.dibuka(peringkatBosBab2, bab: 2);
    final siap = k.selesaiBab2 >= peringkatBosBab2;
    const d = _dBos;
    return Semantics(
      button: true,
      label: 'Peringkat $peringkatBosBab2, Bos Raja Kelawar${buka ? '' : ', berkunci'}',
      child: GestureDetector(
        key: const ValueKey('nod2_$peringkatBosBab2'),
        onTap: () => _buka(context, peringkatBosBab2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                          color: warnaKawasanBab2[3].withValues(alpha: 0.4 * (1 - _denyut.value)),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: d,
                    height: d,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: siap ? W.hijau : warnaKawasanBab2[3],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [BoxShadow(color: W.dakwat, offset: Offset(0, 4))],
                    ),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: WatakRajaKelawar(saiz: 48),
                    ),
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
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: kotak(warna: warnaKawasanBab2[3], radius: 999, sempadan: 2),
              child: Text('15 · Bos: Raja Kelawar', style: Fon.rumi(12, c: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
