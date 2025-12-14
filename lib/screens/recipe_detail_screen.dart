import 'package:flutter/material.dart';
import '../services/recommender.dart';
import '../app_router.dart';
import '../models/recipe.dart';
import '../services/fridge_service.dart';
import '../services/favorites_service.dart';
import '../services/recipe_service.dart';
import '../l10n/app_localizations.dart';

class RecipeDetailScreen extends StatefulWidget {
  final RecipeDetailArgs args;
  const RecipeDetailScreen({super.key, required this.args});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  Recipe _getRecipe() {
    final all = RecipeService.I.combined();
    return all.firstWhere((r) => r.id == widget.args.recipeId);
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _getRecipe();
    final fridge = FridgeService.I.items.value;
    final missing = Recommender.missingIngredients(fridge, recipe);
    final all = RecipeService.I.combined();
    final similar = Recommender.similarRecipes(recipe, all, top: 6);
    final percent = (Recommender.coverageScore(fridge, recipe) * 100).round();
    final favs = FavoritesService.I;
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(recipe.title),
              background: Hero(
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
            actions: [
              ValueListenableBuilder<Set<String>>(
                valueListenable: favs.favorites,
                builder: (_, set, __) {
                  final isFav = set.contains(recipe.id);
                  return IconButton(
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                    onPressed: () => favs.toggle(recipe.id),
                    tooltip: isFav ? loc.removeFromFavorites : loc.addToFavorites,
                  );
                },
              ),
            ],
          ),
          SliverList.list(
            children: [
              // Badges info (temps, difficulté, disponibilité, manquants)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                        label: Text('${recipe.timeMinutes} ${loc.minutes}'),
                        avatar: const Icon(Icons.timer)),
                    Chip(
                        label: Text('${loc.difficulty}: ${recipe.difficulty}'),
                        avatar: const Icon(Icons.leaderboard)),
                    Chip(
                      label: Text('${loc.availability}: $percent%'),
                      avatar: const Icon(Icons.inventory_2),
                      backgroundColor: Colors.blue.shade50,
                    ),
                    if (missing.isNotEmpty)
                      Chip(
                        label: Text('${loc.missing}: ${missing.join(', ')}'),
                        avatar: const Icon(Icons.warning_amber),
                        backgroundColor: Colors.orange.shade100,
                      ),
                  ],
                ),
              ),

              const Divider(),

              // Ingrédients
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  loc.ingredients,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ...recipe.ingredients.map((ing) {
                final hasIt = fridge.contains(ing);
                return ListTile(
                  leading: Icon(hasIt ? Icons.check_circle : Icons.cancel,
                      color: hasIt ? Colors.green : Colors.red),
                  title: Text(ing),
                );
              }),

              const Divider(),

              // Étapes
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  loc.steps,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ...recipe.steps.asMap().entries.map(
                    (e) => ListTile(
                      leading: CircleAvatar(child: Text('${e.key + 1}')),
                      title: Text(e.value),
                    ),
                  ),

              const Divider(),

              // Recettes similaires (carrousel horizontal)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  loc.similarRecipes,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(
                height: 210,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: similar.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final sr = similar[i];
                    return SizedBox(
                      width: 260,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.pushReplacementNamed(
                            context,
                            AppRouter.recipeDetail,
                            arguments: RecipeDetailArgs(sr.id),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: sr.imageUrl != null
                                    ? Image.network(
                                        sr.imageUrl!,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        errorBuilder: (_, __, ___) =>
                                            _miniPlaceholder(context),
                                      )
                                    : _miniPlaceholder(context),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  sr.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.timer, size: 16),
                                    const SizedBox(width: 4),
                                    Text('${sr.timeMinutes} min'),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.leaderboard, size: 16),
                                    const SizedBox(width: 4),
                                    Text(sr.difficulty),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ],
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: const Center(
        child: Icon(Icons.restaurant, color: Colors.white, size: 84),
      ),
    );
  }

  Widget _miniPlaceholder(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: const Center(
        child: Icon(Icons.local_dining, size: 48),
      ),
    );
  }
}
