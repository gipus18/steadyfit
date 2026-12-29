import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/countdown_card.dart';
import '../application/fasting_controller.dart';

String _jam(DateTime t) => '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

class FastingScreen extends ConsumerWidget {
  const FastingScreen({super.key});

  Future<void> _mulai(BuildContext context, WidgetRef ref) async {
    if (!ref.read(puasaProvider).setuju) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sebelum mulai'),
          content: const Text('Puasa diet tidak disarankan untuk usia di bawah 18 tahun, ibu hamil atau menyusui, '
              'penderita diabetes, pengguna obat rutin, atau yang punya riwayat gangguan makan. '
              'Konsultasikan dulu dengan dokter. Hentikan bila pusing, gemetar, atau hampir pingsan.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, AppSizes.button)),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tidak termasuk, lanjut'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    ref.read(puasaProvider.notifier).mulai();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(puasaProvider);
    final c = ref.read(puasaProvider.notifier);
    final mulai = p.mulai;
    const gap = SizedBox(height: AppSizes.buttonGap);
    final custom = p.custom;

    return Scaffold(
      appBar: AppBar(title: const Text('Puasa')),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
        if (mulai == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text('Belum puasa. Target berikutnya ${p.jam} jam.', textAlign: TextAlign.center),
            ),
          )
        else ...[
          CountdownCard(label: 'Sisa waktu puasa', start: mulai, duration: Duration(hours: p.jam)),
          gap,
          Text('Mulai ${_jam(mulai)}, selesai ${_jam(mulai.add(Duration(hours: p.jam)))}', textAlign: TextAlign.center),
        ],
        gap,
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          for (final (nama, jam) in metodeList)
            ChoiceChip(label: Text(nama), selected: !custom && p.jam == jam, onSelected: (_) => c.pilihJam(jam)),
          ChoiceChip(label: const Text('Custom'), selected: custom, onSelected: (_) => c.pilihJam(14, custom: true)),
        ]),
        if (custom)
          Slider(
            min: 12, max: 20, divisions: 8, label: '${p.jam} jam',
            value: p.jam.clamp(12, 20).toDouble(),
            onChanged: (v) => c.pilihJam(v.round(), custom: true),
          ),
        if (custom) Text('${p.jam} jam puasa', textAlign: TextAlign.center),
        if (p.jam >= 20) ...[gap, const Text('Metode ini cukup berat. Tidak disarankan untuk pemula atau setiap hari.')],
        if (mulai != null) ...[
          gap,
          const Text('Bagaimana rasanya? (opsional)'),
          gap,
          Wrap(spacing: AppSpacing.sm, children: [
            for (final r in ['Baik', 'Lapar', 'Lemas', 'Pusing'])
              ChoiceChip(label: Text(r), selected: p.perasaan == r, onSelected: (_) => c.catatPerasaan(r)),
          ]),
          if (p.perasaan == 'Lemas' || p.perasaan == 'Pusing')
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: Text('Tidak apa-apa berhenti sekarang. Minum dan makan dulu. Bila tidak membaik, hubungi tenaga medis.'),
            ),
        ],
      ]),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: mulai == null
            ? AppButton(label: 'Mulai puasa', icon: Icons.play_arrow, onPressed: () => _mulai(context, ref))
            : AppButton.secondary(label: 'Akhiri puasa', icon: Icons.stop, onPressed: c.selesai),
      ),
    );
  }
}
