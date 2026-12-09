import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../shared/providers/store_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _promoCtrl = TextEditingController();
  final _api = VoltBookApiClient();
  String _promoMsg = '';
  bool _busy = false;

  static const _methods = [
    ('jazzcash', 'JazzCash', 'Wallet / MPIN', Color(0xFFDC2626), Icons.account_balance_wallet),
    ('easypaisa', 'EasyPaisa', 'Account / OTC', Color(0xFF16A34A), Icons.phone_android),
    ('raast', 'Raast / Bank IBAN', '0% Instant Fee', Color(0xFF0D9488), Icons.account_balance),
    ('cod', 'Cash on Delivery', 'FBR Cap Rs. 200k', Color(0xFFD97706), Icons.local_shipping),
    ('stripe', 'Visa / Mastercard', 'Stripe Card', Color(0xFF6366F1), Icons.credit_card),
  ];

  Future<void> _checkout() async {
    final store = ref.read(storeProvider);
    if (store.cart.isEmpty) return;

    if (store.paymentMethod == 'stripe') {
      setState(() => _busy = true);
      try {
        final orderId = 'VB-${DateTime.now().millisecondsSinceEpoch % 900000 + 100000}';
        final checkoutUrl = await _api.createStripeCheckoutUrl(
          orderId: orderId,
          discountUsd: store.discount,
          items: store.cart
              .map((line) => {
                    'name': '${line.laptop.brand} ${line.laptop.model}',
                    'sku': line.variant.sku,
                    'unitPriceUsd': line.variant.price,
                    'qty': line.qty,
                  })
              .toList(),
        );
        if (checkoutUrl != null) {
          await Clipboard.setData(ClipboardData(text: checkoutUrl));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Stripe Checkout URL copied to clipboard!')),
            );
          }
          return;
        }
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    final order = ref.read(storeProvider.notifier).checkout();
    if (order != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Order ${order.id} placed via ${order.paymentMethod}!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final totalPkr = (store.total * kUsdToPkr).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        Text(
          store.isUrdu ? 'آپ کی کارٹ' : 'Shopping Cart (${store.cartCount})',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        if (store.cart.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 42, color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 8),
                  const Text('Your cart is empty — explore flagship laptops in Store.'),
                ],
              ),
            ),
          )
        else
          ...store.cart.map((line) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          line.laptop.imageUrl,
                          width: 60,
                          height: 46,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.laptop_mac),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${line.laptop.brand} ${line.laptop.model}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                            Text('${line.variant.ramGb}GB · ${line.variant.gpu}',
                                style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Text(store.formatPrice(line.variant.price * line.qty),
                                style: const TextStyle(
                                    color: VoltBookTheme.cyan, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () =>
                                ref.read(storeProvider.notifier).updateQty(line.variant.id, -1),
                            icon: const Icon(Icons.remove_circle_outline, size: 20),
                          ),
                          Text('${line.qty}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: () =>
                                ref.read(storeProvider.notifier).updateQty(line.variant.id, 1),
                            icon: const Icon(Icons.add_circle_outline, size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
        const SizedBox(height: 16),
        Text(
          store.isUrdu ? 'ادائیگی کا طریقہ (پاکستان)' : 'Pakistan Payment Method',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ..._methods.map((m) {
          final selected = store.paymentMethod == m.$1;
          return GestureDetector(
            onTap: () => ref.read(storeProvider.notifier).setPaymentMethod(m.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: selected ? m.$4.withOpacity(0.14) : Theme.of(context).cardTheme.color,
                border: Border.all(
                  color: selected ? m.$4 : VoltBookTheme.darkBorder,
                  width: selected ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(m.$5, color: m.$4, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(m.$2,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: m.$4.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(m.$3,
                        style: TextStyle(color: m.$4, fontSize: 10.5, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          );
        }),
        if (store.paymentMethod == 'cod' && totalPkr > 200000)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: VoltBookTheme.amber.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: VoltBookTheme.amber.withOpacity(0.4)),
            ),
            child: const Text(
              'FBR Cash Cap: Rs. 200,000 se zyada COD par digital advance deposit laazmi hai.',
              style: TextStyle(fontSize: 12, color: VoltBookTheme.amber),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _promoCtrl,
                decoration: InputDecoration(
                  hintText: 'Promo (VOLT10 / PRO200)',
                  filled: true,
                  fillColor: Theme.of(context).cardTheme.color,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => setState(() {
                _promoMsg = ref.read(storeProvider.notifier).applyPromo(_promoCtrl.text);
              }),
              child: const Text('Apply'),
            ),
          ],
        ),
        if (_promoMsg.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_promoMsg,
                style: const TextStyle(color: VoltBookTheme.emerald, fontSize: 12)),
          ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(store.formatPrice(store.total),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: store.cart.isEmpty || _busy ? null : _checkout,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            height: 52,
            decoration: BoxDecoration(
              gradient: store.cart.isEmpty ? null : VoltBookTheme.brandGradient,
              color: store.cart.isEmpty ? Colors.grey.withOpacity(0.25) : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                _busy
                    ? 'Processing...'
                    : 'Checkout (${store.paymentMethod.toUpperCase()})',
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
        if (store.orders.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('Order Tracking Timeline',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ...store.orders.map((o) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${o.id} · ${o.paymentMethod}',
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(o.totalFormatted,
                              style: const TextStyle(
                                  color: VoltBookTheme.emerald, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      if (o.raastRef != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Raast Ref: ${o.raastRef}',
                              style: const TextStyle(fontSize: 11, color: VoltBookTheme.cyan)),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: ['PLACED', 'PAID', 'PACKED', 'SHIPPED', 'DELIVERED']
                            .asMap()
                            .entries
                            .map((e) {
                          final active =
                              e.key <= (o.status == 'PAID' ? 1 : 0);
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              decoration: BoxDecoration(
                                color: active
                                    ? VoltBookTheme.emerald.withOpacity(0.2)
                                    : VoltBookTheme.darkBorder,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                e.value,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: active ? VoltBookTheme.emerald : Colors.grey,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }
}
