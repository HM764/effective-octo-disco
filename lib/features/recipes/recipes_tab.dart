import 'package:flutter/material.dart';
import '../../data/models.dart';

class RecipesTab extends StatelessWidget {
  final List<RecipeModel> recipes;
  final void Function(RecipeModel) onOpen;
  const RecipesTab({Key? key, required this.recipes, required this.onOpen}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: recipes.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final r = recipes[i];
        return ListTile(
          leading: const Icon(Icons.restaurant_menu),
          title: Text(r.title),
          subtitle: Text('Prep ${r.prepMin} min • Cook ${r.cookMin} min'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => onOpen(r),
        );
      },
    );
  }
}
