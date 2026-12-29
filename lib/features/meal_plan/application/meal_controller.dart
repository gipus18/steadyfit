import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/food_item.dart';
import '../data/menu.dart';

class Rencana {
  const Rencana({this.hari = 0, this.hindari = const {}, this.geser = const {}, this.dicatat = const {}, this.acak = 0, this.manual = const {}});

  final int hari, acak; // hari 0 = hari ini
  final Set<String> hindari;
  final Map<String, int> geser;
  final Map<String, Menu> manual; // pilihan sendiri, kunci 'hari-slot'
  final Map<int, FoodItem> dicatat; // yang sudah dicatat hari ini, per slot

  Menu? menu(int h, int slot, bool sibuk) {
    final pilihan = manual['$h-$slot'];
    if (pilihan != null) return pilihan;
    var c = menuList.where((m) => m.slot == slot && !hindari.any((h) => m.tag.contains(h) || m.nama.toLowerCase().contains(h.toLowerCase())) && (!sibuk || m.praktis)).toList();
    if (c.isEmpty) return null;
    return c[(h + slot + acak + (geser['$h-$slot'] ?? 0)) % c.length];
  }

  Rencana copyWith({int? hari, int? acak, Set<String>? hindari, Map<String, int>? geser, Map<int, FoodItem>? dicatat, Map<String, Menu>? manual}) => Rencana(
      manual: manual ?? this.manual,
      hari: hari ?? this.hari, acak: acak ?? this.acak, hindari: hindari ?? this.hindari,
      geser: geser ?? this.geser, dicatat: dicatat ?? this.dicatat);
}

final rencanaProvider = NotifierProvider<RencanaController, Rencana>(RencanaController.new);

class RencanaController extends Notifier<Rencana> {
  void pulihkan(Rencana v) => state = v;

  @override
  Rencana build() => const Rencana();

  void hari(int h) => state = state.copyWith(hari: h);
  void buatUlang() => state = state.copyWith(acak: state.acak + 1, geser: {});
  void ganti(int slot) {
    final key = '${state.hari}-$slot';
    state = state.copyWith(geser: {...state.geser, key: (state.geser[key] ?? 0) + 1}, manual: {...state.manual}..remove(key));
  }

  /// null = kembali ke menu otomatis.
  void pilih(int slot, Menu? m) {
    final baru = {...state.manual};
    final key = '${state.hari}-$slot';
    m == null ? baru.remove(key) : baru[key] = m;
    state = state.copyWith(manual: baru);
  }

  void pantang(String t, bool v) => state = state.copyWith(hindari: v ? {...state.hindari, t} : ({...state.hindari}..remove(t)));
  void tandai(int slot, FoodItem f) => state = state.copyWith(dicatat: {...state.dicatat, slot: f});
  void lepas(int slot) => state = state.copyWith(dicatat: {...state.dicatat}..remove(slot));
}
