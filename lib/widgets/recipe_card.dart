
import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/recommender.dart';
import '../services/fridge_service.dart';
import '../app_router.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  const RecipeCard({super.key, required this.recipe});

  int _availabilityPercent(List<String> fridge) {
    final score = Recommender.coverageScore(fridge, recipe); // 0..1
    return (score * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final fridge = FridgeService.I.items.value;
    final percent = _availabilityPercent(fridge);

    return Card(
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRouter.recipeDetail,
          arguments: RecipeDetailArgs(recipe.id),
        ),
        child: Stack(
          children: [
            // Image
            SizedBox(
              height: 190,
              width: double.infinity,
              child: Hero(
                tag: 'recipe:${recipe.id}',
                child: recipe.imageUrl != null
                    ? Image.network(
                        recipe.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(context),
                      )
                    : _placeholder(context),
              ),
            ),

            // Overlay gradient (haut->bas) pour lisibilité du texte
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withAlpha((0.10 * 255).round()),
                      Colors.black.withAlpha((0.55 * 255).round()),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // Pourcentage de disponibilité (en haut à droite)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _percentColor(percent).withAlpha((0.90 * 255).round()),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '$percent%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),

            // Nom de la recette (sur la photo, en bas)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                recipe.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  shadows: [
                    Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _percentColor(int percent) {
    if (percent >= 80) return Colors.green;
    if (percent >= 40) return Colors.orange;
    return Colors.red;
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.restaurant_menu, size: 64, color: Colors.white70),
      ),
    );
  }
}
