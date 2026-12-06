import 'package:flutter/material.dart';

import '../data/silang.dart';
import '../tema.dart';
import 'ui.dart';

/// Grid silang kata Jawi. Dilukis kanan-ke-kiri: lajur 0 di sebelah kanan.
class GridSilang extends StatelessWidget {
  const GridSilang({
    super.key,
    required this.susunan,
    required this.isian,
    required this.siap,
    this.aktif,
    this.salah = const {},
    this.onTapSel,
    this.saizMaks = 46,
    this.lebarMaks = 430,
    this.tinggiMaks = 360,
  });

  final Susunan susunan;
  final Map<Sel, String> isian;
  final Set<int> siap;
  final int? aktif;
  final Set<Sel> salah;
  final ValueChanged<Sel>? onTapSel;
  final double saizMaks, lebarMaks, tinggiMaks;

  double get saiz {
    final a = lebarMaks / susunan.lajur, b = tinggiMaks / susunan.baris;
    return [a, b, saizMaks].reduce((x, y) => x < y ? x : y);
  }

  @override
  Widget build(BuildContext context) {
    final s = saiz;
    final selAktif = aktif == null ? <Sel>{} : susunan.letakKata(aktif!).sel.toSet();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < susunan.baris; r++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var c = 0; c < susunan.lajur; c++) _sel((r, c), s, selAktif),
              ],
            ),
        ],
      ),
    );
  }

  Widget _sel(Sel sel, double s, Set<Sel> selAktif) {
    final milik = susunan.milik[sel];
    if (milik == null) return SizedBox(width: s, height: s);

    final selesai = milik.any(siap.contains);
    final isAktif = selAktif.contains(sel);
    final isSalah = salah.contains(sel);
    final huruf = isian[sel];
    final no = susunan.nombor[sel];

    final Color latar;
    if (isSalah) {
      latar = const Color(0xFFFFD4D4);
    } else if (selesai) {
      latar = W.hijauMuda;
    } else if (isAktif) {
      latar = W.kuningMuda;
    } else {
      latar = Colors.white;
    }

    return Semantics(
      label: 'Petak ${sel.$1 + 1},${sel.$2 + 1}${huruf != null ? ' huruf $huruf' : ' kosong'}',
      button: onTapSel != null,
      child: GestureDetector(
        onTap: onTapSel == null ? null : () => onTapSel!(sel),
        child: Container(
          width: s,
          height: s,
          margin: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: latar,
            border: Border.all(color: isAktif ? W.oren : W.dakwat, width: isAktif ? 2.6 : 1.6),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Stack(
            children: [
              if (no != null)
                Positioned(
                  top: 1,
                  right: 3,
                  child: Text('$no', style: Fon.rumi(s * 0.26, w: FontWeight.w800, c: W.oren, h: 1)),
                ),
              if (huruf != null)
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: s * 0.06),
                    child: Text(
                      huruf,
                      style: Fon.jawi(s * 0.5, c: selesai ? W.hijau : W.dakwat, h: 1.1, skala: false),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Papan huruf Jawi (kanan ke kiri).
class PapanHuruf extends StatelessWidget {
  const PapanHuruf({
    super.key,
    required this.huruf,
    required this.onHuruf,
    this.onPadam,
    this.saiz = 40,
    this.lebar = 440,
    this.disorot = const {},
  });

  final List<String> huruf;
  final ValueChanged<String> onHuruf;
  final VoidCallback? onPadam;
  final double saiz, lebar;
  final Set<String> disorot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: lebar,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (final h in huruf)
              Timbul(
                key: ValueKey('kekunci_$h'),
                width: saiz,
                height: saiz,
                radius: 10,
                bayang: 3,
                sempadan: 2.4,
                padding: EdgeInsets.zero,
                warna: disorot.contains(h) ? W.kuningMuda : W.krimPutih,
                label: 'Huruf $h',
                onTap: () => onHuruf(h),
                child: Text(h, style: Fon.jawi(saiz * 0.5, h: 1.2, skala: false)),
              ),
            if (onPadam != null)
              Timbul(
                key: const ValueKey('kekunci_padam'),
                width: saiz * 1.8,
                height: saiz,
                radius: 10,
                bayang: 3,
                sempadan: 2.4,
                padding: EdgeInsets.zero,
                warna: const Color(0xFFFFD4D4),
                label: 'Padam',
                onTap: onPadam,
                child: const Icon(Icons.backspace_outlined, size: 20, color: W.merah),
              ),
          ],
        ),
      ),
    );
  }
}

/// Logik permainan silang kata yang dikongsi skrin Permainan & Lawan Bos.
class LogikSilang {
  LogikSilang(this.susunan, this.jawapan);

  final Susunan susunan;

  /// Senarai huruf setiap perkataan, ikut indeks kata.
  final List<List<String>> jawapan;

  final Map<Sel, String> isian = {};
  final Set<int> siap = {};
  final Set<Sel> terkunci = {};
  int? aktif;

  bool get semuaSiap => siap.length == jawapan.length;

  List<Sel> selKata(int k) => susunan.letakKata(k).sel;

  /// Ketik petak: pilih perkataan (tukar arah jika petak silang ditekan semula).
  void tekanSel(Sel s) {
    final milik = susunan.milik[s];
    if (milik == null) return;
    final belum = milik.where((k) => !siap.contains(k)).toList();
    if (belum.isEmpty) return;
    if (belum.length > 1 && belum.contains(aktif)) {
      aktif = belum.firstWhere((k) => k != aktif);
    } else {
      aktif = belum.first;
    }
  }

  void pilihKata(int k) {
    if (!siap.contains(k)) aktif = k;
  }

  /// Isi petak kosong pertama dalam perkataan aktif.
  bool taip(String h) {
    final k = aktif;
    if (k == null) return false;
    for (final s in selKata(k)) {
      if (!isian.containsKey(s)) {
        isian[s] = h;
        return true;
      }
    }
    return false;
  }

  /// Padam huruf terakhir (yang tidak terkunci) dalam perkataan aktif.
  void padam() {
    final k = aktif;
    if (k == null) return;
    for (final s in selKata(k).reversed) {
      if (isian.containsKey(s) && !terkunci.contains(s)) {
        isian.remove(s);
        return;
      }
    }
  }

  bool penuh(int k) => selKata(k).every(isian.containsKey);

  String ejaan(int k) => [for (final s in selKata(k)) isian[s] ?? ''].join();

  /// Semak perkataan aktif. Betul → kunci; salah → pulangkan petak salah.
  ({bool betul, Set<Sel> salah}) semak() {
    final k = aktif!;
    final sel = selKata(k);
    final salah = <Sel>{};
    for (var i = 0; i < sel.length; i++) {
      if (isian[sel[i]] != jawapan[k][i]) salah.add(sel[i]);
    }
    if (salah.isEmpty) {
      siap.add(k);
      terkunci.addAll(sel);
      return (betul: true, salah: salah);
    }
    return (betul: false, salah: salah);
  }

  /// Kosongkan petak yang salah (huruf silang yang betul dikekalkan).
  void buangSalah(Set<Sel> salah) {
    for (final s in salah) {
      if (!terkunci.contains(s)) isian.remove(s);
    }
  }

  /// Dedahkan satu huruf dalam perkataan aktif. Pulangkan false jika tiada.
  bool petunjuk() {
    final k = aktif;
    if (k == null) return false;
    final sel = selKata(k);
    for (var i = 0; i < sel.length; i++) {
      if (isian[sel[i]] != jawapan[k][i]) {
        isian[sel[i]] = jawapan[k][i];
        terkunci.add(sel[i]);
        return true;
      }
    }
    return false;
  }

  /// Pilih perkataan seterusnya yang belum siap.
  void seterusnya() {
    for (var k = 0; k < jawapan.length; k++) {
      if (!siap.contains(k)) {
        aktif = k;
        return;
      }
    }
    aktif = null;
  }
}
