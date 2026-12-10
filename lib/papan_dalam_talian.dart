import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';
import 'keadaan.dart';

/// Papan Markah dalam talian (Firebase Cloud Firestore).
///
/// Setiap murid ialah satu dokumen dalam koleksi `papan_markah`:
/// id = `<uid peranti>_<nama|kelas>`, jadi beberapa murid boleh berkongsi
/// satu tablet. Hanya markah yang lebih baik akan menggantikan markah lama
/// (disemak di sini dan juga dalam firestore.rules).
class PapanDalamTalian {
  PapanDalamTalian._();

  static const koleksi = 'papan_markah';

  /// Bilangan pemain teratas yang dipaparkan.
  static const had = 50;

  /// Firebase sudah dikonfigurasi dan log masuk tanpa nama berjaya.
  static bool get aktif => _uid != null;
  static String? _uid;

  /// Matikan dalam ujian (tiada Firebase sebenar).
  static bool dayakan = true;

  /// Mulakan Firebase. Selamat dipanggil walaupun belum dikonfigurasi
  /// (tiada apa berlaku) atau tiada internet (cuba lagi kemudian).
  static Future<void> mula() async {
    if (_uid != null || !dayakan) return;
    final opsyen = KonfigFirebase.semasa;
    if (opsyen == null) return;
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: opsyen);
      final auth = FirebaseAuth.instance;
      final pengguna = auth.currentUser ?? (await auth.signInAnonymously()).user;
      _uid = pengguna?.uid;
    } catch (e) {
      debugPrint('Papan Markah dalam talian tidak dapat dimulakan: $e');
    }
  }

  /// Kemas kini uid selepas pengguna Firebase bertukar (cth. log masuk Google cikgu).
  static void segarkanUid() {
    if (Firebase.apps.isNotEmpty) _uid = FirebaseAuth.instance.currentUser?.uid ?? _uid;
  }

  static String _idDokumen(String uid, RekodMarkah r) {
    // Cincangan FNV-1a (32 bit) bagi nama + kelas: id selamat & tetap.
    var h = 0x811c9dc5;
    for (final c in '${r.nama.trim().toLowerCase()}|${r.kelas}'.codeUnits) {
      h ^= c;
      // h * 0x01000193 mod 2^32, tanpa melebihi 2^53 (selamat di web).
      h = (h * 0x193 + ((h & 0xff) << 24)) & 0xffffffff;
    }
    return '${uid}_${h.toRadixString(16).padLeft(8, '0')}';
  }

  /// Hantar markah murid; diabaikan jika markah dalam talian sudah lebih baik.
  static Future<void> hantar(RekodMarkah r) async {
    await mula();
    final uid = _uid;
    if (uid == null) return;
    try {
      final db = FirebaseFirestore.instance;
      final ruj = db.collection(koleksi).doc(_idDokumen(uid, r));
      await db.runTransaction((tx) async {
        final ada = await tx.get(ruj);
        if (ada.exists) {
          final lama = RekodMarkah.dariJson(ada.data()!);
          if (RekodMarkah.banding(r, lama) >= 0) return;
        }
        tx.set(ruj, {
          ...r.keJson(),
          'uid': uid,
          'dikemaskini': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      debugPrint('Markah tidak dapat dihantar: $e');
    }
  }

  /// Muat [had] pemain teratas (mata tertinggi, kemudian masa terpantas).
  /// Pulangkan null jika tidak dapat disambung.
  static Future<List<RekodMarkah>?> muat() async {
    await mula();
    if (_uid == null) return null;
    try {
      final q = await FirebaseFirestore.instance
          .collection(koleksi)
          .orderBy('mata', descending: true)
          .limit(had * 2)
          .get();
      final senarai = [for (final d in q.docs) RekodMarkah.dariJson(d.data())]..sort(RekodMarkah.banding);
      return senarai.take(had).toList();
    } catch (e) {
      debugPrint('Papan Markah dalam talian tidak dapat dimuat: $e');
      return null;
    }
  }
}
