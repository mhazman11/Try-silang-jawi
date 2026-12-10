import 'package:flutter/material.dart';

import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';

/// Tetapan: bunyi, petunjuk, saiz huruf Jawi, mod guru, set semula.
class SkrinTetapan extends StatelessWidget {
  const SkrinTetapan({super.key});

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Pentas(
      redup: true,
      child: Center(
        child: Container(
          width: 560,
          padding: const EdgeInsets.fromLTRB(26, 14, 26, 18),
          decoration: kotak(warna: W.krim, radius: 26, sempadan: 4, bayang: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.settings_rounded, size: 30),
                  const SizedBox(width: 8),
                  Text('Tetapan', style: Fon.rumi(30, w: FontWeight.w800)),
                  const Spacer(),
                  Timbul(
                    width: 44,
                    height: 44,
                    radius: 22,
                    bayang: 3,
                    padding: EdgeInsets.zero,
                    label: 'Tutup',
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const Icon(Icons.close_rounded, size: 26),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _Suis(
                ikon: Icons.music_note_rounded,
                tajuk: 'Muzik latar',
                nilai: k.muzik,
                ubah: (v) => k.ubah(() => k.muzik = v),
              ),
              _Suis(
                ikon: Icons.volume_up_rounded,
                tajuk: 'Kesan bunyi',
                nilai: k.bunyi,
                ubah: (v) => k.ubah(() => k.bunyi = v),
              ),
              _Suis(
                ikon: Icons.lightbulb_rounded,
                tajuk: 'Butang petunjuk huruf',
                nilai: k.petunjuk,
                ubah: (v) => k.ubah(() => k.petunjuk = v),
              ),
              _Baris(
                ikon: Icons.text_fields_rounded,
                tajuk: 'Saiz huruf Jawi',
                hujung: SizedBox(
                  width: 230,
                  child: Row(
                    children: [
                      Text('ب', style: Fon.jawi(16, skala: false)),
                      Expanded(
                        child: Slider(
                          value: k.saizJawi,
                          min: 0.85,
                          max: 1.3,
                          divisions: 3,
                          activeColor: W.oren,
                          label: '${(k.saizJawi * 100).round()}%',
                          onChanged: (v) => k.ubah(() => k.saizJawi = v),
                        ),
                      ),
                      Text('ب', style: Fon.jawi(26, skala: false)),
                    ],
                  ),
                ),
              ),
              // Hanya cikgu (mod cikgu) boleh membuka semua peringkat.
              if (k.modCikgu)
                _Suis(
                  ikon: Icons.school_rounded,
                  tajuk: 'Mod guru (buka semua peringkat)',
                  nilai: k.modGuru,
                  ubah: (v) => k.ubah(() => k.modGuru = v),
                ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Timbul(
                    height: 48,
                    radius: 16,
                    warna: const Color(0xFFFFD4D4),
                    onTap: () => _sahSetSemula(context, k),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.restart_alt_rounded, color: W.merah),
                        const SizedBox(width: 6),
                        Text('Set semula kemajuan', style: Fon.rumi(17, c: W.merah)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Timbul(
                    height: 48,
                    radius: 16,
                    warna: W.kuning,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Text('Simpan', style: Fon.rumi(18, w: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sahSetSemula(BuildContext context, Kemajuan k) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: W.krim,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(width: 3)),
        title: Text('Set semula?', style: Fon.rumi(24, w: FontWeight.w800)),
        content: Text('Semua bintang dan peringkat yang telah ditamatkan akan dipadam.', style: Fon.rumi(16, w: FontWeight.w600)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Batal', style: Fon.rumi(16))),
          TextButton(
              onPressed: () => Navigator.pop(context, true), child: Text('Ya, set semula', style: Fon.rumi(16, c: W.merah))),
        ],
      ),
    );
    if (ya == true) k.setSemula();
  }
}

class _Baris extends StatelessWidget {
  const _Baris({required this.ikon, required this.tajuk, required this.hujung});

  final IconData ikon;
  final String tajuk;
  final Widget hujung;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: kotak(radius: 14, sempadan: 2.2),
      child: Row(
        children: [
          Icon(ikon, color: W.oren),
          const SizedBox(width: 10),
          Expanded(child: Text(tajuk, style: Fon.rumi(17))),
          hujung,
        ],
      ),
    );
  }
}

class _Suis extends StatelessWidget {
  const _Suis({required this.ikon, required this.tajuk, required this.nilai, required this.ubah});

  final IconData ikon;
  final String tajuk;
  final bool nilai;
  final ValueChanged<bool> ubah;

  @override
  Widget build(BuildContext context) {
    return _Baris(
      ikon: ikon,
      tajuk: tajuk,
      hujung: Switch(
        value: nilai,
        onChanged: ubah,
        activeThumbColor: Colors.white,
        activeTrackColor: W.hijau,
      ),
    );
  }
}
