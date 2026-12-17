import 'package:flutter_test/flutter_test.dart';
import 'package:food_router/data/menu_data.dart';
import 'package:food_router/models/models.dart';
import 'package:food_router/state/app_model.dart';

void main() {
  final pizza = dishById('r1', 'd1')!;

  test('кошик рахує кількість і суму', () {
    final m = AppModel()
      ..addToCart(pizza)
      ..addToCart(pizza)
      ..addToCart(dishById('r1', 'd3')!);
    expect(m.cartCount, 3);
    expect(m.cartTotal, 180 * 2 + 95);
  });

  test('removeOne зменшує, а на одиниці прибирає рядок', () {
    final m = AppModel()
      ..addToCart(pizza)
      ..addToCart(pizza);
    m.removeOne('d1');
    expect(m.cart['d1'], 1);
    m.removeOne('d1');
    expect(m.cartIsEmpty, isTrue);
  });

  test('placeOrder без адреси або з порожнім кошиком повертає null', () {
    final m = AppModel()..addToCart(pizza);
    expect(m.placeOrder(''), isNull);
    m.selectAddress(addresses.first);
    m.removeOne('d1');
    expect(m.placeOrder(''), isNull);
  });

  test('placeOrder очищає кошик, замовлення стає першим у списку', () {
    final m = AppModel()
      ..addToCart(pizza)
      ..selectAddress(addresses.first);
    final o = m.placeOrder('  без сиру ')!;
    expect(o.comment, 'без сиру');
    expect(o.status, OrderStatus.active);
    expect(m.cartIsEmpty, isTrue);
    expect(m.orders.first.id, o.id);
  });

  test('зміна входу сповіщає слухачів (для refreshListenable)', () {
    final m = AppModel();
    var n = 0;
    m.addListener(() => n++);
    m.logIn();
    m.logIn();
    m.logOut();
    expect(n, 2);
  });

  test('пошук страв за id', () {
    expect(dishById('r2', 'd4')!.name, 'Філадельфія');
    expect(dishById('r2', 'd1'), isNull);
    expect(dishByIdAnywhere('d11')!.restaurantId, 'r4');
    expect(restaurantById('nope'), isNull);
  });
}
