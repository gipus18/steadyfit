import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/food_item.dart';
import '../../../core/database/nutrition.dart';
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
    return before;
  }

  void urungkan(DaySummary before) =>
      state = before.copyWith(modeSibuk: state.modeSibuk, targetDasar: state.targetDasar);

  /// Kebalikan dari catat (porsi sedang).
  void batalCatat(FoodItem food) {
    final g = hitungPorsi(food, Porsi.sedang);
    double kurang(double a, double b) => a - b < 0 ? 0 : a - b;
    state = state.copyWith(
      dimakan: (state.dimakan - g.kkal.round()).clamp(0, 100000),
      protein: kurang(state.protein, g.protein),
      karbo: kurang(state.karbo, g.karbo),
      lemak: kurang(state.lemak, g.lemak),
    );
  }

  void olahraga(int kkal) => state = state.copyWith(olahraga: state.olahraga + kkal);

  void setModeSibuk(bool v) => state = state.copyWith(modeSibuk: v);
}
