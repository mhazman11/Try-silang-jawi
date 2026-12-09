// Kunci harta: setiap bos yang ditewaskan memberi satu kunci. Tiga kunci
// (Kapten Lanun, Raja Kelawar, Raksasa Gurita) membuka Peti Harta Karun.

import 'dart:math';

import 'package:flutter/material.dart';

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

/// Animasi: 3 kunci terbang masuk ke lubang kunci, berpusing (klik!), peti
/// bergegar, penutup terbuka, sinar cahaya & syiling serta permata melompat keluar.
class PopPetiHarta extends StatefulWidget {
  const PopPetiHarta({super.key});

  @override
  State<PopPetiHarta> createState() => _PopPetiHartaState();
}

class _PopPetiHartaState extends State<PopPetiHarta> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 6500));
  final _klik = <int>{};
  bool _bukaDibunyikan = false;

  // Garis masa (pecahan 0–1).
  static const _kunciMula = [0.08, 0.22, 0.36]; // kunci terbang masuk
  static const _terbang = 0.1, _pusing = 0.05;
  static const _gegar = 0.52, _buka = 0.6, _ramai = 0.7;

  @override
  void initState() {
    super.initState();
    _a.addListener(() {
      for (var i = 0; i < 3; i++) {
        if (_a.value >= _kunciMula[i] + _terbang && _klik.add(i)) Bunyi.kesan('buka_kunci', isipadu: 0.7);
      }
      if (_a.value >= _buka && !_bukaDibunyikan) {
        _bukaDibunyikan = true;
        Bunyi.betul();
      }
    });
    _a.forward();
  }

  @override
  void dispose() {
    _a.dispose();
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
            width: 620,
            height: 470,
            child: AnimatedBuilder(
              animation: _a,
              builder: (context, _) {
                final v = _a.value;
                final ramai = ((v - _ramai) / 0.15).clamp(0.0, 1.0);
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Container(decoration: kotak(warna: W.kuningPucat, radius: 28, sempadan: 4, bayang: 8)),
                    ),
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: CustomPaint(painter: _AdeganPeti(v)),
                      ),
                    ),
                    Positioned(
                      top: 18,
                      child: Text(
                        v < _buka ? 'Masukkan 3 kunci…' : 'Peti Harta Karun Terbuka!',
                        key: const ValueKey('tajuk_peti'),
                        style: Fon.rumi(30, w: FontWeight.w800, c: v < _buka ? W.dakwat : W.oren)
                            .copyWith(shadows: const [Shadow(color: Colors.white, offset: Offset(0, 2))]),
                      ),
                    ),
                    // Ucapan tahniah di bawah tajuk, di atas peti (tidak menindih peti).
                    Positioned(
                      top: 62,
                      child: Opacity(
                        opacity: ramai,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          decoration: kotak(warna: Colors.white, radius: 14, sempadan: 2.5),
                          child: Text('Tahniah${k.logMasuk ? ', ${k.nama}' : ''}! Kamu juara Silang Jawi!',
                              style: Fon.rumi(18, w: FontWeight.w800)),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 18,
                      child: Opacity(
                        opacity: ramai,
                        child: IgnorePointer(
                          ignoring: ramai < 1,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Timbul(
                                key: const ValueKey('butang_tutup_peti'),
                                height: 48,
                                radius: 16,
                                warna: W.kuning,
                                onTap: () => Navigator.of(context).pop(),
                                child: Text('Hebat!', style: Fon.rumi(20, w: FontWeight.w800)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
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
  _AdeganPeti(this.v);
  final double v;

  static const _syiling = Color(0xFFFFC83D);
  static const _permata = [Color(0xFFE5361B), Color(0xFF7C3AED), Color(0xFF0E9BB4), Color(0xFF16A34A)];

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 40);
    final buka = Curves.easeOutBack.transform(_s(v, _PopPetiHartaState._buka, _PopPetiHartaState._buka + 0.1));
    final ramai = _s(v, _PopPetiHartaState._buka, 1);

    // Sinar cahaya berpusing di belakang peti.
    if (buka > 0) {
      final sinar = Paint()..color = const Color(0xFFFFE98A).withValues(alpha: 0.75 * buka);
      for (var i = 0; i < 14; i++) {
        final a = i * 2 * pi / 14 + v * 3;
        final p = Path()
          ..moveTo(c.dx, c.dy - 40)
          ..lineTo(c.dx + cos(a - 0.11) * 420, c.dy - 40 + sin(a - 0.11) * 420)
          ..lineTo(c.dx + cos(a + 0.11) * 420, c.dy - 40 + sin(a + 0.11) * 420)
          ..close();
        canvas.drawPath(p, sinar);
      }
      canvas.drawCircle(
          c + const Offset(0, -40),
          110 * buka,
          Paint()
            ..color = const Color(0xCCFFF3C4)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30));
    }

    // Peti muncul (melantun) & bergegar sebelum terbuka.
    final muncul = Curves.elasticOut.transform(_s(v, 0, 0.1));
    final gegar = v > _PopPetiHartaState._gegar && v < _PopPetiHartaState._buka
        ? sin(v * 600) * 6 * (1 - _s(v, _PopPetiHartaState._gegar, _PopPetiHartaState._buka))
        : 0.0;
    canvas.save();
    canvas.translate(c.dx + gegar, c.dy);
    canvas.scale(0.4 + 0.6 * muncul);
    _peti(canvas, buka);
    canvas.restore();

    // Kunci terbang masuk ke lubang kunci dan berpusing.
    for (var i = 0; i < 3; i++) {
      final mula = _PopPetiHartaState._kunciMula[i];
      final f = Curves.easeInOut.transform(_s(v, mula, mula + _PopPetiHartaState._terbang));
      if (f <= 0 || buka > 0.3) continue;
      final lubang = c + Offset((i - 1) * 74.0, 40);
      final dari = Offset(size.width * (0.15 + i * 0.35), -40);
      final atas = Offset((dari.dx + lubang.dx) / 2, -60);
      final u = 1 - f;
      final p = dari * (u * u) + atas * (2 * u * f) + lubang * (f * f);
      final pusing =
          _s(v, mula + _PopPetiHartaState._terbang, mula + _PopPetiHartaState._terbang + _PopPetiHartaState._pusing);
      canvas.save();
      canvas.translate(p.dx, p.dy - 34 * (1 - f * 0.2));
      canvas.rotate((1 - f) * 3 * pi + pi / 4 + pusing * pi / 2);
      canvas.translate(-30, -30);
      _CatKunci(warnaKunci[i + 1]!, true).paint(canvas, const Size(60, 60));
      canvas.restore();
      // Percikan "klik".
      if (pusing > 0 && pusing < 1) {
        final pk = Paint()
          ..color = Colors.white.withValues(alpha: 1 - pusing)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        for (var j = 0; j < 8; j++) {
          final a = j * pi / 4;
          final d = Offset(cos(a), sin(a));
          canvas.drawLine(lubang + d * (14 + pusing * 10), lubang + d * (24 + pusing * 18), pk);
        }
      }
    }

    // Syiling & permata melompat keluar.
    if (ramai > 0) {
      final r = Random(5);
      for (var i = 0; i < 26; i++) {
        final lewat = r.nextDouble() * 0.35;
        final f = _s(ramai, lewat, lewat + 0.5);
        if (f <= 0) continue;
        final vx = (r.nextDouble() - 0.5) * 520;
        final vy = 380 + r.nextDouble() * 220;
        final p = c + Offset(vx * f, -30 - vy * f + 520 * f * f);
        final permata = i % 4 == 0;
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(f * 10 + i);
        if (permata) {
          final g = Path()
            ..moveTo(0, -11)
            ..lineTo(10, 0)
            ..lineTo(0, 11)
            ..lineTo(-10, 0)
            ..close();
          canvas.drawPath(g, Paint()..color = _permata[i % _permata.length]);
          canvas.drawPath(
              g,
              Paint()
                ..color = W.dakwat
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2);
        } else {
          final rect = Rect.fromCenter(center: Offset.zero, width: 22 * (0.4 + 0.6 * cos(f * 12).abs()), height: 22);
          canvas.drawOval(rect, Paint()..color = _syiling);
          canvas.drawOval(
              rect,
              Paint()
                ..color = const Color(0xFFB7791F)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.5);
        }
        canvas.restore();
      }
    }
  }

  void _peti(Canvas canvas, double buka) {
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

    // Badan.
    final badan = RRect.fromRectAndRadius(const Rect.fromLTWH(-150, -10, 300, 120), const Radius.circular(12));
    canvas.drawRRect(badan, kayu);
    // Isi bercahaya bila terbuka.
    if (buka > 0) {
      canvas.drawRect(const Rect.fromLTWH(-140, -10, 280, 18), Paint()..color = Color.fromRGBO(255, 214, 90, buka));
    }
    for (final x in [-150.0, 132.0]) {
      canvas.drawRect(Rect.fromLTWH(x, -10, 18, 120), emas);
      canvas.drawRect(Rect.fromLTWH(x, -10, 18, 120), garis..strokeWidth = 3);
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

    // Penutup berengsel di belakang (berputar ke atas ketika dibuka).
    canvas.save();
    canvas.translate(0, -10);
    // Penutup terangkat & condong ke belakang (engsel di belakang).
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
    canvas.drawPath(penutup, garis..strokeWidth = 5);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AdeganPeti o) => o.v != v;
}
