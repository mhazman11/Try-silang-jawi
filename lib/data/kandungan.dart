// Kandungan SilangJawi: 7 pelajaran buku Jawi Tahun 3 dan 8 peringkat
// permainan untuk Pelajaran 1 (Perkataan Imbuhan).

class Unit {
  const Unit(this.rumi, this.jawi);
  final String rumi, jawi;
}

class Pelajaran {
  const Pelajaran(this.jenis, this.pendek, this.tajuk, this.jawi, this.unit);
  final String jenis, pendek, tajuk, jawi;
  final List<Unit> unit;
}

const _dvk = 'Diftong, Vokal Berganding & Kata Ganda';

const senaraiPelajaran = <Pelajaran>[
  Pelajaran('BACA', 'Perkataan Imbuhan', 'Perkataan Imbuhan', 'ڤرکاتاٴن ايمبوهن', [
    Unit('Taman Rekreasi', 'تامن ريکرياسي'),
    Unit('Majlis Hari Lahir Saya', 'مجليس هاري لاهير ساي'),
    Unit('Saya Pelajar Cemerlang', 'ساي ڤلاجر چمرلڠ'),
    Unit('Saya Sayang Ibu', 'ساي سايڠ ايبو'),
    Unit('Keluarga Saya Keluarga Bahagia', 'کلوارݢ ساي کلوارݢ بهاݢيا'),
  ]),
  Pelajaran('BACA', 'Diftong & Vokal Berganding', 'Baca Perkataan $_dvk', 'ديفتوڠ · ووکل برݢنديڠ', [
    Unit('Cintai Tulisan Jawi: Diftong', 'چينتاٴي توليسن جاوي'),
    Unit('Cintai Tulisan Jawi: Vokal Berganding', 'چينتاٴي توليسن جاوي'),
    Unit('Cintai Tulisan Jawi: Kata Apit (Kata Ganda)', 'چينتاٴي توليسن جاوي'),
  ]),
  Pelajaran('BACA', 'Ayat Diftong & Kata Ganda', 'Baca Ayat $_dvk', 'باچ ايات', [
    Unit('Suasana Kampungku yang Damai', 'سواسان کامڤوڠکو يڠ داماي'),
    Unit('Kantin Sekolah Saya', 'کنتين سکوله ساي'),
    Unit('[Tajuk Unit 3 – semak buku]', ''),
    Unit('Flora dan Fauna Malaysia', 'فلورا دان فاونا مليسيا'),
    Unit('Taman Rekreasi', 'تامن ريکرياسي'),
  ]),
  Pelajaran('TULIS', 'Tulis Diftong & Kata Ganda', 'Tulis Perkataan $_dvk', 'بيجق جاوي', [
    Unit('Bijak Jawi: Diftong', 'بيجق جاوي'),
    Unit('Bijak Jawi: Vokal Berganding', 'بيجق جاوي'),
    Unit('Bijak Jawi: Kata Apit (Kata Ganda)', 'بيجق جاوي'),
  ]),
  Pelajaran('TULIS', 'Frasa & Ayat', 'Tulis Frasa dan Ayat $_dvk', 'جاوي دهاتيکو', [
    Unit('Jawi di Hatiku: Diftong', 'جاوي دهاتيکو'),
    Unit('Jawi di Hatiku: Dua Vokal Berganding', 'جاوي دهاتيکو'),
    Unit('Jawi di Hatiku: Kata Ganda', 'جاوي دهاتيکو'),
  ]),
  Pelajaran('BACA', 'Kata Serapan', 'Baca Perkataan Serapan Bahasa Inggeris dan Bahasa Arab', 'سرڤن', [
    Unit('Eksplorasi Ilmu', 'ايکسڤلوراسي علمو'),
    Unit('Menuntut Ilmu', 'منونتوت علمو'),
  ]),
  Pelajaran('TULIS', 'Tulis Kata Serapan', 'Tulis Perkataan Serapan Bahasa Inggeris dan Bahasa Arab', 'توليسن جاوي وارين کيت', [
    Unit('Warisan Kita: Serapan Bahasa Inggeris', 'سرڤن بهاس اڠݢريس'),
    Unit('Warisan Kita: Serapan Bahasa Arab', 'سرڤن بهاس عرب'),
  ]),
];

/// Satu perkataan dalam silang kata.
class Perkataan {
  const Perkataan(this.jawi, this.rumi, this.pecahan, this.ayat);

  final String jawi, rumi, pecahan;

  /// Ayat petunjuk; `___` ialah tempat perkataan.
  final String ayat;

  List<String> get huruf => jawi.runes.map(String.fromCharCode).toList();
}

class Peringkat {
  const Peringkat(this.no, this.tahap, this.fokus, this.kata);

  final int no, tahap;
  final String fokus;
  final List<Perkataan> kata;

  String get namaTahap => const ['', 'Padang Ceria', 'Bukit Berangin', 'Puncak Petir', 'Sarang Lanun'][tahap];
  String get labelTahap => const [
        '',
        'TAHAP 1 · CERAH · MUDAH',
        'TAHAP 2 · BERANGIN · SEDERHANA',
        'TAHAP 3 · RIBUT · SUKAR',
        'PERINGKAT AKHIR · BOS',
      ][tahap];
}

const senaraiPeringkat = <Peringkat>[
  Peringkat(1, 1, 'Imbuhan awalan س، ک، د', [
    Perkataan('سبواه', 'sebuah', 'se + buah', 'Adik ada ___ buku cerita baharu.'),
    Perkataan('سأيکور', 'seekor', 'se + ekor', 'Abang nampak ___ burung di dahan.'),
    Perkataan('دباچ', 'dibaca', 'di + baca', 'Buku itu ___ oleh Ali.'),
    Perkataan('کدوا', 'kedua', 'ke + dua', 'Saya mendapat tempat ___ dalam pertandingan.'),
  ]),
  Peringkat(2, 1, 'Imbuhan awalan س، ک، د', [
    Perkataan('سبيجي', 'sebiji', 'se + biji', 'Ibu membeli ___ tembikai.'),
    Perkataan('دتوليس', 'ditulis', 'di + tulis', 'Nama saya ___ di papan putih.'),
    Perkataan('کتيݢ', 'ketiga', 'ke + tiga', 'Rumah Ali ialah rumah yang ___ dari simpang.'),
    Perkataan('دبلي', 'dibeli', 'di + beli', 'Kasut baharu itu ___ oleh ayah.'),
  ]),
  Peringkat(3, 1, 'Imbuhan awalan س، ک، د', [
    Perkataan('سباتڠ', 'sebatang', 'se + batang', 'Ada ___ pokok di tepi sungai.'),
    Perkataan('دماکن', 'dimakan', 'di + makan', 'Kuih itu ___ oleh adik.'),
    Perkataan('کليما', 'kelima', 'ke + lima', 'Aminah duduk di barisan ___.'),
    Perkataan('سهلاي', 'sehelai', 'se + helai', 'Kakak memberi saya ___ kertas.'),
  ]),
  Peringkat(4, 2, 'Imbuhan awalan بر، تر', [
    Perkataan('برلاري', 'berlari', 'ber + lari', 'Murid-murid ___ di padang.'),
    Perkataan('برجالن', 'berjalan', 'ber + jalan', 'Kami ___ ke sekolah.'),
    Perkataan('ترجاتوه', 'terjatuh', 'ter + jatuh', 'Pensel saya ___ ke lantai.'),
    Perkataan('ترتيدور', 'tertidur', 'ter + tidur', 'Adik ___ di atas sofa.'),
  ]),
  Peringkat(5, 2, 'Imbuhan awalan م، مم، ڤ، ڤم', [
    Perkataan('منوليس', 'menulis', 'me + tulis', 'Ali sedang ___ surat.'),
    Perkataan('ممباچ', 'membaca', 'mem + baca', 'Siti suka ___ buku cerita.'),
    Perkataan('ڤنوليس', 'penulis', 'pe + tulis', 'Encik Ahmad ialah ___ buku itu.'),
    Perkataan('ڤماندو', 'pemandu', 'pe + pandu', 'Ayah ialah ___ bas sekolah.'),
  ]),
  Peringkat(6, 2, 'Imbuhan awalan مڠ، مڽ، ڤل، ڤم', [
    Perkataan('مڠاجر', 'mengajar', 'meng + ajar', 'Cikgu ___ kami membaca Jawi.'),
    Perkataan('مڽاڽي', 'menyanyi', 'meny + nyanyi', 'Kami ___ lagu Negaraku.'),
    Perkataan('ڤلوکيس', 'pelukis', 'pe + lukis', '___ itu melukis pemandangan.'),
    Perkataan('ڤمبنتو', 'pembantu', 'pem + bantu', 'Kakak menjadi ___ guru.'),
  ]),
  Peringkat(7, 3, 'Imbuhan akhiran & apitan', [
    Perkataan('ماکنن', 'makanan', 'makan + an', 'Nasi lemak ialah ___ kegemaran saya.'),
    Perkataan('مينومن', 'minuman', 'minum + an', 'Susu ialah ___ yang berkhasiat.'),
    Perkataan('توليسن', 'tulisan', 'tulis + an', '___ Jawi Amin sangat cantik.'),
    Perkataan('ڤرتنديڠن', 'pertandingan', 'per + tanding + an', 'Kelas kami menang ___ bola sepak.'),
  ]),
  Peringkat(8, 4, 'Bos akhir: semua imbuhan', [
    Perkataan('برلاري', 'berlari', 'ber + lari', 'Kapten Lanun ___ ke kapalnya.'),
    Perkataan('منوليس', 'menulis', 'me + tulis', 'Kapten Lanun ___ peta rahsia.'),
    Perkataan('ماکنن', 'makanan', 'makan + an', 'Lanun menyorok ___ di dalam peti.'),
    Perkataan('دماکن', 'dimakan', 'di + makan', 'Roti lanun ___ oleh burung kakak tua.'),
  ]),
];

/// Soalan halangan: pilih ejaan Jawi yang betul dalam 15 saat.
class SoalanHalangan {
  const SoalanHalangan(this.ayat, this.pecahan, this.pilihan, this.betul);
  final String ayat, pecahan;
  final List<String> pilihan;
  final int betul;
}

const senaraiHalangan = <SoalanHalangan>[
  SoalanHalangan('Adik ___ di padang.', 'ber + lari', ['بر لاري', 'برلاري', 'برلار'], 1),
  SoalanHalangan('Buku itu ___ oleh Ali.', 'di + baca', ['دباچ', 'د باچ', 'ديباچ'], 0),
  SoalanHalangan('Ibu membeli ___ tembikai.', 'se + biji', ['س بيجي', 'سيبيجي', 'سبيجي'], 2),
  SoalanHalangan('Ali sedang ___ surat.', 'me + tulis', ['متوليس', 'منوليس', 'من توليس'], 1),
  SoalanHalangan('Nasi lemak ialah ___ kegemaran saya.', 'makan + an', ['ماکنن', 'ماکن ان', 'ماکانن'], 0),
  SoalanHalangan('Saya mendapat tempat ___.', 'ke + dua', ['ک دوا', 'کيدوا', 'کدوا'], 2),
];

/// Abjad Jawi (susunan papan huruf).
const abjadJawi = [
  'ا', 'أ', 'ب', 'ت', 'ث', 'ج', 'چ', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع',
  'غ', 'ڠ', 'ف', 'ڤ', 'ق', 'ک', 'ݢ', 'ل', 'م', 'ن', 'و', 'ۏ', 'ه', 'ء', 'ي', 'ى', 'ڽ',
];

const _hurufTambahan = ['ا', 'ب', 'ت', 'د', 'ر', 'س', 'ک', 'ل', 'م', 'ن', 'و', 'ه', 'ي', 'ڤ', 'ج', 'چ', 'ݢ', 'ڠ', 'أ', 'ڽ'];

/// Huruf papan kekunci: semua huruf jawapan + huruf pengganggu, ikut abjad.
List<String> papanHuruf(List<Perkataan> kata, {int jumlah = 20}) {
  final set = <String>{for (final k in kata) ...k.huruf};
  for (final h in _hurufTambahan) {
    if (set.length >= jumlah) break;
    set.add(h);
  }
  final senarai = set.toList()..sort((a, b) => _indeks(a).compareTo(_indeks(b)));
  return senarai;
}

int _indeks(String h) {
  final i = abjadJawi.indexOf(h);
  return i < 0 ? 999 : i;
}
