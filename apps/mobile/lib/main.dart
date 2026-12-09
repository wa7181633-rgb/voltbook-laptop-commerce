import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'features/catalog/catalog_screen.dart';
import 'features/compare/compare_screen.dart';
import 'features/recommender/recommender_screen.dart';
import 'features/cart/cart_screen.dart';
import 'shared/providers/store_provider.dart';

void main() {
  runApp(const ProviderScope(child: VoltBookApp()));
}

class VoltBookApp extends ConsumerStatefulWidget {
  const VoltBookApp({super.key});

  @override
  ConsumerState<VoltBookApp> createState() => _VoltBookAppState();
}

class _VoltBookAppState extends ConsumerState<VoltBookApp> {
  int _index = 0;

  static const _screens = [
    CatalogScreen(),
    RecommenderScreen(),
    CompareScreen(),
    CartScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VoltBook',
      theme: VoltBookTheme.light(),
      darkTheme: VoltBookTheme.dark(),
      themeMode: store.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('VoltBook Pro'),
          actions: [
            IconButton(
              icon: Icon(store.darkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => ref.read(storeProvider.notifier).toggleTheme(),
            ),
          ],
        ),
        body: _screens[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.laptop_mac), label: 'Store'),
            NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Advisor'),
            NavigationDestination(icon: Icon(Icons.compare_arrows), label: 'Compare'),
            NavigationDestination(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          ],
        ),
      ),
    );
  }
}
