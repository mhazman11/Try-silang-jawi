# SilangJawi – Permainan Interaktif Silang Kata

Permainan silang kata Jawi untuk murid Tahun 3, berdasarkan buku Jawi Tahun 3
(Pelajaran 1: Perkataan Imbuhan). Projek akhir tahun.

Storyboard penuh (semua skrin): https://claude.ai/artifact/BHUUze6VX2fzaSKQwyWMR3

## Cara jalankan

Perlu Flutter 3.27 atau lebih baharu.

```
flutter pub get
flutter run -d chrome        # pelayar web
flutter run -d <id-peranti>  # telefon/tablet Android (landskap)
flutter test                 # ujian
```

Bina APK Android: `flutter build apk --release` (fail di `build/app/outputs/flutter-apk/`).

> Windows: jika `flutter test` gagal dengan ralat *Could not write file … ink_sparkle*,
> laluan folder terlalu panjang. Pindahkan projek ke laluan pendek (cth. `C:\silangjawi`).

## Aliran permainan

Home → **Log Masuk** (nama, watak, kelas) atau **Mula Main** → **Pilih Bab** (3 bab: Perkataan
Berimbuhan, Diftong & Vokal Berganding, Kata Ulang; Bab 1 dibuka) → **Nota Ringkas** (12 halaman
formula imbuhan; Sebelum / Seterusnya / Langkau) → **Peta Harta Karun** (3 tahap, peringkat 1–14
di atas laluan peta) → **Permainan silang kata** → **Halangan** (peringkat 3 & 9, pilih ejaan betul
dalam 15 saat) → **Peringkat 15: Lawan Bos Kapten Lanun** → **Destinasi Akhir** (Peti Harta Ilmu).

- Peta Harta Karun memenuhi seluruh skrin sampai ke hujung pada semua saiz skrin (tiada bingkai/latar lain);
  semua nombor peringkat sentiasa kelihatan.
- Cuaca & cabaran setiap tahap (`lib/widgets/cuaca.dart`):
  - Tahap 1 Padang Ceria: cerah, tiada cabaran tambahan.
  - Tahap 2 Bukit Berangin: latar bersalji, salji turun, tiupan angin, bunyi angin.
    **Huruf Beku** – beberapa kekunci dibekukan; ketuk 3 kali untuk pecahkan ais.
    Setiap perkataan betul, angin membekukan 2 huruf lagi.
  - Tahap 3 Puncak Petir: latar istana dalam ribut, hujan, kilat berkelip, bunyi hujan.
    **Petir Menyambar** – setiap 18 saat kilat menyambar satu huruf perkataan aktif
    (skrin berkelip & bergegar, bunyi guruh). Huruf itu berkunci sehingga **Kuiz Petir**
    dijawab betul.
  - Lawan Bos: latar ribut yang sama; setiap serangan kilat menyalakan langit.
- Ejaan betul: pecahan imbuhan ditunjukkan (cth. *sebuah = se + buah*).
- **Bintang**: 1 peringkat selesai = 1 bintang sahaja (maksimum 15).
- **Jam randik** di bar atas (sebelah nyawa) ketika mengeja; berhenti semasa pop-up dan halangan.
- **Mata**: setiap peringkat = 100 (bintang) + bonus masa (180 − saat menjawab, minimum 0).
  Lebih cepat menjawab, lebih tinggi mata. Masa terbaik setiap peringkat disimpan.
- **Papan Markah** (butang trofi sebelah Tetapan di laman utama): pemain yang menewaskan
  Kapten Lanun, disusun ikut mata (jika sama, masa paling cepat di atas). Disimpan dalam peranti.
- Ejaan salah: −1 nyawa (3 nyawa), petak salah ditanda merah.
- Petunjuk huruf: +15 saat pada jam (boleh dimatikan dalam Tetapan).
- Lawan bos: setiap ejaan betul → serangan kilat ke atas lanun; salah → lanun menyerang balas.
  Tenaga lanun habis → lanun terbaring, budak bersorak.
- Bunyi: lagu tema berulang sepanjang permainan; suara "Alhamdulillah" untuk jawapan betul dan
  "Astaghfirullah" untuk jawapan salah (`lib/bunyi.dart`, fail di `assets/audio/`). Di pelayar web,
  lagu tema bermula selepas murid menekan butang pertama.
- Tetapan: muzik, kesan bunyi, petunjuk, saiz huruf Jawi, **mod guru** (buka semua peringkat),
  set semula kemajuan.

## Bab 2: Diftong, Vokal Berganding & Kata Ganda

Pilih Bab → Bab 2 (dibuka selepas Bab 1 tamat, atau Mod Guru) → **Nota Ringkas** 10 halaman
(diftong au/ai/oi, vokal berganding ua/ia/iu dan au/ai/ui dengan hamzah, kata ganda penuh ٢ dan
separa -) → **Peta Gua & Gunung Berapi** → 14 peringkat + bos. Data: `lib/data/bab2.dart`.

| Kawasan | Peringkat | Tajuk | Gangguan |
|---|---|---|---|
| Gua Kelawar | 1–4 | Diftong | Kelawar hinggap pada petak grid (ketik untuk halau); kawanan baru datang setiap kali meter penuh dan selepas setiap jawapan betul |
| Gunung Berapi | 5–9 | Vokal berganding | Gunung meletus setiap kali meter penuh: lahar terkena kekunci huruf dan keras menjadi **batu**; ketuk 3 kali untuk pecahkan |
| Hutan Rimba | 10–14 | Kata ganda | Monyet nakal duduk atas kekunci (ketuk 2 kali); 2 lagi datang selepas setiap jawapan betul |
| Sarang Raja Kelawar | 15 | Campuran | Bos: ejaan betul → suar cahaya menyilaukan Raja Kelawar; salah → kawanan kelawar menutup petak dan −1 nyawa |

- Halangan **Kelawar Penjaga** selepas peringkat 4 dan 9.
- Angka ٢ dan tanda sempang (-) ialah kekunci tersendiri dan tidak dijadikan titik silang dalam grid.
- Latar (`bab2_*.jpg`) dan bunyi (`suasana_gua/gunung/hutan`, `lahar`, `kelawar`, `batu_ketuk`,
  `batu_pecah`, `monyet`) dijana dengan ElevenLabs. Skrin: `peta_bab2.dart`, `lawan_kelawar.dart`;
  watak kelawar, monyet dan lahar dilukis dalam `lib/widgets/haiwan_bab2.dart`.

## Struktur kod

| Laluan | Isi |
|---|---|
| `lib/main.dart` | Titik mula, orientasi landskap, `KemajuanScope` |
| `lib/tema.dart` | Warna `W`, fon `Fon` (Baloo 2 + Noto Naskh Arabic), `Pentas` 960 × 540 yang diskalakan, `pergi()` |
| `lib/keadaan.dart` | `Kemajuan` – profil, bintang (1 setiap peringkat), masa terbaik, mata, Papan Markah, tetapan |
| `lib/data/kandungan.dart` | 3 bab, 15 peringkat (perkataan Jawi, Rumi, pecahan, ayat), soalan halangan, nota ringkas |
| `lib/data/silang.dart` | Penjana susunan silang kata automatik (kanan ke kiri) |
| `lib/widgets/grid_silang.dart` | `GridSilang`, `PapanHuruf` dan `LogikSilang` (taip, padam, semak, petunjuk) |
| `lib/widgets/panel_petunjuk.dart` | Senarai petunjuk Mendatar / Menegak |
| `lib/widgets/ui.dart` | Butang `Timbul`, `Pil`, `BarisHati`, `PopUp` dsb. |
| `lib/widgets/latar_pengembaraan.dart` | Latar pengembaraan setiap skrin |
| `lib/widgets/watak_pengembara.dart` | Budak pengembara beranimasi (WebP) |
| `lib/skrin/` | `home`, `profil`, `bab`, `nota`, `peta`, `permainan`, `halangan`, `lawan_bos`, `destinasi`, `tetapan`, `papan_markah` |
| `lib/bunyi.dart` | Lagu tema dan suara Alhamdulillah / Astaghfirullah (pakej `audioplayers`) |
| `assets/images/` | Latar, latar salji & ribut (`latar_salji.jpg`, `latar_petir.jpg`), peta penuh skrin, watak budak, budak bersorak, Kapten Lanun |
| `lib/widgets/cuaca.dart` | Kesan cuaca (salji, angin, hujan, kilat) dan panah kilat |
| `assets/audio/` | `lagu_tema.mp3`, `alhamdulillah.mp3`, `astaghfirullah.mp3`, bunyi cuaca `angin`, `hujan`, `guruh`, `ais_ketuk`, `ais_pecah`, `buka_kunci` (dijana dengan ElevenLabs) |
| `tools/watak_3d/` | Alat jana semula animasi watak (`dart run bin/server.dart`) |

## Tambah atau ubah perkataan

Sunting `senaraiPeringkat` dalam `lib/data/kandungan.dart`. Grid disusun semula secara
automatik; `flutter test` menyemak setiap peringkat masih muat dalam grid 9 × 8 dan papan huruf
besar (56 px) muat 3 baris. Kedudukan nombor peringkat pada peta ada dalam `kedudukanNod` (`lib/skrin/peta.dart`).

## Belum ada

- Kemajuan peringkat disimpan dalam memori sahaja (hilang bila app ditutup); Papan Markah disimpan dalam peranti.
