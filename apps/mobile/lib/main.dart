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
    final notifier = ref.read(storeProvider.notifier);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VoltBook PK',
      theme: VoltBookTheme.light(),
      darkTheme: VoltBookTheme.dark(),
      themeMode: store.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: Directionality(
        textDirection: store.isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(
            title: Text(store.isUrdu ? 'وولٹ بک پرو' : 'VoltBook PK'),
            actions: [
              TextButton(
                onPressed: notifier.toggleCurrency,
                child: Text(store.usePkr ? 'PKR' : 'USD'),
              ),
              TextButton(
                onPressed: notifier.toggleUrdu,
                child: Text(store.isUrdu ? 'EN' : 'اردو'),
              ),
              IconButton(
                icon: Icon(store.darkMode ? Icons.light_mode : Icons.dark_mode),
                onPressed: notifier.toggleTheme,
              ),
            ],
          ),
          body: _screens[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.laptop_mac),
                label: store.isUrdu ? 'اسٹور' : 'Store',
              ),
              NavigationDestination(
                icon: const Icon(Icons.auto_awesome),
                label: store.isUrdu ? 'ایڈوائزر' : 'Advisor',
              ),
              NavigationDestination(
                icon: const Icon(Icons.compare_arrows),
                label: store.isUrdu ? 'موازنہ' : 'Compare',
              ),
              NavigationDestination(
                icon: const Icon(Icons.shopping_cart),
                label: store.isUrdu ? 'کارٹ' : 'Cart',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
