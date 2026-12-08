// Konfigurasi Firebase bagi SilangJawi.
//
// Isi nilai di bawah daripada Firebase console:
//   Project settings → General → Your apps.
// - Web     : salin objek `firebaseConfig` (apiKey, appId, ...).
// - Android : nilai daripada google-services.json (api_key, mobilesdk_app_id, ...).
//
// Nilai ini bukan kata laluan; ia hanya mengenal pasti projek. Keselamatan
// data dijaga oleh peraturan Firestore (firestore.rules).
//
// Selagi apiKey kosong, aplikasi menggunakan Papan Markah dalam peranti sahaja.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class KonfigFirebase {
  KonfigFirebase._();

  static const web = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    authDomain: '',
    storageBucket: '',
  );

  static const android = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    storageBucket: '',
  );

  /// Konfigurasi bagi platform semasa, atau null jika belum diisi /
  /// platform tidak disokong (cth. Windows) → Papan Markah tempatan sahaja.
  static FirebaseOptions? get semasa {
    final FirebaseOptions o;
    if (kIsWeb) {
      o = web;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      o = android;
    } else {
      return null;
    }
    return o.apiKey.isEmpty ? null : o;
  }
}
