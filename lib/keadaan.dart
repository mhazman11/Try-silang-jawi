import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tema.dart';

const kelasPilihan = ['3 Arif', '3 Bestari', '3 Cerdik', '3 Dinamik'];

/// Mata setiap peringkat = [mataBintang] untuk bintangnya + bonus masa
/// ([hadMasa] − saat menjawab, sekurang-kurangnya 0). Lebih cepat → lebih tinggi.
const mataBintang = 100, hadMasa = 180;

/// Petunjuk huruf menambah masa sebanyak ini (saat).
const dendaPetunjuk = 15;

int mataPeringkat(int saat) => mataBintang + max(0, hadMasa - saat);

/// Satu baris dalam Papan Markah (pemain yang menamatkan permainan).
class RekodMarkah {
  const RekodMarkah({
    required this.nama,
    required this.kelas,
    required this.avatar,
    required this.bintang,
    required this.saat,
    required this.mata,
  });

  final String nama, kelas;
  final int avatar, bintang, saat, mata;

  Map<String, Object> keJson() =>
      {'nama': nama, 'kelas': kelas, 'avatar': avatar, 'bintang': bintang, 'saat': saat, 'mata': mata};

  static RekodMarkah dariJson(Map<String, dynamic> j) => RekodMarkah(
        nama: j['nama'] as String,
        kelas: j['kelas'] as String,
        avatar: j['avatar'] as int,
        bintang: j['bintang'] as int,
        saat: j['saat'] as int,
        mata: j['mata'] as int,
      );

  /// Mata tertinggi dahulu; jika sama, masa paling cepat dahulu.
  static int banding(RekodMarkah a, RekodMarkah b) => a.mata != b.mata ? b.mata - a.mata : a.saat - b.saat;
}

/// Kemajuan murid & tetapan. Kemajuan peringkat disimpan dalam memori;
/// Papan Markah disimpan dalam peranti (shared_preferences).
class Kemajuan extends ChangeNotifier {
  static const _kunciPapan = 'papan_markah';

  /// Penghantar markah ke Papan Markah dalam talian (dipasang dalam `main`;
  /// null dalam ujian). Hanya murid yang sudah log masuk dihantar.
  static void Function(RekodMarkah rekod)? hantarDalamTalian;

  String nama = '';
  int avatar = 0;
  String kelas = kelasPilihan.first;

  /// Peringkat tertinggi yang telah ditamatkan (0 = belum ada, 15 = bos tewas).
  int selesai = 0;

  /// Masa terbaik (saat) bagi setiap peringkat yang telah ditamatkan.
  final Map<int, int> masaPeringkat = {};

  /// Bab 2 (Diftong, Vokal Berganding & Kata Ganda).
  int selesaiBab2 = 0;
  final Map<int, int> masaBab2 = {};

  /// Bab 3 (Kata Serapan): peringkat tertinggi yang ditamatkan dan masa terbaik.
  int selesaiBab3 = 0;
  final Map<int, int> masaBab3 = {};

  /// Pemain yang menamatkan permainan, tersusun ikut mata.
  final List<RekodMarkah> papanMarkah = [];

  /// Bab yang semua cabaran notanya sudah diselesaikan (serpihan peta lengkap).
  final Set<int> notaTamat = {};

  bool muzik = true;
  bool bunyi = true;
  bool petunjuk = true;
  bool modGuru = false;
  double saizJawi = 1.0;

  /// Mod paparan aplikasi. Sentiasa bermula sebagai murid; mod cikgu hanya
  /// dibuka selepas log masuk Google (akaun disahkan) atau PIN cikgu.
  bool modCikgu = false;

  /// Emel Google cikgu yang berdaftar pada peranti ini ('' = tiada).
  String emelCikgu = '';
  String namaCikgu = '';
  int? _pinCincang;

  bool get cikguBerdaftar => emelCikgu.isNotEmpty && _pinCincang != null;

  static int _cincangPin(String emel, String pin) {
    // FNV-1a 32 bit (selamat di web); PIN tidak disimpan sebagai teks biasa.
    var h = 0x811c9dc5;
    for (final c in 'silangjawi|${emel.toLowerCase()}|$pin'.codeUnits) {
      h ^= c;
      h = (h * 0x193 + ((h & 0xff) << 24)) & 0xffffffff;
    }
    return h;
  }

  /// Simpan akaun cikgu yang sudah disahkan beserta PIN baharu, lalu masuk mod cikgu.
  void daftarCikgu({required String emel, required String nama, required String pin}) {
    emelCikgu = emel;
    namaCikgu = nama;
    _pinCincang = _cincangPin(emel, pin);
    modCikgu = true;
    notifyListeners();
    _simpanCikgu();
  }

  /// PIN betul → masuk mod cikgu.
  bool masukDenganPin(String pin) {
    if (!cikguBerdaftar || _cincangPin(emelCikgu, pin) != _pinCincang) return false;
    modCikgu = true;
    notifyListeners();
    return true;
  }

  /// Kembali ke mod murid (ciri cikgu seperti buka semua peringkat dimatikan).
  void tukarKeMurid() {
    modCikgu = false;
    modGuru = false;
    notifyListeners();
  }

  /// Buang akaun cikgu daripada peranti ini.
  void logKeluarCikgu() {
    emelCikgu = '';
    namaCikgu = '';
    _pinCincang = null;
    tukarKeMurid();
    _simpanCikgu();
  }

  Future<void> muatCikgu() async {
    try {
      final sp = await SharedPreferences.getInstance();
      emelCikgu = sp.getString('cikgu_emel') ?? '';
      namaCikgu = sp.getString('cikgu_nama') ?? '';
      _pinCincang = sp.getInt('cikgu_pin');
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _simpanCikgu() async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (emelCikgu.isEmpty) {
        await sp.remove('cikgu_emel');
        await sp.remove('cikgu_nama');
        await sp.remove('cikgu_pin');
      } else {
        await sp.setString('cikgu_emel', emelCikgu);
        await sp.setString('cikgu_nama', namaCikgu);
        await sp.setInt('cikgu_pin', _pinCincang!);
      }
    } catch (_) {}
  }

  bool get logMasuk => nama.trim().isNotEmpty;

  /// Satu bintang bagi setiap peringkat yang ditamatkan.
  int get bintang => masaPeringkat.length + masaBab2.length + masaBab3.length;

  Iterable<int> get _semuaMasa => masaPeringkat.values.followedBy(masaBab2.values).followedBy(masaBab3.values);

  int get jumlahSaat => _semuaMasa.fold(0, (a, b) => a + b);

  int get mata => _semuaMasa.fold(0, (a, s) => a + mataPeringkat(s));

  String get namaPapan => logMasuk ? nama : 'Pengembara';

  bool dibuka(int peringkat, {int bab = 1}) => modGuru || peringkat <= selesaiBab(bab) + 1;

  /// Peringkat tertinggi yang ditamatkan dalam [bab].
  int selesaiBab(int bab) => switch (bab) { 2 => selesaiBab2, 3 => selesaiBab3, _ => selesai };

  /// Masa terbaik setiap peringkat dalam [bab].
  Map<int, int> masaBab(int bab) => switch (bab) { 2 => masaBab2, 3 => masaBab3, _ => masaPeringkat };

  /// Bos terakhir setiap bab ialah peringkat ini; menewaskannya memberi satu kunci.
  static const peringkatBosSemua = 15;

  /// Kunci daripada bos [bab] sudah diperoleh?
  bool adaKunci(int bab) => selesaiBab(bab) >= peringkatBosSemua;

  /// Bilangan kunci (0–3). Tiga kunci membuka Peti Harta Karun.
  int get kunci => [1, 2, 3].where(adaKunci).length;

  bool get petiBoleh => kunci == 3;

  void simpanProfil(String n, int a) {
    nama = n.trim();
    avatar = a;
    notifyListeners();
  }

  /// Log keluar murid: nama dan kemajuan dikosongkan (Papan Markah kekal).
  void logKeluar() {
    nama = '';
    avatar = 0;
    setSemula();
  }

  /// Tamat peringkat [p] dalam [saat]: bintang hanya sekali, masa terbaik disimpan.
  void tamatPeringkat(int p, int saat, {int bab = 1}) {
    if (bab == 2) {
      if (p > selesaiBab2) selesaiBab2 = p;
      masaBab2[p] = min(masaBab2[p] ?? saat, saat);
    } else if (bab == 3) {
      if (p > selesaiBab3) selesaiBab3 = p;
      masaBab3[p] = min(masaBab3[p] ?? saat, saat);
    } else {
      if (p > selesai) selesai = p;
      masaPeringkat[p] = min(masaPeringkat[p] ?? saat, saat);
    }
    notifyListeners();
    rekodPapanMarkah();
  }

  /// Masukkan pemain ke Papan Markah (dipanggil setiap kali peringkat tamat).
  /// Pemain yang sama (nama + kelas) hanya disimpan dengan mata terbaiknya.
  void rekodPapanMarkah() {
    final baru =
        RekodMarkah(nama: namaPapan, kelas: kelas, avatar: avatar, bintang: bintang, saat: jumlahSaat, mata: mata);
    if (logMasuk) hantarDalamTalian?.call(baru);
    final i = papanMarkah.indexWhere((r) => r.nama == baru.nama && r.kelas == baru.kelas);
    if (i >= 0) {
      if (RekodMarkah.banding(baru, papanMarkah[i]) >= 0) return;
      papanMarkah.removeAt(i);
    }
    papanMarkah
      ..add(baru)
      ..sort(RekodMarkah.banding);
    notifyListeners();
    _simpanPapan();
  }

  Future<void> muatPapanMarkah() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final senarai = sp.getStringList(_kunciPapan) ?? const [];
      // Gabung dengan rekod dalam memori; setiap pemain kekal dengan mata terbaiknya.
      final terbaik = <String, RekodMarkah>{};
      for (final r in [
        ...papanMarkah,
        for (final s in senarai) RekodMarkah.dariJson(jsonDecode(s) as Map<String, dynamic>),
      ]) {
        final kunci = '${r.nama}|${r.kelas}';
        final ada = terbaik[kunci];
        if (ada == null || RekodMarkah.banding(r, ada) < 0) terbaik[kunci] = r;
      }
      papanMarkah
        ..clear()
        ..addAll(terbaik.values)
        ..sort(RekodMarkah.banding);
      notifyListeners();
    } catch (_) {
      // Storan tidak tersedia: papan markah kekal dalam memori sahaja.
    }
  }

  Future<void> _simpanPapan() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setStringList(_kunciPapan, [for (final r in papanMarkah) jsonEncode(r.keJson())]);
    } catch (_) {}
  }

  void ubah(void Function() f) {
    f();
    Fon.skalaJawi = saizJawi;
    notifyListeners();
  }

  /// Set semula kemajuan (Papan Markah tidak dipadam).
  void setSemula() {
    selesai = 0;
    masaPeringkat.clear();
    selesaiBab2 = 0;
    masaBab2.clear();
    selesaiBab3 = 0;
    masaBab3.clear();
    notifyListeners();
  }
}

class KemajuanScope extends InheritedNotifier<Kemajuan> {
  const KemajuanScope({super.key, required Kemajuan super.notifier, required super.child});

  /// Baca dan dengar perubahan (skrin dibina semula).
  static Kemajuan of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<KemajuanScope>()!.notifier!;

  /// Baca sahaja (untuk pengendali ketikan).
  static Kemajuan baca(BuildContext context) => context.getInheritedWidgetOfExactType<KemajuanScope>()!.notifier!;
}
