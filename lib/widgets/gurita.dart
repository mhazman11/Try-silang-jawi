// Raksasa Gurita (bos Bab 3) – gurita kartun garang tetapi mesra, dilukis
// sepenuhnya dengan kod supaya setiap bahagian boleh beranimasi: tentakel
// beralun, mata berkelip & mengikut, kening, mulut dan topi lanun.
//
// Keadaan:
//  • rehat  – terapung, tentakel beralun, berkelip, senyum nakal, lengan "flex".
//  • serang – menerkam, muka merah, menjerit & menyembur dakwat.
//  • kena   – sakit: badan kemek, mata terpejam rapat (> <), mulut "aduh",
//             air mata terpercik, kesan hangus & asap, topi melompat, bintang pening.
//  • tewas  – mata berpusar, lidah terjelir, kelabu, tenggelam + buih, topi hanyut.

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
  /// Jam berulang (0–12 s) untuk alunan, kelipan mata dan terapung.
  late final AnimationController _jam = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  /// Kesan sekali bagi keadaan semasa (terkam, sakit, tenggelam).
  late final AnimationController _kesan = AnimationController(vsync: this, duration: _tempoh(widget.keadaan));

  static Duration _tempoh(KeadaanGurita k) => switch (k) {
        KeadaanGurita.serang => const Duration(milliseconds: 900),
        KeadaanGurita.kena => const Duration(milliseconds: 1100),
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
      KeadaanGurita.rehat => 'Raksasa Gurita terapung sambil tersenyum nakal',
      KeadaanGurita.serang => 'Raksasa Gurita menyerang dan menyembur dakwat',
      KeadaanGurita.kena => 'Raksasa Gurita terkena bola api dan kesakitan',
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
              painter: _CatGurita(widget.keadaan, _jam.value * 12, _kesan.value),
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu tentakel: pangkal, arah (radian, 0 = kanan, pi/2 = bawah), panjang,
/// lengkungan hujung dan fasa alunan.
class _Tentakel {
  const _Tentakel(this.x, this.y, this.arah, this.panjang, this.lingkar, this.fasa, {this.lengan = false});
  final double x, y, arah, panjang, lingkar, fasa;
  final bool lengan;
}

class _CatGurita extends CustomPainter {
  _CatGurita(this.keadaan, this.t, this.k);

  final KeadaanGurita keadaan;
  final double t; // saat (0–12, berulang)
  final double k; // kemajuan kesan sekali 0–1

  static const _garis = Color(0xFF3B1356);
  static const _ungu = Color(0xFFB34FD6);
  static const _unguTua = Color(0xFF7D2BA3);
  static const _unguCerah = Color(0xFFDB94F2);
  static const _penyedut = Color(0xFFFAD0EC);

  // Pusat kepala dalam ruang reka bentuk 320 x 320.
  static const _kepala = Offset(160, 118);

  static const _belakang = [
    _Tentakel(112, 168, 2.45, 104, -1.9, 0.0),
    _Tentakel(138, 176, 1.98, 98, -1.4, 1.3),
    _Tentakel(182, 176, 1.16, 98, 1.4, 2.1),
    _Tentakel(208, 168, 0.69, 104, 1.9, 3.4),
  ];
  static const _hadapan = [
    _Tentakel(122, 182, 2.05, 102, 2.3, 0.7),
    _Tentakel(148, 188, 1.72, 92, -2.0, 1.9),
    _Tentakel(172, 188, 1.42, 92, 2.0, 2.8),
    _Tentakel(198, 182, 1.09, 102, -2.3, 4.0),
  ];
  // Dua lengan diangkat ke atas seperti menunjukkan otot.
  static const _lengan = [
    _Tentakel(96, 152, 3.45, 82, 1.15, 0.4, lengan: true),
    _Tentakel(224, 152, -0.31, 82, -1.15, 2.6, lengan: true),
  ];

  bool get _serang => keadaan == KeadaanGurita.serang;
  bool get _kena => keadaan == KeadaanGurita.kena;
  bool get _tewas => keadaan == KeadaanGurita.tewas;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320);

    // ---- Gerakan seluruh badan.
    final apung = sin(t / 3 * 2 * pi);
    var dx = 0.0, dy = _tewas ? 0.0 : apung * 8, sudut = sin(t / 6 * 2 * pi) * 0.035;
    var sx = 1.0, sy = 1.0, legap = 1.0;
    if (_serang) {
      final f = sin(k * pi);
      dx = -36 * f;
      dy -= 12 * f;
      sx = sy = 1 + 0.12 * f;
    } else if (_kena) {
      // Kemek kerana sakit, kemudian melantun kembali.
      final f = (1 - k);
      dx = 22 * sin(k * pi) + sin(k * pi * 9) * 7 * f;
      sudut = sin(k * pi * 6) * 0.12 * f;
      sx = 1 + 0.18 * sin(k * pi * 3) * f;
      sy = 1 - 0.16 * sin(k * pi * 3) * f;
    } else if (_tewas) {
      final naik = (k / 0.25).clamp(0.0, 1.0);
      final turun = ((k - 0.25) / 0.75).clamp(0.0, 1.0);
      dy = -14 * naik + 165 * Curves.easeIn.transform(turun);
      sudut = -0.1 * naik + 0.45 * turun;
      legap = 1 - 0.85 * turun;
    }
    // Bernafas.
    final nafas = sin(t / 2 * 2 * pi);
    sx *= 1 + nafas * 0.018;
    sy *= 1 - nafas * 0.018;

    // Bayang di bawah.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(160 + dx * 0.5, 292), width: 250, height: 24),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, 0.28 * legap)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Lapisan warna bagi keadaan (kelabu, kilat putih, merah marah).
    final lapis = Paint()..color = Color.fromRGBO(0, 0, 0, legap);
    if (_tewas) {
      lapis.colorFilter = const ColorFilter.matrix([
        0.45, 0.35, 0.2, 0, 12, //
        0.3, 0.45, 0.2, 0, 12, //
        0.3, 0.35, 0.4, 0, 24, //
        0, 0, 0, 1, 0,
      ]);
    } else if (_kena && k < 0.22) {
      lapis.colorFilter = ColorFilter.mode(Color.fromRGBO(255, 236, 200, (0.22 - k) / 0.22 * 0.8), BlendMode.srcATop);
    } else if (_serang) {
      lapis.colorFilter = ColorFilter.mode(Color.fromRGBO(255, 40, 60, 0.22 * sin(k * pi)), BlendMode.srcATop);
    }
    canvas.saveLayer(const Rect.fromLTWH(-160, -160, 640, 640), lapis);

    final pusat = Offset(160 + dx, 170 + dy);
    canvas.save();
    canvas.translate(pusat.dx, pusat.dy);
    canvas.rotate(sudut);
    canvas.scale(sx, sy);
    canvas.translate(-160, -170);

    // Kekuatan & kelajuan alunan tentakel.
    final (laju, kuat) = switch (keadaan) {
      KeadaanGurita.rehat => (1.7, 1.0),
      KeadaanGurita.serang => (6.0, 1.7),
      KeadaanGurita.kena => (9.0, 1.5 * (1 - k) + 0.4),
      KeadaanGurita.tewas => (0.6, 0.5 * (1 - k)),
    };

    for (final te in _belakang) {
      _tentakel(canvas, te, laju, kuat, gelap: true);
    }
    _badan(canvas);
    for (final te in _hadapan) {
      _tentakel(canvas, te, laju, kuat);
    }
    for (final te in _lengan) {
      _tentakel(canvas, te, laju * 0.7, kuat * 0.8);
    }
    _muka(canvas);
    _topi(canvas);

    canvas.restore(); // transformasi badan
    canvas.restore(); // lapisan warna

    // ---- Kesan di luar badan.
    if (_serang) _dakwat(canvas, Offset(160 + dx, 160 + dy));
    if (_kena) _sakit(canvas, Offset(160 + dx, 170 + dy));
    if (_tewas) _buih(canvas);

    canvas.restore();
  }

  // ------------------------------------------------------------ Tentakel

  void _tentakel(Canvas canvas, _Tentakel te, double laju, double kuat, {bool gelap = false}) {
    const n = 16;
    final titik = <Offset>[];
    final arahTitik = <double>[];
    var p = Offset(te.x, te.y);
    var a = te.arah;
    final langkah = te.panjang / n;
    // Lengan "flex": lengkung naik turun perlahan.
    final flex = te.lengan && keadaan == KeadaanGurita.rehat ? sin(t * 2.2 + te.fasa) * 0.35 : 0.0;
    for (var i = 0; i <= n; i++) {
      final s = i / n;
      titik.add(p);
      arahTitik.add(a);
      final alun = sin(t * laju - s * 4.2 + te.fasa) * 0.32 * kuat * s;
      a = te.arah + (te.lingkar + flex) * s * s * 1.2 + alun;
      p += Offset(cos(a), sin(a)) * langkah;
    }

    // Badan tentakel tirus.
    final kiri = <Offset>[], kanan = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final s = i / n;
      final w = (te.lengan ? 24.0 : 27.0) * (1 - s * 0.78);
      final nrm = Offset(-sin(arahTitik[i]), cos(arahTitik[i]));
      kiri.add(titik[i] + nrm * (w / 2));
      kanan.add(titik[i] - nrm * (w / 2));
    }
    final path = Path()..moveTo(kiri.first.dx, kiri.first.dy);
    for (final q in kiri.skip(1)) {
      path.lineTo(q.dx, q.dy);
    }
    final hujung = titik.last;
    path.arcToPoint(kanan.last, radius: Radius.circular((kiri.last - kanan.last).distance / 2));
    for (final q in kanan.reversed.skip(1)) {
      path.lineTo(q.dx, q.dy);
    }
    path.close();

    final rect = path.getBounds();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: gelap ? const [_unguTua, Color(0xFF5E1F80)] : const [_ungu, _unguTua],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = _garis
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Penyedut di sebelah bawah tentakel hadapan.
    if (!gelap) {
      for (var i = 3; i < n - 1; i += 2) {
        final s = i / n;
        final nrm = Offset(-sin(arahTitik[i]), cos(arahTitik[i]));
        final w = (te.lengan ? 24.0 : 27.0) * (1 - s * 0.78);
        final c = titik[i] - nrm * (w * 0.18);
        final r = 5.2 * (1 - s * 0.7);
        canvas.drawCircle(c, r, Paint()..color = _penyedut);
        canvas.drawCircle(
            c,
            r,
            Paint()
              ..color = const Color(0xFFC86FB8)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.3);
      }
    }
    // Penumbuk kecil pada hujung lengan.
    if (te.lengan) {
      canvas.drawCircle(hujung, 11, Paint()..color = _ungu);
      canvas.drawCircle(
          hujung,
          11,
          Paint()
            ..color = _garis
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3);
    }
  }

  // ------------------------------------------------------------ Kepala

  Path _bentukKepala() {
    // Kepala bulat besar, lebih lebar di atas.
    return Path()
      ..moveTo(160, 32)
      ..cubicTo(228, 30, 258, 92, 246, 140)
      ..cubicTo(238, 176, 204, 196, 160, 196)
      ..cubicTo(116, 196, 82, 176, 74, 140)
      ..cubicTo(62, 92, 92, 30, 160, 32)
      ..close();
  }

  void _badan(Canvas canvas) {
    // Sirip "telinga".
    for (final kiri in [true, false]) {
      final m = kiri ? -1.0 : 1.0;
      final kepak = sin(t * 3 + (kiri ? 0 : 1.5)) * 0.12;
      canvas.save();
      canvas.translate(160 + m * 82, 104);
      canvas.rotate(m * (0.15 + kepak));
      final sirip = Path()
        ..moveTo(0, -18)
        ..quadraticBezierTo(m * 36, -30, m * 30, 4)
        ..quadraticBezierTo(m * 18, 18, 0, 16)
        ..close();
      canvas.drawPath(sirip, Paint()..color = _unguTua);
      canvas.drawPath(
          sirip,
          Paint()
            ..color = _garis
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5
            ..strokeJoin = StrokeJoin.round);
      canvas.restore();
    }

    final kepala = _bentukKepala();
    canvas.drawPath(
      kepala,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.5),
          radius: 0.95,
          colors: [_unguCerah, _ungu, _unguTua],
          stops: [0, 0.55, 1],
        ).createShader(const Rect.fromLTWH(70, 30, 180, 170)),
    );
    // Bintik-bintik.
    final bintik = Paint()..color = const Color(0x557D2BA3);
    for (final (x, y, r) in const [
      (120.0, 58.0, 7.0), (140.0, 44.0, 4.5), (200.0, 60.0, 6.0), (218.0, 82.0, 4.0),
      (98.0, 86.0, 4.5), (178.0, 46.0, 3.5), (230.0, 110.0, 5.0), (90.0, 116.0, 3.5),
    ]) {
      canvas.drawCircle(Offset(x, y), r, bintik);
    }
    // Kilauan.
    canvas.drawOval(const Rect.fromLTWH(104, 46, 34, 18), Paint()..color = const Color(0x66FFFFFF));
    canvas.drawPath(
        kepala,
        Paint()
          ..color = _garis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5);

    // Kesan hangus selepas terkena bola api.
    if (_kena) {
      final hangus = Paint()..color = Color.fromRGBO(40, 20, 30, 0.55 * (1 - k * 0.6));
      canvas.drawOval(const Rect.fromLTWH(92, 70, 26, 14), hangus);
      canvas.drawOval(const Rect.fromLTWH(196, 150, 22, 12), hangus);
      canvas.drawOval(const Rect.fromLTWH(150, 42, 18, 10), hangus);
    }
  }

  // ------------------------------------------------------------ Muka

  void _muka(Canvas canvas) {
    final mataK = Offset(_kepala.dx - 30, _kepala.dy), mataKn = Offset(_kepala.dx + 30, _kepala.dy);
    final gelap = Paint()..color = _garis;
    final garisTebal = Paint()
      ..color = _garis
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Pipi merah jambu.
    final pipi = Paint()
      ..color = Color.fromRGBO(255, 110, 150, _kena ? 0.75 : 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawOval(Rect.fromCenter(center: const Offset(104, 150), width: 34, height: 18), pipi);
    canvas.drawOval(Rect.fromCenter(center: const Offset(216, 150), width: 34, height: 18), pipi);

    if (_kena) {
      // Mata terpejam rapat kesakitan: > <
      for (final (c, m) in [(mataK, 1.0), (mataKn, -1.0)]) {
        final p = Path()
          ..moveTo(c.dx - 13 * m, c.dy - 11)
          ..lineTo(c.dx + 9 * m, c.dy)
          ..lineTo(c.dx - 13 * m, c.dy + 11);
        canvas.drawPath(p, garisTebal);
      }
      // Kening terangkat sedih.
      canvas.drawLine(const Offset(114, 86), const Offset(146, 78), garisTebal);
      canvas.drawLine(const Offset(206, 86), const Offset(174, 78), garisTebal);
      // Mulut "aduh" bergelombang.
      final buka = 0.6 + 0.4 * sin(t * 18).abs();
      final mulut = Rect.fromCenter(center: const Offset(160, 160), width: 30, height: 22 * buka);
      canvas.drawOval(mulut, gelap);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(160, mulut.bottom - 4), width: 16, height: 7), Paint()..color = const Color(0xFFF472B6));
      return;
    }

    if (_tewas) {
      // Mata berpusar.
      for (final c in [mataK, mataKn]) {
        canvas.drawCircle(c, 15, Paint()..color = Colors.white);
        final p = Path()..moveTo(c.dx, c.dy);
        for (var i = 0; i <= 40; i++) {
          final a = i / 40 * 4 * pi + t * 4;
          final r = i / 40 * 12;
          p.lineTo(c.dx + cos(a) * r, c.dy + sin(a) * r);
        }
        canvas.drawPath(
            p,
            Paint()
              ..color = _garis
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5);
      }
      // Mulut berombak + lidah terjelir.
      final mulut = Path()..moveTo(138, 158);
      for (var x = 138.0; x <= 182; x += 4) {
        mulut.lineTo(x, 158 + sin((x - 138) / 44 * 3 * pi) * 3);
      }
      canvas.drawPath(mulut, garisTebal);
      final lidah = RRect.fromRectAndCorners(const Rect.fromLTWH(160, 158, 16, 18),
          bottomLeft: const Radius.circular(8), bottomRight: const Radius.circular(8));
      canvas.drawRRect(lidah, Paint()..color = const Color(0xFFF472B6));
      canvas.drawRRect(
          lidah,
          Paint()
            ..color = _garis
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5);
      return;
    }

    // Mata biasa / marah: berkelip setiap ~3.4 s, anak mata memandang pengembara (kiri).
    final fasaKelip = t % 3.4;
    final kelip = fasaKelip < 0.14 ? (1 - (fasaKelip / 0.07 - 1).abs()) : 0.0;
    final tinggiMata = (_serang ? 22.0 : 32.0) * (1 - kelip * 0.92);
    final lirik = Offset(-4 + sin(t * 0.9) * 2.5, 2 + cos(t * 0.7) * 1.5);
    for (final c in [mataK, mataKn]) {
      final mata = Rect.fromCenter(center: c, width: 30, height: tinggiMata);
      canvas.drawOval(mata, Paint()..color = Colors.white);
      if (tinggiMata > 8) {
        canvas.save();
        canvas.clipPath(Path()..addOval(mata));
        canvas.drawCircle(c + lirik, _serang ? 8 : 10, Paint()..color = const Color(0xFF3A2416));
        canvas.drawCircle(c + lirik, _serang ? 5 : 6, gelap);
        canvas.drawCircle(c + lirik + const Offset(-3, -4), 3, Paint()..color = Colors.white);
        canvas.restore();
      }
      canvas.drawOval(
          mata,
          Paint()
            ..color = _garis
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3);
    }

    // Kening garang (lebih rendah ketika menyerang); bergerak sedikit.
    final kening = _serang ? 6.0 : sin(t * 1.3) * 1.5;
    canvas.drawLine(Offset(110, 88 + kening), Offset(148, 101 + kening), garisTebal..strokeWidth = 7);
    canvas.drawLine(Offset(210, 88 + kening), Offset(172, 101 + kening), garisTebal);
    garisTebal.strokeWidth = 5;

    if (_serang) {
      // Mulut terbuka besar menjerit.
      final mulut = Rect.fromCenter(center: const Offset(160, 160), width: 46, height: 32 * (0.6 + 0.4 * sin(k * pi)));
      canvas.drawOval(mulut, gelap);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(160, mulut.bottom - 6), width: 26, height: 10), Paint()..color = const Color(0xFFF472B6));
      canvas.drawRect(Rect.fromLTWH(150, mulut.top + 1, 8, 7), Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromLTWH(162, mulut.top + 1, 8, 7), Paint()..color = Colors.white);
    } else {
      // Senyum nakal senget + satu gigi.
      final senyum = Path()
        ..moveTo(136, 150)
        ..quadraticBezierTo(162, 176, 186, 146)
        ..quadraticBezierTo(162, 160, 136, 150)
        ..close();
      canvas.drawPath(senyum, gelap);
      canvas.drawRect(const Rect.fromLTWH(164, 152, 9, 7), Paint()..color = Colors.white);
      canvas.drawPath(
          senyum,
          Paint()
            ..color = _garis
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeJoin = StrokeJoin.round);
    }
  }

  // ------------------------------------------------------------ Topi lanun

  void _topi(Canvas canvas) {
    var naik = 0.0, putar = 0.0, ox = 0.0;
    if (_kena) {
      // Topi melompat ketika terkena.
      final f = sin(k * pi);
      naik = -30 * f;
      putar = 0.5 * f;
    } else if (_tewas) {
      // Topi terapung pergi.
      naik = -40 * k;
      ox = 40 * k;
      putar = 0.8 * k;
    } else if (_serang) {
      naik = -6 * sin(k * pi);
    }
    canvas.save();
    canvas.translate(188 + ox, 44 + naik);
    canvas.rotate(0.3 + putar + sin(t * 1.6) * 0.03);

    final kubah = Path()
      ..moveTo(-34, 6)
      ..quadraticBezierTo(-30, -30, 0, -32)
      ..quadraticBezierTo(30, -30, 34, 6)
      ..close();
    final tepi = Path()
      ..moveTo(-50, 8)
      ..quadraticBezierTo(-40, -8, -22, 2)
      ..quadraticBezierTo(0, -10, 22, 2)
      ..quadraticBezierTo(40, -8, 50, 8)
      ..quadraticBezierTo(0, 22, -50, 8)
      ..close();
    final hitam = Paint()..color = const Color(0xFF231A2E);
    final garis = Paint()
      ..color = const Color(0xFF110B17)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(kubah, hitam);
    canvas.drawPath(kubah, garis);
    canvas.drawPath(tepi, hitam);
    canvas.drawPath(
        tepi,
        Paint()
          ..color = const Color(0xFFE8B23A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    // Tengkorak kecil.
    final putih = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(0, -12), 7, putih);
    canvas.drawRect(const Rect.fromLTWH(-3.5, -7, 7, 5), putih);
    canvas.drawCircle(const Offset(-2.5, -13), 1.8, hitam);
    canvas.drawCircle(const Offset(2.5, -13), 1.8, hitam);
    final tulang = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-10, -2), const Offset(10, 4), tulang);
    canvas.drawLine(const Offset(10, -2), const Offset(-10, 4), tulang);
    canvas.restore();
  }

  // ------------------------------------------------------------ Kesan

  void _dakwat(Canvas canvas, Offset mulut) {
    for (var i = 0; i < 12; i++) {
      final f = ((k * 1.4) - i * 0.05).clamp(0.0, 1.0);
      if (f <= 0 || f >= 1) continue;
      final p = Offset(mulut.dx - f * 260, mulut.dy + sin(i * 1.7) * 30 * f + f * 26);
      canvas.drawCircle(p, (7 + i % 3 * 5) * (0.4 + f), Paint()..color = Color.fromRGBO(20, 8, 36, 1 - f * 0.6));
    }
  }

  void _sakit(Canvas canvas, Offset c) {
    // Air mata terpercik dari kedua-dua mata.
    for (var i = 0; i < 6; i++) {
      final kiri = i.isEven;
      final f = ((k * 1.6) - (i ~/ 2) * 0.18).clamp(0.0, 1.0);
      if (f <= 0 || f >= 1) continue;
      final m = kiri ? -1.0 : 1.0;
      final p = c + Offset(m * (40 + f * 60), -52 - sin(f * pi) * 46 + f * 40);
      final titis = Path()
        ..moveTo(p.dx, p.dy - 9)
        ..quadraticBezierTo(p.dx + 6, p.dy, p.dx, p.dy + 5)
        ..quadraticBezierTo(p.dx - 6, p.dy, p.dx, p.dy - 9)
        ..close();
      canvas.drawPath(titis, Paint()..color = Color.fromRGBO(125, 211, 252, 1 - f * 0.5));
    }
    // Asap kelabu naik dari kesan hangus.
    for (var i = 0; i < 5; i++) {
      final f = ((k * 1.2) + i * 0.17) % 1.0;
      final p = c + Offset(-50 + i * 26 + sin(f * 5 + i) * 8, -40 - f * 90);
      canvas.drawCircle(p, 8 + f * 14, Paint()..color = Color.fromRGBO(90, 90, 100, 0.45 * (1 - f) * (1 - k)));
    }
    // Bintang pening berpusing di atas kepala.
    for (var i = 0; i < 3; i++) {
      final a = t * 5 + i * 2.1;
      _bintang(canvas, c + Offset(cos(a) * 64, -150 + sin(a) * 12), 11);
    }
  }

  void _buih(Canvas canvas) {
    final buih = Paint()
      ..color = const Color(0xCCBAE6FD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (var i = 0; i < 7; i++) {
      final f = ((t * 0.6 + i * 0.37) % 1);
      canvas.drawCircle(Offset(110 + i * 18 + sin(f * 6 + i) * 6, 300 - f * 160), 4 + i % 3 * 3.0, buih);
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
          ..color = const Color(0xFF1D2B3A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_CatGurita o) => o.t != t || o.k != k || o.keadaan != keadaan;
}
