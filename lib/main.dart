import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bunyi.dart';
import 'keadaan.dart';
import 'papan_dalam_talian.dart';
import 'skrin/home.dart';
import 'tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(SilangJawiApp());
}

class SilangJawiApp extends StatefulWidget {
  SilangJawiApp({super.key, Kemajuan? kemajuan}) : kemajuan = kemajuan ?? Kemajuan();

  final Kemajuan kemajuan;

  @override
  State<SilangJawiApp> createState() => _SilangJawiAppState();
}

class _SilangJawiAppState extends State<SilangJawiApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Bunyi.pasang(widget.kemajuan);
    widget.kemajuan
      ..muatPapanMarkah()
      ..muatCikgu();
    // Papan Markah dalam talian (Firebase) – tiada kesan jika belum dikonfigurasi.
    Kemajuan.hantarDalamTalian ??= PapanDalamTalian.hantar;
    PapanDalamTalian.mula();
    // Di telefon lagu tema terus bermula; di pelayar web ia bermula
    // selepas ketikan pertama (lihat butang di laman utama).
    Bunyi.segerak();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    Bunyi.jeda(state != AppLifecycleState.resumed);
  }

  @override
  Widget build(BuildContext context) {
    return KemajuanScope(
      notifier: widget.kemajuan,
      child: MaterialApp(
        title: 'SilangJawi',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: W.oren, surface: W.krim),
          snackBarTheme: SnackBarThemeData(
            backgroundColor: W.dakwat,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        home: const SkrinHome(),
      ),
    );
  }
}
