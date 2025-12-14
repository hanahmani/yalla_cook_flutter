// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Yalla-Cook';

  @override
  String get addRecipe => 'Ajouter une recette';

  @override
  String get myFridge => 'Mon Frigo';

  @override
  String get allRecipes => 'Toutes les recettes';

  @override
  String get favorites => 'Favoris';

  @override
  String get featuredRecipes => 'Recettes à la une';

  @override
  String get recipeTitle => 'Titre de la recette';

  @override
  String get titleRequired => 'Titre requis';

  @override
  String get ingredientsHint => 'ex: tomates, oeufs, huile, sel';

  @override
  String get ingredientRequired => 'Au moins un ingrédient';

  @override
  String get steps => 'Étapes (1 ligne = 1 étape)';

  @override
  String get stepsHint => 'ex:\n- Battre les oeufs\n- Assaisonner\n- Cuire à la poêle';

  @override
  String get stepRequired => 'Au moins une étape';

  @override
  String get time => 'Temps (min)';

  @override
  String get invalidTime => 'Temps invalide';

  @override
  String get difficulty => 'Difficulté';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Moyen';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get image => 'Image (URL - optionnel)';

  @override
  String get imageHint => 'https://exemple.com/photo.jpg';

  @override
  String get save => 'Enregistrer';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get recipeAdded => 'Recette ajoutée avec succès';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterQuick => 'Rapide';

  @override
  String get filterCheap => 'Économique';

  @override
  String get filterTunisian => 'Tunisienne';

  @override
  String get searchByNameOrIngredient => 'Recherche par nom ou ingrédient…';

  @override
  String get noRecipeFound => 'Aucune recette ne correspond.';

  @override
  String get ingredients => 'Ingrédients (séparés par des virgules)';

  @override
  String get minutes => 'min';

  @override
  String get availability => 'Disponibilité';

  @override
  String get missing => 'Manquants';

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get removeFromFavorites => 'Retirer des favoris';

  @override
  String get similarRecipes => 'Recettes similaires';
}
