import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/bab2.dart';
import '../data/bab3.dart';
import '../data/kandungan.dart';
import '../data/silang.dart';
import '../bunyi.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/cuaca.dart';
import '../widgets/grid_silang.dart';
import '../widgets/haiwan_bab2.dart';
import '../widgets/panel_petunjuk.dart';
import '../widgets/ui.dart';
import 'halangan.dart';
import 'lawan_bos.dart';
import 'lawan_gurita.dart';
import 'lawan_kelawar.dart';

enum _Pop { tiada, betul, salah, kalah, menang }

/// Skrin permainan silang kata untuk peringkat 1–14.
class SkrinPermainan extends StatefulWidget {
  const SkrinPermainan({super.key, required this.peringkat});

  final Peringkat peringkat;

  @override
  State<SkrinPermainan> createState() => _SkrinPermainanState();
}

class _SkrinPermainanState extends State<SkrinPermainan> with TickerProviderStateMixin {
  late Susunan _susunan;
  late LogikSilang _logik;
  late List<String> _papan;
  int _nyawa = 3;

  /// Jam randik peringkat (berhenti semasa pop-up & skrin halangan).
  final _saat = ValueNotifier<int>(0);
  Timer? _jam;
  _Pop _pop = _Pop.tiada;
  int? _kataTerakhir;
  Set<Sel> _salah = {};
  bool _halanganSelesai = false;

  // ---------- Cuaca & cabaran tahap ----------
  late final Cuaca _cuaca = cuacaBab(p.bab, p.tahap);
  final _rawak = Random();

  bool get _bab2 => p.bab == 2;
  bool get _bab3 => p.bab == 3;

  /// Bab 2: serbuan lahar / kelawar / monyet yang sedang dilukis.
  JenisSerbuan _jenisSerbuan = JenisSerbuan.lahar;
  List<Offset> _sasaranSerbuan = const [];
  int _serbuan = 0;

  /// Huruf dihalang pada papan kekunci (Bab 1 Tahap 2: ais, Kota Teknologi:
  /// kekunci rosak, Padang Pasir: pasir) → ketukan berbaki.
  bool get _adaHalangKekunci =>
      const {Cuaca.salji, Cuaca.elektrik, Cuaca.pasir, Cuaca.gunung, Cuaca.hutan}.contains(_cuaca);
  GayaHalang get _gayaHalang => switch (_cuaca) {
        Cuaca.elektrik => GayaHalang.rosak,
        Cuaca.pasir => GayaHalang.pasir,
        Cuaca.gunung => GayaHalang.batu,
        Cuaca.hutan => GayaHalang.monyet,
        _ => GayaHalang.ais,
      };
  int get _ketukanHalang => _cuaca == Cuaca.salji || _cuaca == Cuaca.gunung ? 3 : 2;

  /// Gunung Berapi & Gua Kelawar: gangguan datang setiap kali meter penuh.
  bool get _adaMeter => _cuaca == Cuaca.ribut || _cuaca == Cuaca.gunung || _cuaca == Cuaca.gua;

  /// Pulau Menara Jam: petak yang ditutup kabus (ketik untuk lap).
  Set<Sel> _kabus = {};

  /// Tahap 2: huruf beku → ketukan berbaki.
  Map<String, int> _beku = {};
  Set<String> _pecah = {};
  String? _amaran;
  Timer? _tutupAmaran;

  /// Tahap 3: huruf disambar petir, meter sambaran seterusnya dan kuiz.
  Set<String> _disambar = {};
  int _kilat = 0;
  Offset _sasaranKilat = Offset.zero;
  SoalanPetir? _kuiz;
  String? _hurufKuiz;
  String _mesejKuiz = '';
  late final AnimationController _meter = AnimationController(vsync: this, duration: const Duration(seconds: 18))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _sambar();
    });
  late final AnimationController _gegar = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  late final AnimationController _gegarKuiz =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 400));

  Peringkat get p => widget.peringkat;

  /// Halangan muncul di peringkat 3 dan 9 (Bab 3: 4 dan 9) – penanda kuning pada peta.
  Map<int, int> get _halangan =>
      switch (p.bab) { 2 => peringkatHalanganBab2, 3 => peringkatHalanganBab3, _ => peringkatHalangan };
  bool get _adaHalangan => _halangan.containsKey(p.no);

  @override
  void initState() {
    super.initState();
    _mula();
    Bunyi.suasana(bunyiCuaca(_cuaca), pemilik: this);
    _jam = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _pop != _Pop.tiada) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      _saat.value++;
    });
  }

  @override
  void dispose() {
    Bunyi.lepasSuasana(this);
    _jam?.cancel();
    _saat.dispose();
    _tutupAmaran?.cancel();
    _meter.dispose();
    _gegar.dispose();
    _gegarKuiz.dispose();
    super.dispose();
  }

  void _mula() {
    final kata = [for (final k in p.kata) k.huruf];
    _susunan = susun(kata, maxLajur: p.maxLajur, maxBaris: p.maxBaris)!;
    _logik = LogikSilang(_susunan, kata)..seterusnya();
    _papan = papanHuruf(p.kata);
    _nyawa = 3;
    _saat.value = 0;
    _pop = _Pop.tiada;
    _salah = {};
    _halanganSelesai = false;
    _beku = {};
    _pecah = {};
    _disambar = {};
    _kabus = {};
    _kuiz = null;
    if (_adaHalangKekunci) {
      _bekukan(switch (_cuaca) { Cuaca.elektrik || Cuaca.hutan => 2, Cuaca.gunung => 1, _ => 3 }, amaran: false);
    }
    if (_cuaca == Cuaca.kabus) _tutupKabus(5, amaran: false);
    if (_cuaca == Cuaca.gua) _tutupKabus(3, amaran: false);
    if (_adaMeter) _meter.forward(from: 0);
  }

  /// Pulau Menara Jam: kabus menutup [n] petak kosong.
  void _tutupKabus(int n, {bool amaran = true}) {
    final calon = [
      for (final e in _susunan.milik.entries)
        if (!_logik.isian.containsKey(e.key) && !_kabus.contains(e.key)) e.key,
    ]..shuffle(_rawak);
    _kabus = {..._kabus, ...calon.take(n)};
    if (amaran && calon.isNotEmpty) {
      _tunjukAmaran(_cuaca == Cuaca.gua
          ? 'Kelawar menyerbu! ${min(n, calon.length)} petak dihinggapi kelawar.'
          : 'Kabus tebal! ${min(n, calon.length)} petak ditutup kabus.');
    }
  }

  /// Petak seterusnya yang akan diisi dalam perkataan aktif.
  Sel? get _petakSeterusnya {
    final k = _logik.aktif;
    if (k == null) return null;
    for (final s in _logik.selKata(k)) {
      if (!_logik.isian.containsKey(s)) return s;
    }
    return null;
  }

  void _tekanSel(Sel s) {
    if (_kabus.contains(s)) {
      setState(() => _kabus = {..._kabus}..remove(s));
      Bunyi.kesan(_cuaca == Cuaca.gua ? 'kelawar' : 'buka_kunci', isipadu: 0.5);
      return;
    }
    setState(() {
      _salah = {};
      _logik.tekanSel(s);
    });
  }

  /// Huruf daripada perkataan yang belum siap dan ada pada papan huruf.
  List<String> _hurufPenting() {
    final semua = <String>{
      for (var k = 0; k < p.kata.length; k++)
        if (!_logik.siap.contains(k)) ...p.kata[k].huruf,
    };
    return [
      for (final h in _papan)
        if (semua.contains(h)) h
    ];
  }

  /// Tahap 2: angin sejuk membekukan [n] huruf (perlu 3 ketukan untuk pecah).
  void _bekukan(int n, {bool amaran = true}) {
    final calon = _hurufPenting()..removeWhere(_beku.containsKey);
    calon.shuffle(_rawak);
    final pilih = calon.take(n).toList();
    for (final h in pilih) {
      _beku[h] = _ketukanHalang;
    }
    if (amaran && pilih.isNotEmpty && _cuaca == Cuaca.hutan) {
      _serbu(JenisSerbuan.monyet, [for (final h in pilih) _letakKekunci(h)]);
      Bunyi.kesan('monyet');
    }
    if (amaran && calon.isNotEmpty) {
      final m = min(n, calon.length);
      _tunjukAmaran(switch (_cuaca) {
        Cuaca.elektrik => 'Litar pintas! $m kekunci rosak.',
        Cuaca.pasir => 'Ribut pasir! $m huruf tertimbus.',
        Cuaca.hutan => 'Monyet nakal! $m huruf diduduki monyet.',
        _ => 'Angin sejuk bertiup! $m huruf membeku.',
      });
    }
  }

  void _serbu(JenisSerbuan jenis, List<Offset> sasaran) {
    _jenisSerbuan = jenis;
    _sasaranSerbuan = sasaran;
    _serbuan++;
  }

  /// Gunung Berapi: lahar menyembur ke 2 huruf, kemudian keras menjadi batu.
  void _letus() {
    final calon = _hurufPenting()..removeWhere(_beku.containsKey);
    if (calon.isEmpty || _beku.length >= 4) return;
    calon.shuffle(_rawak);
    final pilih = calon.take(2).toList();
    setState(() => _serbu(JenisSerbuan.lahar, [for (final h in pilih) _letakKekunci(h)]));
    _gegar.forward(from: 0);
    Bunyi.kesan('lahar');
    Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        for (final h in pilih) {
          _beku[h] = _ketukanHalang;
        }
        _tunjukAmaran('Gunung meletus! ${pilih.length} huruf disimbah lahar & jadi batu.');
      });
    });
  }

  /// Gua Kelawar: sekawan kelawar hinggap pada 2 petak kosong.
  void _kawanan() {
    if (_kabus.length >= 5) return;
    setState(() {
      _serbu(JenisSerbuan.kelawar, const [Offset(200, 220), Offset(290, 300)]);
      _tutupKabus(2);
    });
    Bunyi.kesan('kelawar');
  }

  void _tunjukAmaran(String s) {
    _amaran = s;
    _tutupAmaran?.cancel();
    _tutupAmaran = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _amaran = null);
    });
  }

  void _ketukAis(String h) {
    final baki = (_beku[h] ?? 1) - 1;
    setState(() {
      final ais = _cuaca == Cuaca.salji;
      final batu = _cuaca == Cuaca.gunung;
      if (baki > 0) {
        _beku[h] = baki;
        Bunyi.kesan(batu ? 'batu_ketuk' : 'ais_ketuk', isipadu: ais || batu ? 1 : 0.6);
      } else {
        _beku.remove(h);
        _pecah = {..._pecah, h};
        Bunyi.kesan(ais ? 'ais_pecah' : (batu ? 'batu_pecah' : (_cuaca == Cuaca.hutan ? 'monyet' : 'buka_kunci')));
        Timer(const Duration(milliseconds: 700), () {
          if (mounted) setState(() => _pecah = {..._pecah}..remove(h));
        });
      }
    });
  }

  /// Tahap 3: petir menyambar satu huruf perkataan aktif apabila meter penuh.
  void _sambar() {
    if (!mounted) return;
    final sedia = _pop == _Pop.tiada && _kuiz == null && (ModalRoute.of(context)?.isCurrent ?? true);
    if (_cuaca != Cuaca.ribut) {
      if (sedia) _cuaca == Cuaca.gunung ? _letus() : _kawanan();
      _meter.forward(from: 0);
      return;
    }
    if (sedia && _disambar.length < 2) {
      final aktif = _logik.aktif;
      var calon = [
        for (final h in _papan)
          if (aktif != null && p.kata[aktif].huruf.contains(h) && !_disambar.contains(h)) h,
      ];
      if (calon.isEmpty) calon = _hurufPenting()..removeWhere(_disambar.contains);
      if (calon.isNotEmpty) {
        final h = calon[_rawak.nextInt(calon.length)];
        setState(() {
          _disambar = {..._disambar, h};
          _kilat++;
          _sasaranKilat = _letakKekunci(h);
        });
        _gegar.forward(from: 0);
        Bunyi.kesan('guruh');
      }
    }
    _meter.forward(from: 0);
  }

  /// Pusat kekunci [h] dalam koordinat pentas (ikut susunan Wrap dalam PapanHuruf).
  Offset _letakKekunci(String h) {
    const s = 56.0, sp = 6.0, lebar = 450.0, kiri = 494.0, bawah = 540.0 - 14 - 50 - 10;
    final lebarItem = [for (final _ in _papan) s, s * 1.8];
    final baris = <List<int>>[[]];
    var w = 0.0;
    for (var i = 0; i < lebarItem.length; i++) {
      final x = lebarItem[i];
      final perlu = baris.last.isEmpty ? x : w + sp + x;
      if (perlu > lebar) {
        baris.add([i]);
        w = x;
      } else {
        baris.last.add(i);
        w = perlu;
      }
    }
    final atas = bawah - baris.length * s - (baris.length - 1) * sp;
    final idx = _papan.indexOf(h);
    for (var r = 0; r < baris.length; r++) {
      final row = baris[r];
      if (!row.contains(idx)) continue;
      final jumlah = row.fold<double>(0, (a, i) => a + lebarItem[i]) + sp * (row.length - 1);
      var x = kiri + lebar - (lebar - jumlah) / 2;
      for (final i in row) {
        if (i == idx) return Offset(x - lebarItem[i] / 2, atas + r * (s + sp) + s / 2);
        x -= lebarItem[i] + sp;
      }
    }
    return const Offset(720, 380);
  }

  void _bukaKuiz(String h) {
    setState(() {
      _hurufKuiz = h;
      _kuiz = senaraiSoalanPetir[_rawak.nextInt(senaraiSoalanPetir.length)];
      _mesejKuiz = '';
    });
  }

  void _jawabKuiz(int i) {
    final q = _kuiz!;
    if (i == q.betul) {
      final h = _hurufKuiz!;
      setState(() {
        _disambar = {..._disambar}..remove(h);
        _kuiz = null;
      });
      Bunyi.kesan('buka_kunci');
    } else {
      setState(() => _mesejKuiz = 'Belum tepat! ${q.tip}');
      _gegarKuiz.forward(from: 0);
    }
  }

  void _taip(String h) {
    if (_pop != _Pop.tiada || _kuiz != null) return;
    if (_beku.containsKey(h)) return _ketukAis(h);
    if (_disambar.contains(h)) return _bukaKuiz(h);
    final seterusnya = _petakSeterusnya;
    if (seterusnya != null && _kabus.contains(seterusnya)) {
      _tunjukAmaran(_cuaca == Cuaca.gua
          ? 'Ada kelawar di petak itu! Ketik petak untuk halau dahulu.'
          : 'Petak itu ditutup kabus. Ketik petak untuk lap dahulu.');
      setState(() {});
      return;
    }
    setState(() {
      _salah = {};
      _logik.taip(h);
    });
  }

  void _padam() {
    if (_pop != _Pop.tiada) return;
    setState(() {
      _salah = {};
      _logik.padam();
    });
  }

  /// Petunjuk huruf: masa ditambah [dendaPetunjuk] saat.
  void _petunjuk() {
    if (_logik.aktif == null) return;
    setState(() {
      if (_logik.petunjuk()) _saat.value += dendaPetunjuk;
    });
  }

  void _semak() {
    final k = _logik.aktif;
    if (k == null) return;
    if (!_logik.penuh(k)) {
      _pesan('Isi semua petak perkataan ini dahulu.');
      return;
    }
    final hasil = _logik.semak();
    setState(() {
      _kataTerakhir = k;
      if (hasil.betul) {
        _pop = _Pop.betul;
        Bunyi.betul();
      } else {
        _salah = hasil.salah;
        _nyawa--;
        _pop = _nyawa <= 0 ? _Pop.kalah : _Pop.salah;
        Bunyi.salah();
      }
    });
  }

  Future<void> _teruskan() async {
    setState(() => _pop = _Pop.tiada);
    if (_logik.semuaSiap) {
      KemajuanScope.baca(context).tamatPeringkat(p.no, _saat.value, bab: p.bab);
      setState(() => _pop = _Pop.menang);
      return;
    }
    _logik.seterusnya();
    // Setiap perkataan betul: cabaran pulau / tahap datang semula.
    if (_adaHalangKekunci && _cuaca != Cuaca.gunung) _bekukan(_cuaca == Cuaca.elektrik ? 1 : 2);
    if (_cuaca == Cuaca.kabus) _tutupKabus(3);
    if (_cuaca == Cuaca.gua) _tutupKabus(2);
    if (_adaHalangan && !_halanganSelesai && _logik.siap.length == 2) {
      _halanganSelesai = true;
      final i = _halangan[p.no]!;
      await pergi<bool>(
        context,
        switch (p.bab) {
          2 => SkrinHalangan(
              soalan: senaraiHalanganBab2[i],
              tajuk: 'Kelawar Penjaga!',
              cerita: 'Kelawar penjaga menghalang laluan. Pilih ejaan yang betul untuk menghalaunya!',
              lulus: 'Hebat! Kelawar penjaga terbang pergi.',
            ),
          3 => SkrinHalangan(
              soalan: senaraiHalanganBab3[i],
              tajuk: 'Lanun Kecil!',
              cerita: 'Bot lanun kecil menghalang laluan kapal. Pilih ejaan yang betul untuk mengusirnya!',
              lulus: 'Hebat! Lanun kecil melarikan diri.',
            ),
          _ => SkrinHalangan(soalan: senaraiHalangan[i]),
        },
      );
      if (!mounted) return;
    }
    setState(() {});
  }

  void _baiki() {
    setState(() {
      _logik.buangSalah(_salah);
      _salah = {};
      _pop = _Pop.tiada;
    });
  }

  /// Peringkat selepas ini ialah bos (Istana Lanun / Raksasa Gurita).
  bool get _seterusnyaBos =>
      p.no + 1 >= switch (p.bab) { 2 => peringkatBosBab2, 3 => peringkatBosBab3, _ => peringkatBos };

  /// Terus ke peringkat seterusnya tanpa kembali ke peta.
  void _keSeterusnya() {
    final Widget skrin;
    if (_seterusnyaBos) {
      skrin =
          switch (p.bab) { 2 => const SkrinLawanKelawar(), 3 => const SkrinLawanGurita(), _ => const SkrinLawanBos() };
    } else {
      final senarai = switch (p.bab) { 2 => senaraiPeringkatBab2, 3 => senaraiPeringkatBab3, _ => senaraiPeringkat };
      skrin = SkrinPermainan(peringkat: senarai[p.no]);
    }
    pergi(context, skrin, ganti: true);
  }

  void _pesan(String s) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 2), content: Text(s, style: Fon.rumi(16, c: Colors.white))));
  }

  @override
  Widget build(BuildContext context) {
    final kem = KemajuanScope.of(context);
    final aktif = _logik.aktif;
    return Pentas(
      latar: latarCuaca(_cuaca),
      lapisan: KesanCuaca(cuaca: _cuaca, kilat: _kilat),
      child: AnimatedBuilder(
        animation: _gegar,
        builder: (context, anak) {
          final v = _gegar.value;
          final g = _gegar.isAnimating ? (1 - v) * 7 : 0.0;
          return Transform.translate(offset: Offset(sin(v * pi * 9) * g, cos(v * pi * 7) * g * 0.6), child: anak);
        },
        child: Stack(
          children: [
            // Bar atas.
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  const ButangKembali(label: 'Kembali ke peta'),
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 20,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Pil(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Peringkat ${p.no} / $peringkatBos · ${p.namaTahap}',
                                style: Fon.rumi(17, w: FontWeight.w800, h: 1.1)),
                            Text(p.fokus, style: Fon.rumi(13, w: FontWeight.w700, c: W.oren, h: 1.15)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  PilMasa(saat: _saat),
                  const SizedBox(width: 8),
                  Pil(child: BarisHati(nyawa: _nyawa)),
                  const SizedBox(width: 8),
                  PilBintang(bintang: kem.bintang),
                ],
              ),
            ),
            // Grid.
            Positioned(
              top: 68,
              left: 16,
              width: 462,
              bottom: 14,
              child: Container(
                decoration: kotak(warna: W.krimPutih, radius: 22, sempadan: 3.5, bayang: 6),
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: GridSilang(
                          susunan: _susunan,
                          isian: _logik.isian,
                          siap: _logik.siap,
                          aktif: aktif,
                          salah: _salah,
                          // Ruang dalam kad: 462 − 2×14 padding − 2×3.5 garis = 427.
                          lebarMaks: 420,
                          tinggiMaks: 340,
                          saizMaks: 50,
                          tutup: _kabus,
                          gayaTutup: _cuaca == Cuaca.gua ? GayaTutup.kelawar : GayaTutup.kabus,
                          onTapSel: _tekanSel,
                        ),
                      ),
                    ),
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: kotak(warna: W.kuningPucat, radius: 14, sempadan: 2),
                      child: Row(
                        children: [
                          Text('Ejaan kamu:', style: Fon.rumi(15)),
                          const Spacer(),
                          if (aktif != null)
                            Text(_logik.ejaan(aktif).isEmpty ? '…' : _logik.ejaan(aktif),
                                textDirection: TextDirection.rtl, style: Fon.jawi(26, h: 1.5, skala: false)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Petunjuk + papan huruf.
            Positioned(
              top: 68,
              left: 494,
              right: 16,
              bottom: 14,
              child: Column(
                children: [
                  PanelPetunjuk(
                    susunan: _susunan,
                    kata: p.kata,
                    siap: _logik.siap,
                    aktif: aktif,
                    padat: true,
                    onPilih: (k) => setState(() {
                      _salah = {};
                      _logik.pilihKata(k);
                    }),
                  ),
                  const Spacer(),
                  if (_cuaca != Cuaca.cerah) ...[_bannerCabaran(), const SizedBox(height: 6)],
                  // Kekunci besar (56 px) supaya mudah ditekan oleh murid.
                  PapanHuruf(
                    huruf: _papan,
                    onHuruf: _taip,
                    onPadam: _padam,
                    saiz: 56,
                    lebar: 450,
                    beku: _beku,
                    pecah: _pecah,
                    disambar: _disambar,
                    gayaHalang: _gayaHalang,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (kem.petunjuk)
                        Timbul(
                          key: const ValueKey('butang_petunjuk'),
                          height: 50,
                          radius: 16,
                          warna: Colors.white,
                          onTap: _petunjuk,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lightbulb_rounded, color: W.emas),
                              const SizedBox(width: 4),
                              Text('Petunjuk +${dendaPetunjuk}s', style: Fon.rumi(16)),
                            ],
                          ),
                        ),
                      const Spacer(),
                      Timbul(
                        key: const ValueKey('butang_semak'),
                        width: 170,
                        height: 50,
                        radius: 16,
                        warna: W.kuning,
                        onTap: _semak,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, color: W.hijau),
                            const SizedBox(width: 6),
                            Text('Semak', style: Fon.rumi(20, w: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_cuaca == Cuaca.ribut) Positioned.fill(child: PanahKilat(sasaran: _sasaranKilat, kali: _kilat)),
            if (_bab2) Positioned.fill(child: Serbuan(jenis: _jenisSerbuan, sasaran: _sasaranSerbuan, kali: _serbuan)),
            if (_amaran != null)
              Positioned(
                top: 64,
                left: 0,
                right: 0,
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(_amaran),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutBack,
                    builder: (context, s, c) => Transform.scale(scale: s, child: c),
                    child: Pil(
                      warna: _warnaCabaran,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_ikonCabaran, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          Text(_amaran!, style: Fon.rumi(18, w: FontWeight.w800, c: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (_pop != _Pop.tiada) _popUp(context),
            if (_kuiz != null) _popKuiz(),
          ],
        ),
      ),
    );
  }

  String get _tipSalah => switch (p.bab) {
        2 => switch (p.tahap) {
            1 => 'Ingat: diftong ai, au, oi ditulis TANPA hamzah.',
            2 => 'Ingat: vokal berganding au, ai, ui perlu hamzah (ء); ua, ia, iu tidak.',
            3 => 'Ingat: kata ganda penuh guna ٢; kata ganda separa guna sempang (-).',
            _ => 'Ingat: sebut perlahan-lahan dan kira suku katanya.',
          },
        3 => p.tahap >= 3
            ? 'Ingat: istilah Arab biasanya kekal ejaan asal.'
            : 'Ingat: eja ikut bunyi sebutan Melayu (ڤ ݢ ۏ چ ڠ).',
        _ => 'Ingat: imbuhan ditulis bersambung dengan kata dasar.',
      };

  IconData get _ikonCabaran => switch (_cuaca) {
        Cuaca.kabus => Icons.cloud_rounded,
        Cuaca.elektrik => Icons.electric_bolt_rounded,
        Cuaca.pasir => Icons.air_rounded,
        Cuaca.ribut => Icons.bolt_rounded,
        Cuaca.gua => Icons.nightlight_round,
        Cuaca.gunung => Icons.local_fire_department_rounded,
        Cuaca.hutan => Icons.forest_rounded,
        _ => Icons.ac_unit_rounded,
      };

  Color get _warnaCabaran => switch (_cuaca) {
        Cuaca.kabus => const Color(0xFFC2410C),
        Cuaca.elektrik => const Color(0xFF0E7490),
        Cuaca.pasir => const Color(0xFFB45309),
        Cuaca.ribut => const Color(0xFF3B2A86),
        Cuaca.gua => const Color(0xFF4C1D95),
        Cuaca.gunung => const Color(0xFFC2410C),
        Cuaca.hutan => const Color(0xFF15803D),
        _ => const Color(0xFF1B6FA8),
      };

  /// Jalur cabaran di atas papan huruf (Tahap 2: huruf beku, Tahap 3: petir,
  /// Bab 3: kabus, kekunci rosak, ribut pasir).
  Widget _bannerCabaran() {
    if (_bab2) {
      final (tajuk, arahan) = switch (_cuaca) {
        Cuaca.gua => ('KELAWAR!', 'Petak ada kelawar? Ketik petak untuk halau.'),
        Cuaca.gunung => ('LAHAR!', 'Huruf jadi batu? Ketuk 3 kali untuk pecahkan.'),
        _ => ('MONYET NAKAL!', 'Ketuk huruf yang diduduki monyet 2 kali.'),
      };
      return Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: kotak(warna: _warnaCabaran, radius: 12, sempadan: 2.5),
        child: Row(
          children: [
            Icon(_ikonCabaran, color: Colors.white, size: 24),
            const SizedBox(width: 6),
            Text(tajuk, style: Fon.rumi(15, w: FontWeight.w800, c: Colors.white)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(arahan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Fon.rumi(13, w: FontWeight.w600, c: Colors.white)),
            ),
            if (_adaMeter) ...[
              const SizedBox(width: 6),
              SizedBox(
                width: 70,
                height: 12,
                child: AnimatedBuilder(
                  animation: _meter,
                  builder: (context, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _meter.value,
                      backgroundColor: const Color(0xFFE4E1EE),
                      valueColor: AlwaysStoppedAnimation(
                          Color.lerp(const Color(0xFFFFD43B), const Color(0xFFFF3D00), _meter.value)!),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }
    if (_bab3) {
      final (tajuk, arahan) = switch (_cuaca) {
        Cuaca.kabus => ('KABUS!', 'Petak berkabus? Ketik petak untuk lap.'),
        Cuaca.elektrik => ('KEKUNCI ROSAK!', 'Ketik kekunci berpercik 2 kali untuk baiki.'),
        _ => ('RIBUT PASIR!', 'Ketik huruf tertimbus 2 kali untuk sapu.'),
      };
      return Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: kotak(warna: _warnaCabaran, radius: 12, sempadan: 2.5),
        child: Row(
          children: [
            Icon(_ikonCabaran, color: Colors.white, size: 24),
            const SizedBox(width: 6),
            Text(tajuk, style: Fon.rumi(15, w: FontWeight.w800, c: Colors.white)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(arahan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Fon.rumi(13, w: FontWeight.w600, c: Colors.white)),
            ),
          ],
        ),
      );
    }
    final salji = _cuaca == Cuaca.salji;
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: kotak(
        warna: salji ? const Color(0xFF1B6FA8) : const Color(0xFF3B2A86),
        radius: 12,
        sempadan: 2.5,
        garis: salji ? W.dakwat : const Color(0xFFFFD43B),
      ),
      child: Row(
        children: [
          Icon(salji ? Icons.ac_unit_rounded : Icons.bolt_rounded,
              color: salji ? Colors.white : const Color(0xFFFFD43B), size: 24),
          const SizedBox(width: 6),
          Text(salji ? 'HURUF BEKU!' : 'PETIR!',
              style: Fon.rumi(15, w: FontWeight.w800, c: salji ? Colors.white : const Color(0xFFFFD43B))),
          const SizedBox(width: 8),
          if (salji)
            Expanded(
              child: Text('Ketuk huruf berais 3 kali untuk memecahkannya.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Fon.rumi(13, w: FontWeight.w600, c: Colors.white)),
            )
          else ...[
            Expanded(
              child: Text('Huruf disambar? Ketik & jawab kuiz.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Fon.rumi(13, w: FontWeight.w600, c: Colors.white)),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 90,
              height: 12,
              child: AnimatedBuilder(
                animation: _meter,
                builder: (context, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: _meter.value,
                    backgroundColor: const Color(0xFFE4E1EE),
                    valueColor: AlwaysStoppedAnimation(
                        Color.lerp(const Color(0xFFFFD43B), const Color(0xFFFF6A00), _meter.value)!),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Kuiz Petir: jawab betul untuk membuka semula huruf yang disambar.
  Widget _popKuiz() {
    final q = _kuiz!;
    return PopUp(
      lebar: 520,
      warna: W.krimPutih,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.bolt_rounded, color: Color(0xFFF4A900), size: 34),
              Text('Kuiz Petir', style: Fon.rumi(28, w: FontWeight.w800, c: const Color(0xFF3B2A86))),
              const SizedBox(width: 10),
              Pil(
                warna: const Color(0xFF2E2648),
                sempadan: 2,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(_hurufKuiz!, style: Fon.jawi(22, h: 1.3, c: const Color(0xFFFFD43B), skala: false)),
              ),
            ],
          ),
          Text('Jawab betul untuk membuka semula huruf ini.', style: Fon.rumi(15, w: FontWeight.w600, c: W.kelabu)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: const Color(0xFFEFEAFF), borderRadius: BorderRadius.circular(12)),
            child: Text(q.rumi, textAlign: TextAlign.center, style: Fon.rumi(28, w: FontWeight.w800)),
          ),
          Text('Pilih ejaan Jawi yang betul:', style: Fon.rumi(15, w: FontWeight.w700, c: W.kelabu)),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _gegarKuiz,
            builder: (context, anak) => Transform.translate(
              offset:
                  Offset(_gegarKuiz.isAnimating ? sin(_gegarKuiz.value * pi * 6) * 10 * (1 - _gegarKuiz.value) : 0, 0),
              child: anak,
            ),
            child: Row(
              children: [
                for (var i = 0; i < q.pilihan.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Timbul(
                      key: ValueKey('kuiz_$i'),
                      height: 64,
                      radius: 14,
                      label: 'Pilihan ${q.pilihan[i]}',
                      onTap: () => _jawabKuiz(i),
                      child: Text(q.pilihan[i],
                          textDirection: TextDirection.rtl, style: Fon.jawi(28, h: 1.4, skala: false)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 22,
            child: Text(_mesejKuiz, style: Fon.rumi(15, c: W.merah)),
          ),
        ],
      ),
    );
  }

  Widget _popUp(BuildContext context) {
    switch (_pop) {
      case _Pop.betul:
        final k = p.kata[_kataTerakhir!];
        return PopUp(
          warna: W.hijauMuda,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration_rounded, size: 46, color: W.hijau),
              Text('Betul! Hebat!', style: Fon.rumi(32, w: FontWeight.w800, c: W.hijau)),
              Text(k.jawi, textDirection: TextDirection.rtl, style: Fon.jawi(48, h: 1.5)),
              Text('${k.rumi}  =  ${k.pecahan}', style: Fon.rumi(20)),
              const SizedBox(height: 14),
              Timbul(
                key: const ValueKey('butang_teruskan'),
                width: 200,
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: _teruskan,
                child: Text('Teruskan', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
            ],
          ),
        );
      case _Pop.salah:
        return PopUp(
          warna: const Color(0xFFFFE6E6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sentiment_dissatisfied_rounded, size: 46, color: W.merah),
              Text('Alamak, belum tepat!', style: Fon.rumi(30, w: FontWeight.w800, c: W.merah)),
              const SizedBox(height: 4),
              BarisHati(nyawa: _nyawa, saiz: 30),
              const SizedBox(height: 8),
              Text('Petak berwarna merah ada huruf yang salah.\n$_tipSalah',
                  textAlign: TextAlign.center, style: Fon.rumi(16, w: FontWeight.w600)),
              const SizedBox(height: 14),
              Timbul(
                key: const ValueKey('butang_baiki'),
                width: 200,
                height: 52,
                radius: 16,
                warna: W.kuning,
                onTap: _baiki,
                child: Text('Cuba Lagi', style: Fon.rumi(22, w: FontWeight.w800)),
              ),
            ],
          ),
        );
      case _Pop.kalah:
        return PopUp(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.heart_broken_rounded, size: 50, color: W.merah),
              Text('Nyawa habis!', style: Fon.rumi(32, w: FontWeight.w800)),
              Text('Jangan putus asa. Cuba sekali lagi ya!', style: Fon.rumi(17, w: FontWeight.w600)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Timbul(
                    height: 50,
                    radius: 16,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Text('Ke Peta', style: Fon.rumi(19)),
                  ),
                  const SizedBox(width: 12),
                  Timbul(
                    height: 50,
                    radius: 16,
                    warna: W.kuning,
                    onTap: () => setState(_mula),
                    child: Text('Ulang Peringkat', style: Fon.rumi(19, w: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        );
      case _Pop.menang:
        return PopUp(
          lebar: 520,
          warna: W.kuningPucat,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Peringkat ${p.no} Selesai!', style: Fon.rumi(32, w: FontWeight.w800)),
              const SizedBox(height: 4),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, s, c) => Transform.scale(scale: s, child: c),
                child: const Icon(Icons.star_rounded, size: 84, color: W.emas),
              ),
              Text('+1 bintang', style: Fon.rumi(20, w: FontWeight.w800, c: W.oren)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Pil(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_rounded, color: W.ungu, size: 20),
                        const SizedBox(width: 4),
                        Text('Masa ${formatMasa(_saat.value)}', style: Fon.rumi(17)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Pil(
                    warna: W.kuningMuda,
                    child: Text('${mataPeringkat(_saat.value)} mata', style: Fon.rumi(17, w: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('Lebih cepat menjawab, lebih banyak mata!', style: Fon.rumi(15, w: FontWeight.w600, c: W.kelabu)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Timbul(
                    key: const ValueKey('butang_ke_peta'),
                    height: 52,
                    radius: 16,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.map_rounded, size: 22, color: W.dakwat),
                        const SizedBox(width: 6),
                        Text('Ke Peta', style: Fon.rumi(20)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Timbul(
                    key: const ValueKey('butang_peringkat_seterusnya'),
                    height: 52,
                    radius: 16,
                    warna: W.kuning,
                    label: _seterusnyaBos ? 'Lawan bos' : 'Peringkat ${p.no + 1}',
                    onTap: _keSeterusnya,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_seterusnyaBos ? 'Lawan Bos!' : 'Peringkat Seterusnya',
                            style: Fon.rumi(20, w: FontWeight.w800)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded, size: 24, color: W.dakwat),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      case _Pop.tiada:
        return const SizedBox.shrink();
    }
  }
}
