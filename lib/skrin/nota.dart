import 'package:flutter/material.dart';

import '../data/bab2.dart';
import '../data/bab3.dart';
import '../data/kandungan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import 'peta.dart';
import 'peta_bab2.dart';
import 'peta_bab3.dart';

/// Nota Ringkas Bab 1, 2 atau 3 (pop-up selepas murid memilih bab).
/// Sebelum / Seterusnya di bawah, Langkau di kanan atas.
class SkrinNota extends StatefulWidget {
  const SkrinNota({super.key, this.dariPeta = false, this.bab = 1});

  /// 1 = Perkataan Berimbuhan, 2 = Diftong & Kata Ganda, 3 = Kata Serapan.
  final int bab;

  /// Dibuka dari butang Nota di peta: Langkau / Mula Main hanya menutup nota.
  final bool dariPeta;

  @override
  State<SkrinNota> createState() => _SkrinNotaState();
}

class _SkrinNotaState extends State<SkrinNota> {
  int _i = 0;

  void _tutup() {
    if (widget.dariPeta) {
      Navigator.of(context).maybePop();
    } else {
      pergi(context, switch (widget.bab) { 2 => const SkrinPetaBab2(), 3 => const SkrinPetaBab3(), _ => const SkrinPeta() },
          ganti: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bab = widget.bab;
    final senarai = switch (bab) { 2 => notaBab2, 3 => notaBab3, _ => notaBab1 };
    final warna = switch (bab) { 2 => warnaBab2, 3 => warnaBab3, _ => W.oren };
    final n = senarai[_i];
    final akhir = _i == senarai.length - 1;
    return Pentas(
      redup: true,
      latar: switch (bab) { 2 => gambarPetaBab2, 3 => gambarPetaBab3, _ => 'assets/images/peta_harta_karun.jpg' },
      child: Center(
        child: Container(
          width: 800,
          height: 496,
          clipBehavior: Clip.antiAlias,
          decoration: kotak(warna: W.krimPutih, radius: 26, sempadan: 4, bayang: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kepala: tajuk, nombor halaman, Langkau.
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 14, 10),
                decoration: BoxDecoration(
                  color: warna,
                  border: const Border(bottom: BorderSide(color: W.dakwat, width: 3)),
                ),
                child: Row(
                  children: [
                    const ButangRumah(),
                    const SizedBox(width: 12),
                    const Icon(Icons.menu_book_rounded, color: Colors.white, size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              switch (bab) {
                                2 => 'NOTA RINGKAS · BAB 2 DIFTONG, VOKAL BERGANDING & KATA GANDA',
                                3 => 'NOTA RINGKAS · BAB 3 KATA SERAPAN INGGERIS & ARAB',
                                _ => 'NOTA RINGKAS · BAB 1 PERKATAAN BERIMBUHAN',
                              },
                              style: Fon.rumi(12,
                                  w: FontWeight.w800,
                                  c: switch (bab) {
                                    2 => const Color(0xFFDDD6FE),
                                    3 => const Color(0xFFA5F3FC),
                                    _ => const Color(0xFFFFD9A0),
                                  },
                                  h: 1.1)),
                          Text(n.tajuk, style: Fon.rumi(24, w: FontWeight.w800, c: Colors.white, h: 1.15)),
                        ],
                      ),
                    ),
                    Text('${_i + 1} / ${senarai.length}', style: Fon.rumi(15, c: Colors.white)),
                    const SizedBox(width: 12),
                    Timbul(
                      key: const ValueKey('butang_langkau'),
                      height: 44,
                      radius: 12,
                      bayang: 3,
                      label: 'Langkau nota dan terus bermain',
                      onTap: _tutup,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Langkau', style: Fon.rumi(17, w: FontWeight.w800)),
                          const Icon(Icons.fast_forward_rounded, size: 20, color: W.dakwat),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Isi nota.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(n.terang, style: Fon.rumi(15.5, w: FontWeight.w600, c: W.kelabu, h: 1.35)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: W.kuningPucat,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: warna, width: 3),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: kotak(radius: 8, sempadan: 2, garis: warna),
                              child: Text('FORMULA', style: Fon.rumi(12, w: FontWeight.w800, c: warna)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(n.formula, style: Fon.rumi(18, w: FontWeight.w800, h: 1.4))),
                          ],
                        ),
                      ),
                      if (n.huruf.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(bab == 1 ? 'Huruf awal kata dasar:' : 'Huruf penting:', style: Fon.rumi(14, c: W.kelabu)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Directionality(
                                textDirection: TextDirection.rtl,
                                child: Wrap(
                                  spacing: 6,
                                  children: [
                                    for (final h in n.huruf)
                                      Container(
                                        width: 36,
                                        height: 36,
                                        alignment: Alignment.center,
                                        decoration: kotak(warna: W.kuningMuda, radius: 9, sempadan: 2),
                                        child: Text(h, style: Fon.jawi(19, h: 1.2, skala: false)),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      for (var r = 0; r < n.contoh.length; r += 2)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(child: _contoh(n.contoh[r])),
                              const SizedBox(width: 8),
                              Expanded(child: r + 1 < n.contoh.length ? _contoh(n.contoh[r + 1]) : const SizedBox()),
                            ],
                          ),
                        ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(color: W.hijauMuda, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, color: W.hijau, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text(n.ingat, style: Fon.rumi(14, c: W.hijau, h: 1.4))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Kaki: Sebelum, titik halaman, Seterusnya / Mula Main.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Row(
                  children: [
                    Opacity(
                      opacity: _i == 0 ? 0.4 : 1,
                      child: Timbul(
                        key: const ValueKey('butang_sebelum'),
                        width: 170,
                        height: 50,
                        radius: 14,
                        onTap: _i == 0 ? null : () => setState(() => _i--),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.chevron_left_rounded, size: 26, color: W.dakwat),
                            Text('Sebelum', style: Fon.rumi(18, w: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var k = 0; k < senarai.length; k++)
                            GestureDetector(
                              onTap: () => setState(() => _i = k),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: k == _i ? 28 : 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: k == _i ? warna : (k < _i ? W.kuning : Colors.white),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: W.dakwat, width: 2),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Timbul(
                      key: ValueKey(akhir ? 'butang_mula_main_nota' : 'butang_seterusnya'),
                      width: 170,
                      height: 50,
                      radius: 14,
                      warna: akhir ? W.hijau : W.kuning,
                      onTap: akhir ? _tutup : () => setState(() => _i++),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(akhir ? 'Mula Main' : 'Seterusnya',
                              style: Fon.rumi(18, w: FontWeight.w800, c: akhir ? Colors.white : W.dakwat)),
                          if (!akhir) const Icon(Icons.chevron_right_rounded, size: 26, color: W.dakwat),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contoh((String, String) c) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: kotak(radius: 12, sempadan: 2, bayang: 2),
      child: Row(
        children: [
          SizedBox(width: 96, child: Text(c.$1, style: Fon.rumi(13, c: W.kelabu, h: 1.1))),
          Expanded(
            child: Text(c.$2,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Fon.jawi(20, h: 1.5)),
          ),
        ],
      ),
    );
  }
}
