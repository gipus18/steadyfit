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
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.restaurant_outlined), selectedIcon: Icon(Icons.restaurant), label: 'Menu'),
          NavigationDestination(icon: _TombolCatat(), label: 'Catat'),
          NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'Puasa'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
        ],
      ),
    );
  }
}

/// Tombol tengah menonjol untuk foto dan catat.
class _TombolCatat extends StatelessWidget {
  const _TombolCatat();

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme;
    return CircleAvatar(radius: 22, backgroundColor: w.primary, child: Icon(Icons.center_focus_strong, color: w.onPrimary));
  }
}
