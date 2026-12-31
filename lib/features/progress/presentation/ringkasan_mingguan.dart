import '../application/arsip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../home/application/home_controller.dart';
import '../../profile/application/profil_controller.dart';

/// 6 hari sebelumnya masih data contoh; hari ini diambil dari catatan asli.
class RingkasanMingguan extends ConsumerStatefulWidget {
  const RingkasanMingguan({super.key});

  @override
  ConsumerState<RingkasanMingguan> createState() => _RingkasanMingguanState();
}

class _RingkasanMingguanState extends ConsumerState<RingkasanMingguan> {
  var _pilih = 0;

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeProvider);
    final k = ref.watch(kebiasaanProvider);
    final p = ref.watch(profilProvider);
    final arsip = ref.watch(arsipProvider);
    // 6 hari sebelumnya dari arsip; kosong = 0.
    List<double> lalu(double Function(Map<String, dynamic>) ambil) => [
          for (var i = 6; i >= 1; i--)
            ambil(arsip[DateTime.now().subtract(Duration(days: i)).toIso8601String().substring(0, 10)] ?? const {})
        ];
    double harian(Map<String, dynamic> a, int i) => ((a['harian'] as List?)?[i] as num?)?.toDouble() ?? 0;
    final data = <(String, String, double, List<double>)>[
      ('Kalori', 'kkal', home.target.toDouble(), [...lalu((a) => ((a['makan'] as List?) ?? const []).fold<double>(0, (t, e) => t + (e[1] as num))), home.dimakan.toDouble()]),
      ('Air', 'gelas', p.targetAir.toDouble(), [...lalu((a) => harian(a, 0)), k.air.toDouble()]),
      ('Sayur', 'porsi', p.targetSayur.toDouble(), [...lalu((a) => harian(a, 1)), k.sayur.toDouble()]),
      ('Tidur', 'jam', p.targetTidur.toDouble(), [...lalu((a) => harian(a, 2)), k.tidur]),
    ];
    final (nama, satuan, target, nilai) = data[_pilih];
    // Hari ini belum selesai, jadi tidak ikut dirata-rata.
    final rata = nilai.take(6).reduce((a, b) => a + b) / 6;
    var puncak = target;
    for (final v in nilai) {
      if (v > puncak) puncak = v;
    }
    const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final sekarang = DateTime.now().weekday - 1;
    final warna = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Column(children: [
      Wrap(spacing: AppSpacing.sm, children: [
        for (final (i, d) in data.indexed)
          ChoiceChip(label: Text(d.$1), selected: _pilih == i, onSelected: (_) => setState(() => _pilih = i)),
      ]),
      const SizedBox(height: AppSizes.buttonGap),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(children: [
            Text('Rata-rata $nama 6 hari', style: text.titleMedium),
            Text('${rata.toStringAsFixed(nama == 'Kalori' ? 0 : 1).replaceAll('.', ',')} $satuan',
                style: text.headlineMedium?.copyWith(fontFeatures: AppTypography.tabularNums)),
            Text('Target ${target.round()} $satuan'),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 160,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Semantics(
                      label: '${hari[(sekarang + i + 1) % 7]}: ${nilai[i]} $satuan',
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Container(
                          height: puncak == 0 ? 0 : 130 * nilai[i] / puncak,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: i == 6 ? warna.primary : warna.secondary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(i == 6 ? 'Ini' : hari[(sekarang + i + 1) % 7], style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      const Text('Hari tanpa catatan dihitung 0.'),
    ]);
  }
}
