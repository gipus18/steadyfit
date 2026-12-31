import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_button.dart';
import '../application/arsip.dart';
import '../application/measurement_controller.dart';
import '../data/measurement.dart';

class DataLaporan extends ConsumerStatefulWidget {
  const DataLaporan({super.key});

  @override
  ConsumerState<DataLaporan> createState() => _DataLaporanState();
}

class _DataLaporanState extends ConsumerState<DataLaporan> {
  var _jenis = 'Makanan';

  @override
  Widget build(BuildContext context) {
    final arsip = ref.watch(arsipProvider);
    final hari = arsip.keys.toList()..sort((a, b) => b.compareTo(a));
    late final List<String> kepala;
    final baris = <List<String>>[];
    if (_jenis == 'Makanan' || _jenis == 'Olahraga') {
      final makan = _jenis == 'Makanan';
      kepala = ['Tanggal', _jenis, makan ? 'Kalori' : 'Menit / kkal'];
      for (final t in hari) {
        for (final e in (arsip[t]![makan ? 'makan' : 'olahraga'] as List?) ?? const []) {
          baris.add([t, '${e[0]}', makan ? '${e[1]}' : '${e[1]} / ${e[2]}']);
        }
      }
    } else if (_jenis == 'Harian') {
      kepala = ['Tanggal', 'Air', 'Sayur', 'Tidur'];
      for (final t in hari) {
        final k = arsip[t]!['harian'] as List?;
        if (k != null) baris.add([t, '${k[0]}', '${k[1]}', '${k[2]}']);
      }
    } else {
      kepala = ['Tanggal', 'Bagian', 'Nilai'];
      for (final c in ref.watch(ukuranProvider).reversed) {
        for (final e in c.nilai.entries) {
          final satuan = ukuranList.firstWhere((u) => u.$1 == e.key).$2;
          baris.add([c.tanggal.toIso8601String().substring(0, 10), e.key, '${e.value} $satuan']);
        }
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, children: [
        for (final j in ['Makanan', 'Olahraga', 'Harian', 'Ukuran'])
          ChoiceChip(label: Text(j), selected: _jenis == j, onSelected: (_) => setState(() => _jenis = j)),
      ]),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: baris.isEmpty
              ? const Text('Belum ada data. Mulai catat hari ini 🌱')
              : Table(
                  columnWidths: const {0: IntrinsicColumnWidth()},
                  children: [
                    for (final (i, r) in [kepala, ...baris].indexed)
                      TableRow(children: [
                        for (final sel in r)
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: Text(sel,
                                style: TextStyle(fontSize: 12, fontWeight: i == 0 ? FontWeight.w700 : null)),
                          ),
                      ]),
                  ],
                ),
        ),
      ),
      const SizedBox(height: 12),
      AppButton.secondary(
        label: 'Salin data (tempel ke Excel)',
        icon: Icons.copy,
        onPressed: baris.isEmpty
            ? null
            : () async {
                await Clipboard.setData(ClipboardData(text: [kepala, ...baris].map((r) => r.join('\t')).join('\n')));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data disalin')));
                }
              },
      ),
    ]);
  }
}
