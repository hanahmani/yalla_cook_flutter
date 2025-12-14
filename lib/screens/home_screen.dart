import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../app_router.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../services/fridge_service.dart';
import '../services/recommender.dart';
import '../services/locale_service.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: AppLocalizations.of(context)!.addRecipe,
            onPressed: () => Navigator.pushNamed(context, AppRouter.addRecipe),
          ),
          ThemeModeButton(),
          LangSwitchButton(),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primaryContainer, cs.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.kitchen),
                        label: Text(AppLocalizations.of(context)!.myFridge),
                        onPressed: () => Navigator.pushNamed(context, AppRouter.fridge),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.restaurant_menu),
                        label: Text(AppLocalizations.of(context)!.allRecipes),
                        onPressed: () => Navigator.pushNamed(context, AppRouter.recipes),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.favorite),
                        label: Text(AppLocalizations.of(context)!.favorites),
                        onPressed: () => Navigator.pushNamed(context, AppRouter.favorites),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // --- Section et grille (liste combinée: mock + user) ---
          SliverToBoxAdapter(
            child: ValueListenableBuilder<List<Recipe>>(
              valueListenable: RecipeService.I.userRecipes,
              builder: (context, _, __) {
                final all = RecipeService.I.combined();
                // Affiche 8 recettes à la une ; remplace par 'all' si tu veux toutes.
                final featured = all.take(8).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text(
                        AppLocalizations.of(context)!.featuredRecipes,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: featured.length,
                      itemBuilder: (_, i) => HomeRecipeTile(recipe: featured[i]),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Tuile Home : image (URL) + nom SUR l’image + % disponibilité (à partir du frigo)
class HomeRecipeTile extends StatelessWidget {
  final Recipe recipe;
  const HomeRecipeTile({super.key, required this.recipe});

  int _availabilityPercent(List<String> fridge) {
    final score = Recommender.coverageScore(fridge, recipe); // 0..1
    return (score * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final fridge = FridgeService.I.items.value;
    final percent = _availabilityPercent(fridge);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRouter.recipeDetail,
          arguments: RecipeDetailArgs(recipe.id),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: recipe.imageUrl != null
                      ? Image.network(
                          recipe.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholder(context),
                        )
                      : _placeholder(context),
                ),
                const SizedBox(height: 8),
                // Infos rapides (temps, difficulté)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.timer, size: 16),
                      const SizedBox(width: 4),
                      Text('${recipe.timeMinutes} min'),
                      const SizedBox(width: 12),
                      const Icon(Icons.leaderboard, size: 16),
                      const SizedBox(width: 4),
                      Text(recipe.difficulty),
                    ],
                  ),
                ),
              ],
            ),

            // Dégradé pour lisibilité sur la zone image
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: SizedBox(
                height: 120,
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
            ),

            // Nom SUR l’image (en bas de l’image)
            Positioned(
              left: 8,
              right: 8,
              top: 80,
              child: Text(
                recipe.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
                ),
              ),
            ),

            // Pourcentage (en haut à droite de l’image)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _percentColor(percent).withAlpha((0.90 * 255).round()),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '$percent%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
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
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 36),
      ),
    );
  }
}

// Button to toggle theme mode (light/dark/system)
class ThemeModeButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final mode = themeService.themeMode;
    IconData icon;
    String tooltip;
    if (mode == ThemeMode.light) {
      icon = Icons.light_mode;
      tooltip = 'Mode clair';
    } else if (mode == ThemeMode.dark) {
      icon = Icons.dark_mode;
      tooltip = 'Mode sombre';
    } else {
      icon = Icons.brightness_auto;
      tooltip = 'Mode système';
    }
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: () {
        ThemeMode next;
        if (mode == ThemeMode.light) {
          next = ThemeMode.dark;
        } else if (mode == ThemeMode.dark) {
          next = ThemeMode.system;
        } else {
          next = ThemeMode.light;
        }
        themeService.setTheme(next);
      },
    );
  }
}

// Button to switch language (French/English)
class LangSwitchButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localeService = Provider.of<LocaleService>(context);
    final locale = localeService.locale;
    final isFr = locale == null || locale.languageCode == 'fr';
    return IconButton(
      icon: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          isFr ? 'EN' : 'FR',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
            fontSize: 14,
          ),
        ),
      ),
      tooltip: isFr ? 'Anglais' : 'Français',
      onPressed: () {
        localeService.setLocale(Locale(isFr ? 'en' : 'fr'));
      },
    );
  }
}
