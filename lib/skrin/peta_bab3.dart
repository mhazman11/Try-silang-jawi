import 'dart:math';

import 'package:flutter/material.dart';

import '../data/bab3.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/gurita.dart';
import '../widgets/ui.dart';
import 'destinasi.dart';
import 'lawan_gurita.dart';
import 'nota.dart';
import 'permainan.dart';

/// Warna utama Bab 3 (laut biru kehijauan).
const warnaBab3 = Color(0xFF0E7490);

/// Peta laut & pulau Bab 3 (ElevenLabs, 1920 x 1080; tiada gurita dalam
/// gambar, hanya ikon pada nod bos).
const gambarPetaBab3 = 'assets/images/bab3_peta.jpg';

/// Warna nod bagi setiap pulau.
const warnaPulau = [Color(0xFFC2410C), Color(0xFF0E7490), Color(0xFFB45309), Color(0xFF7C3AED)];

/// Kedudukan peringkat 1–14 di atas pulau dalam peta (koordinat pentas 960 x 540).
/// Laluan pelampung dalam gambar menyambung pulau-pulau mengikut turutan.
const kedudukanNodBab3 = <Offset>[
  // Pulau Menara Jam (kiri bawah): jeti → kampung → lapangan terbang.
  Offset(232, 420), Offset(150, 352), Offset(205, 290), Offset(262, 240),
  // Pulau Kota Teknologi (atas tengah): sepanjang tebing hadapan.
  Offset(318, 128), Offset(375, 148), Offset(432, 128), Offset(490, 145), Offset(545, 150),
  // Pulau Padang Pasir (kanan bawah): pantai → oasis → runtuhan.
  Offset(640, 332), Offset(612, 410), Offset(712, 405), Offset(815, 432), Offset(878, 372),
];

/// Peringkat 15 (Raksasa Gurita) di pulau rumah api yang dilanda ribut.
const kedudukanBosBab3 = Offset(850, 138);

/// Halangan Lanun Kecil selepas peringkat 4 dan 9 (pada pelampung).
const kedudukanHalanganBab3 = <Offset>[Offset(330, 218), Offset(611, 224)];

const _kawasanNod = Rect.fromLTRB(80, 40, 945, 505);
const _dNod = 38.0, _dBos = 58.0;

/// Peta Bab 3: kapal belayar ke 3 pulau, 14 peringkat + bos Raksasa Gurita.
class SkrinPetaBab3 extends StatefulWidget {
  const SkrinPetaBab3({super.key});

  @override
  State<SkrinPetaBab3> createState() => _SkrinPetaBab3State();
}

class _SkrinPetaBab3State extends State<SkrinPetaBab3> with SingleTickerProviderStateMixin {
  late final AnimationController _denyut =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _denyut.dispose();
    super.dispose();
  }

  void _buka(BuildContext context, int p) {
    final k = KemajuanScope.baca(context);
    if (!k.dibuka(p, bab: 3)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Tamatkan peringkat ${p - 1} dahulu untuk membuka peringkat $p.',
              style: Fon.rumi(16, c: Colors.white)),
        ));
      return;
    }
    if (p == peringkatBosBab3) {
      pergi(context, const SkrinLawanGurita());
    } else {
      pergi(context, SkrinPermainan(peringkat: senaraiPeringkatBab3[p - 1]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF3B9CC4),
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
              child: Image.asset(gambarPetaBab3, fit: BoxFit.fill),
            ),
            for (final (i, o) in kedudukanHalanganBab3.indexed)
              letak(
                o,
                Semantics(
                  label: 'Halangan ${i + 1}: Lanun Kecil',
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: kotak(warna: W.kuning, radius: 8, sempadan: 2.5),
                    child: const Icon(Icons.sailing_rounded, size: 19, color: W.dakwat),
                  ),
                ),
              ),
            // Label pulau.
            for (final (nama, o, wr) in const [
              ('Pulau Menara Jam', Offset(140, 470), 0),
              ('Pulau Kota Teknologi', Offset(432, 186), 1),
              ('Pulau Padang Pasir', Offset(760, 488), 2),
            ])
              letak(
                o,
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                  decoration: kotak(warna: warnaPulau[wr], radius: 12, sempadan: 2.5, bayang: 2),
                  child: Text(nama, style: Fon.rumi(13, c: Colors.white, w: FontWeight.w800)),
                ),
              ),
            letak(
              const Offset(768, 108),
              Pil(
                warna: W.kuningPucat,
                sempadan: 2,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                child: Text('Menara Harta', style: Fon.rumi(12, w: FontWeight.w800)),
              ),
            ),
            for (var i = 0; i < kedudukanNodBab3.length; i++)
              letak(kedudukanNodBab3[i], _nod(context, k, i + 1), sauh: const Offset(-0.5, -_dNod / 2 / (_dNod + 10))),
            letak(kedudukanBosBab3, _nodBos(context, k)),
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
                child: Text('Peta Pulau Kata Serapan', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
              const SizedBox(width: 8),
              Pil(
                warna: const Color(0xFFCFFAFE),
                sempadan: 2,
                child: Text('Bab 3 · Inggeris & Arab', style: Fon.rumi(14)),
              ),
              const SizedBox(width: 8),
              Timbul(
                key: const ValueKey('butang_nota'),
                height: 44,
                radius: 12,
                bayang: 3,
                warna: W.kuning,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                label: 'Buka nota ringkas Bab 3',
                onTap: () => pergi(context, const SkrinNota(dariPeta: true, bab: 3)),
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
        if (k.selesaiBab3 >= peringkatBosBab3)
          Positioned(
            right: 20,
            bottom: 18,
            child: Timbul(
              warna: W.kuning,
              radius: 16,
              height: 48,
              onTap: () => pergi(context, const SkrinDestinasi(bab: 3)),
              child: Text('Buka Menara Harta', style: Fon.rumi(18, w: FontWeight.w800)),
            ),
          ),
      ],
    );
  }

  Widget _nod(BuildContext context, Kemajuan k, int p) {
    final siap = p <= k.selesaiBab3;
    final kini = p == k.selesaiBab3 + 1;
    final buka = k.dibuka(p, bab: 3);
    final adaBintang = k.masaBab3.containsKey(p);
    final pulau = senaraiPeringkatBab3[p - 1].tahap - 1;
    final warna = siap ? W.hijau : (buka ? warnaPulau[pulau] : const Color(0xFF8A8F98));
    const d = _dNod;
    return Semantics(
      button: true,
      label: 'Peringkat $p${siap ? ', selesai' : buka ? '' : ', berkunci'}',
      child: GestureDetector(
        key: ValueKey('nod3_$p'),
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
    final buka = k.dibuka(peringkatBosBab3, bab: 3);
    final siap = k.selesaiBab3 >= peringkatBosBab3;
    const d = _dBos;
    return Semantics(
      button: true,
      label: 'Peringkat $peringkatBosBab3, Bos Raksasa Gurita${buka ? '' : ', berkunci'}',
      child: GestureDetector(
        key: const ValueKey('nod3_$peringkatBosBab3'),
        onTap: () => _buka(context, peringkatBosBab3),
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
                          color: warnaPulau[3].withValues(alpha: 0.4 * (1 - _denyut.value)),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: d,
                    height: d,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: siap ? W.hijau : warnaPulau[3],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [BoxShadow(color: W.dakwat, offset: Offset(0, 4))],
                    ),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: WatakGurita(saiz: 46, keadaan: KeadaanGurita.rehat),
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
              decoration: kotak(warna: warnaPulau[3], radius: 999, sempadan: 2),
              child: Text('15 · Bos: Raksasa Gurita', style: Fon.rumi(12, c: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
