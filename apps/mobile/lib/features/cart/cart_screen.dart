import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/api_client.dart';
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

  Future<void> _payWithStripe() async {
    final store = ref.read(storeProvider);
    if (store.cart.isEmpty) return;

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
        final uri = Uri.parse(checkoutUrl);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to instant demo order when API_BASE_URL is not configured
        ref.read(storeProvider.notifier).checkout();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('API_BASE_URL unset — placed demo order locally.'),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Shopping Cart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (store.cart.isEmpty)
          const Text('Cart is empty.')
        else
          ...store.cart.map((line) => Card(
                child: ListTile(
                  title: Text('${line.laptop.brand} ${line.laptop.model}'),
                  subtitle: Text('Qty: ${line.qty} · ${line.variant.ramGb}GB RAM'),
                  trailing: Text('\$${(line.variant.price * line.qty).toStringAsFixed(0)}'),
                ),
              )),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _promoCtrl,
                decoration: const InputDecoration(
                  hintText: 'Promo (VOLT10 / PRO200)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => setState(() {
                _promoMsg = ref.read(storeProvider.notifier).applyPromo(_promoCtrl.text);
              }),
              child: const Text('Apply'),
            ),
          ],
        ),
        if (_promoMsg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_promoMsg)),
        const SizedBox(height: 12),
        Text('Total: \$${store.total.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: store.cart.isEmpty || _busy ? null : _payWithStripe,
          icon: const Icon(Icons.lock),
          label: Text(_busy ? 'Connecting...' : 'Pay with Stripe / Checkout'),
        ),
        if (store.orders.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('Order Tracking', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ...store.orders.map((o) => ListTile(leading: const Icon(Icons.local_shipping), title: Text(o))),
        ],
      ],
    );
  }
}
