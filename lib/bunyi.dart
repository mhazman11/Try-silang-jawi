import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'keadaan.dart';

/// Lagu tema, bunyi suasana dan kesan suara permainan.
///
/// - Lagu tema berulang sepanjang permainan (suis "Muzik latar" dalam Tetapan).
/// - Bunyi suasana bagi setiap latar (laut, angin, hujan, padang pasir...)
///   berulang tanpa putus (suis "Kesan bunyi").
/// - "Alhamdulillah" untuk jawapan betul, "Astaghfirullah" untuk jawapan salah
///   (suis "Kesan bunyi" dalam Tetapan).
class Bunyi {
  Bunyi._();

  /// Matikan dalam ujian (tiada pemain audio sebenar).
  static bool dayakan = true;

  static const _laguTema = 'audio/lagu_tema.mp3';
  static const _alhamdulillah = 'audio/alhamdulillah.mp3';
  static const _astaghfirullah = 'audio/astaghfirullah.mp3';

  static const _isipaduMuzik = 0.35;
  static const _isipaduRendah = 0.1;
  static const _isipaduSuasana = 0.45;

  static Kemajuan? _k;
  static final _muzik = _Gelung('lagu_tema');
  static AudioPlayer? _suara;
  static bool _muzikBerjalan = false;
  static bool _dijeda = false;
  static Timer? _pulih;

  /// Sambungkan kepada tetapan murid. Dipanggil sekali dalam `main`.
  static void pasang(Kemajuan k) {
    _k = k;
    k.addListener(segerak);
  }

  /// Mainkan atau hentikan lagu tema dan bunyi suasana ikut tetapan semasa.
  /// Di pelayar web, bunyi hanya boleh bermula selepas ketikan pertama,
  /// jadi fungsi ini juga dipanggil dari butang di laman utama.
  static Future<void> segerak() async {
    if (!dayakan) return;
    final mahu = (_k?.muzik ?? true) && !_dijeda;
    try {
      if (mahu && !_muzikBerjalan) {
        _muzikBerjalan = true;
        await _muzik.main(_laguTema, _isipaduMuzik);
      } else if (!mahu && _muzikBerjalan) {
        _muzikBerjalan = false;
        await _muzik.henti();
      }
    } catch (e) {
      // Contoh: pelayar menyekat autoplay sebelum ketikan pertama.
      debugPrint('Muzik belum dapat dimainkan: $e');
      _muzikBerjalan = false;
    }
    await _segerakSuasana();
  }

  /// Jeda bunyi bila app ke latar belakang; sambung bila kembali.
  static Future<void> jeda(bool ya) async {
    _dijeda = ya;
    await segerak();
  }

  // ---------- Bunyi suasana setiap latar ----------

  static final _suasana = _Gelung('suasana');

  /// Bunyi suasana yang diminta oleh skrin semasa, dan skrin pemiliknya.
  static String? _suasanaDiminta;
  static Object? _pemilikSuasana;

  /// Bunyi suasana yang sedang dimainkan.
  static String? _suasanaKini;

  static final _kesan = <AudioPlayer>[];
  static var _giliran = 0;

  /// Mainkan bunyi suasana berulang (cth. 'suasana_laut') bagi skrin [pemilik].
  ///
  /// Bila skrin ditutup panggil [lepasSuasana] dengan pemilik yang sama:
  /// bunyi hanya dihentikan jika tiada skrin lain yang sudah mengambil alih
  /// (cth. terus ke peringkat seterusnya).
  static Future<void> suasana(String? nama, {Object? pemilik}) async {
    _suasanaDiminta = nama;
    _pemilikSuasana = pemilik;
    await _segerakSuasana();
  }

  static Future<void> lepasSuasana(Object pemilik) async {
    if (!identical(_pemilikSuasana, pemilik)) return;
    await suasana(null);
  }

  static Future<void> _segerakSuasana() async {
    if (!dayakan) return;
    final mahu = (_k?.bunyi ?? true) && !_dijeda ? _suasanaDiminta : null;
    if (mahu == _suasanaKini) return;
    _suasanaKini = mahu;
    try {
      if (mahu == null) {
        await _suasana.henti();
      } else {
        await _suasana.main('audio/$mahu.mp3', _isipaduSuasana);
      }
    } catch (e) {
      debugPrint('Bunyi suasana tidak dapat dimainkan: $e');
      _suasanaKini = null;
    }
  }

  /// Kesan bunyi pendek: ais_ketuk, ais_pecah, guruh, buka_kunci.
  static Future<void> kesan(String nama, {double isipadu = 1}) async {
    if (!dayakan || !(_k?.bunyi ?? true)) return;
    try {
      if (_kesan.length < 3) _kesan.add(AudioPlayer(playerId: 'kesan_${_kesan.length}'));
      final p = _kesan[_giliran++ % _kesan.length];
      await p.stop();
      await p.play(AssetSource('audio/$nama.mp3'), volume: isipadu);
    } catch (e) {
      debugPrint('Kesan bunyi tidak dapat dimainkan: $e');
    }
  }

  static Future<void> betul() => _sebut(_alhamdulillah);

  static Future<void> salah() => _sebut(_astaghfirullah);

  static Future<void> _sebut(String fail) async {
    if (!dayakan || !(_k?.bunyi ?? true)) return;
    try {
      final p = _suara ??= AudioPlayer(playerId: 'suara');
      // Perlahankan muzik sebentar supaya suara jelas.
      _pulih?.cancel();
      if (_muzikBerjalan) _muzik.isipadu(_isipaduRendah);
      await p.stop();
      await p.play(AssetSource(fail), volume: 1);
      _pulih = Timer(const Duration(milliseconds: 1800), () {
        if (_muzikBerjalan) _muzik.isipadu(_isipaduMuzik);
      });
    } catch (e) {
      debugPrint('Suara tidak dapat dimainkan: $e');
    }
  }
}

/// Pemain bunyi berulang tanpa putus.
///
/// `ReleaseMode.loop` biasa meninggalkan senyap seketika setiap kali fail
/// mp3 bermula semula (terutamanya di pelayar web). Di sini dua pemain
/// bergilir: sebelum satu pusingan tamat, pusingan seterusnya sudah
/// bermula dan kedua-duanya dipudar silang, jadi bunyi tidak terpotong.
class _Gelung {
  _Gelung(String id)
      : _p = [AudioPlayer(playerId: '${id}_a'), AudioPlayer(playerId: '${id}_b')];

  final List<AudioPlayer> _p;

  /// Tempoh dua pusingan bertindih (pudar silang).
  static const _tindih = Duration(milliseconds: 1600);
  static const _langkah = Duration(milliseconds: 60);

  String? _fail;
  double _isipadu = 1;
  double _skala = 1;

  /// Naik setiap kali bunyi ditukar/dihentikan; kerja lama yang masih
  /// berjalan akan berhenti sendiri bila nombor ini berubah.
  int _generasi = 0;
  int _semasa = 0;
  Duration? _panjang;
  final _langganan = <StreamSubscription<Object?>>[];
  final _pudar = <int, Timer>{};

  Future<void> main(String fail, double isipadu) async {
    await henti();
    _fail = fail;
    _isipadu = isipadu;
    _skala = 1;
    final g = ++_generasi;
    _panjang = null;
    await _mulakan(0, g, pudarMasuk: false);
  }

  Future<void> henti() async {
    _generasi++;
    _fail = null;
    for (final s in _langganan) {
      await s.cancel();
    }
    _langganan.clear();
    for (final t in _pudar.values) {
      t.cancel();
    }
    _pudar.clear();
    for (final p in _p) {
      await p.stop();
    }
  }

  /// Ubah isipadu (cth. perlahankan muzik ketika suara dimainkan).
  void isipadu(double v) {
    _skala = _isipadu == 0 ? 1 : v / _isipadu;
    _p[_semasa].setVolume(_isipadu * _skala);
  }

  Future<void> _mulakan(int i, int g, {required bool pudarMasuk}) async {
    final fail = _fail;
    if (fail == null || g != _generasi) return;
    final p = _p[i];
    _semasa = i;
    await p.setReleaseMode(ReleaseMode.stop);
    await p.play(AssetSource(fail), volume: pudarMasuk ? 0 : _isipadu * _skala);
    if (g != _generasi) {
      await p.stop();
      return;
    }
    if (pudarMasuk) _pudarKe(i, 0, 1, g);

    _panjang ??= await p.getDuration();
    var bertukar = false;
    void tukar() {
      if (bertukar || g != _generasi) return;
      bertukar = true;
      final lain = 1 - i;
      _pudarKe(i, 1, 0, g);
      _mulakan(lain, g, pudarMasuk: true);
    }

    final panjang = _panjang;
    if (panjang == null || panjang <= _tindih * 2) {
      // Tempoh tidak diketahui / terlalu pendek: guna ulangan biasa.
      await p.setReleaseMode(ReleaseMode.loop);
      return;
    }
    _langganan
      ..add(p.onPositionChanged.listen((pos) {
        if (pos >= panjang - _tindih) tukar();
      }))
      // Sandaran jika kedudukan tidak dilaporkan tepat pada masanya.
      ..add(p.onPlayerComplete.listen((_) => tukar()));
    // Buang langganan lama yang sudah tidak diperlukan.
    if (_langganan.length > 4) {
      final lama = _langganan.sublist(0, _langganan.length - 4);
      _langganan.removeRange(0, _langganan.length - 4);
      for (final s in lama) {
        s.cancel();
      }
    }
  }

  void _pudarKe(int i, double dari, double ke, int g) {
    _pudar.remove(i)?.cancel();
    final langkah = _tindih.inMilliseconds ~/ _langkah.inMilliseconds;
    var n = 0;
    _pudar[i] = Timer.periodic(_langkah, (t) {
      if (g != _generasi) {
        t.cancel();
        return;
      }
      n++;
      final f = (n / langkah).clamp(0.0, 1.0);
      _p[i].setVolume(_isipadu * _skala * (dari + (ke - dari) * f));
      if (f >= 1) {
        t.cancel();
        _pudar.remove(i);
        if (ke == 0) _p[i].stop();
      }
    });
  }
}
