import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:food_router/app.dart';
import 'package:food_router/data/menu_data.dart';
import 'package:food_router/state/app_model.dart';

void main() {
  testWidgets('deep link на /checkout для гостя: вхід, потім оформлення', (tester) async {
    final model = AppModel()
      ..addToCart(dishById('r1', 'd1')!)
      ..selectAddress(addresses.first);
    await tester.pumpWidget(FoodApp(model: model, initialLocation: '/checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Вхід'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pumpAndSettle();
    expect(find.text('Оформлення'), findsOneWidget);
  });

  testWidgets('вихід з акаунта на вкладці замовлень показує кнопку входу', (tester) async {
    final model = AppModel(loggedIn: true);
    await tester.pumpWidget(FoodApp(model: model, initialLocation: '/orders'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login')), findsOneWidget);
  });
}
