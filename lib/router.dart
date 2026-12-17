import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/address_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/dish_screen.dart';
import 'screens/login_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/restaurant_screen.dart';
import 'screens/restaurants_screen.dart';
import 'screens/shell_screen.dart';
import 'state/app_model.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Куди повертаємо, якщо замовлення оформити не можна.
const _fallback = '/restaurants';

/// Усі правила доступу в одному місці. Окремою функцією, щоб її можна було тестувати без UI.
String? appRedirect(AppModel model, GoRouterState state) {
  final path = state.uri.path;

  if (path == '/login') {
    // уже увійшли - повертаємо туди, куди йшли (або на головну)
    if (model.loggedIn) {
      final from = state.uri.queryParameters['from'];
      return (from != null && from.startsWith('/')) ? from : _fallback;
    }
    return null;
  }

  if (path == '/checkout') {
    if (!model.loggedIn) {
      return Uri(path: '/login', queryParameters: {'from': state.uri.toString()}).toString();
    }
    if (model.cartIsEmpty) return _fallback;
  }
  return null;
}

GoRouter buildRouter(AppModel model, {String initialLocation = '/restaurants'}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: model,
    redirect: (context, state) => appRedirect(model, state),
    errorBuilder: (context, state) => NotFoundScreen(location: state.uri.toString()),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/restaurants'),
      GoRoute(
        path: '/login',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => LoginScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/address',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AddressScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScreen(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/restaurants',
              builder: (context, state) =>
                  RestaurantsScreen(sort: state.uri.queryParameters['sort']),
              routes: [
                GoRoute(
                  path: ':restaurantId',
                  builder: (context, state) =>
                      RestaurantScreen(restaurantId: state.pathParameters['restaurantId']!),
                  routes: [
                    GoRoute(
                      path: 'dish/:dishId',
                      builder: (context, state) => DishScreen(
                        restaurantId: state.pathParameters['restaurantId']!,
                        dishId: state.pathParameters['dishId']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/orders', builder: (context, state) => const OrdersScreen()),
          ]),
        ],
      ),
    ],
  );
}
