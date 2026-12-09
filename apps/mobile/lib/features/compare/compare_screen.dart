import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../shared/models/laptop_model.dart';
import '../../shared/providers/store_provider.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    final selected = kInitialLaptops.where((l) => store.compareIds.contains(l.id)).toList();

    if (selected.isEmpty) {
      return const Center(
        child: Text('Tap "+ Compare" on laptops to compare specs side-by-side.'),
      );
    }

    final bestRam = selected.map((l) => l.variants.first.ramGb).reduce((a, b) => a > b ? a : b);
    final bestHz = selected.map((l) => l.variants.first.displayHz).reduce((a, b) => a > b ? a : b);
    final lightest =
        selected.map((l) => l.variants.first.weightKg).reduce((a, b) => a < b ? a : b);
    final bestBat =
        selected.map((l) => l.variants.first.batteryWh).reduce((a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Text(
          'Spec Showdown (${selected.length}/4)',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        const Text('Green bars highlight the category winner.',
            style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 14),
        ...selected.map((l) {
          final v = l.variants.first;
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          l.imageUrl,
                          width: 64,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.laptop_mac),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${l.brand} ${l.model}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            Text(store.formatPrice(v.price),
                                style: const TextStyle(
                                    color: VoltBookTheme.cyan, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => ref.read(storeProvider.notifier).toggleCompare(l.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _BarMetric('RAM', '${v.ramGb} GB', v.ramGb / 64, v.ramGb == bestRam),
                  _BarMetric('Refresh Rate', '${v.displayHz} Hz ${v.panelType}', v.displayHz / 240,
                      v.displayHz == bestHz),
                  _BarMetric('Portability', '${v.weightKg} kg', (3.0 - v.weightKg) / 2.2,
                      v.weightKg == lightest),
                  _BarMetric('Battery', '${v.batteryWh} Wh', v.batteryWh / 100,
                      v.batteryWh == bestBat),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _BarMetric extends StatelessWidget {
  final String label;
  final String text;
  final double ratio;
  final bool winner;

  const _BarMetric(this.label, this.text, this.ratio, this.winner);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(
                winner ? '$text ★' : text,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: winner ? VoltBookTheme.emerald : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio.clamp(0.1, 1.0)),
            duration: const Duration(milliseconds: 500),
            builder: (_, val, __) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: val,
                minHeight: 7,
                backgroundColor: VoltBookTheme.darkBorder,
                valueColor: AlwaysStoppedAnimation(
                  winner ? VoltBookTheme.emerald : VoltBookTheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
