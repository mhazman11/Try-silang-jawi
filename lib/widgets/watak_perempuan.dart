// SilangJawi – watak budak perempuan pengembara (bertudung) untuk Home.
//
// assets/images/watak_perempuan.webp = gambar statik 1024 x 1536, latar telus.
// Animasi dibuat secara langsung (bukan WebP beranimasi): gambar dipetakan
// pada jaringan segi tiga dan setiap bucu digerakkan seperti watak lelaki
// (tools/watak_3d/web/hidup.html) – tangan melambai, tudung berkibar,
// kepala condong, badan bernafas & bergoyang. Kitaran 2.4 s.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WatakPerempuan extends StatefulWidget {
  const WatakPerempuan({super.key, this.lebar = 200, this.cermin = true, this.lelaki = false});

  /// Guna gambar & gerakan budak lelaki (assets/images/ikon_lelaki.webp, 1024 x 1536).
  final bool lelaki;

  /// Lebar dalam reka bentuk 960 x 540 (sama seperti watak lelaki).
  final double lebar;

  /// Terbalikkan mendatar supaya watak memandang ke kiri.
  final bool cermin;

  /// Matikan dalam ujian (animasi berulang menghalang pumpAndSettle).
  static bool animasi = true;

  @override
  State<WatakPerempuan> createState() => _WatakPerempuanState();
}

class _WatakPerempuanState extends State<WatakPerempuan> with SingleTickerProviderStateMixin {
  static final Map<bool, ui.Image> _imej = {};
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    if (!WatakPerempuan.animasi) return;
    _c.repeat();
    if (_imej[widget.lelaki] == null) _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await rootBundle
          .load(widget.lelaki ? 'assets/images/ikon_lelaki.webp' : 'assets/images/watak_perempuan.webp');
      final kod = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final f = await kod.getNextFrame();
      _imej[widget.lelaki] = f.image;
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imej = _imej[widget.lelaki];
    Widget isi = SizedBox(
      width: widget.lebar,
      height: widget.lebar * 1.5,
      child: imej == null ? null : RepaintBoundary(child: CustomPaint(painter: _CatWatak(imej, _c, widget.lelaki))),
    );
    if (widget.cermin) isi = Transform.flip(flipX: true, child: isi);
    return Semantics(
      label: widget.lelaki
          ? 'Budak pengembara memegang buku sambil melambai tangan'
          : 'Budak perempuan bertudung memegang buku sambil melambai tangan',
      image: true,
      child: isi,
    );
  }
}

class _CatWatak extends CustomPainter {
  _CatWatak(this.imej, this.masa, this.lelaki) : super(repaint: masa);
  final bool lelaki;

  final ui.Image imej;
  final Animation<double> masa;

  // Saiz imej asal dan bingkai pandangan (sama seperti watak lelaki).
  static const iw = 1024.0, ih = 1536.0, pad = 28.0;
  static const vw = iw + pad * 2, vh = vw * 3 / 2;
  static const vx0 = iw / 2 - vw / 2, vy0 = ih + 40 - vh;
  static const sx = 20, sy = 30;

  static Float32List? _tex;
  static Uint16List? _indeks;

  static double _ss(double a, double b, double x) {
    final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  static (double, double) _putar(double x, double y, double px, double py, double sudut) {
    final c = math.cos(sudut), s = math.sin(sudut);
    final dx = x - px, dy = y - py;
    return (px + dx * c - dy * s, py + dx * s + dy * c);
  }

  /// Gerakan bucu (piksel imej asal) pada fasa [a] (radian).
  static (double, double) _ubah(double x0, double y0, double a) {
    var x = x0, y = y0;
    // 1. Kepala & tudung condong perlahan di sekitar leher.
    final wh = _ss(470, 400, y0);
    if (wh > 0) (x, y) = _putar(x, y, 560, 430, 0.03 * math.sin(a) * wh);
    // 2. Tangan menghulur melambai (bahu, kemudian pergelangan).
    final jalur = _ss(380, 440, y0) * _ss(640, 580, y0);
    final wa = _ss(700, 780, x0) * jalur;
    if (wa > 0) (x, y) = _putar(x, y, 740, 540, -0.07 * math.sin(2 * a) * wa);
    final wf = _ss(850, 900, x0) * jalur;
    if (wf > 0) (x, y) = _putar(x, y, 880, 515, -0.14 * math.sin(2 * a + 0.7) * wf);
    // 3. Hujung tudung berkibar (gelombang bergerak ke hujung di kiri).
    final wt = _ss(360, 280, x0) * _ss(380, 430, y0) * _ss(640, 590, y0);
    if (wt > 0) {
      final amp = math.max(0.0, (360 - x0) / 300) * 18;
      y += math.sin(2 * a - x0 / 70) * amp * wt;
      x += math.cos(2 * a - x0 / 70) * amp * 0.35 * wt;
    }
    // 4. Bernafas (regang sedikit dari kaki).
    y = 1470 + (y - 1470) * (1 + 0.007 * math.sin(2 * a));
    // 5. Badan bergoyang, kaki kekal di tanah.
    final wb = math.max(0.0, (1470 - y0) / 1400);
    (x, y) = _putar(x, y, 530, 1470, 0.016 * math.sin(a) * wb);
    return (x, y);
  }

  /// Gerakan budak lelaki (sama seperti tools/watak_3d/web/hidup.html).
  static (double, double) _ubahLelaki(double x0, double y0, double a) {
    var x = x0, y = y0;
    final wh = _ss(500, 410, y0);
    if (wh > 0) (x, y) = _putar(x, y, 520, 470, 0.03 * math.sin(a) * wh);
    final jalur = _ss(330, 390, y0) * _ss(690, 610, y0);
    final wa = _ss(660, 760, x0) * jalur;
    if (wa > 0) (x, y) = _putar(x, y, 700, 560, -0.07 * math.sin(2 * a) * wa);
    final wf = _ss(820, 880, x0) * jalur;
    if (wf > 0) (x, y) = _putar(x, y, 850, 510, -0.14 * math.sin(2 * a + 0.7) * wf);
    final ws = _ss(400, 300, x0) * _ss(410, 450, y0) * _ss(640, 580, y0);
    if (ws > 0) {
      final amp = math.max(0.0, (390 - x0) / 350) * 16;
      y += math.sin(2 * a - x0 / 70) * amp * ws;
      x += math.cos(2 * a - x0 / 70) * amp * 0.35 * ws;
    }
    y = 1460 + (y - 1460) * (1 + 0.007 * math.sin(2 * a));
    final wb = math.max(0.0, (1460 - y0) / 1400);
    (x, y) = _putar(x, y, 520, 1460, 0.016 * math.sin(a) * wb);
    return (x, y);
  }

  static void _sediakan() {
    if (_tex != null) return;
    final tex = Float32List((sx + 1) * (sy + 1) * 2);
    var k = 0;
    for (var j = 0; j <= sy; j++) {
      for (var i = 0; i <= sx; i++) {
        tex[k++] = iw * i / sx;
        tex[k++] = ih * j / sy;
      }
    }
    final ind = Uint16List(sx * sy * 6);
    k = 0;
    for (var j = 0; j < sy; j++) {
      for (var i = 0; i < sx; i++) {
        final a = j * (sx + 1) + i, b = a + 1, c = a + sx + 1, d = c + 1;
        ind.setAll(k, [a, b, c, b, d, c]);
        k += 6;
      }
    }
    _tex = tex;
    _indeks = ind;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _sediakan();
    final tex = _tex!;
    final a = masa.value * math.pi * 2;
    final skala = size.width / vw;
    final pos = Float32List(tex.length);
    for (var k = 0; k < tex.length; k += 2) {
      final (x, y) = lelaki ? _ubahLelaki(tex[k], tex[k + 1], a) : _ubah(tex[k], tex[k + 1], a);
      pos[k] = (x - vx0) * skala;
      pos[k + 1] = (y - vy0) * skala;
    }
    final bucu = ui.Vertices.raw(VertexMode.triangles, pos, textureCoordinates: tex, indices: _indeks);
    final cat = Paint()
      ..filterQuality = FilterQuality.medium
      ..shader = ImageShader(imej, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage);
    canvas.drawVertices(bucu, BlendMode.srcOver, cat);
  }

  @override
  bool shouldRepaint(_CatWatak lama) => lama.imej != imej || lama.lelaki != lelaki;
}
