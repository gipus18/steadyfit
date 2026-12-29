import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';

/// Tombol utama dan sekunder, tinggi sama (52px, dari tema).
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.icon}) : secondary = false;
  const AppButton.secondary({super.key, required this.label, required this.onPressed, this.icon}) : secondary = true;

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final child = Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: AppSpacing.sm)],
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
    ]);
    return secondary ? OutlinedButton(onPressed: onPressed, child: child) : FilledButton(onPressed: onPressed, child: child);
  }
}
