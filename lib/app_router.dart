
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/fridge_screen.dart';
import 'screens/recipes_list_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/add_recipe_screen.dart'; // <-- AJOUT

class AppRouter {
  static const home = '/';
  static const fridge = '/fridge';
  static const recipes = '/recipes';
  static const recipeDetail = '/recipe';
  static const favorites = '/favorites';
  static const addRecipe = '/add-recipe'; // <-- AJOUT

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case fridge:
        return MaterialPageRoute(builder: (_) => const FridgeScreen());
      case recipes:
        return MaterialPageRoute(builder: (_) => const RecipesListScreen());
      case recipeDetail:
        final args = settings.arguments as RecipeDetailArgs;
        return MaterialPageRoute(builder: (_) => RecipeDetailScreen(args: args));
      case favorites:
        return MaterialPageRoute(builder: (_) => const FavoritesScreen());
      case addRecipe: // <-- AJOUT
        return MaterialPageRoute(builder: (_) => const AddRecipeScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route inconnue')),
          ),
        );
    }
  }
}

class RecipeDetailArgs {
  final String recipeId;
  RecipeDetailArgs(this.recipeId);
}
