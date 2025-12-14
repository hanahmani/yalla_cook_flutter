
import 'package:flutter/material.dart';
import '../services/recipe_service.dart';
import '../services/nlp_utils.dart';
import '../l10n/app_localizations.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _ingredientsCtrl = TextEditingController(); // séparés par virgule
  final _stepsCtrl = TextEditingController();       // 1 étape par ligne
  final _timeCtrl = TextEditingController();
  String _difficulty = 'facile';
  final _imageUrlCtrl = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _ingredientsCtrl.dispose();
    _stepsCtrl.dispose();
    _timeCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final title = _titleCtrl.text.trim();
    final ingredients = _ingredientsCtrl.text
        .split(RegExp(r'[,\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final steps = _stepsCtrl.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final time = int.tryParse(_timeCtrl.text.trim()) ?? 0;
    final img = _imageUrlCtrl.text.trim();

    await RecipeService.I.addRecipe(
      title: title,
      ingredients: normalizeList(ingredients),
      steps: steps,
      timeMinutes: time,
      difficulty: _difficulty,
      imageUrl: img.isEmpty ? null : img,
    );

    if (mounted) {
      setState(() => _saving = false);
      Navigator.pop(context); // retour après enregistrement
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.recipeAdded)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.addRecipe)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: InputDecoration(labelText: loc.recipeTitle, prefixIcon: const Icon(Icons.title)),
              validator: (v) => (v == null || v.trim().isEmpty) ? loc.titleRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredientsCtrl,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: loc.ingredients,
                hintText: loc.ingredientsHint,
                prefixIcon: const Icon(Icons.list_alt),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? loc.ingredientRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stepsCtrl,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: loc.steps,
                hintText: loc.stepsHint,
                prefixIcon: const Icon(Icons.format_list_numbered),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? loc.stepRequired : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _timeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: loc.time,
                      prefixIcon: const Icon(Icons.timer),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n <= 0) return loc.invalidTime;
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _difficulty, // <-- remplace 'value' par 'initialValue'
                    items: [
                      DropdownMenuItem(value: 'facile', child: Text(loc.difficultyEasy)),
                      DropdownMenuItem(value: 'moyen', child: Text(loc.difficultyMedium)),
                      DropdownMenuItem(value: 'difficile', child: Text(loc.difficultyHard)),
                    ],
                    onChanged: (v) => setState(() => _difficulty = v ?? 'facile'),
                    decoration: InputDecoration(
                      labelText: loc.difficulty,
                      prefixIcon: const Icon(Icons.leaderboard),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrlCtrl,
              decoration: InputDecoration(
                labelText: loc.image,
                hintText: loc.imageHint,
                prefixIcon: const Icon(Icons.image),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(_saving ? loc.saving : loc.save),
            ),
          ],
        ),
      ),
    );
  }
}
