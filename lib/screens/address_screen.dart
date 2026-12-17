import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/menu_data.dart';

/// Екран вибору адреси. Нічого не зберігає, а повертає обране назад: context.pop(address).
class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Адреса доставки')),
      body: ListView(
        children: [
          for (final a in addresses)
            ListTile(
              key: ValueKey('address-${a.id}'),
              leading: const Icon(Icons.home_outlined),
              title: Text(a.title),
              subtitle: Text(a.line),
              onTap: () => context.pop(a),
            ),
        ],
      ),
    );
  }
}
