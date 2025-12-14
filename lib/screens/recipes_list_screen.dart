
import 'package:flutter/material.dart';
import '../widgets/recipe_card.dart';
import '../services/recommender.dart';
import '../app_router.dart';
import '../models/recipe.dart';
import '../services/fridge_service.dart';
import '../services/recipe_service.dart';
import '../l10n/app_localizations.dart';

class RecipesListScreen extends StatefulWidget {
  const RecipesListScreen({super.key});

  @override
  State<RecipesListScreen> createState() => _RecipesListScreenState();
}

class _RecipesListScreenState extends State<RecipesListScreen> {
  String _query = '';
  String? _filter; // 'rapide', 'économique', 'tunisienne'

  List<Recipe> _applyFilters(List<Recipe> all) {
    final q = _query.trim().toLowerCase();

    bool matchesQuery(Recipe r) {
      if (q.isEmpty) return true;
      if (r.title.toLowerCase().contains(q)) return true;
      return r.ingredients.any((ing) => ing.contains(q));
    }

    bool matchesFilter(Recipe r) {
      if (_filter == null) return true;
      switch (_filter) {
        case 'rapide':
          return r.timeMinutes <= 20;
        case 'économique':
          return r.ingredients.length <= 6;
        case 'tunisienne':
          final t = r.title.toLowerCase();
          return t.contains('couscous') ||
                 t.contains('ojja') ||
                 t.contains('brik') ||
                 t.contains('lablabi') ||
                 t.contains('mechouia') ||
                 t.contains('chakchouka') ||
                 t.contains('chakchouka');
        default:
          return true;
      }
    }

    return all.where((r) => matchesQuery(r) && matchesFilter(r)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.allRecipes),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => setState(() => _filter = v == 'tous' ? null : v),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'tous', child: Text(loc.filterAll)),
              PopupMenuItem(value: 'rapide', child: Text(loc.filterQuick)),
              PopupMenuItem(value: 'économique', child: Text(loc.filterCheap)),
              PopupMenuItem(value: 'tunisienne', child: Text(loc.filterTunisian)),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: ValueListenableBuilder<List<String>>(
        valueListenable: FridgeService.I.items,
        builder: (_, fridge, __) {
          return ValueListenableBuilder<List<Recipe>>(
            valueListenable: RecipeService.I.userRecipes,
            builder: (_, __user, ___) {
              final all = RecipeService.I.combined();
              final ranked = Recommender.rankRecipes(fridge: fridge, all: all);
              final recipes = _applyFilters(ranked);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: loc.searchByNameOrIngredient,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(loc.filterAll),
                          selected: _filter == null,
                          onSelected: (_) => setState(() => _filter = null),
                        ),
                        ChoiceChip(
                          label: Text(loc.filterQuick),
                          selected: _filter == 'rapide',
                          onSelected: (_) => setState(() => _filter = 'rapide'),
                        ),
                        ChoiceChip(
                          label: Text(loc.filterCheap),
                          selected: _filter == 'économique',
                          onSelected: (_) => setState(() => _filter = 'économique'),
                        ),
                        ChoiceChip(
                          label: Text(loc.filterTunisian),
                          selected: _filter == 'tunisienne',
                          onSelected: (_) => setState(() => _filter = 'tunisienne'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: recipes.isEmpty
                        ? Center(child: Text(loc.noRecipeFound))
                        : GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.95,
                            ),
                            itemCount: recipes.length,
                            itemBuilder: (_, i) => RecipeCard(recipe: recipes[i]),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        icon: const Icon(Icons.add),
        label: Text(loc.addRecipe),
        onPressed: () => Navigator.pushNamed(context, AppRouter.addRecipe),
      ),
    );
  }
}
