import 'package:flutter/material.dart';

import '../bunyi.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import '../widgets/watak_pengembara.dart';
import 'bab.dart';
import 'papan_markah.dart';
import 'profil.dart';
import 'tetapan.dart';

/// Laman utama: tajuk, watak pengembara, "Log Masuk" dan "Mula Main".
class SkrinHome extends StatelessWidget {
  const SkrinHome({super.key});

  @override
  Widget build(BuildContext context) {
    final k = KemajuanScope.of(context);
    return Pentas(
      child: Stack(
        children: [
          const Positioned(left: 6, bottom: 8, child: WatakPengembara(lebar: 200)),
          Positioned(
            top: 16,
            right: 16,
            child: Row(
              children: [
                if (k.logMasuk) ...[
                  Pil(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(avatarIkon[k.avatar], size: 20, color: avatarWarna[k.avatar]),
                        const SizedBox(width: 6),
                        Text('${k.nama} · ${k.kelas}', style: Fon.rumi(15)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PilBintang(bintang: k.bintang),
                  const SizedBox(width: 8),
                ],
                Timbul(
                  key: const ValueKey('butang_papan_markah'),
                  width: 48,
                  height: 48,
                  radius: 14,
                  padding: EdgeInsets.zero,
                  warna: W.kuning,
                  label: 'Papan Markah',
                  onTap: () => pergi(context, const SkrinPapanMarkah()),
                  child: const Icon(Icons.emoji_events_rounded, size: 28, color: W.dakwat),
                ),
                const SizedBox(width: 8),
                Timbul(
                  width: 48,
                  height: 48,
                  radius: 14,
                  padding: EdgeInsets.zero,
                  label: 'Tetapan',
                  onTap: () => pergi(context, const SkrinTetapan()),
                  child: const Icon(Icons.settings_rounded, size: 28, color: W.dakwat),
                ),
              ],
            ),
          ),
          Positioned.fill(
            left: 200,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo dengan tulisan Jawi di tengah, tepat di atas perkataan Rumi "SilangJawi".
                SizedBox(
                  width: 504,
                  height: 190,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Semantics(
                          label: 'SilangJawi',
                          image: true,
                          child: Image.asset('assets/images/logo_silangjawi.png', height: 170, fit: BoxFit.contain),
                        ),
                      ),
                      // Teks Rumi dalam logo merentang ~33%–99% lebar imej; pusatnya ~66%.
                      Positioned(
                        left: 504 * 0.33,
                        right: 504 * 0.01,
                        top: 24,
                        child: Text('سيلڠ جاوي',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: Fon.jawi(36, c: W.oren, h: 1.2, skala: false)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Pil(
                  warna: W.kuningPucat,
                  child: Text('Silang Kata Jawi · Tahun 3', style: Fon.rumi(18, w: FontWeight.w700)),
                ),
                const SizedBox(height: 34),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Timbul(
                      key: const ValueKey('butang_log_masuk'),
                      width: 210,
                      height: 66,
                      radius: 20,
                      bayang: 6,
                      warna: Colors.white,
                      onTap: () {
                        Bunyi.segerak();
                        pergi(context, const SkrinProfil());
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_rounded, size: 28, color: W.dakwat),
                          const SizedBox(width: 8),
                          Text(k.logMasuk ? 'Profil' : 'Log Masuk', style: Fon.rumi(24, w: FontWeight.w800)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 22),
                    Timbul(
                      key: const ValueKey('butang_mula_main'),
                      width: 230,
                      height: 66,
                      radius: 20,
                      bayang: 6,
                      warna: W.kuning,
                      onTap: () {
                        Bunyi.segerak();
                        pergi(context, const SkrinBab());
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.play_arrow_rounded, size: 34, color: W.dakwat),
                          const SizedBox(width: 6),
                          Text('Mula Main', style: Fon.rumi(26, w: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
