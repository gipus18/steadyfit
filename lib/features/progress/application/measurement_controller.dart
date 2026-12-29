import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/measurement.dart';

final ukuranProvider = NotifierProvider<UkuranController, List<Catatan>>(UkuranController.new);

class UkuranController extends Notifier<List<Catatan>> {
  void pulihkan(List<Catatan> v) => state = v;

  @override
  List<Catatan> build() {
    final now = DateTime.now();
    Catatan c(int hari, double berat, double perut, double pinggang, double paha, double lengan) =>
        Catatan(now.subtract(Duration(days: hari)), {
          'Berat': berat, 'Lingkar perut': perut, 'Pinggang': pinggang, 'Paha': paha, 'Lengan atas': lengan,
        });
    return [c(42, 72, 92, 84, 58, 31), c(28, 71.4, 90, 82.5, 57.5, 30.5), c(14, 71.3, 88, 81, 56.5, 30)];
  }

  void tambah(Map<String, double> nilai) => state = [...state, Catatan(DateTime.now(), nilai)];
}
