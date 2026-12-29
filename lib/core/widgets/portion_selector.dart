import 'package:flutter/material.dart';
import '../database/nutrition.dart';
import '../theme/app_spacing.dart';

class PortionSelector extends StatelessWidget {
  const PortionSelector({super.key, required this.value, required this.onChanged});

  final Porsi value;
  final ValueChanged<Porsi> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<Porsi>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(minimumSize: const Size(0, AppSizes.button)),
        segments: const [
          ButtonSegment(value: Porsi.kecil, label: Text('Kecil')),
          ButtonSegment(value: Porsi.sedang, label: Text('Sedang')),
          ButtonSegment(value: Porsi.besar, label: Text('Besar')),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      );
}
