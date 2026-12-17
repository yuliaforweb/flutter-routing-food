import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'state/app_model.dart';

class FoodApp extends StatefulWidget {
  const FoodApp({super.key, this.model, this.initialLocation = '/restaurants'});

  /// У тестах підставляємо готову модель і стартову адресу.
  final AppModel? model;
  final String initialLocation;

  @override
  State<FoodApp> createState() => _FoodAppState();
}

class _FoodAppState extends State<FoodApp> {
  late final AppModel _model = widget.model ?? AppModel();
  late final GoRouter _router = buildRouter(_model, initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    if (widget.model == null) _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      model: _model,
      child: MaterialApp.router(
        title: 'Доставка їжі',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
