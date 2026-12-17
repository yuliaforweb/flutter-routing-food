import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_model.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final active = model.orders.where((o) => o.status == OrderStatus.active).toList();
    final done = model.orders.where((o) => o.status == OrderStatus.done).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Замовлення'),
          actions: [
            model.loggedIn
                ? TextButton(
                    key: const Key('logout'),
                    onPressed: model.logOut,
                    child: const Text('Вийти'),
                  )
                : TextButton(
                    key: const Key('login'),
                    onPressed: () => context.push(
                      Uri(path: '/login', queryParameters: {'from': '/orders'}).toString(),
                    ),
                    child: const Text('Увійти'),
                  ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Активні'), Tab(text: 'Виконані')]),
        ),
        body: TabBarView(
          children: [
            _OrderList(orders: active, empty: 'Активних замовлень немає', canFinish: true),
            _OrderList(orders: done, empty: 'Виконаних поки немає'),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders, required this.empty, this.canFinish = false});

  final List<Order> orders;
  final String empty;
  final bool canFinish;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) return Center(child: Text(empty));
    return ListView(
      children: [
        for (final o in orders)
          ListTile(
            key: ValueKey('order-${o.id}'),
            title: Text('Замовлення №${o.id} · ${o.total} грн'),
            subtitle: Text('${o.summary}\n${o.address.title}${o.comment.isEmpty ? '' : '\n«${o.comment}»'}'),
            isThreeLine: true,
            trailing: canFinish
                ? TextButton(
                    onPressed: () => AppScope.of(context, listen: false).markDone(o.id),
                    child: const Text('Доставлено'),
                  )
                : null,
          ),
      ],
    );
  }
}
