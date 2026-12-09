import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/laptop_model.dart';
import '../../shared/providers/store_provider.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final items = _category == 'all'
        ? kInitialLaptops
        : kInitialLaptops.where((l) => l.category == _category).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          children: ['all', 'gaming', 'creator', 'ultrabook'].map((cat) {
            return ChoiceChip(
              label: Text(cat.toUpperCase()),
              selected: _category == cat,
              onSelected: (_) => setState(() => _category = cat),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        ...items.map((laptop) {
          final v = laptop.variants.first;
          final compared = store.compareIds.contains(laptop.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${laptop.brand} ${laptop.model}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '\$${v.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6366F1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(laptop.tagline, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text('${v.cpu} · ${v.gpu} · ${v.ramGb}GB RAM · ${v.weightKg}kg',
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () => ref.read(storeProvider.notifier).toggleCompare(laptop.id),
                        child: Text(compared ? 'Compared ✓' : '+ Compare'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          ref.read(storeProvider.notifier).addToCart(laptop, v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Added ${laptop.model} to cart')),
                          );
                        },
                        child: const Text('Add to Cart'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
