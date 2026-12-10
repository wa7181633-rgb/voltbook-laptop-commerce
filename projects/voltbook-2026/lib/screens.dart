import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'catalog.dart';
import 'store.dart';
import 'theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = width > 900 ? 3 : width > 600 ? 2 : 1;
    return ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF252E50), Color(0xFF152B36), VoltTheme.panel]),
        borderRadius: BorderRadius.circular(26), border: Border.all(color: VoltTheme.border)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('THE 2026 COLLECTION', style: TextStyle(color: VoltTheme.cyan, letterSpacing: 2, fontSize: 10, fontWeight: FontWeight.w900)),
          SizedBox(height: 14), Text('Power your\nnext big idea.', style: TextStyle(fontSize: 34, height: 1.05, fontWeight: FontWeight.w900)),
          SizedBox(height: 10), Text('Find the machine that moves at your speed.', style: TextStyle(color: VoltTheme.muted)),
          SizedBox(height: 18), Wrap(spacing: 8, children: [_Tag('AI READY'), _Tag('OLED'), _Tag('RTX 50 SERIES')]),
        ])),
      const SizedBox(height: 24),
      const Text('Curated machines', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 14),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: laptops.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: 330),
        itemBuilder: (context, i) => _LaptopCard(laptop: laptops[i])),
      const SizedBox(height: 16),
      const Card(child: ListTile(leading: Icon(Icons.auto_awesome, color: VoltTheme.cyan, size: 30), title: Text('Need a recommendation?'), subtitle: Text('Use the AI Advisor to match specs to your workload.'))),
    ]);
  }
}

class _LaptopCard extends ConsumerWidget {
  const _LaptopCard({required this.laptop});
  final Laptop laptop;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    decoration: BoxDecoration(color: VoltTheme.panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: VoltTheme.border)),
    clipBehavior: Clip.antiAlias,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Stack(fit: StackFit.expand, children: [
        Image.network(laptop.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: VoltTheme.panel2, child: Icon(Icons.laptop_mac, size: 70))),
        Positioned(top: 10, left: 10, child: _Tag(laptop.category.toUpperCase())),
        Positioned(top: 4, right: 4, child: IconButton.filledTonal(
          onPressed: () => ref.read(compareProvider.notifier).update((items) {
            if (items.contains(laptop.id)) return items.where((id) => id != laptop.id).toList();
            return items.length < 4 ? [...items, laptop.id] : items;
          }), icon: const Icon(Icons.compare_arrows))),
      ])),
      Padding(padding: const EdgeInsets.all(13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(laptop.brand, style: const TextStyle(color: VoltTheme.cyan, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4), Text(laptop.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 5), Text('${laptop.ram}GB RAM · ${laptop.storage ~/ 1000}TB SSD', style: const TextStyle(color: VoltTheme.muted, fontSize: 11)),
        const SizedBox(height: 8), Row(children: [
          Expanded(child: Text('Rs. ${laptop.price}', style: const TextStyle(color: VoltTheme.cyan, fontWeight: FontWeight.w900))),
          IconButton.filled(onPressed: () { ref.read(cartProvider.notifier).add(laptop.id); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to your bag'))); }, icon: const Icon(Icons.add_shopping_cart, size: 17)),
        ]),
      ])),
    ]),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: VoltTheme.accent.withOpacity(.17), borderRadius: BorderRadius.circular(30), border: Border.all(color: VoltTheme.accent.withOpacity(.35))),
    child: Text(text, style: const TextStyle(fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w900)));
}

class AdvisorScreen extends StatefulWidget {
  const AdvisorScreen({super.key});
  @override
  State<AdvisorScreen> createState() => _AdvisorScreenState();
}
class _AdvisorScreenState extends State<AdvisorScreen> {
  final budget = TextEditingController(text: '550000');
  String use = 'Development';
  List<Laptop> results = [];
  int score(Laptop p, int max) {
    if (p.price > max) return -1;
    var s = 30;
    if (use == 'Gaming' && p.category == 'Gaming') s += 45;
    if (use == 'Creative' && p.category == 'Creator') s += 45;
    if (use == 'Business' && p.category == 'Business') s += 45;
    if (use == 'Development') s += p.ram >= 32 ? 40 : 15;
    if (p.battery >= 12) s += 8;
    return s;
  }
  void run() {
    final max = int.tryParse(budget.text.replaceAll(',', '')) ?? 0;
    setState(() { results = [...laptops]..sort((a,b) => score(b,max).compareTo(score(a,max))); results = results.where((p) => score(p,max) >= 0).take(3).toList(); });
  }
  @override
  void dispose() { budget.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Your personal hardware analyst', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
    const SizedBox(height: 8), const Text('Explainable on-device recommendations. No external AI key required.', style: TextStyle(color: VoltTheme.muted)),
    const SizedBox(height: 22), TextField(controller: budget, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Maximum budget (PKR)', prefixText: 'Rs. ')),
    const SizedBox(height: 18), const Text('Primary workload', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 10), Wrap(spacing: 8, children: ['Development','Gaming','Creative','Business'].map((v) => ChoiceChip(label: Text(v), selected: use == v, onSelected: (_) => setState(() => use = v))).toList()),
    const SizedBox(height: 18), FilledButton.icon(onPressed: run, icon: const Icon(Icons.auto_awesome), label: const Text('Find my best match')),
    const SizedBox(height: 22), if (results.isEmpty) const Text('Choose your budget and workload to generate a ranked shortlist.', style: TextStyle(color: VoltTheme.muted)),
    ...results.asMap().entries.map((e) => Card(child: ListTile(
      leading: CircleAvatar(backgroundColor: VoltTheme.accent.withOpacity(.2), child: Text('${e.key + 1}')),
      title: Text(e.value.name, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text('${e.value.cpu} · ${e.value.ram}GB RAM\nRs. ${e.value.price}'),
      isThreeLine: true, trailing: const Icon(Icons.verified, color: VoltTheme.cyan),
    ))),
  ]);
}

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(compareProvider);
    final selected = laptops.where((p) => ids.contains(p.id)).toList();
    final rows = <String, String Function(Laptop)>{
      'Price': (p) => 'Rs. ${p.price}', 'CPU': (p) => p.cpu, 'GPU': (p) => p.gpu,
      'Memory': (p) => '${p.ram} GB', 'Storage': (p) => '${p.storage} GB SSD',
      'Display': (p) => p.display, 'Battery': (p) => '${p.battery} hours', 'Weight': (p) => '${p.weight} kg',
    };
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Compare the details', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8), const Text('Select up to four devices.', style: TextStyle(color: VoltTheme.muted)),
      const SizedBox(height: 14), Wrap(spacing: 8, children: laptops.map((p) => FilterChip(label: Text(p.brand), selected: ids.contains(p.id), onSelected: (v) => ref.read(compareProvider.notifier).update((old) {
        if (v && old.length < 4) return [...old, p.id]; return old.where((id) => id != p.id).toList();
      }))).toList()),
      const SizedBox(height: 18), if (selected.isEmpty) const Text('Choose at least one laptop.'),
      ...rows.entries.map((row) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: VoltTheme.panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: VoltTheme.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(row.key.toUpperCase(), style: const TextStyle(color: VoltTheme.cyan, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10), Row(crossAxisAlignment: CrossAxisAlignment.start, children: selected.map((p) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 8), child: Text(row.value(p), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))))).toList()),
        ]))),
    ]);
  }
}

class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});
  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}
class _ShowcaseScreenState extends State<ShowcaseScreen> {
  double rx = -.12;
  double ry = -.22;
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final laptop = laptops[selected];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('See it from every angle',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Drag the laptop to change its perspective.',
            style: TextStyle(color: VoltTheme.muted)),
        const SizedBox(height: 28),
        GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              ry += details.delta.dx * .008;
              rx = (rx - details.delta.dy * .008).clamp(-.8, .8).toDouble();
            });
          },
          child: SizedBox(
            height: 280,
            child: Center(
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0015)
                  ..rotateX(rx)
                  ..rotateY(ry),
                child: Container(
                  width: 290,
                  height: 205,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8998AD),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: VoltTheme.accent.withOpacity(.25),
                        blurRadius: 38,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      laptop.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: VoltTheme.panel2,
                        child: Icon(Icons.laptop_mac, size: 90),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Center(
          child: Text(
            'DRAG TO ROTATE',
            style: TextStyle(
              color: VoltTheme.cyan,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          laptop.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: laptops.asMap().entries.map((entry) {
            return ChoiceChip(
              label: Text(entry.value.brand),
              selected: selected == entry.key,
              onSelected: (_) {
                setState(() {
                  selected = entry.key;
                  rx = -.12;
                  ry = -.22;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        const Text(
          'Perspective-transform preview. True 3D mesh rendering requires licensed GLB/GLTF assets and a dedicated renderer.',
          textAlign: TextAlign.center,
          style: TextStyle(color: VoltTheme.muted, fontSize: 11),
        ),
      ],
    );
  }
}

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final ctrl = ref.read(cartProvider.notifier);
    final items = laptops.where((p) => cart.containsKey(p.id)).toList();
    final total = items.fold<int>(0, (sum,p) => sum + p.price * (cart[p.id] ?? 0));
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Your bag', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8), Text('${cart.values.fold<int>(0,(a,b)=>a+b)} items selected', style: const TextStyle(color: VoltTheme.muted)),
      const SizedBox(height: 18),
      if (items.isEmpty) const Padding(padding: EdgeInsets.all(40), child: Column(children: [Icon(Icons.shopping_bag_outlined, size: 54, color: VoltTheme.muted), SizedBox(height: 12), Text('Your bag is waiting for something powerful.')])),
      ...items.map((p) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        const Icon(Icons.laptop_mac, color: VoltTheme.cyan, size: 30), const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)), Text('Rs. ${p.price}', style: const TextStyle(color: VoltTheme.muted, fontSize: 12))])),
        IconButton(onPressed: () => ctrl.decrement(p.id), icon: const Icon(Icons.remove_circle_outline)),
        Text('${cart[p.id]}'), IconButton(onPressed: () => ctrl.add(p.id), icon: const Icon(Icons.add_circle_outline)),
      ])))),
      if (items.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        Row(children: [const Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16))), Text('Rs. $total', style: const TextStyle(color: VoltTheme.cyan, fontWeight: FontWeight.w900, fontSize: 18))]),
        const SizedBox(height: 16), SizedBox(width: double.infinity, child: FilledButton(onPressed: () => showDialog<void>(context: context, builder: (dctx) => AlertDialog(
          title: const Text('Demo checkout'), content: Text('Order preview: Rs. $total. No payment is collected.'),
          actions: [TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('Back')), FilledButton(onPressed: () { ctrl.clear(); Navigator.pop(dctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo order placed locally.'))); }, child: const Text('Confirm demo order'))],
        )), child: const Text('Continue to checkout'))),
        const SizedBox(height: 8), const Text('Local demo only — no live payment, stock reservation or order API.', textAlign: TextAlign.center, style: TextStyle(color: VoltTheme.muted, fontSize: 10)),
      ]))),
    ]);
  }
}
