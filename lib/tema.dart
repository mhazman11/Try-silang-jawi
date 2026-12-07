import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'widgets/latar_pengembaraan.dart';

/// Warna rasmi SilangJawi (sama seperti storyboard).
class W {
  static const dakwat = Color(0xFF1D2B3A);
  static const krim = Color(0xFFFFF8EC);
  static const krimPutih = Color(0xFFFFFDF6);
  static const oren = Color(0xFFC2410C);
  static const hijau = Color(0xFF17603F);
  static const hijauMuda = Color(0xFFD9F2DF);
  static const kuning = Color(0xFFFFD25E);
  static const kuningMuda = Color(0xFFFFE08A);
  static const kuningPucat = Color(0xFFFFF3C4);
  static const merah = Color(0xFFB91C1C);
  static const merahHati = Color(0xFFD33A3A);
  static const maroon = Color(0xFF7A1F2B);
  static const kelabu = Color(0xFF4A5563);
  static const kelabuMuda = Color(0xFFE5E7EB);
  static const ungu = Color(0xFF3B3C7A);
  static const coklat = Color(0xFF5B3A1E);
  static const emas = Color(0xFFF4A93B);
}

/// Gaya teks: Baloo 2 untuk Rumi, Noto Naskh Arabic untuk Jawi.
class Fon {
  /// Matikan dalam ujian supaya fon tidak dimuat turun.
  static bool google = true;

  /// Skala huruf Jawi (dari Tetapan).
  static double skalaJawi = 1.0;

  static TextStyle rumi(double size, {FontWeight w = FontWeight.w700, Color c = W.dakwat, double? h, TextDecoration? deco}) {
    final s = TextStyle(fontSize: size, fontWeight: w, color: c, height: h, decoration: deco);
    return google ? GoogleFonts.baloo2(textStyle: s) : s;
  }

  static TextStyle jawi(double size, {FontWeight w = FontWeight.w700, Color c = W.dakwat, double? h, bool skala = true}) {
    final s = TextStyle(fontSize: size * (skala ? skalaJawi : 1), fontWeight: w, color: c, height: h);
    return google ? GoogleFonts.notoNaskhArabic(textStyle: s) : s;
  }
}

/// Saiz reka bentuk setiap skrin (landskap 16:9).
const double lebarPentas = 960, tinggiPentas = 540;

/// Bingkai setiap skrin: latar pengembaraan memenuhi skrin, kandungan
/// dilukis pada saiz 960 x 540 dan diskalakan supaya muat semua peranti.
class Pentas extends StatelessWidget {
  const Pentas({super.key, required this.child, this.redup = false, this.latar, this.lapisan});

  final Widget child;
  final bool redup;
  final String? latar;

  /// Lapisan penuh skrin antara latar dan kandungan (kesan cuaca).
  final Widget? lapisan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFCFE3A6),
      body: LatarPengembaraan(
        redup: redup,
        gambar: latar ?? LatarPengembaraan.gambarAsal,
        lapisan: lapisan,
        // SizedBox.expand memberi FittedBox saiz penuh supaya pentas
        // dibesarkan atau dikecilkan mengikut skrin.
        child: SizedBox.expand(
          child: FittedBox(
            child: SizedBox(width: lebarPentas, height: tinggiPentas, child: child),
          ),
        ),
      ),
    );
  }
}

/// Pergi ke skrin lain dengan peralihan pudar.
Future<T?> pergi<T>(BuildContext context, Widget skrin, {bool ganti = false}) {
  final route = PageRouteBuilder<T>(
    pageBuilder: (context, a, b) => skrin,
    transitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, a, b, child) => FadeTransition(opacity: a, child: child),
  );
  final nav = Navigator.of(context);
  return ganti ? nav.pushReplacement<T, Object?>(route) : nav.push<T>(route);
}
