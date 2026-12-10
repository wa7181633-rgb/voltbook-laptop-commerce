import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartController extends StateNotifier<Map<String, int>> {
  CartController() : super(const {});
  void add(String id) => state = {...state, id: (state[id] ?? 0) + 1};
  void decrement(String id) {
    final next = {...state};
    final qty = (next[id] ?? 0) - 1;
    if (qty <= 0) { next.remove(id); } else { next[id] = qty; }
    state = next;
  }
  void clear() => state = const {};
}
final cartProvider = StateNotifierProvider<CartController, Map<String, int>>((ref) => CartController());
final compareProvider = StateProvider<List<String>>((ref) => ['rog-g16', 'mac-pro']);
