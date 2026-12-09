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
    final l = widget.laptop;
    final index = _selectedIdx.clamp(0, l.variants.length - 1);
    final v = l.variants[index];
    final wished = store.wishlist.contains(l.id);
    final compared = store.compareIds.contains(l.id);

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(expandedHeight: 320, pinned: true, stretch: true,
          title: Text(l.brand, style: const TextStyle(fontWeight: FontWeight.w900)),
          actions: [
            IconButton(tooltip: 'Compare',
              onPressed: () => ref.read(storeProvider.notifier).toggleCompare(l.id),
              icon: Icon(Icons.compare_arrows_rounded,
                color: compared ? VoltBookTheme.emerald : null)),
            IconButton(tooltip: 'Wishlist',
              onPressed: () => ref.read(storeProvider.notifier).toggleWishlist(l.id),
              icon: Icon(wished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: wished ? VoltBookTheme.rose : null)),
          ],
          flexibleSpace: FlexibleSpaceBar(background: Stack(fit: StackFit.expand, children: [
            Hero(tag: 'laptop-img-${l.id}', child: InteractiveViewer(
              minScale: 1, maxScale: 3,
              child: Image.network(l.imageUrl, fit: BoxFit.cover,
                loadingBuilder: (_, child, progress) => progress == null ? child :
                  const ColoredBox(color: VoltBookTheme.darkElevated,
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
                errorBuilder: (_, __, ___) => const ColoredBox(color: VoltBookTheme.darkElevated,
                  child: Icon(Icons.laptop_mac_rounded, size: 78, color: Colors.white54))))),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.black38, Colors.transparent, Color(0xE8080D18)],
              stops: [0, .45, 1]))),
            Positioned(left: 18, bottom: 20, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(gradient: VoltBookTheme.brandGradient,
                borderRadius: BorderRadius.circular(20)),
              child: Text(l.badge, style: const TextStyle(color: Colors.white,
                fontSize: 9, fontWeight: FontWeight.w900)))),
            const Positioned(right: 18, bottom: 22, child: Row(children: [
              Icon(Icons.zoom_in_rounded, color: Colors.white, size: 15),
              SizedBox(width: 4), Text('Pinch to zoom', style: TextStyle(
                color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700))])),
          ]))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          sliver: SliverList(delegate: SliverChildListDelegate([
            Row(children: [
              Text(l.brand.toUpperCase(), style: const TextStyle(color: VoltBookTheme.cyan,
                fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
              const Spacer(),
              const Icon(Icons.verified_user_rounded, size: 14, color: VoltBookTheme.emerald),
              const SizedBox(width: 5),
              const Text('Curated selection', style: TextStyle(fontSize: 9,
                color: VoltBookTheme.emerald, fontWeight: FontWeight.w800))]),
            const SizedBox(height: 7),
            Text(l.model, style: const TextStyle(fontSize: 26, height: 1.12,
              letterSpacing: -.8, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            Text(l.description, style: TextStyle(fontSize: 13, height: 1.55,
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(.76))),
            const SizedBox(height: 22),
            const Text('Choose your configuration',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 11),
            ...List.generate(l.variants.length, (i) {
              final option = l.variants[i], selected = i == index;
              return InkWell(onTap: () => setState(() => _selectedIdx = i),
                borderRadius: BorderRadius.circular(17),
                child: AnimatedContainer(duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected ? VoltBookTheme.primary.withOpacity(.12) :
                      Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: selected ? VoltBookTheme.primary :
                      VoltBookTheme.darkBorder, width: selected ? 1.6 : 1)),
                  child: Row(children: [
                    Container(width: 22, height: 22, decoration: BoxDecoration(
                      shape: BoxShape.circle, color: Color(option.colorHex),
                      border: Border.all(color: Colors.white54))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${option.ramGb}GB RAM  •  ${option.storageGb >= 1024 ?
                        '${option.storageGb ~/ 1024}TB' : '${option.storageGb}GB'} SSD',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text('${option.gpu}  •  ${option.colorName}', maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5,
                          color: Theme.of(context).textTheme.bodySmall?.color))])),
                    const SizedBox(width: 6),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(store.formatPrice(option.price), style: const TextStyle(
                        color: VoltBookTheme.cyan, fontWeight: FontWeight.w900, fontSize: 13)),
                      if (selected) const Icon(Icons.check_circle_rounded,
                        color: VoltBookTheme.emerald, size: 17)]),
                  ])));
            }),
            const SizedBox(height: 15),
            const Text('Technical specifications',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 11),
            GridView.count(crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 9, crossAxisSpacing: 9, childAspectRatio: 2.05,
              children: [
                _SpecTile(Icons.memory_rounded, 'Processor', v.cpu),
                _SpecTile(Icons.developer_board_rounded, 'Graphics', v.gpu),
                _SpecTile(Icons.monitor_rounded, 'Display',
                  '${v.displayIn}" ${v.displayHz}Hz ${v.panelType}'),
                _SpecTile(Icons.battery_charging_full_rounded, 'Battery', '${v.batteryWh}Wh'),
                _SpecTile(Icons.scale_rounded, 'Weight', '${v.weightKg} kg'),
                _SpecTile(Icons.storage_rounded, 'Storage',
                  '${v.storageGb >= 1024 ? '${v.storageGb ~/ 1024}TB' : '${v.storageGb}GB'} SSD'),
              ]),
            const SizedBox(height: 18),
            Container(padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: VoltBookTheme.emerald.withOpacity(.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: VoltBookTheme.emerald.withOpacity(.2))),
              child: const Row(children: [
                Icon(Icons.local_shipping_outlined, color: VoltBookTheme.emerald, size: 21),
                SizedBox(width: 10), Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Pakistan-wide shopping support',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                    SizedBox(height: 3), Text('Payment options are available at checkout.',
                      style: TextStyle(fontSize: 10, color: Colors.grey))]))])),
            const SizedBox(height: 105),
          ]))),
      ]),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 18),
        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: VoltBookTheme.darkBorder.withOpacity(.8))),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.12),
            blurRadius: 18, offset: const Offset(0, -5))]),
        child: SafeArea(top: false, child: Row(children: [
          Expanded(child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.circle, size: 7, color: v.stock <= 5 ?
                  VoltBookTheme.amber : VoltBookTheme.emerald),
                const SizedBox(width: 5),
                Text(v.stock <= 5 ? 'Only ${v.stock} left' : 'In stock · Ready to ship',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800,
                    color: v.stock <= 5 ? VoltBookTheme.amber : VoltBookTheme.emerald))]),
              const SizedBox(height: 3),
              AnimatedSwitcher(duration: const Duration(milliseconds: 220),
                child: Text(store.formatPrice(v.price), key: ValueKey('${v.id}-${store.usePkr}'),
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)))])),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: FilledButton.icon(
            onPressed: v.stock <= 0 ? null : () {
              ref.read(storeProvider.notifier).addToCart(l, v);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Added ${l.model} to your cart')));
              Navigator.pop(context);
            },
            icon: const Icon(Icons.shopping_bag_outlined, size: 18),
            label: const Text('Add to cart'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)))),
        ])),
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  final IconData icon; final String label, value;
  const _SpecTile(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: VoltBookTheme.darkBorder)),
    child: Row(children: [
      Icon(icon, size: 18, color: VoltBookTheme.primary), const SizedBox(width: 8),
      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
          const SizedBox(height: 2), Text(value, maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800))])),
    ]));
}