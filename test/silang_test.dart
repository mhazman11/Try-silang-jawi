import 'package:flutter_test/flutter_test.dart';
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
}
