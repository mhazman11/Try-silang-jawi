// Haiwan Bab 2 yang dilukis dengan kod: kelawar kecil (Gua Kelawar),
// monyet nakal (Hutan Rimba), bola lahar (Gunung Berapi) dan bos
// Raja Kelawar (peringkat 15).

import 'dart:math';

import 'package:flutter/material.dart';

/// Lukis seekor kelawar kecil berpusat di [c]. [kepak] 0–1 ialah fasa kepakan.
void lukisKelawar(Canvas canvas, Offset c, double saiz, double kepak,
    {Color warna = const Color(0xFF2A1B3D), Color mata = const Color(0xFFFFD43B)}) {
  final s = saiz / 2;
  final angkat = sin(kepak * 2 * pi) * 0.55;
  final cat = Paint()..color = warna;
  for (final arah in const [-1.0, 1.0]) {
    final sayap = Path()
      ..moveTo(c.dx + arah * s * 0.2, c.dy - s * 0.1)
      ..quadraticBezierTo(c.dx + arah * s * 0.7, c.dy - s * (0.55 + angkat), c.dx + arah * s * 1.25, c.dy - s * (0.2 + angkat))
      ..quadraticBezierTo(c.dx + arah * s * 1.05, c.dy + s * 0.05, c.dx + arah * s * 0.9, c.dy + s * 0.2)
      ..quadraticBezierTo(c.dx + arah * s * 0.75, c.dy + s * 0.05, c.dx + arah * s * 0.55, c.dy + s * 0.25)
      ..quadraticBezierTo(c.dx + arah * s * 0.42, c.dy + s * 0.1, c.dx + arah * s * 0.2, c.dy + s * 0.3)
      ..close();
    canvas.drawPath(sayap, cat);
  }
  canvas.drawOval(Rect.fromCenter(center: c, width: s * 0.62, height: s * 0.8), cat);
  // Telinga.
  for (final arah in const [-1.0, 1.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + arah * s * 0.08, c.dy - s * 0.3)
        ..lineTo(c.dx + arah * s * 0.24, c.dy - s * 0.6)
        ..lineTo(c.dx + arah * s * 0.28, c.dy - s * 0.2)
        ..close(),
      cat,
    );
  }
  final m = Paint()..color = mata;
  canvas.drawCircle(c + Offset(-s * 0.11, -s * 0.12), s * 0.07, m);
  canvas.drawCircle(c + Offset(s * 0.11, -s * 0.12), s * 0.07, m);
}

/// Lukis kepala monyet nakal berpusat di [c].
void lukisMonyet(Canvas canvas, Offset c, double saiz, {double senyum = 1}) {
  final s = saiz / 2;
  final coklat = Paint()..color = const Color(0xFF8B5A2B);
  final krim = Paint()..color = const Color(0xFFF3D3A4);
  final garis = Paint()
    ..color = const Color(0xFF3B2413)
    ..style = PaintingStyle.stroke
    ..strokeWidth = max(1.2, s * 0.06)
    ..strokeCap = StrokeCap.round;
  // Telinga.
  for (final arah in const [-1.0, 1.0]) {
    final t = c + Offset(arah * s * 0.78, -s * 0.05);
    canvas.drawCircle(t, s * 0.28, coklat);
    canvas.drawCircle(t, s * 0.16, krim);
  }
  canvas.drawCircle(c, s * 0.75, coklat);
  canvas.drawCircle(c, s * 0.75, garis);
  // Muka berbentuk hati.
  final muka = Path()
    ..moveTo(c.dx, c.dy - s * 0.25)
    ..cubicTo(c.dx - s * 0.2, c.dy - s * 0.6, c.dx - s * 0.68, c.dy - s * 0.35, c.dx - s * 0.5, c.dy + s * 0.15)
    ..cubicTo(c.dx - s * 0.42, c.dy + s * 0.6, c.dx + s * 0.42, c.dy + s * 0.6, c.dx + s * 0.5, c.dy + s * 0.15)
    ..cubicTo(c.dx + s * 0.68, c.dy - s * 0.35, c.dx + s * 0.2, c.dy - s * 0.6, c.dx, c.dy - s * 0.25)
    ..close();
  canvas.drawPath(muka, krim);
  final hitam = Paint()..color = const Color(0xFF1F130A);
  canvas.drawCircle(c + Offset(-s * 0.2, -s * 0.08), s * 0.09, hitam);
  canvas.drawCircle(c + Offset(s * 0.2, -s * 0.08), s * 0.09, hitam);
  canvas.drawCircle(c + Offset(-s * 0.17, -s * 0.11), s * 0.03, Paint()..color = Colors.white);
  canvas.drawCircle(c + Offset(s * 0.23, -s * 0.11), s * 0.03, Paint()..color = Colors.white);
  canvas.drawArc(Rect.fromCenter(center: c + Offset(0, s * 0.18), width: s * 0.5, height: s * 0.3 * senyum), 0.15, pi - 0.3,
      false, garis);
}

/// Lukis bola lahar menyala berpusat di [c].
void lukisLahar(Canvas canvas, Offset c, double saiz) {
  final r = saiz / 2;
  canvas.drawCircle(c, r * 1.5, Paint()
    ..color = const Color(0x66FF6A00)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = const RadialGradient(colors: [Color(0xFFFFF3B0), Color(0xFFFFA500), Color(0xFFD62B00)], stops: [0, 0.45, 1])
          .createShader(Rect.fromCircle(center: c, radius: r)),
  );
}

enum JenisSerbuan { lahar, kelawar, monyet }

/// Lahar / kelawar / monyet meluru dari tepi skrin ke setiap titik [sasaran]
/// (koordinat pentas). Tunjuk dengan menaikkan [kali]; hilang sendiri.
class Serbuan extends StatefulWidget {
  const Serbuan({super.key, required this.jenis, required this.sasaran, required this.kali});

  final JenisSerbuan jenis;
  final List<Offset> sasaran;
  final int kali;

  @override
  State<Serbuan> createState() => _SerbuanState();
}

class _SerbuanState extends State<Serbuan> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(Serbuan lama) {
    super.didUpdateWidget(lama);
    if (widget.kali != lama.kali && widget.kali > 0) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => _c.isAnimating
            ? CustomPaint(size: Size.infinite, painter: _CatSerbuan(widget.jenis, widget.sasaran, _c.value))
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _CatSerbuan extends CustomPainter {
  _CatSerbuan(this.jenis, this.sasaran, this.v);

  final JenisSerbuan jenis;
  final List<Offset> sasaran;
  final double v;

  @override
  void paint(Canvas canvas, Size s) {
    for (final (i, t) in sasaran.indexed) {
      final mula = switch (jenis) {
        JenisSerbuan.lahar => Offset(s.width * 0.82, -30),
        JenisSerbuan.kelawar => Offset(i.isEven ? -40 : s.width + 40, 60.0 + i * 40),
        JenisSerbuan.monyet => Offset(s.width + 40, -20),
      };
      // Sasaran kedua sedikit lewat.
      final f = ((v - i * 0.12) / 0.7).clamp(0.0, 1.0);
      if (f <= 0) continue;
      if (f < 1) {
        final atas = min(mula.dy, t.dy) - 140;
        final kawalan = Offset((mula.dx + t.dx) / 2, atas);
        final u = 1 - f;
        final p = mula * (u * u) + kawalan * (2 * u * f) + t * (f * f);
        switch (jenis) {
          case JenisSerbuan.lahar:
            for (var k = 1; k <= 4; k++) {
              final g = (f - k * 0.04).clamp(0.0, 1.0), w = 1 - g;
              final q = mula * (w * w) + kawalan * (2 * w * g) + t * (g * g);
              canvas.drawCircle(q, 10.0 - k * 2, Paint()..color = Color.fromRGBO(255, 120, 0, 0.5 - k * 0.1));
            }
            lukisLahar(canvas, p, 26);
          case JenisSerbuan.kelawar:
            lukisKelawar(canvas, p, 40, v * 6);
          case JenisSerbuan.monyet:
            canvas.save();
            canvas.translate(p.dx, p.dy);
            canvas.rotate(f * pi * 2);
            lukisMonyet(canvas, Offset.zero, 34);
            canvas.restore();
        }
      } else if (jenis == JenisSerbuan.lahar) {
        // Percikan semasa lahar terkena kekunci.
        final e = ((v - i * 0.12 - 0.7) / 0.3).clamp(0.0, 1.0);
        final cat = Paint()..color = Color.fromRGBO(255, 140, 0, 1 - e);
        for (var k = 0; k < 7; k++) {
          final a = k * pi / 3.5 + 0.3;
          canvas.drawCircle(t + Offset(cos(a), sin(a) - 0.4) * (10 + e * 34), 5 * (1 - e) + 1, cat);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CatSerbuan o) => o.v != v;
}

// ------------------------------------------------------------ Raja Kelawar

enum KeadaanKelawar { rehat, serang, kena, tewas }

/// Bos Bab 2: Raja Kelawar bermahkota dengan sayap mengepak.
class WatakRajaKelawar extends StatefulWidget {
  const WatakRajaKelawar({super.key, this.saiz = 220, this.keadaan = KeadaanKelawar.rehat});

  final double saiz;
  final KeadaanKelawar keadaan;

  @override
  State<WatakRajaKelawar> createState() => _WatakRajaKelawarState();
}

class _WatakRajaKelawarState extends State<WatakRajaKelawar> with TickerProviderStateMixin {
  late final AnimationController _jam = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  late final AnimationController _kesan = AnimationController(vsync: this, duration: _tempoh(widget.keadaan));

  static Duration _tempoh(KeadaanKelawar k) => switch (k) {
        KeadaanKelawar.serang => const Duration(milliseconds: 900),
        KeadaanKelawar.kena => const Duration(milliseconds: 800),
        KeadaanKelawar.tewas => const Duration(milliseconds: 2400),
        KeadaanKelawar.rehat => const Duration(milliseconds: 1),
      };

  @override
  void initState() {
    super.initState();
    if (widget.keadaan != KeadaanKelawar.rehat) _kesan.forward(from: 0);
  }

  @override
  void didUpdateWidget(WatakRajaKelawar lama) {
    super.didUpdateWidget(lama);
    if (widget.keadaan != lama.keadaan) {
      _kesan.duration = _tempoh(widget.keadaan);
      _kesan.forward(from: 0);
      if (widget.keadaan == KeadaanKelawar.tewas) {
        _jam.stop();
      } else if (!_jam.isAnimating) {
        _jam.repeat();
      }
    }
  }

  @override
  void dispose() {
    _jam.dispose();
    _kesan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.saiz,
      height: widget.saiz,
      child: AnimatedBuilder(
        animation: Listenable.merge([_jam, _kesan]),
        builder: (context, _) =>
            CustomPaint(painter: _CatRajaKelawar(widget.keadaan, _jam.value, _kesan.value)),
      ),
    );
  }
}

class _CatRajaKelawar extends CustomPainter {
  _CatRajaKelawar(this.keadaan, this.t, this.k);

  final KeadaanKelawar keadaan;
  final double t, k;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 220;
    var c = Offset(size.width / 2, size.height * 0.48 + sin(t * 2 * pi) * 6 * u);
    var skala = 1.0;
    var putar = 0.0;
    var kelabu = false;
    var legap = 1.0;
    switch (keadaan) {
      case KeadaanKelawar.serang:
        final f = sin(k * pi);
        skala = 1 + f * 0.18;
        c += Offset(-f * 40 * u, 0);
      case KeadaanKelawar.kena:
        c += Offset(sin(k * pi * 10) * 10 * u * (1 - k), 0);
      case KeadaanKelawar.tewas:
        kelabu = true;
        putar = k * 0.9;
        c += Offset(0, k * k * 120 * u);
        legap = (1 - max(0.0, k - 0.6) / 0.4).clamp(0.0, 1.0);
      case KeadaanKelawar.rehat:
        break;
    }
    canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, legap));
    canvas.translate(c.dx, c.dy);
    canvas.rotate(putar);
    canvas.scale(skala * u);

    final badanWarna = kelabu ? const Color(0xFF6B6B78) : const Color(0xFF3B1F5C);
    final sayapWarna = kelabu ? const Color(0xFF55555F) : const Color(0xFF2A1440);
    final dalamSayap = kelabu ? const Color(0xFF7A7A84) : const Color(0xFF7E3FA8);
    final garis = Paint()
      ..color = const Color(0xFF120A1C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;
    final kepak = keadaan == KeadaanKelawar.tewas ? 0.2 : sin(t * 2 * pi);

    // Sayap.
    for (final arah in const [-1.0, 1.0]) {
      final y = -30 - kepak * 34;
      final sayap = Path()
        ..moveTo(arah * 24, -18)
        ..quadraticBezierTo(arah * 60, y - 40, arah * 106, y)
        ..quadraticBezierTo(arah * 112, y + 40, arah * 98, y + 64)
        ..quadraticBezierTo(arah * 84, y + 44, arah * 72, y + 66)
        ..quadraticBezierTo(arah * 58, y + 48, arah * 46, y + 70)
        ..quadraticBezierTo(arah * 36, y + 52, arah * 22, 34)
        ..close();
      canvas.drawPath(sayap, Paint()..color = sayapWarna);
      final tulang = Paint()
        ..color = dalamSayap
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (final h in [(98.0, y + 64), (72.0, y + 66), (46.0, y + 70)]) {
        canvas.drawLine(Offset(arah * 30, -10), Offset(arah * h.$1, h.$2), tulang);
      }
      canvas.drawPath(sayap, garis);
    }

    // Badan & kepala.
    final badan = Rect.fromCenter(center: const Offset(0, 14), width: 70, height: 92);
    canvas.drawOval(badan, Paint()..color = badanWarna);
    canvas.drawOval(badan, garis);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, 26), width: 40, height: 52),
        Paint()..color = kelabu ? const Color(0xFF8C8C96) : const Color(0xFF9C6BC0));
    for (final arah in const [-1.0, 1.0]) {
      final telinga = Path()
        ..moveTo(arah * 8, -34)
        ..lineTo(arah * 30, -78)
        ..lineTo(arah * 32, -26)
        ..close();
      canvas.drawPath(telinga, Paint()..color = badanWarna);
      canvas.drawPath(telinga, garis);
    }
    final kepala = Rect.fromCenter(center: const Offset(0, -24), width: 66, height: 52);
    canvas.drawOval(kepala, Paint()..color = badanWarna);
    canvas.drawOval(kepala, garis);

    // Mahkota emas.
    if (!kelabu || k < 0.5) {
      final mahkota = Path()
        ..moveTo(-24, -46)
        ..lineTo(-26, -70)
        ..lineTo(-12, -58)
        ..lineTo(0, -76)
        ..lineTo(12, -58)
        ..lineTo(26, -70)
        ..lineTo(24, -46)
        ..close();
      canvas.drawPath(mahkota, Paint()..color = const Color(0xFFFFC83D));
      canvas.drawPath(mahkota, garis..strokeWidth = 3);
      canvas.drawCircle(const Offset(0, -58), 4, Paint()..color = const Color(0xFFE11D48));
    }

    // Mata menyala.
    final marah = keadaan == KeadaanKelawar.serang;
    if (keadaan == KeadaanKelawar.tewas) {
      final x = Paint()
        ..color = const Color(0xFF2B2B33)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      for (final ox in const [-13.0, 13.0]) {
        canvas.drawLine(Offset(ox - 6, -32), Offset(ox + 6, -20), x);
        canvas.drawLine(Offset(ox + 6, -32), Offset(ox - 6, -20), x);
      }
    } else {
      final cahaya = marah ? const Color(0xFFFF2D2D) : const Color(0xFFFFD43B);
      for (final ox in const [-13.0, 13.0]) {
        canvas.drawCircle(Offset(ox, -27), marah ? 12 : 9, Paint()
          ..color = cahaya.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        canvas.drawCircle(Offset(ox, -27), 7, Paint()..color = cahaya);
        canvas.drawCircle(Offset(ox, -27), 2.6, Paint()..color = const Color(0xFF1A0A0A));
      }
    }
    // Mulut & taring.
    final buka = marah ? 12.0 : 4.0;
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -10), width: 24, height: buka), Paint()..color = const Color(0xFF1A0A12));
    final taring = Paint()..color = Colors.white;
    for (final ox in const [-7.0, 7.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(ox - 3.5, -11)
          ..lineTo(ox + 3.5, -11)
          ..lineTo(ox, -11 + 10)
          ..close(),
        taring,
      );
    }

    // Kilat putih & bintang pening apabila terkena.
    if (keadaan == KeadaanKelawar.kena && k < 0.9) {
      canvas.drawOval(badan.inflate(30), Paint()..color = Color.fromRGBO(255, 255, 255, 0.6 * (1 - k)));
      final bintang = Paint()..color = const Color(0xFFFFE066);
      for (var i = 0; i < 3; i++) {
        final a = k * pi * 4 + i * 2 * pi / 3;
        canvas.drawCircle(Offset(cos(a) * 34, -86 + sin(a) * 8), 5, bintang);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CatRajaKelawar o) => o.t != t || o.k != k || o.keadaan != keadaan;
}
