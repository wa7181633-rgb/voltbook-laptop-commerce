import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/providers/store_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _promoCtrl = TextEditingController();
  String _promoMsg = '';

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
        FilledButton(
          onPressed: store.cart.isEmpty ? null : () => ref.read(storeProvider.notifier).checkout(),
          child: const Text('Checkout & Place Order'),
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
