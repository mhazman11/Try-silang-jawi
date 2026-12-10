import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../akaun_cikgu.dart';
import '../keadaan.dart';
import '../tema.dart';
import '../widgets/ui.dart';

enum _Tahap { pin, mula, sedang, borang, menunggu, ditolak, pinBaru }

/// Masuk Mod Cikgu: PIN (jika cikgu sudah berdaftar pada peranti ini) atau
/// log masuk Google → pengesahan (DELiMa / kelulusan admin) → tetapkan PIN.
class SkrinMasukCikgu extends StatefulWidget {
  const SkrinMasukCikgu({super.key});

  @override
  State<SkrinMasukCikgu> createState() => _SkrinMasukCikguState();
}

class _SkrinMasukCikguState extends State<SkrinMasukCikgu> {
  late _Tahap _tahap;
  PenggunaGoogle? _pengguna;
  String? _ralat;
  final _pin = TextEditingController();
  final _pin2 = TextEditingController();
  final _nama = TextEditingController();
  final _sekolah = TextEditingController();
  final _telefon = TextEditingController();

  static const hijauCikgu = Color(0xFF0F4C3A); // sama dengan laman utama

  @override
  void initState() {
    super.initState();
    _tahap = KemajuanScope.baca(context).cikguBerdaftar ? _Tahap.pin : _Tahap.mula;
  }

  @override
  void dispose() {
    for (final c in [_pin, _pin2, _nama, _sekolah, _telefon]) {
      c.dispose();
    }
    super.dispose();
  }

  void _ke(_Tahap t, {String? ralat}) => setState(() {
        _tahap = t;
        _ralat = ralat;
      });

  Future<void> _logMasukGoogle() async {
    _ke(_Tahap.sedang);
    try {
      final p = await AkaunCikgu.semasa.logMasukGoogle();
      if (!mounted) return;
      if (p == null) return _ke(_Tahap.mula);
      _pengguna = p;
      if (_nama.text.isEmpty) _nama.text = p.nama;
      await _semakStatus();
    } on PengecualianCikgu catch (e) {
      if (mounted) _ke(_Tahap.mula, ralat: e.mesej);
    }
  }

  Future<void> _semakStatus() async {
    final p = _pengguna!;
    _ke(_Tahap.sedang);
    try {
      final s = await AkaunCikgu.semasa.status(p);
      if (!mounted) return;
      _ke(switch (s) {
        StatusCikgu.lulus => _Tahap.pinBaru,
        StatusCikgu.menunggu => _Tahap.menunggu,
        StatusCikgu.ditolak => _Tahap.ditolak,
        StatusCikgu.tiada => _Tahap.borang,
      });
    } on PengecualianCikgu catch (e) {
      if (mounted) _ke(_Tahap.mula, ralat: e.mesej);
    }
  }

  Future<void> _hantarPermohonan() async {
    if (_nama.text.trim().isEmpty || _sekolah.text.trim().isEmpty) {
      return setState(() => _ralat = 'Isi nama dan nama sekolah / tadika.');
    }
    _ke(_Tahap.sedang);
    try {
      await AkaunCikgu.semasa.mohon(_pengguna!, nama: _nama.text, sekolah: _sekolah.text, telefon: _telefon.text);
      if (mounted) _ke(_Tahap.menunggu);
    } on PengecualianCikgu catch (e) {
      if (mounted) _ke(_Tahap.borang, ralat: e.mesej);
    }
  }

  void _tetapkanPin() {
    final pin = _pin.text;
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) return setState(() => _ralat = 'PIN mesti 4 digit nombor.');
    if (pin != _pin2.text) return setState(() => _ralat = 'PIN tidak sama. Taip semula.');
    final p = _pengguna!;
    KemajuanScope.baca(context)
        .daftarCikgu(emel: p.emel, nama: _nama.text.trim().isEmpty ? p.nama : _nama.text.trim(), pin: pin);
    Navigator.of(context).pop();
  }

  void _masukPin() {
    if (KemajuanScope.baca(context).masukDenganPin(_pin.text)) {
      Navigator.of(context).pop();
    } else {
      _pin.clear();
      setState(() => _ralat = 'PIN salah. Cuba lagi.');
    }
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
              width: 560,
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
              decoration: kotak(warna: W.krim, radius: 26, sempadan: 4, bayang: 8),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.school_rounded, size: 34, color: hijauCikgu),
                        const SizedBox(width: 8),
                        Text('Mod Cikgu', style: Fon.rumi(30, w: FontWeight.w800, c: hijauCikgu)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ..._isi(),
                    if (_ralat != null) ...[
                      const SizedBox(height: 10),
                      Text(_ralat!,
                          key: const ValueKey('ralat_cikgu'),
                          textAlign: TextAlign.center,
                          style: Fon.rumi(15, c: W.merah, w: FontWeight.w700)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _isi() {
    final k = KemajuanScope.of(context);
    switch (_tahap) {
      case _Tahap.pin:
        return [
          Text('Masukkan PIN cikgu', style: Fon.rumi(18)),
          Text(k.namaCikgu.isEmpty ? k.emelCikgu : '${k.namaCikgu} · ${k.emelCikgu}',
              style: Fon.rumi(14, c: W.kelabu, w: FontWeight.w600)),
          const SizedBox(height: 10),
          _medanPin(_pin, const ValueKey('medan_pin'), onSubmitted: (_) => _masukPin()),
          const SizedBox(height: 14),
          _butang('Masuk', _masukPin, key: const ValueKey('butang_masuk_pin')),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _ke(_Tahap.mula),
            child: Text('Lupa PIN / akaun lain? Log masuk Google', style: Fon.rumi(15, c: hijauCikgu)),
          ),
        ];
      case _Tahap.mula:
        return [
          Text(
            'Log masuk dengan akaun Google untuk mengesahkan anda seorang cikgu.',
            textAlign: TextAlign.center,
            style: Fon.rumi(17),
          ),
          const SizedBox(height: 8),
          _nota(Icons.verified_rounded, 'Akaun DELiMa cikgu KPM (g-…@moe-dl.edu.my) diluluskan terus.'),
          _nota(Icons.hourglass_top_rounded,
              'Gmail lain (cikgu swasta / tadika / tuisyen) perlu menunggu kelulusan admin.'),
          const SizedBox(height: 16),
          _butang('Log masuk dengan Google', _logMasukGoogle,
              key: const ValueKey('butang_google'), ikon: Icons.login_rounded, lebar: 340),
        ];
      case _Tahap.sedang:
        return [
          const SizedBox(height: 20),
          const CircularProgressIndicator(color: hijauCikgu),
          const SizedBox(height: 12),
          Text('Sila tunggu…', style: Fon.rumi(17)),
          const SizedBox(height: 20),
        ];
      case _Tahap.borang:
        return [
          Text('Mohon akses cikgu', style: Fon.rumi(20, w: FontWeight.w800)),
          Text(_pengguna!.emel, style: Fon.rumi(14, c: W.kelabu, w: FontWeight.w600)),
          const SizedBox(height: 8),
          _medan(_nama, 'Nama penuh', const ValueKey('medan_nama_cikgu'), 60),
          _medan(_sekolah, 'Nama sekolah / tadika / pusat tuisyen', const ValueKey('medan_sekolah'), 100),
          _medan(_telefon, 'No. telefon (pilihan)', const ValueKey('medan_telefon'), 20, nombor: true),
          const SizedBox(height: 10),
          _butang('Hantar Permohonan', _hantarPermohonan, key: const ValueKey('butang_mohon'), lebar: 300),
        ];
      case _Tahap.menunggu:
        return [
          const Icon(Icons.hourglass_top_rounded, size: 48, color: W.emas),
          Text('Permohonan sedang disemak',
              key: const ValueKey('teks_menunggu'), style: Fon.rumi(20, w: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Admin akan menyemak permohonan anda. Cuba semak semula kemudian.',
              textAlign: TextAlign.center, style: Fon.rumi(16)),
          const SizedBox(height: 14),
          _butang('Semak Semula', _semakStatus, key: const ValueKey('butang_semak'), lebar: 240),
        ];
      case _Tahap.ditolak:
        return [
          const Icon(Icons.block_rounded, size: 48, color: W.merah),
          Text('Permohonan tidak diluluskan', style: Fon.rumi(20, w: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Hubungi admin SilangJawi jika ini satu kesilapan.', textAlign: TextAlign.center, style: Fon.rumi(16)),
        ];
      case _Tahap.pinBaru:
        return [
          Text('Akaun disahkan ✓', style: Fon.rumi(20, w: FontWeight.w800, c: W.hijau)),
          Text(_pengguna!.emel, style: Fon.rumi(14, c: W.kelabu, w: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Tetapkan PIN 4 digit. Lain kali anda hanya perlu PIN ini untuk masuk Mod Cikgu pada peranti ini.',
              textAlign: TextAlign.center, style: Fon.rumi(15)),
          const SizedBox(height: 10),
          _medanPin(_pin, const ValueKey('medan_pin_baru')),
          const SizedBox(height: 8),
          _medanPin(_pin2, const ValueKey('medan_pin_sah'),
              petunjuk: 'Taip semula PIN', onSubmitted: (_) => _tetapkanPin()),
          const SizedBox(height: 12),
          _butang('Simpan PIN & Masuk', _tetapkanPin, key: const ValueKey('butang_simpan_pin'), lebar: 300),
        ];
    }
  }

  Widget _nota(IconData ikon, String teks) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Icon(ikon, size: 20, color: hijauCikgu),
            const SizedBox(width: 8),
            Expanded(child: Text(teks, style: Fon.rumi(14, w: FontWeight.w600))),
          ],
        ),
      );

  Widget _butang(String teks, VoidCallback onTap, {Key? key, IconData? ikon, double lebar = 220}) => Timbul(
        key: key,
        width: lebar,
        height: 54,
        radius: 18,
        bayang: 5,
        warna: W.kuning,
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[Icon(ikon, color: W.dakwat), const SizedBox(width: 6)],
            Text(teks, style: Fon.rumi(20, w: FontWeight.w800)),
          ],
        ),
      );

  InputDecoration _hiasan(String petunjuk) => InputDecoration(
        counterText: '',
        hintText: petunjuk,
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: W.dakwat, width: 2.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: hijauCikgu, width: 3)),
      );

  Widget _medan(TextEditingController c, String petunjuk, Key key, int had, {bool nombor = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: TextField(
          key: key,
          controller: c,
          maxLength: had,
          keyboardType: nombor ? TextInputType.phone : TextInputType.text,
          style: Fon.rumi(17),
          decoration: _hiasan(petunjuk),
        ),
      );

  Widget _medanPin(TextEditingController c, Key key,
          {String petunjuk = 'PIN 4 digit', ValueChanged<String>? onSubmitted}) =>
      SizedBox(
        width: 220,
        child: TextField(
          key: key,
          controller: c,
          obscureText: true,
          maxLength: 4,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: Fon.rumi(24, w: FontWeight.w800),
          onSubmitted: onSubmitted,
          decoration: _hiasan(petunjuk),
        ),
      );
}
