# SilangJawi – Permainan Interaktif Silang Kata

Permainan silang kata Jawi untuk murid Tahun 3, berdasarkan buku Jawi Tahun 3
(Pelajaran 1: Perkataan Imbuhan). Projek akhir tahun.

Storyboard penuh (semua skrin): https://claude.ai/artifact/BHUUze6VX2fzaSKQwyWMR3

## Kandungan

| Laluan | Isi |
|---|---|
| `lib/widgets/latar_pengembaraan.dart` | `LatarPengembaraan` (latar setiap halaman, pilihan `redup` untuk pop-up) dan `PetaHartaKarun` (peta 3 tahap dengan butang peringkat ikut nisbah 960 × 540) |
| `lib/widgets/watak_pengembara.dart` | `WatakPengembara` – budak pengembara beranimasi untuk Home |
| `assets/images/latar_pengembaraan.jpg` | Latar pengembaraan harta karun (gaya lukisan, dijana di Canva) |
| `assets/images/peta_harta_karun.jpg` | Peta lakaran 3 tahap: Padang Ceria → Bukit Berangin → Puncak Petir |
| `assets/images/watak_pengembara.webp` | Watak budak pengembara, WebP beranimasi latar telus (melambai, skarf berkibar) |
| `assets/images/lanun.png` | Kapten Lanun – bos akhir peringkat 8 (latar telus) |
| `assets/images/budak_sorak.png` | Budak pengembara bersorak bila menang (latar telus) |
| `tools/watak_3d/` | Alat jana semula animasi watak (`dart run bin/server.dart`, buka http://localhost:8765, jalankan `rakam()` dalam konsol pelayar) |

## Cara guna

```dart
Scaffold(
  body: LatarPengembaraan(
    child: Stack(children: [
      const Positioned(left: 6, bottom: 8, child: WatakPengembara(lebar: 200)),
      // ... kandungan skrin
    ]),
  ),
)
```

Projek ini belum ada `lib/main.dart` dan folder platform (android/ios/web).
Untuk jadikan aplikasi penuh, jalankan dalam folder ini:

```
flutter create --project-name silangjawi --org my.silangjawi .
```

Perintah itu menambah fail platform tanpa memadam widget dan aset sedia ada.

## Skrin (ikut storyboard)

00 Log Masuk · 01 Home · 02 Pilih Bab (7 pelajaran) · 03 Permainan Silang Kata ·
04 Tetapan · 05 Jawapan Betul · 06 Jawapan Salah · 07 Halangan · 08 Destinasi Akhir ·
09 Peta 3 Tahap · 12 Peringkat 8 – Lawan Bos Lanun
