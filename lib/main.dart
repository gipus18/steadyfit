import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/services/penyimpanan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  await sambungPenyimpanan(container);
  runApp(UncontrolledProviderScope(container: container, child: const DietApp()));
}
