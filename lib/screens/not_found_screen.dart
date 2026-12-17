import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Не знайдено')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 56),
              const SizedBox(height: 12),
              Text('Сторінки «$location» не існує.', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('home-button'),
                onPressed: () => context.go('/restaurants'),
                child: const Text('До ресторанів'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
