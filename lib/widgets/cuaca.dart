// SilangJawi – kesan cuaca setiap tahap.
//
// Tahap 1 Padang Ceria  : cerah (latar pengembaraan biasa).
// Tahap 2 Bukit Berangin: salji turun, tiupan angin, tepi skrin berfros.
// Tahap 3 Puncak Petir  : hujan lebat, kilat jauh berkelip, sambaran kilat.
// Bos (Istana Lanun)    : ribut yang sama seperti Tahap 3.

import 'dart:math';

import 'package:flutter/material.dart';

import 'haiwan_bab2.dart';

//
// Bab 2 (Diftong, Vokal Berganding & Kata Ganda):
// Gua Kelawar          : gua gelap, cahaya obor berkelip, kelawar berterbangan.
// Gunung Berapi        : langit merah, bara api naik, abu turun, gegaran.
// Hutan Rimba          : sinar matahari dan daun gugur.
// Bos (Sarang Raja Kelawar): bara lahar & kelawar.
//
// Bab 3 (Kata Serapan):
// Pulau Menara Jam      : kabus pagi berarak.
// Pulau Kota Teknologi  : garis imbasan & percikan elektrik.
// Pulau Padang Pasir    : jerebu kuning & pasir bertiup.
// Bos (Pelabuhan Ribut) : laut ribut (hujan & kilat seperti Tahap 3).

enum Cuaca { cerah, salji, ribut, kabus, elektrik, pasir, laut, gua, gunung, hutan, sarang }

/// Cuaca bagi setiap tahap (4 = Istana Lanun).
Cuaca cuacaTahap(int tahap) => switch (tahap) {
      2 => Cuaca.salji,
      >= 3 => Cuaca.ribut,
      _ => Cuaca.cerah,
    };

/// Cuaca bagi setiap pulau Bab 3 (4 = Pelabuhan Ribut).
Cuaca cuacaBab3(int tahap) => switch (tahap) {
      1 => Cuaca.kabus,
      2 => Cuaca.elektrik,
      3 => Cuaca.pasir,
      _ => Cuaca.laut,
    };

/// Cuaca bagi setiap kawasan Bab 2 (4 = Sarang Raja Kelawar).
Cuaca cuacaBab2(int tahap) => switch (tahap) {
      1 => Cuaca.gua,
      2 => Cuaca.gunung,
      3 => Cuaca.hutan,
      _ => Cuaca.sarang,
    };

/// Cuaca bagi [tahap] dalam [bab].
Cuaca cuacaBab(int bab, int tahap) => switch (bab) {
      2 => cuacaBab2(tahap),
      3 => cuacaBab3(tahap),
      _ => cuacaTahap(tahap),
    };

/// Gambar latar bagi cuaca (null = latar pengembaraan biasa).
String? latarCuaca(Cuaca c) => switch (c) {
      Cuaca.salji => 'assets/images/latar_salji.jpg',
      Cuaca.ribut => 'assets/images/latar_petir.jpg',
      Cuaca.kabus => 'assets/images/bab3_menara_jam.jpg',
      Cuaca.elektrik => 'assets/images/bab3_teknologi.jpg',
      Cuaca.pasir => 'assets/images/bab3_padang_pasir.jpg',
      Cuaca.laut => 'assets/images/bab3_bos_gurita.jpg',
      Cuaca.gua => 'assets/images/bab2_gua.jpg',
      Cuaca.gunung => 'assets/images/bab2_gunung.jpg',
      Cuaca.hutan => 'assets/images/bab2_hutan.jpg',
      Cuaca.sarang => 'assets/images/bab2_bos.jpg',
      Cuaca.cerah => null,
    };

/// Bunyi suasana berulang bagi cuaca (lihat [Bunyi.suasana]).
String? bunyiCuaca(Cuaca c) => switch (c) {
      Cuaca.cerah => 'suasana_padang',
      Cuaca.salji => 'angin',
      Cuaca.ribut => 'hujan',
      Cuaca.kabus => 'suasana_menara',
      Cuaca.elektrik => 'suasana_teknologi',
      Cuaca.pasir => 'suasana_gurun',
      Cuaca.laut => 'suasana_laut',
      Cuaca.gua => 'suasana_gua',
      Cuaca.gunung || Cuaca.sarang => 'suasana_gunung',
      Cuaca.hutan => 'suasana_hutan',
    };

/// Lapisan cuaca yang bergerak. Letak di atas gambar latar, di bawah kandungan.
///
/// [kilat] – naikkan nombor ini untuk satu kilatan putih besar (sambaran).
class KesanCuaca extends StatefulWidget {
  const KesanCuaca({super.key, required this.cuaca, this.kilat = 0});

  final Cuaca cuaca;
  final int kilat;

  @override
  State<KesanCuaca> createState() => _KesanCuacaState();
}

class _KesanCuacaState extends State<KesanCuaca> with TickerProviderStateMixin {
  // Satu jam yang berulang setiap 60 saat; zarah dikira daripada masa.
  late final AnimationController _jam =
      AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
  late final AnimationController _sambar =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void didUpdateWidget(KesanCuaca lama) {
    super.didUpdateWidget(lama);
    if (widget.kilat != lama.kilat && widget.kilat > 0) _sambar.forward(from: 0);
  }

  @override
  void dispose() {
    _jam.dispose();
    _sambar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cuaca == Cuaca.cerah) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_jam, _sambar]),
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: switch (widget.cuaca) {
              Cuaca.salji => _CatSalji(_jam.value * 60),
              Cuaca.kabus => _CatKabus(_jam.value * 60),
              Cuaca.elektrik => _CatElektrik(_jam.value * 60),
              Cuaca.pasir => _CatPasir(_jam.value * 60),
              Cuaca.gua => _CatGua(_jam.value * 60),
              Cuaca.gunung => _CatGunung(_jam.value * 60, false),
              Cuaca.sarang => _CatGunung(_jam.value * 60, true),
              Cuaca.hutan => _CatHutan(_jam.value * 60),
              _ => _CatRibut(_jam.value * 60, _sambar.isAnimating ? _sambar.value : -1),
            },
          ),
        ),
      ),
    );
  }
}

/// Nombor rawak yang tetap bagi setiap zarah (lakaran stabil setiap bingkai).
double _r(int i, int k) {
  final x = sin(i * 12.9898 + k * 78.233) * 43758.5453;
  return x - x.floorToDouble();
}

class _CatSalji extends CustomPainter {
  _CatSalji(this.t);

  final double t; // saat

  @override
  void paint(Canvas canvas, Size s) {
    // Tepi berfros.
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = RadialGradient(
          radius: 0.9,
          colors: const [Color(0x00FFFFFF), Color(0x00FFFFFF), Color(0x8CE1F3FF), Color(0xE6F0FAFF)],
          stops: const [0, 0.62, 0.86, 1],
        ).createShader(Offset.zero & s),
    );

    // Tiupan angin: garis putih melengkung yang meluncur merentas skrin.
    final angin = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final kitar = 5.5 + i;
      final f = ((t + i * 2.3) % kitar) / kitar;
      final x = -400 + f * (s.width + 800);
      final y = s.height * (0.2 + i * 0.28);
      final pudar = sin(f * pi);
      angin.color = Color.fromRGBO(255, 255, 255, 0.75 * pudar);
      final p = Path()
        ..moveTo(x, y + 12)
        ..cubicTo(x + 80, y + 12, x + 120, y - 6, x + 200, y)
        ..cubicTo(x + 260, y + 6, x + 320, y + 14, x + 380, y - 4);
      canvas.drawPath(p, angin);
    }

    // Salji turun dan berayun.
    final salji = Paint()..color = Colors.white;
    for (var i = 0; i < 70; i++) {
      final laju = 40 + _r(i, 1) * 50; // px sesaat
      final saiz = 2 + _r(i, 2) * 4;
      final y = (_r(i, 3) * (s.height + 40) + t * laju) % (s.height + 40) - 20;
      final x = (_r(i, 4) * s.width + sin(t * (0.6 + _r(i, 5)) + i) * 18 + t * 12) % s.width;
      salji.color = Color.fromRGBO(255, 255, 255, 0.6 + _r(i, 6) * 0.4);
      canvas.drawCircle(Offset(x, y), saiz, salji);
    }
  }

  @override
  bool shouldRepaint(_CatSalji o) => o.t != t;
}

class _CatRibut extends CustomPainter {
  _CatRibut(this.t, this.sambar);

  final double t; // saat
  final double sambar; // 0–1 semasa sambaran, -1 jika tiada

  @override
  void paint(Canvas canvas, Size s) {
    // Langit ribut sedikit gelap di atas.
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x40140E3C), Color(0x10140E3C), Color(0x30140E3C)],
        ).createShader(Offset.zero & s),
    );

    // Hujan condong.
    final hujan = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 110; i++) {
      final laju = 650 + _r(i, 1) * 350;
      final panjang = 16 + _r(i, 2) * 16;
      final y = (_r(i, 3) * (s.height + 80) + t * laju) % (s.height + 80) - 40;
      final x = (_r(i, 4) * (s.width + 200) - t * laju * 0.18) % (s.width + 200) - 100;
      hujan.color = Color.fromRGBO(215, 225, 255, 0.35 + _r(i, 5) * 0.35);
      canvas.drawLine(Offset(x, y), Offset(x - panjang * 0.2, y + panjang), hujan);
    }

    // Kilat jauh berkelip setiap 7 saat.
    final f = (t % 7) / 7;
    double jauh = 0;
    if (f > 0.86 && f < 0.95) {
      jauh = [0.0, 0.5, 0.1, 0.4, 0.0][((f - 0.86) / 0.09 * 4).floor().clamp(0, 4)];
    }
    if (jauh > 0) canvas.drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(235, 230, 255, jauh * 0.55));

    // Kilatan putih besar semasa sambaran.
    if (sambar >= 0) {
      final o = sambar < 0.1 ? 0.95 : (sambar < 0.25 ? 0.25 : (sambar < 0.35 ? 0.75 : (1 - sambar) * 0.6));
      canvas.drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(255, 255, 255, o.clamp(0.0, 1.0)));
    }
  }

  @override
  bool shouldRepaint(_CatRibut o) => o.t != t || o.sambar != sambar;
}

/// Pulau Menara Jam: gumpalan kabus putih berarak perlahan dari kiri ke kanan.
class _CatKabus extends CustomPainter {
  _CatKabus(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0x1FFFFFFF));
    final cat = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    for (var i = 0; i < 9; i++) {
      final laju = 10 + _r(i, 1) * 16;
      final w = s.width * (0.35 + _r(i, 2) * 0.3);
      final x = (_r(i, 3) * (s.width + w) + t * laju) % (s.width + w) - w;
      final y = s.height * (0.08 + _r(i, 4) * 0.85);
      cat.color = Color.fromRGBO(255, 255, 255, 0.28 + _r(i, 5) * 0.22);
      canvas.drawOval(Rect.fromLTWH(x, y - 40, w, 80 + _r(i, 6) * 50), cat);
    }
  }

  @override
  bool shouldRepaint(_CatKabus o) => o.t != t;
}

/// Pulau Kota Teknologi: garis imbasan skrin dan percikan elektrik biru.
class _CatElektrik extends CustomPainter {
  _CatElektrik(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final garis = Paint()..color = const Color(0x140E7490);
    for (var y = (t * 30) % 6; y < s.height; y += 6) {
      canvas.drawRect(Rect.fromLTWH(0, y, s.width, 2), garis);
    }
    // Jalur imbasan terang turun perlahan.
    final yj = (t * 90) % (s.height + 120) - 60;
    canvas.drawRect(
      Rect.fromLTWH(0, yj, s.width, 60),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0067E8F9), Color(0x3367E8F9), Color(0x0067E8F9)],
        ).createShader(Rect.fromLTWH(0, yj, s.width, 60)),
    );
    // Percikan di tepi skrin.
    final p = Paint()
      ..color = const Color(0xFF67E8F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final kitar = 2.6 + i * 0.7;
      final f = ((t + i * 1.3) % kitar) / kitar;
      if (f > 0.12) continue;
      final c = Offset(_r(i, 1) * s.width, _r(i, 2) * s.height);
      p.color = Color.fromRGBO(103, 232, 249, 1 - f / 0.12);
      for (var k = 0; k < 5; k++) {
        final a = k * 1.26 + i;
        final path = Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(c.dx + cos(a) * 10, c.dy + sin(a) * 10 + 4)
          ..lineTo(c.dx + cos(a) * 22, c.dy + sin(a) * 22);
        canvas.drawPath(path, p);
      }
    }
  }

  @override
  bool shouldRepaint(_CatElektrik o) => o.t != t;
}

/// Pulau Padang Pasir: jerebu kuning dan butir pasir ditiup angin.
class _CatPasir extends CustomPainter {
  _CatPasir(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x1AF4C26B), Color(0x40E0A84E)],
        ).createShader(Offset.zero & s),
    );
    final butir = Paint();
    for (var i = 0; i < 90; i++) {
      final laju = 160 + _r(i, 1) * 220;
      final x = (_r(i, 2) * (s.width + 100) + t * laju) % (s.width + 100) - 50;
      final y = (_r(i, 3) * s.height + sin(t * 2 + i) * 10) % s.height;
      butir.color = Color.fromRGBO(196, 140, 60, 0.35 + _r(i, 4) * 0.4);
      canvas.drawLine(Offset(x, y), Offset(x - 6 - _r(i, 5) * 10, y + 1), butir..strokeWidth = 2);
    }
    // Pusaran pasir besar sekali-sekala.
    final f = (t % 9) / 9;
    if (f < 0.4) {
      final a = sin(f / 0.4 * pi);
      canvas.drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(224, 168, 78, 0.18 * a));
    }
  }

  @override
  bool shouldRepaint(_CatPasir o) => o.t != t;
}

/// Gua Kelawar: gua gelap dengan cahaya obor berkelip dan kelawar berterbangan.
class _CatGua extends CustomPainter {
  _CatGua(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    // Kegelapan di tepi; cahaya obor berkelip-kelip di tengah.
    final kelip = 0.9 + sin(t * 9) * 0.04 + sin(t * 23) * 0.03;
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.1),
          radius: 0.95 * kelip,
          colors: const [Color(0x00000000), Color(0x33060312), Color(0xB3060312), Color(0xE6060312)],
          stops: const [0, 0.45, 0.8, 1],
        ).createShader(Offset.zero & s),
    );
    // Kelawar kecil terbang merentas skrin.
    for (var i = 0; i < 6; i++) {
      final kitar = 7 + _r(i, 1) * 6;
      final f = ((t + _r(i, 2) * kitar) % kitar) / kitar;
      final kanan = i.isEven;
      final x = kanan ? -60 + f * (s.width + 120) : s.width + 60 - f * (s.width + 120);
      final y = s.height * (0.08 + _r(i, 3) * 0.45) + sin(f * pi * 6 + i) * 22;
      lukisKelawar(canvas, Offset(x, y), 26 + _r(i, 4) * 18, t * (3 + _r(i, 5) * 2) + i,
          warna: const Color(0xE61A1027));
    }
    // Titisan air dari siling.
    final titis = Paint()..color = const Color(0x8867E8F9);
    for (var i = 0; i < 5; i++) {
      final f = ((t * 0.5 + _r(i, 7)) % 1);
      canvas.drawOval(Rect.fromCenter(center: Offset(s.width * _r(i, 8), f * s.height * 0.9), width: 4, height: 9), titis);
    }
  }

  @override
  bool shouldRepaint(_CatGua o) => o.t != t;
}

/// Gunung Berapi: langit membara, bara api naik, abu turun dan gegaran.
/// [sarang] = sarang Raja Kelawar (lebih gelap, ada kelawar).
class _CatGunung extends CustomPainter {
  _CatGunung(this.t, this.sarang);

  final double t;
  final bool sarang;

  @override
  void paint(Canvas canvas, Size s) {
    final denyut = 0.5 + sin(t * 1.6) * 0.5;
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.fromRGBO(255, 80, 0, 0.10 + denyut * 0.08), const Color(0x00000000), Color.fromRGBO(255, 60, 0, 0.18 + denyut * 0.1)],
        ).createShader(Offset.zero & s),
    );
    // Bara api naik.
    for (var i = 0; i < 45; i++) {
      final laju = 40 + _r(i, 1) * 70;
      final y = s.height + 20 - ((_r(i, 2) * (s.height + 40) + t * laju) % (s.height + 40));
      final x = _r(i, 3) * s.width + sin(t * (1 + _r(i, 4)) + i) * 16;
      final a = (0.5 + _r(i, 5) * 0.5) * (y / s.height).clamp(0.2, 1.0);
      canvas.drawCircle(Offset(x, y), 1.5 + _r(i, 6) * 2.5, Paint()..color = Color.fromRGBO(255, 150 + (_r(i, 7) * 80).round(), 40, a));
    }
    // Abu kelabu turun perlahan.
    for (var i = 0; i < 30; i++) {
      final y = (_r(i, 8) * s.height + t * (14 + _r(i, 9) * 14)) % s.height;
      final x = (_r(i, 10) * s.width + t * 8) % s.width;
      canvas.drawCircle(Offset(x, y), 2, Paint()..color = const Color(0x55554E4A));
    }
    if (sarang) {
      for (var i = 0; i < 4; i++) {
        final f = ((t / (6 + i) + _r(i, 11)) % 1);
        final x = i.isEven ? -50 + f * (s.width + 100) : s.width + 50 - f * (s.width + 100);
        lukisKelawar(canvas, Offset(x, 40 + _r(i, 12) * 120 + sin(f * 20) * 14), 30, t * 4 + i, warna: const Color(0xE6180D24));
      }
    }
  }

  @override
  bool shouldRepaint(_CatGunung o) => o.t != t;
}

/// Hutan Rimba: sinar matahari menembusi kanopi dan daun hijau gugur.
class _CatHutan extends CustomPainter {
  _CatHutan(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    for (var i = 0; i < 3; i++) {
      final a = 0.08 + 0.05 * sin(t * 0.5 + i * 2);
      final x = s.width * (0.2 + i * 0.25);
      final sinar = Path()
        ..moveTo(x, -10)
        ..lineTo(x + 60, -10)
        ..lineTo(x + 260, s.height)
        ..lineTo(x + 120, s.height)
        ..close();
      canvas.drawPath(sinar, Paint()..color = Color.fromRGBO(255, 248, 200, a));
    }
    for (var i = 0; i < 18; i++) {
      final laju = 30 + _r(i, 1) * 30;
      final y = (_r(i, 2) * (s.height + 40) + t * laju) % (s.height + 40) - 20;
      final x = (_r(i, 3) * s.width + sin(t * (0.8 + _r(i, 4)) + i) * 40) % s.width;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * (1 + _r(i, 5)) + i);
      final daun = Path()
        ..moveTo(-8, 0)
        ..quadraticBezierTo(0, -6, 8, 0)
        ..quadraticBezierTo(0, 6, -8, 0)
        ..close();
      canvas.drawPath(daun, Paint()..color = Color.fromRGBO(60 + (_r(i, 6) * 80).round(), 150 + (_r(i, 7) * 60).round(), 50, 0.85));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CatHutan o) => o.t != t;
}

/// Panah kilat bercabang dari langit ke [sasaran] (koordinat pentas).
/// Tunjuk dengan menaikkan [kali]; panah pudar sendiri selepas 0.7 saat.
class PanahKilat extends StatefulWidget {
  const PanahKilat({super.key, required this.sasaran, required this.kali});

  final Offset sasaran;
  final int kali;

  @override
  State<PanahKilat> createState() => _PanahKilatState();
}

class _PanahKilatState extends State<PanahKilat> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));

  @override
  void didUpdateWidget(PanahKilat lama) {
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
        builder: (context, _) =>
            _c.isAnimating ? CustomPaint(size: Size.infinite, painter: _CatPanah(widget.sasaran, _c.value, widget.kali)) : const SizedBox.shrink(),
      ),
    );
  }
}

class _CatPanah extends CustomPainter {
  _CatPanah(this.sasaran, this.v, this.benih);

  final Offset sasaran;
  final double v;
  final int benih;

  @override
  void paint(Canvas canvas, Size s) {
    // Panah tumbuh dalam 30% pertama, kemudian pudar.
    final tumbuh = (v / 0.3).clamp(0.0, 1.0);
    final pudar = v < 0.6 ? 1.0 : (1 - (v - 0.6) / 0.4);
    final mula = Offset(sasaran.dx + 70, -10);
    final titik = <Offset>[mula];
    const n = 7;
    for (var i = 1; i < n; i++) {
      final f = i / n;
      final x = mula.dx + (sasaran.dx - mula.dx) * f + (i.isEven ? 1 : -1) * (18 + _r(benih + i, 7) * 26);
      titik.add(Offset(x, mula.dy + (sasaran.dy - mula.dy) * f));
    }
    titik.add(sasaran);
    final hujung = (titik.length - 1) * tumbuh;
    final p = Path()..moveTo(titik[0].dx, titik[0].dy);
    for (var i = 1; i < titik.length; i++) {
      if (i <= hujung) {
        p.lineTo(titik[i].dx, titik[i].dy);
      } else {
        final a = titik[i - 1], b = titik[i];
        final f = hujung - (i - 1);
        if (f > 0) p.lineTo(a.dx + (b.dx - a.dx) * f, a.dy + (b.dy - a.dy) * f);
        break;
      }
    }
    final cahaya = Paint()
      ..color = Color.fromRGBO(255, 212, 59, 0.55 * pudar)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final teras = Paint()
      ..color = Color.fromRGBO(255, 250, 220, pudar)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(p, cahaya);
    canvas.drawPath(p, teras);
    if (tumbuh >= 1) {
      canvas.drawCircle(sasaran, 34 * pudar, Paint()..color = Color.fromRGBO(255, 230, 120, 0.5 * pudar));
    }
  }

  @override
  bool shouldRepaint(_CatPanah o) => o.v != v;
}
