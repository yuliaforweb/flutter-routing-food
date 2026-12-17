import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_model.dart';

/// Після входу сама логіка повернення - в redirect роутера (див. router.dart),
/// тут достатньо змінити стан.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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
                onPressed: () => AppScope.of(context, listen: false).logIn(),
                child: const Text('Увійти (демо-акаунт)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
