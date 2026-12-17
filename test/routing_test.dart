import 'package:flutter/widgets.dart' show Key, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:food_router/app.dart';
import 'package:food_router/data/menu_data.dart';
import 'package:food_router/state/app_model.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  AppModel? model,
  String location = '/restaurants',
}) async {
  await tester.pumpWidget(FoodApp(model: model ?? AppModel(), initialLocation: location));
  await tester.pumpAndSettle();
}

AppModel readyModel({bool loggedIn = true, bool withAddress = true}) {
  final m = AppModel(loggedIn: loggedIn)..addToCart(dishById('r1', 'd1')!);
  if (withAddress) m.selectAddress(addresses.first);
  return m;
}

void main() {
  group('параметр запиту', () {
    testWidgets('за замовчуванням сортування за рейтингом', (tester) async {
      await pumpApp(tester);
      final first = tester.getTopLeft(find.byKey(const ValueKey('restaurant-r2'))).dy;
      final second = tester.getTopLeft(find.byKey(const ValueKey('restaurant-r4'))).dy;
      expect(first, lessThan(second)); // 4.8 вище за 4.7
    });

    testWidgets('?sort=distance ставить найближчий першим', (tester) async {
      await pumpApp(tester, location: '/restaurants?sort=distance');
      final near = tester.getTopLeft(find.byKey(const ValueKey('restaurant-r3'))).dy;
      final far = tester.getTopLeft(find.byKey(const ValueKey('restaurant-r2'))).dy;
      expect(near, lessThan(far));
    });

    testWidgets('перемикач сортування міняє адресу', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('За відстанню'));
      await tester.pumpAndSettle();
      final near = tester.getTopLeft(find.byKey(const ValueKey('restaurant-r3'))).dy;
      final rated = tester.getTopLeft(find.byKey(const ValueKey('restaurant-r2'))).dy;
      expect(near, lessThan(rated));
    });
  });

  group('вкладки зберігають стан', () {
    testWidgets('страва у вкладці «Ресторани» не зникає після Кошика', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const ValueKey('restaurant-r2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dish-d4')));
      await tester.pumpAndSettle();
      expect(find.text('Лосось, сир, огірок'), findsOneWidget);

      await tester.tap(find.text('Кошик'));
      await tester.pumpAndSettle();
      expect(find.text('У кошику порожньо'), findsOneWidget);

      await tester.tap(find.text('Ресторани'));
      await tester.pumpAndSettle();
      expect(find.text('Лосось, сир, огірок'), findsOneWidget);
    });
  });

  group('guard оформлення', () {
    testWidgets('порожній кошик + вхід виконано -> редірект на ресторани', (tester) async {
      await pumpApp(tester, model: AppModel(loggedIn: true), location: '/checkout');
      expect(find.text('Ресторани'), findsWidgets);
      expect(find.text('Оформлення'), findsNothing);
    });

    testWidgets('без входу -> сторінка входу', (tester) async {
      await pumpApp(tester, model: readyModel(loggedIn: false), location: '/checkout');
      expect(find.text('Вхід'), findsOneWidget);
    });

    testWidgets('після входу повертаємось на оформлення', (tester) async {
      await pumpApp(tester, model: readyModel(loggedIn: false), location: '/cart');
      await tester.tap(find.byKey(const Key('checkout-button')));
      await tester.pumpAndSettle();
      expect(find.text('Вхід'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login-button')));
      await tester.pumpAndSettle();
      expect(find.text('Оформлення'), findsOneWidget);
      expect(find.byKey(const Key('checkout-total')), findsOneWidget);
    });

    testWidgets('гість з порожнім кошиком: вхід, а потім ресторани', (tester) async {
      await pumpApp(tester, model: AppModel(), location: '/cart');
      await tester.tap(find.byKey(const Key('checkout-button')));
      await tester.pumpAndSettle();
      expect(find.text('Вхід'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login-button')));
      await tester.pumpAndSettle();
      expect(find.text('Оформлення'), findsNothing);
      expect(find.text('За рейтингом'), findsOneWidget);
    });
  });

  group('результат з екрана', () {
    testWidgets('обрана адреса з\'являється в кошику', (tester) async {
      await pumpApp(tester, model: readyModel(withAddress: false), location: '/cart');
      expect(find.text('Адресу не обрано'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pick-address')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('address-a2')));
      await tester.pumpAndSettle();

      expect(find.text('Університет'), findsOneWidget);
      expect(find.text('Адресу не обрано'), findsNothing);
    });

    testWidgets('закрити вибір адреси без вибору - адреса не змінюється', (tester) async {
      await pumpApp(tester, model: readyModel(withAddress: false), location: '/cart');
      await tester.tap(find.byKey(const Key('pick-address')));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Адресу не обрано'), findsOneWidget);
    });
  });

  group('PopScope на формі коментаря', () {
    Future<void> openCheckout(WidgetTester tester) async {
      await pumpApp(tester, model: readyModel(), location: '/cart');
      await tester.tap(find.byKey(const Key('checkout-button')));
      await tester.pumpAndSettle();
    }

    testWidgets('без коментаря виходимо одразу', (tester) async {
      await openCheckout(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Оформлення'), findsNothing);
      expect(find.text('Кошик'), findsWidgets);
    });

    testWidgets('з коментарем питає підтвердження: «Лишитись»', (tester) async {
      await openCheckout(tester);
      await tester.enterText(find.byKey(const Key('comment-field')), 'без цибулі');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Вийти без оформлення?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('stay')));
      await tester.pumpAndSettle();
      expect(find.text('Оформлення'), findsOneWidget);
    });

    testWidgets('з коментарем питає підтвердження: «Вийти»', (tester) async {
      await openCheckout(tester);
      await tester.enterText(find.byKey(const Key('comment-field')), 'без цибулі');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('leave')));
      await tester.pumpAndSettle();
      expect(find.text('Оформлення'), findsNothing);
    });
  });

  group('замовлення', () {
    testWidgets('підтвердження створює активне замовлення й очищає кошик', (tester) async {
      final model = readyModel();
      await pumpApp(tester, model: model, location: '/cart');
      await tester.tap(find.byKey(const Key('checkout-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('comment-field')), 'дзвоніть у двері');
      await tester.tap(find.byKey(const Key('confirm-order')));
      await tester.pumpAndSettle();

      expect(find.text('Замовлення №2 · 180 грн'), findsOneWidget);
      expect(model.cartIsEmpty, isTrue);
    });

    testWidgets('«Виконані» містять стартове замовлення', (tester) async {
      await pumpApp(tester, location: '/orders');
      await tester.tap(find.text('Виконані'));
      await tester.pumpAndSettle();
      expect(find.text('Замовлення №1 · 360 грн'), findsOneWidget);
    });

    testWidgets('«Доставлено» переносить замовлення у виконані', (tester) async {
      final model = readyModel();
      await pumpApp(tester, model: model, location: '/cart');
      await tester.tap(find.byKey(const Key('checkout-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-order')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Доставлено'));
      await tester.pumpAndSettle();
      expect(find.text('Активних замовлень немає'), findsOneWidget);
    });
  });

  group('deep link та помилки', () {
    testWidgets('food://app/restaurants/r2 відкриває ресторан, назад - до списку', (tester) async {
      await pumpApp(tester, location: '/restaurants/r2');
      expect(find.text('Суші Ханако'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('За рейтингом'), findsOneWidget);
    });

    testWidgets('deep link на страву будує стек: страва - меню - список', (tester) async {
      await pumpApp(tester, location: '/restaurants/r2/dish/d5');
      expect(find.text('Курка, яйце, локшина'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Суші Ханако'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('За рейтингом'), findsOneWidget);
    });

    testWidgets('невідома адреса показує errorBuilder', (tester) async {
      await pumpApp(tester, location: '/nope/nothing');
      expect(find.textContaining('не існує'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home-button')));
      await tester.pumpAndSettle();
      expect(find.text('За рейтингом'), findsOneWidget);
    });

    testWidgets('невідомий ресторан не ламає екран', (tester) async {
      await pumpApp(tester, location: '/restaurants/zzz');
      expect(find.textContaining('немає'), findsOneWidget);
    });

    testWidgets('корінь / веде на ресторани', (tester) async {
      await pumpApp(tester, location: '/');
      expect(find.text('За рейтингом'), findsOneWidget);
    });
  });
}
