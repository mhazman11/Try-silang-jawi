// Raksasa Gurita (bos Bab 3) – lukisan gurita garang (ElevenLabs) yang
// dihidupkan dengan kod: tentakel bergelombang, badan bernafas, mata
// menyala.
//
// Keadaan: rehat (terapung & mengancam), serang (menerkam, mata merah
// menyala & sembur dakwat), kena (berkelip putih, bergegar + bintang pening),
// tewas (kelabu, tenggelam + buih).

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum KeadaanGurita { rehat, serang, kena, tewas }

/// Gambar gurita (lut sinar, 720 x 574).
const gambarGurita = 'assets/images/gurita_raksasa.png';

class WatakGurita extends StatefulWidget {
  const WatakGurita({super.key, this.saiz = 320, this.keadaan = KeadaanGurita.rehat});

  /// Lebar & tinggi kotak watak (reka bentuk asal 320 x 320).
  final double saiz;
  final KeadaanGurita keadaan;

  @override
  State<WatakGurita> createState() => _WatakGuritaState();
}

class _WatakGuritaState extends State<WatakGurita> with TickerProviderStateMixin {
  /// Jam berulang untuk tentakel, terapung dan cahaya mata.
  late final AnimationController _jam = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  /// Kesan sekali bagi keadaan semasa (terkam, terkena, tenggelam).
  late final AnimationController _kesan = AnimationController(vsync: this, duration: _tempoh(widget.keadaan));

  ui.Image? _gambar;
  ImageStream? _strim;
  late final _pendengar = ImageStreamListener((info, _) {
    if (mounted) setState(() => _gambar = info.image);
  });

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    final strim = const AssetImage(gambarGurita).resolve(createLocalImageConfiguration(context));
    if (strim.key != _strim?.key) {
      _strim?.removeListener(_pendengar);
      _strim = strim..addListener(_pendengar);
    }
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
    _strim?.removeListener(_pendengar);
    _jam.dispose();
    _kesan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = switch (widget.keadaan) {
      KeadaanGurita.rehat => 'Raksasa Gurita sedang terapung dengan garang',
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
              painter: _CatGurita(_gambar, widget.keadaan, _jam.value * 6, _kesan.value),
            ),
          ),
        ),
      ),
    );
  }
}

class _CatGurita extends CustomPainter {
  _CatGurita(this.gambar, this.keadaan, this.t, this.k);

  final ui.Image? gambar;
  final KeadaanGurita keadaan;
  final double t; // saat (0–6, berulang)
  final double k; // kemajuan kesan sekali 0–1

  static const _garis = Color(0xFF1D2B3A);

  // Kedudukan gambar dalam ruang reka bentuk 320 x 320.
  static const _kiri = 3.0, _atas = 42.0, _lebar = 314.0, _tinggi = 250.0;

  // Mata & paruh (pecahan gambar).
  static const _mataKiri = Offset(0.418, 0.112), _mataKanan = Offset(0.576, 0.112), _paruh = Offset(0.5, 0.47);

  static Offset _titik(Offset f) => Offset(_kiri + f.dx * _lebar, _atas + f.dy * _tinggi);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320);

    final serang = keadaan == KeadaanGurita.serang;
    final kena = keadaan == KeadaanGurita.kena;
    final tewas = keadaan == KeadaanGurita.tewas;

    // Gerakan badan bagi setiap keadaan.
    final apung = sin(t / 3 * 2 * pi);
    var dx = 0.0, dy = apung * 9 * (tewas ? 0 : 1), sudut = sin(t / 6 * 2 * pi) * 0.03, skala = 1.0, legap = 1.0;
    if (serang) {
      final f = sin(k * pi);
      dx = -34 * f;
      dy -= 10 * f;
      skala = 1 + 0.12 * f;
    } else if (kena) {
      dx = sin(k * pi * 6) * 16 * (1 - k);
      sudut = sin(k * pi * 5) * 0.08 * (1 - k);
      skala = 1 - 0.05 * sin(k * pi);
    } else if (tewas) {
      final naik = (k / 0.25).clamp(0.0, 1.0);
      final turun = ((k - 0.25) / 0.75).clamp(0.0, 1.0);
      dy = -14 * naik + 160 * Curves.easeIn.transform(turun);
      sudut = (-0.1 * naik + 0.42 * turun);
      legap = 1 - 0.85 * turun;
    }

    // Kelajuan & kekuatan gelombang tentakel.
    final (laju, kuat) = switch (keadaan) {
      KeadaanGurita.rehat => (1.6, 1.0),
      KeadaanGurita.serang => (6.0, 1.8),
      KeadaanGurita.kena => (8.0, 1.4),
      KeadaanGurita.tewas => (0.6, 0.5 * (1 - k)),
    };
    // Bernafas: kepala mengembang & mengecut perlahan.
    final nafas = 1 + sin(t / 2 * 2 * pi) * 0.025;

    canvas.saveLayer(const Rect.fromLTWH(-120, -120, 560, 600), Paint()..color = Color.fromRGBO(0, 0, 0, legap));
    final pusat = Offset(160 + dx, 170 + dy);
    canvas.translate(pusat.dx, pusat.dy);
    canvas.rotate(sudut);
    canvas.scale(skala);
    canvas.translate(-160, -170);

    // Bayang gelap di bawah gurita (rasa berat & mengancam).
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(160, 296), width: 250, height: 30),
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    final g = gambar;
    if (g != null) {
      _lukisBerombak(canvas, g, laju, kuat, nafas, serang: serang, kena: kena, tewas: tewas);
    }

    // Mata menyala (lebih terang & merah ketika menyerang).
    if (!tewas) {
      final denyut = 0.55 + 0.45 * (0.5 + 0.5 * sin(t * 2 * pi / 1.5));
      final warna = serang ? const Color(0xFFFF3B1F) : const Color(0xFFFFB020);
      final kuasa = serang ? 1.0 : (kena ? 0.3 : denyut);
      for (final m in [_mataKiri, _mataKanan]) {
        final c = _titik(m);
        canvas.drawCircle(
          c,
          serang ? 22 : 15,
          Paint()
            ..color = warna.withValues(alpha: 0.55 * kuasa)
            ..blendMode = BlendMode.plus
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        );
      }
    }
    canvas.restore();

    // Sembur dakwat ke kiri dari paruh semasa menyerang.
    if (serang) {
      final p0 = _titik(_paruh) + Offset(dx, dy);
      for (var i = 0; i < 12; i++) {
        final f = ((k * 1.4) - i * 0.05).clamp(0.0, 1.0);
        if (f <= 0 || f >= 1) continue;
        final p = Offset(p0.dx - f * 260, p0.dy + sin(i * 1.7) * 30 * f + f * 26);
        canvas.drawCircle(p, (7 + i % 3 * 5) * (0.4 + f), Paint()..color = Color.fromRGBO(20, 8, 36, 1 - f * 0.6));
      }
    }

    // Bintang pening semasa terkena.
    if (kena) {
      for (var i = 0; i < 3; i++) {
        final a = t * 4 + i * 2.1;
        _bintang(canvas, Offset(160 + dx + cos(a) * 62, 34 + sin(a) * 14), 11);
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

  /// Lukis gambar dalam jalur mendatar: bahagian atas (kepala) hampir
  /// tidak bergerak, bahagian bawah (tentakel) beralun seperti di dalam air.
  void _lukisBerombak(Canvas canvas, ui.Image g, double laju, double kuat, double nafas,
      {required bool serang, required bool kena, required bool tewas}) {
    final cat = Paint()..filterQuality = FilterQuality.medium;
    if (tewas) {
      cat.colorFilter = const ColorFilter.matrix([
        0.45, 0.35, 0.2, 0, 10, //
        0.3, 0.45, 0.2, 0, 10, //
        0.3, 0.35, 0.4, 0, 20, //
        0, 0, 0, 1, 0,
      ]);
    } else if (kena && k < 0.5) {
      // Kilatan putih ketika terkena.
      final w = (0.5 - k) * 2;
      cat.colorFilter = ColorFilter.mode(Color.fromRGBO(255, 255, 255, w * 0.85), BlendMode.srcATop);
    } else if (serang) {
      final w = sin(k * pi);
      cat.colorFilter = ColorFilter.mode(Color.fromRGBO(255, 40, 40, 0.25 * w), BlendMode.srcATop);
    }

    const jalur = 48;
    final sw = g.width.toDouble(), sh = g.height.toDouble();
    final jh = sh / jalur;
    for (var i = 0; i < jalur; i++) {
      final v = (i + 0.5) / jalur; // 0 atas → 1 bawah
      // Kekuatan alun naik dari leher (v≈0.35) ke hujung tentakel.
      final w = ((v - 0.32) / 0.68).clamp(0.0, 1.0);
      final alun = w * w;
      final ox = sin(t * laju - v * 7) * 7 * kuat * alun + sin(t * laju * 0.6 + v * 11) * 3 * kuat * alun;
      // Tentakel kembang-kuncup sedikit (seperti berenang).
      final lebar = 1 + sin(t * laju * 0.8 - v * 4) * 0.035 * kuat * alun;
      // Kepala bernafas.
      final kepala = 1 + (nafas - 1) * (1 - ((v - 0.25) / 0.25).clamp(0.0, 1.0));
      final dw = _lebar * lebar * kepala;
      final top = _atas + v * _tinggi - _tinggi / jalur / 2;
      final src = Rect.fromLTWH(0, i * jh, sw, jh + 1);
      final dst = Rect.fromLTWH(160 - dw / 2 + ox, top, dw, _tinggi / jalur + 0.6);
      canvas.drawImageRect(g, src, dst, cat);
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
  bool shouldRepaint(_CatGurita o) => o.t != t || o.k != k || o.keadaan != keadaan || o.gambar != gambar;
}
