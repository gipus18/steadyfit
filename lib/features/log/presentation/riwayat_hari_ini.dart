import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/riwayat_controller.dart';
import 'form_manual.dart';

/// Tiga catatan terbaru saja; sisanya lewat "Lihat semua".
class RiwayatHariIni extends ConsumerStatefulWidget {
  const RiwayatHariIni({super.key, required this.olahraga});
  final bool olahraga;

  @override
  ConsumerState<RiwayatHariIni> createState() => _RiwayatHariIniState();
}

class _RiwayatHariIniState extends ConsumerState<RiwayatHariIni> {
  var _semua = false;

  void _hapus(Entri e) {
    final c = ref.read(riwayatProvider.notifier);
    c.hapus(e);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text('${e.nama} dihapus'),
          showCloseIcon: true,
          action: SnackBarAction(label: 'Urungkan', onPressed: () => c.kembalikan(e))));
  }

  Future<void> _edit(Entri e) async {
    final h = await formManual(context, judul: 'Edit catatan', nama: e.nama, kkal: e.kkal);
    if (h != null && mounted) ref.read(riwayatProvider.notifier).ganti(e, e.ubah(h.$1, h.$2));
  }

  @override
  Widget build(BuildContext context) {
    final daftar = [
      for (final e in ref.watch(riwayatProvider).reversed)
        if (e.olahraga == widget.olahraga) e
    ];
    final total = daftar.fold<int>(0, (a, e) => a + e.kkal);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: [
          ListTile(
            title: Text(widget.olahraga ? 'Olahraga hari ini' : 'Makan hari ini',
                style: Theme.of(context).textTheme.titleMedium),
            trailing: Text('$total kkal'),
          ),
          if (daftar.isEmpty)
            const Padding(padding: EdgeInsets.all(12), child: Text('Belum ada catatan. Yuk mulai 🌱')),
          for (final e in _semua ? daftar : daftar.take(3))
            ListTile(
              key: ValueKey(e.id),
              dense: true,
              leading: Icon(e.olahraga ? Icons.directions_run : Icons.restaurant),
              title: Text(e.nama),
              subtitle: Text(e.olahraga ? '${e.menit} menit · ${e.kkal} kkal' : '${e.kkal} kkal'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(e)),
                IconButton(tooltip: 'Hapus', icon: const Icon(Icons.delete_outline), onPressed: () => _hapus(e)),
              ]),
            ),
          if (daftar.length > 3)
            TextButton(
              onPressed: () => setState(() => _semua = !_semua),
              child: Text(_semua ? 'Ringkas' : 'Lihat semua (${daftar.length})'),
            ),
        ]),
      ),
    );
  }
}
