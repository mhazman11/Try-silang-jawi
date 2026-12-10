// Cabaran kecil dalam Nota Ringkas (mod permainan "Kumpul Serpihan Peta").
//
// Setiap halaman nota mempunyai satu cabaran yang dibina terus daripada
// contoh nota itu sendiri (cth. 'د + اتس = دأتس'):
//   0 cantum – susun kepingan imbuhan + kata dasar menjadi perkataan,
//   1 pilih  – pilih ejaan Jawi yang betul (3 pilihan),
//   2 kad    – terbalikkan semua kad Rumi untuk melihat ejaan Jawi.
// Jawapan betul → satu serpihan peta.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../bunyi.dart';
import '../data/kandungan.dart';
import '../tema.dart';
import 'ui.dart';

enum JenisCabaran { cantum, pilih, kad }

class CabaranNota {
  const CabaranNota._(this.jenis, this.sasaran, this.rumi, this.bahagian, this.hasil, this.kepingan, this.pilihan);

  final JenisCabaran jenis;

  /// Indeks contoh yang diuji (−1 bagi kad: semua contoh).
  final int sasaran;
  final String rumi, hasil;
  final List<String> bahagian, kepingan, pilihan;

  /// Label contoh yang bukan perkataan (halaman pertama) → perkataan Rumi sebenar.
  static const _rumiGanti = {'دأتس': 'di atas', 'بنتوان': 'bantuan', 'ڤکرجاٴن': 'pekerjaan'};

  static (List<String>, String)? _hurai(String formula) {
    final i = formula.indexOf(' = ');
    if (i < 0) return null;
    final kiri = formula.substring(0, i).split(' + ').map((s) => s.trim()).toList();
    if (kiri.length < 2) return null;
    return (kiri, formula.substring(i + 3).trim());
  }

  /// Bahagian Jawi (belakang kad) bagi satu contoh.
  static String jawiContoh((String, String) c) => _hurai(c.$2)?.$2 ?? c.$2;

  static CabaranNota bina(List<Nota> semua, int halaman) {
    final n = semua[halaman];
    final rawak = math.Random(halaman * 31 + 7);
    final boleh = [
      for (var j = 0; j < n.contoh.length; j++)
        if (_hurai(n.contoh[j].$2) != null) j,
    ];
    final jenis = n.contoh.isEmpty ? JenisCabaran.kad : JenisCabaran.values[halaman % 3];
    if (jenis == JenisCabaran.kad) return CabaranNota._(jenis, -1, '', const [], '', const [], const []);
    if (boleh.isEmpty) return _binaPerkataan(semua, n, halaman, jenis, rawak);

    // Pilih contoh yang jawapannya tidak tertulis dalam teks nota (terang / ingat / formula).
    final mula = (halaman ~/ 3) % boleh.length;
    final calon = [for (var d = 0; d < boleh.length; d++) boleh[(mula + d) % boleh.length]];
    bool terdedah(int i) {
      final h = _hurai(n.contoh[i].$2)!.$2;
      return n.ingat.contains(h) || n.terang.contains(h) || n.formula.contains(h);
    }

    final j = calon.firstWhere((i) => !terdedah(i), orElse: () => calon.first);
    final (bahagian, hasil) = _hurai(n.contoh[j].$2)!;
    final rumi = _rumiGanti[hasil] ?? n.contoh[j].$1;

    if (jenis == JenisCabaran.cantum) {
      final lain = <String>{
        for (final m in semua)
          for (final c in m.contoh) ...?_hurai(c.$2)?.$1,
      }.difference(bahagian.toSet()).toList()
        ..shuffle(rawak);
      final kepingan = [...bahagian, ...lain.take(2)]..shuffle(rawak);
      return CabaranNota._(jenis, j, rumi, bahagian, hasil, kepingan, const []);
    }

    // Pilih: ejaan betul + kesilapan lazim (tidak gugur huruf / dijarakkan) + contoh lain.
    final pilihan = <String>{hasil, bahagian.join(), bahagian.join(' ')};
    for (final k in boleh) {
      if (pilihan.length >= 3) break;
      pilihan.add(_hurai(n.contoh[k].$2)!.$2);
    }
    final senarai = pilihan.take(3).toList()..shuffle(rawak);
    return CabaranNota._(jenis, j, rumi, bahagian, hasil, const [], senarai);
  }

  /// Label Rumi yang bersih: 'camp → kem' → 'kem', 'pisau (diftong)' → 'pisau'.
  static String _rumiBersih(String s) {
    final p = s.split('→').last;
    final k = p.indexOf('(');
    return (k > 0 ? p.substring(0, k) : p).trim();
  }

  /// Pecah perkataan Jawi kepada 2–3 kepingan (ikut tanda '-' jika ada).
  static List<String> _pecah(String w) {
    final d = w.indexOf('-');
    if (d > 0) return [w.substring(0, d), w.substring(d)];
    final h = w.runes.map(String.fromCharCode).toList();
    // Hamzah atas (ٴ) dan ء kekal bersama huruf sebelumnya.
    final unit = <String>[];
    for (final c in h) {
      if ((c == 'ٴ' || c == 'ء' || c == '٢') && unit.isNotEmpty) {
        unit[unit.length - 1] += c;
      } else {
        unit.add(c);
      }
    }
    if (unit.length < 2) return [w];
    final n = unit.length >= 5 ? 3 : 2;
    return [
      for (var i = 0; i < n; i++)
        unit.sublist((i * unit.length / n).round(), ((i + 1) * unit.length / n).round()).join(),
    ];
  }

  /// Cabaran bagi nota yang contohnya perkataan biasa (Bab 2 & 3): 'pulau' → 'ڤولاو'.
  static CabaranNota _binaPerkataan(List<Nota> semua, Nota n, int halaman, JenisCabaran jenis, math.Random rawak) {
    final len = n.contoh.length;
    final calon = [for (var d = 0; d < len; d++) ((halaman ~/ 3) + d) % len];
    bool sesuai(int i) {
      final w = n.contoh[i].$2;
      return !n.terang.contains(w) && !n.ingat.contains(w) && !n.formula.contains(w) && _pecah(w).length > 1;
    }

    final j = calon.firstWhere(sesuai, orElse: () => calon.first);
    final hasil = n.contoh[j].$2;
    final rumi = _rumiBersih(n.contoh[j].$1);

    if (jenis == JenisCabaran.cantum) {
      final bahagian = _pecah(hasil);
      final lain = <String>{
        for (final m in semua)
          for (final c in m.contoh) ..._pecah(c.$2),
      }.difference(bahagian.toSet()).where((s) => !s.contains('-') || hasil.contains('-')).toList()
        ..shuffle(rawak);
      final kepingan = [...bahagian, ...lain.take(2)]..shuffle(rawak);
      return CabaranNota._(jenis, j, rumi, bahagian, hasil, kepingan, const []);
    }

    // Pilih: ejaan betul + ejaan tanpa satu huruf vokal (kesilapan lazim) + contoh lain halaman ini.
    final pilihan = <String>{hasil};
    final v = hasil.indexOf(RegExp('[اوي]'), 1);
    if (v > 0) pilihan.add(hasil.substring(0, v) + hasil.substring(v + 1));
    for (var d = 1; d < len && pilihan.length < 3; d++) {
      pilihan.add(n.contoh[(j + d) % len].$2);
    }
    final senarai = pilihan.take(3).toList()..shuffle(rawak);
    return CabaranNota._(jenis, j, rumi, [hasil], hasil, const [], senarai);
  }
}

/// Kad cabaran di sebelah kanan nota.
class KadCabaran extends StatefulWidget {
  const KadCabaran({
    super.key,
    required this.cabaran,
    required this.contoh,
    required this.warna,
    required this.selesai,
    required this.onSelesai,
  });

  final CabaranNota cabaran;
  final List<(String, String)> contoh;
  final Color warna;
  final bool selesai;
  final VoidCallback onSelesai;

  @override
  State<KadCabaran> createState() => _KadCabaranState();
}

class _KadCabaranState extends State<KadCabaran> {
  /// Cantum: indeks kepingan dalam setiap slot (kanan → kiri).
  late List<int?> _slot = List.filled(widget.cabaran.bahagian.length, null);
  late final Set<int> _terbalik = widget.selesai ? {for (var i = 0; i < widget.contoh.length; i++) i} : {};
  String? _mesej;
  bool _salah = false;
  late bool _siap = widget.selesai;

  CabaranNota get c => widget.cabaran;

  void _berjaya() {
    if (_siap) return;
    setState(() {
      _siap = true;
      _mesej = null;
    });
    Bunyi.betul();
    widget.onSelesai();
  }

  void _cuba(String mesej) {
    Bunyi.kesan('batu_ketuk');
    setState(() {
      _mesej = mesej;
      _salah = true;
    });
  }

  // ---------- Cantum ----------
  void _letak(int kepingan, [int? slot]) {
    if (_siap) return;
    setState(() {
      _mesej = null;
      _slot = [for (final s in _slot) s == kepingan ? null : s];
      final i = slot ?? _slot.indexOf(null);
      if (i >= 0) _slot[i] = kepingan;
    });
  }

  void _semakCantum() {
    if (_slot.contains(null)) return setState(() => _mesej = 'Isi semua petak dahulu.');
    final jawapan = [for (final s in _slot) c.kepingan[s!]];
    if (jawapan.join('|') == c.bahagian.join('|')) {
      _berjaya();
    } else {
      _cuba(jawapan.toSet().containsAll(c.bahagian)
          ? 'Hampir! Imbuhan awalan di sebelah KANAN. Cuba susun semula.'
          : 'Belum tepat. Baca formula di kiri, kemudian cuba lagi.');
    }
  }

  Widget _cantum() {
    final kosong = c.kepingan.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Bina perkataan', style: Fon.rumi(14, c: W.kelabu)),
        Text(c.rumi, style: Fon.rumi(22, w: FontWeight.w800, h: 1.1)),
        const SizedBox(height: 10),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 6,
            children: [
              for (var i = 0; i < _slot.length; i++) ...[
                if (i > 0) Text('+', style: Fon.rumi(20, w: FontWeight.w800)),
                DragTarget<int>(
                  onAcceptWithDetails: (d) => _letak(d.data, i),
                  builder: (context, calon, _) => GestureDetector(
                    key: ValueKey('slot_$i'),
                    onTap: () => setState(() {
                      _slot[i] = null;
                      _mesej = null;
                    }),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 62),
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: calon.isNotEmpty ? W.kuningMuda : (_siap ? W.hijauMuda : const Color(0xFFFFF8E1)),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: _siap ? W.hijau : const Color(0xFF8A6D3B), width: _slot[i] == null ? 2.5 : 3),
                      ),
                      child: Center(
                          widthFactor: 1,
                          child: Text(_slot[i] == null ? '' : c.kepingan[_slot[i]!],
                              textDirection: TextDirection.rtl, style: Fon.jawi(24, h: 1.3, skala: false))),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_siap)
          _hasil()
        else ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var k = 0; k < kosong; k++)
                if (!_slot.contains(k))
                  Draggable<int>(
                    data: k,
                    feedback: Material(type: MaterialType.transparency, child: _kepingan(k, angkat: true)),
                    childWhenDragging: Opacity(opacity: 0.3, child: _kepingan(k)),
                    child: GestureDetector(key: ValueKey('kepingan_$k'), onTap: () => _letak(k), child: _kepingan(k)),
                  ),
            ],
          ),
          const SizedBox(height: 10),
          _butang('Semak', _semakCantum, const ValueKey('butang_semak_cabaran')),
        ],
      ],
    );
  }

  Widget _kepingan(int k, {bool angkat = false}) => Container(
        constraints: const BoxConstraints(minWidth: 50),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration:
            kotak(warna: angkat ? W.kuningMuda : Colors.white, radius: 10, sempadan: 2.5, bayang: angkat ? 5 : 3),
        child: Center(
          widthFactor: 1,
          child: Text(c.kepingan[k], textDirection: TextDirection.rtl, style: Fon.jawi(24, h: 1.3, skala: false)),
        ),
      );

  // ---------- Pilih ----------
  int? _jawab;

  Widget _pilih() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Ejaan Jawi yang betul bagi', style: Fon.rumi(14, c: W.kelabu)),
        Text(c.rumi, style: Fon.rumi(22, w: FontWeight.w800, h: 1.1)),
        const SizedBox(height: 10),
        for (var i = 0; i < c.pilihan.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Timbul(
              key: ValueKey('pilihan_$i'),
              width: double.infinity,
              height: 52,
              radius: 12,
              bayang: 3,
              warna: _siap && c.pilihan[i] == c.hasil
                  ? W.hijauMuda
                  : (_jawab == i ? const Color(0xFFFFD4D4) : Colors.white),
              onTap: _siap
                  ? null
                  : () {
                      setState(() => _jawab = i);
                      if (c.pilihan[i] == c.hasil) {
                        _berjaya();
                      } else {
                        _cuba(c.pilihan[i] == c.bahagian.join(' ')
                            ? 'Imbuhan ditulis BERSAMBUNG, tidak dijarakkan.'
                            : 'Belum tepat. Semak huruf yang gugur atau berubah.');
                      }
                    },
              child: Text(c.pilihan[i], textDirection: TextDirection.rtl, style: Fon.jawi(24, h: 1.3, skala: false)),
            ),
          ),
        if (_siap) _hasil(tunjukJawi: false),
      ],
    );
  }

  // ---------- Kad terbalik ----------
  Widget _kad() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Ketik setiap kad untuk melihat ejaan Jawi',
            textAlign: TextAlign.center, style: Fon.rumi(14, c: W.kelabu)),
        const SizedBox(height: 8),
        for (var i = 0; i < widget.contoh.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: GestureDetector(
              key: ValueKey('kad_$i'),
              onTap: () {
                if (_terbalik.contains(i)) return;
                Bunyi.kesan('buka_kunci', isipadu: 0.4);
                setState(() => _terbalik.add(i));
                if (_terbalik.length == widget.contoh.length) _berjaya();
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                transitionBuilder: (anak, anim) => AnimatedBuilder(
                  animation: anim,
                  child: anak,
                  builder: (context, a) => Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateX((1 - anim.value) * math.pi / 2),
                    child: a,
                  ),
                ),
                child: _terbalik.contains(i)
                    ? Container(
                        key: ValueKey('belakang_$i'),
                        height: 48,
                        alignment: Alignment.center,
                        decoration: kotak(warna: W.hijauMuda, radius: 12, sempadan: 2.5, bayang: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(widget.contoh[i].$1, style: Fon.rumi(13, c: W.hijau)),
                            const SizedBox(width: 10),
                            Text(CabaranNota.jawiContoh(widget.contoh[i]),
                                textDirection: TextDirection.rtl, style: Fon.jawi(22, h: 1.3, skala: false)),
                          ],
                        ),
                      )
                    : Container(
                        key: ValueKey('depan_$i'),
                        height: 48,
                        alignment: Alignment.center,
                        decoration: kotak(warna: widget.warna, radius: 12, sempadan: 2.5, bayang: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.help_outline_rounded, color: Colors.white, size: 20),
                            const SizedBox(width: 6),
                            Text(widget.contoh[i].$1, style: Fon.rumi(18, w: FontWeight.w800, c: Colors.white)),
                          ],
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _hasil({bool tunjukJawi = true}) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tunjukJawi)
            Text(c.hasil, textDirection: TextDirection.rtl, style: Fon.jawi(30, c: W.hijau, h: 1.4, skala: false)),
          Text('Betul! Serpihan peta diperoleh', style: Fon.rumi(15, w: FontWeight.w800, c: W.hijau)),
        ],
      );

  Widget _butang(String teks, VoidCallback onTap, Key key) => Timbul(
        key: key,
        width: 150,
        height: 46,
        radius: 14,
        warna: W.kuning,
        onTap: onTap,
        child: Text(teks, style: Fon.rumi(18, w: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    final (label, ikon) = switch (c.jenis) {
      JenisCabaran.cantum => ('CABARAN · CANTUM KEPINGAN', Icons.extension_rounded),
      JenisCabaran.pilih => ('CABARAN · PILIH EJAAN', Icons.quiz_rounded),
      JenisCabaran.kad => ('CABARAN · KAD TERBALIK', Icons.style_rounded),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: kotak(warna: Colors.white, radius: 18, sempadan: 3, garis: widget.warna),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(ikon, size: 18, color: widget.warna),
                const SizedBox(width: 6),
                Expanded(child: Text(label, style: Fon.rumi(12, w: FontWeight.w800, c: widget.warna))),
                if (_siap) const Icon(Icons.check_circle_rounded, color: W.hijau, size: 22),
              ],
            ),
            const SizedBox(height: 6),
            switch (c.jenis) {
              JenisCabaran.cantum => _cantum(),
              JenisCabaran.pilih => _pilih(),
              JenisCabaran.kad => _kad(),
            },
            if (_mesej != null) ...[
              const SizedBox(height: 6),
              Text(_mesej!,
                  key: const ValueKey('mesej_cabaran'),
                  textAlign: TextAlign.center,
                  style: Fon.rumi(14, w: FontWeight.w700, c: _salah ? W.merah : W.kelabu)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Beg serpihan peta di kaki nota: satu serpihan bagi setiap halaman
/// (emas = diperoleh, berbingkai tebal = halaman semasa). Ketik untuk melompat.
class BegSerpihan extends StatelessWidget {
  const BegSerpihan({super.key, required this.jumlah, required this.dapat, required this.semasa, this.onTap});

  final int jumlah, semasa;
  final Set<int> dapat;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Serpihan peta ${dapat.length} daripada $jumlah',
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
        decoration: kotak(warna: W.krim, radius: 12, sempadan: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map_rounded, size: 20, color: W.coklat),
            const SizedBox(width: 6),
            for (var i = 0; i < jumlah; i++)
              GestureDetector(
                onTap: onTap == null ? null : () => onTap!(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.elasticOut,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  width: dapat.contains(i) ? 15 : 13,
                  height: dapat.contains(i) ? 20 : 16,
                  decoration: BoxDecoration(
                    color: dapat.contains(i) ? W.emas : const Color(0xFFE9DCC0),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: i == semasa ? W.oren : W.dakwat, width: i == semasa ? 3 : 1.5),
                  ),
                ),
              ),
            const SizedBox(width: 6),
            Text('${dapat.length}/$jumlah',
                key: const ValueKey('kiraan_serpihan'), style: Fon.rumi(14, w: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

/// Animasi akhir: serpihan bercantum menjadi peta penuh.
class PopPetaTerbuka extends StatefulWidget {
  const PopPetaTerbuka({super.key, required this.gambar, required this.jumlah});

  final String gambar;
  final int jumlah;

  @override
  State<PopPetaTerbuka> createState() => _PopPetaTerbukaState();
}

class _PopPetaTerbukaState extends State<PopPetaTerbuka> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Peta menyusut ikut tinggi skrin (telefon mendatar) supaya pop up tidak melimpah.
    final kurang = 470 - MediaQuery.sizeOf(context).height;
    final tinggi = (236.0 - math.max(0.0, kurang)).clamp(110.0, 236.0), lebar = tinggi * 420 / 236;
    // Bahagikan gambar kepada baris; setiap baris dipenuhi sepenuhnya supaya peta lengkap tanpa ruang kosong.
    final baris = widget.jumlah <= 4 ? 1 : (widget.jumlah <= 8 ? 2 : 3);
    final asas = widget.jumlah ~/ baris, lebih = widget.jumlah % baris;
    final lajur = asas + (lebih > 0 ? 1 : 0); // grid asas; baris pendek dicantum ikut garis grid
    final kotakKeping = <Rect>[];
    for (var r = 0; r < baris; r++) {
      final n = asas + (r < lebih ? 1 : 0);
      for (var c = 0; c < n; c++) {
        final a = (c * lajur / n).round(), b = ((c + 1) * lajur / n).round();
        kotakKeping
            .add(Rect.fromLTRB(a * lebar / lajur, r * tinggi / baris, b * lebar / lajur, (r + 1) * tinggi / baris));
      }
    }
    final rawak = math.Random(3);
    final mula = [
      for (var i = 0; i < widget.jumlah; i++) Offset(rawak.nextDouble() * 500 - 250, rawak.nextDouble() * 300 - 150),
    ];
    return PopUp(
      lebar: 500,
      warna: W.kuningPucat,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Peta Terbuka!', style: Fon.rumi(32, w: FontWeight.w800, c: W.coklat)),
          Text('Kamu membaca semua nota dan mengumpul ${widget.jumlah} serpihan peta.',
              textAlign: TextAlign.center, style: Fon.rumi(15, w: FontWeight.w600)),
          const SizedBox(height: 10),
          SizedBox(
            width: lebar,
            height: tinggi,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < widget.jumlah; i++)
                    () {
                      final k = kotakKeping[i];
                      // Setiap serpihan bermula sedikit lewat daripada sebelumnya.
                      final t = Curves.easeOutBack
                          .transform(((_c.value - i * (0.4 / math.max(1, widget.jumlah - 1))) / 0.6).clamp(0.0, 1.0));
                      final o = Offset.lerp(mula[i], Offset.zero, t)!;
                      return Positioned(
                        left: k.left + o.dx,
                        top: k.top + o.dy,
                        width: k.width,
                        height: k.height,
                        child: Transform.rotate(
                          angle: (1 - t) * (i.isEven ? 0.5 : -0.5),
                          child: Container(
                            foregroundDecoration:
                                BoxDecoration(border: Border.all(color: W.dakwat.withValues(alpha: 1 - t), width: 1.5)),
                            child: ClipRect(
                              child: OverflowBox(
                                maxWidth: lebar,
                                maxHeight: tinggi,
                                alignment: Alignment.topLeft,
                                child: Transform.translate(
                                  offset: -k.topLeft,
                                  child: Image.asset(widget.gambar, width: lebar, height: tinggi, fit: BoxFit.cover),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Timbul(
            key: const ValueKey('butang_peta_terbuka'),
            width: 220,
            height: 54,
            radius: 16,
            warna: W.hijau,
            onTap: () => Navigator.of(context).pop(),
            child: Text('Ke Peta!', style: Fon.rumi(22, w: FontWeight.w800, c: Colors.white)),
          ),
        ],
      ),
    );
  }
}
