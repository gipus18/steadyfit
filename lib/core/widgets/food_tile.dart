import 'icons.dart';
import 'package:flutter/material.dart';
import '../database/food_item.dart';
import '../database/nutrition.dart';
import '../theme/app_typography.dart';

/// Ketuk baris = koreksi, ketuk + = catat. Makro ada di lapis kedua.
class FoodTile extends StatelessWidget {
  const FoodTile({super.key, required this.food, required this.onAdd, this.onTap, this.porsi = Porsi.sedang});

  final FoodItem food;
  final Porsi porsi;
  final VoidCallback onAdd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final g = hitungPorsi(food, porsi);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: KIcon(ikonMakanan(food.nama), size: 36),
        title: Text(food.nama),
        subtitle: Text(
          '${porsiPraktis(food, g.gram)} · ${g.kkal.round()} kkal',
          style: const TextStyle(fontFeatures: AppTypography.tabularNums),
        ),
        trailing: IconButton.filledTonal(tooltip: 'Catat ${food.nama}', onPressed: onAdd, icon: const Icon(Icons.add)),
      ),
    );
  }
}
