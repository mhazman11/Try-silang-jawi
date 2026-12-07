import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'keadaan.dart';

/// Lagu tema dan kesan suara permainan.
///
/// - Lagu tema berulang sepanjang permainan (suis "Muzik latar" dalam Tetapan).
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

  static Kemajuan? _k;
  static AudioPlayer? _muzik;
  static AudioPlayer? _suara;
  static bool _muzikBerjalan = false;
  static bool _dijeda = false;
  static Timer? _pulih;

  /// Sambungkan kepada tetapan murid. Dipanggil sekali dalam `main`.
  static void pasang(Kemajuan k) {
    _k = k;
    k.addListener(segerak);
  }

  /// Mainkan atau hentikan lagu tema ikut tetapan semasa.
  /// Di pelayar web, muzik hanya boleh bermula selepas ketikan pertama,
  /// jadi fungsi ini juga dipanggil dari butang di laman utama.
  static Future<void> segerak() async {
    if (!dayakan) return;
    final mahu = (_k?.muzik ?? true) && !_dijeda;
    try {
      if (mahu && !_muzikBerjalan) {
        final p = _muzik ??= AudioPlayer(playerId: 'lagu_tema');
        await p.setReleaseMode(ReleaseMode.loop);
        await p.setVolume(_isipaduMuzik);
        await p.play(AssetSource(_laguTema));
        _muzikBerjalan = true;
      } else if (!mahu && _muzikBerjalan) {
        await _muzik?.pause();
        _muzikBerjalan = false;
      }
    } catch (e) {
      // Contoh: pelayar menyekat autoplay sebelum ketikan pertama.
      debugPrint('Muzik belum dapat dimainkan: $e');
      _muzikBerjalan = false;
    }
  }

  /// Jeda muzik bila app ke latar belakang; sambung bila kembali.
  static Future<void> jeda(bool ya) async {
    _dijeda = ya;
    await segerak();
  }

  // ---------- Bunyi cuaca & cabaran tahap ----------

  static AudioPlayer? _suasana;
  static String? _suasanaKini;
  static final _kesan = <AudioPlayer>[];
  static var _giliran = 0;

  /// Bunyi suasana berulang: 'angin' (Tahap 2), 'hujan' (Tahap 3 & bos), null = henti.
  static Future<void> suasana(String? nama) async {
    if (!dayakan) return;
    final mahu = (_k?.bunyi ?? true) ? nama : null;
    if (mahu == _suasanaKini) return;
    _suasanaKini = mahu;
    try {
      final p = _suasana ??= AudioPlayer(playerId: 'suasana');
      await p.stop();
      if (mahu == null) return;
      await p.setReleaseMode(ReleaseMode.loop);
      await p.play(AssetSource('audio/$mahu.mp3'), volume: 0.45);
    } catch (e) {
      debugPrint('Bunyi suasana tidak dapat dimainkan: $e');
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
      if (_muzikBerjalan) await _muzik?.setVolume(_isipaduRendah);
      await p.stop();
      await p.play(AssetSource(fail), volume: 1);
      _pulih = Timer(const Duration(milliseconds: 1800), () {
        if (_muzikBerjalan) _muzik?.setVolume(_isipaduMuzik);
      });
    } catch (e) {
      debugPrint('Suara tidak dapat dimainkan: $e');
    }
  }
}
