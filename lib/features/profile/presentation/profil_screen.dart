import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/format.dart';
import '../../../core/services/pilih_foto.dart';
import '../application/profil_controller.dart';
import 'avatar.dart';

String _satu(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(profilProvider);
    final c = ref.read(profilProvider.notifier);
    final ingat = ref.watch(pengingatProvider);
    final judul = Theme.of(context).textTheme.titleLarge;
    const gap = SizedBox(height: AppSizes.buttonGap);

    Widget isian(String label, num awal, double min, double max, void Function(double) simpan) => TextFormField(
          initialValue: '$awal'.replaceAll('.0', ''),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (t) {
            final v = double.tryParse((t ?? '').replaceAll(',', '.'));
            return v == null || v < min || v > max ? 'Isi ${min.round()} sampai ${max.round()}' : null;
          },
          onChanged: (t) {
            final v = double.tryParse(t.replaceAll(',', '.'));
            if (v != null && v >= min && v <= max) simpan(v);
          },
        );

    Widget pilihan<T>(Map<T, String> opsi, T nilai, void Function(T) simpan) => Wrap(spacing: AppSpacing.sm, children: [
          for (final e in opsi.entries)
            ChoiceChip(label: Text(e.value), selected: e.key == nilai, onSelected: (_) => simpan(e.key)),
        ]);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & pengingat')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: AvatarProfil(profil: p, radius: 44)),
          TextButton.icon(
            icon: const Icon(Icons.photo_camera),
            label: const Text('Pilih foto profil'),
            onPressed: () async {
              final foto = await pilihFoto();
              if (foto != null) c.ubah(ref.read(profilProvider).copyWith(foto: foto));
            },
          ),
          TextFormField(
            initialValue: p.nama,
            decoration: const InputDecoration(labelText: 'Nama panggilan'),
            onChanged: (v) => c.ubah(p.copyWith(nama: v.trim())),
          ),
          gap,
          pilihan({false: 'Perempuan', true: 'Laki-laki'}, p.pria, (v) => c.ubah(p.copyWith(pria: v))),
          isian('Usia', p.usia, 13, 90, (v) => c.ubah(p.copyWith(usia: v.round()))),
          isian('Tinggi (cm)', p.tinggi, 120, 220, (v) => c.ubah(p.copyWith(tinggi: v))),
          isian('Berat (kg)', p.berat, 30, 250, (v) => c.ubah(p.copyWith(berat: v))),
          isian('Target berat (kg)', p.target, 30, 250, (v) => c.ubah(p.copyWith(target: v))),
          gap,
          pilihan({1.2: 'Banyak duduk', 1.375: 'Ringan', 1.55: 'Aktif'}, p.aktivitas, (v) => c.ubah(p.copyWith(aktivitas: v))),
          gap,
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text('BMI ${_satu(p.bmi)}\n'
                  'Berat ideal ${_satu(p.idealMin)}–${_satu(p.idealMax)} kg\n'
                  'Kalori harian ${ribuan(p.kalori)} kkal\n'
                  'Protein sekitar ${p.protein} g\n'
                  '${p.bolehDefisit ? 'Sudah termasuk defisit 500 kkal.' : 'Tanpa defisit: usia atau target berat tidak sesuai untuk penurunan.'}\n'
                  'Perkiraan, bukan saran medis. Tidak untuk ibu hamil atau menyusui.'),
            ),
          ),
          gap,
          Text('Target harian', style: judul),
          isian('Air putih (gelas)', p.targetAir, 4, 15, (v) => c.ubah(p.copyWith(targetAir: v.round()))),
          isian('Sayur (porsi)', p.targetSayur, 1, 8, (v) => c.ubah(p.copyWith(targetSayur: v.round()))),
          isian('Tidur (jam)', p.targetTidur, 6, 10, (v) => c.ubah(p.copyWith(targetTidur: v.round()))),
          const SizedBox(height: AppSpacing.lg),
          Text('AI foto makanan', style: judul),
          TextFormField(
            initialValue: ref.read(aiProvider).url,
            decoration: const InputDecoration(labelText: 'Alamat server (https://...workers.dev)'),
            onChanged: (v) => ref.read(aiProvider.notifier).ubah((url: v.trim(), kode: ref.read(aiProvider).kode)),
          ),
          TextFormField(
            initialValue: ref.read(aiProvider).kode,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Kode akses'),
            onChanged: (v) => ref.read(aiProvider.notifier).ubah((url: ref.read(aiProvider).url, kode: v.trim())),
          ),
          const Text('Foto dikirim ke Google Gemini. Pada paket gratis dapat dipakai Google untuk pengembangan produk.'),
          const SizedBox(height: AppSpacing.lg),
          Text('Pengingat', style: judul),
          const Text('Ketuk jam untuk mengubah. Notifikasi di HP belum aktif di versi ini.'),
          for (final (i, r) in ingat.indexed)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(r.nama),
              subtitle: Text(r.pesan),
              value: r.aktif,
              onChanged: (v) => ref.read(pengingatProvider.notifier).ubah(i, aktif: v),
              secondary: TextButton(
                onPressed: () async {
                  final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: r.menit ~/ 60, minute: r.menit % 60));
                  if (t != null) ref.read(pengingatProvider.notifier).ubah(i, menit: t.hour * 60 + t.minute);
                },
                child: Text('${(r.menit ~/ 60).toString().padLeft(2, '0')}.${(r.menit % 60).toString().padLeft(2, '0')}'),
              ),
            ),
        ]),
      ),
    );
  }
}
