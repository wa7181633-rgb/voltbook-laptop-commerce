import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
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
  double _creator = 7;

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final ranked = kInitialLaptops
        .where((l) => l.variants.first.price <= _budget * 1.1)
        .map((l) {
          final v = l.variants.first;
          final gpuScore = v.gpu.contains('5080') || v.gpu.contains('5090')
              ? 1.0
              : v.gpu.contains('RTX')
                  ? 0.88
                  : v.gpu.contains('M4')
                      ? 0.82
                      : 0.45;
          final portScore = ((3.0 - v.weightKg) / 2.0).clamp(0.0, 1.0);
          final creatorScore =
              ((v.panelType == 'OLED' || v.panelType == 'Mini-LED' ? 0.95 : 0.6) +
                      (v.ramGb / 64.0).clamp(0.0, 1.0)) /
                  2.0;
          final totalW = _gaming + _portability + _creator + 0.01;
          final score =
              ((gpuScore * _gaming + portScore * _portability + creatorScore * _creator) /
                      totalW *
                      100)
                  .clamp(0.0, 99.5);
          return (laptop: l, score: score);
        })
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: VoltBookTheme.brandGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white),
                  SizedBox(width: 8),
                  Text('AI Laptop Advisor',
                      style: TextStyle(
                          color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                ],
              ),
              SizedBox(height: 4),
              Text(
                'Tune your budget & workload — Gemini × DeepSeek engine ranks exact hardware matches in real time.',
                style: TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SliderRow(
                  label: 'Max Budget',
                  valueLabel: store.formatPrice(_budget),
                  value: _budget,
                  min: 1100,
                  max: 3800,
                  divisions: 27,
                  onChanged: (v) => setState(() => _budget = v),
                ),
                _SliderRow(
                  label: 'Gaming & 3D',
                  valueLabel: '${_gaming.round()}/10',
                  value: _gaming,
                  min: 0,
                  max: 10,
                  divisions: 10,
                  onChanged: (v) => setState(() => _gaming = v),
                ),
                _SliderRow(
                  label: 'Portability',
                  valueLabel: '${_portability.round()}/10',
                  value: _portability,
                  min: 0,
                  max: 10,
                  divisions: 10,
                  onChanged: (v) => setState(() => _portability = v),
                ),
                _SliderRow(
                  label: 'Creator & Dev',
                  valueLabel: '${_creator.round()}/10',
                  value: _creator,
                  min: 0,
                  max: 10,
                  divisions: 10,
                  onChanged: (v) => setState(() => _creator = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(ranked.length, (idx) {
          final r = ranked[idx];
          final v = r.laptop.variants.first;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Animated Circular Match Score Ring
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: r.score / 100),
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.easeOutCubic,
                    builder: (_, val, __) => SizedBox(
                      width: 56,
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: val,
                            strokeWidth: 5,
                            backgroundColor: VoltBookTheme.darkBorder,
                            valueColor: AlwaysStoppedAnimation(
                              idx == 0 ? VoltBookTheme.emerald : VoltBookTheme.primary,
                            ),
                          ),
                          Text(
                            '${(val * 100).round()}%',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${idx + 1} · ${r.laptop.brand} ${r.laptop.model}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${v.gpu} · ${v.ramGb}GB · ${v.weightKg}kg',
                          style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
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
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: VoltBookTheme.primary),
                    onPressed: () {
                      ref.read(storeProvider.notifier).addToCart(r.laptop, v);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added ${r.laptop.model} to cart')),
                      );
                    },
                    icon: const Icon(Icons.add_shopping_cart, color: Colors.white, size: 18),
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

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text(valueLabel,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: VoltBookTheme.cyan)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: VoltBookTheme.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
