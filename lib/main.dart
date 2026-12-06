import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'keadaan.dart';
import 'skrin/home.dart';
import 'tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(SilangJawiApp());
}

class SilangJawiApp extends StatelessWidget {
  SilangJawiApp({super.key, Kemajuan? kemajuan}) : kemajuan = kemajuan ?? Kemajuan();

  final Kemajuan kemajuan;

  @override
  Widget build(BuildContext context) {
    return KemajuanScope(
      notifier: kemajuan,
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
