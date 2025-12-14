
import 'package:flutter/material.dart';
import '../services/nlp_utils.dart';
import '../services/fridge_service.dart';

class FridgeScreen extends StatefulWidget {
  const FridgeScreen({super.key});

  @override
  State<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final service = FridgeService.I;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon Frigo')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Ajouter un ingrédient (ex: tomates)',
                      prefixIcon: Icon(Icons.add),
                    ),
                    onSubmitted: (_) => _add(service),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: () => _add(service), child: const Text('Ajouter')),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<String>>(
              valueListenable: service.items,
              builder: (_, fridge, __) {
                if (fridge.isEmpty) return const Center(child: Text('Aucun ingrédient pour l’instant'));
                return ListView.separated(
                  itemCount: fridge.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final ing = fridge[i];
                    return ListTile(
                      leading: const Icon(Icons.kitchen),
                      title: Text(ing),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(icon: const Icon(Icons.edit), onPressed: () => _edit(service, ing)),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => service.remove(ing)),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _add(FridgeService s) {
    s.add(_controller.text);
    _controller.clear();
  }

  Future<void> _edit(FridgeService s, String oldIng) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) {
        final c = TextEditingController(text: oldIng);
        return AlertDialog(
          title: const Text('Modifier ingrédient'),
          content: TextField(controller: c),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(context, normalizeToken(c.text)), child: const Text('OK')),
          ],
        );
      },
    );
    if (newName != null && newName.isNotEmpty) s.update(oldIng, newName);
  }
}
