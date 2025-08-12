import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const RecipeApp());

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipes',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const HomeScreen(),
    );
  }
}

class Ingredient {
  final String name;
  final num qty;
  final String unit;
  Ingredient(this.name, this.qty, this.unit);
}

class Recipe {
  final String id;
  final String title;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final int prepMin;
  final int cookMin;
  Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.prepMin,
    required this.cookMin,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final TabController _tab = TabController(length: 4, vsync: this);
  final List<Recipe> _recipes = _sampleRecipes;
  final List<String> _planner = []; // list of recipe ids in the plan
  Recipe? _current;

  @override
  void initState() {
    super.initState();
    _current = _recipes.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Manager'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Recipes', icon: Icon(Icons.menu_book)),
            Tab(text: 'Planner', icon: Icon(Icons.event_note)),
            Tab(text: 'Cooking', icon: Icon(Icons.soup_kitchen)),
            Tab(text: 'Shopping', icon: Icon(Icons.shopping_cart)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _recipesTab(),
          _plannerTab(),
          _cookingTab(),
          _shoppingTab(),
        ],
      ),
    );
  }

  Widget _recipesTab() {
    return ListView.builder(
      itemCount: _recipes.length,
      itemBuilder: (_, i) {
        final r = _recipes[i];
        final inPlan = _planner.contains(r.id);
        return ListTile(
          title: Text(r.title),
          subtitle: Text('${r.ingredients.length} ingredients • ${r.prepMin + r.cookMin} min'),
          trailing: IconButton(
            icon: Icon(inPlan ? Icons.check_circle : Icons.add_circle_outline),
            onPressed: () => setState(() {
              if (inPlan) {
                _planner.remove(r.id);
              } else {
                _planner.add(r.id);
              }
            }),
          ),
          onTap: () => _showRecipe(r),
        );
      },
    );
  }

  void _showRecipe(Recipe r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (_, ctrl) => SingleChildScrollView(
          controller: ctrl,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(r.title, style: Theme.of(context).textTheme.titleLarge)),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        if (_planner.contains(r.id)) {
                          _planner.remove(r.id);
                        } else {
                          _planner.add(r.id);
                        }
                      });
                      Navigator.pop(context);
                      _tab.animateTo(1);
                    },
                    icon: const Icon(Icons.event_available),
                    label: Text(_planner.contains(r.id) ? 'Remove from plan' : 'Add to plan'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Ingredients', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...r.ingredients.map((e) => Text('• ${e.qty} ${e.unit} ${e.name}')),
              const SizedBox(height: 16),
              Text('Steps', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...r.steps.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text('${e.key + 1}. ${e.value}'),
              )),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  setState(() => _current = r);
                  Navigator.pop(context);
                  _tab.animateTo(2);
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start cooking'),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _plannerTab() {
    if (_planner.isEmpty) {
      return const Center(child: Text('No recipes in your plan yet.'));
    }
    final list = _recipes.where((r) => _planner.contains(r.id)).toList();
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final r = list[i];
        return ListTile(
          title: Text(r.title),
          subtitle: Text('${r.ingredients.length} items'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => setState(() => _planner.remove(r.id)),
          ),
          onTap: () => _showRecipe(r),
        );
      },
    );
  }

  // Simple per-step timer manager for the Cooking tab
  Timer? _ticker;
  int _remaining = 0;
  int? _stepIndex;

  void _startTimer(int seconds, int stepIndex) {
    _ticker?.cancel();
    setState(() {
      _remaining = seconds;
      _stepIndex = stepIndex;
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        setState(() => _remaining = 0);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Timer done')),
        );
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  Widget _cookingTab() {
    final r = _current ?? _recipes.first;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: r.steps.length,
              itemBuilder: (_, i) {
                final stepTxt = r.steps[i];
                final isActive = _stepIndex == i && _remaining > 0;
                return Card(
                  child: ListTile(
                    title: Text('${i + 1}. $stepTxt'),
                    subtitle: isActive ? Text('Timer: $_remaining s') : null,
                    trailing: IconButton(
                      icon: Icon(isActive ? Icons.stop : Icons.timer),
                      onPressed: () {
                        if (isActive) {
                          setState(() {
                            _remaining = 0;
                            _stepIndex = null;
                          });
                          _ticker?.cancel();
                        } else {
                          _startTimer(60, i); // default 60s quick timer
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _shoppingTab() {
    final used = _recipes.where((r) => _planner.contains(r.id)).toList();
    final Map<String, num> totals = {};
    for (final r in used) {
      for (final ing in r.ingredients) {
        final key = '${ing.unit}|${ing.name}';
        totals[key] = (totals[key] ?? 0) + ing.qty;
      }
    }
    if (totals.isEmpty) {
      return const Center(child: Text('Your shopping list is empty.'));
    }
    final entries = totals.entries.toList()..sort((a,b) => a.key.compareTo(b.key));
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final parts = entries[i].key.split('|');
        final unit = parts[0];
        final name = parts[1];
        final qty = entries[i].value;
        return ListTile(
          title: Text(name),
          trailing: Text('$qty $unit'),
        );
      },
    );
  }
}

final List<Recipe> _sampleRecipes = [
  Recipe(
    id: '1',
    title: 'Lemon Salmon Traybake',
    ingredients: [
      Ingredient('salmon fillets', 2, 'unit'),
      Ingredient('asparagus', 250, 'g'),
      Ingredient('lemon', 1, 'unit'),
      Ingredient('olive oil', 2, 'tbsp'),
      Ingredient('salt', 1, 'tsp'),
      Ingredient('pepper', 0.5, 'tsp'),
    ],
    steps: [
      'Preheat oven to 200°C (390°F).',
      'Place salmon and asparagus on a tray.',
      'Drizzle with oil, season, top with lemon.',
      'Bake ~15 minutes. Rest and serve.',
    ],
    prepMin: 10,
    cookMin: 15,
  ),
  Recipe(
    id: '2',
    title: 'Veggie Omelette',
    ingredients: [
      Ingredient('eggs', 6, 'unit'),
      Ingredient('milk', 60, 'ml'),
      Ingredient('mixed veg (chopped)', 150, 'g'),
      Ingredient('salt', 0.5, 'tsp'),
      Ingredient('pepper', 0.25, 'tsp'),
      Ingredient('butter', 1, 'tbsp'),
    ],
    steps: [
      'Beat the eggs with milk.',
      'Sauté chopped veggies in butter.',
      'Pour eggs, cook gently, fold and serve.',
    ],
    prepMin: 8,
    cookMin: 10,
  ),
];
