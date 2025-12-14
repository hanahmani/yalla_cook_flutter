
import 'package:flutter/foundation.dart';
import 'nlp_utils.dart';

class FridgeService {
  FridgeService._();
  static final FridgeService I = FridgeService._();

  final ValueNotifier<List<String>> items = ValueNotifier<List<String>>(<String>['oeufs', 'huile']);

  void add(String ing) {
    final n = normalizeToken(ing);
    if (n.isEmpty) return;
    final list = List<String>.from(items.value);
    if (!list.contains(n)) {
      list.add(n);
      items.value = list;
    }
  }

  void remove(String ing) {
    final list = List<String>.from(items.value)..remove(ing);
    items.value = list;
  }

  void update(String oldIng, String newIng) {
    final n = normalizeToken(newIng);
    final list = List<String>.from(items.value);
    final idx = list.indexOf(oldIng);
    if (idx != -1 && n.isNotEmpty) {
      list[idx] = n;
      items.value = list;
    }
  }
}
