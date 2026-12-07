import 'dart:math';

import 'package:flutter/widgets.dart';

import 'tema.dart';

const kelasPilihan = ['3 Arif', '3 Bestari', '3 Cerdik', '3 Dinamik'];

/// Kemajuan murid & tetapan (disimpan dalam memori semasa app dibuka).
class Kemajuan extends ChangeNotifier {
  String nama = '';
  int avatar = 0;
  String kelas = kelasPilihan.first;

  int bintang = 0;

  /// Peringkat tertinggi yang telah ditamatkan (0 = belum ada, 15 = bos tewas).
  int selesai = 0;
  final Map<int, int> bintangPeringkat = {};

  bool muzik = true;
  bool bunyi = true;
  bool petunjuk = true;
  bool modGuru = false;
  double saizJawi = 1.0;

  bool get logMasuk => nama.trim().isNotEmpty;

  bool dibuka(int peringkat) => modGuru || peringkat <= selesai + 1;

  void simpanProfil(String n, int a, String k) {
    nama = n.trim();
    avatar = a;
    kelas = k;
    notifyListeners();
  }

  void tambahBintang(int b) {
    bintang = max(0, bintang + b);
    notifyListeners();
  }

  void tamatPeringkat(int p, int bintangDapat) {
    if (p > selesai) selesai = p;
    bintangPeringkat[p] = max(bintangPeringkat[p] ?? 0, bintangDapat);
    notifyListeners();
  }

  void ubah(void Function() f) {
    f();
    Fon.skalaJawi = saizJawi;
    notifyListeners();
  }

  void setSemula() {
    bintang = 0;
    selesai = 0;
    bintangPeringkat.clear();
    notifyListeners();
  }
}

class KemajuanScope extends InheritedNotifier<Kemajuan> {
  const KemajuanScope({super.key, required Kemajuan super.notifier, required super.child});

  /// Baca dan dengar perubahan (skrin dibina semula).
  static Kemajuan of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KemajuanScope>()!.notifier!;

  /// Baca sahaja (untuk pengendali ketikan).
  static Kemajuan baca(BuildContext context) =>
      context.getInheritedWidgetOfExactType<KemajuanScope>()!.notifier!;
}
