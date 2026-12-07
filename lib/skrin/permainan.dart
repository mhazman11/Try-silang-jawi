import 'package:flutter/material.dart';

import '../data/kandungan.dart';
import '../data/silang.dart';
import '../bunyi.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/grid_silang.dart';
import '../widgets/panel_petunjuk.dart';
import '../widgets/ui.dart';
import 'halangan.dart';

enum _Pop { tiada, betul, salah, kalah, menang }

/// Skrin permainan silang kata untuk peringkat 1–14.
class SkrinPermainan extends StatefulWidget {
  const SkrinPermainan({super.key, required this.peringkat});

  final Peringkat peringkat;

  @override
  State<SkrinPermainan> createState() => _SkrinPermainanState();
}

class _SkrinPermainanState extends State<SkrinPermainan> {
  late Susunan _susunan;
  late LogikSilang _logik;
  late List<String> _papan;
  int _nyawa = 3;
  int _bintangDapat = 0;
  _Pop _pop = _Pop.tiada;
  int? _kataTerakhir;
  Set<Sel> _salah = {};
  bool _halanganSelesai = false;

  Peringkat get p => widget.peringkat;

  /// Halangan muncul di peringkat 3 dan 9 (penanda kuning pada peta).
  bool get _adaHalangan => peringkatHalangan.containsKey(p.no);

  @override
  void initState() {
    super.initState();
    _mula();
  }

  void _mula() {
    final kata = [for (final k in p.kata) k.huruf];
    _susunan = susun(kata)!;
    _logik = LogikSilang(_susunan, kata)..seterusnya();
    _papan = papanHuruf(p.kata);
    _nyawa = 3;
    _bintangDapat = 0;
    _pop = _Pop.tiada;
    _salah = {};
    _halanganSelesai = false;
  }

  void _taip(String h) {
    if (_pop != _Pop.tiada) return;
    setState(() {
      _salah = {};
      _logik.taip(h);
    });
  }

  void _padam() {
    if (_pop != _Pop.tiada) return;
    setState(() {
      _salah = {};
      _logik.padam();
    });
  }

  void _petunjuk() {
    final k = KemajuanScope.baca(context);
    if (_logik.aktif == null) return;
    if (k.bintang < 5) {
      _pesan('Perlu sekurang-kurangnya 5 bintang untuk petunjuk.');
      return;
    }
    setState(() {
      if (_logik.petunjuk()) k.tambahBintang(-5);
    });
  }

  void _semak() {
    final k = _logik.aktif;
    if (k == null) return;
    if (!_logik.penuh(k)) {
      _pesan('Isi semua petak perkataan ini dahulu.');
      return;
    }
    final hasil = _logik.semak();
    setState(() {
      _kataTerakhir = k;
      if (hasil.betul) {
        KemajuanScope.baca(context).tambahBintang(10);
        _bintangDapat += 10;
        _pop = _Pop.betul;
        Bunyi.betul();
      } else {
        _salah = hasil.salah;
        _nyawa--;
        _pop = _nyawa <= 0 ? _Pop.kalah : _Pop.salah;
        Bunyi.salah();
      }
    });
  }

  Future<void> _teruskan() async {
    setState(() => _pop = _Pop.tiada);
    if (_logik.semuaSiap) {
      KemajuanScope.baca(context).tamatPeringkat(p.no, _nyawa);
      setState(() => _pop = _Pop.menang);
      return;
    }
    _logik.seterusnya();
    if (_adaHalangan && !_halanganSelesai && _logik.siap.length == 2) {
      _halanganSelesai = true;
      final lulus = await pergi<bool>(context, SkrinHalangan(soalan: senaraiHalangan[peringkatHalangan[p.no]!]));
      if (!mounted) return;
      if (lulus == true) {
        KemajuanScope.baca(context).tambahBintang(5);
        _bintangDapat += 5;
      }
    }
    setState(() {});
  }

  void _baiki() {
    setState(() {
      _logik.buangSalah(_salah);
      _salah = {};
      _pop = _Pop.tiada;
    });
  }

  void _pesan(String s) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(duration: const Duration(seconds: 2), content: Text(s, style: Fon.rumi(16, c: Colors.white))));
  }

  @override
  Widget build(BuildContext context) {
    final kem = KemajuanScope.of(context);
    final aktif = _logik.aktif;
    return Pentas(
      child: Stack(
        children: [
          // Bar atas.
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Row(
              children: [
                const ButangKembali(label: 'Kembali ke peta'),
                const SizedBox(width: 12),
                Pil(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
                  child: Text('Peringkat ${p.no} / $peringkatBos · ${p.namaTahap}', style: Fon.rumi(20, w: FontWeight.w800)),
                ),
                const SizedBox(width: 8),
                Pil(warna: W.kuningPucat, sempadan: 2, child: Text(p.fokus, style: Fon.rumi(13))),
                const Spacer(),
                Pil(child: BarisHati(nyawa: _nyawa)),
                const SizedBox(width: 8),
                PilBintang(bintang: kem.bintang),
              ],
            ),
          ),
          // Grid.
          Positioned(
            top: 68,
            left: 16,
            width: 462,
            bottom: 14,
            child: Container(
              decoration: kotak(warna: W.krimPutih, radius: 22, sempadan: 3.5, bayang: 6),
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: GridSilang(
                        susunan: _susunan,
                        isian: _logik.isian,
                        siap: _logik.siap,
                        aktif: aktif,
                        salah: _salah,
                        // Ruang dalam kad: 462 − 2×14 padding − 2×3.5 garis = 427.
                        lebarMaks: 420,
                        tinggiMaks: 340,
                        saizMaks: 50,
                        onTapSel: (s) => setState(() {
                          _salah = {};
                          _logik.tekanSel(s);
                        }),
                      ),
                    ),
                  ),
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: kotak(warna: W.kuningPucat, radius: 14, sempadan: 2),
                    child: Row(
                      children: [
                        Text('Ejaan kamu:', style: Fon.rumi(15)),
                        const Spacer(),
                        if (aktif != null)
                          Text(_logik.ejaan(aktif).isEmpty ? '…' : _logik.ejaan(aktif),
                              textDirection: TextDirection.rtl, style: Fon.jawi(26, h: 1.5, skala: false)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Petunjuk + papan huruf.
          Positioned(
            top: 68,
            left: 494,
            right: 16,
            bottom: 14,
            child: Column(
              children: [
                PanelPetunjuk(
                  susunan: _susunan,
                  kata: p.kata,
                  siap: _logik.siap,
                  aktif: aktif,
                  padat: true,
                  onPilih: (k) => setState(() {
                    _salah = {};
                    _logik.pilihKata(k);
                  }),
                ),
                const Spacer(),
                // Kekunci besar (56 px) supaya mudah ditekan oleh murid.
                PapanHuruf(huruf: _papan, onHuruf: _taip, onPadam: _padam, saiz: 56, lebar: 450),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (kem.petunjuk)
                      Timbul(
                        key: const ValueKey('butang_petunjuk'),
                        height: 50,
                        radius: 16,
                        warna: Colors.white,
                        onTap: _petunjuk,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lightbulb_rounded, color: W.emas),
                            const SizedBox(width: 4),
                            Text('Petunjuk −5★', style: Fon.rumi(16)),
                          ],
                        ),
                      ),
                    const Spacer(),
                    Timbul(
                      key: const ValueKey('butang_semak'),
                      width: 170,
                      height: 50,
                      radius: 16,
                      warna: W.kuning,
                      onTap: _semak,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: W.hijau),
                          const SizedBox(width: 6),
                          Text('Semak', style: Fon.rumi(20, w: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_pop != _Pop.tiada) _popUp(context),
        ],
      ),
    );
  }

  Widget _popUp(BuildContext context) {
    switch (_pop) {
      case _Pop.betul:
        final k = p.kata[_kataTerakhir!];
        return PopUp(
          warna: W.hijauMuda,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration_rounded, size: 46, color: W.hijau),
              Text('Betul! Hebat!', style: Fon.rumi(32, w: FontWeight.w800, c: W.hijau)),
              Text(k.jawi, textDirection: TextDirection.rtl, style: Fon.jawi(48, h: 1.5)),
              Text('${k.rumi}  =  ${k.pecahan}', style: Fon.rumi(20)),
              const SizedBox(height: 6),
              Pil(
                warna: W.kuningPucat,
                child: Text('+10 ★', style: Fon.rumi(20, w: FontWeight.w800, c: W.oren)),
              ),
              const SizedBox(height: 14),
              Timbul(
                key: const ValueKey('butang_teruskan'),
                width: 200,
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: _teruskan,
                child: Text('Teruskan', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
            ],
          ),
        );
      case _Pop.salah:
        return PopUp(
          warna: const Color(0xFFFFE6E6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sentiment_dissatisfied_rounded, size: 46, color: W.merah),
              Text('Alamak, belum tepat!', style: Fon.rumi(30, w: FontWeight.w800, c: W.merah)),
              const SizedBox(height: 4),
              BarisHati(nyawa: _nyawa, saiz: 30),
              const SizedBox(height: 8),
              Text('Petak berwarna merah ada huruf yang salah.\nIngat: imbuhan ditulis bersambung dengan kata dasar.',
                  textAlign: TextAlign.center, style: Fon.rumi(16, w: FontWeight.w600)),
              const SizedBox(height: 14),
              Timbul(
                key: const ValueKey('butang_baiki'),
                width: 200,
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: _baiki,
                child: Text('Cuba Lagi', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
            ],
          ),
        );
      case _Pop.kalah:
        return PopUp(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.heart_broken_rounded, size: 50, color: W.merah),
              Text('Nyawa habis!', style: Fon.rumi(32, w: FontWeight.w800)),
              Text('Jangan putus asa. Cuba sekali lagi ya!', style: Fon.rumi(17, w: FontWeight.w600)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Timbul(
                    height: 50,
                    radius: 16,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Text('Ke Peta', style: Fon.rumi(19)),
                  ),
                  const SizedBox(width: 12),
                  Timbul(
                    height: 50,
                    radius: 16,
                    warna: W.kuning,
                    onTap: () => setState(_mula),
                    child: Text('Ulang Peringkat', style: Fon.rumi(19, w: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        );
      case _Pop.menang:
        return PopUp(
          lebar: 480,
          warna: W.kuningPucat,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Peringkat ${p.no} Selesai!', style: Fon.rumi(32, w: FontWeight.w800)),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var b = 0; b < 3; b++)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 400 + b * 220),
                      curve: Curves.elasticOut,
                      builder: (context, s, c) => Transform.scale(scale: s, child: c),
                      child: Icon(Icons.star_rounded, size: b == 1 ? 72 : 56, color: b < _nyawa ? W.emas : W.kelabuMuda),
                    ),
                ],
              ),
              Text('Kamu kumpul $_bintangDapat ★ dalam peringkat ini.', style: Fon.rumi(17, w: FontWeight.w600)),
              const SizedBox(height: 16),
              Timbul(
                key: const ValueKey('butang_ke_peta'),
                width: 220,
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: () => Navigator.of(context).maybePop(),
                child: Text('Ke Peta', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
            ],
          ),
        );
      case _Pop.tiada:
        return const SizedBox.shrink();
    }
  }
}
