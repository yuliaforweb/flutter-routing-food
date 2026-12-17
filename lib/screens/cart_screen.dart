import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/menu_data.dart';
import '../models/models.dart';
import '../state/app_model.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _pickAddress(BuildContext context) async {
    final model = AppScope.of(context, listen: false);
    // екран вибору повертає адресу через context.pop(address)
    final picked = await context.push<Address>('/address');
    if (picked != null) model.selectAddress(picked);
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final lines = model.cart.entries.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Кошик')),
      body: Column(
        children: [
          Expanded(
            child: lines.isEmpty
                ? const Center(child: Text('У кошику порожньо'))
                : ListView(
                    children: [
                      for (final e in lines)
                        _Line(dish: dishByIdAnywhere(e.key)!, qty: e.value),
                    ],
                  ),
          ),
          const Divider(height: 1),
          ListTile(
            key: const Key('address-tile'),
            leading: const Icon(Icons.place_outlined),
            title: Text(model.address == null ? 'Адресу не обрано' : model.address!.title),
            subtitle: model.address == null ? null : Text(model.address!.line),
            trailing: TextButton(
              key: const Key('pick-address'),
              onPressed: () => _pickAddress(context),
              child: Text(model.address == null ? 'Обрати' : 'Змінити'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Text('Разом: ${model.cartTotal} грн',
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                FilledButton(
                  key: const Key('checkout-button'),
                  // кнопка не блокується навмисно: з порожнім кошиком роутер сам перенаправить
                  onPressed: () => context.push('/checkout'),
                  child: const Text('Оформити'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.dish, required this.qty});

  final Dish dish;
  final int qty;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context, listen: false);
    return ListTile(
      leading: Text(dish.emoji, style: const TextStyle(fontSize: 26)),
      title: Text(dish.name),
      subtitle: Text('${dish.price} грн'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: ValueKey('minus-${dish.id}'),
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: () => model.removeOne(dish.id),
          ),
          Text('$qty'),
          IconButton(
            key: ValueKey('plus-${dish.id}'),
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => model.addToCart(dish),
          ),
        ],
      ),
    );
  }
}
