import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../shared/models/laptop_model.dart';
import '../../shared/providers/store_provider.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final LaptopItem laptop;

  const ProductDetailScreen({super.key, required this.laptop});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedIdx = 0;

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final laptop = widget.laptop;
    final variant = laptop.variants[_selectedIdx];
    final isWished = store.wishlist.contains(laptop.id);
    final isCompared = store.compareIds.contains(laptop.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'laptop-img-${laptop.id}',
                    child: Image.network(
                      laptop.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFF1E293B),
                        child: Icon(Icons.laptop_mac, size: 72),
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black45, Colors.transparent, Color(0xEE070B14)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: VoltBookTheme.brandGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        laptop.badge,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => ref.read(storeProvider.notifier).toggleCompare(laptop.id),
                icon: Icon(
                  Icons.compare_arrows_rounded,
                  color: isCompared ? VoltBookTheme.emerald : Colors.white,
                ),
              ),
              IconButton(
                onPressed: () => ref.read(storeProvider.notifier).toggleWishlist(laptop.id),
                icon: Icon(
                  isWished ? Icons.favorite : Icons.favorite_border,
                  color: isWished ? VoltBookTheme.rose : Colors.white,
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Text(
                      laptop.brand.toUpperCase(),
                      style: const TextStyle(
                        color: VoltBookTheme.cyan,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.star_rounded, color: VoltBookTheme.amber, size: 18),
                    const SizedBox(width: 4),
                    Text('${laptop.rating} (${laptop.reviews})',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  laptop.model,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  laptop.description,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.75),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Configure Hardware',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                ...List.generate(laptop.variants.length, (i) {
                  final v = laptop.variants[i];
                  final selected = i == _selectedIdx;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIdx = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: selected
                            ? VoltBookTheme.primary.withOpacity(0.14)
                            : Theme.of(context).cardTheme.color,
                        border: Border.all(
                          color: selected ? VoltBookTheme.primary : VoltBookTheme.darkBorder,
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(v.colorHex),
                              border: Border.all(color: Colors.white54, width: 1.5),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${v.ramGb}GB RAM · ${v.storageGb >= 1024 ? '${v.storageGb ~/ 1024}TB' : '${v.storageGb}GB'} SSD',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text('${v.gpu} · ${v.colorName}',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Text(
                            store.formatPrice(v.price),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: VoltBookTheme.cyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 14),
                const Text(
                  'Technical Specifications',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.35,
                  children: [
                    _SpecTile(icon: Icons.memory, label: 'Processor', value: variant.cpu),
                    _SpecTile(icon: Icons.videogame_asset, label: 'Graphics', value: variant.gpu),
                    _SpecTile(
                        icon: Icons.monitor,
                        label: 'Display',
                        value: '${variant.displayIn}" ${variant.displayHz}Hz ${variant.panelType}'),
                    _SpecTile(
                        icon: Icons.battery_charging_full,
                        label: 'Battery & Weight',
                        value: '${variant.batteryWh}Wh · ${variant.weightKg}kg'),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: const Border(top: BorderSide(color: VoltBookTheme.darkBorder)),
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.stock <= 5 ? 'Only ${variant.stock} left!' : 'In Stock · Ready to Ship',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: variant.stock <= 5 ? VoltBookTheme.amber : VoltBookTheme.emerald,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    store.formatPrice(variant.price),
                    key: ValueKey('${variant.id}-${store.usePkr}'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                ref.read(storeProvider.notifier).addToCart(laptop, variant);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Added ${laptop.model} (${variant.ramGb}GB) to cart'),
                  ),
                );
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(14),
              child: Ink(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  gradient: VoltBookTheme.brandGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Add to Cart',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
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
}

class _SpecTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SpecTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).cardTheme.color,
        border: Border.all(color: VoltBookTheme.darkBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: VoltBookTheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
