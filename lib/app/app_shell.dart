import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Alt menüyü (NavigationBar) ve seçili sekmenin içeriğini gösteren kabuk.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Zaten açık olan sekmeye tekrar dokunursan o sekmenin başına döner.
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Takvim'),
          NavigationDestination(icon: Icon(Icons.scoreboard_outlined), label: 'Skorlar'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Geçmiş'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Kadro'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Ayarlar'),
        ],
      ),
    );
  }
}
