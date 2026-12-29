import 'package:flutter_riverpod/flutter_riverpod.dart';

/// (nama, jam puasa). Custom dibatasi 12-20 jam.
const metodeList = [('16:8', 16), ('18:6', 18), ('20:4', 20), ('OMAD', 23)];

class Puasa {
  const Puasa({this.mulai, this.jam = 16, this.perasaan, this.setuju = false, this.custom = false});

  final DateTime? mulai; // null = sedang tidak puasa
  final int jam;
  final bool custom;
  final String? perasaan;
  final bool setuju; // sudah membaca peringatan keamanan
}

final puasaProvider = NotifierProvider<PuasaController, Puasa>(PuasaController.new);

class PuasaController extends Notifier<Puasa> {
  void pulihkan(Puasa v) => state = v;

  @override
  Puasa build() => Puasa(mulai: DateTime.now().subtract(const Duration(hours: 12)));

  void pilihJam(int jam, {bool custom = false}) =>
      state = Puasa(mulai: state.mulai, jam: jam, setuju: state.setuju, custom: custom);

  void mulai() => state = Puasa(mulai: DateTime.now(), jam: state.jam, setuju: true, custom: state.custom);

  void selesai() => state = Puasa(jam: state.jam, setuju: state.setuju, custom: state.custom);

  void catatPerasaan(String p) => state = Puasa(mulai: state.mulai, jam: state.jam, perasaan: p, setuju: state.setuju, custom: state.custom);
}
