import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../shared/models/laptop_model.dart';
import '../../shared/providers/store_provider.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _api = VoltBookApiClient();
  List<LaptopItem> _catalog = kInitialLaptops;
  String _category = 'all';

  @override
  void initState() {
    super.initState();
    _syncCatalog();
  }

  Future<void> _syncCatalog() async {
    final fresh = await _api.fetchCatalog();
    if (mounted) setState(() => _catalog = fresh);
  }

  void _openConfigurator(LaptopItem laptop) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${laptop.brand} ${laptop.model}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...laptop.variants.map((v) => ListTile(
                  title: Text('${v.ramGb}GB RAM · ${v.storageGb}GB SSD'),
                  subtitle: Text('${v.cpu} · ${v.gpu}'),
                  trailing: FilledButton(
                    onPressed: () {
                      ref.read(storeProvider.notifier).addToCart(laptop, v);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added ${v.sku} to cart')),
                      );
                    },
                    child: Text('\$${v.price.toStringAsFixed(0)}'),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final items = _category == 'all'
        ? _catalog
        : _catalog.where((l) => l.category == _category).toList();

    return RefreshIndicator(
      onRefresh: _syncCatalog,
      child: ListView(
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
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      laptop.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.laptop_mac, size: 48),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${laptop.brand} ${laptop.model}',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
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
                        Text(laptop.tagline,
                            style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 8),
                        Text('${v.cpu} · ${v.gpu} · ${v.ramGb}GB RAM · ${v.weightKg}kg',
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            OutlinedButton(
                              onPressed: () => ref
                                  .read(storeProvider.notifier)
                                  .toggleCompare(laptop.id),
                              child: Text(compared ? 'Compared ✓' : '+ Compare'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () => _openConfigurator(laptop),
                              child: const Text('Configure & Buy'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
