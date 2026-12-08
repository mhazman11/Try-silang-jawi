# Papan Markah dalam talian (Firebase)

Papan Markah SilangJawi boleh berkongsi markah semua murid di semua peranti
menggunakan **Firebase Cloud Firestore**. Selagi Firebase belum disediakan,
aplikasi menggunakan Papan Markah dalam peranti sahaja (tiada ralat).

## Cara ia berfungsi

- Setiap peranti log masuk ke Firebase **tanpa nama** (Anonymous Auth). Murid
  tidak perlu e-mel atau kata laluan.
- Bila murid yang sudah **Log Masuk** (nama + kelas) menamatkan satu
  peringkat, markah terkini dihantar ke koleksi `papan_markah`.
- Satu dokumen bagi setiap murid (`<uid peranti>_<cincangan nama|kelas>`).
  Beberapa murid boleh berkongsi satu tablet.
- Markah hanya diganti jika lebih baik. Peraturan dalam `firestore.rules`
  menghalang peranti mengubah markah murid lain atau memasukkan markah mustahil.
- Skrin Papan Markah memaparkan 50 murid teratas (mata tertinggi, kemudian
  masa terpantas).

## Langkah penyediaan (sekali sahaja)

1. Buka <https://console.firebase.google.com> → **Create a project**
   (cth. `silangjawi`). Google Analytics boleh dimatikan.
2. **Build → Authentication → Get started → Sign-in method → Anonymous →
   Enable → Save.**
3. **Build → Firestore Database → Create database**. Pilih lokasi
   `asia-southeast1 (Singapore)`, kemudian mod **production**.
4. Dalam Firestore → tab **Rules**: padam semua, tampal isi fail
   [`firestore.rules`](../firestore.rules) → **Publish**.
5. **Project settings (ikon gear) → General → Your apps**:
   - Klik ikon **Web `</>`**, nama `SilangJawi Web` → Register app. Salin nilai
     dalam `firebaseConfig` (apiKey, authDomain, projectId, storageBucket,
     messagingSenderId, appId).
   - Klik **Add app → Android**, package name `my.silangjawi.silangjawi`
     → Register app → muat turun `google-services.json`.
6. Isi nilai tersebut ke dalam [`lib/firebase_options.dart`](../lib/firebase_options.dart)
   (bahagian `web` dan `android`). Nilai Android ada dalam
   `google-services.json`:
   - `apiKey` = `client[0].api_key[0].current_key`
   - `appId` = `client[0].client_info.mobilesdk_app_id`
   - `messagingSenderId` = `project_info.project_number`
   - `projectId` = `project_info.project_id`
   - `storageBucket` = `project_info.storage_bucket`
7. Jalankan aplikasi, log masuk sebagai murid, tamatkan satu peringkat, dan
   buka Papan Markah: label **"Dalam talian · semua murid"** akan muncul.

Nilai konfigurasi Firebase bukan kata laluan (ia boleh dilihat dalam aplikasi
web). Keselamatan data dijaga oleh peraturan Firestore.

## Penyelenggaraan oleh guru

- Padam markah ujian / nama tidak sesuai: Firestore → `papan_markah` →
  pilih dokumen → **Delete document**.
- Set semula papan markah sepenuhnya: padam koleksi `papan_markah`.

## Privasi murid

Papan Markah menyimpan nama yang ditaip murid, kelas, avatar dan markah
sahaja. Galakkan murid menggunakan nama panggilan atau nama pertama sahaja.
