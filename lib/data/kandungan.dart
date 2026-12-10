// Kandungan SilangJawi: 3 bab, 15 peringkat untuk Bab 1 (Perkataan
// Berimbuhan, buku Jawi Tahun 3 Pelajaran 1) dan nota ringkas imbuhan.

/// Satu bab dalam skrin Pilih Bab.
class Bab {
  const Bab(this.tajuk, this.jawi, this.isi, this.contoh, {this.ada = false});
  final String tajuk, jawi, isi;
  final List<String> contoh;

  /// Ada kandungan permainan (Bab 2 & 3 sedang disediakan).
  final bool ada;
}

const senaraiBab = <Bab>[
  Bab('Perkataan Berimbuhan', 'ڤرکاتاٴن برايمبوهن',
      'Awalan, akhiran dan apitan. Semua perkataan dari buku dimainkan dalam 3 tahap.', ['دأتس', 'ممينوم', 'ڤکرجاٴن'],
      ada: true),
  Bab('Diftong & Vokal Berganding', 'ديفتوڠ دان ووکل برݢنديڠ',
      'Diftong (ai, au, oi), vokal berganding dan kata ganda. Teroka gua kelawar, gunung berapi dan hutan rimba.',
      ['ڤولاو', 'لاءوت', 'بوکو٢'],
      ada: true),
  Bab('Kata Serapan Inggeris & Arab', 'کات سراڤن ايڠݢريس دان عرب',
      'Perkataan pinjaman bahasa Inggeris dan Arab. Belayar ke 3 pulau dan lawan Raksasa Gurita.', ['تيکيت', 'کومڤوتر', 'دعاء'],
      ada: true),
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
  const Peringkat(this.no, this.tahap, this.fokus, this.kata, {this.bab = 1});

  final int no, tahap;

  /// Bab 1 (Perkataan Berimbuhan), Bab 2 (Diftong, Vokal Berganding & Kata Ganda)
  /// atau Bab 3 (Kata Serapan).
  final int bab;
  final String fokus;
  final List<Perkataan> kata;

  String get namaTahap => switch (bab) {
        3 => const ['', 'Pulau Menara Jam', 'Pulau Kota Teknologi', 'Pulau Padang Pasir', 'Pelabuhan Ribut'][tahap],
        2 => const ['', 'Gua Kelawar', 'Gunung Berapi', 'Hutan Rimba', 'Sarang Raja Kelawar'][tahap],
        _ => const ['', 'Padang Ceria', 'Bukit Berangin', 'Puncak Petir', 'Istana Lanun'][tahap],
      };

  /// Had grid: perkataan serapan Bab 3 (cth. ايميݢريسين, 10 huruf) dan kata
  /// ganda separa Bab 2 (cth. برجالن-جالن, 11 huruf) lebih panjang.
  int get maxLajur => switch (bab) { 2 => 13, 3 => 11, _ => 9 };
  int get maxBaris => switch (bab) { 2 => 11, 3 => 10, _ => 8 };
}

/// Peringkat terakhir (bos Kapten Lanun).
const peringkatBos = 15;

/// Peringkat yang ada halangan selepas 2 perkataan (penanda kuning pada peta).
const peringkatHalangan = {3: 0, 9: 1};

const senaraiPeringkat = <Peringkat>[
  // TAHAP 1 · Padang Ceria
  Peringkat(1, 1, 'Awalan س، ک، د', [
    Perkataan('سأيکور', 'seekor', 'se + ekor', 'Abang nampak ___ burung di dahan.'),
    Perkataan('دأتس', 'di atas', 'di + atas', 'Buku itu diletakkan ___ meja.'),
    Perkataan('کأتس', 'ke atas', 'ke + atas', 'Layang-layang terbang tinggi ___.'),
    Perkataan('سبواه', 'sebuah', 'se + buah', 'Adik ada ___ buku cerita baharu.'),
  ]),
  Peringkat(2, 1, 'Awalan س، ک، د', [
    Perkataan('دباچ', 'dibaca', 'di + baca', 'Buku itu ___ oleh Ali.'),
    Perkataan('کدوا', 'kedua', 'ke + dua', 'Saya mendapat tempat ___ dalam pertandingan.'),
    Perkataan('سبيجي', 'sebiji', 'se + biji', 'Ibu membeli ___ tembikai.'),
    Perkataan('دتوليس', 'ditulis', 'di + tulis', 'Nama saya ___ di papan putih.'),
  ]),
  Peringkat(3, 1, 'Awalan بر، تر', [
    Perkataan('برماٴين', 'bermain', 'ber + main', 'Kami ___ bola sepak pada waktu petang.'),
    Perkataan('برلاري', 'berlari', 'ber + lari', 'Murid-murid ___ di padang.'),
    Perkataan('برجوݢيڠ', 'berjoging', 'ber + joging', 'Ayah ___ di taman setiap pagi.'),
    Perkataan('ترتيدور', 'tertidur', 'ter + tidur', 'Adik ___ di atas sofa.'),
  ]),
  // TAHAP 2 · Bukit Berangin
  Peringkat(4, 2, 'Awalan ڤ، م', [
    Perkataan('ڤراوت', 'perawat', 'pe + rawat', '___ itu menjaga pesakit di hospital.'),
    Perkataan('ڤلابور', 'pelabur', 'pe + labur', 'Encik Ali seorang ___ yang berjaya.'),
    Perkataan('ممينوم', 'meminum', 'me + minum', 'Adik ___ susu sebelum tidur.'),
    Perkataan('ڤواڠي', 'pewangi', 'pe + wangi', 'Ibu menyembur ___ di dalam bilik.'),
  ]),
  Peringkat(5, 2, 'Awalan م، ڤم، مم', [
    Perkataan('مناءيق', 'menaik', 'me + naik', 'Belon itu ___ tinggi ke langit.'),
    Perkataan('مياقيني', 'meyakini', 'me + yakin + i', 'Saya ___ kebolehan diri sendiri.'),
    Perkataan('ڤمبورو', 'pemburu', 'pem + buru', '___ itu masuk ke dalam hutan.'),
    Perkataan('مميليه', 'memilih', 'mem + pilih', 'Kakak ___ baju berwarna biru.'),
  ]),
  Peringkat(6, 2, 'Awalan مم، ڤن، من', [
    Perkataan('ممفوکوس', 'memfokus', 'mem + fokus', 'Murid ___ kepada pelajaran.'),
    Perkataan('ممۏرنيس', 'memvarnis', 'mem + varnis', 'Ayah ___ meja kayu itu.'),
    Perkataan('ڤنتدبير', 'pentadbir', 'pen + tadbir', 'Guru besar ialah ___ sekolah.'),
    Perkataan('منجاهيت', 'menjahit', 'men + jahit', 'Nenek ___ baju raya.'),
  ]),
  Peringkat(7, 2, 'Awalan ڤن، من', [
    Perkataan('منچوبا', 'mencuba', 'men + cuba', 'Adik ___ kasut barunya.'),
    Perkataan('ڤندوکوڠ', 'pendukung', 'pen + dukung', 'Ibu memakai kain ___ bayi.'),
    Perkataan('منظاهير', 'menzahir', 'men + zahir', 'Kami ___ rasa syukur kepada Allah.'),
    Perkataan('منصحيح', 'mensahih', 'men + sahih', 'Cikgu ___ jawapan kami.'),
  ]),
  Peringkat(8, 2, 'Awalan ڤڠ، مڠ', [
    Perkataan('مڠمبيل', 'mengambil', 'meng + ambil', 'Ali ___ buku di rak.'),
    Perkataan('ڤڠيکت', 'pengikat', 'peng + ikat', 'Kakak memakai ___ rambut.'),
    Perkataan('مڠوکوس', 'mengukus', 'meng + kukus', 'Ibu ___ kuih di dapur.'),
    Perkataan('مڠمبالي', 'mengembali', 'meng + kembali', 'Pelajar ___ buku ke perpustakaan.'),
  ]),
  Peringkat(9, 2, 'Awalan ڤڽ، مڽ', [
    Perkataan('مڽمڤاي', 'menyampai', 'meny + sampai', 'Ketua kelas ___ pesanan cikgu.'),
    Perkataan('ڤڽاڤو', 'penyapu', 'peny + sapu', 'Ali membersihkan lantai dengan ___.'),
    Perkataan('مڽوسو', 'menyusu', 'meny + susu', 'Anak kucing ___ pada ibunya.'),
    Perkataan('مڽيکت', 'menyikat', 'meny + sikat', 'Kakak ___ rambutnya.'),
  ]),
  // TAHAP 3 · Puncak Petir
  Peringkat(10, 3, 'Akhiran ٴن، ان', [
    Perkataan('سيواٴن', 'sewaan', 'sewa + an', 'Kami menaiki kereta ___ semasa bercuti.'),
    Perkataan('بوکاٴن', 'bukaan', 'buka + an', 'Angin masuk melalui ___ tingkap.'),
    Perkataan('بنتوان', 'bantuan', 'bantu + an', 'Mangsa banjir menerima ___ makanan.'),
    Perkataan('ميڠݢوان', 'mingguan', 'minggu + an', 'Kami membaca majalah ___.'),
  ]),
  Peringkat(11, 3, 'Akhiran ن، ٴي', [
    Perkataan('ڤاکاين', 'pakaian', 'pakai + an', 'Ibu melipat ___ yang kering.'),
    Perkataan('ماسقن', 'masakan', 'masak + an', '___ ibu sangat sedap.'),
    Perkataan('سوکاٴي', 'sukai', 'suka + i', 'Buah yang saya ___ ialah durian.'),
    Perkataan('ورناٴي', 'warnai', 'warna + i', 'Adik ___ gambar itu dengan krayon.'),
  ]),
  Peringkat(12, 3, 'Akhiran ي · Apitan', [
    Perkataan('يقيني', 'yakini', 'yakin + i', 'Kita mesti ___ kebolehan diri.'),
    Perkataan('هوجني', 'hujani', 'hujan + i', 'Awan gelap akan ___ kampung itu.'),
    Perkataan('مڠݢوناکن', 'menggunakan', 'meng + guna + kan', 'Kami ___ pensel untuk menulis.'),
    Perkataan('دسرهکن', 'diserahkan', 'di + serah + kan', 'Hadiah itu ___ kepada pemenang.'),
  ]),
  Peringkat(13, 3, 'Apitan', [
    Perkataan('کهوجنن', 'kehujanan', 'ke + hujan + an', 'Ali ___ semasa pulang dari sekolah.'),
    Perkataan('کجادين', 'kejadian', 'ke + jadi + an', 'Polis menyiasat ___ itu.'),
    Perkataan('کچدراٴن', 'kecederaan', 'ke + cedera + an', 'Pemain itu mengalami ___ kaki.'),
    Perkataan('برکاٴيتن', 'berkaitan', 'ber + kait + an', 'Cikgu memberi soalan ___ imbuhan.'),
  ]),
  Peringkat(14, 3, 'Apitan', [
    Perkataan('ڤرمولاٴن', 'permulaan', 'per + mula + an', 'Kami hadir pada ___ majlis.'),
    Perkataan('ڤرکمبڠن', 'perkembangan', 'per + kembang + an', 'Ibu bapa melihat ___ anak mereka.'),
    Perkataan('ڤکرجاٴن', 'pekerjaan', 'pe + kerja + an', 'Doktor ialah ___ yang mulia.'),
  ]),
  // BOS · Istana Lanun
  Peringkat(15, 4, 'Bos akhir: semua imbuhan', [
    Perkataan('برلاري', 'berlari', 'ber + lari', 'Kapten Lanun ___ ke kapalnya.'),
    Perkataan('مميليه', 'memilih', 'mem + pilih', 'Kapten Lanun ___ peti yang paling besar.'),
    Perkataan('مڠمبيل', 'mengambil', 'meng + ambil', 'Kapten Lanun ___ syiling emas dari peti.'),
    Perkataan('ڤکرجاٴن', 'pekerjaan', 'pe + kerja + an', 'Menjadi lanun bukan ___ yang baik.'),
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
  SoalanHalangan('Murid-murid ___ di padang.', 'ber + lari', ['بر لاري', 'برلاري', 'برلار'], 1),
  SoalanHalangan('Anak kucing ___ pada ibunya.', 'meny + susu', ['مڽسوسو', 'من سوسو', 'مڽوسو'], 2),
  SoalanHalangan('Buku itu ___ oleh Ali.', 'di + baca', ['دباچ', 'د باچ', 'ديباچ'], 0),
  SoalanHalangan('Kakak ___ baju berwarna biru.', 'mem + pilih', ['ممڤيليه', 'مميليه', 'مم ڤيليه'], 1),
];

/// Kuiz Petir (Tahap 3): jawab untuk membuka semula huruf yang disambar petir.
class SoalanPetir {
  const SoalanPetir(this.soalan, this.rumi, this.pilihan, this.betul, this.tip);

  /// Soalan dalam Jawi, cth. 'سيوا + ن = ؟'.
  final String soalan;

  /// Bacaan Rumi, cth. 'sewa + an = sewaan'.
  final String rumi;
  final List<String> pilihan;
  final int betul;

  /// Peraturan yang ditunjuk bila murid salah.
  final String tip;
}

const senaraiSoalanPetir = <SoalanPetir>[
  SoalanPetir('سيوا + ن = ؟', 'sewa + an = sewaan', ['سيوان', 'سيواٴن', 'سيواان'], 1, 'Kata dasar berakhir ا: akhiran ditulis ٴن'),
  SoalanPetir('بوک + ن = ؟', 'buka + an = bukaan', ['بوکاٴن', 'بوکان', 'بوکاان'], 0, 'Kata dasar berakhir ا: akhiran ditulis ٴن'),
  SoalanPetir('بنتو + ن = ؟', 'bantu + an = bantuan', ['بنتواٴن', 'بنتون', 'بنتوان'], 2, 'Kata dasar berakhir و: akhiran ditulis ان'),
  SoalanPetir('ڤاکاي + ن = ؟', 'pakai + an = pakaian', ['ڤاکاين', 'ڤاکاٴين', 'ڤاکاييان'], 0, 'Huruf akhir lain: tambah ن sahaja'),
  SoalanPetir('سوک + ي = ؟', 'suka + i = sukai', ['سوکاي', 'سوکاٴي', 'سوکي'], 1, 'Kata dasar berakhir ا: akhiran -i ditulis ٴي'),
  SoalanPetir('ورنا + ي = ؟', 'warna + i = warnai', ['ورني', 'ورناي', 'ورناٴي'], 2, 'Kata dasar berakhir ا: akhiran -i ditulis ٴي'),
  SoalanPetir('ک + هوجن + ن = ؟', 'ke + hujan + an = kehujanan', ['کهوجنن', 'ک هوجنن', 'کهوجنان'], 0, 'Apitan ditulis bersambung: ک + kata dasar + ن'),
  SoalanPetir('ڤر + مول + ن = ؟', 'per + mula + an = permulaan', ['ڤرمولان', 'ڤرمولاٴن', 'ڤر مولاٴن'], 1, 'Kata dasar berakhir ا: akhiran ditulis ٴن'),
];

/// Satu halaman nota ringkas (pop-up selepas murid memilih bab).
class Nota {
  const Nota(this.tajuk, this.terang, this.formula, this.contoh, this.ingat, {this.huruf = const []});
  final String tajuk, terang, formula, ingat;

  /// Huruf awal kata dasar yang berkaitan (dipapar sebagai petak huruf Jawi).
  final List<String> huruf;

  /// (makna Rumi, formula Jawi)
  final List<(String, String)> contoh;
}

const notaBab1 = <Nota>[
  Nota(
    'Apa itu imbuhan?',
    'Imbuhan ialah huruf yang ditambah pada kata dasar untuk membentuk perkataan baharu. Ada 3 jenis: awalan (di depan), '
        'akhiran (di belakang) dan apitan (depan dan belakang). Jawi ditulis dari kanan ke kiri, jadi awalan berada di sebelah KANAN.',
    'Imbuhan + Kata dasar = Perkataan berimbuhan',
    [('Awalan', 'د + اتس = دأتس'), ('Akhiran', 'بنتو + ان = بنتوان'), ('Apitan', 'ڤ + کرجا + ٴن = ڤکرجاٴن'), ('Kata dasar', 'کرجا')],
    'Imbuhan sentiasa ditulis BERSAMBUNG dengan kata dasar, tidak dijarakkan.',
  ),
  Nota(
    'Awalan س، ک، د',
    'Awalan se-, ke- dan di- ditulis dengan satu huruf sahaja: س، ک، د. Jika kata dasar bermula dengan alif '
        '(contoh: atas, ekor), huruf alif itu ditulis dengan hamzah: أ.',
    'س / ک / د + kata dasar   ·   ا di awal kata dasar → أ',
    [('di atas', 'د + اتس = دأتس'), ('ke atas', 'ک + اتس = کأتس'), ('seekor', 'س + ايکور = سأيکور'), ('sebuah', 'س + بواه = سبواه')],
    'Dalam Jawi, di- juga ditulis bersambung: دأتس',
  ),
  Nota(
    'Awalan بر، تر، ڤر',
    'Awalan ber-, ter- dan per- ditulis بر، تر، ڤر lalu disambung terus kepada kata dasar. Ejaan kata dasar tidak berubah.',
    'بر / تر / ڤر + kata dasar (tiada huruf digugurkan)',
    [('bermain', 'بر + ماٴين = برماٴين'), ('berlari', 'بر + لاري = برلاري'), ('berjoging', 'بر + جوݢيڠ = برجوݢيڠ'), ('tertidur', 'تر + تيدور = ترتيدور')],
    'Baca dahulu kata dasar, kemudian letak awalan di sebelah kanannya.',
  ),
  Nota(
    'Awalan ڤ / م',
    'Awalan pe- / me- ditulis ڤ atau م sahaja apabila kata dasar bermula dengan huruf dalam petak di bawah.',
    'ڤ / م + kata dasar',
    [('perawat', 'ڤ + راوت = ڤراوت'), ('pelabur', 'ڤ + لابور = ڤلابور'), ('meminum', 'م + مينوم = ممينوم'), ('menaik', 'م + نايق = مناءيق')],
    'Huruf pertama kata dasar dikekalkan.',
    huruf: ['ر', 'ل', 'م', 'ن', 'و', 'ي'],
  ),
  Nota(
    'Awalan ڤم / مم',
    'Awalan pem- / mem- digunakan apabila kata dasar bermula dengan huruf dalam petak di bawah. Jika kata dasar bermula dengan ڤ, '
        'huruf ڤ itu DIGUGURKAN.',
    'ڤم / مم + kata dasar   ·   ڤ di awal kata dasar → gugur',
    [('pemburu', 'ڤم + بورو = ڤمبورو'), ('memfokus', 'مم + فوکوس = ممفوکوس'), ('memvarnis', 'مم + ۏرنيس = ممۏرنيس'), ('memilih', 'مم + ڤيليه = مميليه')],
    'pilih → memilih: ڤ hilang, jadi tulis مميليه (bukan ممڤيليه).',
    huruf: ['ب', 'ف', 'ڤ', 'و'],
  ),
  Nota(
    'Awalan ڤن / من',
    'Awalan pen- / men- digunakan apabila kata dasar bermula dengan salah satu huruf dalam petak di bawah.',
    'ڤن / من + kata dasar',
    [('menjahit', 'من + جاهيت = منجاهيت'), ('mencuba', 'من + چوبا = منچوبا'), ('pendukung', 'ڤن + دوکوڠ = ڤندوکوڠ'), ('mensahih', 'من + صحيح = منصحيح')],
    'Contoh lain dari buku: ڤنتدبير ، منظاهير',
    huruf: ['ت', 'ث', 'ج', 'چ', 'د', 'ذ', 'ز', 'ش', 'ص', 'ط', 'ظ'],
  ),
  Nota(
    'Awalan ڤڠ / مڠ',
    'Awalan peng- / meng- digunakan apabila kata dasar bermula dengan ا atau ک. Huruf ا dan ک di awal kata dasar DIGUGURKAN.',
    'ڤڠ / مڠ + kata dasar   ·   ا / ک di awal → gugur',
    [('mengambil', 'مڠ + امبيل = مڠمبيل'), ('pengikat', 'ڤڠ + ايکت = ڤڠيکت'), ('mengukus', 'مڠ + کوکوس = مڠوکوس'), ('mengembali', 'مڠ + کمبالي = مڠمبالي')],
    'kukus → mengukus: ک hilang, jadi tulis مڠوکوس.',
    huruf: ['ا', 'ک'],
  ),
  Nota(
    'Awalan ڤڽ / مڽ',
    'Apabila kata dasar bermula dengan س، awalan menjadi peny- / meny- (ڤڽ / مڽ) dan huruf س DIGUGURKAN.',
    'ڤڽ / مڽ + kata dasar   ·   س di awal → gugur',
    [('menyusu', 'مڽ + سوسو = مڽوسو'), ('penyapu', 'ڤڽ + ساڤو = ڤڽاڤو'), ('menyampai', 'مڽ + سمڤاي = مڽمڤاي'), ('menyikat', 'مڽ + سيکت = مڽيکت')],
    'Ingat: س tidak ditulis lagi selepas ڤڽ / مڽ.',
    huruf: ['س'],
  ),
  Nota(
    'Akhiran -an',
    'Akhiran -an ditulis ٴن jika kata dasar berakhir dengan alif (ا), ditulis ان jika berakhir dengan و، '
        'dan ditulis ن jika berakhir dengan huruf lain.',
    'Akhir ا → ٴن   ·   Akhir و → ان   ·   Huruf lain → ن',
    [('sewaan', 'سيوا + ٴن = سيواٴن'), ('bukaan', 'بوک + ا + ٴن = بوکاٴن'), ('bantuan', 'بنتو + ان = بنتوان'), ('pakaian', 'ڤاکاي + ن = ڤاکاين')],
    'Contoh lain: ميڠݢوان ، ماسقن',
  ),
  Nota(
    'Akhiran -i',
    'Akhiran -i ditulis ٴي jika kata dasar berakhir dengan alif (ا), dan ditulis ي sahaja jika berakhir dengan huruf lain.',
    'Akhir ا → ٴي   ·   Huruf lain → ي',
    [('sukai', 'سوک + ا + ٴي = سوکاٴي'), ('warnai', 'ورنا + ٴي = ورناٴي'), ('yakini', 'يقين + ي = يقيني'), ('hujani', 'هوجن + ي = هوجني')],
    'Lihat huruf TERAKHIR kata dasar sebelum memilih ٴي atau ي.',
  ),
  Nota(
    'Apitan (awalan + akhiran)',
    'Apitan ialah awalan dan akhiran yang digunakan BERSAMA-SAMA pada satu kata dasar. Tulis awalan di kanan, '
        'kata dasar di tengah dan akhiran di kiri.',
    'Awalan + Kata dasar + Akhiran = Perkataan berapitan',
    [('pekerjaan', 'ڤ + کرجا + ٴن = ڤکرجاٴن'), ('menggunakan', 'مڠ + ݢونا + کن = مڠݢوناکن'), ('diserahkan', 'د + سره + کن = دسرهکن'), ('permulaan', 'ڤر + مولا + ٴن = ڤرمولاٴن')],
    'Contoh lain: کهوجنن ، کجادين ، کچدراٴن ، برکاٴيتن ، ڤرکمبڠن',
  ),
  Nota(
    'Cara bermain',
    '1) Baca petunjuk Mendatar / Menegak.  2) Ketik petak kosong.  3) Tekan huruf Jawi pada papan kekunci (kanan ke kiri).  '
        '4) Tekan Semak. Betul: suara "Alhamdulillah". Salah: nyawa −1 dan suara "Astaghfirullah". Tamat peringkat: 1 bintang. Jawab lebih cepat untuk mata lebih tinggi!',
    'Kata dasar dahulu → pilih imbuhan → semak huruf yang gugur',
    [('Petunjuk', '+15 saat'), ('Nyawa', '3 hati'), ('Halangan', '15 saat'), ('Peringkat 15', 'Kapten Lanun')],
    'Buka semula nota ini bila-bila masa melalui butang Nota di peta.',
  ),
];

/// Abjad Jawi (susunan papan huruf).
const abjadJawi = [
  'ا', 'أ', 'ٴ', 'ب', 'ت', 'ث', 'ج', 'چ', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع',
  'غ', 'ڠ', 'ف', 'ڤ', 'ق', 'ک', 'ݢ', 'ل', 'م', 'ن', 'و', 'ۏ', 'ه', 'ة', 'ء', 'ي', 'ى', 'ڽ',
];

const _hurufTambahan = ['ا', 'ب', 'ت', 'د', 'ر', 'س', 'ک', 'ل', 'م', 'ن', 'و', 'ه', 'ي', 'ڤ', 'ج', 'چ', 'ݢ', 'ڠ', 'أ', 'ڽ'];

/// Huruf papan kekunci: semua huruf jawapan + huruf pengganggu, ikut abjad.
List<String> papanHuruf(List<Perkataan> kata, {int jumlah = 18}) {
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
