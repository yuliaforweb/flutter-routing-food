import 'package:material_ui/material_ui.dart';

import '../data/menu_data.dart';
import '../models/models.dart';

/// Стан застосунку: вхід, кошик, адреса, замовлення.
/// Він же refreshListenable для роутера: змінився вхід чи кошик - redirect перевіряється заново.
class AppModel extends ChangeNotifier {
  AppModel({bool loggedIn = false}) {
    _loggedIn = loggedIn;
  }

  bool _loggedIn = false;
  final Map<String, int> _cart = {}; // dishId -> кількість
  Address? _address;
  final List<Order> _orders = [
    const Order(
      id: 1,
      summary: '2 × Маргарита',
      total: 360,
      address: Address(id: 'a1', title: 'Дім', line: 'вул. Соборна, 12, кв. 5'),
      status: OrderStatus.done,
    ),
  ];
  int _nextOrderId = 2;

  bool get loggedIn => _loggedIn;
  Address? get address => _address;
  List<Order> get orders => List.unmodifiable(_orders);

  Map<String, int> get cart => Map.unmodifiable(_cart);
  bool get cartIsEmpty => _cart.isEmpty;
  int get cartCount => _cart.values.fold(0, (a, b) => a + b);

  int get cartTotal {
    var sum = 0;
    _cart.forEach((id, qty) {
      final d = dishByIdAnywhere(id);
      if (d != null) sum += d.price * qty;
    });
    return sum;
  }

  void logIn() {
    if (_loggedIn) return;
    _loggedIn = true;
    notifyListeners();
  }

  void logOut() {
    if (!_loggedIn) return;
    _loggedIn = false;
    notifyListeners();
  }

  void addToCart(Dish d) {
    _cart[d.id] = (_cart[d.id] ?? 0) + 1;
    notifyListeners();
  }

  void removeOne(String dishId) {
    final q = _cart[dishId];
    if (q == null) return;
    if (q <= 1) {
      _cart.remove(dishId);
    } else {
      _cart[dishId] = q - 1;
    }
    notifyListeners();
  }

  void selectAddress(Address a) {
    _address = a;
    notifyListeners();
  }

  /// Створює замовлення з поточного кошика й очищає кошик.
  Order? placeOrder(String comment) {
    final address = _address;
    if (_cart.isEmpty || address == null) return null;
    final summary = _cart.entries
        .map((e) => '${e.value} × ${dishByIdAnywhere(e.key)?.name ?? e.key}')
        .join(', ');
    final order = Order(
      id: _nextOrderId++,
      summary: summary,
      total: cartTotal,
      address: address,
      status: OrderStatus.active,
      comment: comment.trim(),
    );
    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    return order;
  }

  void markDone(int orderId) {
    final i = _orders.indexWhere((o) => o.id == orderId);
    if (i == -1) return;
    _orders[i] = _orders[i].copyWith(status: OrderStatus.done);
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppModel> {
  const AppScope({super.key, required AppModel model, required super.child}) : super(notifier: model);

  static AppModel of(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<AppScope>()
        : context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено');
    return scope!.notifier!;
  }
}
