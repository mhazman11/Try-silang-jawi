import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/kandungan.dart';
import '../data/silang.dart';
import '../bunyi.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/cuaca.dart';
import '../widgets/grid_silang.dart';
import '../widgets/ui.dart';
import '../widgets/kunci.dart';
import '../widgets/watak_pengembara.dart';
import 'destinasi.dart';

/// Peringkat 15: pertarungan dengan Kapten Lanun.
/// Setiap ejaan betul → serangan kilat; salah → lanun menyerang balas.
class SkrinLawanBos extends StatefulWidget {
  const SkrinLawanBos({super.key});

  @override
  State<SkrinLawanBos> createState() => _SkrinLawanBosState();
}

// Kedudukan dalam panel pertarungan (928 x 228).
const _lebarPanel = 928.0, _tinggiPanel = 228.0;
const _budak = Offset(150, 136), _lanun = Offset(772, 136);

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

class _SkrinLawanBosState extends State<SkrinLawanBos> with TickerProviderStateMixin {
  late final AnimationController _serang = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  late final AnimationController _balas = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _tewas = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  late final AnimationController _apung = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
    ..repeat();

  final Peringkat p = senaraiPeringkat.last;
  late Susunan _susunan;
  late LogikSilang _logik;
  late List<String> _papan;
  int _nyawa = 3;
  bool _menang = false, _kalah = false, _sibuk = false;

  /// Jam randik pertarungan (berhenti selepas menang / kalah).
  final _saat = ValueNotifier<int>(0);
  Timer? _jam;
  Set<Sel> _salah = {};
  String _mesej = 'Eja perkataan dengan betul untuk menyerang!';

  /// Naik setiap serangan kilat → kilatan putih pada langit ribut.
  int _kilat = 0;

  int get _tenaga => p.kata.length - _logik.siap.length;

  @override
  void initState() {
    super.initState();
    _mula();
    Bunyi.suasana('hujan', pemilik: this);
    _jam = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _menang || _kalah) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      _saat.value++;
    });
  }

  void _mula() {
    final kata = [for (final k in p.kata) k.huruf];
    _susunan = susun(kata)!;
    _logik = LogikSilang(_susunan, kata)..seterusnya();
    _papan = papanHuruf(p.kata, jumlah: 16);
    _nyawa = 3;
    _saat.value = 0;
    _menang = false;
    _kalah = false;
    _sibuk = false;
    _salah = {};
    _mesej = 'Eja perkataan dengan betul untuk menyerang!';
    _serang.value = 0;
    _balas.value = 0;
    _tewas.value = 0;
  }

  @override
  void dispose() {
    Bunyi.lepasSuasana(this);
    _jam?.cancel();
    _saat.dispose();
    _serang.dispose();
    _balas.dispose();
    _tewas.dispose();
    _apung.dispose();
    super.dispose();
  }

  bool get _kunci => _sibuk || _menang || _kalah;

  void _taip(String h) {
    if (_kunci) return;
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

  /// Petunjuk huruf: masa ditambah [dendaPetunjuk] saat.
  void _petunjuk() {
    if (_kunci || _logik.aktif == null) return;
    setState(() {
      if (_logik.petunjuk()) _saat.value += dendaPetunjuk;
    });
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
      Bunyi.kesan('guruh', isipadu: 0.8);
      setState(() {
        _kilat++;
        _sibuk = true;
        _mesej = 'Serangan Kilat! ${p.kata[k].jawi} (${p.kata[k].rumi}) betul!';
      });
      await _serang.forward(from: 0);
      if (!mounted) return;
      if (_logik.semuaSiap) {
        final masa = _saat.value;
        setState(() => _mesej = 'Kapten Lanun tumbang!');
        await _tewas.forward(from: 0);
        if (!mounted) return;
        _saat.value = masa;
        kem.tamatPeringkat(peringkatBos, masa);
        setState(() {
          _menang = true;
          _sibuk = false;
        });
      } else {
        setState(() {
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
        Bunyi.salah();
        _mesej = 'Ejaan belum tepat — Kapten Lanun menyerang balas!';
      });
      await _balas.forward(from: 0);
      if (!mounted) return;
      setState(() {
        _logik.buangSalah(_salah);
        _salah = {};
        _sibuk = false;
        if (_nyawa <= 0) {
          _kalah = true;
        } else {
          _mesej = 'Betulkan huruf yang salah dan cuba lagi!';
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
      // Istana lanun dalam ribut: hujan, kilat jauh, kilatan setiap serangan.
      latar: latarCuaca(Cuaca.ribut),
      lapisan: KesanCuaca(cuaca: Cuaca.ribut, kilat: _kilat),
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
      decoration: kotak(radius: 22, sempadan: 3.5, bayang: 5, warna: const Color(0xFFBFE3F2)),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: Listenable.merge([_serang, _balas, _tewas, _apung]),
        builder: (context, _) {
          final s = _serang.value, b = _balas.value, tw = _tewas.value, ap = _apung.value;
          final kilauan = s > 0 && s < 1 ? (1 - (_seg(s, 0.28, 0.5) - 0.5).abs() * 2) * 0.55 : 0.0;

          // Budak.
          final lunge = sin(_seg(s, 0, 0.5) * pi) * 46;
          final goyangBudak = b > 0.35 && b < 0.8 ? sin(b * 70) * 7 : 0.0;
          final apungBudak = sin(ap * 2 * pi) * 3;
          final sorak = _menang ? -(sin(ap * 4 * pi).abs() * 18) : 0.0;
          final merahBudak = b > 0.35 && b < 0.8;

          // Lanun.
          final terserang = s > 0.45 && s < 0.88;
          final goyangLanun = terserang ? sin(s * 80) * 9 : 0.0;
          final serbu = -sin(_seg(b, 0, 0.55) * pi) * 70;
          final apungLanun = tw > 0 ? 0.0 : cos(ap * 2 * pi) * 3;
          final sudutTewas = Curves.bounceOut.transform(tw) * 84 * pi / 180;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Langit ribut di istana lanun: hujan, kilat jauh, kilatan setiap serangan.
              Positioned.fill(
                child: Image.asset(latarCuaca(Cuaca.ribut)!, fit: BoxFit.cover, alignment: const Alignment(0.6, -0.4)),
              ),
              Positioned.fill(child: KesanCuaca(cuaca: Cuaca.ribut, kilat: _kilat)),
              // Lantai batu istana.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 46,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFA9A3BC), Color(0xFF7D7794)],
                    ),
                    border: Border(top: BorderSide(color: W.dakwat, width: 3)),
                  ),
                ),
              ),
              // Bayang.
              for (final x in [_budak.dx, _lanun.dx])
                Positioned(
                  left: x - 52,
                  bottom: 8,
                  child: Container(
                    width: 104,
                    height: 16,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(99)),
                  ),
                ),
              // Watak budak.
              Positioned(
                left: _budak.dx - 55 + lunge + goyangBudak,
                bottom: 12 - apungBudak - sorak,
                child: _tint(
                  merahBudak,
                  _menang
                      ? Image.asset('assets/images/budak_sorak.png', height: 150)
                      : const WatakPengembara(lebar: 100),
                ),
              ),
              // Watak lanun.
              Positioned(
                left: _lanun.dx - 58 + goyangLanun + serbu + (tw > 0 ? tw * 24 : 0),
                bottom: 12 - apungLanun,
                child: Transform.rotate(
                  angle: sudutTewas,
                  alignment: Alignment.bottomCenter,
                  child: _tint(
                    terserang,
                    Transform.flip(flipX: true, child: Image.asset('assets/images/lanun.png', height: 150)),
                  ),
                ),
              ),
              // Bintang pening selepas tewas.
              if (tw >= 1)
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: _lanun.dx + 70 + cos(ap * 2 * pi + i * 2.1) * 34,
                    top: 175 + sin(ap * 2 * pi + i * 2.1) * 10,
                    child: const Icon(Icons.star_rounded, color: W.kuning, size: 24),
                  ),
              // Serangan kilat & kesan.
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Kilat(s)))),
              // Serangan balas lanun (libasan pedang).
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Libasan(b)))),
              // Angka kerosakan.
              if (s > 0.45 && s < 1)
                Positioned(
                  left: _lanun.dx - 20,
                  top: 30 - _seg(s, 0.45, 1) * 40,
                  child: Opacity(
                    opacity: 1 - _seg(s, 0.8, 1),
                    child: Text('−1', style: Fon.rumi(40, w: FontWeight.w800, c: W.merah)),
                  ),
                ),
              if (b > 0.4 && b < 1)
                Positioned(
                  left: _budak.dx - 20,
                  top: 30 - _seg(b, 0.4, 1) * 40,
                  child: Opacity(
                    opacity: 1 - _seg(b, 0.8, 1),
                    child: const Icon(Icons.heart_broken_rounded, size: 40, color: W.merahHati),
                  ),
                ),
              // Kilauan skrin.
              if (kilauan > 0) Positioned.fill(child: IgnorePointer(child: ColoredBox(color: Colors.white.withValues(alpha: kilauan)))),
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
                  warna: const Color(0xFFFFE6E6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Kapten Lanun ', style: Fon.rumi(13, c: W.maroon)),
                      for (var i = 0; i < p.kata.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 18,
                          height: 12,
                          margin: const EdgeInsets.only(left: 3),
                          decoration: BoxDecoration(
                            color: i < _tenaga ? W.merah : W.kelabuMuda,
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
                left: 260,
                right: 260,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      key: ValueKey(_mesej),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: kotak(warna: W.krim, radius: 14, sempadan: 2.5),
                      child: Text(_mesej, textAlign: TextAlign.center, style: Fon.rumi(15)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tint(bool aktif, Widget child) {
    if (!aktif) return child;
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0x88FF3B3B), BlendMode.srcATop),
      child: child,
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
          saizMaks: 42,
          onTapSel: (s) {
            if (_kunci) return;
            setState(() {
              _salah = {};
              _logik.tekanSel(s);
            });
          },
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
                  warna: _logik.siap.contains(l.kata)
                      ? W.hijauMuda
                      : (aktif == l.kata ? W.kuning : Colors.white),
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
          decoration: kotak(warna: W.kuningPucat, radius: 14, sempadan: 2.5),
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
              warna: W.kuning,
              onTap: _semak,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.flash_on_rounded, color: W.oren),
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
      lebar: 500,
      warna: W.kuningPucat,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_rounded, size: 56, color: W.emas),
          Text('Kapten Lanun Tewas!', style: Fon.rumi(34, w: FontWeight.w800)),
          Text('Kamu mengeja semua perkataan imbuhan dengan betul.',
              textAlign: TextAlign.center, style: Fon.rumi(17, w: FontWeight.w600)),
          const GanjaranKunci(bab: 1),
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
          const SizedBox(height: 4),
          Text('Nama kamu kini dalam Papan Markah!', style: Fon.rumi(15, w: FontWeight.w600, c: W.kelabu)),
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
                key: const ValueKey('butang_buka_peti'),
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: () => pergi(context, const SkrinDestinasi(), ganti: true),
                child: Text('Buka Peti Harta', style: Fon.rumi(20, w: FontWeight.w800)),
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
          Text('Lanun Masih Gagah!', style: Fon.rumi(30, w: FontWeight.w800)),
          Text('Nyawa habis. Cuba lagi, kamu pasti boleh!', style: Fon.rumi(17, w: FontWeight.w600)),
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

/// Panahan kilat dari budak ke lanun + letupan pada lanun.
class _Kilat extends CustomPainter {
  _Kilat(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final mula = _budak + const Offset(60, -30), akhir = _lanun + const Offset(-30, -20);

    // Kilat (0.2 – 0.55): zigzag berkelip.
    if (t > 0.2 && t < 0.55) {
      final maju = _seg(t, 0.2, 0.36);
      final hujung = Offset.lerp(mula, akhir, maju)!;
      final r = Random((t * 30).floor());
      final path = Path()..moveTo(mula.dx, mula.dy);
      const n = 9;
      for (var i = 1; i < n; i++) {
        final q = Offset.lerp(mula, hujung, i / n)!;
        path.lineTo(q.dx, q.dy + (r.nextDouble() - 0.5) * 46);
      }
      path.lineTo(hujung.dx, hujung.dy);
      canvas.drawPath(
          path,
          Paint()
            ..color = W.kuning.withValues(alpha: 0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 16
            ..strokeJoin = StrokeJoin.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeJoin = StrokeJoin.round);
      // Cahaya di tangan budak.
      canvas.drawCircle(mula, 14, Paint()..color = W.kuningMuda.withValues(alpha: 0.9));
    }

    // Letupan (0.42 – 0.9).
    if (t > 0.42 && t < 0.9) {
      final e = Curves.easeOut.transform(_seg(t, 0.42, 0.9));
      final c = akhir;
      canvas.drawCircle(c, 14 + e * 70, Paint()..color = W.kuning.withValues(alpha: 0.5 * (1 - e)));
      canvas.drawCircle(
          c,
          10 + e * 56,
          Paint()
            ..color = W.oren.withValues(alpha: 1 - e)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6 * (1 - e) + 1);
      final sinar = Paint()
        ..color = Colors.white.withValues(alpha: 1 - e)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 10; i++) {
        final a = i * pi / 5 + 0.3;
        final d = Offset(cos(a), sin(a));
        canvas.drawLine(c + d * (18 + e * 30), c + d * (30 + e * 62), sinar);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Kilat old) => old.t != t;
}

/// Libasan pedang lanun ke arah budak.
class _Libasan extends CustomPainter {
  _Libasan(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t < 0.3 || t > 0.7) return;
    final e = _seg(t, 0.3, 0.7);
    final c = _budak + const Offset(40, -30);
    final rect = Rect.fromCircle(center: c, radius: 70);
    canvas.drawArc(
      rect,
      -pi * 0.9,
      pi * 1.1 * Curves.easeOut.transform(e),
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 1 - e * 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * (1 - e) + 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      rect.deflate(8),
      -pi * 0.9,
      pi * 1.1 * Curves.easeOut.transform(e),
      false,
      Paint()
        ..color = W.merahHati.withValues(alpha: 0.6 * (1 - e))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant _Libasan old) => old.t != t;
}
