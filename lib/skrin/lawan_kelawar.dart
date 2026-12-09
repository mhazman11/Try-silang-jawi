import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../bunyi.dart';
import '../data/bab2.dart';
import '../data/kandungan.dart';
import '../data/silang.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/cuaca.dart';
import '../widgets/grid_silang.dart';
import '../widgets/haiwan_bab2.dart';
import '../widgets/ui.dart';
import '../widgets/kunci.dart';
import '../widgets/watak_pengembara.dart';
import 'destinasi.dart';

/// Bab 2 peringkat 15: pertarungan dengan Raja Kelawar di sarang lahar.
/// Ejaan betul → suar cahaya menyilaukan Raja Kelawar; salah → kawanan
/// kelawar hinggap di petak grid (ketik untuk halau) dan nyawa berkurang.
class SkrinLawanKelawar extends StatefulWidget {
  const SkrinLawanKelawar({super.key});

  @override
  State<SkrinLawanKelawar> createState() => _SkrinLawanKelawarState();
}

// Kedudukan dalam panel pertarungan (928 x 228).
const _lebarPanel = 928.0, _tinggiPanel = 228.0;
const _budak = Offset(170, 150), _bos = Offset(760, 120);
const _saizBos = 210.0;

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

class _SkrinLawanKelawarState extends State<SkrinLawanKelawar> with TickerProviderStateMixin {
  late final AnimationController _serang =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  late final AnimationController _goyang =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _ombak = AnimationController(vsync: this, duration: const Duration(seconds: 3))
    ..repeat();

  final Peringkat p = senaraiPeringkatBab2.last;
  late Susunan _susunan;
  late LogikSilang _logik;
  late List<String> _papan;
  int _nyawa = 3;
  bool _menang = false, _kalah = false, _sibuk = false;
  KeadaanKelawar _keadaan = KeadaanKelawar.rehat;

  /// Petak yang dihinggapi kelawar (ketik untuk halau).
  Set<Sel> _kelawar = {};
  final _rawak = Random();

  final _saat = ValueNotifier<int>(0);
  Timer? _jam;
  Set<Sel> _salah = {};
  String _mesej = 'Eja dengan betul untuk menyilaukan Raja Kelawar dengan suar cahaya!';
  int _kilat = 0;

  int get _tenaga => p.kata.length - _logik.siap.length;

  @override
  void initState() {
    super.initState();
    _mula();
    Bunyi.suasana('suasana_gunung', pemilik: this);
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
    _kelawar = {};
    _keadaan = KeadaanKelawar.rehat;
    _mesej = 'Eja dengan betul untuk menyilaukan Raja Kelawar dengan suar cahaya!';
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
    if (s != null && _kelawar.contains(s)) {
      setState(() => _mesej = 'Ada kelawar di petak itu! Ketik petak untuk halau dahulu.');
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
      if (s != null) _kelawar = {..._kelawar}..remove(s);
      if (_logik.petunjuk()) _saat.value += dendaPetunjuk;
    });
  }

  void _tekanSel(Sel s) {
    if (_kunci) return;
    if (_kelawar.contains(s)) {
      setState(() {
        _kelawar = {..._kelawar}..remove(s);
        _mesej = 'Kelawar dihalau!';
      });
      Bunyi.kesan('kelawar', isipadu: 0.5);
      return;
    }
    setState(() {
      _salah = {};
      _logik.tekanSel(s);
    });
  }

  /// Kawanan kelawar hinggap pada [n] petak kosong perkataan yang belum siap.
  void _sembur(int n) {
    final calon = [
      for (final e in _susunan.milik.entries)
        if (!_logik.isian.containsKey(e.key) &&
            !_kelawar.contains(e.key) &&
            e.value.any((k) => !_logik.siap.contains(k)))
          e.key,
    ]..shuffle(_rawak);
    _kelawar = {..._kelawar, ...calon.take(n)};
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
      Bunyi.kesan('batu_pecah', isipadu: 0.7);
      setState(() {
        _kilat++;
        _sibuk = true;
        _mesej = 'Suar cahaya! ${p.kata[k].jawi} (${p.kata[k].rumi}) betul!';
      });
      Future.delayed(const Duration(milliseconds: 420), () {
        if (mounted) setState(() => _keadaan = KeadaanKelawar.kena);
      });
      await _serang.forward(from: 0);
      if (!mounted) return;
      if (_logik.semuaSiap) {
        final masa = _saat.value;
        setState(() {
          _keadaan = KeadaanKelawar.tewas;
          _mesej = 'Raja Kelawar jatuh ke dalam gua!';
        });
        await Future.delayed(const Duration(milliseconds: 2400));
        if (!mounted) return;
        _saat.value = masa;
        kem.tamatPeringkat(peringkatBosBab2, masa, bab: 2);
        setState(() {
          _menang = true;
          _sibuk = false;
        });
      } else {
        setState(() {
          _keadaan = KeadaanKelawar.rehat;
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
        _keadaan = KeadaanKelawar.serang;
        Bunyi.salah();
        Bunyi.kesan('kelawar');
        _mesej = 'Ejaan belum tepat! Kawanan kelawar menyerbu.';
      });
      _goyang.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() {
        _logik.buangSalah(_salah);
        _salah = {};
        _sembur(3);
        _keadaan = KeadaanKelawar.rehat;
        _sibuk = false;
        if (_nyawa <= 0) {
          _kalah = true;
        } else {
          _mesej = 'Halau kelawar (ketik petak gelap), betulkan ejaan dan cuba lagi!';
        }
      });
    }
  }

  void _pesan(String s) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 2), content: Text(s, style: Fon.rumi(16, c: Colors.white))));
  }

  @override
  Widget build(BuildContext context) {
    final kem = KemajuanScope.of(context);
    return Pentas(
      latar: latarCuaca(Cuaca.sarang),
      lapisan: KesanCuaca(cuaca: Cuaca.sarang, kilat: _kilat),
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
      decoration: kotak(radius: 22, sempadan: 3.5, bayang: 5, warna: const Color(0xFF3B1414)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(latarCuaca(Cuaca.sarang)!, fit: BoxFit.cover, alignment: const Alignment(0.4, -0.2)),
          ),
          Positioned.fill(child: ColoredBox(color: const Color(0x40200A0A))),
          Positioned.fill(child: KesanCuaca(cuaca: Cuaca.sarang, kilat: _kilat)),
          Positioned(
            left: _bos.dx - _saizBos / 2,
            top: _bos.dy - _saizBos / 2,
            child: WatakRajaKelawar(saiz: _saizBos, keadaan: _keadaan),
          ),
          // Tebing batu & pengembara memegang obor.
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
                    Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Tebing(_ombak.value)))),
                    Positioned(
                      left: _budak.dx - 90 + g + lunge,
                      top: _budak.dy - 128 + sin(o) * 2,
                      child: Transform.rotate(
                        angle: g * 0.006,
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
                              Positioned(
                                bottom: 70,
                                right: 30,
                                child: CustomPaint(size: const Size(30, 60), painter: _Obor(_ombak.value)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Suar(_serang.value)))),
                    if (_serang.value > 0.45 && _serang.value < 1)
                      Positioned(
                        left: _bos.dx - 20,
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
              warna: const Color(0xFFFEE2E2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Raja Kelawar ', style: Fon.rumi(13, c: const Color(0xFF7F1D1D))),
                  for (var i = 0; i < p.kata.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 18,
                      height: 12,
                      margin: const EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        color: i < _tenaga ? const Color(0xFFDC2626) : W.kelabuMuda,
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
          tutup: _kelawar,
          gayaTutup: GayaTutup.kelawar,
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
          decoration: kotak(warna: const Color(0xFFFFEDD5), radius: 14, sempadan: 2.5),
          child: kata == null
              ? const SizedBox.shrink()
              : Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              '${letakAktif!.no} ${letakAktif.menegak ? 'MENEGAK' : 'MENDATAR'} · ${letakAktif.panjang} huruf',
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
              warna: const Color(0xFFFDBA74),
              onTap: _semak,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.flashlight_on_rounded, color: Color(0xFF9A3412)),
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
          Text('Raja Kelawar Tewas!', style: Fon.rumi(32, w: FontWeight.w800, c: const Color(0xFF7F1D1D))),
          Text('Gua kembali aman. Kamu menguasai diftong, vokal berganding dan kata ganda.',
              textAlign: TextAlign.center, style: Fon.rumi(16, w: FontWeight.w600)),
          const GanjaranKunci(bab: 2),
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
                key: const ValueKey('butang_mahkota_kristal'),
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: () => pergi(context, const SkrinDestinasi(bab: 2), ganti: true),
                child: Text('Buka Mahkota Kristal', style: Fon.rumi(20, w: FontWeight.w800)),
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
          Text('Raja Kelawar Menang Kali Ini!', style: Fon.rumi(28, w: FontWeight.w800)),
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

/// Tebing batu gunung berapi tempat pengembara berdiri, dengan lahar berdenyut.
class _Tebing extends CustomPainter {
  _Tebing(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size s) {
    final lahar = Path()..moveTo(0, s.height);
    for (var x = 0.0; x <= s.width; x += 10) {
      lahar.lineTo(x, s.height - 22 + sin(x / 38 + v * 2 * pi) * 4);
    }
    lahar
      ..lineTo(s.width, s.height)
      ..close();
    canvas.drawPath(lahar,
        Paint()..color = Color.lerp(const Color(0xFFEA580C), const Color(0xFFFBBF24), (sin(v * 2 * pi) + 1) / 4)!);
    final batu = Path()
      ..moveTo(40, s.height)
      ..lineTo(58, s.height - 66)
      ..lineTo(110, s.height - 80)
      ..lineTo(250, s.height - 74)
      ..lineTo(292, s.height - 40)
      ..lineTo(305, s.height)
      ..close();
    canvas.drawPath(batu, Paint()..color = const Color(0xFF44403C));
    canvas.drawPath(
      batu,
      Paint()
        ..color = W.dakwat
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );
    final retak = Paint()
      ..color = const Color(0xFFF97316)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(120, s.height - 70), Offset(140, s.height - 40), retak);
    canvas.drawLine(Offset(200, s.height - 72), Offset(190, s.height - 30), retak);
  }

  @override
  bool shouldRepaint(_Tebing o) => o.v != v;
}

/// Obor kecil di tangan pengembara.
class _Obor extends CustomPainter {
  _Obor(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size s) {
    final kayu = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s.width / 2, s.height), Offset(s.width / 2, s.height * 0.42), kayu);
    final api = s.height * 0.3 + sin(v * 2 * pi * 6) * 3;
    final c = Offset(s.width / 2, s.height * 0.32);
    canvas.drawCircle(
        c,
        api * 0.9,
        Paint()
          ..color = const Color(0x55FDE047)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawOval(
        Rect.fromCenter(center: c, width: api * 0.8, height: api * 1.2), Paint()..color = const Color(0xFFF97316));
    canvas.drawOval(Rect.fromCenter(center: c + const Offset(0, 3), width: api * 0.4, height: api * 0.7),
        Paint()..color = const Color(0xFFFDE047));
  }

  @override
  bool shouldRepaint(_Obor o) => o.v != v;
}

/// Suar cahaya dari obor pengembara ke Raja Kelawar + letupan cahaya.
class _Suar extends CustomPainter {
  _Suar(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final mula = _budak + const Offset(45, -80), akhir = _bos + const Offset(-30, 0);

    if (t > 0.2 && t < 0.6) {
      final maju = _seg(t, 0.2, 0.36);
      final hujung = Offset.lerp(mula, akhir, maju)!;
      final arah = hujung - mula;
      final n = arah.distance == 0 ? Offset.zero : Offset(-arah.dy, arah.dx) / arah.distance;
      final lebar = 10 + maju * 34;
      final kon = Path()
        ..moveTo(mula.dx + n.dx * 6, mula.dy + n.dy * 6)
        ..lineTo(hujung.dx + n.dx * lebar, hujung.dy + n.dy * lebar)
        ..lineTo(hujung.dx - n.dx * lebar, hujung.dy - n.dy * lebar)
        ..lineTo(mula.dx - n.dx * 6, mula.dy - n.dy * 6)
        ..close();
      final pudar = 1 - _seg(t, 0.45, 0.6);
      canvas.drawPath(
          kon,
          Paint()
            ..color = const Color(0xFFFDE047).withValues(alpha: 0.55 * pudar)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
      canvas.drawLine(
          mula,
          hujung,
          Paint()
            ..color = Colors.white.withValues(alpha: pudar)
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round);
      canvas.drawCircle(mula, 16, Paint()..color = W.kuningMuda.withValues(alpha: 0.9 * pudar));
    }

    if (t > 0.42 && t < 0.9) {
      final e = Curves.easeOut.transform(_seg(t, 0.42, 0.9));
      canvas.drawCircle(akhir, 14 + e * 80, Paint()..color = const Color(0xFFFFF7AE).withValues(alpha: 0.6 * (1 - e)));
      final sinar = Paint()
        ..color = Colors.white.withValues(alpha: 1 - e)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 12; i++) {
        final a = i * pi / 6 + 0.2;
        final d = Offset(cos(a), sin(a));
        canvas.drawLine(akhir + d * (18 + e * 30), akhir + d * (30 + e * 66), sinar);
      }
    }
  }

  @override
  bool shouldRepaint(_Suar o) => o.t != t;
}
