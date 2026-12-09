import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/laptop_model.dart';

const double kUsdToPkr = 278.5;

class CartLine {
  final LaptopItem laptop;
  final LaptopVariant variant;
  final int qty;

  const CartLine({required this.laptop, required this.variant, required this.qty});

  CartLine copyWith({int? qty}) =>
      CartLine(laptop: laptop, variant: variant, qty: qty ?? this.qty);
}

class StoreState {
  final bool darkMode;
  final bool usePkr;
  final bool isUrdu;
  final String paymentMethod; // jazzcash | easypaisa | raast | cod | stripe
  final List<CartLine> cart;
  final List<String> compareIds;
  final String promoCode;
  final List<String> orders;

  const StoreState({
    this.darkMode = true,
    this.usePkr = true,
    this.isUrdu = false,
    this.paymentMethod = 'jazzcash',
    this.cart = const [],
    this.compareIds = const ['lap-g16', 'lap-mbp14'],
    this.promoCode = '',
    this.orders = const [],
  });

  double get subtotal =>
      cart.fold(0, (sum, item) => sum + item.variant.price * item.qty);

  double get discount {
    if (promoCode == 'VOLT10' && subtotal >= 500) return subtotal * 0.10;
    if (promoCode == 'PRO200' && subtotal >= 1500) return 200;
    return 0;
  }

  double get total => (subtotal - discount).clamp(0, double.infinity);

  String formatPrice(double usd) => usePkr
      ? 'Rs. ${(usd * kUsdToPkr).round()}'
      : '\$${usd.toStringAsFixed(0)}';

  StoreState copyWith({
    bool? darkMode,
    bool? usePkr,
    bool? isUrdu,
    String? paymentMethod,
    List<CartLine>? cart,
    List<String>? compareIds,
    String? promoCode,
    List<String>? orders,
  }) =>
      StoreState(
        darkMode: darkMode ?? this.darkMode,
        usePkr: usePkr ?? this.usePkr,
        isUrdu: isUrdu ?? this.isUrdu,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        cart: cart ?? this.cart,
        compareIds: compareIds ?? this.compareIds,
        promoCode: promoCode ?? this.promoCode,
        orders: orders ?? this.orders,
      );
}

class StoreNotifier extends StateNotifier<StoreState> {
  StoreNotifier() : super(const StoreState());

  void toggleTheme() => state = state.copyWith(darkMode: !state.darkMode);
  void toggleCurrency() => state = state.copyWith(usePkr: !state.usePkr);
  void toggleUrdu() => state = state.copyWith(isUrdu: !state.isUrdu);
  void setPaymentMethod(String method) => state = state.copyWith(paymentMethod: method);

  void addToCart(LaptopItem laptop, LaptopVariant variant) {
    final idx = state.cart.indexWhere((c) => c.variant.id == variant.id);
    if (idx >= 0) {
      final updated = [...state.cart];
      updated[idx] = updated[idx].copyWith(qty: updated[idx].qty + 1);
      state = state.copyWith(cart: updated);
    } else {
      state = state.copyWith(
        cart: [...state.cart, CartLine(laptop: laptop, variant: variant, qty: 1)],
      );
    }
  }

  void toggleCompare(String laptopId) {
    if (state.compareIds.contains(laptopId)) {
      state = state.copyWith(
        compareIds: state.compareIds.where((id) => id != laptopId).toList(),
      );
    } else if (state.compareIds.length < 4) {
      state = state.copyWith(compareIds: [...state.compareIds, laptopId]);
    }
  }

  String applyPromo(String raw) {
    final code = raw.trim().toUpperCase();
    if (code == 'VOLT10' && state.subtotal >= 500) {
      state = state.copyWith(promoCode: code);
      return 'VOLT10 applied (10% off)';
    }
    if (code == 'PRO200' && state.subtotal >= 1500) {
      state = state.copyWith(promoCode: code);
      return 'PRO200 applied (\$200 off)';
    }
    return 'Use VOLT10 (min \$500) or PRO200 (min \$1500)';
  }

  void checkout() {
    if (state.cart.isEmpty) return;
    final id = 'VB-${DateTime.now().millisecondsSinceEpoch % 900000 + 100000}';
    final status = state.paymentMethod == 'cod' ? 'PLACED' : 'PAID';
    state = state.copyWith(
      orders: [
        '$id · ${state.formatPrice(state.total)} · ${state.paymentMethod.toUpperCase()} ($status)',
        ...state.orders,
      ],
      cart: const [],
      promoCode: '',
    );
  }
}

final storeProvider = StateNotifierProvider<StoreNotifier, StoreState>(
  (ref) => StoreNotifier(),
);
