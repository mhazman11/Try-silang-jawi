import 'package:flutter/material.dart';

import '../data/kandungan.dart';
import '../data/silang.dart';
import '../tema.dart';
import 'ui.dart';

/// Senarai petunjuk silang kata (Mendatar / Menegak).
class PanelPetunjuk extends StatelessWidget {
  const PanelPetunjuk({
    super.key,
    required this.susunan,
    required this.kata,
    required this.siap,
    required this.aktif,
    required this.onPilih,
    this.padat = false,
  });

  final Susunan susunan;
  final List<Perkataan> kata;
  final Set<int> siap;
  final int? aktif;
  final ValueChanged<int> onPilih;
  final bool padat;

  @override
  Widget build(BuildContext context) {
    final urutan = [...susunan.letak]..sort((a, b) {
        if (a.menegak != b.menegak) return a.menegak ? 1 : -1;
        return a.no.compareTo(b.no);
      });
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final l in urutan) _baris(l),
      ],
    );
  }

  Widget _baris(Letak l) {
    final k = kata[l.kata];
    final selesai = siap.contains(l.kata);
    final dipilih = aktif == l.kata;
    final ayat = k.ayat.replaceAll('___', '_____');
    return Padding(
      padding: EdgeInsets.only(bottom: padat ? 4 : 6),
      child: Semantics(
        button: true,
        selected: dipilih,
        label: '${l.no} ${l.menegak ? 'Menegak' : 'Mendatar'}: ${k.rumi}',
        child: GestureDetector(
          key: ValueKey('petunjuk_${l.kata}'),
          onTap: selesai ? null : () => onPilih(l.kata),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: padat ? 3 : 5),
            decoration: kotak(
              warna: selesai ? W.hijauMuda : (dipilih ? W.kuningMuda : Colors.white),
              radius: 12,
              sempadan: dipilih ? 3 : 2,
              garis: dipilih ? W.oren : W.dakwat,
            ),
            child: Row(
              children: [
                Container(
                  width: padat ? 26 : 30,
                  height: padat ? 26 : 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: selesai ? W.hijau : W.oren, shape: BoxShape.circle),
                  child: selesai
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                      : Text('${l.no}', style: Fon.rumi(padat ? 14 : 16, c: Colors.white, h: 1)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(l.menegak ? 'MENEGAK ↓' : 'MENDATAR ←',
                              style: Fon.rumi(padat ? 10 : 11, w: FontWeight.w800, c: W.kelabu, h: 1.1)),
                          const SizedBox(width: 8),
                          Text(k.rumi, style: Fon.rumi(padat ? 15 : 17, w: FontWeight.w800, c: W.oren, h: 1.1)),
                          const Spacer(),
                          Text('${l.panjang} huruf', style: Fon.rumi(padat ? 10 : 11, w: FontWeight.w600, c: W.kelabu, h: 1.1)),
                        ],
                      ),
                      if (!padat || dipilih)
                        Text(ayat,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Fon.rumi(padat ? 12 : 13, w: FontWeight.w600, h: 1.25)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
