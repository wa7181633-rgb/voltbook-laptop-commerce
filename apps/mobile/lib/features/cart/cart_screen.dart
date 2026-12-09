import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  static const _methods = [
    ('jazzcash', 'JazzCash (Wallet / MPIN)'),
    ('easypaisa', 'EasyPaisa (Account / OTC)'),
    ('raast', 'Raast / Bank IBAN (0% Fee)'),
    ('cod', 'Cash on Delivery (FBR Cap Rs. 200k)'),
    ('stripe', 'Visa / Mastercard (Stripe)'),
  ];

  Future<void> _checkout() async {
    final store = ref.read(storeProvider);
    if (store.cart.isEmpty) return;

    if (store.paymentMethod != 'stripe') {
      ref.read(storeProvider.notifier).checkout();
      return;
    }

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
      } else {
        ref.read(storeProvider.notifier).checkout();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final totalPkr = (store.total * kUsdToPkr).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          store.isUrdu ? 'آپ کی کارٹ' : 'Shopping Cart',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (store.cart.isEmpty)
          const Text('Cart is empty.')
        else
          ...store.cart.map((line) => Card(
                child: ListTile(
                  title: Text('${line.laptop.brand} ${line.laptop.model}'),
                  subtitle: Text('Qty: ${line.qty} · ${line.variant.ramGb}GB RAM'),
                  trailing: Text(store.formatPrice(line.variant.price * line.qty)),
                ),
              )),
        const SizedBox(height: 12),
        Text(
          store.isUrdu ? 'ادائیگی کا طریقہ' : 'Pakistan Payment Method',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        ..._methods.map((m) => RadioListTile<String>(
              dense: true,
              value: m.$1,
              groupValue: store.paymentMethod,
              title: Text(m.$2, style: const TextStyle(fontSize: 13)),
              onChanged: (v) {
                if (v != null) ref.read(storeProvider.notifier).setPaymentMethod(v);
              },
            )),
        if (store.paymentMethod == 'cod' && totalPkr > 200000)
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'FBR Cash Cap: Rs. 200,000 se zyada COD par digital advance deposit laazmi hai.',
              style: TextStyle(fontSize: 12, color: Colors.amber),
            ),
          ),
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
        Text('Total: ${store.formatPrice(store.total)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: store.cart.isEmpty || _busy ? null : _checkout,
          icon: const Icon(Icons.lock),
          label: Text(_busy
              ? 'Processing...'
              : 'Checkout (${store.paymentMethod.toUpperCase()})'),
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
