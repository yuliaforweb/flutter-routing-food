import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_model.dart';

/// Нижня панель. StatefulNavigationShell сам тримає стан кожної вкладки.
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final count = AppScope.of(context).cartCount;

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // повторний тап по активній вкладці повертає її на початок
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.restaurant_outlined), label: 'Ресторани'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.shopping_basket_outlined),
            ),
            label: 'Кошик',
          ),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Замовлення'),
        ],
      ),
    );
  }
}
