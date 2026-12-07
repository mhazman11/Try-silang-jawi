import 'package:flutter/material.dart';

import '../data/kandungan.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import 'nota.dart';

/// Pilih Bab: 3 bab sahaja (tiada unit). Ketik bab → Nota Ringkas → Peta.
class SkrinBab extends StatelessWidget {
  const SkrinBab({super.key});

  static const _warna = [W.oren, W.ungu, W.hijau];

  /// Bab 1 sentiasa dibuka. Bab 2 & 3 dibuka selepas bos Bab 1 tewas
  /// (Bab 3 tidak menunggu Bab 2 kerana Bab 2 belum siap).
  static bool dibuka(Kemajuan k, int i) => i == 0 || k.modGuru || k.selesai >= peringkatBos;

  /// Nombor bab dalam buku bagi kad ke-[i].
  static int nomborBab(int i) => i + 1;

  void _pilih(BuildContext context, Kemajuan k, int i) {
    final b = senaraiBab[i];
    if (dibuka(k, i) && b.ada) {
      pergi(context, SkrinNota(bab: nomborBab(i)));
      return;
    }
    final pesan = dibuka(k, i)
        ? 'Kandungan Bab ${i + 1} sedang disediakan.'
        : 'Tamatkan Bab 1 dahulu untuk membuka Bab ${i + 1}.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan, style: Fon.rumi(16, c: Colors.white))));
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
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
                const SizedBox(width: 8),
                Pil(
                  warna: W.kuningPucat,
                  sempadan: 2,
                  child: Text('Buku Jawi Tahun 3 · ketik bab untuk mula', style: Fon.rumi(14)),
                ),
                const Spacer(),
                PilBintang(bintang: k.bintang),
              ],
            ),
          ),
          Positioned(
            top: 80,
            left: 16,
            right: 16,
            bottom: 20,
            child: Row(
              children: [
                for (var i = 0; i < senaraiBab.length; i++) ...[
                  if (i > 0) const SizedBox(width: 18),
                  Expanded(child: _kad(context, k, i)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kad(BuildContext context, Kemajuan k, int i) {
    final b = senaraiBab[i];
    final buka = dibuka(k, i);
    final kepala = _warna[i];
    final jumlah = b.ada ? peringkatBos : 12;
    final siap = !b.ada ? 0 : (i == 2 ? k.selesaiBab3 : k.selesai).clamp(0, peringkatBos);
    return Semantics(
      button: true,
      label: 'Bab ${i + 1}: ${b.tajuk}${buka ? '' : ', berkunci'}',
      child: GestureDetector(
        key: ValueKey('bab_$i'),
        onTap: () => _pilih(context, k, i),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: kotak(warna: buka ? W.krimPutih : const Color(0xFFEEEAE2), radius: 22, sempadan: 3.5, bayang: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                decoration: BoxDecoration(
                  color: kepala,
                  border: const Border(bottom: BorderSide(color: W.dakwat, width: 3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: kotak(radius: 12, sempadan: 2),
                          child: Text('${i + 1}', style: Fon.rumi(24, w: FontWeight.w800, c: kepala, h: 1)),
                        ),
                        const SizedBox(width: 8),
                        Text('BAB ${i + 1}', style: Fon.rumi(14, w: FontWeight.w800, c: Colors.white)),
                        const Spacer(),
                        Pil(
                          warna: buka ? const Color(0xFFBDF0C8) : W.kelabuMuda,
                          sempadan: 2,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                          child: Text(buka ? 'DIBUKA' : 'BERKUNCI', style: Fon.rumi(11, w: FontWeight.w800)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(b.tajuk, style: Fon.rumi(22, w: FontWeight.w800, c: Colors.white, h: 1.1)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(b.jawi,
                          textDirection: TextDirection.rtl, style: Fon.jawi(20, c: const Color(0xFFFFEBD2), h: 1.6)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(b.isi, style: Fon.rumi(14, w: FontWeight.w600, c: W.kelabu, h: 1.3)),
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final c in b.contoh)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: kotak(radius: 10, sempadan: 2),
                                child: Text(c, style: Fon.jawi(18, h: 1.6)),
                              ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text('$jumlah peringkat', style: Fon.rumi(13, w: FontWeight.w800)),
                          const Spacer(),
                          Text('$siap / $jumlah', style: Fon.rumi(13, w: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 12,
                        clipBehavior: Clip.antiAlias,
                        decoration: kotak(radius: 999, sempadan: 2),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: siap / jumlah,
                          child: Container(color: W.hijau),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: kotak(warna: buka ? W.kuning : const Color(0xFFD6D3CC), radius: 14, sempadan: 3, bayang: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(buka ? Icons.play_arrow_rounded : Icons.lock_rounded, size: 22, color: W.dakwat),
                            const SizedBox(width: 4),
                            Text(buka ? (b.ada ? 'Main · baca nota' : 'Akan datang') : 'Tamatkan Bab 1 dahulu',
                                style: Fon.rumi(17, w: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
