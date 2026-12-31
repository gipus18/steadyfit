import '../../../core/widgets/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app.dart';
import '../../../core/database/food_item.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/countdown_card.dart';
import '../../../core/widgets/format.dart';
import '../../../core/router/home_shell.dart';
import '../../fasting/application/fasting_controller.dart';
import '../../profile/presentation/kebiasaan_card.dart';
import '../../profile/presentation/profil_screen.dart';
import '../../profile/application/profil_controller.dart';
import '../../profile/presentation/avatar.dart';
import '../application/home_controller.dart';

const _favorit = FoodItem(id: 1, nama: 'Nasi putih', kategori: 'Serealia', tipe: 'olahan',
    energiKkal: 180, proteinG: 3, lemakG: 0.3, karbohidratG: 39.8, porsiNama: 'centong', porsiGram: 100);

/// Mengikuti jam di HP, jadi sesuai zona waktu pengguna.
String _salam(int jam) => jam >= 4 && jam < 11
    ? 'Selamat pagi'
    : jam >= 11 && jam < 15
        ? 'Selamat siang'
        : jam >= 15 && jam < 18
            ? 'Selamat sore'
            : 'Selamat malam';

Future<void> _isiLangkah(BuildContext context, HomeController home) async {
  var teks = '';
  final hasil = await showDialog<int>(
    context: context,
    builder: (context) {
      void simpan() {
        final v = int.tryParse(teks.replaceAll('.', '').trim());
        Navigator.pop(context, v == null || v < 0 || v > 100000 ? null : v);
      }

      return AlertDialog(
        title: const Text('Langkah hari ini'),
        content: TextField(
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(helperText: 'Lihat angkanya di Apple Health atau jam pintar'),
          onChanged: (t) => teks = t,
          onSubmitted: (_) => simpan(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(onPressed: simpan, child: const Text('Simpan')),
        ],
      );
    },
  );
  if (hasil != null) home.setLangkah(hasil);
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(homeProvider);
    final profil = ref.watch(profilProvider);
    final puasa = ref.watch(puasaProvider);
    final home = ref.read(homeProvider.notifier);
    final dark = Theme.of(context).brightness == Brightness.dark;
    const gap = SizedBox(height: AppSizes.buttonGap);

    void info(String text, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action, showCloseIcon: true));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 84,
        title: Row(children: [
          AvatarProfil(profil: profil),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_salam(DateTime.now().hour), style: Theme.of(context).textTheme.bodyMedium),
              if (profil.nama.isNotEmpty)
                Text(profil.nama, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
              Text(tanggalSingkat(DateTime.now()), style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
        ]),
        actions: [
        IconButton(
          tooltip: 'Profil dan pengingat',
          icon: const Icon(Icons.person_outline),
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProfilScreen())),
        ),
        IconButton(
          tooltip: 'Ganti mode terang atau gelap',
          icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
          onPressed: () => ref.read(themeModeProvider.notifier).set(dark ? ThemeMode.light : ThemeMode.dark),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
        _Ringkasan(sisa: s.sisa, dimakan: s.dimakan, target: s.target),
        if (!s.modeSibuk) ...[
          gap,
          Row(children: [
            _Kotak(const KIcon(svg_telur), 'Protein', '${s.protein.round()} g'),
            const SizedBox(width: AppSpacing.sm),
            _Kotak(const KIcon(svg_nasi), 'Karbo', '${s.karbo.round()} g'),
            const SizedBox(width: AppSpacing.sm),
            _Kotak(const KIcon(svg_alpukat), 'Lemak', '${s.lemak.round()} g'),
            const SizedBox(width: AppSpacing.sm),
            _Kotak(const KIcon(svg_sepatu), 'Langkah ✎', ribuan(s.langkah),
                onTap: () => _isiLangkah(context, home)),
          ]),
        ],
        gap,
        if (puasa.mulai case final mulai?)
          CountdownCard(label: 'Sisa waktu puasa', start: mulai, duration: Duration(hours: puasa.jam))
        else
          Card(
            child: ListTile(
              title: const Text('Tidak sedang puasa'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => ref.read(tabProvider.notifier).pilih(3),
            ),
          ),
        gap,
        Card(
          child: ListTile(
            leading: const KIcon(svg_daun, size: 44),
            title: Text(ref.watch(kebiasaanProvider).air == 0 ? 'Yuk mulai dengan segelas air.' : 'Bagus, pelan-pelan saja ya 🌿'),
          ),
        ),
        gap,
        const KebiasaanCard(),
        gap,
        Card(
          child: SwitchListTile(
            title: const Text('Mode sibuk hari ini'),
            subtitle: Text(s.modeSibuk ? 'Rincian disembunyikan' : 'Tampilkan hanya kalori dan puasa'),
            value: s.modeSibuk,
            onChanged: home.setModeSibuk,
          ),
        ),
        if (!s.modeSibuk) ...[
          gap,
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              title: const Text('Rincian'),
              shape: const Border(),
              children: [
                for (final (label, value) in [
                  ('Tambahan target dari langkah', '${s.bonusLangkah} kkal'),
                  ('Tambahan target dari olahraga', '${s.olahraga} kkal'),
                ])
                  ListTile(dense: true, title: Text(label), trailing: Text(value)),
              ],
            ),
          ),
        ],
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(children: [
            Expanded(
              child: AppButton(label: 'Foto', icon: Icons.camera_alt, onPressed: () => ref.read(tabProvider.notifier).pilih(2)),
            ),
            const SizedBox(width: AppSizes.buttonGap),
            Expanded(
              child: AppButton.secondary(
                label: _favorit.nama,
                icon: Icons.favorite_border,
                onPressed: () {
                  final before = home.catat(_favorit);
                  info('${_favorit.nama} dicatat', action: SnackBarAction(label: 'Urungkan', onPressed: () => home.urungkan(before)));
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.sisa, required this.dimakan, required this.target});

  final int sisa, dimakan, target;

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final text = Theme.of(context).textTheme;
    final porsi = target <= 0 ? 0.0 : dimakan / target;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gelap ? const [Color(0xFF2A4A22), Color(0xFF1B2C1F)] : const [Color(0xFFE4F6C4), Color(0xFFC2E68F)],
        ),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(sisa >= 0 ? 'Sisa kalori' : 'Di atas target', style: text.titleMedium),
            FittedBox(
              child: Text(ribuan(sisa.abs()),
                  style: text.displayLarge?.copyWith(fontFeatures: AppTypography.tabularNums)),
            ),
            Text('${ribuan(dimakan)} dari ${ribuan(target)} kkal'),
          ]),
        ),
        const SizedBox(width: AppSpacing.md),
        SizedBox.square(
          dimension: 104,
          child: Stack(fit: StackFit.expand, children: [
            CircularProgressIndicator(
              value: porsi.clamp(0.0, 1.0),
              strokeWidth: 11,
              strokeCap: StrokeCap.round,
              backgroundColor: gelap ? Colors.white12 : Colors.white,
              color: porsi > 1 ? const Color(0xFFC98A12) : Theme.of(context).colorScheme.primary,
              semanticsLabel: 'Kalori terpakai',
            ),
            Center(child: Text('${(porsi * 100).round()}%', style: text.titleLarge)),
          ]),
        ),
      ]),
    );
  }
}

class _Kotak extends StatelessWidget {
  const _Kotak(this.ikon, this.label, this.nilai, {this.onTap});

  final VoidCallback? onTap;

  final Widget ikon;
  final String label, nilai;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Column(children: [
                ikon,
                const SizedBox(height: AppSpacing.xs),
                FittedBox(child: Text(label, style: const TextStyle(fontSize: 12))),
                FittedBox(child: Text(nilai, style: const TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ),
          ),
        ),
      );
}
