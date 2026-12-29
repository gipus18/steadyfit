import 'package:flutter/material.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, required this.label});

  final double value; // boleh > 1 (melewati target)
  final String label; // untuk pembaca layar

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 10,
        semanticsLabel: label,
        semanticsValue: '${(value * 100).round()}%',
        // Lewat target: warna hangat, bukan merah, agar tidak bikin stres.
        color: value > 1 ? const Color(0xFFC98A12) : null,
      );
}
