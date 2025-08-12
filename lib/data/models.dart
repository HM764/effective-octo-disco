enum AppLanguage { en, es }
enum AppUnits { metric, imperial }

class Ingredient {
  final String name;
  final num qty;
  final String unit;
  Ingredient({required this.name, required this.qty, required this.unit});
}

class RecipeModel {
  final String id;
  final String title;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final int prepMin;
  final int cookMin;
  final int defaultServings;

  RecipeModel({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.prepMin,
    required this.cookMin,
    required this.defaultServings,
  });
}
