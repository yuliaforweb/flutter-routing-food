import 'package:material_ui/material_ui.dart';

import '../data/menu_data.dart';
import '../state/app_model.dart';

class DishScreen extends StatelessWidget {
  const DishScreen({super.key, required this.restaurantId, required this.dishId});

  final String restaurantId;
  final String dishId;

  @override
  Widget build(BuildContext context) {
    // дані шукаємо за id з адреси, тому екран працює й після deep link
    final dish = dishById(restaurantId, dishId);
    if (dish == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Такої страви немає')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(dish.name)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text(dish.emoji, style: const TextStyle(fontSize: 96))),
            const SizedBox(height: 16),
            Text(dish.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(dish.description),
            const SizedBox(height: 8),
            Text('${dish.price} грн', style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('add-to-cart'),
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('У кошик'),
                onPressed: () {
                  AppScope.of(context, listen: false).addToCart(dish);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(const SnackBar(
                      content: Text('Додано в кошик'),
                      duration: Duration(seconds: 1),
                    ));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
