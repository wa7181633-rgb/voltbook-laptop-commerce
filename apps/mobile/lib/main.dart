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
          extendBody: true,
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: VoltBookTheme.brandGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.laptop_mac, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  store.isUrdu ? 'وولٹ بک پرو' : 'VoltBook PK',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: notifier.toggleCurrency,
                child: Text(
                  store.usePkr ? 'PKR' : 'USD',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: notifier.toggleUrdu,
                child: Text(
                  store.isUrdu ? 'EN' : 'اردو',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                icon: Icon(store.darkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                onPressed: notifier.toggleTheme,
              ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: _screens[_index],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Container(
              height: 66,
              decoration: BoxDecoration(
                color: store.darkMode
                    ? const Color(0xEE101727)
                    : Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: store.darkMode ? VoltBookTheme.darkBorder : const Color(0xFFE2E8F0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.storefront_rounded,
                    label: store.isUrdu ? 'اسٹور' : 'Store',
                    active: _index == 0,
                    onTap: () => setState(() => _index = 0),
                  ),
                  _NavItem(
                    icon: Icons.auto_awesome_rounded,
                    label: store.isUrdu ? 'ایڈوائزر' : 'AI',
                    active: _index == 1,
                    onTap: () => setState(() => _index = 1),
                  ),
                  _NavItem(
                    icon: Icons.compare_arrows_rounded,
                    label: store.isUrdu ? 'موازنہ' : 'Compare',
                    active: _index == 2,
                    badge: store.compareIds.length,
                    onTap: () => setState(() => _index = 2),
                  ),
                  _NavItem(
                    icon: Icons.shopping_bag_rounded,
                    label: store.isUrdu ? 'کارٹ' : 'Cart',
                    active: _index == 3,
                    badge: store.cartCount,
                    onTap: () => setState(() => _index = 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(horizontal: active ? 16 : 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: active ? VoltBookTheme.brandGradient : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: active ? Colors.white : Colors.grey,
                ),
                if (badge > 0)
                  Positioned(
                    right: -7,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: VoltBookTheme.emerald,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
              ],
            ),
            if (active) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                    color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
