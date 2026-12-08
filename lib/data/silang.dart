// Penjana susunan silang kata. Lajur dikira dari KANAN (tulisan Jawi),
// jadi perkataan mendatar dibaca dari lajur 0 ke kiri.

typedef Sel = (int, int);

class Letak {
  const Letak(this.kata, this.r, this.c, this.menegak, this.panjang, this.no);

  final int kata, r, c, panjang, no;
  final bool menegak;

  List<Sel> get sel => [for (var i = 0; i < panjang; i++) (r + (menegak ? i : 0), c + (menegak ? 0 : i))];
}

class Susunan {
  Susunan(this.baris, this.lajur, this.letak, this.huruf);

  final int baris, lajur;
  final List<Letak> letak;
  final Map<Sel, String> huruf;

  late final Map<Sel, List<int>> milik = () {
    final m = <Sel, List<int>>{};
    for (final l in letak) {
      for (final s in l.sel) {
        (m[s] ??= []).add(l.kata);
      }
    }
    return m;
  }();

  late final Map<Sel, int> nombor = {for (final l in letak) (l.r, l.c): l.no};

  Letak letakKata(int k) => letak.firstWhere((l) => l.kata == k);
}

/// Angka ٢ dan tanda sempang (kata ganda) tidak dijadikan titik silang.
bool bolehSilang(String h) => h != '٢' && h != '-';

/// Susun perkataan supaya setiap satu bersilang dengan yang lain.
/// Pulangkan susunan paling padat, atau null jika tidak muat.
Susunan? susun(List<List<String>> kata, {int maxLajur = 9, int maxBaris = 8}) {
  Susunan? terbaik;
  var luasTerbaik = 1 << 30;

  for (final urutan in _permutasi(List.generate(kata.length, (i) => i))) {
    final g = <Sel, String>{};
    final arah = <Sel, Set<bool>>{};
    final tempat = <int, (int, int, bool)>{};

    void pasang(int k, int r, int c, bool turun) {
      final w = kata[k];
      for (var i = 0; i < w.length; i++) {
        final s = (r + (turun ? i : 0), c + (turun ? 0 : i));
        g[s] = w[i];
        (arah[s] ??= <bool>{}).add(turun);
      }
      tempat[k] = (r, c, turun);
    }

    pasang(urutan.first, 0, 0, false);
    var ok = true;
    for (final k in urutan.skip(1)) {
      final w = kata[k];
      (int, int, bool)? pilih;
      var skor = 1 << 30;
      for (final e in g.entries.toList()) {
        final d = arah[e.key]!;
        if (d.length != 1) continue;
        final turun = !d.first;
        for (var i = 0; i < w.length; i++) {
          if (w[i] != e.value || !bolehSilang(w[i])) continue;
          final r0 = e.key.$1 - (turun ? i : 0);
          final c0 = e.key.$2 - (turun ? 0 : i);
          if (!_boleh(g, arah, w, r0, c0, turun)) continue;
          final sk = _luas(g.keys, w.length, r0, c0, turun);
          if (sk < skor) {
            skor = sk;
            pilih = (r0, c0, turun);
          }
        }
      }
      if (pilih == null) {
        ok = false;
        break;
      }
      pasang(k, pilih.$1, pilih.$2, pilih.$3);
    }
    if (!ok) continue;

    final rs = g.keys.map((s) => s.$1), cs = g.keys.map((s) => s.$2);
    final minR = rs.reduce((a, b) => a < b ? a : b), maxR = rs.reduce((a, b) => a > b ? a : b);
    final minC = cs.reduce((a, b) => a < b ? a : b), maxC = cs.reduce((a, b) => a > b ? a : b);
    final baris = maxR - minR + 1, lajur = maxC - minC + 1;
    if (baris > maxBaris || lajur > maxLajur) continue;
    final luas = baris * lajur;
    if (luas >= luasTerbaik) continue;

    // Nombor petunjuk: ikut baris, kemudian dari kanan ke kiri.
    final mula = tempat.values.map((t) => (t.$1 - minR, t.$2 - minC)).toSet().toList()
      ..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
    final letak = <Letak>[
      for (final e in tempat.entries)
        Letak(e.key, e.value.$1 - minR, e.value.$2 - minC, e.value.$3, kata[e.key].length,
            mula.indexOf((e.value.$1 - minR, e.value.$2 - minC)) + 1),
    ]..sort((a, b) => a.kata.compareTo(b.kata));
    luasTerbaik = luas;
    terbaik = Susunan(baris, lajur, letak, {for (final e in g.entries) (e.key.$1 - minR, e.key.$2 - minC): e.value});
  }
  return terbaik;
}

bool _boleh(Map<Sel, String> g, Map<Sel, Set<bool>> arah, List<String> w, int r0, int c0, bool turun) {
  final dr = turun ? 1 : 0, dc = turun ? 0 : 1;
  if (g.containsKey((r0 - dr, c0 - dc))) return false;
  if (g.containsKey((r0 + dr * w.length, c0 + dc * w.length))) return false;
  var silang = 0;
  for (var k = 0; k < w.length; k++) {
    final s = (r0 + dr * k, c0 + dc * k);
    final ada = g[s];
    if (ada != null) {
      if (ada != w[k] || !bolehSilang(ada) || arah[s]!.contains(turun)) return false;
      silang++;
    } else {
      final jiran = turun ? [(s.$1, s.$2 - 1), (s.$1, s.$2 + 1)] : [(s.$1 - 1, s.$2), (s.$1 + 1, s.$2)];
      if (jiran.any(g.containsKey)) return false;
    }
  }
  return silang > 0;
}

int _luas(Iterable<Sel> sel, int panjang, int r0, int c0, bool turun) {
  var minR = r0, maxR = r0 + (turun ? panjang - 1 : 0), minC = c0, maxC = c0 + (turun ? 0 : panjang - 1);
  for (final s in sel) {
    if (s.$1 < minR) minR = s.$1;
    if (s.$1 > maxR) maxR = s.$1;
    if (s.$2 < minC) minC = s.$2;
    if (s.$2 > maxC) maxC = s.$2;
  }
  return (maxR - minR + 1) * (maxC - minC + 1);
}

Iterable<List<int>> _permutasi(List<int> xs) sync* {
  if (xs.length <= 1) {
    yield xs;
    return;
  }
  for (var i = 0; i < xs.length; i++) {
    final baki = [...xs]..removeAt(i);
    for (final p in _permutasi(baki)) {
      yield [xs[i], ...p];
    }
  }
}
