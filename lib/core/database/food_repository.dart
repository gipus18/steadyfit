import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'food_item.dart';
import 'schema.dart';
import 'text_utils.dart';

final foodRepositoryProvider = FutureProvider<FoodRepository>((ref) => FoodRepository.open());

class FoodRepository {
  FoodRepository._(this.db, this._all);
  final Database db;
  final List<FoodItem> _all; // TKPI kecil (ribuan baris), aman di memori

  static Future<FoodRepository> open() async {
    final db = await openDatabase(
      join(await getDatabasesPath(), 'diet.db'),
      version: 1,
      onCreate: (db, _) async {
        final rows = jsonDecode(await rootBundle.loadString('assets/data/foods.json')) as List;
        final batch = db.batch();
        for (final sql in schema) {
          batch.execute(sql);
        }
        for (final r in rows) {
          batch.insert('foods', FoodItem.fromMap(r as Map<String, Object?>).toMap());
        }
        await batch.commit(noResult: true);
      },
    );
    final all = (await db.query('foods')).map(FoodItem.fromMap).toList();
    return FoodRepository._(db, all);
  }

  List<FoodItem> search(String query, {int limit = 20}) {
    final q = normalize(query);
    if (q.isEmpty) return const [];
    final hits = <(int, FoodItem)>[];
    for (final f in _all) {
      final s = fuzzyScore(q, normalize(f.nama));
      if (s != null) hits.add((s, f));
    }
    hits.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2.nama.length - b.$2.nama.length);
    return [for (final h in hits.take(limit)) h.$2];
  }

  Future<List<FoodItem>> byCategory(String kategori) async => (await db.query('foods',
          where: 'kategori = ?', whereArgs: [kategori], orderBy: 'nama_normalized'))
      .map(FoodItem.fromMap)
      .toList();

  Future<void> addFavorite(int id) => db.rawInsert(
      'INSERT OR REPLACE INTO favorites(food_id, dipakai) VALUES(?, COALESCE((SELECT dipakai + 1 FROM favorites WHERE food_id = ?), 1))',
      [id, id]);

  Future<List<FoodItem>> favorites() async => (await db.rawQuery(
          'SELECT f.* FROM foods f JOIN favorites v ON v.food_id = f.id ORDER BY v.dipakai DESC LIMIT 10'))
      .map(FoodItem.fromMap)
      .toList();
}
