import 'package:flutter/material.dart';
import '../../data/models.dart';

class PlannerTab extends StatefulWidget {
  final List<RecipeModel> recipes;
  final String Function(String) t;
  const PlannerTab({Key? key, required this.recipes, required this.t}) : super(key: key);

  @override
  State<PlannerTab> createState() => _PlannerTabState();
}

class PlanEntry {
  final int dayIndex;
  final String recipeId;
  PlanEntry({required this.dayIndex, required this.recipeId});
}

class _PlannerTabState extends State<PlannerTab> {
  final List<PlanEntry> _plan = [];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 7,
      itemBuilder: (context, day) {
        final items = _plan.where((e) => e.dayIndex == day).toList();
        return Card(
          margin: const EdgeInsets.all(8),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Day ${day + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                for (final e in items)
                  ListTile(
                    dense: true,
                    title: Text(widget.recipes.firstWhere((r) => r.id == e.recipeId).title),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => setState(() => _plan.remove(e)),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final selected = await showDialog<String>(
                        context: context,
                        builder: (_) => _PickRecipeDialog(recipes: widget.recipes),
                      );
                      if (selected != null) {
                        setState(() => _plan.add(PlanEntry(dayIndex: day, recipeId: selected)));
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PickRecipeDialog extends StatelessWidget {
  final List<RecipeModel> recipes;
  const _PickRecipeDialog({Key? key, required this.recipes}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: const Text('Pick a recipe'),
      children: [
        for (final r in recipes)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, r.id),
            child: Text(r.title),
          )
      ],
    );
  }
}
