import 'package:flutter_riverpod/flutter_riverpod.dart';

class Profil {
  const Profil({this.pria = false, this.usia = 30, this.tinggi = 160, this.berat = 65, this.target = 58,
    this.aktivitas = 1.375, this.targetAir = 8, this.targetSayur = 3, this.targetTidur = 7, this.nama = '', this.foto});

  final bool pria;
  final String nama;
  final String? foto; // base64
  final int usia, targetAir, targetSayur, targetTidur;
  final double tinggi, berat, target, aktivitas;

  double get _m2 => (tinggi / 100) * (tinggi / 100);
  double get bmi => berat / _m2;
  // Acuan Asia-Pasifik 18,5-22,9
  double get idealMin => 18.5 * _m2;
  double get idealMax => 22.9 * _m2;

  /// Mifflin-St Jeor. Defisit hanya untuk dewasa dengan target yang aman.
  int get kalori {
    final tdee = (10 * berat + 6.25 * tinggi - 5 * usia + (pria ? 5 : -161)) * aktivitas;
    if (!bolehDefisit) return tdee.round();
    final batas = pria ? 1500 : 1200;
    final hasil = tdee - 500;
    return (hasil < batas ? batas : hasil).round();
  }

  bool get bolehDefisit => usia >= 18 && target < berat && target >= idealMin;
  int get protein => (1.4 * berat).round();

  Profil copyWith({bool? pria, int? usia, double? tinggi, double? berat, double? target, double? aktivitas,
          int? targetAir, int? targetSayur, int? targetTidur, String? nama, String? foto}) =>
      Profil(pria: pria ?? this.pria, usia: usia ?? this.usia, tinggi: tinggi ?? this.tinggi,
          berat: berat ?? this.berat, target: target ?? this.target, aktivitas: aktivitas ?? this.aktivitas,
          targetAir: targetAir ?? this.targetAir, targetSayur: targetSayur ?? this.targetSayur,
          targetTidur: targetTidur ?? this.targetTidur, nama: nama ?? this.nama, foto: foto ?? this.foto);
}

final profilProvider = NotifierProvider<ProfilController, Profil>(ProfilController.new);

class ProfilController extends Notifier<Profil> {
  @override
  Profil build() => const Profil();

  void ubah(Profil p) => state = p;
}

typedef Pengingat = ({String nama, String pesan, bool aktif, int menit});

final pengingatProvider = NotifierProvider<PengingatController, List<Pengingat>>(PengingatController.new);

class PengingatController extends Notifier<List<Pengingat>> {
  @override
  List<Pengingat> build() => [
        (nama: 'Ukur badan', pesan: 'Mulai minggu ke-2, lalu tiap 2 minggu', aktif: true, menit: 7 * 60),
        (nama: 'Puasa', pesan: 'Saat mulai dan selesai', aktif: true, menit: 20 * 60),
        (nama: 'Olahraga', pesan: 'Waktunya bergerak sebentar', aktif: false, menit: 17 * 60),
        (nama: 'Protein', pesan: 'Hanya kalau masih kurang', aktif: false, menit: 18 * 60),
        (nama: 'Air putih', pesan: 'Sudah minum lagi?', aktif: false, menit: 10 * 60),
        (nama: 'Sayur', pesan: 'Tambahkan sayur saat makan', aktif: false, menit: 12 * 60),
        (nama: 'Tidur', pesan: 'Saatnya bersiap tidur', aktif: false, menit: 22 * 60),
      ];

  void ubah(int i, {bool? aktif, int? menit}) {
    final p = state[i];
    state = [...state]..[i] = (nama: p.nama, pesan: p.pesan, aktif: aktif ?? p.aktif, menit: menit ?? p.menit);
  }
}

typedef Kebiasaan = ({int air, int sayur, double tidur});

final kebiasaanProvider = NotifierProvider<KebiasaanController, Kebiasaan>(KebiasaanController.new);

class KebiasaanController extends Notifier<Kebiasaan> {
  void pulihkan(Kebiasaan v) => state = v;

  @override
  Kebiasaan build() => (air: 3, sayur: 1, tidur: 6);

  void air(int d) => state = (air: (state.air + d).clamp(0, 20), sayur: state.sayur, tidur: state.tidur);
  void sayur(int d) => state = (air: state.air, sayur: (state.sayur + d).clamp(0, 10), tidur: state.tidur);
  void tidur(double d) => state = (air: state.air, sayur: state.sayur, tidur: (state.tidur + d).clamp(0.0, 14.0));
}

typedef Ai = ({String url, String kode});

final aiProvider = NotifierProvider<AiController, Ai>(AiController.new);

class AiController extends Notifier<Ai> {
  @override
  Ai build() => (url: '', kode: '');

  void ubah(Ai v) => state = v;
}
