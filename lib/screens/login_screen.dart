import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_model.dart';

/// Вхід. Повернення на потрібну адресу робить redirect у router.dart, коли сюди
/// потрапили через go (наприклад, deep link). Коли сторінку входу відкрито через push,
/// redirect після refresh не спрацьовує, тому повертаємось явно.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.from});

  /// Куди йшов користувач, поки його не зупинив guard.
  final String? from;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Вхід'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.canPop() ? context.pop() : context.go('/restaurants'),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 56),
              const SizedBox(height: 16),
              const Text('Щоб оформити замовлення, потрібно увійти.', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('login-button'),
                onPressed: () {
                  final router = GoRouter.of(context);
                  AppScope.of(context, listen: false).logIn();
                  router.go((from != null && from!.startsWith('/')) ? from! : '/restaurants');
                },
                child: const Text('Увійти (демо-акаунт)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
