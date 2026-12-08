import 'package:flutter/material.dart';

import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import '../papan_dalam_talian.dart';
import 'profil.dart';

/// Papan Markah: semua murid yang bermain, disusun ikut mata.
/// Mata = 100 setiap bintang + bonus masa setiap peringkat.
///
/// Jika Firebase dikonfigurasi, senarai diambil dalam talian (semua murid
/// di semua peranti); jika tidak / tiada internet, guna rekod dalam peranti.
class SkrinPapanMarkah extends StatefulWidget {
  const SkrinPapanMarkah({super.key});

  @override
  State<SkrinPapanMarkah> createState() => _SkrinPapanMarkahState();
}

class _SkrinPapanMarkahState extends State<SkrinPapanMarkah> {
  static const _pingat = [Color(0xFFF4B400), Color(0xFFA8B2BD), Color(0xFFC77B3A)];

  /// null = belum dimuat / tidak dapat disambung (guna rekod peranti).
  List<RekodMarkah>? _dalamTalian;
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    if (!PapanDalamTalian.dayakan) return;
    setState(() => _memuat = true);
    final s = await PapanDalamTalian.muat();
    if (!mounted) return;
    setState(() {
      _dalamTalian = s;
      _memuat = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    final talian = _dalamTalian != null;
    final senarai = _dalamTalian ?? k.papanMarkah.take(10).toList();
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
                const SizedBox(width: 10),
                Pil(
                  key: const ValueKey('status_papan'),
                  warna: talian ? W.hijauMuda : W.kuningPucat,
                  sempadan: 2,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(talian ? Icons.public_rounded : Icons.tablet_android_rounded,
                          size: 18, color: talian ? W.hijau : W.oren),
                      const SizedBox(width: 4),
                      Text(
                        _memuat
                            ? 'Memuat...'
                            : talian
                                ? 'Dalam talian · semua murid'
                                : 'Dalam peranti ini sahaja',
                        style: Fon.rumi(14),
                      ),
                    ],
                  ),
                ),
                if (PapanDalamTalian.dayakan && !_memuat) ...[
                  const SizedBox(width: 8),
                  Timbul(
                    width: 40,
                    height: 40,
                    radius: 12,
                    bayang: 3,
                    padding: EdgeInsets.zero,
                    label: 'Muat semula',
                    onTap: _muat,
                    child: const Icon(Icons.refresh_rounded, size: 24, color: W.dakwat),
                  ),
                ],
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
                                Text('Belum ada markah lagi.', style: Fon.rumi(19)),
                                Text('Log masuk dan tamatkan satu peringkat untuk masuk Papan Markah!',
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
