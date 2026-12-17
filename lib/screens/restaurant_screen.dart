import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/menu_data.dart';
import '../state/app_model.dart';

class RestaurantScreen extends StatelessWidget {
  const RestaurantScreen({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context) {
    final r = restaurantById(restaurantId);
    if (r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Ресторану «$restaurantId» немає')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(r.name)),
      body: ListView(
        children: [
          for (final d in r.dishes)
            ListTile(
              key: ValueKey('dish-${d.id}'),
              leading: Text(d.emoji, style: const TextStyle(fontSize: 28)),
              title: Text(d.name),
              subtitle: Text('${d.description}\n${d.price} грн'),
              isThreeLine: true,
              onTap: () => context.push('/restaurants/${r.id}/dish/${d.id}'),
              trailing: IconButton(
                key: ValueKey('add-${d.id}'),
                icon: const Icon(Icons.add_shopping_cart),
                tooltip: 'У кошик',
                onPressed: () {
                  AppScope.of(context, listen: false).addToCart(d);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text('«${d.name}» у кошику'),
                      duration: const Duration(seconds: 1),
                    ));
                },
              ),
            ),
        ],
      ),
    );
  }
}
