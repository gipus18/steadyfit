import 'package:flutter/material.dart';
import '../../../core/database/food_item.dart';

/// Contoh dengan nilai perkiraan per 100 g. Nanti diganti FoodRepository (SQLite).
FoodItem _f(int id, String nama, String masak, double kkal, double p, double l, double k, String porsi, double gram) =>
    FoodItem(id: id, nama: nama, kategori: 'Contoh', tipe: 'olahan', caraMasak: masak, energiKkal: kkal,
        proteinG: p, lemakG: l, karbohidratG: k, porsiNama: porsi, porsiGram: gram);

final dummyFoods = <FoodItem>[
  _f(1, 'Nasi putih', 'rebus', 180, 3, 0.3, 39.8, 'centong', 100),
  _f(2, 'Ayam goreng', 'goreng', 290, 30, 18, 2, 'potong', 75),
  _f(3, 'Ayam bakar', 'bakar', 200, 28, 9, 3, 'potong', 75),
  _f(4, 'Tempe goreng', 'goreng', 335, 20, 28, 8, 'potong', 25),
  _f(5, 'Tahu goreng', 'goreng', 115, 9.7, 8.5, 2.5, 'potong', 40),
  _f(6, 'Sayur asem', 'kuah', 29, 0.7, 0.6, 5, 'mangkuk', 200),
  _f(7, 'Telur rebus', 'rebus', 154, 12.4, 10.8, 0.7, 'butir', 55),
  _f(8, 'Pisang ambon', 'segar', 108, 1, 0.8, 24.3, 'buah', 100),
];

/// (nama, ikon, MET, sudah terhitung di langkah)
const olahragaList = [
  ('Jalan', Icons.directions_walk, 3.5, true),
  ('Lari', Icons.directions_run, 8.0, true),
  ('Sepeda', Icons.directions_bike, 6.8, false),
  ('Renang', Icons.pool, 6.0, false),
  ('Strength', Icons.fitness_center, 5.0, false),
  ('Senam', Icons.accessibility_new, 5.0, false),
  ('Yoga', Icons.self_improvement, 2.5, false),
  ('Treadmill Datar', Icons.speed, 4.3, true),
  ('Treadmill Incline', Icons.trending_up, 6.0, true),
];
