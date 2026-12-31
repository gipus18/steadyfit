import '../../features/progress/application/arsip.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/fasting/application/fasting_controller.dart';
import '../../features/home/application/home_controller.dart';
import '../../features/home/data/day_summary.dart';
import '../../features/log/application/log_controller.dart';
import '../../features/log/application/riwayat_controller.dart';
import '../../features/meal_plan/application/meal_controller.dart';
import '../../features/meal_plan/data/menu.dart';
import '../../features/profile/application/profil_controller.dart';
import '../../features/progress/application/measurement_controller.dart';
import '../../features/progress/data/measurement.dart';
import '../database/food_item.dart';

double _d(Object? v) => (v as num).toDouble();

/// Memulihkan data saat dibuka, lalu menyimpan setiap ada perubahan.
/// Di web memakai penyimpanan browser, di HP memakai penyimpanan aplikasi.
Future<void> sambungPenyimpanan(ProviderContainer c) async {
  final prefs = await SharedPreferences.getInstance();
  final hariIni = DateTime.now().toIso8601String().substring(0, 10);
  final hariBaru = prefs.getString('tanggal') != hariIni;
  await prefs.setString('tanggal', hariIni);

  void sambung<T>(ProviderListenable<T> p, String kunci, Object? Function(T) keJson,
      void Function(dynamic) pulihkan, {bool harian = false}) {
    final teks = prefs.getString(kunci);
    if (teks != null && !(harian && hariBaru)) {
      try {
        pulihkan(jsonDecode(teks));
      } catch (_) {} // data rusak: pakai nilai awal
    }
    c.listen<T>(p, (_, v) => prefs.setString(kunci, jsonEncode(keJson(v))), fireImmediately: true);
  }

  sambung<Ai>(aiProvider, 'ai', (a) => [a.url, a.kode],
      (j) => c.read(aiProvider.notifier).ubah((url: j[0] as String, kode: j[1] as String)));

  // Profil lebih dulu, karena target Home bergantung padanya.
  sambung<Profil>(profilProvider, 'profil',
      (p) => [p.pria, p.usia, p.tinggi, p.berat, p.target, p.aktivitas, p.targetAir, p.targetSayur, p.targetTidur, p.nama, p.foto],
      (j) => c.read(profilProvider.notifier).ubah(Profil(pria: j[0] as bool, usia: j[1] as int, tinggi: _d(j[2]),
          berat: _d(j[3]), target: _d(j[4]), aktivitas: _d(j[5]), targetAir: j[6] as int,
          targetSayur: j[7] as int, targetTidur: j[8] as int,
          nama: (j as List).length > 9 ? j[9] as String : '', foto: j.length > 10 ? j[10] as String? : null)));

  // Hari baru atau pemakaian pertama mulai dari nol, bukan data contoh.
  c.read(homeProvider.notifier).pulihkan(DaySummary(langkah: 0, dimakan: 0, protein: 0, karbo: 0, lemak: 0,
      targetDasar: c.read(profilProvider).kalori));
  c.read(kebiasaanProvider.notifier).pulihkan((air: 0, sayur: 0, tidur: 0));

  sambung<DaySummary>(homeProvider, 'home',
      (s) => [s.dimakan, s.protein, s.karbo, s.lemak, s.olahraga, s.modeSibuk, s.langkah],
      (j) => c.read(homeProvider.notifier).pulihkan(DaySummary(langkah: (j as List).length > 6 ? j[6] as int : 0, dimakan: j[0] as int, protein: _d(j[1]),
          karbo: _d(j[2]), lemak: _d(j[3]), olahraga: j[4] as int, modeSibuk: j[5] as bool,
          targetDasar: c.read(profilProvider).kalori)),
      harian: true);

  sambung<List<Entri>>(riwayatProvider, 'riwayat', (l) => [for (final e in l) e.keJson()],
      (j) => c.read(riwayatProvider.notifier).pulihkan([for (final x in j as List) Entri.dariJson(x as List)]),
      harian: true);

  sambung<Kebiasaan>(kebiasaanProvider, 'kebiasaan', (k) => [k.air, k.sayur, k.tidur],
      (j) => c.read(kebiasaanProvider.notifier).pulihkan((air: j[0] as int, sayur: j[1] as int, tidur: _d(j[2]))),
      harian: true);

  sambung<List<Pengingat>>(pengingatProvider, 'pengingat', (l) => [for (final r in l) [r.aktif, r.menit]], (j) {
    for (var i = 0; i < (j as List).length; i++) {
      c.read(pengingatProvider.notifier).ubah(i, aktif: j[i][0] as bool, menit: j[i][1] as int);
    }
  });

  // Ukuran tubuh: data contoh dibuang pada pemakaian pertama.
  c.read(ukuranProvider.notifier).pulihkan([]);
  sambung<List<Catatan>>(ukuranProvider, 'ukuran',
      (l) => [for (final x in l) {'t': x.tanggal.toIso8601String(), 'n': x.nilai}],
      (j) => c.read(ukuranProvider.notifier).pulihkan([
            for (final x in j as List)
              Catatan(DateTime.parse(x['t'] as String), (x['n'] as Map).map((k, v) => MapEntry(k as String, _d(v)))),
          ]));

  c.read(puasaProvider.notifier).pulihkan(const Puasa());
  sambung<Puasa>(puasaProvider, 'puasa',
      (p) => [p.mulai?.toIso8601String(), p.jam, p.setuju, p.custom, p.perasaan],
      (j) => c.read(puasaProvider.notifier).pulihkan(Puasa(mulai: j[0] == null ? null : DateTime.parse(j[0] as String),
          jam: j[1] as int, setuju: j[2] as bool, custom: j[3] as bool, perasaan: j[4] as String?)));

  sambung<Set<int>>(favoritProvider, 'favorit', (s) => s.toList(),
      (j) => c.read(favoritProvider.notifier).pulihkan((j as List).cast<int>().toSet()));

  sambung<List<FoodItem>>(buatanProvider, 'buatan', (l) => [for (final f in l) f.toMap()],
      (j) => c.read(buatanProvider.notifier).pulihkan(
          [for (final m in j as List) FoodItem.fromMap(m as Map<String, Object?>)]));

  // Centang dan menu manual hanya berlaku hari ini, selaras dengan total kalori.
  sambung<Rencana>(rencanaProvider, 'rencana',
      (r) => {
            'hindari': r.hindari.toList(),
            'dicatat': {for (final e in r.dicatat.entries) '${e.key}': e.value.toMap()},
            'manual': {for (final e in r.manual.entries) e.key: [e.value.slot, e.value.nama, e.value.kkal, e.value.p, e.value.k, e.value.l]},
          },
      (j) => c.read(rencanaProvider.notifier).pulihkan(Rencana(
            hindari: (j['hindari'] as List).cast<String>().toSet(),
            dicatat: {
              if (!hariBaru)
                for (final e in (j['dicatat'] as Map).entries)
                  int.parse(e.key as String): FoodItem.fromMap(e.value as Map<String, Object?>),
            },
            manual: {
              if (!hariBaru)
                for (final e in (j['manual'] as Map).entries)
                  e.key as String: Menu(e.value[0] as int, e.value[1] as String, _d(e.value[2]), _d(e.value[3]), _d(e.value[4]), _d(e.value[5])),
            },
          )));

  // Arsip harian untuk laporan; tidak direset saat ganti hari.
  sambung<Map<String, Map<String, dynamic>>>(arsipProvider, 'arsip', (a) => a,
      (j) => c.read(arsipProvider.notifier).pulihkan(
          {for (final e in (j as Map).entries) e.key as String: Map<String, dynamic>.from(e.value as Map)}));
  final arsip = c.read(arsipProvider.notifier);
  c.listen<List<Entri>>(riwayatProvider, (_, l) {
    arsip.isi(hariIni, 'makan', [for (final e in l) if (!e.olahraga) [e.nama, e.kkal]]);
    arsip.isi(hariIni, 'olahraga', [for (final e in l) if (e.olahraga) [e.nama, e.menit, e.kkal]]);
  }, fireImmediately: true);
  c.listen<Kebiasaan>(kebiasaanProvider, (_, k) {
    if (k.air > 0 || k.sayur > 0 || k.tidur > 0) arsip.isi(hariIni, 'harian', [k.air, k.sayur, k.tidur]);
  }, fireImmediately: true);
}
