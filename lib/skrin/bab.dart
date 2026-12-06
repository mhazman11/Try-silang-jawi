import 'package:flutter/material.dart';

import '../data/kandungan.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import 'peta.dart';

/// Pilih Bab: 7 pelajaran buku Jawi Tahun 3. Pelajaran 1 dibuka.
class SkrinBab extends StatefulWidget {
  const SkrinBab({super.key});

  @override
  State<SkrinBab> createState() => _SkrinBabState();
}

class _SkrinBabState extends State<SkrinBab> {
  int _pilih = 0;

  bool _dibuka(int i) => i == 0;

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    final p = senaraiPelajaran[_pilih];
    final buka = _dibuka(_pilih);
    return Pentas(
      child: Stack(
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
                  child: Text('Pilih Bab', style: Fon.rumi(24, w: FontWeight.w800)),
                ),
                const Spacer(),
                PilBintang(bintang: k.bintang),
              ],
            ),
          ),
          // Senarai pelajaran.
          Positioned(
            top: 76,
            left: 16,
            width: 330,
            bottom: 14,
            child: Column(
              children: [
                for (var i = 0; i < senaraiPelajaran.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Timbul(
                      key: ValueKey('pelajaran_$i'),
                      height: 58,
                      radius: 14,
                      bayang: _pilih == i ? 4 : 2,
                      sempadan: _pilih == i ? 3.5 : 2.5,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      warna: _pilih == i ? W.kuning : (_dibuka(i) ? Colors.white : const Color(0xFFF1EFEA)),
                      onTap: () => setState(() => _pilih = i),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: _dibuka(i) ? W.oren : W.kelabu, shape: BoxShape.circle),
                            child: Text('${i + 1}', style: Fon.rumi(18, c: Colors.white, h: 1)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${senaraiPelajaran[i].jenis} · PELAJARAN ${i + 1}',
                                    style: Fon.rumi(10.5, w: FontWeight.w800, c: W.kelabu, h: 1.1)),
                                Text(senaraiPelajaran[i].pendek,
                                    maxLines: 1, overflow: TextOverflow.ellipsis, style: Fon.rumi(16.5, h: 1.15)),
                              ],
                            ),
                          ),
                          Icon(_dibuka(i) ? Icons.chevron_right_rounded : Icons.lock_rounded,
                              color: _dibuka(i) ? W.dakwat : W.kelabu, size: _dibuka(i) ? 28 : 20),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Butiran pelajaran.
          Positioned(
            top: 76,
            left: 362,
            right: 16,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
              decoration: kotak(warna: W.krim, radius: 22, sempadan: 3.5, bayang: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Pil(
                        warna: p.jenis == 'BACA' ? W.hijauMuda : W.kuningPucat,
                        sempadan: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        child: Text('${p.jenis} · PELAJARAN ${_pilih + 1}', style: Fon.rumi(12, w: FontWeight.w800)),
                      ),
                      const Spacer(),
                      Text(p.jawi, textDirection: TextDirection.rtl, style: Fon.jawi(22, c: W.oren, h: 1.4)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(p.tajuk, style: Fon.rumi(24, w: FontWeight.w800, h: 1.15)),
                  const SizedBox(height: 10),
                  Text('UNIT', style: Fon.rumi(12, w: FontWeight.w800, c: W.kelabu)),
                  const SizedBox(height: 4),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        for (var u = 0; u < p.unit.length; u++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Timbul(
                              key: ValueKey('unit_$u'),
                              height: 48,
                              radius: 12,
                              bayang: 2,
                              sempadan: 2.2,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              warna: buka ? Colors.white : const Color(0xFFF1EFEA),
                              onTap: buka
                                  ? () => pergi(context, const SkrinPeta())
                                  : () => ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(SnackBar(
                                      content: Text('Pelajaran ${_pilih + 1} akan dibuka tidak lama lagi!',
                                          style: Fon.rumi(16, c: Colors.white)),
                                    )),
                              child: Row(
                                children: [
                                  Text('${u + 1}.', style: Fon.rumi(16, c: W.oren)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(p.unit[u].rumi,
                                        maxLines: 1, overflow: TextOverflow.ellipsis, style: Fon.rumi(16)),
                                  ),
                                  if (p.unit[u].jawi.isNotEmpty)
                                    Text(p.unit[u].jawi,
                                        textDirection: TextDirection.rtl, style: Fon.jawi(15, c: W.kelabu, h: 1.3)),
                                  const SizedBox(width: 8),
                                  Icon(buka ? Icons.map_rounded : Icons.lock_rounded,
                                      size: 20, color: buka ? W.hijau : W.kelabu),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (buka)
                    Text('Ketik satu unit untuk membuka Peta Harta Karun.',
                        style: Fon.rumi(13, w: FontWeight.w600, c: W.kelabu)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
