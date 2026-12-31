import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/food_item.dart';
import '../../../core/database/nutrition.dart';
import '../../log/application/riwayat_controller.dart';
import '../../profile/application/profil_controller.dart';
import '../data/day_summary.dart';

final homeProvider = NotifierProvider<HomeController, DaySummary>(HomeController.new);

class HomeController extends Notifier<DaySummary> {
  void pulihkan(DaySummary v) => state = v;

  @override
  DaySummary build() {
    ref.listen(profilProvider, (_, p) => state = state.copyWith(targetDasar: p.kalori));
    return DaySummary(targetDasar: ref.read(profilProvider).kalori);
  }

  /// Mengembalikan keadaan sebelumnya untuk tombol Urungkan.
  DaySummary catat(FoodItem food, [Porsi porsi = Porsi.sedang]) {
    final before = state;
    final g = hitungPorsi(food, porsi);
    state = state.copyWith(
      dimakan: state.dimakan + g.kkal.round(),
      protein: state.protein + g.protein,
      karbo: state.karbo + g.karbo,
      lemak: state.lemak + g.lemak,
    );
    ref.read(riwayatProvider.notifier).tambah(Entri(id: DateTime.now().microsecondsSinceEpoch, nama: food.nama,
        kkal: g.kkal.round(), foodId: food.id, p: g.protein, k: g.karbo, l: g.lemak));
    return before;
  }

  /// Membatalkan catatan terakhir (tombol Urungkan di Home).
  void urungkan(DaySummary before) {
    final r = ref.read(riwayatProvider);
    if (r.isNotEmpty) ref.read(riwayatProvider.notifier).hapus(r.last);
  }

  /// Dipakai saat centang Meal Plan dilepas.
  void batalCatat(FoodItem food) {
    for (final e in ref.read(riwayatProvider).reversed) {
      if (e.foodId == food.id && e.nama == food.nama) {
        ref.read(riwayatProvider.notifier).hapus(e);
        return;
      }
    }
  }

  void catatOlahraga(String nama, int menit, int kkal, int tambahTarget) {
    ref.read(riwayatProvider.notifier).tambah(Entri(id: DateTime.now().microsecondsSinceEpoch, nama: nama,
        kkal: kkal, menit: menit, tambahTarget: tambahTarget));
    state = state.copyWith(olahraga: state.olahraga + tambahTarget);
  }

  /// arah 1 = tambah, -1 = kurangi total sesuai satu catatan.
  void geser(Entri e, int arah) {
    if (e.olahraga) {
      state = state.copyWith(olahraga: (state.olahraga + arah * e.tambahTarget).clamp(0, 100000));
      return;
    }
    double n(double a, double b) => a + arah * b < 0 ? 0 : a + arah * b;
    state = state.copyWith(
      dimakan: (state.dimakan + arah * e.kkal).clamp(0, 100000),
      protein: n(state.protein, e.p),
      karbo: n(state.karbo, e.k),
      lemak: n(state.lemak, e.l),
    );
  }

  void setLangkah(int v) => state = state.copyWith(langkah: v);

  void setModeSibuk(bool v) => state = state.copyWith(modeSibuk: v);
}
