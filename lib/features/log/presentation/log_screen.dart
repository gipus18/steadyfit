import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/food_item.dart';
import '../../../core/database/nutrition.dart';
import '../../../core/database/text_utils.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/food_tile.dart';
import '../../../core/widgets/portion_selector.dart';
import '../../../core/services/ai_foto.dart';
import '../../home/application/home_controller.dart';
import '../../profile/application/profil_controller.dart';
import '../application/log_controller.dart';
import '../data/dummy_log.dart';

const _gap = SizedBox(height: AppSizes.buttonGap);

void _info(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text), showCloseIcon: true));

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key});

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  var _olahraga = false;
  var _memindai = false;
  var _query = '';
  var _jenis = 0;
  var _menit = 30;

  Future<void> _foto() async {
    setState(() => _memindai = true);
    final ai = ref.read(aiProvider);
    try {
      if (ai.url.isEmpty) {
        await ref.read(scanProvider.notifier).simulasi();
      } else {
        final foods = await kenaliFoto(ai.url, ai.kode);
        if (foods != null && mounted) ref.read(scanProvider.notifier).isi(foods);
      }
    } catch (e) {
      if (mounted) _info(context, e is String ? e : 'Foto belum bisa dianalisis.');
    }
    if (mounted) setState(() => _memindai = false);
  }

  Future<void> _koreksi(int i, Deteksi d) async {
    final pilihan = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(children: [
        ListTile(leading: const Icon(Icons.delete_outline), title: const Text('Hapus item ini'), onTap: () => Navigator.pop(context, -1)),
        for (final (n, f) in dummyFoods.indexed) ListTile(title: Text(f.nama), onTap: () => Navigator.pop(context, n)),
      ]),
    );
    if (pilihan == null || !mounted) return;
    final scan = ref.read(scanProvider.notifier);
    pilihan < 0 ? scan.hapus(i) : scan.ubah(i, (food: dummyFoods[pilihan], porsi: d.porsi));
  }

  List<Widget> _hasil(List<Deteksi> items) {
    final favorit = ref.watch(favoritProvider);
    var total = 0.0;
    for (final d in items) {
      total += hitungPorsi(d.food, d.porsi).kkal;
    }
    return [
      Text(ref.watch(aiProvider).url.isEmpty ? 'Hasil contoh. Ketuk nama makanan yang salah.' : 'Perkiraan AI. Cek sebelum dicatat.'),
      _gap,
      for (final (i, d) in items.indexed) ...[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ListTile(
                onTap: () => _koreksi(i, d),
                title: Text(d.food.nama),
                subtitle: Text('${d.food.caraMasak} · ${hitungPorsi(d.food, d.porsi).kkal.round()} kkal'),
                trailing: IconButton(
                  tooltip: 'Favorit',
                  icon: Icon(favorit.contains(d.food.id) ? Icons.favorite : Icons.favorite_border),
                  onPressed: () {
                    if (d.food.kategori == 'AI') ref.read(buatanProvider.notifier).simpan(d.food);
                    ref.read(favoritProvider.notifier).toggle(d.food.id);
                  },
                ),
              ),
              PortionSelector(value: d.porsi, onChanged: (p) => ref.read(scanProvider.notifier).ubah(i, (food: d.food, porsi: p))),
              ExpansionTile(
                title: const Text('Makro'),
                shape: const Border(),
                children: [
                  Text('Protein ${hitungPorsi(d.food, d.porsi).protein.round()} g · '
                      'Karbo ${hitungPorsi(d.food, d.porsi).karbo.round()} g · '
                      'Lemak ${hitungPorsi(d.food, d.porsi).lemak.round()} g'),
                  _gap,
                ],
              ),
            ]),
          ),
        ),
        _gap,
      ],
      AppButton(
        label: 'Catat semua (${total.round()} kkal)',
        onPressed: () {
          for (final d in items) {
            ref.read(homeProvider.notifier).catat(d.food, d.porsi);
          }
          ref.read(scanProvider.notifier).batal();
          _info(context, '${items.length} makanan dicatat');
        },
      ),
      _gap,
      AppButton.secondary(label: 'Batal', onPressed: ref.read(scanProvider.notifier).batal),
    ];
  }

  List<Widget> _cari() {
    final favorit = ref.watch(favoritProvider);
    final q = normalize(_query);
    final semua = [...dummyFoods, ...ref.watch(buatanProvider)];
    final daftar = semua.where((f) => q.isEmpty ? favorit.contains(f.id) : fuzzyScore(q, normalize(f.nama)) != null).toList();
    void catat(FoodItem f) {
      ref.read(homeProvider.notifier).catat(f);
      _info(context, '${f.nama} dicatat');
    }

    return [
      AppButton(label: _memindai ? 'Memindai…' : 'Foto makanan', icon: Icons.camera_alt, onPressed: _memindai ? null : _foto),
      _gap,
      TextField(
        decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari makanan', border: OutlineInputBorder()),
        onChanged: (v) => setState(() => _query = v),
      ),
      _gap,
      Text(q.isEmpty ? 'Favorit' : 'Hasil pencarian', style: Theme.of(context).textTheme.titleMedium),
      _gap,
      if (daftar.isEmpty && q.isEmpty) const Text('Belum ada favorit. Tandai dari hasil foto.'),
      if (daftar.isEmpty && q.isNotEmpty) ..._tidakAda(q, semua, catat),
      for (final f in daftar) ...[FoodTile(food: f, onAdd: () => catat(f)), _gap],
    ];
  }

  List<Widget> _tidakAda(String q, List<FoodItem> semua, void Function(FoodItem) catat) {
    // Mirip = ada minimal satu kata yang cocok, mis. "ayam penyet" -> ayam goreng.
    final kata = q.split(' ');
    final mirip = semua.where((f) => kata.any((k) => fuzzyScore(k, normalize(f.nama)) != null)).take(3).toList();
    return [
      Text('"${_query.trim()}" belum ada.'),
      _gap,
      AppButton(label: _memindai ? 'Memindai…' : 'Foto dengan AI', icon: Icons.camera_alt, onPressed: _memindai ? null : _foto),
      if (mirip.isNotEmpty) ...[
        _gap,
        const Text('Atau pilih yang mirip'),
        _gap,
        for (final f in mirip) ...[FoodTile(food: f, onAdd: () => catat(f)), _gap],
      ],
      _gap,
      const Text('Atau catat cepat'),
      _gap,
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
        for (final (label, kkal) in [('Ringan', 150.0), ('Sedang', 350.0), ('Berat', 600.0)])
          ActionChip(
            label: Text('$label ±${kkal.round()} kkal'),
            onPressed: () => catat(ref.read(buatanProvider.notifier).tambah(_query.trim(), kkal)),
          ),
      ]),
    ];
  }

  List<Widget> _catatOlahraga() {
    final (nama, met, dariLangkah) = olahragaList[_jenis];
    final kkal = (met * 60 * _menit / 60).round(); // berat contoh 60 kg
    return [
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
        for (final (i, o) in olahragaList.indexed)
          ChoiceChip(label: Text(o.$1), selected: _jenis == i, onSelected: (_) => setState(() => _jenis = i)),
      ]),
      _gap,
      SegmentedButton<int>(
        segments: [for (final m in [15, 30, 45, 60]) ButtonSegment(value: m, label: Text('$m mnt'))],
        selected: {_menit},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _menit = s.first),
      ),
      _gap,
      Text(dariLangkah
          ? 'Sekitar $kkal kkal. Sudah dihitung dari langkah, jadi target tidak ditambah.'
          : 'Sekitar $kkal kkal, ditambahkan ke target hari ini.'),
      _gap,
      AppButton(
        label: 'Catat olahraga',
        onPressed: () {
          if (!dariLangkah) ref.read(homeProvider.notifier).olahraga(kkal);
          _info(context, '$nama $_menit menit dicatat');
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scan = ref.watch(scanProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Log')),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
        SegmentedButton<bool>(
          segments: const [ButtonSegment(value: false, label: Text('Makanan')), ButtonSegment(value: true, label: Text('Olahraga'))],
          selected: {_olahraga},
          onSelectionChanged: (s) => setState(() => _olahraga = s.first),
        ),
        _gap,
        ...(_olahraga ? _catatOlahraga() : scan != null ? _hasil(scan) : _cari()),
      ]),
    );
  }
}
