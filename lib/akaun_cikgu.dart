import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'papan_dalam_talian.dart';

/// Status akses Mod Cikgu bagi satu akaun Google.
enum StatusCikgu { lulus, menunggu, ditolak, tiada }

/// Akaun Google yang sudah log masuk.
typedef PenggunaGoogle = ({String uid, String emel, String nama});

/// Pengesahan cikgu:
/// - Akaun DELiMa cikgu KPM (`g-…@moe-dl.edu.my`) → lulus automatik.
/// - Gmail lain (cikgu swasta, tadika, tuisyen) → isi borang permohonan dalam
///   koleksi Firestore `cikgu`; admin menukar `status` kepada `lulus` atau
///   `ditolak` melalui Firebase console.
abstract class AkaunCikgu {
  /// Pelaksanaan semasa (diganti dengan palsu dalam ujian).
  static AkaunCikgu semasa = AkaunCikguFirebase();

  static final _delimaGuru = RegExp(r'^g-[^@\s]+@moe-dl\.edu\.my$', caseSensitive: false);

  /// Emel DELiMa cikgu KPM (ID cikgu bermula dengan "g-"; murid "m-").
  static bool emelDelimaGuru(String emel) => _delimaGuru.hasMatch(emel.trim());

  /// Log masuk Google; null jika dibatalkan. Melempar [PengecualianCikgu] jika gagal.
  Future<PenggunaGoogle?> logMasukGoogle();

  Future<StatusCikgu> status(PenggunaGoogle p);

  Future<void> mohon(PenggunaGoogle p, {required String nama, required String sekolah, String telefon = ''});
}

class PengecualianCikgu implements Exception {
  const PengecualianCikgu(this.mesej);
  final String mesej;
  @override
  String toString() => mesej;
}

class AkaunCikguFirebase extends AkaunCikgu {
  static const koleksi = 'cikgu';

  @override
  Future<PenggunaGoogle?> logMasukGoogle() async {
    await PapanDalamTalian.mula();
    if (Firebase.apps.isEmpty) {
      throw const PengecualianCikgu(
          'Log masuk Google hanya tersedia dalam aplikasi Android atau pelayar web yang bersambung ke internet.');
    }
    final auth = FirebaseAuth.instance;
    final google = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
    User? u;
    try {
      final semasa = auth.currentUser;
      if (semasa != null && semasa.isAnonymous) {
        // Pautkan akaun tanpa nama supaya markah murid pada peranti ini kekal.
        try {
          u = (kIsWeb ? await semasa.linkWithPopup(google) : await semasa.linkWithProvider(google)).user;
        } on FirebaseAuthException catch (e) {
          if (e.code != 'credential-already-in-use' && e.code != 'email-already-in-use') rethrow;
          // Akaun Google ini sudah wujud: log masuk terus.
          final kelayakan = e.credential;
          u = kelayakan != null
              ? (await auth.signInWithCredential(kelayakan)).user
              : (kIsWeb ? await auth.signInWithPopup(google) : await auth.signInWithProvider(google)).user;
        }
      } else {
        u = (kIsWeb ? await auth.signInWithPopup(google) : await auth.signInWithProvider(google)).user;
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' || e.code == 'cancelled-popup-request' || e.code == 'web-context-canceled') {
        return null;
      }
      throw PengecualianCikgu('Log masuk Google gagal (${e.code}). Cuba lagi.');
    }
    PapanDalamTalian.segarkanUid();
    if (u == null || (u.email ?? '').isEmpty) return null;
    return (uid: u.uid, emel: u.email!, nama: u.displayName ?? '');
  }

  @override
  Future<StatusCikgu> status(PenggunaGoogle p) async {
    if (AkaunCikgu.emelDelimaGuru(p.emel)) return StatusCikgu.lulus;
    try {
      final d = await FirebaseFirestore.instance.collection(koleksi).doc(p.uid).get();
      if (!d.exists) return StatusCikgu.tiada;
      return switch (d.data()?['status']) {
        'lulus' => StatusCikgu.lulus,
        'ditolak' => StatusCikgu.ditolak,
        _ => StatusCikgu.menunggu,
      };
    } catch (e) {
      throw const PengecualianCikgu('Tidak dapat menyemak status. Pastikan internet bersambung.');
    }
  }

  @override
  Future<void> mohon(PenggunaGoogle p, {required String nama, required String sekolah, String telefon = ''}) async {
    try {
      await FirebaseFirestore.instance.collection(koleksi).doc(p.uid).set({
        'emel': p.emel,
        'nama': nama.trim(),
        'sekolah': sekolah.trim(),
        'telefon': telefon.trim(),
        'status': 'menunggu',
        'dimohon': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw const PengecualianCikgu('Permohonan tidak dapat dihantar. Pastikan internet bersambung.');
    }
  }
}
