
import 'dart:math';
import 'package:collection/collection.dart';
import '../models/recipe.dart';
import 'nlp_utils.dart';

class Recommender {
  /// Score basé sur la proportion d'ingrédients du frigo présents dans la recette.
  static double coverageScore(List<String> fridge, Recipe recipe) {
    final f = normalizeList(fridge).toSet();
    final r = recipe.ingredients.toSet();
    if (r.isEmpty) return 0.0;
    final inter = f.intersection(r).length;
    return inter / r.length;
  }

  /// Cosinus simplifié (binaire présence/absence).
  static double cosineSimilarity(List<String> a, List<String> b) {
    final A = normalizeList(a).toSet();
    final B = normalizeList(b).toSet();
    final inter = A.intersection(B).length.toDouble();
    final denom = sqrt(A.length.toDouble()) * sqrt(B.length.toDouble());
    return denom == 0 ? 0 : inter / denom;
  }

  /// Classement des recettes par pertinence.
  static List<Recipe> rankRecipes({
    required List<String> fridge,
    required List<Recipe> all,
  }) {
    return all.sortedBy<num>((r) {
      final cov = coverageScore(fridge, r);
      final cos = cosineSimilarity(fridge, r.ingredients);
      // pondération empirique : 0.7 coverage + 0.3 cosinus
      return -(0.7 * cov + 0.3 * cos);
    });
  }

  /// Ingrédients manquants pour une recette.
  static List<String> missingIngredients(List<String> fridge, Recipe r) {
    final f = normalizeList(fridge).toSet();
    return r.ingredients.where((ing) => !f.contains(ing)).toList();
  }

  /// Recettes similaires à partir d'une recette (top N par cosinus).
  static List<Recipe> similarRecipes(Recipe ref, List<Recipe> all, {int top = 5}) {
    final scored = all
        .where((r) => r.id != ref.id)
        .map((r) => MapEntry(r, cosineSimilarity(ref.ingredients, r.ingredients)))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return scored.take(top).map((e) => e.key).toList();
  }
}
