# Доставка їжі на go_router

Практична 7, **варіант 2** (Доставка їжі). Застосунок із трьома вкладками (Ресторани, Кошик, Замовлення), оформленням замовлення під захистом і deep link `food://app/restaurants/<id>`. Уся навігація йде через `GoRouter` (`go_router` 17.5), прямого `Navigator.push` немає, окрім діалогу.

Дані тестові й лежать у пам'яті (`lib/data/menu_data.dart`), мережі немає.

## Карта маршрутів

| Шлях | Екран | Захист |
|---|---|---|
| `/` | редірект на `/restaurants` | - |
| `/restaurants?sort=rating\|distance` | `RestaurantsScreen` (вкладка 1) | - |
| `/restaurants/:restaurantId` | `RestaurantScreen`, меню | - |
| `/restaurants/:restaurantId/dish/:dishId` | `DishScreen` | - |
| `/cart` | `CartScreen` (вкладка 2) | - |
| `/orders` | `OrdersScreen` (вкладка 3, TabBar «Активні / Виконані») | - |
| `/address` | `AddressScreen`, повертає `Address` | - |
| `/login?from=<адреса>` | `LoginScreen` | якщо вже увійшли - повертає на `from` |
| `/checkout` | `CheckoutScreen` | потрібен вхід і непорожній кошик |
| будь-що інше | `NotFoundScreen` (`errorBuilder`) | - |

`/login`, `/checkout` і `/address` оголошені з `parentNavigatorKey: rootNavigatorKey`, тому відкриваються поверх нижньої панелі. Усе дерево - у `lib/router.dart`.

## Як виконано обов'язкові механізми

1. **Нижня навігація** - `StatefulShellRoute.indexedStack` із трьох гілок (`lib/router.dart`, `lib/screens/shell_screen.dart`). Стан кожної вкладки лишається, коли перемикаєшся.
2. **Параметр шляху й параметр запиту** - `:restaurantId`, `:dishId` і `?sort=`.
3. **Guard** - функція `appRedirect` у `router.dart` + `refreshListenable: model`. Дві різні умови:
   - немає входу -> `/login?from=<куди йшов>`;
   - вхід є, але кошик порожній -> `/restaurants`.
4. **Результат з екрана** - у кошику `final a = await context.push<Address>('/address')`, на екрані адрес `context.pop(address)`.
5. **PopScope** - на формі коментаря в `CheckoutScreen`: якщо коментар не порожній, вихід лише після підтвердження в діалозі.
6. **errorBuilder** - `NotFoundScreen` з кнопкою «До ресторанів».
7. **Deep link** - схема `food`, хост `app`, налаштована в обох файлах:
   - `android/app/src/main/AndroidManifest.xml` (`intent-filter` з `android:scheme="food" android:host="app"`);
   - `ios/Runner/Info.plist` (`CFBundleURLTypes`, схема `food`; `FlutterDeepLinkingEnabled` = true).

   App Links і Universal Links не робила: власного домену немає.

## Перевірка deep link

Android (емулятор або пристрій із встановленим застосунком):

```
adb shell am start -a android.intent.action.VIEW -d "food://app/restaurants/r2" ua.yulia.food_router
adb shell am start -a android.intent.action.VIEW -d "food://app/restaurants/r2/dish/d5" ua.yulia.food_router
```

iOS Simulator:

```
xcrun simctl openurl booted "food://app/restaurants/r2"
```

Після відкриття ресторану «Назад» веде до списку ресторанів, бо go_router складає стек із вкладених маршрутів. Те саме перевіряє тест `deep link на страву будує стек`.

Чесно: на справжньому пристрої чи емуляторі я deep link не запускала (збірка APK на моєму ПК не пройшла, див. нижче). Логіку маршрутів перевіряють віджет-тести, що відкривають застосунок одразу за адресою `/restaurants/r2`, але самі `adb`-команди ще потрібно прогнати.

## Структура

```
lib/
  router.dart          дерево маршрутів, appRedirect
  app.dart main.dart
  models/models.dart   Dish, Restaurant, Address, Order
  data/menu_data.dart  4 ресторани, адреси
  state/app_model.dart вхід, кошик, адреса, замовлення (ChangeNotifier + AppScope)
  screens/             shell, ресторани, меню, страва, кошик, адреса, вхід, оформлення, замовлення, 404
test/                routing_test, checkout_deeplink_test, model_test
```

## Запуск і перевірка

```
flutter pub get
flutter run
flutter analyze
flutter test
```

`flutter analyze` без зауважень, `flutter test` - 29 тестів, усі проходять. На моїй версії Flutter `package:flutter/material.dart` вже застарілий, тому імпорти йдуть із `material_ui`.

## Що показати (перевірка по пунктах)

| Пункт | Як перевірити | Тест |
|---|---|---|
| Страва у вкладці «Ресторани» не зникає після «Кошика» | відкрити страву, перейти в «Кошик» і назад | `страва у вкладці «Ресторани» не зникає після Кошика` |
| Два різні перенаправлення на оформленні | `/checkout` без входу -> `/login`; з входом, але з порожнім кошиком -> `/restaurants` | група `guard оформлення` |
| Обрана адреса з'являється в кошику | «Обрати» -> адреса -> назад | `обрана адреса з'являється в кошику` |

Скриншоти та короткі записи екрана для кожного пункту - у `docs/` (поки не додані).

## Труднощі

- Після входу мала повертатись на `/checkout` лише завдяки `refreshListenable` + `redirect`, але коли сторінку входу відкрито через `context.push`, `refresh()` на ній нічого не міняв: адреса лишалась `/login?from=...`. Помітила це тестом. Тепер `LoginScreen` після `logIn()` ще й явно викликає `router.go(from)`. Redirect при цьому лишається потрібним для випадків, коли на `/login` потрапляють через `go`, наприклад deep link на `/checkout` для гостя.
- `PopScope` не реагував у тесті, доки текстове поле не встигло перебудувати екран (стан `canPop` залежить від тексту). У тестах після `enterText` додала `pump()`.
- Кнопка «Оформити» не заблокована навмисно, інакше не було б чого перенаправляти при порожньому кошику.
- Збірка `flutter build apk --debug` на ПК, де я працювала, впала ще на запуску Gradle (`Unrecognized option: --enable-native-access=ALL-UNNAMED`, тобто стара Java в середовищі). Це не помилка в коді, але APK я не збирала.

## Скріншоти

Знімки зі збірки для web у вузькому вікні. Екран входу видно тому, що оформлення без входу перенаправляє на `/login`.

- [Список ресторанів](docs/screenshots/01-restaurants.png)
- [Меню ресторану](docs/screenshots/02-menu.png)
- [Сторінка страви](docs/screenshots/03-dish.png)
- [Кошик з вибраною адресою](docs/screenshots/04-cart-address.png)
- [Вхід, куди кидає guard перед оформленням](docs/screenshots/05-login.png)
- [Оформлення замовлення](docs/screenshots/06-checkout.png)
- [Список замовлень після підтвердження](docs/screenshots/07-orders.png)

## Декларація використання ШІ

Під час роботи користувалася ШІ (Claude): для налагодження коду і як довідником.
