import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_progress_bar.dart';

/// Satu kartu = satu metrik utama: label, angka, bar tepat di bawah angka.
/// Sengaja tanpa tombol, agar tidak salah pencet dekat angka yang bergerak.
class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.label, required this.value, required this.progress, required this.caption});

  final String label, value, caption;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(children: [
          Text(label, style: text.titleMedium),
          SizedBox(
            width: AppSizes.metricWidth, // lebar tetap, tidak bergeser
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, maxLines: 1, style: text.displayLarge?.copyWith(fontFeatures: AppTypography.tabularNums)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(width: AppSizes.metricWidth, child: AppProgressBar(value: progress, label: label)),
          const SizedBox(height: AppSpacing.sm),
          Text(caption, style: text.bodyMedium),
        ]),
      ),
    );
  }
}
