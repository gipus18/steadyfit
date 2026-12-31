import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/food_item.dart';
import '../../../core/database/nutrition.dart';
import '../data/dummy_log.dart';

typedef Deteksi = ({FoodItem food, Porsi porsi});

final favoritProvider = NotifierProvider<FavoritController, Set<int>>(FavoritController.new);

class FavoritController extends Notifier<Set<int>> {
  void pulihkan(Set<int> v) => state = v;

  @override
  Set<int> build() => {1, 7, 8};

  void toggle(int id) => state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
}

/// Makanan buatan user (catat cepat), bisa dicari lagi.
final buatanProvider = NotifierProvider<BuatanController, List<FoodItem>>(BuatanController.new);

class BuatanController extends Notifier<List<FoodItem>> {
  void pulihkan(List<FoodItem> v) => state = v;

  @override
  List<FoodItem> build() => const [];

  void simpan(FoodItem f) {
    if (!state.any((x) => x.id == f.id)) state = [...state, f];
  }

  /// Kalori per porsi saja, makro dibiarkan kosong (ditandai "perkiraan").
  FoodItem tambah(String nama, double kkal, {bool perkiraan = true}) {
    final f = FoodItem(id: 1000 + state.length, nama: perkiraan ? '$nama (perkiraan)' : nama, kategori: 'Buatan', tipe: 'olahan',
        energiKkal: kkal, proteinG: 0, lemakG: 0, karbohidratG: 0, porsiNama: 'porsi', porsiGram: 100);
    state = [...state, f];
    return f;
  }
}

/// null = belum ada hasil foto.
final scanProvider = NotifierProvider<ScanController, List<Deteksi>?>(ScanController.new);

class ScanController extends Notifier<List<Deteksi>?> {
  @override
  List<Deteksi>? build() => null;

  void isi(List<FoodItem> foods) => state = [for (final f in foods) (food: f, porsi: Porsi.sedang)];

  /// Simulasi. Versi asli mengirim foto ke layanan AI di server.
  Future<void> simulasi() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    state = [
      (food: dummyFoods[0], porsi: Porsi.sedang),
      (food: dummyFoods[1], porsi: Porsi.sedang),
      (food: dummyFoods[3], porsi: Porsi.kecil),
      (food: dummyFoods[5], porsi: Porsi.sedang),
    ];
  }

  void ubah(int i, Deteksi d) => state = [...state!]..[i] = d;

  void hapus(int i) {
    final baru = [...state!]..removeAt(i);
    state = baru.isEmpty ? null : baru;
  }

  void batal() => state = null;
}
