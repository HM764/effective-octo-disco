import 'package:flutter/material.dart';
import '../../data/models.dart';
import '../timers/timer_dialog.dart';

class CookingTab extends StatelessWidget {
  final RecipeModel recipe;
  final String Function(String) t;
  const CookingTab({Key? key, required this.recipe, required this.t}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(recipe.title, style: Theme.of(context).textTheme.headline6),
        const SizedBox(height: 12),
        Text(t('steps'), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (int i = 0; i < recipe.steps.length; i++)
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(recipe.steps[i]),
              trailing: IconButton(
                icon: const Icon(Icons.timer),
                onPressed: () async {
                  final secs = await showDialog<int>(
                    context: context,
                    builder: (_) => const TimerDialog(),
                  );
                  if (secs != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Timer set for $secs seconds (demo).')),
                    );
                  }
                },
              ),
            ),
          ),
      ],
    );
  }
}
