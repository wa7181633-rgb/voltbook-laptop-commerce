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
  final _searchCtrl = TextEditingController();
  final _pageCtrl = PageController(viewportFraction: .91);
  Timer? _timer;
  List<LaptopItem> _catalog = kInitialLaptops;
  String _category = 'all', _search = '', _sort = 'featured';
  int _heroPage = 0, _minRam = 0;
  double _maxPrice = 4000;

  @override
  void initState() {
    super.initState();
    _syncCatalog();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageCtrl.hasClients || _catalog.length < 2) return;
      final next = (_heroPage + 1) % _catalog.take(3).length;
      _pageCtrl.animateToPage(next, duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic);
    });
  }
  @override
  void dispose() { _timer?.cancel(); _pageCtrl.dispose(); _searchCtrl.dispose(); super.dispose(); }

  Future<void> _syncCatalog() async {
    final fresh = await _api.fetchCatalog();
    if (mounted) setState(() => _catalog = fresh);
  }
  void _open(LaptopItem laptop) => Navigator.push(context,
    MaterialPageRoute<void>(builder: (_) => ProductDetailScreen(laptop: laptop)));

  Future<void> _filters() async {
    var ram = _minRam;
    var price = _maxPrice;
    final result = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(
        top: Radius.circular(26))),
      builder: (sheet) => StatefulBuilder(builder: (context, update) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 22 + MediaQuery.of(context).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [const Expanded(child: Text('Refine your search',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
                TextButton(onPressed: () => update(() { ram = 0; price = 4000; }),
                  child: const Text('Reset'))]),
              const SizedBox(height: 14),
              const Text('Minimum RAM', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(spacing: 7, children: [0, 16, 24, 32, 48, 64].map((n) =>
                ChoiceChip(label: Text(n == 0 ? 'Any' : '$n GB+'), selected: ram == n,
                  onSelected: (_) => update(() => ram = n))).toList()),
              const SizedBox(height: 18),
              Row(children: [const Expanded(child: Text('Maximum price (USD)',
                style: TextStyle(fontWeight: FontWeight.w800))),
                Text('\$' + price.round().toString(), style: const TextStyle(
                  color: VoltBookTheme.cyan, fontWeight: FontWeight.w900))]),
              Slider(value: price, min: 500, max: 4000, divisions: 35,
                onChanged: (v) => update(() => price = v)),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: FilledButton(
                onPressed: () => Navigator.pop(sheet, true),
                child: const Text('Show matching laptops'))),
            ],
          ),
        ),
      )),
    );
    if (result == true && mounted) setState(() { _minRam = ram; _maxPrice = price; });
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final featured = _catalog.take(3).toList();
    final items = _catalog.where((l) {
      if (_category != 'all' && l.category != _category) return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        final text = '${l.brand} ${l.model} ${l.tagline} ${l.variants.map((v) =>
          '${v.cpu} ${v.gpu} ${v.ramGb}GB').join(' ')}'.toLowerCase();
        if (!text.contains(q)) return false;
      }
      return l.variants.any((v) => v.ramGb >= _minRam && v.price <= _maxPrice);
    }).toList();

    double lowest(LaptopItem l) => l.variants.map((v) => v.price)
      .reduce((a, b) => a < b ? a : b);
    switch (_sort) {
      case 'price_low': items.sort((a, b) => lowest(a).compareTo(lowest(b))); break;
      case 'price_high': items.sort((a, b) => lowest(b).compareTo(lowest(a))); break;
      case 'ram': items.sort((a, b) => b.variants.first.ramGb.compareTo(a.variants.first.ramGb)); break;
      case 'weight': items.sort((a, b) => a.variants.first.weightKg.compareTo(b.variants.first.weightKg)); break;
    }

    return RefreshIndicator(onRefresh: _syncCatalog, child: ListView(
      padding: const EdgeInsets.only(bottom: 112),
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: VoltBookTheme.emerald.withOpacity(.12),
                borderRadius: BorderRadius.circular(20)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.verified_rounded, size: 13, color: VoltBookTheme.emerald),
                SizedBox(width: 5), Text('CURATED FLAGSHIP TECH', style: TextStyle(
                  color: VoltBookTheme.emerald, fontSize: 9, letterSpacing: 1,
                  fontWeight: FontWeight.w900))])),
            const SizedBox(height: 13),
            Text(store.isUrdu ? 'اپنا اگلا پاور ہاؤس دریافت کریں' : 'Find your next\npowerhouse.',
              style: const TextStyle(fontSize: 30, height: 1.08,
                fontWeight: FontWeight.w900, letterSpacing: -1)),
            const SizedBox(height: 7),
            Text('Performance, craftsmanship and innovation — handpicked for you.',
              style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
          ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(controller: _searchCtrl,
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search brand, model, CPU or GPU',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.isEmpty ? null : IconButton(
                onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); },
                icon: const Icon(Icons.close_rounded))))),
        const SizedBox(height: 18),
        if (featured.isNotEmpty) SizedBox(height: 222,
          child: PageView.builder(controller: _pageCtrl, itemCount: featured.length,
            onPageChanged: (i) => setState(() => _heroPage = i),
            itemBuilder: (_, i) {
              final l = featured[i];
              return GestureDetector(onTap: () => _open(l),
                child: Container(margin: const EdgeInsets.symmetric(horizontal: 6),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: VoltBookTheme.primary.withOpacity(.35))),
                  child: Stack(fit: StackFit.expand, children: [
                    _LaptopImage(url: l.imageUrl),
                    const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.black12, Color(0xF0080D18)]))),
                    Positioned(left: 18, right: 18, bottom: 17, child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _Pill(l.badge, VoltBookTheme.cyan),
                        const SizedBox(height: 9),
                        Text('${l.brand} ${l.model}', maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 20,
                            height: 1.1, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 5),
                        Text('${store.formatPrice(l.variants.first.price)}  ·  Explore model →',
                          style: const TextStyle(color: VoltBookTheme.cyan,
                            fontSize: 12, fontWeight: FontWeight.w800)),
                      ])),
                  ])));
            })),
        if (featured.length > 1) Padding(padding: const EdgeInsets.only(top: 10),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children:
            List.generate(featured.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 220), margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _heroPage ? 22 : 6, height: 6,
              decoration: BoxDecoration(color: i == _heroPage ? VoltBookTheme.primary :
                Colors.grey.withOpacity(.35), borderRadius: BorderRadius.circular(8)))))),
        Padding(padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
          child: Row(children: [
            const Expanded(child: Text('Shop by category',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
            Text('${_catalog.length} products', style: TextStyle(fontSize: 10,
              color: Theme.of(context).textTheme.bodySmall?.color))])),
        SizedBox(height: 48, child: ListView(scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            ('all', 'All laptops', Icons.grid_view_rounded),
            ('gaming', 'Gaming', Icons.sports_esports_rounded),
            ('creator', 'Creator', Icons.brush_rounded),
            ('ultrabook', 'Ultrabook', Icons.bolt_rounded),
          ].map((c) {
            final selected = _category == c.$1;
            return Padding(padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(selected: selected, showCheckmark: false,
                avatar: Icon(c.$3, size: 16, color: selected ? Colors.white : VoltBookTheme.cyan),
                label: Text(c.$2), onSelected: (_) => setState(() => _category = c.$1),
                selectedColor: VoltBookTheme.primary,
                labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : null)));
          }).toList())),
        Padding(padding: const EdgeInsets.fromLTRB(18, 22, 18, 12),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Featured laptops', style: TextStyle(fontSize: 19,
                fontWeight: FontWeight.w900, letterSpacing: -.4)),
              Text('${items.length} matching models', style: TextStyle(fontSize: 11,
                color: Theme.of(context).textTheme.bodySmall?.color))])),
            OutlinedButton.icon(onPressed: _filters,
              icon: const Icon(Icons.tune_rounded, size: 16), label: const Text('Filter'),
              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact)),
            const SizedBox(width: 6),
            PopupMenuButton<String>(onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'featured', child: Text('Featured')),
                PopupMenuItem(value: 'price_low', child: Text('Price: low to high')),
                PopupMenuItem(value: 'price_high', child: Text('Price: high to low')),
                PopupMenuItem(value: 'ram', child: Text('Most RAM')),
                PopupMenuItem(value: 'weight', child: Text('Lightest first'))],
              child: Container(padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VoltBookTheme.darkBorder)),
                child: const Icon(Icons.sort_rounded, size: 19))),
          ])),
        if (items.isEmpty) Padding(padding: const EdgeInsets.all(30),
          child: Column(children: [
            const Icon(Icons.search_off_rounded, size: 42, color: Colors.grey),
            const SizedBox(height: 10), const Text('No laptops match these filters.',
              style: TextStyle(fontWeight: FontWeight.w800)),
            TextButton(onPressed: () => setState(() {
              _category = 'all'; _search = ''; _searchCtrl.clear(); _minRam = 0; _maxPrice = 4000;
            }), child: const Text('Clear all filters'))]))
        else ...List.generate(items.length, (index) {
          final l = items[index], v = items[index].variants.first;
          final wished = store.wishlist.contains(l.id), compared = store.compareIds.contains(l.id);
          return TweenAnimationBuilder<double>(key: ValueKey('${l.id}-$_category-$_sort'),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 260 + (index * 45).clamp(0, 250)),
            curve: Curves.easeOutCubic,
            builder: (_, value, child) => Opacity(opacity: value,
              child: Transform.translate(offset: Offset(0, 14 * (1-value)), child: child)),
            child: Container(margin: const EdgeInsets.fromLTRB(16, 0, 16, 13),
              decoration: BoxDecoration(color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: VoltBookTheme.darkBorder),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(store.darkMode ? .12 : .035),
                  blurRadius: 18, offset: const Offset(0, 7))]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GestureDetector(onTap: () => _open(l),
                  child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                    child: Stack(children: [
                      AspectRatio(aspectRatio: 16/9, child: Hero(tag: 'laptop-img-${l.id}',
                        child: _LaptopImage(url: l.imageUrl))),
                      Positioned(left: 12, top: 12, child: _Pill(l.badge, VoltBookTheme.primary)),
                      Positioned(right: 8, top: 7, child: IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: Colors.black54,
                          foregroundColor: wished ? VoltBookTheme.rose : Colors.white),
                        onPressed: () => ref.read(storeProvider.notifier).toggleWishlist(l.id),
                        icon: Icon(wished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 19))),
                    ]))),
                Padding(padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.brand.toUpperCase(), style: const TextStyle(color: VoltBookTheme.cyan,
                      fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Text(l.model, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, height: 1.15, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Text(l.tagline, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
                    const SizedBox(height: 11),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      _SpecBadge(Icons.memory_rounded, '${v.ramGb}GB RAM'),
                      _SpecBadge(Icons.storage_rounded, v.storageGb >= 1024 ?
                        '${v.storageGb ~/ 1024}TB SSD' : '${v.storageGb}GB SSD'),
                      _SpecBadge(Icons.graphic_eq_rounded, v.gpu.replaceFirst('NVIDIA ', '')),
                      _SpecBadge(Icons.monitor_rounded, '${v.displayHz}Hz ${v.panelType}')]),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('STARTING FROM', style: TextStyle(fontSize: 8, letterSpacing: 1,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).textTheme.bodySmall?.color)),
                        const SizedBox(height: 3),
                        Text(store.formatPrice(v.price), style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w900))])),
                      OutlinedButton.icon(onPressed: () =>
                        ref.read(storeProvider.notifier).toggleCompare(l.id),
                        icon: Icon(compared ? Icons.check_rounded : Icons.compare_arrows_rounded, size: 15),
                        label: Text(compared ? 'Added' : 'Compare'),
                        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 9))),
                      const SizedBox(width: 7),
                      FilledButton(onPressed: () => _open(l),
                        style: FilledButton.styleFrom(visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 14)),
                        child: const Text('View')),
                    ]),
                  ])),
              ])));
        }),
        const SizedBox(height: 18),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text('Secure checkout  •  Pakistan payment options  •  Curated hardware',
            style: TextStyle(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color))),
      ],
    ));
  }
}

class _LaptopImage extends StatelessWidget {
  final String url;
  const _LaptopImage({required this.url});
  @override
  Widget build(BuildContext context) => Image.network(url, width: double.infinity, fit: BoxFit.cover,
    loadingBuilder: (_, child, progress) => progress == null ? child :
      const ColoredBox(color: VoltBookTheme.darkElevated,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
    errorBuilder: (_, __, ___) => const ColoredBox(color: VoltBookTheme.darkElevated,
      child: Center(child: Icon(Icons.laptop_mac_rounded, size: 52, color: Colors.white54))));
}
class _Pill extends StatelessWidget {
  final String text; final Color color;
  const _Pill(this.text, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: color.withOpacity(.92), borderRadius: BorderRadius.circular(20)),
    child: Text(text.toUpperCase(), style: const TextStyle(color: Colors.white,
      fontSize: 8.5, letterSpacing: .7, fontWeight: FontWeight.w900)));
}
class _SpecBadge extends StatelessWidget {
  final IconData icon; final String text;
  const _SpecBadge(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(color: VoltBookTheme.primary.withOpacity(.09),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: VoltBookTheme.primary.withOpacity(.15))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 11, color: VoltBookTheme.cyan), const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700))]));
}