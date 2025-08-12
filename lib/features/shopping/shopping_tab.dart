import 'package:flutter/material.dart';
import '../../data/models.dart';

class ShoppingTab extends StatelessWidget {
  final List<RecipeModel> recipes;
  final AppUnits units;
  const ShoppingTab({Key? key, required this.recipes, required this.units}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Aggregate ingredients by name+unit
    final Map<String, num> totals = {};
    for (final r in recipes) {
      for (final ing in r.ingredients) {
        final key = '${ing.name}|${ing.unit}';
        totals[key] = (totals[key] ?? 0) + ing.qty;
      }
    }

    final entries = totals.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final e = entries[i];
        final parts = e.key.split('|');
        final name = parts[0];
        final unit = parts[1];
        return ListTile(
          title: Text(name),
          trailing: Text('${e.value} $unit'),
        );
      },
    );
  }
}
