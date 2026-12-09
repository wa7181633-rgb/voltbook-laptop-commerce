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

class OrderRecord {
  final String id;
  final String totalFormatted;
  final String paymentMethod;
  final String status; // PLACED | PAID | PACKED | SHIPPED | DELIVERED
  final String? raastRef;
  final int itemCount;

  const OrderRecord({
    required this.id,
    required this.totalFormatted,
    required this.paymentMethod,
    required this.status,
    required this.itemCount,
    this.raastRef,
  });
}

class StoreState {
  final bool darkMode;
  final bool usePkr;
  final bool isUrdu;
  final String paymentMethod;
  final List<CartLine> cart;
  final Set<String> wishlist;
  final List<String> compareIds;
  final String promoCode;
  final List<OrderRecord> orders;

  const StoreState({
    this.darkMode = true,
    this.usePkr = true,
    this.isUrdu = false,
    this.paymentMethod = 'jazzcash',
    this.cart = const [],
    this.wishlist = const {},
    this.compareIds = const ['lap-g16', 'lap-mbp14'],
    this.promoCode = '',
    this.orders = const [],
  });

  int get cartCount => cart.fold(0, (sum, item) => sum + item.qty);

  double get subtotal =>
      cart.fold(0, (sum, item) => sum + item.variant.price * item.qty);

  double get discount {
    if (promoCode == 'VOLT10' && subtotal >= 500) return subtotal * 0.10;
    if (promoCode == 'PRO200' && subtotal >= 1500) return 200;
    return 0;
  }

  double get total => (subtotal - discount).clamp(0, double.infinity);

  String formatPrice(double usd) {
    if (!usePkr) return '\$${usd.toStringAsFixed(0)}';
    final pkr = (usd * kUsdToPkr).round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < pkr.length; i++) {
      final remaining = pkr.length - i;
      buf.write(pkr[i]);
      if (remaining > 1 && remaining % 3 == 1) buf.write(',');
    }
    return 'Rs. $buf';
  }

  StoreState copyWith({
    bool? darkMode,
    bool? usePkr,
    bool? isUrdu,
    String? paymentMethod,
    List<CartLine>? cart,
    Set<String>? wishlist,
    List<String>? compareIds,
    String? promoCode,
    List<OrderRecord>? orders,
  }) =>
      StoreState(
        darkMode: darkMode ?? this.darkMode,
        usePkr: usePkr ?? this.usePkr,
        isUrdu: isUrdu ?? this.isUrdu,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        cart: cart ?? this.cart,
        wishlist: wishlist ?? this.wishlist,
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

  void toggleWishlist(String laptopId) {
    final next = Set<String>.from(state.wishlist);
    if (!next.add(laptopId)) next.remove(laptopId);
    state = state.copyWith(wishlist: next);
  }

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

  void updateQty(String variantId, int delta) {
    final updated = state.cart
        .map((c) => c.variant.id == variantId ? c.copyWith(qty: c.qty + delta) : c)
        .where((c) => c.qty > 0)
        .toList();
    state = state.copyWith(cart: updated);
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
      return 'VOLT10 applied — 10% OFF!';
    }
    if (code == 'PRO200' && state.subtotal >= 1500) {
      state = state.copyWith(promoCode: code);
      return 'PRO200 applied — \$200 OFF!';
    }
    return 'Try VOLT10 (min \$500) or PRO200 (min \$1,500)';
  }

  OrderRecord? checkout() {
    if (state.cart.isEmpty) return null;
    final id = 'VB-${DateTime.now().millisecondsSinceEpoch % 900000 + 100000}';
    final record = OrderRecord(
      id: id,
      totalFormatted: state.formatPrice(state.total),
      paymentMethod: state.paymentMethod.toUpperCase(),
      status: state.paymentMethod == 'cod' ? 'PLACED' : 'PAID',
      itemCount: state.cartCount,
      raastRef: state.paymentMethod == 'raast'
          ? 'LPT-${id.replaceAll('-', '')}-PK'
          : null,
    );
    state = state.copyWith(
      orders: [record, ...state.orders],
      cart: const [],
      promoCode: '',
    );
    return record;
  }
}

final storeProvider = StateNotifierProvider<StoreNotifier, StoreState>(
  (ref) => StoreNotifier(),
);
