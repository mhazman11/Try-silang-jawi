// SilangJawi – tapak tanah berpasir tempat watak berdiri di laman utama.
//
// Dilukis terus (bukan gambar) supaya sebati dengan latar_pengembaraan.jpg:
// bayang lembut, tanah berpasir warna denai, rumput di tepi, batu kecil &
// bunga, serta bayang sentuhan di bawah kaki watak.

import 'dart:math' as math;

import 'package:flutter/material.dart';

class TapakTanah extends StatelessWidget {
  const TapakTanah({super.key, this.lebar = 270, this.tinggi = 84, this.cermin = false});

  final double lebar, tinggi;

  /// Terbalikkan susunan batu & bunga (untuk sisi kanan).
  final bool cermin;

  @override
  Widget build(BuildContext context) {
    Widget isi = CustomPaint(size: Size(lebar, tinggi), painter: _CatTapak());
    if (cermin) isi = Transform.flip(flipX: true, child: isi);
    return IgnorePointer(child: ExcludeSemantics(child: isi));
  }
}

class _CatTapak extends CustomPainter {
  static const _pasirTerang = Color(0xFFF2DCA6);
  static const _pasir = Color(0xFFE2BF7E);
  static const _pasirGelap = Color(0xFFC79A58);
  static const _rumput = Color(0xFF6FA63A);
  static const _rumputGelap = Color(0xFF3F7A26);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final pusat = Offset(w / 2, h * 0.55);
    final bujur = Rect.fromCenter(center: pusat, width: w * 0.92, height: h * 0.62);

    // 1. Bayang lembut di bawah tapak.
    canvas.drawOval(
      bujur.shift(const Offset(0, 6)).inflate(6),
      Paint()
        ..color = const Color(0x553B2A12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // 2. Lingkaran rumput (menyatukan tapak dengan semak latar).
    canvas.drawOval(
      bujur.inflate(5),
      Paint()
        ..color = _rumputGelap.withValues(alpha: 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // 3. Tanah berpasir (cerah di tengah, gelap di tepi).
    canvas.drawOval(
      bujur,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.1, -0.35),
          radius: 0.75,
          colors: [_pasirTerang, _pasir, _pasirGelap],
          stops: [0.0, 0.6, 1.0],
        ).createShader(bujur),
    );
    // Tekstur: bintik pasir halus.
    final r = math.Random(7);
    final bintik = Paint()..color = _pasirGelap.withValues(alpha: 0.45);
    for (var i = 0; i < 40; i++) {
      final a = r.nextDouble() * math.pi * 2, d = math.sqrt(r.nextDouble()) * 0.85;
      final p = pusat + Offset(math.cos(a) * bujur.width / 2 * d, math.sin(a) * bujur.height / 2 * d);
      canvas.drawCircle(p, 0.8 + r.nextDouble() * 1.4, bintik);
    }

    // 4. Bayang sentuhan di bawah kaki watak.
    canvas.drawOval(
      Rect.fromCenter(center: pusat + const Offset(4, -2), width: w * 0.42, height: h * 0.16),
      Paint()
        ..color = const Color(0x664A3214)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // 5. Rumpun rumput di sepanjang tepi tapak.
    final helai = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2;
    for (var i = 0; i < 26; i++) {
      final t = i / 25;
      final sudut = math.pi * (0.95 + t * 1.1); // separuh bujur sebelah belakang & sisi
      final pangkal = pusat + Offset(math.cos(sudut) * bujur.width / 2, math.sin(sudut) * bujur.height / 2 + 2);
      final tinggiHelai = 8 + r.nextDouble() * 12;
      helai.color = Color.lerp(_rumputGelap, _rumput, r.nextDouble())!;
      for (final condong in [-0.45, 0.0, 0.45]) {
        final hujung = pangkal + Offset(condong * tinggiHelai * 0.8, -tinggiHelai);
        canvas.drawPath(
          Path()
            ..moveTo(pangkal.dx, pangkal.dy)
            ..quadraticBezierTo(pangkal.dx + condong * 2, pangkal.dy - tinggiHelai * 0.6, hujung.dx, hujung.dy),
          helai,
        );
      }
    }
    // Rumput depan (sisi kiri & kanan bawah).
    for (final x in [0.1, 0.18, 0.82, 0.9]) {
      final pangkal = Offset(w * x, pusat.dy + bujur.height * 0.32);
      helai.color = _rumput;
      for (final condong in [-0.5, 0.0, 0.5]) {
        canvas.drawLine(pangkal, pangkal + Offset(condong * 9, -13), helai);
      }
    }

    // 6. Batu kecil.
    void batu(Offset c, double s) {
      final rect = Rect.fromCenter(center: c, width: s * 1.6, height: s);
      canvas.drawOval(rect.shift(const Offset(1.5, 2)), Paint()..color = const Color(0x553B2A12));
      canvas.drawOval(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD9D4C7), Color(0xFF8F887A)],
          ).createShader(rect),
      );
    }

    batu(Offset(w * 0.16, pusat.dy + 6), 12);
    batu(Offset(w * 0.23, pusat.dy + 11), 7);
    batu(Offset(w * 0.8, pusat.dy + 9), 10);

    // 7. Bunga kecil putih-kuning.
    for (final p in [Offset(w * 0.09, pusat.dy - 6), Offset(w * 0.88, pusat.dy - 4), Offset(w * 0.74, pusat.dy + 16)]) {
      for (var k = 0; k < 5; k++) {
        final a = k * math.pi * 2 / 5;
        canvas.drawCircle(p + Offset(math.cos(a), math.sin(a)) * 3, 2.4, Paint()..color = Colors.white);
      }
      canvas.drawCircle(p, 1.8, Paint()..color = const Color(0xFFF4B740));
    }
  }

  @override
  bool shouldRepaint(_CatTapak oldDelegate) => false;
}
