import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/application/home_controller.dart';
import '../../meal_plan/application/meal_controller.dart';

class Entri {
  const Entri({required this.id, required this.nama, required this.kkal, this.foodId = 0, this.menit,
    this.p = 0, this.k = 0, this.l = 0, this.tambahTarget = 0});

  final int id, kkal, foodId, tambahTarget;
  final int? menit; // terisi = olahraga
  final double p, k, l;
  final String nama;
  bool get olahraga => menit != null;

  Entri ubah(String nama, int kkal) {
    final r = this.kkal == 0 ? 0.0 : kkal / this.kkal; // makro ikut proporsional
    return Entri(id: id, nama: nama, kkal: kkal, foodId: foodId, menit: menit, p: p * r, k: k * r, l: l * r,
        tambahTarget: tambahTarget > 0 ? kkal : 0);
  }

  List<Object?> keJson() => [id, nama, kkal, foodId, menit, p, k, l, tambahTarget];

  factory Entri.dariJson(List<dynamic> j) => Entri(id: j[0] as int, nama: j[1] as String, kkal: j[2] as int,
      foodId: j[3] as int, menit: j[4] as int?, p: (j[5] as num).toDouble(), k: (j[6] as num).toDouble(),
      l: (j[7] as num).toDouble(), tambahTarget: j[8] as int);
}

final riwayatProvider = NotifierProvider<RiwayatController, List<Entri>>(RiwayatController.new);

/// Satu-satunya daftar catatan hari ini. Total di Home selalu disesuaikan dari sini.
class RiwayatController extends Notifier<List<Entri>> {
  @override
  List<Entri> build() => const [];

  void pulihkan(List<Entri> v) => state = v;
  void tambah(Entri e) => state = [...state, e];

  void hapus(Entri e) {
    if (!state.any((x) => x.id == e.id)) return;
    state = [for (final x in state) if (x.id != e.id) x];
    ref.read(homeProvider.notifier).geser(e, -1);
    // Menu dari Meal Plan: centangnya ikut dilepas.
    if (e.foodId >= 2000 && e.foodId <= 2003) ref.read(rencanaProvider.notifier).lepas(e.foodId - 2000);
  }

  void kembalikan(Entri e) {
    state = [...state, e]..sort((a, b) => a.id - b.id);
    ref.read(homeProvider.notifier).geser(e, 1);
  }

  void ganti(Entri lama, Entri baru) {
    ref.read(homeProvider.notifier).geser(lama, -1);
    ref.read(homeProvider.notifier).geser(baru, 1);
    state = [for (final x in state) x.id == lama.id ? baru : x];
  }
}
