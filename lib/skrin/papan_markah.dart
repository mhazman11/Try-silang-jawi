import 'package:flutter/material.dart';

import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import 'profil.dart';

/// Papan Markah: pemain yang menamatkan permainan (Kapten Lanun tewas),
/// disusun ikut mata. Mata = 100 setiap bintang + bonus masa setiap peringkat.
class SkrinPapanMarkah extends StatelessWidget {
  const SkrinPapanMarkah({super.key});

  static const _pingat = [Color(0xFFF4B400), Color(0xFFA8B2BD), Color(0xFFC77B3A)];

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    final senarai = k.papanMarkah.take(10).toList();
    return Pentas(
      redup: true,
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            child: Row(
              children: [
                const ButangKembali(),
                const SizedBox(width: 12),
                Pil(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events_rounded, color: W.emas, size: 28),
                      const SizedBox(width: 6),
                      Text('Papan Markah', style: Fon.rumi(24, w: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 76,
            left: 110,
            right: 110,
            bottom: 16,
            child: Container(
              decoration: kotak(warna: W.krimPutih, radius: 22, sempadan: 3.5, bayang: 6),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              child: Column(
                children: [
                  _baris(
                    const Text(''),
                    'Pemain',
                    'Kelas',
                    'Bintang',
                    'Masa',
                    'Mata',
                    gaya: Fon.rumi(15, w: FontWeight.w800, c: W.kelabu),
                  ),
                  const Divider(height: 8, thickness: 2, color: W.dakwat),
                  Expanded(
                    child: senarai.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.sailing_rounded, size: 56, color: W.ungu),
                                Text('Belum ada pemain yang menamatkan permainan.', style: Fon.rumi(19)),
                                Text('Tewaskan Kapten Lanun untuk masuk Papan Markah!',
                                    style: Fon.rumi(16, w: FontWeight.w600, c: W.kelabu)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: senarai.length,
                            itemBuilder: (context, i) => _rekod(k, i, senarai[i]),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: kotak(warna: W.kuningPucat, radius: 12, sempadan: 2),
                    child: Text(
                      '1 peringkat selesai = 1 bintang (100 mata) + bonus masa ($hadMasa − saat menjawab). '
                      'Lebih cepat, lebih tinggi markah!',
                      textAlign: TextAlign.center,
                      style: Fon.rumi(13, w: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rekod(Kemajuan k, int i, RekodMarkah r) {
    final saya = r.nama == k.namaPapan && r.kelas == k.kelas;
    final kedudukan = i < 3
        ? Icon(Icons.workspace_premium_rounded, color: _pingat[i], size: 30)
        : Text('${i + 1}', textAlign: TextAlign.center, style: Fon.rumi(18, w: FontWeight.w800));
    return Container(
      key: ValueKey('rekod_$i'),
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: saya ? W.kuningMuda : (i.isEven ? const Color(0xFFF7F1E3) : Colors.transparent),
        borderRadius: BorderRadius.circular(12),
        border: saya ? Border.all(color: W.oren, width: 2) : null,
      ),
      child: _baris(
        kedudukan,
        r.nama,
        r.kelas,
        '★ ${r.bintang}',
        formatMasa(r.saat),
        '${r.mata}',
        avatar: r.avatar,
        gaya: Fon.rumi(17),
      ),
    );
  }

  Widget _baris(Widget no, String nama, String kelas, String bintang, String masa, String mata,
      {required TextStyle gaya, int? avatar}) {
    return Row(
      children: [
        SizedBox(width: 44, child: Center(child: no)),
        if (avatar != null) ...[
          Icon(avatarIkon[avatar % avatarIkon.length], color: avatarWarna[avatar % avatarWarna.length], size: 24),
          const SizedBox(width: 6),
        ] else
          const SizedBox(width: 30),
        Expanded(flex: 4, child: Text(nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: gaya)),
        Expanded(flex: 2, child: Text(kelas, style: gaya)),
        Expanded(flex: 2, child: Text(bintang, textAlign: TextAlign.center, style: gaya)),
        Expanded(flex: 2, child: Text(masa, textAlign: TextAlign.center, style: gaya)),
        Expanded(
          flex: 2,
          child:
              Text(mata, textAlign: TextAlign.right, style: gaya.copyWith(fontWeight: FontWeight.w800, color: W.oren)),
        ),
      ],
    );
  }
}
