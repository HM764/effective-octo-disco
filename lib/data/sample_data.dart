import 'models.dart';

final List<RecipeModel> sampleRecipes = [
  RecipeModel(
    id: '1',
    title: 'Sheet-Pan Lemon Salmon',
    ingredients: [
      Ingredient(name: 'Salmon fillet', qty: 500, unit: 'g'),
      Ingredient(name: 'Asparagus', qty: 250, unit: 'g'),
      Ingredient(name: 'Lemon', qty: 1, unit: 'unit'),
      Ingredient(name: 'Olive oil', qty: 2, unit: 'tbsp'),
      Ingredient(name: 'Salt', qty: 1, unit: 'tsp'),
    ],
    steps: [
      'Preheat the oven to 180°C.',
      'Place salmon and asparagus on a tray.',
      'Drizzle with olive oil, season with salt.',
      'Bake about 15 minutes with lemon slices.',
    ],
    prepMin: 10,
    cookMin: 15,
    defaultServings: 2,
  ),
  RecipeModel(
    id: '2',
    title: 'Veggie Omelette',
    ingredients: [
      Ingredient(name: 'Eggs', qty: 3, unit: 'unit'),
      Ingredient(name: 'Milk', qty: 30, unit: 'ml'),
      Ingredient(name: 'Bell pepper', qty: 0.5, unit: 'unit'),
      Ingredient(name: 'Onion', qty: 0.5, unit: 'unit'),
      Ingredient(name: 'Salt', qty: 0.5, unit: 'tsp'),
    ],
    steps: [
      'Beat the eggs with milk.',
      'Sauté chopped veggies.',
      'Combine and cook until set.',
    ],
    prepMin: 8,
    cookMin: 7,
    defaultServings: 1,
  ),
];
