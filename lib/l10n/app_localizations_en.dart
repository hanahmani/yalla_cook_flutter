// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Yalla-Cook';

  @override
  String get addRecipe => 'Add Recipe';

  @override
  String get myFridge => 'My Fridge';

  @override
  String get allRecipes => 'All Recipes';

  @override
  String get favorites => 'Favorites';

  @override
  String get featuredRecipes => 'Featured Recipes';

  @override
  String get recipeTitle => 'Recipe Title';

  @override
  String get titleRequired => 'Title required';

  @override
  String get ingredientsHint => 'e.g. tomatoes, eggs, oil, salt';

  @override
  String get ingredientRequired => 'At least one ingredient';

  @override
  String get steps => 'Steps (one per line)';

  @override
  String get stepsHint => 'e.g.\n- Beat the eggs\n- Season\n- Cook in pan';

  @override
  String get stepRequired => 'At least one step';

  @override
  String get time => 'Time (min)';

  @override
  String get invalidTime => 'Invalid time';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get image => 'Image (URL - optional)';

  @override
  String get imageHint => 'https://example.com/photo.jpg';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get recipeAdded => 'Recipe added successfully';

  @override
  String get filterAll => 'All';

  @override
  String get filterQuick => 'Quick';

  @override
  String get filterCheap => 'Cheap';

  @override
  String get filterTunisian => 'Tunisian';

  @override
  String get searchByNameOrIngredient => 'Search by name or ingredient…';

  @override
  String get noRecipeFound => 'No recipe matches.';

  @override
  String get ingredients => 'Ingredients (comma separated)';

  @override
  String get minutes => 'min';

  @override
  String get availability => 'Availability';

  @override
  String get missing => 'Missing';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get similarRecipes => 'Similar Recipes';
}
