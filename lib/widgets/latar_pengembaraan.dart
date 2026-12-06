// SilangJawi – latar pengembaraan harta karun & peta 3 tahap.
//
// Letak gambar dalam folder assets/images/ projek Flutter:
//   assets/images/latar_pengembaraan.jpg   (latar untuk setiap halaman)
//   assets/images/peta_harta_karun.jpg     (peta 3 tahap)
// dan daftarkan dalam pubspec.yaml:
//   flutter:
//     assets:
//       - assets/images/

import 'package:flutter/material.dart';

/// Latar yang sama untuk setiap halaman.
/// [redup] = true untuk pop-up (Jawapan Betul / Salah / Tetapan).
class LatarPengembaraan extends StatelessWidget {
  const LatarPengembaraan({super.key, required this.child, this.redup = false});

  final Widget child;
  final bool redup;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/latar_pengembaraan.jpg', fit: BoxFit.cover),
        if (redup) Container(color: const Color(0x611D2B3A)),
        SafeArea(child: child),
      ],
    );
  }
}

enum StatusPeringkat { selesai, semasa, dibuka, berkunci }

class Peringkat {
  const Peringkat(this.x, this.y, this.status);

  /// Kedudukan dalam peta reka bentuk 960 x 540 (sama seperti storyboard).
  final double x, y;
  final StatusPeringkat status;
}

/// Peta harta karun: gambar peta + butang peringkat diletak ikut nisbah,
/// jadi kedudukan kekal betul pada semua saiz skrin (telefon / tablet).
class PetaHartaKarun extends StatelessWidget {
  const PetaHartaKarun({super.key, required this.peringkat, required this.onPilih});

  final List<Peringkat> peringkat;
  final void Function(int index) onPilih;

  static const double _w = 960, _h = 540;

  Color _warna(StatusPeringkat s) => switch (s) {
        StatusPeringkat.selesai => const Color(0xFF17603F),
        StatusPeringkat.semasa => const Color(0xFFFFD25E),
        StatusPeringkat.dibuka => Colors.white,
        StatusPeringkat.berkunci => const Color(0xFFC9BFA6),
      };

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: LayoutBuilder(builder: (context, box) {
        final sx = box.maxWidth / _w, sy = box.maxHeight / _h;
        final saiz = 40 * sx;
        return Stack(children: [
          Positioned.fill(
            child: Image.asset('assets/images/peta_harta_karun.jpg', fit: BoxFit.cover),
          ),
          for (var i = 0; i < peringkat.length; i++)
            Positioned(
              left: peringkat[i].x * sx - saiz / 2,
              top: peringkat[i].y * sy - saiz / 2,
              width: saiz,
              height: saiz,
              child: GestureDetector(
                onTap: peringkat[i].status == StatusPeringkat.berkunci ? null : () => onPilih(i),
                child: Container(
                  decoration: BoxDecoration(
                    color: _warna(peringkat[i].status),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF5B3A1E), width: 3),
                    boxShadow: const [BoxShadow(color: Color(0xFF5B3A1E), offset: Offset(0, 3))],
                  ),
                  alignment: Alignment.center,
                  child: peringkat[i].status == StatusPeringkat.selesai
                      ? Icon(Icons.star, color: Colors.white, size: saiz * 0.5)
                      : peringkat[i].status == StatusPeringkat.berkunci
                          ? Icon(Icons.lock, color: const Color(0xFF5B3A1E), size: saiz * 0.45)
                          : Text('${i + 1}',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: saiz * 0.42)),
                ),
              ),
            ),
        ]);
      }),
    );
  }
}

// Contoh guna:
//
// Scaffold(
//   body: LatarPengembaraan(
//     child: Center(
//       child: PetaHartaKarun(
//         peringkat: const [
//           Peringkat(140, 432, StatusPeringkat.selesai),
//           Peringkat(193, 386, StatusPeringkat.selesai),
//           Peringkat(209, 343, StatusPeringkat.selesai),
//           Peringkat(452, 392, StatusPeringkat.selesai),
//           Peringkat(490, 298, StatusPeringkat.semasa),
//           Peringkat(528, 215, StatusPeringkat.dibuka),
//           Peringkat(718, 366, StatusPeringkat.berkunci),
//           Peringkat(850, 235, StatusPeringkat.berkunci),
//         ],
//         onPilih: (i) => Navigator.pushNamed(context, '/permainan', arguments: i),
//       ),
//     ),
//   ),
// )
//
// Nota: koordinat x,y di atas sudah diletak atas batu/jambatan/tangga dalam
// peta_harta_karun.jpg (saiz reka bentuk 960 x 540). Laras jika gambar ditukar.
