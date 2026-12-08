import 'package:flutter_test/flutter_test.dart';
import 'package:silangjawi/data/bab2.dart';
import 'package:silangjawi/data/bab3.dart';
import 'package:silangjawi/data/kandungan.dart';
import 'package:silangjawi/data/silang.dart';

void main() {
  test('setiap peringkat boleh disusun dalam grid 9 x 8', () {
    for (final p in senaraiPeringkat) {
      final s = susun([for (final k in p.kata) k.huruf]);
      expect(s, isNotNull, reason: 'Peringkat ${p.no} tidak dapat disusun');
      expect(s!.lajur, lessThanOrEqualTo(9));
      expect(s.baris, lessThanOrEqualTo(8));
      expect(s.letak, hasLength(p.kata.length));
      // Setiap huruf dalam grid sepadan dengan perkataannya.
      for (final l in s.letak) {
        final h = p.kata[l.kata].huruf;
        for (var i = 0; i < l.panjang; i++) {
          expect(s.huruf[l.sel[i]], h[i]);
        }
      }
    }
  });

  test('Bab 1 ada 15 peringkat dan semua perkataan PDF', () {
    expect(senaraiPeringkat, hasLength(peringkatBos));
    expect(senaraiPeringkat.last.no, peringkatBos);
    final semua = {for (final p in senaraiPeringkat) ...p.kata.map((k) => k.jawi)};
    for (final w in ['دأتس', 'ممينوم', 'مميليه', 'منظاهير', 'مڠوکوس', 'مڽوسو', 'سيواٴن', 'يقيني', 'ڤرکمبڠن', 'ڤکرجاٴن']) {
      expect(semua, contains(w));
    }
  });

  test('papan huruf besar muat 3 baris (≤ 18 huruf + padam)', () {
    for (final p in senaraiPeringkat.take(peringkatBos - 1)) {
      expect(papanHuruf(p.kata).length, lessThanOrEqualTo(18), reason: 'Peringkat ${p.no}');
    }
  });

  test('kuiz petir: 3 pilihan berbeza, jawapan betul dalam senarai', () {
    for (final q in senaraiSoalanPetir) {
      expect(q.pilihan, hasLength(3));
      expect(q.pilihan.toSet(), hasLength(3), reason: q.rumi);
      expect(q.betul, inInclusiveRange(0, 2));
    }
    // Jawapan yang sama dengan perkataan peringkat mesti dieja serupa.
    final semua = {for (final p in senaraiPeringkat) ...p.kata.map((k) => k.jawi)};
    for (final w in ['سيواٴن', 'بوکاٴن', 'بنتوان', 'ڤاکاين', 'سوکاٴي', 'ورناٴي', 'کهوجنن', 'ڤرمولاٴن']) {
      expect(semua, contains(w));
      expect(senaraiSoalanPetir.any((q) => q.pilihan[q.betul] == w), isTrue, reason: w);
    }
  });

  test('papan huruf mengandungi semua huruf jawapan', () {
    for (final p in senaraiPeringkat) {
      final papan = papanHuruf(p.kata);
      for (final k in p.kata) {
        for (final h in k.huruf) {
          expect(papan, contains(h));
        }
      }
    }
  });

  test('Bab 3: 15 peringkat kata serapan, semua muat dalam grid 11 x 10', () {
    expect(senaraiPeringkatBab3, hasLength(peringkatBosBab3));
    for (final p in senaraiPeringkatBab3) {
      expect(p.bab, 3);
      final s = susun([for (final k in p.kata) k.huruf], maxLajur: p.maxLajur, maxBaris: p.maxBaris);
      expect(s, isNotNull, reason: 'Bab 3 peringkat ${p.no} tidak dapat disusun');
      expect(s!.letak, hasLength(p.kata.length));
      for (final l in s.letak) {
        final h = p.kata[l.kata].huruf;
        for (var i = 0; i < l.panjang; i++) {
          expect(s.huruf[l.sel[i]], h[i]);
        }
      }
      // Papan kekunci: semua huruf jawapan, muat 3 baris.
      final papan = papanHuruf(p.kata);
      expect(papan.length, lessThanOrEqualTo(18), reason: 'Bab 3 peringkat ${p.no}');
      for (final k in p.kata) {
        for (final h in k.huruf) {
          expect(papan, contains(h));
        }
      }
    }
  });

  test('Bab 3: halangan lanun kecil ada jawapan betul yang unik', () {
    for (final q in senaraiHalanganBab3) {
      expect(q.pilihan.toSet(), hasLength(q.pilihan.length));
      expect(q.betul, inInclusiveRange(0, q.pilihan.length - 1));
    }
    expect(notaBab3, hasLength(11));
  });

  test('Bab 2: 15 peringkat diftong, vokal berganding & kata ganda, semua muat dalam grid', () {
    expect(senaraiPeringkatBab2, hasLength(peringkatBosBab2));
    for (final p in senaraiPeringkatBab2) {
      expect(p.bab, 2);
      final s = susun([for (final k in p.kata) k.huruf], maxLajur: p.maxLajur, maxBaris: p.maxBaris);
      expect(s, isNotNull, reason: 'Bab 2 peringkat ${p.no} tidak dapat disusun');
      expect(s!.letak, hasLength(p.kata.length));
      for (final l in s.letak) {
        final h = p.kata[l.kata].huruf;
        for (var i = 0; i < l.panjang; i++) {
          expect(s.huruf[l.sel[i]], h[i]);
        }
      }
      // Angka ٢ dan sempang tidak pernah menjadi titik silang.
      for (final e in s.milik.entries) {
        if (e.value.length > 1) expect(bolehSilang(s.huruf[e.key]!), isTrue, reason: 'Bab 2 peringkat ${p.no}');
      }
      final papan = papanHuruf(p.kata);
      expect(papan.length, lessThanOrEqualTo(18), reason: 'Bab 2 peringkat ${p.no}');
      for (final k in p.kata) {
        for (final h in k.huruf) {
          expect(papan, contains(h));
        }
      }
    }
  });

  test('Bab 2: halangan, nota dan kata ganda', () {
    for (final q in senaraiHalanganBab2) {
      expect(q.pilihan.toSet(), hasLength(q.pilihan.length));
      expect(q.betul, inInclusiveRange(0, q.pilihan.length - 1));
    }
    expect(notaBab2, hasLength(10));
    final semua = {for (final p in senaraiPeringkatBab2) ...p.kata.map((k) => k.jawi)};
    for (final w in ['ڤولاو', 'سوڠاي', 'امبوي', 'بواه', 'لاءوت', 'کوءيه', 'بوکو٢', 'برجالن-جالن', 'بواه-بواهن']) {
      expect(semua, contains(w));
    }
  });
}
