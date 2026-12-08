import 'package:flutter/material.dart';

import '../bunyi.dart';
import '../data/kandungan.dart';
import '../tema.dart';
import '../widgets/ui.dart';

/// Halangan: pilih ejaan Jawi yang betul sebelum masa tamat (15 saat).
/// Pulangkan `true` jika lulus.
class SkrinHalangan extends StatefulWidget {
  const SkrinHalangan({
    super.key,
    required this.soalan,
    this.saat = 15,
    this.tajuk = 'Halangan!',
    this.cerita = 'Batu besar menghalang jalan. Pilih ejaan yang betul untuk menolaknya!',
    this.lulus = 'Hebat! Batu berjaya ditolak.',
  });

  final SoalanHalangan soalan;
  final int saat;

  /// Teks cerita halangan (Bab 1: batu besar, Bab 3: lanun kecil).
  final String tajuk, cerita, lulus;

  @override
  State<SkrinHalangan> createState() => _SkrinHalanganState();
}

class _SkrinHalanganState extends State<SkrinHalangan> with SingleTickerProviderStateMixin {
  late final AnimationController _masa = AnimationController(vsync: this, duration: Duration(seconds: widget.saat))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && _jawapan == null) {
        Bunyi.salah();
        setState(() => _jawapan = -1);
      }
    })
    ..forward();
  int? _jawapan;

  SoalanHalangan get q => widget.soalan;
  bool get _lulus => _jawapan == q.betul;

  @override
  void dispose() {
    _masa.dispose();
    super.dispose();
  }

  void _pilih(int i) {
    if (_jawapan != null) return;
    _masa.stop();
    if (i == widget.soalan.betul) {
      Bunyi.betul();
    } else {
      Bunyi.salah();
    }
    setState(() => _jawapan = i);
  }

  @override
  Widget build(BuildContext context) {
    final ayat = q.ayat.replaceAll('___', '______');
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_lulus);
      },
      child: Pentas(
        redup: true,
        child: Stack(
          children: [
            const Positioned(top: 12, left: 16, child: ButangRumah()),
            Center(
              child: Container(
                width: 620,
                padding: const EdgeInsets.fromLTRB(26, 16, 26, 20),
                decoration: kotak(warna: W.krim, radius: 26, sempadan: 4, bayang: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: kotak(warna: W.kuning, radius: 12, sempadan: 3),
                          child: const Icon(Icons.warning_amber_rounded, size: 30),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.tajuk, style: Fon.rumi(28, w: FontWeight.w800, h: 1.1)),
                              Text(widget.cerita, style: Fon.rumi(14, w: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AnimatedBuilder(
                      animation: _masa,
                      builder: (context, _) {
                        final baki = (widget.saat * (1 - _masa.value)).ceil();
                        return Row(
                          children: [
                            const Icon(Icons.timer_rounded, color: W.oren),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: 1 - _masa.value,
                                  minHeight: 14,
                                  backgroundColor: W.kelabuMuda,
                                  color: baki <= 5 ? W.merah : W.hijau,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(width: 40, child: Text('${baki}s', style: Fon.rumi(18))),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(ayat, textAlign: TextAlign.center, style: Fon.rumi(22, w: FontWeight.w700)),
                    Text('(${q.pecahan})', style: Fon.rumi(18, w: FontWeight.w600, c: W.oren)),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < q.pilihan.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Timbul(
                              key: ValueKey('pilihan_$i'),
                              width: 160,
                              height: 78,
                              radius: 18,
                              bayang: 5,
                              warna: _warna(i),
                              label: 'Pilihan ${i + 1}',
                              onTap: _jawapan == null ? () => _pilih(i) : null,
                              child: Text(q.pilihan[i], textDirection: TextDirection.rtl, style: Fon.jawi(32, h: 1.5)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_jawapan != null) ...[
                      Text(
                        _lulus
                            ? widget.lulus
                            : '${_jawapan == -1 ? 'Masa tamat!' : 'Belum tepat.'} Jawapan betul: ${q.pilihan[q.betul]}',
                        textAlign: TextAlign.center,
                        style: Fon.rumi(18, c: _lulus ? W.hijau : W.merah),
                      ),
                      const SizedBox(height: 10),
                      Timbul(
                        key: const ValueKey('butang_halangan_teruskan'),
                        width: 200,
                        height: 50,
                        radius: 16,
                        warna: W.kuning,
                        onTap: () => Navigator.of(context).pop(_lulus),
                        child: Text('Teruskan', style: Fon.rumi(20, w: FontWeight.w800)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _warna(int i) {
    if (_jawapan == null) return Colors.white;
    if (i == q.betul) return W.hijauMuda;
    if (i == _jawapan) return const Color(0xFFFFD4D4);
    return Colors.white;
  }
}
