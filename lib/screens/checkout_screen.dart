import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_model.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _comment = TextEditingController();
  bool _leaving = false; // підтвердили вихід - більше не блокуємо

  @override
  void initState() {
    super.initState();
    _comment.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  bool get _dirty => _comment.text.trim().isNotEmpty;

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Вийти без оформлення?'),
        content: const Text('Коментар до замовлення не збережеться.'),
        actions: [
          TextButton(
            key: const Key('stay'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Лишитись'),
          ),
          TextButton(
            key: const Key('leave'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      setState(() => _leaving = true);
      context.pop();
    }
  }

  void _submit() {
    final router = GoRouter.of(context);
    final order = AppScope.of(context, listen: false).placeOrder(_comment.text);
    if (order != null) {
      _leaving = true;
      router.go('/orders');
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final address = model.address;

    return PopScope(
      canPop: !_dirty || _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Оформлення')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Разом до сплати: ${model.cartTotal} грн',
                key: const Key('checkout-total'),
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(address?.title ?? 'Адресу не обрано'),
              subtitle: Text(address?.line ?? 'Поверніться в кошик і оберіть адресу'),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('comment-field'),
              controller: _comment,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Коментар до замовлення',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('confirm-order'),
              onPressed: address == null ? null : _submit,
              child: const Text('Підтвердити замовлення'),
            ),
          ],
        ),
      ),
    );
  }
}
