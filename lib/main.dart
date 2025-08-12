import 'package:flutter/material.dart';
import 'l10n/i18n.dart';
import 'data/models.dart';
import 'data/sample_data.dart';
import 'features/recipes/recipes_tab.dart';
import 'features/planner/planner_tab.dart';
import 'features/cooking/cooking_tab.dart';
import 'features/shopping/shopping_tab.dart';

void main() {
  runApp(const RecipeManagerApp());
}

class RecipeManagerApp extends StatelessWidget {
  const RecipeManagerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe Manager',
      theme: ThemeData(
        useMaterial3: false,
        primarySwatch: Colors.teal,
      ),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  AppLanguage language = AppLanguage.en;
  AppUnits units = AppUnits.metric;

  late TabController _tab;
  RecipeModel? _currentRecipe;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _setCurrentRecipe(RecipeModel? r) {
    setState(() => _currentRecipe = r);
  }

  @override
  Widget build(BuildContext context) {
    String Function(String) t = (k) => i18n[language]![k] ?? k;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('app_title')),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Recipes', icon: Icon(Icons.book)),
            Tab(text: 'Planner', icon: Icon(Icons.calendar_today)),
            Tab(text: 'Cooking', icon: Icon(Icons.soup_kitchen)),
            Tab(text: 'Shopping', icon: Icon(Icons.shopping_cart)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => _SettingsDialog(
                language: language,
                units: units,
                onChanged: (lang, un) => setState(() {
                  language = lang;
                  units = un;
                }),
              ),
            ),
          )
        ],
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          RecipesTab(
            recipes: sampleRecipes,
            onOpen: (r) {
              _setCurrentRecipe(r);
              _tab.animateTo(2);
            },
          ),
          PlannerTab(
            recipes: sampleRecipes,
            t: t,
          ),
          CookingTab(
            recipe: _currentRecipe ?? sampleRecipes.first,
            t: t,
          ),
          ShoppingTab(recipes: sampleRecipes, units: units),
        ],
      ),
    );
  }
}

class _SettingsDialog extends StatefulWidget {
  final AppLanguage language;
  final AppUnits units;
  final void Function(AppLanguage, AppUnits) onChanged;
  const _SettingsDialog({Key? key, required this.language, required this.units, required this.onChanged}) : super(key: key);

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late AppLanguage language;
  late AppUnits units;

  @override
  void initState() {
    super.initState();
    language = widget.language;
    units = widget.units;
  }

  @override
  Widget build(BuildContext context) {
    String Function(String) t = (k) => i18n[language]![k] ?? k;

    return AlertDialog(
      title: Text(t('settings')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('language'), style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(
              label: Text(i18n[AppLanguage.en]!['english']!),
              selected: language == AppLanguage.en,
              onSelected: (_) => setState(() => language = AppLanguage.en),
            ),
            ChoiceChip(
              label: Text(i18n[AppLanguage.es]!['spanish']!),
              selected: language == AppLanguage.es,
              onSelected: (_) => setState(() => language = AppLanguage.es),
            ),
          ]),
          const SizedBox(height: 16),
          Text(t('units'), style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(
              label: Text(i18n[language]!['metric']!),
              selected: units == AppUnits.metric,
              onSelected: (_) => setState(() => units = AppUnits.metric),
            ),
            ChoiceChip(
              label: Text(i18n[language]!['imperial']!),
              selected: units == AppUnits.imperial,
              onSelected: (_) => setState(() => units = AppUnits.imperial),
            ),
          ]),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(i18n[language]!['cancel']!),
        ),
        FilledButton(
          onPressed: () {
            widget.onChanged(language, units);
            Navigator.pop(context);
          },
          child: Text(i18n[language]!['save']!),
        )
      ],
    );
  }
}
