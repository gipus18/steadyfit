import '../../../core/widgets/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/food_item.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/format.dart';
import '../../home/application/home_controller.dart';
import '../../profile/application/profil_controller.dart';
import '../application/meal_controller.dart';
import '../data/menu.dart';

final _porsiLabel = {0.75: '¾', 1.0: '1', 1.25: '1¼', 1.5: '1½'};

class MealScreen extends ConsumerWidget {
  const MealScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(rencanaProvider);
    final c = ref.read(rencanaProvider.notifier);
    final sibuk = ref.watch(homeProvider.select((s) => s.modeSibuk));
    final target = ref.watch(profilProvider.select((p) => p.kalori));
    const gap = SizedBox(height: AppSizes.buttonGap);
    var total = 0.0;
    final kartu = <Widget>[];

    for (var slot = 0; slot < slotNama.length; slot++) {
      final m = r.menu(r.hari, slot, sibuk);
      if (m == null) {
        kartu.add(Card(child: ListTile(title: Text(slotNama[slot]), subtitle: const Text('Tidak ada menu yang cocok.'))));
        kartu.add(gap);
        continue;
      }
      // Porsi disesuaikan target, dibulatkan per seperempat.
      final sendiri = r.manual.containsKey('${r.hari}-$slot');
      final f = sendiri ? 1.0 : ((target * slotPorsi[slot] / m.kkal * 4).round() / 4).clamp(0.75, 1.5).toDouble();
      final kkal = m.kkal * f;
      total += (r.hari == 0 ? r.dicatat[slot]?.energiKkal : null) ?? kkal;
      final catatan = r.hari == 0 ? r.dicatat[slot] : null;
      final sudah = catatan != null;
      kartu.add(Card(
        child: ListTile(
          onTap: sudah
              ? null
              : () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) => _PilihMenu(slot: slot),
                  ),
          leading: CircleAvatar(
            backgroundColor: const [Color(0xFFFFF0CF), Color(0xFFFFE3D3), Color(0xFFE6E6FB), Color(0xFFFDE3EC)][slot],
            child: KIcon(const [svg_sarapan, svg_siang, svg_malam, svg_camilan][slot]),
          ),
          title: Text(catatan?.nama ?? m.nama),
          subtitle: Text(catatan != null
              ? '${slotNama[slot]} · ${catatan.energiKkal.round()} kkal · sudah dimakan'
              : '${slotNama[slot]} · ${_porsiLabel[f]} porsi · ${kkal.round()} kkal${sendiri ? ' · pilihanmu' : ''}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              tooltip: 'Ganti menu',
              icon: const Icon(Icons.edit_outlined),
              onPressed: sudah
                  ? null
                  : () => showModalBottomSheet<void>(
                      context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => _PilihMenu(slot: slot)),
            ),
            if (r.hari == 0)
              IconButton.filledTonal(
                tooltip: sudah ? 'Batalkan centang' : 'Sudah dimakan',
                isSelected: sudah,
                icon: const Icon(Icons.check),
                selectedIcon: const Icon(Icons.undo),
                onPressed: () {
                  final home = ref.read(homeProvider.notifier);
                  if (catatan != null) {
                    home.batalCatat(catatan);
                    c.lepas(slot);
                    return;
                  }
                  final makanan = FoodItem(id: 2000 + slot, nama: m.nama, kategori: 'Menu',
                      tipe: 'olahan', energiKkal: kkal, proteinG: m.p * f, karbohidratG: m.k * f, lemakG: m.l * f,
                      porsiNama: 'porsi', porsiGram: 100);
                  home.catat(makanan);
                  c.tandai(slot, makanan);
                },
              ),
          ]),
        ),
      ));
      kartu.add(gap);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Meal Plan')),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
        Row(children: [
          for (var h = 0; h < 7; h++) Expanded(child: _Tanggal(h: h, dipilih: r.hari == h, onTap: () => c.hari(h))),
        ]),
        const SizedBox(height: AppSpacing.sm),
        const Text('Ketuk pensil untuk memilih atau menulis menu sendiri.'),
        gap,
        ...kartu,
        Text('Total ${ribuan(total.round())} dari target ${ribuan(target)} kkal', textAlign: TextAlign.center),
        ExpansionTile(
          title: const Text('Hindari makanan'),
          shape: const Border(),
          children: [
            Wrap(spacing: AppSpacing.sm, children: [
              for (final t in pantangan)
                FilterChip(label: Text(t), selected: r.hindari.contains(t), onSelected: (v) => c.pantang(t, v)),
              for (final t in r.hindari.where((t) => !pantangan.contains(t)))
                InputChip(label: Text(t), onDeleted: () => c.pantang(t, false)),
            ]),
            _TambahPantangan(onTambah: (t) => c.pantang(t, true)),
          ],
        ),
      ]),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: AppButton.secondary(label: 'Buat ulang menu', icon: Icons.refresh, onPressed: c.buatUlang),
      ),
    );
  }
}

class _PilihMenu extends ConsumerStatefulWidget {
  const _PilihMenu({required this.slot});
  final int slot;

  @override
  ConsumerState<_PilihMenu> createState() => _PilihMenuState();
}

class _PilihMenuState extends ConsumerState<_PilihMenu> {
  // Terisi nama lama kalau menu ini ditulis manual atau dipilih sendiri.
  late final Menu? _lama = ref.read(rencanaProvider).manual['${ref.read(rencanaProvider).hari}-${widget.slot}'];
  late var _nama = _lama?.nama ?? '';

  void _pakai(Menu? m) {
    ref.read(rencanaProvider.notifier).pilih(widget.slot, m);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              initialValue: _nama,
              decoration: const InputDecoration(labelText: 'Tulis menu sendiri'),
              onChanged: (v) => setState(() => _nama = v.trim()),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: AppSpacing.sm, children: [
              for (final (label, kkal) in [('Ringan', 150.0), ('Sedang', 350.0), ('Berat', 600.0)])
                ChoiceChip(
                  label: Text('$label ±${kkal.round()}'),
                  selected: _lama?.kkal == kkal,
                  onSelected: _nama.isEmpty ? null : (_) => _pakai(Menu(widget.slot, _nama, kkal, 0, 0, 0)),
                ),
            ]),
            for (final m in menuList.where((m) => m.slot == widget.slot))
              ListTile(title: Text(m.nama), subtitle: Text('${m.kkal.round()} kkal'), onTap: () => _pakai(m)),
            TextButton(onPressed: () => _pakai(null), child: const Text('Kembali ke menu otomatis')),
          ]),
        ),
      );
}

/// Kotak tanggal; hari ini diberi bingkai dan titik.
class _Tanggal extends StatelessWidget {
  const _Tanggal({required this.h, required this.dipilih, required this.onTap});

  final int h;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final d = DateTime(now.year, now.month, now.day + h);
    final w = Theme.of(context).colorScheme;
    final teks = dipilih ? w.onPrimary : w.onSurface;
    TextStyle gaya(double ukuran) => TextStyle(fontSize: ukuran, color: teks, fontWeight: FontWeight.w600);
    return Semantics(
      button: true,
      selected: dipilih,
      label: '${h == 0 ? 'Hari ini, ' : ''}${tanggalSingkat(d)}',
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: dipilih ? w.primary : w.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: h == 0 ? BorderSide(color: w.primary, width: 2) : BorderSide.none,
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(children: [
                Text(hariSingkat[d.weekday - 1], style: gaya(11)),
                Text('${d.day}', style: gaya(17)),
                Text(bulanSingkat[d.month - 1], style: gaya(11)),
                Icon(Icons.circle, size: 6, color: h == 0 ? teks : Colors.transparent),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TambahPantangan extends StatefulWidget {
  const _TambahPantangan({required this.onTambah});
  final ValueChanged<String> onTambah;

  @override
  State<_TambahPantangan> createState() => _TambahPantanganState();
}

class _TambahPantanganState extends State<_TambahPantangan> {
  final _teks = TextEditingController();

  @override
  void dispose() {
    _teks.dispose();
    super.dispose();
  }

  void _kirim() {
    final t = _teks.text.trim();
    if (t.length < 3) return;
    widget.onTambah(t);
    _teks.clear();
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _teks,
        onSubmitted: (_) => _kirim(),
        decoration: InputDecoration(
          labelText: 'Tambah makanan yang dihindari',
          suffixIcon: IconButton(tooltip: 'Tambah', icon: const Icon(Icons.add), onPressed: _kirim),
        ),
      );
}
