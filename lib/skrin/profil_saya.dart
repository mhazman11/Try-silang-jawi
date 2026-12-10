import 'package:flutter/material.dart';

import '../data/kandungan.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/avatar_watak.dart';
import '../widgets/kunci.dart';
import '../widgets/ui.dart';
import 'profil.dart';

/// Profil murid: watak, nama, bintang, mata, kemajuan setiap bab dan log keluar.
class SkrinProfilSaya extends StatelessWidget {
  const SkrinProfilSaya({super.key});

  static const _bab = [
    (1, 'Bab 1'),
    (2, 'Bab 2'),
    (3, 'Bab 3'),
  ];

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Pentas(
      redup: true,
      child: Stack(
        children: [
          const Positioned(top: 16, left: 16, child: ButangKembali()),
          Center(
            child: Container(
              width: 620,
              padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
              decoration: kotak(warna: W.krim, radius: 26, sempadan: 4, bayang: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      AvatarWatak(avatar: k.avatar, saiz: 86, sempadan: 3.5),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(k.nama,
                                key: const ValueKey('nama_profil'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Fon.rumi(30, w: FontWeight.w800, h: 1.1)),
                            Text('Watak ${Watak.dari(k.avatar).nama.toLowerCase()}',
                                style: Fon.rumi(15, c: W.kelabu, w: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                PilBintang(bintang: k.bintang),
                                Pil(
                                  warna: W.kuningPucat,
                                  child: Text('${k.mata} mata', style: Fon.rumi(16, w: FontWeight.w800, c: W.oren)),
                                ),
                                Pil(child: Text('⏱ ${formatMasa(k.jumlahSaat)}', style: Fon.rumi(16))),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const BarisKunci(saiz: 30),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Kemajuan', style: Fon.rumi(18, w: FontWeight.w800))),
                  const SizedBox(height: 4),
                  for (final (no, tajuk) in _bab) _barisBab(k, no, tajuk, senaraiBab[no - 1].tajuk),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Timbul(
                        key: const ValueKey('butang_ubah_profil'),
                        height: 50,
                        radius: 16,
                        onTap: () => pergi(context, const SkrinProfil()),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_rounded, color: W.dakwat),
                            const SizedBox(width: 6),
                            Text('Ubah Profil', style: Fon.rumi(18, w: FontWeight.w800)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Timbul(
                        key: const ValueKey('butang_log_keluar'),
                        height: 50,
                        radius: 16,
                        warna: const Color(0xFFFFD4D4),
                        onTap: () => _sahLogKeluar(context, k),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.logout_rounded, color: W.merah),
                            const SizedBox(width: 6),
                            Text('Log Keluar', style: Fon.rumi(18, w: FontWeight.w800, c: W.merah)),
                          ],
                        ),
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

  Widget _barisBab(Kemajuan k, int bab, String tajuk, String topik) {
    final selesai = k.selesaiBab(bab).clamp(0, Kemajuan.peringkatBosSemua);
    const jumlah = Kemajuan.peringkatBosSemua;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 290,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$tajuk  ', style: Fon.rumi(16, w: FontWeight.w800)),
                TextSpan(text: topik, style: Fon.rumi(14, c: W.kelabu, w: FontWeight.w600)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: W.dakwat, width: 2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: selesai / jumlah,
                  child: Container(color: selesai == jumlah ? W.hijau : W.emas),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 64,
            child: Text(
              selesai == jumlah ? '✓ Tamat' : '$selesai/$jumlah',
              key: ValueKey('kemajuan_bab_$bab'),
              textAlign: TextAlign.right,
              style: Fon.rumi(15, w: FontWeight.w800, c: selesai == jumlah ? W.hijau : W.dakwat),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sahLogKeluar(BuildContext context, Kemajuan k) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Log keluar?', style: Fon.rumi(22, w: FontWeight.w800)),
        content: Text(
            'Nama dan kemajuan ${k.nama} pada peranti ini akan dikosongkan. '
            'Markah dalam Papan Markah tidak dipadam.',
            style: Fon.rumi(16)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text('Batal', style: Fon.rumi(16))),
          TextButton(
            key: const ValueKey('sah_log_keluar'),
            onPressed: () => Navigator.pop(c, true),
            child: Text('Log Keluar', style: Fon.rumi(16, c: W.merah)),
          ),
        ],
      ),
    );
    if (ya == true && context.mounted) {
      k.logKeluar();
      Navigator.of(context).pop();
    }
  }
}
