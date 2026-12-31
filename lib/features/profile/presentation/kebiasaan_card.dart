import '../../../core/widgets/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/profil_controller.dart';

class KebiasaanCard extends ConsumerWidget {
  const KebiasaanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ref.watch(kebiasaanProvider);
    final p = ref.watch(profilProvider);
    final c = ref.read(kebiasaanProvider.notifier);
    Widget baris(Widget icon, Color warna, String judul, String isi, double porsi, VoidCallback kurang,
            VoidCallback tambah) =>
        ListTile(
          leading: CircleAvatar(backgroundColor: warna.withValues(alpha: 0.18), child: icon),
          title: Text(judul),
          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isi),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: porsi.clamp(0.0, 1.0), color: warna, minHeight: 6, semanticsLabel: judul),
          ]),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(tooltip: 'Kurangi $judul', onPressed: kurang, icon: const Icon(Icons.remove)),
            IconButton.filled(
              tooltip: 'Tambah $judul',
              style: IconButton.styleFrom(backgroundColor: warna, foregroundColor: Colors.black87),
              onPressed: tambah,
              icon: const Icon(Icons.add),
            ),
          ]),
        );
    return Card(
      child: Column(children: [
        baris(const KIcon(svg_air), const Color(0xFF29A9E0), 'Air putih', '${k.air} dari ${p.targetAir} gelas',
            k.air / p.targetAir, () => c.air(-1), () => c.air(1)),
        baris(const KIcon(svg_sayur), const Color(0xFF5CB338), 'Sayur', '${k.sayur} dari ${p.targetSayur} porsi',
            k.sayur / p.targetSayur, () => c.sayur(-1), () => c.sayur(1)),
        baris(const KIcon(svg_bulan), const Color(0xFF9B7BE8), 'Tidur semalam',
            '${k.tidur.toString().replaceAll('.', ',')} dari ${p.targetTidur} jam', k.tidur / p.targetTidur,
            () => c.tidur(-0.5), () => c.tidur(0.5)),
      ]),
    );
  }
}
