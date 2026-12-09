import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../bunyi.dart';
import '../data/bab3.dart';
import '../data/kandungan.dart';
import '../data/silang.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/cuaca.dart';
import '../widgets/grid_silang.dart';
import '../widgets/gurita.dart';
import '../widgets/kunci.dart';
import '../widgets/ui.dart';
import '../widgets/watak_pengembara.dart';
import 'destinasi.dart';

/// Bab 3 peringkat 15: pertarungan dengan Raksasa Gurita di pelabuhan ribut.
/// Ejaan betul → pengembara melontar bola api ke gurita; salah → gurita menyembur dakwat
/// ke petak grid (ketik untuk lap) dan nyawa berkurang.
class SkrinLawanGurita extends StatefulWidget {
  const SkrinLawanGurita({super.key});

  @override
  State<SkrinLawanGurita> createState() => _SkrinLawanGuritaState();
}

// Kedudukan dalam panel pertarungan (928 x 228).
const _lebarPanel = 928.0, _tinggiPanel = 228.0;
const _budak = Offset(170, 150), _gurita = Offset(760, 120);
const _saizGurita = 210.0;

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

class _SkrinLawanGuritaState extends State<SkrinLawanGurita> with TickerProviderStateMixin {
  late final AnimationController _serang = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  late final AnimationController _goyang = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _ombak = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  final Peringkat p = senaraiPeringkatBab3.last;
  late Susunan _susunan;
  late LogikSilang _logik;
  late List<String> _papan;
  int _nyawa = 3;
  bool _menang = false, _kalah = false, _sibuk = false;
  KeadaanGurita _keadaan = KeadaanGurita.rehat;

  /// Petak yang disembur dakwat gurita (ketik untuk lap).
  Set<Sel> _dakwat = {};
  final _rawak = Random();

  final _saat = ValueNotifier<int>(0);
  Timer? _jam;
  Set<Sel> _salah = {};
  String _mesej = 'Eja kata serapan dengan betul untuk melontar bola api ke arah gurita!';
  final int _kilat = 0;

  int get _tenaga => p.kata.length - _logik.siap.length;

  @override
  void initState() {
    super.initState();
    _mula();
    Bunyi.suasana('suasana_laut', pemilik: this);
    _jam = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _menang || _kalah) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      _saat.value++;
    });
  }

  void _mula() {
    final kata = [for (final k in p.kata) k.huruf];
    _susunan = susun(kata, maxLajur: p.maxLajur, maxBaris: p.maxBaris)!;
    _logik = LogikSilang(_susunan, kata)..seterusnya();
    _papan = papanHuruf(p.kata, jumlah: 16);
    _nyawa = 3;
    _saat.value = 0;
    _menang = false;
    _kalah = false;
    _sibuk = false;
    _salah = {};
    _dakwat = {};
    _keadaan = KeadaanGurita.rehat;
    _mesej = 'Eja kata serapan dengan betul untuk melontar bola api ke arah gurita!';
    _serang.value = 0;
    _goyang.value = 0;
  }

  @override
  void dispose() {
    Bunyi.lepasSuasana(this);
    _jam?.cancel();
    _saat.dispose();
    _serang.dispose();
    _goyang.dispose();
    _ombak.dispose();
    super.dispose();
  }

  bool get _kunci => _sibuk || _menang || _kalah;

  Sel? get _petakSeterusnya {
    final k = _logik.aktif;
    if (k == null) return null;
    for (final s in _logik.selKata(k)) {
      if (!_logik.isian.containsKey(s)) return s;
    }
    return null;
  }

  void _taip(String h) {
    if (_kunci) return;
    final s = _petakSeterusnya;
    if (s != null && _dakwat.contains(s)) {
      setState(() => _mesej = 'Petak itu kena dakwat! Ketik petak untuk lap dahulu.');
      return;
    }
    setState(() {
      _salah = {};
      _logik.taip(h);
    });
  }

  void _padam() {
    if (_kunci) return;
    setState(() {
      _salah = {};
      _logik.padam();
    });
  }

  void _petunjuk() {
    if (_kunci || _logik.aktif == null) return;
    final s = _petakSeterusnya;
    setState(() {
      if (s != null) _dakwat = {..._dakwat}..remove(s);
      if (_logik.petunjuk()) _saat.value += dendaPetunjuk;
    });
  }

  void _tekanSel(Sel s) {
    if (_kunci) return;
    if (_dakwat.contains(s)) {
      setState(() {
        _dakwat = {..._dakwat}..remove(s);
        _mesej = 'Dakwat dilap!';
      });
      return;
    }
    setState(() {
      _salah = {};
      _logik.tekanSel(s);
    });
  }

  /// Gurita menyembur dakwat ke [n] petak kosong perkataan yang belum siap.
  void _sembur(int n) {
    final calon = [
      for (final e in _susunan.milik.entries)
        if (!_logik.isian.containsKey(e.key) && !_dakwat.contains(e.key) && e.value.any((k) => !_logik.siap.contains(k)))
          e.key,
    ]..shuffle(_rawak);
    _dakwat = {..._dakwat, ...calon.take(n)};
  }

  Future<void> _semak() async {
    if (_kunci) return;
    final k = _logik.aktif;
    if (k == null) return;
    if (!_logik.penuh(k)) {
      _pesan('Isi semua petak perkataan ini dahulu.');
      return;
    }
    final kem = KemajuanScope.baca(context);
    final hasil = _logik.semak();
    if (hasil.betul) {
      Bunyi.betul();
      Bunyi.kesan('lahar', isipadu: 0.8);
      setState(() {
        _sibuk = true;
        _mesej = 'Bola api! ${p.kata[k].jawi} (${p.kata[k].rumi}) betul!';
      });
      Future.delayed(const Duration(milliseconds: 420), () {
        if (mounted) setState(() => _keadaan = KeadaanGurita.kena);
      });
      await _serang.forward(from: 0);
      if (!mounted) return;
      if (_logik.semuaSiap) {
        final masa = _saat.value;
        setState(() {
          _keadaan = KeadaanGurita.tewas;
          _mesej = 'Raksasa Gurita tenggelam ke dasar laut!';
        });
        await Future.delayed(const Duration(milliseconds: 2400));
        if (!mounted) return;
        _saat.value = masa;
        kem.tamatPeringkat(peringkatBosBab3, masa, bab: 3);
        setState(() {
          _menang = true;
          _sibuk = false;
        });
        // Bos terakhir: jika 3 kunci sudah lengkap, peti harta karun terus dibuka.
        if (kem.petiBoleh) {
          await Future.delayed(const Duration(milliseconds: 1600));
          if (mounted && _menang) bukaPetiHarta(context);
        }
      } else {
        setState(() {
          _keadaan = KeadaanGurita.rehat;
          _logik.seterusnya();
          _sibuk = false;
          _mesej = 'Bagus! Eja perkataan seterusnya.';
        });
      }
    } else {
      setState(() {
        _sibuk = true;
        _salah = hasil.salah;
        _nyawa--;
        _keadaan = KeadaanGurita.serang;
        Bunyi.salah();
        _mesej = 'Ejaan belum tepat! Gurita menyembur dakwat.';
      });
      _goyang.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() {
        _logik.buangSalah(_salah);
        _salah = {};
        _sembur(3);
        _keadaan = KeadaanGurita.rehat;
        _sibuk = false;
        if (_nyawa <= 0) {
          _kalah = true;
        } else {
          _mesej = 'Lap dakwat (ketik petak hitam), betulkan ejaan dan cuba lagi!';
        }
      });
    }
  }

  void _pesan(String s) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(duration: const Duration(seconds: 2), content: Text(s, style: Fon.rumi(16, c: Colors.white))));
  }

  @override
  Widget build(BuildContext context) {
    final kem = KemajuanScope.of(context);
    return Pentas(
      latar: latarCuaca(Cuaca.laut),
      lapisan: KesanCuaca(cuaca: Cuaca.laut, kilat: _kilat),
      child: Stack(
        children: [
          Positioned(top: 8, left: 16, width: _lebarPanel, height: _tinggiPanel, child: _panelPertarungan()),
          Positioned(top: 244, left: 16, width: 400, bottom: 8, child: _kadGrid()),
          Positioned(top: 244, left: 428, right: 16, bottom: 8, child: _kawalan(kem)),
          if (_menang) _popMenang(context),
          if (_kalah) _popKalah(context),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Pertarungan

  Widget _panelPertarungan() {
    return Container(
      decoration: kotak(radius: 22, sempadan: 3.5, bayang: 5, warna: const Color(0xFF24476B)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(latarCuaca(Cuaca.laut)!, fit: BoxFit.cover, alignment: const Alignment(0.4, -0.2)),
          ),
          Positioned.fill(child: ColoredBox(color: const Color(0x40141B3A))),
          Positioned.fill(child: KesanCuaca(cuaca: Cuaca.laut, kilat: _kilat)),
          Positioned(
            left: _gurita.dx - _saizGurita / 2,
            top: _gurita.dy - _saizGurita / 2,
            child: WatakGurita(saiz: _saizGurita, keadaan: _keadaan),
          ),
          // Ombak & bot pengembara.
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_ombak, _goyang, _serang]),
              builder: (context, _) {
                final o = _ombak.value * 2 * pi;
                final g = _goyang.isAnimating ? sin(_goyang.value * pi * 8) * 10 * (1 - _goyang.value) : 0.0;
                final lunge = sin(_seg(_serang.value, 0, 0.5) * pi) * 30;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Ombak(_ombak.value)))),
                    Positioned(
                      left: _budak.dx - 90 + g + lunge,
                      top: _budak.dy - 120 + sin(o) * 5,
                      child: Transform.rotate(
                        angle: sin(o) * 0.04 + g * 0.006,
                        child: SizedBox(
                          width: 180,
                          height: 170,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Positioned(
                                bottom: 34,
                                child: _menang
                                    ? Image.asset('assets/images/budak_sorak.png', height: 120)
                                    : const WatakPengembara(lebar: 88),
                              ),
                              const Positioned(bottom: 0, child: CustomPaint(size: Size(180, 52), painter: _Bot())),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _BolaApi(_serang.value)))),
                    if (_serang.value > 0.45 && _serang.value < 1)
                      Positioned(
                        left: _gurita.dx - 20,
                        top: 26 - _seg(_serang.value, 0.45, 1) * 30,
                        child: Opacity(
                          opacity: 1 - _seg(_serang.value, 0.8, 1),
                          child: Text('−1', style: Fon.rumi(40, w: FontWeight.w800, c: const Color(0xFFFDE047))),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          // HUD.
          Positioned(
            top: 10,
            left: 10,
            child: Row(
              children: [
                const ButangKembali(label: 'Kembali ke peta'),
                const SizedBox(width: 8),
                Pil(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Pengembara ', style: Fon.rumi(13)),
                      BarisHati(nyawa: _nyawa, saiz: 18),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PilMasa(saat: _saat),
              ],
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Pil(
              warna: const Color(0xFFEDE9FE),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Raksasa Gurita ', style: Fon.rumi(13, c: const Color(0xFF5B21B6))),
                  for (var i = 0; i < p.kata.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 18,
                      height: 12,
                      margin: const EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        color: i < _tenaga ? const Color(0xFFA855F7) : W.kelabuMuda,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: W.dakwat, width: 1.5),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 64,
            left: 300,
            right: 300,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Container(
                  key: ValueKey(_mesej),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: kotak(warna: W.krim, radius: 14, sempadan: 2.5),
                  child: Text(_mesej, textAlign: TextAlign.center, style: Fon.rumi(14)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Silang kata

  Widget _kadGrid() {
    return Container(
      decoration: kotak(warna: W.krimPutih, radius: 20, sempadan: 3.5, bayang: 5),
      padding: const EdgeInsets.all(10),
      child: Center(
        child: GridSilang(
          susunan: _susunan,
          isian: _logik.isian,
          siap: _logik.siap,
          aktif: _logik.aktif,
          salah: _salah,
          lebarMaks: 366,
          tinggiMaks: 254,
          saizMaks: 46,
          tutup: _dakwat,
          gayaTutup: GayaTutup.dakwat,
          onTapSel: _tekanSel,
        ),
      ),
    );
  }

  Widget _kawalan(Kemajuan kem) {
    final aktif = _logik.aktif;
    final urutan = [..._susunan.letak]..sort((a, b) => a.no != b.no ? a.no.compareTo(b.no) : (a.menegak ? 1 : -1));
    final letakAktif = aktif == null ? null : _susunan.letakKata(aktif);
    final kata = aktif == null ? null : p.kata[aktif];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final l in urutan)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Timbul(
                  key: ValueKey('cip_${l.kata}'),
                  height: 34,
                  radius: 999,
                  bayang: 2,
                  sempadan: 2.2,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  warna: _logik.siap.contains(l.kata) ? W.hijauMuda : (aktif == l.kata ? W.kuning : Colors.white),
                  onTap: _logik.siap.contains(l.kata) || _kunci ? null : () => setState(() => _logik.pilihKata(l.kata)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_logik.siap.contains(l.kata))
                        const Padding(
                          padding: EdgeInsets.only(right: 3),
                          child: Icon(Icons.check_rounded, size: 16, color: W.hijau),
                        ),
                      Text('${l.no} ${l.menegak ? '↓' : '←'}', style: Fon.rumi(14)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: kotak(warna: const Color(0xFFEDE9FE), radius: 14, sempadan: 2.5),
          child: kata == null
              ? const SizedBox.shrink()
              : Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${letakAktif!.no} ${letakAktif.menegak ? 'MENEGAK' : 'MENDATAR'} · ${letakAktif.panjang} huruf',
                              style: Fon.rumi(11, w: FontWeight.w800, c: W.kelabu, h: 1.1)),
                          Text(kata.rumi, style: Fon.rumi(20, w: FontWeight.w800, c: W.oren, h: 1.1)),
                          Text(kata.ayat.replaceAll('___', '_____'),
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: Fon.rumi(12, w: FontWeight.w600, h: 1.2)),
                        ],
                      ),
                    ),
                    Text(_logik.ejaan(aktif!).isEmpty ? '…' : _logik.ejaan(aktif),
                        textDirection: TextDirection.rtl, style: Fon.jawi(26, h: 1.4, skala: false)),
                  ],
                ),
        ),
        const Spacer(),
        PapanHuruf(huruf: _papan, onHuruf: _taip, onPadam: _padam, saiz: 52, lebar: 516),
        const SizedBox(height: 8),
        Row(
          children: [
            if (kem.petunjuk)
              Timbul(
                height: 44,
                radius: 14,
                onTap: _petunjuk,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lightbulb_rounded, color: W.emas, size: 20),
                    const SizedBox(width: 4),
                    Text('Petunjuk +${dendaPetunjuk}s', style: Fon.rumi(15)),
                  ],
                ),
              ),
            const Spacer(),
            Timbul(
              key: const ValueKey('butang_serang'),
              width: 215,
              height: 44,
              radius: 14,
              warna: const Color(0xFFC4B5FD),
              onTap: _semak,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.flash_on_rounded, color: Color(0xFF5B21B6)),
                  const SizedBox(width: 4),
                  Text('Semak & Serang!', style: Fon.rumi(17, w: FontWeight.w800)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Pop-up

  Widget _popMenang(BuildContext context) {
    return PopUp(
      lebar: 520,
      warna: W.kuningPucat,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/budak_sorak.png', height: 72),
          Text('Raksasa Gurita Tewas!', style: Fon.rumi(32, w: FontWeight.w800, c: const Color(0xFF5B21B6))),
          Text('Laut kembali tenang. Kamu menguasai kata serapan Inggeris dan Arab.',
              textAlign: TextAlign.center, style: Fon.rumi(16, w: FontWeight.w600)),
          const GanjaranKunci(bab: 3),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Pil(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: W.emas, size: 22),
                    Text(' +1  ·  Masa ${formatMasa(_saat.value)}', style: Fon.rumi(17)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Pil(
                warna: W.kuningMuda,
                child: Text('Jumlah ${KemajuanScope.of(context).mata} mata', style: Fon.rumi(17, w: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Timbul(
                height: 52,
                radius: 16,
                onTap: () => setState(_mula),
                child: Text('Main Semula', style: Fon.rumi(19)),
              ),
              const SizedBox(width: 12),
              Timbul(
                key: const ValueKey('butang_menara_harta'),
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: () => pergi(context, const SkrinDestinasi(bab: 3), ganti: true),
                child: Text('Buka Menara Harta', style: Fon.rumi(20, w: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _popKalah(BuildContext context) {
    return PopUp(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.heart_broken_rounded, size: 50, color: W.merah),
          Text('Gurita Menang Kali Ini!', style: Fon.rumi(28, w: FontWeight.w800)),
          Text('Nyawa habis. Baca semula nota, kemudian cuba lagi!', style: Fon.rumi(17, w: FontWeight.w600)),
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
                child: Text('Cuba Lagi', style: Fon.rumi(19, w: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Ombak laut di bahagian bawah panel.
class _Ombak extends CustomPainter {
  _Ombak(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size s) {
    for (var lapis = 0; lapis < 2; lapis++) {
      final y0 = s.height - 58 + lapis * 22;
      final p = Path()..moveTo(0, s.height);
      for (var x = 0.0; x <= s.width; x += 8) {
        p.lineTo(x, y0 + sin(x / 46 + v * 2 * pi * (lapis.isEven ? 1 : -1)) * 7);
      }
      p
        ..lineTo(s.width, s.height)
        ..close();
      canvas.drawPath(p, Paint()..color = lapis == 0 ? const Color(0xE62F6A94) : const Color(0xF21E4F78));
      canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0x99BAE6FD)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_Ombak o) => o.v != v;
}

/// Bot kayu pengembara.
class _Bot extends CustomPainter {
  const _Bot();

  @override
  void paint(Canvas canvas, Size s) {
    final badan = Path()
      ..moveTo(4, 8)
      ..lineTo(s.width - 4, 8)
      ..lineTo(s.width - 26, s.height - 4)
      ..lineTo(26, s.height - 4)
      ..close();
    canvas.drawPath(badan, Paint()..color = const Color(0xFFB45309));
    canvas.drawPath(
      badan,
      Paint()
        ..color = W.dakwat
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawLine(const Offset(16, 20), Offset(s.width - 16, 20), Paint()
      ..color = const Color(0xFFFCD34D)
      ..strokeWidth = 5);
  }

  @override
  bool shouldRepaint(_Bot o) => false;
}

/// Bola api: pengembara mengumpul api di tangan, melontar bola api berekor
/// nyala ke arah gurita, kemudian letupan api + bara + asap.
class _BolaApi extends CustomPainter {
  _BolaApi(this.t);
  final double t;

  static const _kuning = Color(0xFFFFE066), _oren = Color(0xFFFF8A1F), _merah = Color(0xFFE5361B);

  /// Lengkung lontaran (naik sedikit kemudian turun ke gurita).
  static Offset _laluan(Offset a, Offset b, double f) {
    final atas = Offset((a.dx + b.dx) / 2, min(a.dy, b.dy) - 70);
    final u = 1 - f;
    return a * (u * u) + atas * (2 * u * f) + b * (f * f);
  }

  void _nyala(Canvas canvas, Offset c, double r, {double legap = 1}) {
    canvas.drawCircle(
        c,
        r * 1.9,
        Paint()
          ..color = _oren.withValues(alpha: 0.35 * legap)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.8));
    canvas.drawCircle(c, r, Paint()..color = _merah.withValues(alpha: legap));
    canvas.drawCircle(c + Offset(-r * 0.1, -r * 0.1), r * 0.72, Paint()..color = _oren.withValues(alpha: legap));
    canvas.drawCircle(c + Offset(-r * 0.2, -r * 0.2), r * 0.42, Paint()..color = _kuning.withValues(alpha: legap));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final tangan = _budak + const Offset(40, -70), sasaran = _gurita + const Offset(-30, 0);

    // 1. Api terkumpul di tangan pengembara.
    if (t < 0.24) {
      final f = _seg(t, 0, 0.2);
      _nyala(canvas, tangan, 6 + f * 12 + sin(t * 90) * 1.5);
      for (var i = 0; i < 6; i++) {
        final a = i * pi / 3 + t * 20;
        final d = 30 * (1 - f);
        canvas.drawCircle(tangan + Offset(cos(a), sin(a)) * d, 3, Paint()..color = _kuning.withValues(alpha: f));
      }
    }

    // 2. Bola api terbang dengan ekor nyala.
    if (t >= 0.2 && t < 0.46) {
      final f = Curves.easeIn.transform(_seg(t, 0.2, 0.44));
      final r = Random(3);
      for (var i = 12; i >= 1; i--) {
        final g = (f - i * 0.028).clamp(0.0, 1.0);
        final p = _laluan(tangan, sasaran, g) + Offset((r.nextDouble() - 0.5) * 10, (r.nextDouble() - 0.5) * 10);
        _nyala(canvas, p, 16 * (1 - i / 14), legap: 0.85 * (1 - i / 13));
      }
      final kepala = _laluan(tangan, sasaran, f);
      _nyala(canvas, kepala, 19 + sin(t * 120) * 1.5);
      // Lidah api berkelip di hadapan bola.
      final lidah = Path()
        ..moveTo(kepala.dx + 18, kepala.dy)
        ..quadraticBezierTo(kepala.dx, kepala.dy - 26, kepala.dx - 20, kepala.dy - 8)
        ..quadraticBezierTo(kepala.dx - 4, kepala.dy, kepala.dx - 20, kepala.dy + 8)
        ..quadraticBezierTo(kepala.dx, kepala.dy + 26, kepala.dx + 18, kepala.dy)
        ..close();
      canvas.drawPath(lidah, Paint()..color = _kuning.withValues(alpha: 0.55));
    }

    // 3. Letupan api di gurita.
    if (t > 0.42 && t < 0.98) {
      final e = Curves.easeOut.transform(_seg(t, 0.42, 0.95));
      canvas.drawCircle(
          sasaran,
          20 + e * 80,
          Paint()
            ..color = _oren.withValues(alpha: 0.55 * (1 - e))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
      _nyala(canvas, sasaran, (28 + e * 26) * (1 - e * 0.7), legap: 1 - e);
      // Bara berterbangan.
      final r = Random(11);
      for (var i = 0; i < 16; i++) {
        final a = r.nextDouble() * 2 * pi;
        final laju = 50 + r.nextDouble() * 70;
        final p = sasaran + Offset(cos(a), sin(a)) * laju * e + Offset(0, 40 * e * e);
        canvas.drawCircle(p, 3.5 * (1 - e) + 1, Paint()..color = (i.isEven ? _kuning : _oren).withValues(alpha: 1 - e));
      }
      // Asap.
      for (var i = 0; i < 5; i++) {
        final p = sasaran + Offset(-30 + i * 15, -20 - e * 50 - i * 4);
        canvas.drawCircle(p, 10 + e * 16, Paint()..color = Color.fromRGBO(80, 72, 80, 0.4 * e * (1 - e) * 2));
      }
    }
  }

  @override
  bool shouldRepaint(_BolaApi o) => o.t != t;
}
