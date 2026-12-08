// Kandungan Bab 2: Diftong, Vokal Berganding & Kata Ganda (buku Jawi Tahun 3,
// Pelajaran 2–5). 3 kawasan, 14 peringkat + bos Raja Kelawar (peringkat 15).

import 'kandungan.dart';

/// Peringkat terakhir Bab 2 (bos Raja Kelawar).
const peringkatBosBab2 = 15;

/// Halangan Kelawar Penjaga selepas 2 perkataan di peringkat 4 dan 9.
const peringkatHalanganBab2 = {4: 0, 9: 1};

const senaraiPeringkatBab2 = <Peringkat>[
  // TAHAP 1 · Gua Kelawar (diftong au, ai, oi)
  Peringkat(1, 1, 'Diftong au → او', [
    Perkataan('ڤولاو', 'pulau', 'pu + lau · diftong au', 'Kami belayar ke sebuah ___ yang cantik.'),
    Perkataan('کرباو', 'kerbau', 'ker + bau · diftong au', 'Seekor ___ sedang makan rumput di sawah.'),
    Perkataan('سوراو', 'surau', 'su + rau · diftong au', 'Ayah solat Maghrib di ___.'),
    Perkataan('ليماو', 'limau', 'li + mau · diftong au', 'Ibu memerah ___ untuk membuat air.'),
  ], bab: 2),
  Peringkat(2, 1, 'Diftong ai → اي', [
    Perkataan('سوڠاي', 'sungai', 'su + ngai · diftong ai', 'Ramai kanak-kanak mandi di ___.'),
    Perkataan('ڤنتاي', 'pantai', 'pan + tai · diftong ai', 'Kami membina istana pasir di ___.'),
    Perkataan('کداي', 'kedai', 'ke + dai · diftong ai', 'Ayah membeli roti di ___ runcit.'),
    Perkataan('سمڤاي', 'sampai', 'sam + pai · diftong ai', 'Bas sekolah sudah ___ di hadapan pagar.'),
  ], bab: 2),
  Peringkat(3, 1, 'Diftong oi → وي', [
    Perkataan('امبوي', 'amboi', 'am + boi · diftong oi', '"___, cantiknya baju kamu!" kata Siti.'),
    Perkataan('دودوي', 'dodoi', 'do + doi · diftong oi', 'Ibu menyanyikan lagu ___ untuk adik.'),
    Perkataan('کالوي', 'kaloi', 'ka + loi · diftong oi', 'Pak Ahmad memberi ikan ___ makan.'),
    Perkataan('بويکوت', 'boikot', 'boi + kot · diftong oi', 'Rakyat ___ barangan yang tidak halal.'),
  ], bab: 2),
  Peringkat(4, 1, 'Campuran diftong', [
    Perkataan('ڤيساو', 'pisau', 'pi + sau · diftong au', 'Ibu memotong sayur dengan ___.'),
    Perkataan('لباي', 'lebai', 'le + bai · diftong ai', 'Pak ___ mengajar kami mengaji.'),
    Perkataan('تاوهو', 'tauhu', 'tau + hu · diftong au', '___ diperbuat daripada kacang soya.'),
    Perkataan('کونۏوي', 'konvoi', 'kon + voi · diftong oi', 'Kereta polis bergerak secara ___.'),
  ], bab: 2),
  // TAHAP 2 · Gunung Berapi (vokal berganding)
  Peringkat(5, 2, 'Vokal berganding ua, ia, iu (tanpa hamzah)', [
    Perkataan('بواه', 'buah', 'bu + ah · ua', 'Adik makan ___ betik yang manis.'),
    Perkataan('بيار', 'biar', 'bi + ar · ia', '"___ saya tolong angkat beg itu," kata Ali.'),
    Perkataan('ريوه', 'riuh', 'ri + uh · iu', 'Suasana kantin sekolah sangat ___ rendah.'),
    Perkataan('قوات', 'kuat', 'ku + at · ua', 'Gajah ialah haiwan yang sangat ___.'),
  ], bab: 2),
  Peringkat(6, 2, 'Vokal berganding ua, ia', [
    Perkataan('ديام', 'diam', 'di + am · ia', 'Murid-murid ___ apabila guru masuk.'),
    Perkataan('ليار', 'liar', 'li + ar · ia', 'Lebah ___ membuat sarang di bumbung kantin.'),
    Perkataan('موتيارا', 'mutiara', 'mu + ti + a + ra · ia', 'Kerang itu menyimpan sebutir ___ yang berkilat.'),
    Perkataan('سياڤ', 'siap', 'si + ap · ia', 'Kakak sudah ___ membuat kerja rumah.'),
  ], bab: 2),
  Peringkat(7, 2, 'Vokal berganding au → اءو (ada hamzah)', [
    Perkataan('لاءوت', 'laut', 'la + ut · au', 'Nelayan menangkap ikan di ___.'),
    Perkataan('ڤاءوس', 'paus', 'pa + us · au', 'Ikan ___ ialah haiwan terbesar di laut.'),
    Perkataan('جاءوه', 'jauh', 'ja + uh · au', 'Rumah nenek sangat ___ dari bandar.'),
    Perkataan('لاءوق', 'lauk', 'la + uk · au', 'Ibu memasak ___ ayam untuk makan tengah hari.'),
  ], bab: 2),
  Peringkat(8, 2, 'Vokal berganding ai → اءي (ada hamzah)', [
    Perkataan('باءيق', 'baik', 'ba + ik · ai', 'Ali seorang murid yang ___ hati.'),
    Perkataan('کاءيل', 'kail', 'ka + il · ai', 'Datuk memancing ikan dengan ___.'),
    Perkataan('فاءيل', 'fail', 'fa + il · ai', 'Guru menyimpan kertas dalam ___ biru.'),
    Perkataan('ناءيق', 'naik', 'na + ik · ai', 'Kami ___ bas ke sekolah.'),
  ], bab: 2),
  Peringkat(9, 2, 'Vokal berganding ui → وءي (ada hamzah)', [
    Perkataan('کوءيه', 'kuih', 'ku + ih · ui', 'Mak Cik menjual ___ di kantin sekolah.'),
    Perkataan('بوءيه', 'buih', 'bu + ih · ui', 'Ada banyak ___ sabun di dalam baldi.'),
    Perkataan('دوءيت', 'duit', 'du + it · ui', 'Adik menyimpan ___ di dalam tabung.'),
    Perkataan('سوءيس', 'suis', 'su + is · ui', 'Tutup ___ kipas sebelum keluar kelas.'),
  ], bab: 2),
  // TAHAP 3 · Hutan Rimba (kata ganda)
  Peringkat(10, 3, 'Kata ganda penuh → angka ٢', [
    Perkataan('بوکو٢', 'buku-buku', 'buku + ٢', '___ di perpustakaan disusun dengan kemas.'),
    Perkataan('کوڤو٢', 'kupu-kupu', 'kupu + ٢', '___ terbang di taman bunga.'),
    Perkataan('کورا٢', 'kura-kura', 'kura + ٢', 'Seekor ___ berjalan perlahan di tepi sungai.'),
    Perkataan('انق٢', 'anak-anak', 'anak + ٢', '___ itu bermain di padang.'),
  ], bab: 2),
  Peringkat(11, 3, 'Kata ganda penuh → angka ٢', [
    Perkataan('روماه٢', 'rumah-rumah', 'rumah + ٢', '___ di kampung itu cantik belaka.'),
    Perkataan('موريد٢', 'murid-murid', 'murid + ٢', '___ duduk di dalam kelas.'),
    Perkataan('ݢولا٢', 'gula-gula', 'gula + ٢', 'Adik suka makan ___ berwarna-warni.'),
    Perkataan('بيري٢', 'biri-biri', 'biri + ٢', 'Nenek memelihara lima ekor ___.'),
  ], bab: 2),
  Peringkat(12, 3, 'Kata ganda penuh → angka ٢', [
    Perkataan('کانق٢', 'kanak-kanak', 'kanak + ٢', '___ itu sedang bermain di taman permainan.'),
    Perkataan('باتو٢', 'batu-batu', 'batu + ٢', '___ besar terdapat di tepi air terjun.'),
    Perkataan('جاري٢', 'jari-jari', 'jari + ٢', 'Basuh ___ tangan sebelum makan.'),
    Perkataan('داءون٢', 'daun-daun', 'daun + ٢', '___ kering gugur ke atas tanah.'),
  ], bab: 2),
  Peringkat(13, 3, 'Kata ganda separa → tanda sempang (-)', [
    Perkataan('کجر-مڠجر', 'kejar-mengejar', 'kejar - mengejar', 'Kanak-kanak itu bermain ___ di taman.'),
    Perkataan('برساما-سام', 'bersama-sama', 'bersama - sama', 'Semua kaum hidup ___ dengan aman.'),
    Perkataan('بواه-بواهن', 'buah-buahan', 'buah - buahan', 'Kita mesti makan ___ setiap hari.'),
    Perkataan('کأنق-انقن', 'keanak-anakan', 'keanak - anakan', 'Perangai budak itu masih ___.'),
  ], bab: 2),
  Peringkat(14, 3, 'Kata ganda separa → tanda sempang (-)', [
    Perkataan('برجالن-جالن', 'berjalan-jalan', 'berjalan - jalan', 'Kami ___ di hutan lipur pada hari Ahad.'),
    Perkataan('برکالي-کالي', 'berkali-kali', 'berkali - kali', 'Adik membaca buku cerita itu ___.'),
    Perkataan('ڤرلاهن-لاهن', 'perlahan-lahan', 'perlahan - lahan', 'Harimau itu melangkah ___ supaya rusa tidak sedar.'),
    Perkataan('برسوک-سوک', 'bersuka-suka', 'bersuka - suka', 'Kanak-kanak ___ di taman rekreasi.'),
  ], bab: 2),
  // BOS · Sarang Raja Kelawar
  Peringkat(15, 4, 'Bos: diftong, vokal berganding & kata ganda', [
    Perkataan('کرباو', 'kerbau', 'ker + bau · diftong au', 'Raja Kelawar takut kepada ___ yang besar.'),
    Perkataan('باءيق', 'baik', 'ba + ik · vokal berganding ai', 'Kalahkan Raja Kelawar supaya dia menjadi ___.'),
    Perkataan('بوکو٢', 'buku-buku', 'buku + ٢', 'Raja Kelawar mencuri ___ dari perpustakaan.'),
    Perkataan('سوڠاي', 'sungai', 'su + ngai · diftong ai', 'Sarang Raja Kelawar di hujung ___ lahar.'),
  ], bab: 2),
];

/// Halangan Kelawar Penjaga: pilih ejaan yang betul dalam 15 saat.
const senaraiHalanganBab2 = <SoalanHalangan>[
  SoalanHalangan('Kami membina istana pasir di ___.', 'pantai · diftong ai (tiada hamzah)', ['ڤنتاءي', 'ڤنتاي', 'ڤنتايي'], 1),
  SoalanHalangan('Ikan ___ ialah haiwan terbesar di laut.', 'paus · vokal berganding au (ada hamzah)', ['ڤاوس', 'ڤوس', 'ڤاءوس'], 2),
];

const notaBab2 = <Nota>[
  Nota(
    'Apa itu diftong?',
    'Diftong ialah gabungan dua bunyi vokal yang disebut dalam SATU suku kata, seperti bunyi meluncur. '
        'Dalam bahasa Melayu ada 3 diftong: ai, au dan oi.',
    'ai → اي   ·   au → او   ·   oi → وي',
    [('pulau', 'ڤولاو'), ('sungai', 'سوڠاي'), ('amboi', 'امبوي'), ('kerbau', 'کرباو')],
    'Diftong ditulis TANPA hamzah (ء).',
    huruf: ['ا', 'و', 'ي'],
  ),
  Nota(
    'Diftong au',
    'Diftong au boleh berada di awal, tengah atau akhir perkataan. Di awal perkataan ditulis اءو, '
        'di tengah dan akhir ditulis او.',
    'Awal: اءو   ·   Tengah / akhir: او',
    [('audit', 'اءوديت'), ('taulan', 'تاولن'), ('pisau', 'ڤيساو'), ('surau', 'سوراو')],
    'Contoh lain: ݢاراو garau · راياو rayau · تاوهو tauhu · ايمباو imbau',
  ),
  Nota(
    'Diftong ai',
    'Diftong ai di awal perkataan ditulis اءي, manakala di tengah dan akhir perkataan ditulis اي.',
    'Awal: اءي   ·   Tengah / akhir: اي',
    [('ais', 'اءيس'), ('baiduri', 'بايدوري'), ('lebai', 'لباي'), ('kedai', 'کداي')],
    'Contoh lain: سراي serai · سمڤاي sampai · ڤنتاي pantai · لنداي landai',
  ),
  Nota(
    'Diftong oi',
    'Diftong oi biasanya berada di tengah atau akhir perkataan dan ditulis وي.',
    'Tengah / akhir: وي',
    [('boikot', 'بويکوت'), ('amboi', 'امبوي'), ('dodoi', 'دودوي'), ('kaloi', 'کالوي')],
    'Contoh lain: بالوي baloi · کونۏوي konvoi · ڤروي peroi',
  ),
  Nota(
    'Vokal berganding: ua, ia, iu',
    'Vokal berganding ialah dua huruf vokal yang bersebelahan tetapi disebut dalam DUA suku kata berasingan. '
        'Bagi ua, ia dan iu, TIDAK perlu letak hamzah.',
    'ua · ia · iu → tiada hamzah',
    [('buah', 'بواه'), ('biar', 'بيار'), ('riuh', 'ريوه'), ('kuat', 'قوات')],
    'Contoh lain: ديام diam · کواه kuah · سياڤ siap · موتيارا mutiara · ڤيانو piano',
  ),
  Nota(
    'Vokal berganding: au, ai, ui',
    'Bagi vokal berganding au, ai dan ui, letakkan hamzah (ء) sebelum huruf vokal kedua supaya ia tidak '
        'dibaca sebagai diftong.',
    'au → اءو   ·   ai → اءي   ·   ui → وءي',
    [('laut', 'لاءوت'), ('paus', 'ڤاءوس'), ('kail', 'کاءيل'), ('kuih', 'کوءيه')],
    'Contoh lain: جاءوه jauh · باءيق baik · فاءيل fail · بوءيه buih · دوءيت duit',
    huruf: ['ء'],
  ),
  Nota(
    'Diftong atau vokal berganding?',
    'Sebut perkataan perlahan-lahan. Jika dua vokal itu disebut sekali gus dalam satu suku kata, itu diftong '
        '(tiada hamzah). Jika disebut terpisah dalam dua suku kata, itu vokal berganding.',
    'pi-sau (1 suku) → ڤيساو   ·   pa-ut (2 suku) → ڤاءوت',
    [('pisau (diftong)', 'ڤيساو'), ('paut (vokal berganding)', 'ڤاءوت'), ('lebai (diftong)', 'لباي'), ('kais (vokal berganding)', 'کاءيس')],
    'kuat · diam · riuh juga vokal berganding tetapi TIDAK perlu hamzah.',
  ),
  Nota(
    'Kata ganda penuh',
    'Kata ganda penuh ialah perkataan yang diulang sepenuhnya. Dalam tulisan Jawi, tulis perkataan sekali '
        'sahaja dan tambah angka dua (٢) di hujungnya.',
    'Perkataan + ٢',
    [('buku-buku', 'بوکو٢'), ('rumah-rumah', 'روماه٢'), ('kupu-kupu', 'کوڤو٢'), ('kura-kura', 'کورا٢')],
    'Contoh lain: انق٢ anak-anak · موريد٢ murid-murid · ݢولا٢ gula-gula · کانق٢ kanak-kanak',
    huruf: ['٢'],
  ),
  Nota(
    'Kata ganda separa',
    'Kata ganda separa (berimbuhan atau berentak) ditulis kedua-dua bahagiannya dengan tanda sempang (-). '
        'Angka ٢ TIDAK boleh digunakan.',
    'Bahagian 1 - Bahagian 2',
    [('berjalan-jalan', 'برجالن-جالن'), ('buah-buahan', 'بواه-بواهن'), ('kejar-mengejar', 'کجر-مڠجر'), ('bersama-sama', 'برساما-سام')],
    'Contoh lain: برهاري-هاري · برلاري-لارين · ڤرلاهن-لاهن · ملمباي-لمباي',
    huruf: ['-'],
  ),
  Nota(
    'Cara bermain',
    '1) Baca ayat petunjuk.  2) Ketik petak.  3) Tekan huruf Jawi (termasuk ء، ٢ dan -).  4) Tekan Semak. '
        'Setiap kawasan ada gangguannya sendiri. Tamat peringkat: 1 bintang. Jawab lebih cepat untuk mata lebih tinggi!',
    'Sebut → kira suku kata → pilih hamzah, ٢ atau -',
    [('Gua Kelawar', 'kelawar'), ('Gunung Berapi', 'lahar'), ('Hutan Rimba', 'monyet'), ('Peringkat 15', 'Raja Kelawar')],
    'Buka semula nota ini bila-bila masa melalui butang Nota di peta.',
  ),
];
