
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';
import '../data/mock_data.dart';
import 'nlp_utils.dart';

class RecipeService {
  RecipeService._();
  static final RecipeService I = RecipeService._();

  static const _prefsKey = 'user_recipes_v1';

  late SharedPreferences _prefs;

  /// Recettes ajoutées par l'utilisateur (persistées)
  final ValueNotifier<List<Recipe>> userRecipes = ValueNotifier<List<Recipe>>(<Recipe>[]);

  /// Retourne la liste combinée (mock + utilisateur)
  List<Recipe> combined() => [...mockRecipes, ...userRecipes.value];

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_prefsKey);
    if (raw != null && raw.isNotEmpty) {
      final List decoded = jsonDecode(raw);
      final list = decoded.map((e) => Recipe.fromMap(Map<String, dynamic>.from(e))).toList();
      userRecipes.value = list;
    }
  }

  Future<void> _save() async {
    final encoded = jsonEncode(userRecipes.value.map((r) => r.toMap()).toList());
    await _prefs.setString(_prefsKey, encoded);
  }

  /// Ajout d'une recette (id unique prefixé 'u_')
  Future<void> addRecipe({
    required String title,
    required List<String> ingredients,
    required List<String> steps,
    required int timeMinutes,
    required String difficulty,
    String? imageUrl,
  }) async {
    final id = 'u_${DateTime.now().millisecondsSinceEpoch}';
    final Recipe r = Recipe(
      id: id,
      title: title.trim(),
      ingredients: normalizeList(ingredients),
      steps: steps.map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      timeMinutes: timeMinutes,
      difficulty: difficulty,
      imageUrl: (imageUrl?.trim().isEmpty ?? true) ? null : imageUrl!.trim(),
    );
    final list = List<Recipe>.from(userRecipes.value)..add(r);
    userRecipes.value = list;
    await _save();
  }

  /// Suppression (optionnel)
  Future<void> deleteRecipe(String id) async {
    final list = List<Recipe>.from(userRecipes.value)..removeWhere((r) => r.id == id);
    userRecipes.value = list;
    await _save();
  }

  /// Récupération par id (nullable)
  Recipe? getById(String id) {
    final all = combined();
    for (final r in all) {
      if (r.id == id) return r;
    }
    return null;
  }
}
