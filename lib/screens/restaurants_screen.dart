import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/menu_data.dart';

class RestaurantsScreen extends StatelessWidget {
  const RestaurantsScreen({super.key, this.sort});

  /// Значення з адреси: /restaurants?sort=rating|distance
  final String? sort;

  @override
  Widget build(BuildContext context) {
    final byDistance = sort == 'distance';
    final list = [...restaurants]..sort((a, b) => byDistance
        ? a.distanceKm.compareTo(b.distanceKm)
        : b.rating.compareTo(a.rating));

    return Scaffold(
      appBar: AppBar(title: const Text('Ресторани')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'rating', label: Text('За рейтингом'), icon: Icon(Icons.star_outline)),
                ButtonSegment(value: 'distance', label: Text('За відстанню'), icon: Icon(Icons.place_outlined)),
              ],
              selected: {byDistance ? 'distance' : 'rating'},
              onSelectionChanged: (s) => context.go('/restaurants?sort=${s.first}'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final r = list[i];
                return ListTile(
                  key: ValueKey('restaurant-${r.id}'),
                  leading: Text(r.emoji, style: const TextStyle(fontSize: 30)),
                  title: Text(r.name),
                  subtitle: Text('${r.cuisine} · ${r.distanceKm} км'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [const Icon(Icons.star, size: 16), Text(' ${r.rating}')],
                  ),
                  onTap: () => context.push('/restaurants/${r.id}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
