// Raksasa Gurita (bos Bab 3) – dilukis dengan kod, 8 lengan melambai.
//
// Keadaan: rehat (terapung), serang (menerkam & sembur dakwat),
// kena (berkelip putih + bintang pening), tewas (mata X, tenggelam + buih).

import 'dart:math';

import 'package:flutter/material.dart';

enum KeadaanGurita { rehat, serang, kena, tewas }

class WatakGurita extends StatefulWidget {
  const WatakGurita({super.key, this.saiz = 320, this.keadaan = KeadaanGurita.rehat});

  /// Lebar & tinggi kotak watak (reka bentuk asal 320 x 320).
  final double saiz;
  final KeadaanGurita keadaan;

  @override
  State<WatakGurita> createState() => _WatakGuritaState();
}

class _WatakGuritaState extends State<WatakGurita> with TickerProviderStateMixin {
  /// Jam berulang untuk lengan melambai, terapung dan kelip mata.
  late final AnimationController _jam = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  /// Kesan sekali bagi keadaan semasa (terkam, terkena, tenggelam).
  late final AnimationController _kesan = AnimationController(vsync: this, duration: _tempoh(widget.keadaan));

  static Duration _tempoh(KeadaanGurita k) => switch (k) {
        KeadaanGurita.serang => const Duration(milliseconds: 900),
        KeadaanGurita.kena => const Duration(milliseconds: 800),
        KeadaanGurita.tewas => const Duration(milliseconds: 2400),
        KeadaanGurita.rehat => const Duration(milliseconds: 1),
      };

  @override
  void initState() {
    super.initState();
    if (widget.keadaan != KeadaanGurita.rehat) _kesan.forward(from: 0);
  }

  @override
  void didUpdateWidget(WatakGurita lama) {
    super.didUpdateWidget(lama);
    if (widget.keadaan != lama.keadaan) {
      _kesan.duration = _tempoh(widget.keadaan);
      _kesan.forward(from: 0);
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
    final label = switch (widget.keadaan) {
      KeadaanGurita.rehat => 'Raksasa Gurita sedang terapung',
      KeadaanGurita.serang => 'Raksasa Gurita menyerang dan menyembur dakwat',
      KeadaanGurita.kena => 'Raksasa Gurita terkena serangan',
      KeadaanGurita.tewas => 'Raksasa Gurita tewas dan tenggelam',
    };
    return Semantics(
      label: label,
      image: true,
      child: SizedBox(
        width: widget.saiz,
        height: widget.saiz,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_jam, _kesan]),
            builder: (context, _) => CustomPaint(
              painter: _CatGurita(widget.keadaan, _jam.value * 6, _kesan.value),
            ),
          ),
        ),
      ),
    );
  }
}

class _CatGurita extends CustomPainter {
  _CatGurita(this.keadaan, this.t, this.k);

  final KeadaanGurita keadaan;
  final double t; // saat (0–6, berulang)
  final double k; // kemajuan kesan sekali 0–1

  static const _ungu = Color(0xFF7C3AED), _unguGelap = Color(0xFF4C1D95), _garis = Color(0xFF1D2B3A);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320);

    final serang = keadaan == KeadaanGurita.serang;
    final kena = keadaan == KeadaanGurita.kena;
    final tewas = keadaan == KeadaanGurita.tewas;

    // Gerakan badan bagi setiap keadaan.
    var dx = 0.0, dy = sin(t / 3 * 2 * pi) * 10 * (tewas ? 0 : 1), sudut = 0.0, skala = 1.0, legap = 1.0;
    if (serang) {
      final f = sin(k * pi);
      dx = -30 * f;
      skala = 1 + 0.09 * f;
    } else if (kena) {
      dx = sin(k * pi * 6) * 16 * (1 - k);
      sudut = sin(k * pi * 5) * 0.06 * (1 - k);
    } else if (tewas) {
      final naik = (k / 0.25).clamp(0.0, 1.0);
      final turun = ((k - 0.25) / 0.75).clamp(0.0, 1.0);
      dy = -14 * naik + 150 * Curves.easeIn.transform(turun);
      sudut = (-0.1 * naik + 0.42 * turun);
      legap = 1 - 0.8 * turun;
    }

    canvas.saveLayer(Rect.fromLTWH(-80, -80, 480, 560), Paint()..color = Color.fromRGBO(0, 0, 0, legap));
    canvas.translate(160 + dx, 160 + dy);
    canvas.rotate(sudut);
    canvas.scale(skala);
    canvas.translate(-160, -160);

    // Lengan: kelajuan lambai ikut keadaan.
    final laju = switch (keadaan) {
      KeadaanGurita.rehat => 1.0,
      KeadaanGurita.serang => 5.0,
      KeadaanGurita.kena => 7.0,
      KeadaanGurita.tewas => 0.5,
    };
    final lengan = Paint()
      ..color = _ungu
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    final garisLengan = Paint()
      ..color = _garis
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.round;
    final penyedut = Paint()..color = const Color(0xFFF5D0FE);
    final lengans = <Path>[];
    for (var i = 0; i < 8; i++) {
      final f = i / 7; // 0 kiri → 1 kanan
      final pangkal = Offset(92 + f * 136, 196);
      final arah = (f - 0.5) * 2; // -1..1
      final gelombang = sin(t * laju * 1.3 + i * 0.9) * 0.35;
      final ke = Offset(pangkal.dx + arah * 70 + gelombang * 40, 290 - (i.isEven ? 0 : 18));
      final kawal1 = Offset(pangkal.dx + arah * 20 - gelombang * 30, pangkal.dy + 40);
      final kawal2 = Offset(ke.dx - arah * 40 + gelombang * 50, ke.dy - 30);
      final hujung = Offset(ke.dx + arah * 18 + gelombang * 20, ke.dy - 18);
      final p = Path()
        ..moveTo(pangkal.dx, pangkal.dy)
        ..cubicTo(kawal1.dx, kawal1.dy, kawal2.dx, kawal2.dy, ke.dx, ke.dy)
        ..quadraticBezierTo(ke.dx + arah * 14, ke.dy + 8, hujung.dx, hujung.dy);
      lengans.add(p);
    }
    for (final p in lengans) {
      canvas.drawPath(p, garisLengan);
    }
    for (final p in lengans) {
      canvas.drawPath(p, lengan);
      // Penyedut di sepanjang lengan.
      for (final m in p.computeMetrics()) {
        for (var d = 26.0; d < m.length - 8; d += 15) {
          final tg = m.getTangentForOffset(d);
          if (tg != null) canvas.drawCircle(tg.position, 3.4, penyedut);
        }
      }
    }

    // Badan (kubah).
    final badan = Path()
      ..moveTo(68, 200)
      ..cubicTo(52, 108, 108, 44, 160, 44)
      ..cubicTo(212, 44, 268, 108, 252, 200)
      ..quadraticBezierTo(160, 226, 68, 200)
      ..close();
    canvas.drawPath(
      badan,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.95,
          colors: [Color(0xFFC4B5FD), Color(0xFF8B5CF6), _unguGelap],
          stops: [0, 0.5, 1],
        ).createShader(const Rect.fromLTWH(52, 44, 216, 182)),
    );
    canvas.drawPath(
      badan,
      Paint()
        ..color = _garis
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    // Bintik.
    final bintik = Paint()..color = const Color(0x664C1D95);
    for (final (o, r) in const [(Offset(110, 92), 10.0), (Offset(205, 84), 13.0), (Offset(232, 140), 8.0), (Offset(92, 150), 7.0)]) {
      canvas.drawCircle(o, r, bintik);
    }
    // Kilauan.
    canvas.drawOval(const Rect.fromLTWH(112, 62, 46, 20), Paint()..color = const Color(0x55FFFFFF));
    // Pipi.
    final pipi = Paint()..color = const Color(0x66F472B6);
    canvas.drawOval(const Rect.fromLTWH(86, 160, 34, 16), pipi);
    canvas.drawOval(const Rect.fromLTWH(200, 160, 34, 16), pipi);

    _muka(canvas, serang, kena, tewas);
    canvas.restore();

    // Kilatan putih semasa terkena.
    if (kena && k < 0.5) {
      canvas.drawPath(
        badan.shift(Offset(dx, dy)),
        Paint()..color = Color.fromRGBO(255, 255, 255, (0.5 - k) * 1.6),
      );
    }

    // Sembur dakwat ke kiri semasa menyerang.
    if (serang) {
      final dakwat = Paint()..color = const Color(0xFF1E1033);
      for (var i = 0; i < 9; i++) {
        final f = ((k * 1.4) - i * 0.06).clamp(0.0, 1.0);
        if (f <= 0 || f >= 1) continue;
        final p = Offset(150 - f * 250 + dx, 178 + sin(i * 1.7) * 26 * f + f * 30);
        canvas.drawCircle(p, (6 + i % 3 * 4) * (0.4 + f), dakwat..color = Color.fromRGBO(30, 16, 51, 1 - f * 0.6));
      }
    }

    // Bintang pening semasa terkena.
    if (kena) {
      for (var i = 0; i < 3; i++) {
        final a = t * 4 + i * 2.1;
        _bintang(canvas, Offset(160 + dx + cos(a) * 62, 40 + sin(a) * 14), 11);
      }
    }

    // Buih naik semasa tewas.
    if (tewas) {
      final buih = Paint()
        ..color = const Color(0xCCBAE6FD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      for (var i = 0; i < 7; i++) {
        final f = ((t * 0.6 + i * 0.37) % 1);
        canvas.drawCircle(Offset(110 + i * 18 + sin(f * 6 + i) * 6, 300 - f * 160), 4 + i % 3 * 3.0, buih);
      }
    }
    canvas.restore();
  }

  void _muka(Canvas canvas, bool serang, bool kena, bool tewas) {
    final garis = Paint()
      ..color = _garis
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    const kiri = Offset(124, 126), kanan = Offset(196, 126);

    if (tewas) {
      for (final c in [kiri, kanan]) {
        canvas.drawLine(c + const Offset(-14, -14), c + const Offset(14, 14), garis);
        canvas.drawLine(c + const Offset(14, -14), c + const Offset(-14, 14), garis);
      }
      canvas.drawPath(Path()..moveTo(140, 182)..quadraticBezierTo(160, 168, 180, 182), garis);
      return;
    }
    if (kena) {
      // Mata berpusing (pening).
      for (final c in [kiri, kanan]) {
        canvas.drawCircle(c, 20, Paint()..color = Colors.white);
        canvas.drawCircle(c, 20, garis..strokeWidth = 4);
        final lingkar = Path();
        for (var a = 0.0; a < pi * 4; a += 0.2) {
          final r = 2 + a * 1.2;
          final p = c + Offset(cos(a + t * 6), sin(a + t * 6)) * r;
          a == 0 ? lingkar.moveTo(p.dx, p.dy) : lingkar.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(lingkar, garis..strokeWidth = 2.4);
      }
      canvas.drawOval(const Rect.fromLTWH(146, 168, 28, 20), Paint()..color = _garis);
      return;
    }

    // Mata biasa / marah, berkelip setiap ~3 saat.
    final kelip = ((t % 3) > 2.85) ? 0.12 : 1.0;
    for (final c in [kiri, kanan]) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1, kelip);
      canvas.drawOval(const Rect.fromLTWH(-22, -24, 44, 48), Paint()..color = Colors.white);
      canvas.drawOval(const Rect.fromLTWH(-22, -24, 44, 48), garis..strokeWidth = 4);
      final anjak = serang ? -6.0 : 0.0;
      canvas.drawCircle(Offset(anjak, 4), 11, Paint()..color = _garis);
      canvas.drawCircle(Offset(anjak - 4, -1), 4, Paint()..color = Colors.white);
      canvas.restore();
    }
    if (serang) {
      // Kening marah & mulut bergigi.
      canvas.drawLine(const Offset(102, 92), const Offset(142, 106), garis..strokeWidth = 6);
      canvas.drawLine(const Offset(218, 92), const Offset(178, 106), garis);
      final mulut = Path()
        ..moveTo(136, 176)
        ..quadraticBezierTo(160, 160, 184, 176)
        ..quadraticBezierTo(160, 196, 136, 176)
        ..close();
      canvas.drawPath(mulut, Paint()..color = const Color(0xFF7F1D1D));
      canvas.drawPath(mulut, garis..strokeWidth = 4);
      final gigi = Paint()..color = Colors.white;
      for (var i = 0; i < 3; i++) {
        canvas.drawPath(
            Path()
              ..moveTo(144 + i * 12, 172)
              ..lineTo(150 + i * 12, 172)
              ..lineTo(147 + i * 12, 180)
              ..close(),
            gigi);
      }
    } else {
      // Senyum nakal.
      canvas.drawPath(Path()..moveTo(138, 172)..quadraticBezierTo(160, 190, 182, 172), garis..strokeWidth = 5);
    }
  }

  void _bintang(Canvas canvas, Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final a = -pi / 2 + i * pi / 5;
      final rr = i.isEven ? r : r * 0.45;
      final q = c + Offset(cos(a), sin(a)) * rr;
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    p.close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFFFD25E));
    canvas.drawPath(
        p,
        Paint()
          ..color = _garis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_CatGurita o) => o.t != t || o.k != k || o.keadaan != keadaan;
}
