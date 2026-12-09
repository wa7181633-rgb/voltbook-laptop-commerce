import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/laptop_model.dart';
import '../../shared/providers/store_provider.dart';

class RecommenderScreen extends ConsumerStatefulWidget {
  const RecommenderScreen({super.key});

  @override
  ConsumerState<RecommenderScreen> createState() => _RecommenderScreenState();
}

class _RecommenderScreenState extends ConsumerState<RecommenderScreen> {
  double _budget = 2500;
  double _gaming = 7;
  double _portability = 6;

  @override
  Widget build(BuildContext context) {
    final ranked = kInitialLaptops
        .where((l) => l.variants.first.price <= _budget * 1.1)
        .map((l) {
          final v = l.variants.first;
          final gpuScore = v.gpu.contains('RTX') ? 0.95 : 0.45;
          final portScore = ((3.0 - v.weightKg) / 2.0).clamp(0.0, 1.0);
          final score = ((gpuScore * _gaming + portScore * _portability) /
                  (_gaming + _portability + 0.01) *
                  100)
              .clamp(0, 100);
          return (laptop: l, score: score);
        })
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('AI Laptop Advisor', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Max Budget: \$${_budget.toStringAsFixed(0)}'),
        Slider(value: _budget, min: 1000, max: 3500, divisions: 25, onChanged: (v) => setState(() => _budget = v)),
        Text('Gaming Priority: ${_gaming.toStringAsFixed(0)}/10'),
        Slider(value: _gaming, min: 0, max: 10, divisions: 10, onChanged: (v) => setState(() => _gaming = v)),
        Text('Portability Priority: ${_portability.toStringAsFixed(0)}/10'),
        Slider(value: _portability, min: 0, max: 10, divisions: 10, onChanged: (v) => setState(() => _portability = v)),
        const SizedBox(height: 12),
        ...ranked.map((r) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text('${r.laptop.brand} ${r.laptop.model}'),
                subtitle: Text('${r.score.toStringAsFixed(1)}% Match · \$${r.laptop.variants.first.price.toStringAsFixed(0)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () => ref.read(storeProvider.notifier).addToCart(r.laptop, r.laptop.variants.first),
                ),
              ),
            )),
      ],
    );
  }
}
