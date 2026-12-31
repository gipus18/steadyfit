import 'data_laporan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../profile/presentation/profil_screen.dart';
import '../application/measurement_controller.dart';
import '../data/measurement.dart';
import 'ringkasan_mingguan.dart';

String _angka(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1).replaceAll('.', ',');

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  var _pilih = 'Lingkar perut';
  var _tab = 0;

  Future<void> _isi() async {
    final hasil = await showModalBottomSheet<Map<String, double>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _FormUkuran(),
    );
    if (hasil != null && hasil.isNotEmpty && mounted) ref.read(ukuranProvider.notifier).tambah(hasil);
  }

  @override
  Widget build(BuildContext context) {
    final semua = ref.watch(ukuranProvider);
    final data = [for (final c in semua) if (c.nilai[_pilih] != null) (c.tanggal, c.nilai[_pilih]!)];
    final satuan = ukuranList.firstWhere((u) => u.$1 == _pilih).$2;
    final text = Theme.of(context).textTheme;
    final selisih = data.length < 2 ? null : data.last.$2 - data.first.$2;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Profil & pengaturan'),
            subtitle: const Text('Data diri, target harian, pengingat'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProfilScreen())),
          ),
        ),
        const SizedBox(height: AppSizes.buttonGap),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 0, label: Text('Minggu ini')),
            ButtonSegment(value: 1, label: Text('Ukuran')),
            ButtonSegment(value: 2, label: Text('Data')),
          ],
          selected: {_tab},
          onSelectionChanged: (v) => setState(() => _tab = v.first),
        ),
        const SizedBox(height: AppSizes.buttonGap),
        if (_tab == 0) const RingkasanMingguan() else if (_tab == 2) const DataLaporan() else ...[
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          for (final (nama, _) in ukuranList)
            ChoiceChip(label: Text(nama), selected: _pilih == nama, onSelected: (_) => setState(() => _pilih = nama)),
        ]),
        const SizedBox(height: AppSizes.buttonGap),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: data.isEmpty
                ? Text('Belum ada catatan $_pilih.', textAlign: TextAlign.center)
                : Column(children: [
                    Text(_pilih, style: text.titleMedium),
                    Text('${_angka(data.last.$2)} $satuan',
                        style: text.displayLarge?.copyWith(fontFeatures: AppTypography.tabularNums)),
                    Text(selisih == null
                        ? 'Catat sekali lagi untuk melihat perubahan'
                        : '${selisih > 0 ? '+' : ''}${_angka(selisih)} $satuan sejak awal'),
                    const SizedBox(height: AppSpacing.md),
                    if (data.length > 1)
                      SizedBox(
                        height: 100,
                        width: double.infinity,
                        child: CustomPaint(painter: _Garis([for (final d in data) d.$2], Theme.of(context).colorScheme.secondary)),
                      ),
                  ]),
          ),
        ),
        for (final (tanggal, nilai) in data.reversed)
          ListTile(title: Text('${tanggal.day}/${tanggal.month}/${tanggal.year}'), trailing: Text('${_angka(nilai)} $satuan')),
        ],
      ]),
      bottomNavigationBar: _tab != 1 ? null : Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: AppButton(label: 'Catat ukuran', icon: Icons.straighten, onPressed: _isi),
      ),
    );
  }
}

class _FormUkuran extends StatefulWidget {
  const _FormUkuran();

  @override
  State<_FormUkuran> createState() => _FormUkuranState();
}

class _FormUkuranState extends State<_FormUkuran> {
  final _isian = <String, String>{};

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Isi yang diukur saja. Ukur pagi hari, pita menempel tanpa menekan.'),
            for (final (nama, satuan) in ukuranList)
              TextField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: nama, suffixText: satuan),
                onChanged: (v) => _isian[nama] = v,
              ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Simpan',
              onPressed: () {
                final hasil = <String, double>{};
                for (final e in _isian.entries) {
                  final v = double.tryParse(e.value.replaceAll(',', '.'));
                  if (v != null && v > 0 && v < 400) hasil[e.key] = v;
                }
                Navigator.pop(context, hasil);
              },
            ),
          ]),
        ),
      );
}

class _Garis extends CustomPainter {
  const _Garis(this.nilai, this.warna);
  final List<double> nilai;
  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    var min = nilai.first, max = nilai.first;
    for (final v in nilai) {
      if (v < min) min = v;
      if (v > max) max = v;
    }
    final rentang = max - min == 0 ? 1.0 : max - min;
    Offset titik(int i) => Offset(6 + i * (size.width - 12) / (nilai.length - 1),
        6 + (max - nilai[i]) / rentang * (size.height - 12));
    final cat = Paint()
      ..color = warna
      ..strokeWidth = 3;
    for (var i = 0; i < nilai.length; i++) {
      canvas.drawCircle(titik(i), 5, cat);
      if (i > 0) canvas.drawLine(titik(i - 1), titik(i), cat);
    }
  }

  @override
  bool shouldRepaint(_Garis old) => old.nilai.length != nilai.length || old.nilai.last != nilai.last || old.warna != warna;
}
