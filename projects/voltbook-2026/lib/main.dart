import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme.dart';
import 'screens.dart';

void main() => runApp(const ProviderScope(child: VoltBookApp()));

class VoltBookApp extends StatelessWidget {
  const VoltBookApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'VoltBook 2026',
    debugShowCheckedModeBanner: false,
    theme: VoltTheme.dark(),
    home: const StoreShell(),
  );
}

class StoreShell extends StatefulWidget {
  const StoreShell({super.key});
  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int index = 0;
  static const pages = [HomeScreen(), AdvisorScreen(), CompareScreen(), ShowcaseScreen(), CartScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Row(children: [
      Container(padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [VoltTheme.accent, VoltTheme.cyan]), borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.bolt, color: VoltTheme.bg, size: 19)),
      const SizedBox(width: 10),
      const Text('VOLTBOOK', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
      const Spacer(),
      const Text('2026 EDITION', style: TextStyle(color: VoltTheme.muted, fontSize: 10, letterSpacing: 1.2)),
    ])),
    body: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: KeyedSubtree(key: ValueKey(index), child: pages[index])),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) => setState(() => index = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Explore'),
        NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI Advisor'),
        NavigationDestination(icon: Icon(Icons.compare_arrows), label: 'Compare'),
        NavigationDestination(icon: Icon(Icons.view_in_ar), label: '3D View'),
        NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
      ],
    ),
  );
}
