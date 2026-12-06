import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

// ---- Gabung bingkai WebP tunggal menjadi WebP beranimasi (RIFF ANIM/ANMF) ----
List<int> _le(int v, int n) => [for (var i = 0; i < n; i++) (v >> (8 * i)) & 0xff];
List<int> _chunk(String id, List<int> data) =>
    [...id.codeUnits, ..._le(data.length, 4), ...data, if (data.length.isOdd) 0];

/// Ambil sub-chunk imej (ALPH/VP8/VP8L) daripada satu fail WebP.
List<int> _frameChunks(Uint8List f) {
  final out = <int>[];
  var o = 12;
  while (o + 8 <= f.length) {
    final id = String.fromCharCodes(f.sublist(o, o + 4));
    final len = f[o + 4] | f[o + 5] << 8 | f[o + 6] << 16 | f[o + 7] << 24;
    final padded = len + (len & 1);
    if (id == 'ALPH' || id == 'VP8 ' || id == 'VP8L') out.addAll(f.sublist(o, o + 8 + padded));
    o += 8 + padded;
  }
  return out;
}

Uint8List animatedWebp(List<Uint8List> frames, int w, int h, int ms) {
  final body = <int>[
    ..._chunk('VP8X', [0x12, 0, 0, 0, ..._le(w - 1, 3), ..._le(h - 1, 3)]), // animasi + alfa
    ..._chunk('ANIM', [0, 0, 0, 0, ..._le(0, 2)]), // latar telus, gelung tanpa henti
    for (final f in frames)
      ..._chunk('ANMF', [
        ..._le(0, 3), ..._le(0, 3), ..._le(w - 1, 3), ..._le(h - 1, 3), ..._le(ms, 3),
        0x02, // tanpa adunan: setiap bingkai ganti penuh
        ..._frameChunks(f),
      ]),
  ];
  return Uint8List.fromList(['R'.codeUnitAt(0), 'I'.codeUnitAt(0), 'F'.codeUnitAt(0), 'F'.codeUnitAt(0),
    ..._le(body.length + 4, 4), ...'WEBP'.codeUnits, ...body]);
}

// Pelayan kecil: hidangkan web/index.html dan terima bingkai PNG + GLB.
Future<void> main() async {
  final base = File(Platform.script.toFilePath()).parent.parent.path;
  final out = Directory('$base/out')..createSync(recursive: true);
  final frames = Directory('$base/out/frames')..createSync(recursive: true);
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8765);
  stdout.writeln('Pelayan di http://localhost:8765');
  await for (final req in server) {
    try {
      final p = req.uri.path;
      if (req.method == 'GET' && (p == '/' || p == '/index.html')) {
        req.response.headers.contentType = ContentType.html;
        req.response.add(File('$base/web/hidup.html').readAsBytesSync());
      } else if (req.method == 'GET' && (p == '/hidup.html' || p == '/ref.webp')) {
        req.response.headers.contentType =
            p.endsWith('.html') ? ContentType.html : ContentType('image', 'webp');
        req.response.add(File('$base/web$p').readAsBytesSync());
      } else if (req.method == 'POST' && p == '/wframe') {
        final i = int.parse(req.uri.queryParameters['i']!);
        final bytes = await req.fold<List<int>>([], (a, b) => a..addAll(b));
        Directory('${out.path}/wframes').createSync(recursive: true);
        File('${out.path}/wframes/f${i.toString().padLeft(3, '0')}.webp').writeAsBytesSync(bytes);
        req.response.write('ok');
      } else if (req.method == 'POST' && p == '/wsiap') {
        final q = req.uri.queryParameters;
        final n = int.parse(q['n']!), ms = int.parse(q['ms']!);
        final w = int.parse(q['w']!), h = int.parse(q['h']!);
        final frs = [
          for (var i = 0; i < n; i++)
            File('${out.path}/wframes/f${i.toString().padLeft(3, '0')}.webp').readAsBytesSync()
        ];
        final anim = animatedWebp(frs, w, h, ms);
        File('${out.path}/watak_hidup.webp').writeAsBytesSync(anim);
        File('${out.path}/watak_hidup_statik.webp').writeAsBytesSync(frs.first);
        req.response.write('WebP ${anim.length} bait, $n bingkai');
      } else if (req.method == 'POST' && p == '/frame') {
        final i = int.parse(req.uri.queryParameters['i']!);
        final bytes = await req.fold<List<int>>([], (a, b) => a..addAll(b));
        File('${frames.path}/f${i.toString().padLeft(3, '0')}.png').writeAsBytesSync(bytes);
        req.response.write('ok');
      } else if (req.method == 'POST' && p == '/glb') {
        final bytes = await req.fold<List<int>>([], (a, b) => a..addAll(b));
        File('${out.path}/watak_pengembara.glb').writeAsBytesSync(bytes);
        req.response.write('ok');
      } else if (req.method == 'POST' && p == '/siap') {
        final n = int.parse(req.uri.queryParameters['n']!);
        final ms = int.parse(req.uri.queryParameters['ms']!);
        img.Image? anim;
        for (var i = 0; i < n; i++) {
          final f = img.decodePng(File('${frames.path}/f${i.toString().padLeft(3, '0')}.png').readAsBytesSync())!;
          final c = img.copyResize(f, width: 330, interpolation: img.Interpolation.average);
          c.frameDuration = ms;
          if (anim == null) {
            anim = c;
          } else {
            anim.addFrame(c);
          }
        }
        anim!.loopCount = 0;
        final png = img.encodePng(anim, level: 9);
        File('${out.path}/watak_pengembara.png').writeAsBytesSync(png);
        // Bingkai pertama sebagai gambar statik
        final first = img.decodePng(File('${frames.path}/f000.png').readAsBytesSync())!;
        File('${out.path}/watak_pengembara_statik.png').writeAsBytesSync(
            img.encodePng(img.copyResize(first, width: 330, interpolation: img.Interpolation.average), level: 9));
        req.response.write('APNG ${png.length} bait, $n bingkai');
      } else {
        req.response.statusCode = 404;
      }
    } catch (e, s) {
      req.response.statusCode = 500;
      req.response.write('$e\n$s');
    }
    await req.response.close();
  }
}
