import 'dart:async';
import 'package:flutter/material.dart';
import 'metric_card.dart';

/// Dihitung dari jam mulai, jadi tetap akurat setelah aplikasi di-background.
class CountdownCard extends StatefulWidget {
  const CountdownCard({super.key, required this.label, required this.start, required this.duration});

  final String label;
  final DateTime start;
  final Duration duration;

  @override
  State<CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends State<CountdownCard> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var left = widget.duration - DateTime.now().difference(widget.start);
    if (left.isNegative) left = Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    return MetricCard(
      label: widget.label,
      value: '${two(left.inHours)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}',
      progress: 1 - left.inSeconds / widget.duration.inSeconds,
      caption: left == Duration.zero ? 'Puasa selesai' : 'Target ${widget.duration.inHours} jam',
    );
  }
}
