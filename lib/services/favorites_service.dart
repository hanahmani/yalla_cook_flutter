
import 'package:flutter/foundation.dart';

class FavoritesService {
  FavoritesService._();
  static final FavoritesService I = FavoritesService._();

  final ValueNotifier<Set<String>> favorites = ValueNotifier<Set<String>>(<String>{});

  bool isFavorite(String id) => favorites.value.contains(id);

  void toggle(String id) {
    final set = Set<String>.from(favorites.value);
    if (!set.add(id)) set.remove(id);
    favorites.value = set;
  }
}
