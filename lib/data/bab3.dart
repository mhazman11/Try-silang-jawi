// Kandungan Bab 3: Kata Serapan Bahasa Inggeris & Arab (buku Jawi Tahun 3,
// Pelajaran 6 & 7). 3 pulau, 14 peringkat + bos Raksasa Gurita (peringkat 15).

import 'kandungan.dart';

/// Peringkat terakhir Bab 3 (bos Raksasa Gurita).
const peringkatBosBab3 = 15;

/// Halangan Lanun Kecil selepas 2 perkataan di peringkat 4 dan 9.
const peringkatHalanganBab3 = {4: 0, 9: 1};

const senaraiPeringkatBab3 = <Peringkat>[
  // TAHAP 1 · Pulau Menara Jam (bahasa Inggeris, perkataan pendek)
  Peringkat(1, 1, 'Vokal: e/i → ي · o → و · a tidak ditulis', [
    Perkataan('کيک', 'kek', 'Inggeris: cake', 'Ibu membakar ___ coklat untuk hari jadi adik.'),
    Perkataan('بس', 'bas', 'Inggeris: bus', 'Kami menaiki ___ merah ke menara jam.'),
    Perkataan('بوت', 'bot', 'Inggeris: boat', 'Nelayan pergi ke laut dengan menaiki ___.'),
    Perkataan('کيس', 'kes', 'Inggeris: case', 'Polis sedang menyiasat ___ kecurian itu.'),
  ], bab: 3),
  Peringkat(2, 1, 'Huruf khas: p → ڤ · v → ۏ · c → چ', [
    Perkataan('ڤين', 'pen', 'p → ڤ', 'Ayah menulis surat dengan ___ dakwat biru.'),
    Perkataan('ۏن', 'van', 'v → ۏ', 'Barang-barang dihantar dengan sebuah ___.'),
    Perkataan('ڤوس', 'pos', 'p → ڤ', 'Kakak mengirim surat di pejabat ___.'),
    Perkataan('چس', 'cas', 'c → چ', 'Bateri telefon ayah kehabisan ___.'),
  ], bab: 3),
  Peringkat(3, 1, 'Huruf khas: g → ݢ', [
    Perkataan('بيݢ', 'beg', 'g → ݢ', 'Adik menyandang ___ sekolah yang baharu.'),
    Perkataan('ݢول', 'gol', 'g → ݢ', 'Ali menjaringkan ___ pertama pasukannya.'),
    Perkataan('کيم', 'kem', 'Inggeris: camp', 'Pengakap tidur di ___ perkhemahan.'),
    Perkataan('بوم', 'bom', 'Inggeris: bomb', 'Polis menemui ___ lama dari zaman perang.'),
  ], bab: 3),
  Peringkat(4, 1, 'Di lapangan terbang', [
    Perkataan('تيکيت', 'tiket', 'تي + کيت', 'Kami membeli ___ kapal terbang di kaunter.'),
    Perkataan('تيکسي', 'teksi', 'تيک + سي', 'Kami menaiki ___ ke lapangan terbang.'),
    Perkataan('ستف', 'staf', 'st → ست', '___ restoran menghidangkan makanan kami.'),
    Perkataan('ڤسڤورت', 'pasport', 'ڤس + ڤورت', 'Pegawai imigresen memeriksa ___ kami.'),
  ], bab: 3),
  // TAHAP 2 · Pulau Kota Teknologi (bahasa Inggeris, perkataan panjang)
  Peringkat(5, 2, 'Gugusan: ks → کس · nk → ڠک', [
    Perkataan('تيکس', 'teks', 'ks → کس', 'Murid membaca ___ cerita dengan kuat.'),
    Perkataan('بڠک', 'bank', 'nk → ڠک', 'Ayah menyimpan wang di ___.'),
    Perkataan('زيڤ', 'zip', 'p → ڤ', 'Tutup ___ beg supaya barang tidak jatuh.'),
    Perkataan('ستيکر', 'stiker', 'ستي + کر', 'Adik menampal ___ bintang pada buku.'),
  ], bab: 3),
  Peringkat(6, 2, 'Sains & teknologi', [
    Perkataan('کومڤوتر', 'komputer', 'کوم + ڤو + تر', 'Kakak menaip karangan menggunakan ___.'),
    Perkataan('کومڤس', 'kompas', 'کوم + ڤس', '___ menunjukkan arah utara kepada kapal.'),
    Perkataan('ميتيور', 'meteor', 'مي + تي + ور', '___ kelihatan seperti bintang jatuh.'),
    Perkataan('راديو', 'radio', 'را + دي + و', 'Datuk mendengar berita di ___.'),
  ], bab: 3),
  Peringkat(7, 2, 'Makanan', [
    Perkataan('بورݢر', 'burger', 'بور + ݢر', 'Abang makan ___ daging di restoran.'),
    Perkataan('سندويچ', 'sandwic', 'سن + د + ويچ', 'Ibu membuat ___ telur untuk sarapan.'),
    Perkataan('سوسيج', 'sosej', 'سو + سيج', 'Adik suka makan ___ bakar.'),
    Perkataan('سالد', 'salad', 'سا + لد', 'Ayah makan ___ sayur yang segar.'),
  ], bab: 3),
  Peringkat(8, 2, 'Perjalanan: perkataan panjang', [
    Perkataan('ديستيناسي', 'destinasi', 'ديس + تي + نا + سي', 'Pulau Langkawi ialah ___ percutian kami.'),
    Perkataan('اڤليکاسي', 'aplikasi', 'اڤ + لي + کا + سي', 'Ayah memuat turun ___ peta di telefon.'),
    Perkataan('ريستورن', 'restoran', 'ريس + تو + رن', 'Kami makan malam di sebuah ___.'),
    Perkataan('ايميݢريسين', 'imigresen', 'اي + مي + ݢري + سين', 'Kami beratur di kaunter ___.'),
  ], bab: 3),
  Peringkat(9, 2, 'Angkasa & kalendar', [
    Perkataan('کاليندر', 'kalendar', 'کا + لين + در', 'Saya menanda hari jadi di ___.'),
    Perkataan('ديسيمبر', 'Disember', 'دي + سيم + بر', 'Cuti sekolah bermula pada bulan ___.'),
    Perkataan('داتا', 'data', 'دا + تا', 'Saintis menyimpan ___ dalam komputer.'),
    Perkataan('استرونومي', 'astronomi', 'اس + ترو + نو + مي', 'Ahli ___ mengkaji bintang dan planet.'),
  ], bab: 3),
  // TAHAP 3 · Pulau Padang Pasir (bahasa Arab)
  Peringkat(10, 3, 'Arab: kekal ejaan asal', [
    Perkataan('دعاء', 'doa', 'Arab · ejaan asal', 'Kita membaca ___ sebelum makan.'),
    Perkataan('حج', 'haji', 'Arab · ejaan asal', 'Datuk menunaikan ___ di Mekah.'),
    Perkataan('حديث', 'hadis', 'Arab · ejaan asal', 'Ustaz membacakan sebuah ___ Nabi.'),
    Perkataan('جماعه', 'jemaah', 'Arab · ejaan asal', 'Para ___ memenuhi masjid untuk solat Jumaat.'),
  ], bab: 3),
  Peringkat(11, 3, 'Arab: kekal ejaan asal', [
    Perkataan('وضوء', 'wuduk', 'Arab · ejaan asal', 'Kita mengambil ___ sebelum solat.'),
    Perkataan('رضا', 'reda', 'Arab · ejaan asal', 'Kita mesti ___ dengan ketentuan Allah.'),
    Perkataan('صلاة', 'solat', 'Arab · ejaan asal', 'Kami menunaikan ___ Maghrib berjemaah.'),
    Perkataan('القرءان', 'al-Quran', 'Arab · ejaan asal', 'Adik membaca ___ selepas Maghrib.'),
  ], bab: 3),
  Peringkat(12, 3, 'Arab: ejaan berubah', [
    Perkataan('شکور', 'syukur', 'Arab · ejaan berubah', 'Kita mesti ___ atas nikmat Allah.'),
    Perkataan('کروسي', 'kerusi', 'Arab · ejaan berubah', 'Ali duduk di atas ___.'),
    Perkataan('وقتو', 'waktu', 'Arab · ejaan berubah', 'Sudah masuk ___ solat Zuhur.'),
    Perkataan('مجليس', 'majlis', 'Arab · ejaan berubah', 'Kami menghadiri ___ sambutan Maulidur Rasul.'),
  ], bab: 3),
  Peringkat(13, 3, 'Bunyi t: ت atau ة', [
    Perkataan('صحابت', 'sahabat', 'bunyi t → ت', 'Ali ialah ___ baik saya.'),
    Perkataan('سورت', 'surat', 'bunyi t → ت', 'Kakak menulis ___ kepada nenek.'),
    Perkataan('عورة', 'aurat', 'bunyi t → ة', 'Kita wajib menutup ___.'),
    Perkataan('رکعة', 'rakaat', 'bunyi t → ة', 'Solat Subuh ada dua ___.'),
  ], bab: 3),
  Peringkat(14, 3, 'Di masjid', [
    Perkataan('محراب', 'mihrab', 'Arab · ejaan asal', 'Imam berdiri di ___ ketika solat.'),
    Perkataan('ميمبر', 'mimbar', 'Arab · ejaan berubah', 'Khatib berkhutbah di atas ___.'),
    Perkataan('سجاده', 'sejadah', 'Arab · ejaan berubah', 'Ayah membentangkan ___ untuk solat.'),
    Perkataan('اذان', 'azan', 'Arab · ejaan asal', 'Bilal melaungkan ___ apabila masuk waktu.'),
  ], bab: 3),
  // BOS · Pelabuhan Ribut
  Peringkat(15, 4, 'Bos: campuran Inggeris & Arab', [
    Perkataan('تيکسي', 'teksi', 'تيک + سي', 'Kami menaiki ___ ke hotel.'),
    Perkataan('کومڤوتر', 'komputer', 'کوم + ڤو + تر', 'Pegawai melihat skrin ___.'),
    Perkataan('کروسي', 'kerusi', 'Arab · ejaan berubah', 'Atuk berehat di atas ___ malas.'),
    Perkataan('عورة', 'aurat', 'bunyi t → ة', 'Pakaian kita mesti menutup ___.'),
  ], bab: 3),
];

/// Halangan Lanun Kecil: pilih ejaan kata serapan yang betul dalam 15 saat.
const senaraiHalanganBab3 = <SoalanHalangan>[
  SoalanHalangan('Kami menaiki ___ ke lapangan terbang.', 'teksi', ['تکسي', 'تيکسي', 'تيکسى'], 1),
  SoalanHalangan('Kakak menaip karangan menggunakan ___.', 'komputer', ['کمڤوتر', 'کومڤوتر', 'کومپوتر'], 1),
];

const notaBab3 = <Nota>[
  Nota(
    'Apa itu kata serapan?',
    'Kata serapan ialah perkataan yang dipinjam daripada bahasa lain, terutamanya bahasa Inggeris dan bahasa Arab. '
        'Perkataan Inggeris dieja dalam Jawi mengikut BUNYI sebutan Melayu, bukan mengikut huruf Inggerisnya.',
    'Dengar sebutan Melayu → pecah suku kata → tulis huruf Jawi',
    [('camp → kem', 'کيم'), ('bomb → bom', 'بوم'), ('van', 'ۏن'), ('doa (Arab)', 'دعاء')],
    'Perkataan Arab yang sudah ada ejaan asal biasanya dikekalkan ejaannya.',
  ),
  Nota(
    'Bunyi vokal Inggeris',
    'Bunyi e atau i ditulis dengan ي. Bunyi o atau u ditulis dengan و. Bunyi a di tengah perkataan pendek biasanya TIDAK ditulis.',
    'e / i → ي   ·   o / u → و   ·   a di tengah → tidak ditulis',
    [('kek', 'کيک'), ('pil', 'ڤيل'), ('bot', 'بوت'), ('bas', 'بس')],
    'Contoh lain: بيݢ beg · سين sen · کون kon · هون hon · بيل bil',
    huruf: ['ي', 'و'],
  ),
  Nota(
    'Huruf khas Jawi',
    'Beberapa bunyi tiada dalam huruf Arab, jadi Jawi menggunakan huruf khas bertitik.',
    'p → ڤ   ·   g → ݢ   ·   v → ۏ   ·   c → چ   ·   ng → ڠ',
    [('pen', 'ڤين'), ('gol', 'ݢول'), ('van', 'ۏن'), ('cas', 'چس')],
    'Contoh lain: زيڤ zip · جيڤ jip · ڤوس pos',
    huruf: ['ڤ', 'ݢ', 'ۏ', 'چ', 'ڠ'],
  ),
  Nota(
    'Gugusan konsonan',
    'Dua konsonan yang berturutan ditulis kedua-duanya. Bunyi ks ditulis کس dan bunyi nk ditulis ڠک.',
    'ks → کس   ·   nk → ڠک   ·   st → ست',
    [('teks', 'تيکس'), ('bank', 'بڠک'), ('kompleks', 'کومڤليکس'), ('staf', 'ستف')],
    'Sebut perlahan-lahan: te-ks → تي + کس',
  ),
  Nota(
    'Perkataan panjang',
    'Pecahkan perkataan panjang kepada suku kata. Tulis setiap suku kata, kemudian sambungkan.',
    'ti + ket → تي + کيت = تيکيت',
    [('tiket', 'تيکيت'), ('teksi', 'تيکسي'), ('pasport', 'ڤسڤورت'), ('restoran', 'ريستورن')],
    'Lain-lain: ديستيناسي · اڤليکاسي · ايميݢريسين · سندويچ · بورݢر · سوسيج',
  ),
  Nota(
    'Sains & teknologi',
    'Istilah sains dan teknologi juga dieja ikut suku kata dan bunyi sebutan Melayu.',
    'کوم + ڤو + تر = کومڤوتر',
    [('komputer', 'کومڤوتر'), ('kompas', 'کومڤس'), ('meteor', 'ميتيور'), ('kalendar', 'کاليندر')],
    'Lain-lain: استرونومي astronomi · ديسيمبر Disember · داتا data · راديو radio',
  ),
  Nota(
    'Arab: kekal ejaan asal',
    'Banyak perkataan Arab, terutamanya istilah agama, dikekalkan ejaan asalnya walaupun sebutan Melayunya berbeza.',
    'Istilah agama → ikut ejaan Arab asal',
    [('doa', 'دعاء'), ('haji', 'حج'), ('wuduk', 'وضوء'), ('hadis', 'حديث')],
    'Lain-lain: طواف tawaf · رضا reda · صلاة solat · القرءان al-Quran',
  ),
  Nota(
    'Arab: ejaan berubah',
    'Sesetengah perkataan Arab sudah lama digunakan dalam bahasa Melayu, jadi ejaannya disesuaikan dengan sebutan Melayu.',
    'Perkataan harian → ikut sebutan Melayu',
    [('syukur', 'شکور'), ('kerusi', 'کروسي'), ('waktu', 'وقتو'), ('majlis', 'مجليس')],
    'Lain-lain: عمور umur · ايات ayat',
  ),
  Nota(
    'Bunyi t: ت atau ة',
    'Bunyi t di hujung perkataan Arab ditulis ت jika ejaannya sudah disesuaikan, tetapi kekal ة (ta marbutah) '
        'bagi istilah yang mengekalkan ejaan asal.',
    'Ejaan disesuaikan → ت   ·   ejaan asal → ة',
    [('sahabat', 'صحابت'), ('surat', 'سورت'), ('aurat', 'عورة'), ('rakaat', 'رکعة')],
    'Lain-lain: مشاورت mesyuarat · عقيدة akidah',
    huruf: ['ت', 'ة'],
  ),
  Nota(
    'Kata serapan di masjid',
    'Kebanyakan perkataan yang kita jumpa di masjid berasal daripada bahasa Arab.',
    'Masjid → banyak perkataan Arab',
    [('mimbar', 'ميمبر'), ('mihrab', 'محراب'), ('sejadah', 'سجاده'), ('azan', 'اذان')],
    'Lain-lain: امام imam · صف saf · جماعه jemaah · اقامة iqamah · مسجد masjid',
  ),
  Nota(
    'Cara bermain',
    '1) Baca ayat petunjuk dan cari kata serapan yang hilang.  2) Ketik petak.  3) Tekan huruf Jawi.  4) Tekan Semak. '
        'Setiap pulau ada cabarannya sendiri. Tamat peringkat: 1 bintang. Jawab lebih cepat untuk mata lebih tinggi!',
    'Sebut → pecah suku kata → pilih huruf khas → semak',
    [('Menara Jam', 'kabus'), ('Kota Teknologi', 'kekunci rosak'), ('Padang Pasir', 'ribut pasir'), ('Peringkat 15', 'Raksasa Gurita')],
    'Buka semula nota ini bila-bila masa melalui butang Nota di peta.',
  ),
];
