import 'package:flutter/material.dart';

import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';
import 'bab.dart';

const avatarIkon = [Icons.face_rounded, Icons.face_3_rounded, Icons.face_6_rounded, Icons.face_4_rounded];
const avatarWarna = [W.oren, W.ungu, W.hijau, W.maroon];

/// Log Masuk: nama, avatar dan kelas murid.
class SkrinProfil extends StatefulWidget {
  const SkrinProfil({super.key});

  @override
  State<SkrinProfil> createState() => _SkrinProfilState();
}

class _SkrinProfilState extends State<SkrinProfil> {
  late final TextEditingController _nama;
  int _avatar = 0;
  String _kelas = kelasPilihan.first;

  @override
  void initState() {
    super.initState();
    final k = KemajuanScope.baca(context);
    _nama = TextEditingController(text: k.nama);
    _avatar = k.avatar;
    _kelas = k.kelas;
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_nama.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tulis nama kamu dahulu ya!', style: Fon.rumi(16, c: Colors.white))),
      );
      return;
    }
    KemajuanScope.baca(context).simpanProfil(_nama.text, _avatar, _kelas);
    pergi(context, const SkrinBab(), ganti: true);
  }

  @override
  Widget build(BuildContext context) {
    return Pentas(
      redup: true,
      child: Stack(
        children: [
          const Positioned(top: 16, left: 16, child: ButangKembali()),
          Center(
            child: Container(
              width: 520,
              padding: const EdgeInsets.fromLTRB(28, 18, 28, 22),
              decoration: kotak(warna: W.krim, radius: 26, sempadan: 4, bayang: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Log Masuk', style: Fon.rumi(32, w: FontWeight.w800)),
                  Text('لوݢ ماسوق', textDirection: TextDirection.rtl, style: Fon.jawi(20, c: W.oren, skala: false)),
                  const SizedBox(height: 10),
                  Align(alignment: Alignment.centerLeft, child: Text('Nama kamu', style: Fon.rumi(16))),
                  const SizedBox(height: 4),
                  TextField(
                    key: const ValueKey('medan_nama'),
                    controller: _nama,
                    maxLength: 16,
                    textCapitalization: TextCapitalization.words,
                    style: Fon.rumi(20),
                    onSubmitted: (_) => _simpan(),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'cth. Aisyah',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(width: 3)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: W.dakwat, width: 3)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: W.oren, width: 3)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: Text('Pilih watak', style: Fon.rumi(16))),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (var i = 0; i < avatarIkon.length; i++)
                        Timbul(
                          width: 64,
                          height: 64,
                          radius: 32,
                          bayang: _avatar == i ? 4 : 2,
                          sempadan: _avatar == i ? 4 : 2,
                          padding: EdgeInsets.zero,
                          warna: _avatar == i ? W.kuningMuda : Colors.white,
                          label: 'Watak ${i + 1}',
                          onTap: () => setState(() => _avatar = i),
                          child: Icon(avatarIkon[i], size: 40, color: avatarWarna[i]),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: Text('Kelas', style: Fon.rumi(16))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final kl in kelasPilihan)
                        Timbul(
                          radius: 999,
                          bayang: 2,
                          sempadan: 2.5,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          warna: _kelas == kl ? W.kuning : Colors.white,
                          onTap: () => setState(() => _kelas = kl),
                          child: Text(kl, style: Fon.rumi(16)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Timbul(
                    key: const ValueKey('butang_simpan_profil'),
                    width: 240,
                    height: 56,
                    radius: 18,
                    bayang: 5,
                    warna: W.kuning,
                    onTap: _simpan,
                    child: Text('Simpan & Mula', style: Fon.rumi(22, w: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
