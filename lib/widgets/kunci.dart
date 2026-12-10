// Kunci harta: setiap bos yang ditewaskan memberi satu kunci. Tiga kunci
// (Kapten Lanun, Raja Kelawar, Raksasa Gurita) membuka Peti Harta Karun.

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../bunyi.dart';
import '../keadaan.dart';
import '../tema.dart';
import 'ui.dart';

/// Warna permata pada kepala kunci bagi setiap bab.
const warnaKunci = {1: Color(0xFFE5361B), 2: Color(0xFF7C3AED), 3: Color(0xFF0E9BB4)};

/// Nama bos yang menyimpan setiap kunci.
const bosKunci = {1: 'Kapten Lanun', 2: 'Raja Kelawar', 3: 'Raksasa Gurita'};

/// Ikon kunci emas (kelabu & lutsinar jika belum diperoleh).
class IkonKunci extends StatelessWidget {
  const IkonKunci({super.key, required this.bab, this.saiz = 40, this.ada = true});

  final int bab;
  final double saiz;
  final bool ada;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: saiz,
      height: saiz,
      child: CustomPaint(painter: _CatKunci(warnaKunci[bab] ?? W.merah, ada)),
    );
  }
}

class _CatKunci extends CustomPainter {
  _CatKunci(this.permata, this.ada);
  final Color permata;
  final bool ada;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    canvas.translate(50, 50);
    canvas.rotate(-pi / 4);
    canvas.translate(-50, -50);

    final emas = Paint()
      ..shader = LinearGradient(
        colors: ada
            ? const [Color(0xFFFFE98A), Color(0xFFF4A93B), Color(0xFFB7791F)]
            : const [Color(0xFFD1D5DB), Color(0xFF9CA3AF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100));
    final garis = Paint()
      ..color = ada ? const Color(0xFF7A4A10) : const Color(0xFF6B7280)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;

    // Batang & gigi.
    final batang = Path()
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(44, 36, 12, 58), const Radius.circular(4)))
      ..addRect(const Rect.fromLTWH(54, 70, 14, 9))
      ..addRect(const Rect.fromLTWH(54, 83, 10, 8));
    canvas.drawPath(batang, emas);
    canvas.drawPath(batang, garis);
    // Kepala bulat berlubang dengan permata.
    canvas.drawCircle(const Offset(50, 24), 20, emas);
    canvas.drawCircle(const Offset(50, 24), 20, garis);
    canvas.drawCircle(const Offset(50, 24), 9, Paint()..color = ada ? permata : const Color(0xFFE5E7EB));
    canvas.drawCircle(const Offset(50, 24), 9, garis..strokeWidth = 3);
    if (ada) canvas.drawCircle(const Offset(46.5, 20.5), 3, Paint()..color = const Color(0xCCFFFFFF));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CatKunci o) => o.ada != ada || o.permata != permata;
}

/// Tiga slot kunci: kunci yang diperoleh berwarna, yang belum kelabu.
class BarisKunci extends StatelessWidget {
  const BarisKunci({super.key, this.saiz = 34});
  final double saiz;

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Semantics(
      label: '${k.kunci} daripada 3 kunci diperoleh',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final bab in [1, 2, 3])
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.all(3),
              decoration: kotak(
                  warna: k.adaKunci(bab) ? W.kuningPucat : W.kelabuMuda, radius: 10, sempadan: 2, garis: W.dakwat),
              child: Opacity(
                  opacity: k.adaKunci(bab) ? 1 : 0.55, child: IkonKunci(bab: bab, saiz: saiz, ada: k.adaKunci(bab))),
            ),
        ],
      ),
    );
  }
}

/// Ganjaran dalam pop-up kemenangan bos: kunci jatuh & berpusing ke dalam
/// slotnya, kemudian kiraan kunci. Jika 3 kunci lengkap → butang buka peti.
class GanjaranKunci extends StatefulWidget {
  const GanjaranKunci({super.key, required this.bab});
  final int bab;

  @override
  State<GanjaranKunci> createState() => _GanjaranKunciState();
}

class _GanjaranKunciState extends State<GanjaranKunci> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
    ..forward();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    final baki = [
      for (final b in [1, 2, 3])
        if (!k.adaKunci(b)) 'Bab $b'
    ];
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      decoration: kotak(warna: Colors.white, radius: 16, sempadan: 2.5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _a,
            builder: (context, _) {
              final jatuh = Curves.bounceOut.transform((_a.value / 0.7).clamp(0.0, 1.0));
              final kilau = ((_a.value - 0.6) / 0.4).clamp(0.0, 1.0);
              return SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Sinar di belakang kunci.
                    Transform.rotate(
                      angle: _a.value * 2,
                      child: CustomPaint(size: const Size(64, 64), painter: _Sinar(kilau)),
                    ),
                    Transform.translate(
                      offset: Offset(0, -60 * (1 - jatuh)),
                      child: Transform.rotate(
                        angle: (1 - jatuh) * 4 * pi,
                        child: IkonKunci(bab: widget.bab, saiz: 52),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kunci ${bosKunci[widget.bab]} diperoleh!',
                    key: const ValueKey('teks_kunci_diperoleh'), style: Fon.rumi(17, w: FontWeight.w800, c: W.oren)),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BarisKunci(saiz: 26),
                    const SizedBox(width: 8),
                    Text('${k.kunci}/3', style: Fon.rumi(18, w: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 3),
                if (k.petiBoleh)
                  Timbul(
                    key: const ValueKey('butang_buka_peti'),
                    height: 40,
                    radius: 12,
                    warna: W.kuning,
                    onTap: () => bukaPetiHarta(context),
                    child: Text('Buka Peti Harta Karun!', style: Fon.rumi(16, w: FontWeight.w800)),
                  )
                else
                  Text('Kumpul kunci dari ${baki.join(' & ')} untuk membuka Peti Harta Karun.',
                      style: Fon.rumi(13, w: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sinar extends CustomPainter {
  _Sinar(this.f);
  final double f;

  @override
  void paint(Canvas canvas, Size size) {
    if (f <= 0) return;
    final c = size.center(Offset.zero);
    final p = Paint()..color = W.kuningMuda.withValues(alpha: 0.8 * f);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a - 0.15) * 34, c.dy + sin(a - 0.15) * 34)
        ..lineTo(c.dx + cos(a + 0.15) * 34, c.dy + sin(a + 0.15) * 34)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_Sinar o) => o.f != f;
}

// ===================================================================== Peti

/// Tunjuk pop-up animasi membuka Peti Harta Karun dengan 3 kunci.
Future<void> bukaPetiHarta(BuildContext context) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Peti Harta Karun',
    barrierColor: const Color(0xB31D2B3A),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, _, __) => const PopPetiHarta(),
    transitionBuilder: (context, a, _, anak) =>
        Transform.scale(scale: Curves.easeOutBack.transform(a.value).clamp(0.0, 1.2), child: anak),
  );
}

/// Animasi: latar malam berbintang, 3 kunci terbang dengan jejak bercahaya,
/// setiap kunci "klik" dengan gelombang kejut & lubang menyala, peti bergegar
/// dengan cahaya terpancar dari celah penutup, LETUPAN cahaya, penutup
/// terbuka, sinar berpusing, piala muncul, syiling, permata & konfeti.
class PopPetiHarta extends StatefulWidget {
  const PopPetiHarta({super.key});

  @override
  State<PopPetiHarta> createState() => _PopPetiHartaState();
}

class _PopPetiHartaState extends State<PopPetiHarta> with TickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 7000));

  /// Masa berterusan (saat) untuk kesan sampingan: bintang berkelip, sinar, pancutan syiling.
  late final AnimationController _ambien = AnimationController(vsync: this, duration: const Duration(seconds: 60))
    ..repeat();
  final _dimainkan = <String>{};

  /// Gambar peti & kunci sebenar (dimuat sekali, dikongsi).
  static ui.Image? _gPeti, _gKunci;

  Future<void> _muatGambar() async {
    Future<ui.Image> muat(String fail) async {
      final data = await rootBundle.load(fail);
      final kod = await ui.instantiateImageCodec(data.buffer.asUint8List());
      return (await kod.getNextFrame()).image;
    }

    try {
      _gPeti ??= await muat('assets/images/peti_harta.png');
      _gKunci ??= await muat('assets/images/kunci_emas.png');
      if (mounted) setState(() {});
    } catch (_) {}
  }

  // Garis masa (pecahan 0–1).
  static const _kunciMula = [0.08, 0.2, 0.32]; // kunci terbang masuk
  static const _terbang = 0.09, _pusing = 0.04;
  static const _gegar = 0.46, _buka = 0.58, _ramai = 0.7;

  void _sekali(String id, double bila, void Function() f) {
    if (_a.value >= bila && _dimainkan.add(id)) f();
  }

  @override
  void initState() {
    super.initState();
    if (_gPeti == null || _gKunci == null) _muatGambar();
    _a.addListener(() {
      for (var i = 0; i < 3; i++) {
        _sekali('terbang$i', _kunciMula[i], () => Bunyi.kesan('kunci_terbang', isipadu: 0.6));
        _sekali('klik$i', _kunciMula[i] + _terbang, () => Bunyi.kesan('buka_kunci', isipadu: 0.8));
      }
      _sekali('gegar', _gegar, () => Bunyi.kesan('peti_gegar', isipadu: 0.8));
      _sekali('buka', _buka, () => Bunyi.kesan('peti_terbuka'));
      _sekali('syiling', _buka + 0.05, () => Bunyi.kesan('syiling', isipadu: 0.8));
      _sekali('alhamdulillah', _ramai + 0.04, Bunyi.betul);
    });
    _a.forward();
  }

  @override
  void dispose() {
    _a.dispose();
    _ambien.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Center(
      child: Material(
        type: MaterialType.transparency,
        child: RepaintBoundary(
          key: const ValueKey('adegan_peti'),
          child: SizedBox(
            width: 640,
            height: 480,
            child: AnimatedBuilder(
              animation: Listenable.merge([_a, _ambien]),
              builder: (context, _) {
                final v = _a.value;
                final masa = _ambien.value * 60;
                final ramai = ((v - _ramai) / 0.12).clamp(0.0, 1.0);
                // Gegaran kamera ketika letupan.
                final kejut = v > _buka && v < _buka + 0.08 ? (1 - (v - _buka) / 0.08) : 0.0;
                final goncang = Offset(sin(v * 900) * 9 * kejut, cos(v * 700) * 7 * kejut);
                final tajukSkala = Curves.elasticOut.transform(((v - _buka) / 0.12).clamp(0.0, 1.0));
                return Transform.translate(
                  offset: goncang,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Container(
                          decoration: kotak(warna: const Color(0xFF1E1B4B), radius: 28, sempadan: 4, bayang: 8),
                        ),
                      ),
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: CustomPaint(painter: _AdeganPeti(v, masa, _gPeti, _gKunci)),
                        ),
                      ),
                      Positioned(
                        top: 16,
                        child: Transform.scale(
                          scale: v < _buka ? 1 : 0.6 + 0.4 * tajukSkala,
                          child: Text(
                            v < _buka ? 'Masukkan 3 kunci…' : 'Peti Harta Karun Terbuka!',
                            key: const ValueKey('tajuk_peti'),
                            style:
                                Fon.rumi(v < _buka ? 28 : 32, w: FontWeight.w800, c: v < _buka ? Colors.white : W.emas)
                                    .copyWith(shadows: const [
                              Shadow(color: Color(0xFF1D2B3A), offset: Offset(0, 3)),
                              Shadow(color: Color(0x88FFD36B), blurRadius: 18),
                            ]),
                          ),
                        ),
                      ),
                      // Ucapan tahniah di bawah tajuk.
                      Positioned(
                        top: 64,
                        child: Opacity(
                          opacity: ramai,
                          child: Transform.translate(
                            offset: Offset(0, 12 * (1 - ramai)),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                              decoration: kotak(warna: Colors.white, radius: 14, sempadan: 2.5),
                              child: Text('Tahniah${k.logMasuk ? ', ${k.nama}' : ''}! Kamu juara Silang Jawi!',
                                  style: Fon.rumi(18, w: FontWeight.w800)),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 18,
                        child: Opacity(
                          opacity: ramai,
                          child: IgnorePointer(
                            ignoring: ramai < 1,
                            child: Transform.scale(
                              scale: 1 + 0.05 * sin(masa * 4) * ramai,
                              child: Timbul(
                                key: const ValueKey('butang_tutup_peti'),
                                height: 50,
                                radius: 16,
                                warna: W.kuning,
                                onTap: () => Navigator.of(context).pop(),
                                child: Text('Hebat!', style: Fon.rumi(21, w: FontWeight.w800)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

double _s(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

class _AdeganPeti extends CustomPainter {
  _AdeganPeti(this.v, this.masa, this.gPeti, this.gKunci);

  /// Gambar peti kartun (900 x 609, penutup y < 271) & kunci emas (200 x 439); null semasa dimuat.
  final ui.Image? gPeti, gKunci;

  // Skala gambar peti ke lebar 340 dan kedudukannya (asalan = pusat peti).
  static const _sk = 340 / 900, _kiri = -170.0, _atas = -112.4, _sambung = 271.0;
  static const _lubangX = [235.0, 446.0, 660.0], _lubangY = 346.0;
  static Offset lubangLokal(int i) => Offset(_kiri + _lubangX[i] * _sk, _atas + _lubangY * _sk);

  /// Kemajuan garis masa utama (0–1) dan masa berterusan (saat).
  final double v, masa;

  static const _syiling = Color(0xFFFFC83D);
  static const _permata = [Color(0xFFE5361B), Color(0xFF7C3AED), Color(0xFF0E9BB4), Color(0xFF16A34A)];
  static const _konfeti = [
    Color(0xFFFF5C8A),
    Color(0xFFFFD23F),
    Color(0xFF3EC1D3),
    Color(0xFF7AE582),
    Color(0xFFB892FF),
    Colors.white
  ];

  static const _buka = _PopPetiHartaState._buka;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 50);
    final buka = Curves.easeOutBack.transform(_s(v, _buka, _buka + 0.08));
    final selepas = _s(v, _buka, 1);

    _latar(canvas, size, c);

    // Sinar cahaya berpusing (dua lapis, arah bertentangan) & cahaya lembut.
    if (buka > 0) {
      final pusat = c + const Offset(0, -40);
      for (var lapis = 0; lapis < 2; lapis++) {
        final n = lapis == 0 ? 16 : 10;
        final sinar = Paint()
          ..color = (lapis == 0 ? const Color(0xFFFFE98A) : const Color(0xFFFFFFFF))
              .withValues(alpha: (lapis == 0 ? 0.45 : 0.25) * buka);
        for (var i = 0; i < n; i++) {
          final a = i * 2 * pi / n + masa * (lapis == 0 ? 0.35 : -0.5);
          final lebar = lapis == 0 ? 0.09 : 0.05;
          final p = Path()
            ..moveTo(pusat.dx, pusat.dy)
            ..lineTo(pusat.dx + cos(a - lebar) * 520, pusat.dy + sin(a - lebar) * 520)
            ..lineTo(pusat.dx + cos(a + lebar) * 520, pusat.dy + sin(a + lebar) * 520)
            ..close();
          canvas.drawPath(p, sinar);
        }
      }
      canvas.drawCircle(
          pusat,
          (130 + 10 * sin(masa * 3)) * buka,
          Paint()
            ..color = const Color(0xCCFFE7A0)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40));
    }

    // Gelombang kejut letupan.
    final gelombang = _s(v, _buka, _buka + 0.1);
    if (gelombang > 0 && gelombang < 1) {
      for (final (lewat, warna) in [(0.0, Colors.white), (0.25, const Color(0xFFFFD36B))]) {
        final g = ((gelombang - lewat) / (1 - lewat)).clamp(0.0, 1.0);
        if (g <= 0) continue;
        canvas.drawCircle(
            c + const Offset(0, -20),
            40 + Curves.easeOut.transform(g) * 420,
            Paint()
              ..color = warna.withValues(alpha: 1 - g)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 18 * (1 - g) + 2);
      }
    }

    // Peti muncul (melantun), bergegar makin kuat, kemudian melompat ketika terbuka.
    final muncul = Curves.elasticOut.transform(_s(v, 0, 0.1));
    final bina = _s(v, _PopPetiHartaState._gegar, _buka);
    final gegar = bina > 0 && bina < 1 ? sin(v * 700) * (2 + 9 * bina * bina) : 0.0;
    final lompat = v > _buka ? sin(_s(v, _buka, _buka + 0.07) * pi) * -26 : 0.0;
    final picit = v > _buka ? 1 + 0.08 * sin(_s(v, _buka, _buka + 0.07) * pi) : 1.0;
    canvas.save();
    canvas.translate(c.dx + gegar, c.dy + lompat);
    canvas.scale((0.4 + 0.6 * muncul) * picit, (0.4 + 0.6 * muncul) / picit);
    if (gPeti != null) {
      _petiGambar(canvas, gPeti!, buka, bina);
    } else {
      _peti(canvas, buka, bina);
    }
    canvas.restore();

    // Piala emas naik dari dalam peti.
    final piala = Curves.easeOutBack.transform(_s(v, _buka + 0.04, _buka + 0.16));
    if (piala > 0) {
      canvas.save();
      canvas.translate(c.dx, c.dy - 40 - 110 * piala + 4 * sin(masa * 2.5));
      canvas.scale(0.3 + 0.7 * piala);
      _piala(canvas);
      canvas.restore();
    }

    // Kunci terbang dengan jejak bercahaya, masuk ke lubang dan berpusing.
    for (var i = 0; i < 3; i++) {
      final mula = _PopPetiHartaState._kunciMula[i];
      final hujung = mula + _PopPetiHartaState._terbang;
      final skalaPeti = 0.4 + 0.6 * muncul;
      final lubang = c + Offset(gegar, 0) + (gPeti != null ? lubangLokal(i) : Offset((i - 1) * 74.0, 40)) * skalaPeti;
      // Terbang (hingga hujung kunci tepat di atas lubang), kemudian ditolak masuk.
      const tolak = 0.025;
      final f = Curves.easeInOut.transform(_s(v, mula, hujung - tolak));
      final masuk = Curves.easeIn.transform(_s(v, hujung - tolak, hujung));
      final pusing = _s(v, hujung, hujung + _PopPetiHartaState._pusing);
      final warna = warnaKunci[i + 1]!;

      // Lubang kunci menyala selepas klik.
      if (pusing > 0) {
        canvas.drawCircle(
            lubang,
            26 + 4 * sin(masa * 5 + i),
            Paint()
              ..color = warna.withValues(alpha: 0.35 * (1 - buka * 0.6))
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
      }
      if (f <= 0 || buka > 0.3) continue;

      Offset laluan(double t) {
        final dari = Offset(size.width * (0.12 + i * 0.38), -50);
        final atas = Offset((dari.dx + lubang.dx) / 2 + (i - 1) * 80, -90);
        final u = 1 - t;
        return dari * (u * u) + atas * (2 * u * t) + lubang * (t * t);
      }

      // Jejak berkilau.
      if (f < 1) {
        for (var j = 1; j <= 10; j++) {
          final t = f - j * 0.035;
          if (t <= 0) break;
          final p = laluan(t) + const Offset(0, -30);
          final a = (1 - j / 10) * 0.8;
          canvas.drawCircle(
              p,
              9 * (1 - j / 12),
              Paint()
                ..color = warna.withValues(alpha: a * 0.6)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
          _bintang(canvas, p + Offset(sin(j * 2.3) * 8, cos(j * 1.7) * 8), 4 * (1 - j / 12),
              Colors.white.withValues(alpha: a));
        }
      }

      final p = laluan(f);
      if (gKunci != null) {
        _kunciGambar(canvas, gKunci!, p, lubang.dy, f, masuk, pusing, warna);
      } else {
        canvas.save();
        canvas.translate(p.dx, p.dy - 34 * (1 - f * 0.2));
        // Cahaya di sekeliling kunci.
        canvas.drawCircle(
            Offset.zero,
            34,
            Paint()
              ..color = const Color(0x99FFE7A0)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
        canvas.rotate((1 - f) * 4 * pi + pi / 4 + pusing * pi / 2);
        canvas.translate(-30, -30);
        _CatKunci(warna, true).paint(canvas, const Size(60, 60));
        canvas.restore();
      }

      // "KLIK!": gelombang kejut berwarna & percikan.
      if (pusing > 0 && pusing < 1) {
        canvas.drawCircle(
            lubang,
            16 + pusing * 60,
            Paint()
              ..color = warna.withValues(alpha: 1 - pusing)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6 * (1 - pusing) + 1);
        final pk = Paint()
          ..color = Colors.white.withValues(alpha: 1 - pusing)
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;
        for (var j = 0; j < 10; j++) {
          final a = j * pi / 5;
          final d = Offset(cos(a), sin(a));
          canvas.drawLine(lubang + d * (16 + pusing * 16), lubang + d * (28 + pusing * 30), pk);
        }
      }
    }

    // Kilat putih ketika letupan.
    final kilat = _s(v, _buka - 0.01, _buka + 0.07);
    if (kilat > 0 && kilat < 1) {
      canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white.withValues(alpha: (1 - kilat) * 0.9));
    }

    if (selepas > 0) {
      _pancutan(canvas, size, c, selepas);
      _hujanKonfeti(canvas, size, selepas);
    }
  }

  /// Kunci emas sebenar: terbang berpusing, berdiri tegak dengan hujung di lubang,
  /// ditolak masuk (bahagian dalam lubang tersembunyi), kemudian dipulas suku pusingan.
  void _kunciGambar(Canvas canvas, ui.Image g, Offset hujung, double garisLubang, double f, double masuk, double pusing,
      Color warna) {
    const tinggi = 100.0;
    final lebar = tinggi * g.width / g.height;
    canvas.save();
    if (masuk > 0) canvas.clipRect(Rect.fromLTRB(-1e4, -1e4, 1e4, garisLubang));
    canvas.translate(hujung.dx, hujung.dy + masuk * 36);
    canvas.translate(0, -tinggi / 2);
    // Cahaya lembut di sekeliling kunci semasa terbang.
    canvas.drawCircle(
        Offset.zero,
        40 * (1 - masuk * 0.6),
        Paint()
          ..color = const Color(0x88FFE7A0)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
    canvas.rotate((1 - f) * 3 * pi);
    // Pulas: kunci dilihat dari sisi (lebar mengecil) seperti diputar di dalam lubang.
    canvas.scale((1 - 0.45 * sin(pusing * pi / 2)) * (1 - 0.06 * masuk), 1 - 0.06 * masuk);
    canvas.translate(-lebar * 0.498, -tinggi / 2);
    canvas.drawImageRect(g, Rect.fromLTWH(0, 0, g.width.toDouble(), g.height.toDouble()),
        Rect.fromLTWH(0, 0, lebar, tinggi), Paint()..filterQuality = FilterQuality.medium);
    // Permata berwarna bab di tengah gelang kunci.
    final pm = Offset(lebar * 0.507, tinggi * 0.346);
    final rp = lebar * 0.15;
    canvas.drawCircle(
        pm,
        rp,
        Paint()
          ..shader = RadialGradient(
                  colors: [Color.lerp(warna, Colors.white, 0.45)!, warna, Color.lerp(warna, Colors.black, 0.4)!],
                  stops: const [0, 0.55, 1],
                  center: const Alignment(-0.3, -0.35))
              .createShader(Rect.fromCircle(center: pm, radius: rp)));
    canvas.drawCircle(
        pm + Offset(-rp * 0.35, -rp * 0.35), rp * 0.28, Paint()..color = Colors.white.withValues(alpha: 0.85));
    canvas.restore();
  }

  /// Peti gambar sebenar: badan statik, penutup (y < 200) terangkat & condong ke belakang.
  void _petiGambar(Canvas canvas, ui.Image g, double buka, double bina) {
    final kualiti = Paint()..filterQuality = FilterQuality.medium;
    final sambung = _atas + _sambung * _sk; // garis antara penutup dan badan
    final rBadan = Rect.fromLTWH(_kiri, sambung, 340, (g.height - _sambung) * _sk);

    // Aura ketika tenaga terkumpul.
    if (bina > 0 && buka == 0) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-185, -100, 370, 225), const Radius.circular(40)),
          Paint()
            ..color = const Color(0xFFFFD36B).withValues(alpha: 0.5 * bina)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 20 + 20 * bina));
    }

    // Bahagian dalam peti (kelihatan bila penutup terangkat): gelap + timbunan emas bercahaya.
    final angkat = 64 * buka;
    if (buka > 0) {
      final dalam = Rect.fromLTRB(_kiri + 14, sambung - angkat - 8, -_kiri - 14, sambung + 6);
      canvas.drawRect(dalam, Paint()..color = const Color(0xFF2B1608));
      canvas.drawOval(
          Rect.fromLTRB(dalam.left + 10, sambung - 26 * buka, dalam.right - 10, sambung + 18),
          Paint()
            ..shader = const RadialGradient(colors: [Color(0xFFFFF3B0), Color(0xFFFFC83D), Color(0xFFB7791F)])
                .createShader(Rect.fromLTRB(dalam.left, sambung - 30, dalam.right, sambung + 18)));
    }

    // Badan peti.
    canvas.drawImageRect(g, Rect.fromLTWH(0, _sambung, g.width.toDouble(), g.height - _sambung), rBadan, kualiti);

    // Cahaya terpancar dari celah penutup sebelum terbuka.
    if (bina > 0 && buka == 0) {
      canvas.drawRect(
          Rect.fromLTWH(_kiri + 10, sambung - 4, 320, 8),
          Paint()
            ..color = Color.fromRGBO(255, 245, 200, bina)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      final berkas = Paint()..color = Color.fromRGBO(255, 236, 160, 0.35 * bina);
      for (var j = 0; j < 7; j++) {
        final x = -120.0 + j * 40;
        canvas.drawPath(
            Path()
              ..moveTo(x - 6, sambung)
              ..lineTo(x + 6, sambung)
              ..lineTo(x + 24 + j * 3.0, sambung - 100 * bina)
              ..lineTo(x - 24 - j * 3.0, sambung - 100 * bina)
              ..close(),
            berkas);
      }
    }

    // Penutup: terangkat, dimampatkan menegak (condong ke belakang) dari engsel.
    canvas.save();
    canvas.translate(0, sambung - angkat);
    canvas.scale(1 - 0.04 * buka, 1 - 0.5 * buka);
    canvas.drawImageRect(g, Rect.fromLTWH(0, 0, g.width.toDouble(), _sambung),
        Rect.fromLTWH(_kiri, -_sambung * _sk, 340, _sambung * _sk), kualiti);
    canvas.restore();
  }

  /// Latar malam: kecerunan ungu, bintang berkelip & debu ajaib yang terapung.
  void _latar(Canvas canvas, Size size, Offset c) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, 0.25),
            radius: 0.95,
            colors: [Color(0xFF5B3FA8), Color(0xFF2A1F66), Color(0xFF14103A)],
            stops: [0, 0.55, 1],
          ).createShader(rect));
    final r = Random(11);
    for (var i = 0; i < 45; i++) {
      final p = Offset(r.nextDouble() * size.width, r.nextDouble() * size.height * 0.8);
      final kelip = 0.5 + 0.5 * sin(masa * (1.5 + r.nextDouble() * 2.5) + i);
      _bintang(canvas, p, 1.5 + r.nextDouble() * 3, Colors.white.withValues(alpha: 0.25 + 0.6 * kelip));
    }
    // Debu ajaib naik perlahan.
    for (var i = 0; i < 18; i++) {
      final x = r.nextDouble() * size.width;
      final laju = 18 + r.nextDouble() * 22;
      final y = size.height - ((masa * laju + r.nextDouble() * size.height) % (size.height + 20));
      canvas.drawCircle(
          Offset(x + sin(masa + i) * 10, y),
          2.2,
          Paint()
            ..color = const Color(0xAAFFE7A0)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    }
    // Lantai bercahaya di bawah peti.
    canvas.drawOval(
        Rect.fromCenter(center: c + const Offset(0, 118), width: 380, height: 46),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
  }

  /// Pancutan syiling & permata (letupan awal, kemudian berterusan perlahan).
  void _pancutan(Canvas canvas, Size size, Offset c, double selepas) {
    final r = Random(5);
    final asal = c + const Offset(0, -30);
    // Letupan awal.
    for (var i = 0; i < 34; i++) {
      final lewat = r.nextDouble() * 0.2;
      final f = _s(selepas, lewat, lewat + 0.45);
      final vx = (r.nextDouble() - 0.5) * 620;
      final vy = 420 + r.nextDouble() * 260;
      if (f <= 0 || f >= 1) continue;
      _benda(canvas, asal + Offset(vx * f, -vy * f + 640 * f * f), f * 10 + i, i);
    }
    // Pancutan berterusan dari peti (kitaran 1.6 s setiap butir).
    if (selepas > 0.3) {
      for (var i = 0; i < 14; i++) {
        final kitar = ((masa + i * 0.37) % 1.6) / 1.6;
        final vx = sin(i * 12.9898) * 200;
        final vy = 330 + (i % 5) * 30;
        final p = asal + Offset(vx * kitar, -vy * kitar + 380 * kitar * kitar);
        _benda(canvas, p, kitar * 8 + i, i + 3, alfa: (1 - kitar).clamp(0.0, 1.0) * _s(selepas, 0.3, 0.45));
      }
    }
  }

  void _benda(Canvas canvas, Offset p, double sudut, int i, {double alfa = 1}) {
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(sudut);
    final garis = Paint()
      ..color = W.dakwat.withValues(alpha: alfa)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (i % 4 == 0) {
      final g = Path()
        ..moveTo(0, -12)
        ..lineTo(10, -2)
        ..lineTo(0, 12)
        ..lineTo(-10, -2)
        ..close();
      canvas.drawPath(g, Paint()..color = _permata[i % _permata.length].withValues(alpha: alfa));
      canvas.drawPath(g, garis);
      canvas.drawLine(
          const Offset(-4, -5),
          const Offset(1, -9),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.8 * alfa)
            ..strokeWidth = 2);
    } else {
      final rect = Rect.fromCenter(center: Offset.zero, width: 24 * (0.35 + 0.65 * cos(sudut * 1.3).abs()), height: 24);
      canvas.drawOval(rect, Paint()..color = _syiling.withValues(alpha: alfa));
      canvas.drawOval(rect.deflate(5), Paint()..color = const Color(0xFFFFE28A).withValues(alpha: alfa));
      canvas.drawOval(
          rect,
          garis
            ..color = const Color(0xFFB7791F).withValues(alpha: alfa)
            ..strokeWidth = 2.5);
    }
    canvas.restore();
  }

  /// Konfeti berwarna jatuh sambil berpusing.
  void _hujanKonfeti(Canvas canvas, Size size, double selepas) {
    final r = Random(21);
    final masuk = _s(selepas, 0.05, 0.25);
    for (var i = 0; i < 60; i++) {
      final x0 = r.nextDouble() * size.width;
      final laju = 70 + r.nextDouble() * 90;
      final mula = r.nextDouble() * size.height;
      final y = ((masa * laju + mula) % (size.height + 40)) - 20;
      final x = x0 + sin(masa * 2 + i) * 14;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(masa * 3 + i);
      canvas.scale(1, cos(masa * 5 + i).abs() * 0.8 + 0.2);
      canvas.drawRect(const Rect.fromLTWH(-4, -6, 8, 12),
          Paint()..color = _konfeti[i % _konfeti.length].withValues(alpha: 0.9 * masuk));
      canvas.restore();
    }
  }

  /// Piala emas kecil dengan bintang.
  void _piala(Canvas canvas) {
    canvas.drawCircle(
        Offset.zero,
        60,
        Paint()
          ..color = const Color(0xAAFFF3C4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24));
    final emas = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFE28A), Color(0xFFF4B740), Color(0xFFC98A1A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(const Rect.fromLTWH(-40, -40, 80, 90));
    final garis = Paint()
      ..color = W.dakwat
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round;
    final cawan = Path()
      ..moveTo(-30, -32)
      ..lineTo(30, -32)
      ..quadraticBezierTo(30, 8, 0, 14)
      ..quadraticBezierTo(-30, 8, -30, -32)
      ..close();
    // Pemegang.
    for (final s in [-1.0, 1.0]) {
      final pemegang = Path()
        ..moveTo(s * 28, -26)
        ..quadraticBezierTo(s * 50, -24, s * 42, -4)
        ..quadraticBezierTo(s * 36, 6, s * 20, 4);
      canvas.drawPath(
          pemegang,
          garis
            ..strokeWidth = 7
            ..color = W.dakwat);
      canvas.drawPath(
          pemegang,
          Paint()
            ..color = const Color(0xFFF4B740)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4);
    }
    garis
      ..strokeWidth = 3.5
      ..color = W.dakwat;
    canvas.drawPath(cawan, emas);
    canvas.drawPath(cawan, garis);
    final batang = Rect.fromLTWH(-6, 12, 12, 18);
    canvas.drawRect(batang, emas);
    canvas.drawRect(batang, garis);
    final tapak = RRect.fromRectAndRadius(const Rect.fromLTWH(-22, 28, 44, 12), const Radius.circular(4));
    canvas.drawRRect(tapak, emas);
    canvas.drawRRect(tapak, garis);
    _bintang(canvas, const Offset(0, -12), 11, Colors.white);
    // Kilauan berputar.
    _bintang(canvas, Offset(24 * cos(masa * 2), -44 + 6 * sin(masa * 2)), 6, Colors.white);
  }

  /// Bintang empat bucu (kilauan).
  static void _bintang(Canvas canvas, Offset p, double r, Color warna) {
    final path = Path()
      ..moveTo(p.dx, p.dy - r)
      ..quadraticBezierTo(p.dx, p.dy, p.dx + r, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + r)
      ..quadraticBezierTo(p.dx, p.dy, p.dx - r, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = warna);
  }

  void _peti(Canvas canvas, double buka, double bina) {
    final garis = Paint()
      ..color = W.dakwat
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round;
    final kayu = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB8682E), Color(0xFF7A3F16)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(const Rect.fromLTWH(-150, -20, 300, 130));
    final emas = Paint()..color = const Color(0xFFF4B740);

    // Aura peti ketika tenaga terkumpul.
    if (bina > 0 && buka == 0) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-170, -90, 340, 220), const Radius.circular(40)),
          Paint()
            ..color = const Color(0xFFFFD36B).withValues(alpha: 0.5 * bina)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 20 + 20 * bina));
    }

    // Badan.
    final badan = RRect.fromRectAndRadius(const Rect.fromLTWH(-150, -10, 300, 120), const Radius.circular(12));
    canvas.drawRRect(badan, kayu);
    // Papan kayu (garis ira).
    for (final y in [30.0, 70.0]) {
      canvas.drawLine(
          Offset(-132, y),
          Offset(132, y),
          Paint()
            ..color = const Color(0x55000000)
            ..strokeWidth = 2);
    }
    // Isi bercahaya bila terbuka.
    if (buka > 0) {
      canvas.drawRect(const Rect.fromLTWH(-140, -10, 280, 20), Paint()..color = Color.fromRGBO(255, 224, 120, buka));
      canvas.drawRect(
          const Rect.fromLTWH(-140, -24, 280, 30),
          Paint()
            ..color = Color.fromRGBO(255, 240, 180, 0.8 * buka)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    }
    for (final x in [-150.0, 132.0]) {
      canvas.drawRect(Rect.fromLTWH(x, -10, 18, 120), emas);
      canvas.drawRect(Rect.fromLTWH(x, -10, 18, 120), garis..strokeWidth = 3);
      // Paku.
      for (final y in [6.0, 50.0, 94.0]) {
        canvas.drawCircle(Offset(x + 9, y), 3, Paint()..color = const Color(0xFFB7791F));
      }
    }
    canvas.drawRect(const Rect.fromLTWH(-150, 92, 300, 18), emas);
    canvas.drawRRect(badan, garis..strokeWidth = 5);
    // Tiga lubang kunci (warna permata ikut bab).
    for (var i = 0; i < 3; i++) {
      final cx = (i - 1) * 74.0;
      final plat = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, 40), width: 44, height: 54), const Radius.circular(8));
      canvas.drawRRect(plat, emas);
      canvas.drawRRect(plat, garis..strokeWidth = 3);
      canvas.drawCircle(Offset(cx, 34), 7, Paint()..color = W.dakwat);
      canvas.drawRect(Rect.fromLTWH(cx - 3, 36, 6, 14), Paint()..color = W.dakwat);
      canvas.drawCircle(Offset(cx, 58), 4, Paint()..color = warnaKunci[i + 1]!);
    }

    // Cahaya terpancar dari celah penutup sebelum terbuka.
    if (bina > 0 && buka == 0) {
      canvas.drawRect(
          Rect.fromLTWH(-146, -16, 292, 10),
          Paint()
            ..color = Color.fromRGBO(255, 245, 200, bina)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      final berkas = Paint()..color = Color.fromRGBO(255, 236, 160, 0.35 * bina);
      for (var j = 0; j < 7; j++) {
        final x = -120.0 + j * 40;
        canvas.drawPath(
            Path()
              ..moveTo(x - 6, -12)
              ..lineTo(x + 6, -12)
              ..lineTo(x + 24 + j * 3.0, -12 - 90 * bina)
              ..lineTo(x - 24 - j * 3.0, -12 - 90 * bina)
              ..close(),
            berkas);
      }
    }

    // Penutup berengsel di belakang (terangkat & condong ketika dibuka).
    canvas.save();
    canvas.translate(0, -10);
    canvas.translate(0, -70 * buka);
    canvas.rotate(-0.12 * buka);
    canvas.scale(1, 1 - 0.35 * buka);
    final penutup = Path()
      ..moveTo(-150, 0)
      ..lineTo(-150, -50)
      ..quadraticBezierTo(0, -110, 150, -50)
      ..lineTo(150, 0)
      ..close();
    canvas.drawPath(penutup, kayu);
    canvas.drawRect(const Rect.fromLTWH(-150, -14, 300, 14), emas);
    for (final x in [-150.0, 132.0]) {
      canvas.drawRect(Rect.fromLTWH(x, -58, 18, 58), emas);
    }
    canvas.drawPath(penutup, garis..strokeWidth = 5);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AdeganPeti o) => o.v != v || o.masa != masa || o.gPeti != gPeti || o.gKunci != gKunci;
}
