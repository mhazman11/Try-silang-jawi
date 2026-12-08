import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../tema.dart';

/// Kotak bergaris tebal dengan bayang pepejal (gaya storyboard).
BoxDecoration kotak({
  Color warna = Colors.white,
  double radius = 14,
  double sempadan = 3,
  double bayang = 0,
  Color garis = W.dakwat,
}) {
  return BoxDecoration(
    color: warna,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: garis, width: sempadan),
    boxShadow: bayang > 0 ? [BoxShadow(color: garis, offset: Offset(0, bayang))] : null,
  );
}

/// Butang timbul.
class Timbul extends StatelessWidget {
  const Timbul({
    super.key,
    required this.child,
    this.onTap,
    this.warna = Colors.white,
    this.radius = 14,
    this.bayang = 4,
    this.sempadan = 3,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    this.width,
    this.height,
    this.label,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color warna;
  final double radius, bayang, sempadan;
  final EdgeInsets padding;
  final double? width, height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: Container(
        width: width,
        height: height,
        decoration: kotak(warna: warna, radius: radius, sempadan: sempadan, bayang: bayang),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Padding(
              padding: padding,
              child: Center(widthFactor: 1, heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Butang kembali (segi empat kecil dengan anak panah), diikuti butang
/// rumah untuk terus ke laman utama (boleh dimatikan dengan [rumah]).
class ButangKembali extends StatelessWidget {
  const ButangKembali({super.key, this.onTap, this.label = 'Kembali', this.rumah = true});

  final VoidCallback? onTap;
  final String label;
  final bool rumah;

  @override
  Widget build(BuildContext context) {
    final kembali = Timbul(
      width: 44,
      height: 44,
      radius: 12,
      bayang: 3,
      padding: EdgeInsets.zero,
      label: label,
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: const Icon(Icons.chevron_left_rounded, size: 32, color: W.dakwat),
    );
    if (!rumah) return kembali;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [kembali, const SizedBox(width: 8), const ButangRumah()],
    );
  }
}

/// Butang rumah: tutup semua skrin dan kembali ke laman utama.
class ButangRumah extends StatelessWidget {
  const ButangRumah({super.key});

  @override
  Widget build(BuildContext context) {
    return Timbul(
      key: const ValueKey('butang_rumah'),
      width: 44,
      height: 44,
      radius: 12,
      bayang: 3,
      padding: EdgeInsets.zero,
      warna: W.kuning,
      label: 'Laman utama',
      onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
      child: const Icon(Icons.home_rounded, size: 26, color: W.dakwat),
    );
  }
}

/// Pil maklumat.
class Pil extends StatelessWidget {
  const Pil({
    super.key,
    required this.child,
    this.warna = Colors.white,
    this.sempadan = 3,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
  });

  final Widget child;
  final Color warna;
  final double sempadan;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: kotak(warna: warna, radius: 999, sempadan: sempadan),
      child: child,
    );
  }
}

class BarisHati extends StatelessWidget {
  const BarisHati({super.key, required this.nyawa, this.jumlah = 3, this.saiz = 20});

  final int nyawa, jumlah;
  final double saiz;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Nyawa $nyawa daripada $jumlah',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < jumlah; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Icon(Icons.favorite, size: saiz, color: i < nyawa ? W.merahHati : W.kelabuMuda),
            ),
        ],
      ),
    );
  }
}

/// Masa dalam bentuk m:ss (cth. 1:05).
String formatMasa(int saat) => '${saat ~/ 60}:${(saat % 60).toString().padLeft(2, '0')}';

/// Jam randik di bar atas ketika mengeja (dikemas kini setiap saat).
class PilMasa extends StatelessWidget {
  const PilMasa({super.key, required this.saat});

  final ValueListenable<int> saat;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: saat,
      builder: (context, s, _) => Semantics(
        label: 'Masa ${formatMasa(s)}',
        child: Pil(
          key: const ValueKey('pil_masa'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_rounded, color: W.ungu, size: 22),
              const SizedBox(width: 4),
              SizedBox(
                width: 46,
                child: Text(formatMasa(s), style: Fon.rumi(18, w: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PilBintang extends StatelessWidget {
  const PilBintang({super.key, required this.bintang});

  final int bintang;

  @override
  Widget build(BuildContext context) {
    return Pil(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: W.emas, size: 22),
          const SizedBox(width: 4),
          Text('$bintang', style: Fon.rumi(18, w: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// Lapisan pop-up gelap lut sinar dengan kad di tengah.
class PopUp extends StatelessWidget {
  const PopUp({super.key, required this.child, this.lebar = 440, this.warna = W.krim});

  final Widget child;
  final double lebar;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: const Color(0x731D2B3A),
        alignment: Alignment.center,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.7, end: 1),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          builder: (context, s, c) => Transform.scale(scale: s, child: c),
          child: Container(
            width: lebar,
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
            decoration: kotak(warna: warna, radius: 24, sempadan: 4, bayang: 8),
            child: child,
          ),
        ),
      ),
    );
  }
}
