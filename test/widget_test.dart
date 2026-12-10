import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silangjawi/akaun_cikgu.dart';
import 'package:silangjawi/bunyi.dart';
import 'package:silangjawi/data/bab2.dart';
import 'package:silangjawi/data/bab3.dart';
import 'package:silangjawi/data/kandungan.dart';
import 'package:silangjawi/data/silang.dart';
import 'package:silangjawi/keadaan.dart';
import 'package:silangjawi/main.dart';
import 'package:silangjawi/papan_dalam_talian.dart';
import 'package:silangjawi/skrin/lawan_bos.dart';
import 'package:silangjawi/skrin/lawan_gurita.dart';
import 'package:silangjawi/skrin/lawan_kelawar.dart';
import 'package:silangjawi/skrin/destinasi.dart';
import 'package:silangjawi/skrin/nota.dart';
import 'package:silangjawi/skrin/permainan.dart';
import 'package:silangjawi/tema.dart';
import 'package:silangjawi/widgets/cabaran_nota.dart';
import 'package:silangjawi/widgets/kunci.dart';
import 'package:silangjawi/widgets/watak_pengembara.dart';
import 'package:silangjawi/widgets/watak_perempuan.dart';
import 'package:silangjawi/widgets/ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _saizSkrin(WidgetTester t) {
  t.view.physicalSize = const Size(1920, 1080);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  // Fon ujian (Ahem) jauh lebih lebar daripada Baloo 2, jadi amaran limpahan
  // diabaikan di sini; susun atur sebenar disemak dalam pelayar.
  final asal = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!d.toString().contains('overflowed')) asal?.call(d);
  };
  addTearDown(() => FlutterError.onError = asal);
}

Widget _bungkus(Widget skrin, Kemajuan k) => KemajuanScope(notifier: k, child: MaterialApp(home: skrin));

/// Cermin keadaan grid supaya ujian tahu petak mana masih kosong
/// (petak silang yang sudah diisi tidak perlu ditaip semula).
class _Cermin {
  _Cermin(Peringkat p)
      : susunan = susun([for (final k in p.kata) k.huruf], maxLajur: p.maxLajur, maxBaris: p.maxBaris)!;
  final Susunan susunan;
  final Set<Sel> terisi = {};

  Future<void> taip(WidgetTester t, int kata, List<String> huruf) async {
    final sel = susunan.letakKata(kata).sel;
    for (var i = 0; i < sel.length; i++) {
      if (terisi.contains(sel[i])) continue;
      await t.tap(find.byKey(ValueKey('kekunci_${huruf[i]}')));
      await t.pump();
      terisi.add(sel[i]);
    }
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Fon.google = false;
    Bunyi.dayakan = false;
    PapanDalamTalian.dayakan = false;
    WatakPerempuan.animasi = false;
  });

  testWidgets('Log Masuk: pilih watak perempuan → profil menunjukkan kemajuan → log keluar', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    await t.pumpWidget(SilangJawiApp(kemajuan: k));
    expect(find.byWidgetPredicate((w) => w is WatakPerempuan && !w.lelaki), findsOneWidget);
    // Belum log masuk: butang profil membuka skrin Log Masuk.
    await t.tap(find.byKey(const ValueKey('butang_profil')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('medan_nama')), 'Aisyah');
    await t.tap(find.byKey(const ValueKey('pilih_watak_1')));
    await t.tap(find.byKey(const ValueKey('butang_simpan_profil')));
    await t.pumpAndSettle();
    expect(k.avatar, 1);
    k.tamatPeringkat(1, 30);
    k.tamatPeringkat(2, 30, bab: 2);
    Navigator.of(t.element(find.text('Pilih Bab'))).popUntil((r) => r.isFirst);
    await t.pumpAndSettle();

    await t.tap(find.byKey(const ValueKey('butang_profil')));
    await t.pumpAndSettle();
    expect(find.text('Aisyah'), findsOneWidget);
    expect(find.text('1/15'), findsOneWidget);
    expect(find.text('2/15'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('butang_log_keluar')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('sah_log_keluar')));
    await t.pumpAndSettle();
    expect(k.logMasuk, isFalse);
    expect(k.bintang, 0);
    expect(find.text('Log Masuk'), findsOneWidget);
  });

  testWidgets('Nota Bab 1: kumpul semua serpihan peta → Peta Terbuka → peta', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    await t.pumpWidget(_bungkus(const SkrinNota(), k));
    // Cantum salah → mesej petunjuk, tiada serpihan.
    final c0 = CabaranNota.bina(notaBab1, 0);
    for (final b in c0.bahagian.reversed) {
      await _ketik(t, find.byKey(ValueKey('kepingan_${c0.kepingan.indexOf(b)}')));
      await t.pump();
    }
    await _ketik(t, find.byKey(const ValueKey('butang_semak_cabaran')));
    await t.pump();
    expect(find.byKey(const ValueKey('mesej_cabaran')), findsOneWidget);
    expect(find.text('0/${notaBab1.length}'), findsOneWidget);
    await _ketik(t, find.byKey(const ValueKey('slot_0')));
    await _ketik(t, find.byKey(const ValueKey('slot_1')));
    await t.pump();

    for (var h = 0; h < notaBab1.length; h++) {
      expect(find.text(notaBab1[h].tajuk), findsOneWidget);
      await _selesaiCabaran(t, h);
      expect(find.text('${h + 1}/${notaBab1.length}'), findsOneWidget);
      if (h < notaBab1.length - 1) {
        await t.tap(find.byKey(const ValueKey('butang_seterusnya')));
        await t.pumpAndSettle();
      }
    }
    await t.tap(find.byKey(const ValueKey('butang_mula_main_nota')));
    await t.pumpAndSettle();
    expect(find.text('Peta Terbuka!'), findsOneWidget);
    expect(k.notaTamat, {1});
    await t.tap(find.byKey(const ValueKey('butang_peta_terbuka')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 800));
    expect(find.text('Peta Terbuka!'), findsNothing);
    expect(find.byType(SkrinNota), findsNothing);
  });

  for (final (bab, senarai) in [(2, notaBab2), (3, notaBab3)]) {
    testWidgets('Nota Bab $bab: permainan serpihan peta tanpa Langkau', (t) async {
      _saizSkrin(t);
      final k = Kemajuan();
      await t.pumpWidget(_bungkus(SkrinNota(bab: bab), k));
      expect(find.byKey(const ValueKey('butang_langkau')), findsNothing);
      for (var h = 0; h < senarai.length; h++) {
        final c = CabaranNota.bina(senarai, h);
        if (c.jenis == JenisCabaran.cantum) expect(c.bahagian.join(), c.hasil);
        if (c.jenis == JenisCabaran.pilih) expect(c.pilihan.toSet(), hasLength(c.pilihan.length));
      }
      await _habiskanNota(t, senarai);
      expect(find.text('Peta Terbuka!'), findsOneWidget);
      expect(k.notaTamat, {bab});
    });
  }

  testWidgets('Mula Main → Pilih Bab (3 bab) → Nota → Peta 15 peringkat', (t) async {
    _saizSkrin(t);
    await t.pumpWidget(SilangJawiApp());
    expect(find.text('Mula Main'), findsOneWidget);
    expect(find.text('Log Masuk'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('butang_mula_main')));
    await t.pumpAndSettle();
    expect(find.text('Pilih Bab'), findsOneWidget);
    expect(find.text('Perkataan Berimbuhan'), findsOneWidget);
    expect(find.text('Kata Serapan Inggeris & Arab'), findsOneWidget);

    // Ketik Bab 1 → nota ringkas muncul.
    await t.tap(find.byKey(const ValueKey('bab_0')));
    await t.pumpAndSettle();
    expect(find.text('Apa itu imbuhan?'), findsOneWidget);
    // Seterusnya dikunci sehingga cabaran diselesaikan.
    await t.tap(find.byKey(const ValueKey('butang_seterusnya')));
    await t.pump();
    expect(find.text('Apa itu imbuhan?'), findsOneWidget);
    await _selesaiCabaran(t, 0);
    await t.tap(find.byKey(const ValueKey('butang_seterusnya')));
    await t.pumpAndSettle();
    expect(find.text('Awalan س، ک، د'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('butang_sebelum')));
    await t.pumpAndSettle();
    expect(find.text('Apa itu imbuhan?'), findsOneWidget);

    // Tiada Langkau: selesaikan semua cabaran → Peta Terbuka → peta.
    expect(find.byKey(const ValueKey('butang_langkau')), findsNothing);
    await _habiskanNota(t, notaBab1);
    await t.tap(find.byKey(const ValueKey('butang_peta_terbuka')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 800));
    expect(find.text('Peta Harta Karun'), findsOneWidget);
    expect(find.text('15 · Bos: Kapten Lanun'), findsOneWidget);
    expect(find.byKey(const ValueKey('nod_14')), findsOneWidget);
  });

  testWidgets('Bab 2 berkunci sebelum Bab 1 tamat', (t) async {
    _saizSkrin(t);
    await t.pumpWidget(SilangJawiApp());
    await t.tap(find.byKey(const ValueKey('butang_mula_main')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('bab_1')));
    await t.pump();
    expect(find.text('Tamatkan Bab 1 dahulu untuk membuka Bab 2.'), findsOneWidget);
  });

  testWidgets('Log Masuk menyimpan nama murid', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    await t.pumpWidget(SilangJawiApp(kemajuan: k));
    await t.tap(find.byKey(const ValueKey('butang_log_masuk')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('medan_nama')), 'Aisyah');
    await t.tap(find.byKey(const ValueKey('butang_simpan_profil')));
    await t.pumpAndSettle();
    expect(k.nama, 'Aisyah');
    expect(find.text('Pilih Bab'), findsOneWidget);
  });

  testWidgets('Peringkat 1 boleh ditamatkan dengan ejaan betul', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkat[0];
    final cermin = _Cermin(p);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), k));

    for (var i = 0; i < p.kata.length; i++) {
      await t.tap(find.byKey(ValueKey('petunjuk_$i')));
      await t.pump();
      await cermin.taip(t, i, p.kata[i].huruf);
      await t.tap(find.byKey(const ValueKey('butang_semak')));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Betul! Hebat!'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('butang_teruskan')));
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('Peringkat 1 Selesai!'), findsOneWidget);
    expect(find.text('+1 bintang'), findsOneWidget);
    expect(k.selesai, 1);
    // Satu peringkat = satu bintang sahaja, walaupun ada 4 perkataan.
    expect(k.bintang, 1);
    expect(k.masaPeringkat.containsKey(1), isTrue);
    expect(k.mata, mataPeringkat(k.masaPeringkat[1]!));

    // Terus ke peringkat seterusnya tanpa kembali ke peta.
    expect(find.text('Peringkat Seterusnya'), findsOneWidget);
    // Fon ujian lebar menolak butang keluar kotak; panggil terus.
    t.widget<Timbul>(find.byKey(const ValueKey('butang_peringkat_seterusnya'))).onTap!();
    await t.pumpAndSettle();
    expect(find.textContaining('Peringkat 2 / 15'), findsOneWidget);
    expect(find.text('Peringkat 1 Selesai!'), findsNothing);
  });

  test('Markah dihantar ke papan dalam talian setiap peringkat (murid log masuk sahaja)', () {
    final dihantar = <RekodMarkah>[];
    Kemajuan.hantarDalamTalian = dihantar.add;
    addTearDown(() => Kemajuan.hantarDalamTalian = null);

    final k = Kemajuan();
    k.tamatPeringkat(1, 30);
    expect(dihantar, isEmpty, reason: 'Pengembara tanpa nama tidak dihantar');

    k.simpanProfil('Aisyah', 1);
    k.tamatPeringkat(2, 50);
    k.tamatPeringkat(1, 20, bab: 3);
    expect(dihantar.map((r) => r.bintang), [2, 3]);
    expect(dihantar.last.nama, 'Aisyah');
    expect(dihantar.last.mata, mataPeringkat(30) + mataPeringkat(50) + mataPeringkat(20));
  });

  testWidgets('Butang rumah di setiap skrin kembali ke laman utama', (t) async {
    _saizSkrin(t);
    await t.pumpWidget(SilangJawiApp(kemajuan: Kemajuan()..modGuru = true));
    await t.tap(find.byKey(const ValueKey('butang_mula_main')));
    await t.pumpAndSettle();
    expect(find.text('Pilih Bab'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('bab_0')));
    await t.pumpAndSettle();
    // Nota → butang rumah terus ke laman utama.
    expect(find.byKey(const ValueKey('butang_rumah')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('butang_rumah')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('butang_mula_main')), findsOneWidget);
    expect(find.text('Pilih Bab'), findsNothing);
  });

  testWidgets('Jam randik berjalan dan petunjuk menambah 15 saat', (t) async {
    _saizSkrin(t);
    final p = senaraiPeringkat[0];
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), Kemajuan()));
    expect(find.text('0:00'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('0:03'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('butang_petunjuk')));
    await t.pump();
    expect(find.text('0:18'), findsOneWidget);
  });

  testWidgets('Papan Markah: mata ikut bintang dan masa, terpantas di atas', (t) async {
    _saizSkrin(t);
    final k = Kemajuan()..simpanProfil('Aisyah', 1);
    for (var i = 1; i <= 15; i++) {
      k.tamatPeringkat(i, 60);
    }
    k.rekodPapanMarkah();
    // Pemain kedua lebih pantas → mata lebih tinggi.
    k
      ..setSemula()
      ..simpanProfil('Badrul', 2);
    for (var i = 1; i <= 15; i++) {
      k.tamatPeringkat(i, 40);
    }
    k.rekodPapanMarkah();
    expect(k.bintang, 15);
    expect(k.papanMarkah.map((r) => r.nama), ['Badrul', 'Aisyah']);
    expect(k.papanMarkah.first.mata, 15 * mataPeringkat(40));

    await t.pumpWidget(SilangJawiApp(kemajuan: k));
    await t.tap(find.byKey(const ValueKey('butang_papan_markah')));
    await t.pumpAndSettle();
    expect(find.text('Papan Markah'), findsOneWidget);
    expect(find.text('Badrul'), findsOneWidget);
    expect(find.text('${15 * mataPeringkat(60)}'), findsOneWidget);
  });

  testWidgets('Ejaan salah mengurangkan nyawa', (t) async {
    _saizSkrin(t);
    final p = senaraiPeringkat[0];
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), Kemajuan()));
    await t.tap(find.byKey(const ValueKey('petunjuk_0')));
    await t.pump();
    for (var i = 0; i < p.kata[0].huruf.length; i++) {
      await t.tap(find.byKey(const ValueKey('kekunci_ا')));
      await t.pump();
    }
    await t.tap(find.byKey(const ValueKey('butang_semak')));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Alamak, belum tepat!'), findsOneWidget);
    expect(find.bySemanticsLabel('Nyawa 2 daripada 3'), findsWidgets);
  });

  testWidgets('Lawan bos: watak pemain ikut pilihan (perempuan / lelaki)', (t) async {
    _saizSkrin(t);
    final k = Kemajuan()..simpanProfil('Aisyah', 1);
    await t.pumpWidget(_bungkus(const SkrinLawanBos(), k));
    expect(find.byWidgetPredicate((w) => w is WatakPerempuan && !w.lelaki), findsOneWidget);
    expect(find.byType(WatakPengembara), findsNothing);
    k.simpanProfil('Badrul', 0);
    await t.pump();
    expect(find.byType(WatakPengembara), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is WatakPerempuan && !w.lelaki), findsNothing);
  });

  testWidgets('Lawan bos: semua ejaan betul menewaskan Kapten Lanun', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkat.last;
    final cermin = _Cermin(p);
    await t.pumpWidget(_bungkus(const SkrinLawanBos(), k));

    for (var i = 0; i < p.kata.length; i++) {
      await t.tap(find.byKey(ValueKey('cip_$i')));
      await t.pump();
      await cermin.taip(t, i, p.kata[i].huruf);
      await t.tap(find.byKey(const ValueKey('butang_serang')));
      await t.pump(const Duration(milliseconds: 1100));
      await t.pump(const Duration(milliseconds: 1300));
    }
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Kapten Lanun Tewas!'), findsOneWidget);
    expect(k.selesai, peringkatBos);
    expect(k.papanMarkah, hasLength(1));
    expect(k.papanMarkah.first.bintang, 1);
  });

  testWidgets('Tahap 2: huruf beku pecah selepas 3 ketukan', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkat[3]; // Peringkat 4, Bukit Berangin
    expect(p.tahap, 2);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), k));
    expect(find.text('HURUF BEKU!'), findsOneWidget);

    final beku = find.bySemanticsLabel(RegExp(r'beku, ketuk 3 kali lagi'));
    expect(beku, findsNWidgets(3));
    final label = t.getSemantics(beku.first).label;
    final h = label.split(' ')[1];
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(ValueKey('kekunci_$h')));
      await t.pump(const Duration(milliseconds: 100));
    }
    // Ais pecah: tiada huruf ditaip, kekunci biasa semula.
    expect(find.bySemanticsLabel(RegExp('Huruf $h beku')), findsNothing);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('Tahap 3: petir menyambar huruf, kuiz membukanya semula', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkat[9]; // Peringkat 10, Puncak Petir
    expect(p.tahap, 3);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), k));
    expect(find.text('PETIR!'), findsOneWidget);

    // Meter penuh selepas 18 saat → satu huruf disambar.
    await t.pump(const Duration(seconds: 19));
    await t.pump(const Duration(milliseconds: 800));
    final kena = find.bySemanticsLabel(RegExp(r'disambar petir'));
    expect(kena, findsOneWidget);
    final h = t.getSemantics(kena).label.split(' ')[1];

    await t.tap(find.byKey(ValueKey('kekunci_$h')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Kuiz Petir'), findsOneWidget);

    // Cari soalan yang dipaparkan dan pilih jawapan betul.
    final q = senaraiSoalanPetir.firstWhere((s) => find.text(s.rumi).evaluate().isNotEmpty);
    await t.tap(find.byKey(ValueKey('kuiz_${(q.betul + 1) % 3}')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Belum tepat!'), findsOneWidget);
    await t.tap(find.byKey(ValueKey('kuiz_${q.betul}')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Kuiz Petir'), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'disambar petir')), findsNothing);
  });

  testWidgets('Bab 3 berkunci sebelum Bab 1 tamat; Mod Guru membuka nota & peta Bab 3', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    await t.pumpWidget(SilangJawiApp(kemajuan: k));
    await t.tap(find.byKey(const ValueKey('butang_mula_main')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('bab_2')));
    await t.pump();
    expect(find.text('Tamatkan Bab 1 dahulu untuk membuka Bab 3.'), findsOneWidget);

    k.ubah(() => k.modGuru = true);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('bab_2')));
    await t.pumpAndSettle();
    expect(find.text('Apa itu kata serapan?'), findsOneWidget);
    await _lompatNota(t);
    expect(find.text('Peta Pulau Kata Serapan'), findsOneWidget);
    expect(find.text('15 · Bos: Raksasa Gurita'), findsOneWidget);
    expect(find.byKey(const ValueKey('nod3_14')), findsOneWidget);
  });

  testWidgets('Bab 3 peringkat 1: lap kabus, eja kata serapan, dapat bintang Bab 3', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkatBab3[0];
    final cermin = _Cermin(p);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), k));
    expect(find.text('KABUS!'), findsOneWidget);

    for (var i = 0; i < p.kata.length; i++) {
      // Lap semua petak berkabus dahulu.
      for (var n = 0; n < 40 && find.bySemanticsLabel(RegExp(r'^Petak .*ditutup kabus')).evaluate().isNotEmpty; n++) {
        await t.tap(find.bySemanticsLabel(RegExp(r'^Petak .*ditutup kabus')).first);
        await t.pump();
      }
      await t.tap(find.byKey(ValueKey('petunjuk_$i')));
      await t.pump();
      await cermin.taip(t, i, p.kata[i].huruf);
      await t.tap(find.byKey(const ValueKey('butang_semak')));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Betul! Hebat!'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('butang_teruskan')));
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('Peringkat 1 Selesai!'), findsOneWidget);
    expect(k.selesaiBab3, 1);
    expect(k.selesai, 0);
    expect(k.bintang, 1);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('Bab 3 Kota Teknologi: kekunci rosak dibaiki selepas 2 ketukan', (t) async {
    _saizSkrin(t);
    final p = senaraiPeringkatBab3[4];
    expect(p.tahap, 2);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), Kemajuan()));
    expect(find.text('KEKUNCI ROSAK!'), findsOneWidget);
    final rosak = find.bySemanticsLabel(RegExp(r'rosak, ketuk 2 kali lagi'));
    expect(rosak, findsNWidgets(2));
    final h = t.getSemantics(rosak.first).label.split(' ')[1];
    for (var i = 0; i < 2; i++) {
      await t.tap(find.byKey(ValueKey('kekunci_$h')));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.bySemanticsLabel(RegExp('Huruf $h rosak')), findsNothing);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('Bab 3 Padang Pasir: 3 huruf tertimbus pasir', (t) async {
    _saizSkrin(t);
    final p = senaraiPeringkatBab3[9];
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), Kemajuan()));
    expect(find.text('RIBUT PASIR!'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'tertimbus pasir, ketuk 2 kali lagi')), findsNWidgets(3));
  });

  testWidgets('Lawan Raksasa Gurita: salah → dakwat, betul → gurita tewas', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkatBab3.last;
    final cermin = _Cermin(p);
    await t.pumpWidget(_bungkus(const SkrinLawanGurita(), k));

    // Ejaan salah dahulu: nyawa −1 dan gurita menyembur dakwat ke petak.
    await t.tap(find.byKey(const ValueKey('cip_0')));
    await t.pump();
    for (var i = 0; i < p.kata[0].huruf.length; i++) {
      await t.tap(find.byKey(const ValueKey('kekunci_ا')));
      await t.pump();
    }
    await t.tap(find.byKey(const ValueKey('butang_serang')));
    await t.pump(const Duration(milliseconds: 1000));
    expect(find.bySemanticsLabel('Nyawa 2 daripada 3'), findsWidgets);
    expect(find.bySemanticsLabel(RegExp(r'^Petak .*ditutup dakwat')), findsWidgets);

    for (var i = 0; i < p.kata.length; i++) {
      for (var n = 0; n < 40 && find.bySemanticsLabel(RegExp(r'^Petak .*ditutup dakwat')).evaluate().isNotEmpty; n++) {
        await t.tap(find.bySemanticsLabel(RegExp(r'^Petak .*ditutup dakwat')).first);
        await t.pump();
      }
      await t.tap(find.byKey(ValueKey('cip_$i')));
      await t.pump();
      await cermin.taip(t, i, p.kata[i].huruf);
      await t.tap(find.byKey(const ValueKey('butang_serang')));
      await t.pump(const Duration(milliseconds: 1100));
      await t.pump(const Duration(milliseconds: 1300));
    }
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Raksasa Gurita Tewas!'), findsOneWidget);
    expect(k.selesaiBab3, peringkatBosBab3);
    // Ganjaran: kunci Raksasa Gurita (1/3), peti belum boleh dibuka.
    expect(find.byKey(const ValueKey('teks_kunci_diperoleh')), findsOneWidget);
    expect(k.kunci, 1);
    expect(find.byKey(const ValueKey('butang_buka_peti')), findsNothing);
    expect(k.papanMarkah, hasLength(1));
  });

  testWidgets('Bab 2: Mod Guru membuka nota & peta Gua dan Gunung Berapi', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    await t.pumpWidget(SilangJawiApp(kemajuan: k));
    await t.tap(find.byKey(const ValueKey('butang_mula_main')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('bab_1')));
    await t.pump();
    expect(find.text('Tamatkan Bab 1 dahulu untuk membuka Bab 2.'), findsOneWidget);

    k.ubah(() => k.modGuru = true);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('bab_1')));
    await t.pumpAndSettle();
    expect(find.text('Apa itu diftong?'), findsOneWidget);
    await _lompatNota(t);
    expect(find.text('Peta Gua & Gunung Berapi'), findsOneWidget);
    expect(find.text('15 · Bos: Raja Kelawar'), findsOneWidget);
    expect(find.byKey(const ValueKey('nod2_14')), findsOneWidget);
  });

  testWidgets('Bab 2 Gua Kelawar: halau kelawar, eja diftong, dapat bintang Bab 2', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkatBab2[0];
    final cermin = _Cermin(p);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), k));
    expect(find.text('KELAWAR!'), findsOneWidget);
    final kelawar = find.bySemanticsLabel(RegExp(r'^Petak .*ditutup kelawar, ketik untuk halau'));
    expect(kelawar, findsNWidgets(3));

    for (var i = 0; i < p.kata.length; i++) {
      for (var n = 0; n < 40 && kelawar.evaluate().isNotEmpty; n++) {
        await t.tap(kelawar.first);
        await t.pump();
      }
      await t.tap(find.byKey(ValueKey('petunjuk_$i')));
      await t.pump();
      await cermin.taip(t, i, p.kata[i].huruf);
      await t.tap(find.byKey(const ValueKey('butang_semak')));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Betul! Hebat!'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('butang_teruskan')));
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('Peringkat 1 Selesai!'), findsOneWidget);
    expect(k.selesaiBab2, 1);
    expect(k.selesai, 0);
    expect(k.bintang, 1);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('Bab 2 Gunung Berapi: lahar jadi batu, pecah selepas 3 ketukan', (t) async {
    _saizSkrin(t);
    final p = senaraiPeringkatBab2[4];
    expect(p.tahap, 2);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), Kemajuan()));
    expect(find.text('LAHAR!'), findsOneWidget);
    final batu = find.bySemanticsLabel(RegExp(r'menjadi batu, ketuk 3 kali lagi'));
    expect(batu, findsOneWidget);
    final h = t.getSemantics(batu).label.split(' ')[1];
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(ValueKey('kekunci_$h')));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.bySemanticsLabel(RegExp('Huruf $h menjadi batu')), findsNothing);

    // Meter penuh → gunung meletus, 2 huruf lagi disimbah lahar.
    await t.pump(const Duration(seconds: 18));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.bySemanticsLabel(RegExp(r'menjadi batu, ketuk 3 kali lagi')), findsNWidgets(2));
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('Bab 2 Hutan Rimba: monyet duduk atas 2 huruf', (t) async {
    _saizSkrin(t);
    final p = senaraiPeringkatBab2[9];
    expect(p.tahap, 3);
    await t.pumpWidget(_bungkus(SkrinPermainan(peringkat: p), Kemajuan()));
    expect(find.text('MONYET NAKAL!'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'diduduki monyet, ketuk 2 kali lagi')), findsNWidgets(2));
  });

  testWidgets('Lawan Raja Kelawar: salah → kelawar hinggap, betul → Raja Kelawar tewas', (t) async {
    _saizSkrin(t);
    final k = Kemajuan();
    final p = senaraiPeringkatBab2.last;
    final cermin = _Cermin(p);
    await t.pumpWidget(_bungkus(const SkrinLawanKelawar(), k));

    await t.tap(find.byKey(const ValueKey('cip_0')));
    await t.pump();
    for (var i = 0; i < p.kata[0].huruf.length; i++) {
      await t.tap(find.byKey(const ValueKey('kekunci_ت')));
      await t.pump();
    }
    await t.tap(find.byKey(const ValueKey('butang_serang')));
    await t.pump(const Duration(milliseconds: 1000));
    expect(find.bySemanticsLabel('Nyawa 2 daripada 3'), findsWidgets);
    final kelawar = find.bySemanticsLabel(RegExp(r'^Petak .*ditutup kelawar'));
    expect(kelawar, findsWidgets);

    for (var i = 0; i < p.kata.length; i++) {
      for (var n = 0; n < 40 && kelawar.evaluate().isNotEmpty; n++) {
        await t.tap(kelawar.first);
        await t.pump();
      }
      await t.tap(find.byKey(ValueKey('cip_$i')));
      await t.pump();
      await cermin.taip(t, i, p.kata[i].huruf);
      await t.tap(find.byKey(const ValueKey('butang_serang')));
      await t.pump(const Duration(milliseconds: 1100));
      await t.pump(const Duration(milliseconds: 1300));
    }
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Raja Kelawar Tewas!'), findsOneWidget);
    expect(k.selesaiBab2, peringkatBosBab2);
  });

  test('Kunci: satu kunci bagi setiap bos yang ditewaskan', () {
    final k = Kemajuan();
    expect(k.kunci, 0);
    k.tamatPeringkat(peringkatBos, 100);
    expect(k.adaKunci(1), isTrue);
    expect(k.kunci, 1);
    expect(k.petiBoleh, isFalse);
    k.tamatPeringkat(peringkatBosBab2, 100, bab: 2);
    k.tamatPeringkat(peringkatBosBab3, 100, bab: 3);
    expect(k.kunci, 3);
    expect(k.petiBoleh, isTrue);
  });

  testWidgets('Destinasi: peti berkunci sehingga 3 kunci, kemudian animasi buka peti', (t) async {
    _saizSkrin(t);
    final k = Kemajuan()..tamatPeringkat(peringkatBos, 100);
    await t.pumpWidget(_bungkus(const SkrinDestinasi(), k));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('1/3 kunci · kumpul semua untuk buka peti'), findsOneWidget);
    expect(find.byKey(const ValueKey('butang_buka_peti_destinasi')), findsNothing);

    k
      ..tamatPeringkat(peringkatBosBab2, 100, bab: 2)
      ..tamatPeringkat(peringkatBosBab3, 100, bab: 3);
    await t.pump();
    expect(find.bySemanticsLabel('3 daripada 3 kunci diperoleh'), findsWidgets);
    await t.tap(find.byKey(const ValueKey('butang_buka_peti_destinasi')));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(PopPetiHarta), findsOneWidget);
    expect(find.text('Masukkan 3 kunci…'), findsOneWidget);
    for (var i = 0; i < 70; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Peti Harta Karun Terbuka!'), findsOneWidget);
    t.widget<Timbul>(find.byKey(const ValueKey('butang_tutup_peti'))).onTap!();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(PopPetiHarta), findsNothing);
  });

  test('Emel DELiMa cikgu (g-) lulus automatik, murid (m-) dan Gmail tidak', () {
    expect(AkaunCikgu.emelDelimaGuru('g-12345678@moe-dl.edu.my'), isTrue);
    expect(AkaunCikgu.emelDelimaGuru('G-ABC@MOE-DL.EDU.MY'), isTrue);
    expect(AkaunCikgu.emelDelimaGuru('m-12345678@moe-dl.edu.my'), isFalse);
    expect(AkaunCikgu.emelDelimaGuru('cikgu@gmail.com'), isFalse);
  });

  testWidgets('Mod Cikgu: Google DELiMa → PIN → laman cikgu → tukar ke murid → masuk semula dengan PIN', (t) async {
    _saizSkrin(t);
    final palsu = _AkaunPalsu(emel: 'g-123@moe-dl.edu.my');
    AkaunCikgu.semasa = palsu;
    addTearDown(() => AkaunCikgu.semasa = AkaunCikguFirebase());
    final k = Kemajuan();
    await t.pumpWidget(SilangJawiApp(kemajuan: k));
    expect(find.byKey(const ValueKey('lencana_mod_cikgu')), findsNothing);

    await t.tap(find.byKey(const ValueKey('mod_cikgu')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('butang_google')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('medan_pin_baru')), '1234');
    await t.enterText(find.byKey(const ValueKey('medan_pin_sah')), '1234');
    await t.tap(find.byKey(const ValueKey('butang_simpan_pin')));
    await t.pumpAndSettle();
    expect(k.modCikgu, isTrue);
    expect(find.byKey(const ValueKey('lencana_mod_cikgu')), findsOneWidget);

    // Buka semua peringkat hanya dalam mod cikgu.
    await t.tap(find.byKey(const ValueKey('butang_buka_semua')));
    await t.pump();
    expect(k.modGuru, isTrue);

    await t.tap(find.byKey(const ValueKey('mod_murid')));
    await t.pumpAndSettle();
    expect(k.modCikgu, isFalse);
    expect(k.modGuru, isFalse);
    expect(find.byKey(const ValueKey('butang_log_masuk')), findsOneWidget);

    // Kali kedua: PIN sahaja; PIN salah ditolak.
    await t.tap(find.byKey(const ValueKey('mod_cikgu')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('medan_pin')), '9999');
    await t.tap(find.byKey(const ValueKey('butang_masuk_pin')));
    await t.pump();
    expect(find.text('PIN salah. Cuba lagi.'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('medan_pin')), '1234');
    await t.tap(find.byKey(const ValueKey('butang_masuk_pin')));
    await t.pumpAndSettle();
    expect(k.modCikgu, isTrue);
    expect(palsu.logMasuk, 1);
  });

  testWidgets('Mod Cikgu: Gmail swasta isi borang → menunggu kelulusan admin', (t) async {
    _saizSkrin(t);
    final palsu = _AkaunPalsu(emel: 'cikgu.tadika@gmail.com', statusAwal: StatusCikgu.tiada);
    AkaunCikgu.semasa = palsu;
    addTearDown(() => AkaunCikgu.semasa = AkaunCikguFirebase());
    final k = Kemajuan();
    await t.pumpWidget(SilangJawiApp(kemajuan: k));
    await t.tap(find.byKey(const ValueKey('mod_cikgu')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('butang_google')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('medan_sekolah')), 'Tadika Ceria');
    await t.tap(find.byKey(const ValueKey('butang_mohon')));
    await t.pumpAndSettle();
    expect(palsu.permohonan, 'Cikgu Palsu|Tadika Ceria');
    expect(find.byKey(const ValueKey('teks_menunggu')), findsOneWidget);
    expect(k.modCikgu, isFalse);

    // Admin meluluskan → semak semula → tetapkan PIN.
    palsu.statusAwal = StatusCikgu.lulus;
    await t.tap(find.byKey(const ValueKey('butang_semak')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('medan_pin_baru')), findsOneWidget);
  });
}

class _AkaunPalsu extends AkaunCikgu {
  _AkaunPalsu({required this.emel, this.statusAwal = StatusCikgu.lulus});

  final String emel;
  StatusCikgu statusAwal;
  int logMasuk = 0;
  String? permohonan;

  @override
  Future<PenggunaGoogle?> logMasukGoogle() async {
    logMasuk++;
    return (uid: 'u1', emel: emel, nama: 'Cikgu Palsu');
  }

  @override
  Future<StatusCikgu> status(PenggunaGoogle p) async => AkaunCikgu.emelDelimaGuru(p.emel)
      ? StatusCikgu.lulus
      : (permohonan != null && statusAwal == StatusCikgu.tiada ? StatusCikgu.menunggu : statusAwal);

  @override
  Future<void> mohon(PenggunaGoogle p, {required String nama, required String sekolah, String telefon = ''}) async {
    permohonan = '$nama|$sekolah';
  }
}

/// Selesaikan cabaran nota Bab 1 pada [halaman] seperti murid.
Future<void> _selesaiCabaran(WidgetTester t, int halaman, [List<Nota> senarai = notaBab1]) async {
  final c = CabaranNota.bina(senarai, halaman);
  // Sudah diselesaikan (tiada butang Semak / pilihan lagi).
  if (c.jenis == JenisCabaran.cantum && find.byKey(const ValueKey('butang_semak_cabaran')).evaluate().isEmpty) return;
  if (c.jenis == JenisCabaran.pilih && find.byKey(const ValueKey('pilihan_0')).evaluate().isEmpty) return;
  switch (c.jenis) {
    case JenisCabaran.cantum:
      final guna = <int>{};
      for (final b in c.bahagian) {
        final k = List.generate(c.kepingan.length, (i) => i).firstWhere((i) => c.kepingan[i] == b && !guna.contains(i));
        guna.add(k);
        await _ketik(t, find.byKey(ValueKey('kepingan_$k')));
        await t.pump();
      }
      await _ketik(t, find.byKey(const ValueKey('butang_semak_cabaran')));
    case JenisCabaran.pilih:
      await _ketik(t, find.byKey(ValueKey('pilihan_${c.pilihan.indexOf(c.hasil)}')));
    case JenisCabaran.kad:
      for (var i = 0; i < senarai[halaman].contoh.length; i++) {
        await _ketik(t, find.byKey(ValueKey('kad_$i')));
        await t.pump(const Duration(milliseconds: 400));
      }
  }
  await t.pumpAndSettle();
}

/// Skrol (jika perlu) kemudian ketik.
Future<void> _ketik(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
}

/// Selesaikan setiap cabaran nota dari halaman 0 hingga akhir, kemudian tekan Mula Main.
Future<void> _habiskanNota(WidgetTester t, List<Nota> senarai) async {
  for (var h = 0; h < senarai.length; h++) {
    await _selesaiCabaran(t, h, senarai);
    await _ketik(t, find.byKey(ValueKey(h == senarai.length - 1 ? 'butang_mula_main_nota' : 'butang_seterusnya')));
    await t.pumpAndSettle();
  }
}

/// Mod Guru: semak lalu semua halaman nota tanpa cabaran, kemudian Mula Main.
Future<void> _lompatNota(WidgetTester t) async {
  while (find.byKey(const ValueKey('butang_mula_main_nota')).evaluate().isEmpty) {
    await t.tap(find.byKey(const ValueKey('butang_seterusnya')));
    await t.pumpAndSettle();
  }
  await t.tap(find.byKey(const ValueKey('butang_mula_main_nota')));
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
}
