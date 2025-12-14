
class Recipe {
  final String id;
  final String title;
  final List<String> ingredients; // noms normalisés
  final List<String> steps;
  final int timeMinutes;
  final String difficulty; // "facile", "moyen", "difficile"
  final String? imageUrl;

  Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.timeMinutes,
    required this.difficulty,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'ingredients': ingredients,
        'steps': steps,
        'timeMinutes': timeMinutes,
        'difficulty': difficulty,
        'imageUrl': imageUrl,
      };

  factory Recipe.fromMap(Map<String, dynamic> map) => Recipe(
        id: map['id'] as String,
        title: map['title'] as String,
        ingredients: (map['ingredients'] as List).map((e) => e.toString()).toList(),
        steps: (map['steps'] as List).map((e) => e.toString()).toList(),
        timeMinutes: (map['timeMinutes'] as num).toInt(),
        difficulty: map['difficulty'] as String,
        imageUrl: map['imageUrl'] as String?,
      );
}
