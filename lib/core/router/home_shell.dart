import '../widgets/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/fasting/presentation/fasting_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/log/presentation/log_screen.dart';
import '../../features/meal_plan/presentation/meal_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';

final tabProvider = NotifierProvider<TabController5, int>(TabController5.new);

class TabController5 extends Notifier<int> {
  @override
  int build() => 0;

  void pilih(int i) => state = i;
}

/// IndexedStack menjaga posisi scroll dan state tiap tab.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(tabProvider);
    return Scaffold(
      body: IndexedStack(index: tab, children: const [
        HomeScreen(),
        MealScreen(),
        LogScreen(),
        FastingScreen(),
        ProgressScreen(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: ref.read(tabProvider.notifier).pilih,
        destinations: const [
          NavigationDestination(icon: KIcon(svg_navHome), label: 'Home'),
          NavigationDestination(icon: KIcon(svg_navMenu), label: 'Menu'),
          NavigationDestination(icon: KIcon(svg_navCatat), label: 'Catat'),
          NavigationDestination(icon: KIcon(svg_navPuasa), label: 'Puasa'),
          NavigationDestination(icon: KIcon(svg_navProgress), label: 'Progress'),
        ],
      ),
    );
  }
}
