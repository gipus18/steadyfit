import '../../../core/widgets/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../home/application/home_controller.dart';
import '../../profile/application/profil_controller.dart';
import '../data/dummy_log.dart';

/// Olahraga buatan user, hanya disimpan selama aplikasi terbuka.
final olahragaSendiriProvider = NotifierProvider<OlahragaSendiri, List<String>>(OlahragaSendiri.new);

class OlahragaSendiri extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void tambah(String n) {
    if (!state.contains(n) && !olahragaList.any((o) => o.$1 == n)) state = [...state, n];
  }
}

class OlahragaForm extends ConsumerStatefulWidget {
  const OlahragaForm({super.key});

  @override
  ConsumerState<OlahragaForm> createState() => _OlahragaFormState();
}

class _OlahragaFormState extends ConsumerState<OlahragaForm> {
  var _pilih = 'Jalan';
  var _lainnya = false;
  var _buka = false;
  var _menit = 30;
  final _teks = TextEditingController();

  @override
  void dispose() {
    _teks.dispose();
    super.dispose();
  }

  Widget _chip(String label, String ikon, bool aktif, VoidCallback onTap, double lebar) {
    final w = Theme.of(context).colorScheme;
    final gelap = w.brightness == Brightness.dark;
    final teks = aktif ? (gelap ? Colors.white : const Color(0xFF1F5A24)) : w.onSurface;
    return SizedBox(
      width: lebar,
      height: 76,
      child: Semantics(
        selected: aktif,
        child: Material(
          color: aktif ? (gelap ? const Color(0xFF2F5A30) : const Color(0xFFDCEFCF)) : w.surface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: aktif ? Colors.transparent : w.outlineVariant)),
          child: InkWell(
            customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            onTap: onTap,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              KIcon(ikon, size: 28),
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, height: 1.1, color: teks, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ),
    );
  }

  void _simpan() {
    var nama = _pilih;
    if (_lainnya) {
      nama = _teks.text.trim();
      if (nama.isEmpty) return;
      ref.read(olahragaSendiriProvider.notifier).tambah(nama);
      setState(() {
        _pilih = nama;
        _lainnya = false;
        _teks.clear();
      });
    }
    final o = olahragaList.where((x) => x.$1 == nama);
    final met = o.isEmpty ? 4.0 : o.first.$3;
    final dariLangkah = o.isNotEmpty && o.first.$4;
    final kkal = (met * ref.read(profilProvider).berat * _menit / 60).round();
    ref.read(homeProvider.notifier).catatOlahraga(nama, _menit, kkal, dariLangkah ? 0 : kkal);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$nama $_menit menit dicatat'), showCloseIcon: true));
  }

  @override
  Widget build(BuildContext context) {
    final sendiri = ref.watch(olahragaSendiriProvider);
    const jarak = SizedBox(height: AppSizes.buttonGap);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LayoutBuilder(builder: (context, c) {
        const utama = ['Jalan', 'Lari', 'Strength'];
        final lebar = (c.maxWidth - 3 * 8) / 4 - 0.1;
        final lain = _lainnya || !utama.contains(_pilih);
        return Wrap(spacing: 8, children: [
          for (final nama in utama)
            _chip(nama, ikonOlahraga(nama), !_lainnya && _pilih == nama, () => setState(() {
                  _pilih = nama;
                  _lainnya = false;
                  _buka = false;
                }), lebar),
          _chip(lain && !_lainnya ? '$_pilih ▾' : 'Lainnya ▾', svg_daun, lain, () => setState(() => _buka = !_buka), lebar),
        ]);
      }),
      if (_buka)
        Card(
          child: Column(children: [
            for (final nama in ['Renang', 'Sepeda', 'Yoga', 'Senam', 'Treadmill Datar', 'Treadmill Incline', ...sendiri])
              ListTile(
                dense: true,
                leading: KIcon(ikonOlahraga(nama)),
                title: Text(nama),
                onTap: () => setState(() {
                  _pilih = nama;
                  _lainnya = false;
                  _buka = false;
                }),
              ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.edit),
              title: const Text('Ketik sendiri'),
              onTap: () => setState(() {
                _lainnya = true;
                _buka = false;
              }),
            ),
          ]),
        ),
      AnimatedSize(
        duration: AppDurations.normal,
        curve: Curves.easeOut,
        child: _lainnya
            ? Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: TextField(
                  controller: _teks,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Jenis olahraga', border: OutlineInputBorder()),
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
      jarak,
      SegmentedButton<int>(
        segments: [for (final m in [15, 30, 45, 60]) ButtonSegment(value: m, label: Text('$m mnt'))],
        selected: {_menit},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _menit = s.first),
      ),
      jarak,
      AppButton(label: 'Catat olahraga', onPressed: _simpan),
    ]);
  }
}
