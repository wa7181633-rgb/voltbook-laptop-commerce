import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../shared/models/laptop_model.dart';
import '../../shared/providers/store_provider.dart';
import '../product/product_detail_screen.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _api = VoltBookApiClient();
  final _pageCtrl = PageController(viewportFraction: 0.92);
  Timer? _autoSlide;
  int _heroPage = 0;
  List<LaptopItem> _catalog = kInitialLaptops;
  String _category = 'all';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _syncCatalog();
    _autoSlide = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pageCtrl.hasClients) return;
      final next = (_heroPage + 1) % 3;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoSlide?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _syncCatalog() async {
    final fresh = await _api.fetchCatalog();
    if (mounted) setState(() => _catalog = fresh);
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final featured = _catalog.take(3).toList();
    final items = _catalog.where((l) {
      if (_category != 'all' && l.category != _category) return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        final hay =
            '${l.brand} ${l.model} ${l.tagline} ${l.variants.first.gpu} ${l.variants.first.cpu}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return RefreshIndicator(
      onRefresh: _syncCatalog,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: store.isUrdu
                    ? 'RTX 5080, M4 Pro, OLED تلاش کریں...'
                    : 'Search RTX 5080, M4 Pro, OLED...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Theme.of(context).cardTheme.color,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: VoltBookTheme.darkBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: VoltBookTheme.darkBorder),
                ),
              ),
            ),
          ),

          // Auto-Sliding Hero Carousel
          SizedBox(
            height: 195,
            child: PageView.builder(
              controller: _pageCtrl,
              onPageChanged: (i) => setState(() => _heroPage = i),
              itemCount: featured.length,
              itemBuilder: (context, idx) {
                final laptop = featured[idx];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailScreen(laptop: laptop),
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: VoltBookTheme.primary.withOpacity(0.4)),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          laptop.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: Color(0xFF1E293B)),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [Colors.black26, Color(0xE6070B14)],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: VoltBookTheme.brandGradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  laptop.badge,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${laptop.brand} ${laptop.model}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${store.formatPrice(laptop.variants.first.price)} · Tap to Configure →',
                                style: const TextStyle(
                                  color: VoltBookTheme.cyan,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Animated Carousel Dot Indicators
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(featured.length, (i) {
              final active = i == _heroPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: active
                      ? VoltBookTheme.primary
                      : Colors.grey.withOpacity(0.4),
                ),
              );
            }),
          ),

          // Category Pills with Icons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              children: [
                ('all', store.isUrdu ? 'تمام' : 'All Flagships',
                    Icons.grid_view_rounded),
                ('gaming', store.isUrdu ? 'گیمنگ' : 'Gaming',
                    Icons.sports_esports_rounded),
                ('creator', store.isUrdu ? 'کریئیٹر' : 'Creator',
                    Icons.brush_rounded),
                ('ultrabook', store.isUrdu ? 'الٹرا بک' : 'Ultrabook',
                    Icons.bolt_rounded),
              ].map((cat) {
                final selected = _category == cat.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _category = cat.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: selected ? VoltBookTheme.brandGradient : null,
                        color:
                            selected ? null : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? Colors.transparent
                              : VoltBookTheme.darkBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            cat.$3,
                            size: 15,
                            color: selected ? Colors.white : VoltBookTheme.cyan,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cat.$2,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Staggered Animated Luxury Product Cards
          ...List.generate(items.length, (index) {
            final laptop = items[index];
            final v = laptop.variants.first;
            final isWished = store.wishlist.contains(laptop.id);
            final isCompared = store.compareIds.contains(laptop.id);

            return TweenAnimationBuilder<double>(
              key: ValueKey('${laptop.id}-$_category'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration:
                  Duration(milliseconds: 300 + (index * 70).clamp(0, 350)),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 22 * (1 - value)),
                  child: child,
                ),
              ),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ProductDetailScreen(laptop: laptop),
                  ),
                ),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Hero(
                              tag: 'laptop-img-${laptop.id}',
                              child: Image.network(
                                laptop.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.laptop_mac, size: 48),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.72),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star_rounded,
                                      color: VoltBookTheme.amber, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${laptop.rating} · ${laptop.badge}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black.withOpacity(0.55),
                              ),
                              onPressed: () => ref
                                  .read(storeProvider.notifier)
                                  .toggleWishlist(laptop.id),
                              icon: AnimatedScale(
                                scale: isWished ? 1.2 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                child: Icon(
                                  isWished
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isWished
                                      ? VoltBookTheme.rose
                                      : Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              laptop.brand.toUpperCase(),
                              style: const TextStyle(
                                color: VoltBookTheme.cyan,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              laptop.model,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(laptop.tagline,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12.5)),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _MiniChip(v.gpu),
                                _MiniChip('${v.ramGb}GB RAM'),
                                _MiniChip('${v.displayHz}Hz ${v.panelType}'),
                                _MiniChip('${v.weightKg}kg'),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: Text(
                                    store.formatPrice(v.price),
                                    key: ValueKey('${v.id}-${store.usePkr}'),
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: isCompared
                                          ? VoltBookTheme.emerald
                                          : VoltBookTheme.darkBorder,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () => ref
                                      .read(storeProvider.notifier)
                                      .toggleCompare(laptop.id),
                                  child: Text(
                                    isCompared ? 'Compared ✓' : '+ Compare',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isCompared
                                          ? VoltBookTheme.emerald
                                          : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: VoltBookTheme.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          ProductDetailScreen(laptop: laptop),
                                    ),
                                  ),
                                  child: Text(
                                      store.isUrdu ? 'تفصیل' : 'Configure'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String text;
  const _MiniChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: VoltBookTheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
