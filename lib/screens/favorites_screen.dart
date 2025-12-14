
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../services/favorites_service.dart';
import '../widgets/recipe_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesService.I;

    return Scaffold(
      appBar: AppBar(title: const Text('Favoris')),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: favs.favorites,
        builder: (_, set, __) {
          final favRecipes = mockRecipes.where((r) => set.contains(r.id)).toList();
          if (favRecipes.isEmpty) return const Center(child: Text('Aucun favori pour le moment'));
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: favRecipes.length,
            itemBuilder: (_, i) => RecipeCard(recipe: favRecipes[i]),
          );
        },
      ),
    );
  }
}
