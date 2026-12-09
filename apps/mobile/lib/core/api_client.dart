// apps/mobile/lib/core/api_client.dart
// Production Dio client with timeouts, API_BASE_URL dart-define, and offline fallback.

import 'package:dio/dio.dart';
import '../shared/models/laptop_model.dart';

class VoltBookApiClient {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  final Dio _dio;

  VoltBookApiClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  bool get isConfigured => baseUrl.isNotEmpty;

  Future<List<LaptopItem>> fetchCatalog() async {
    if (!isConfigured) return kInitialLaptops;
    try {
      final res = await _dio.get<Map<String, dynamic>>('/api/laptops');
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      if (raw.isEmpty) return kInitialLaptops;
      return raw
          .map((e) => LaptopItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return kInitialLaptops;
    }
  }

  Future<String?> createStripeCheckoutUrl({
    required String orderId,
    required List<Map<String, dynamic>> items,
    double discountUsd = 0,
  }) async {
    if (!isConfigured) return null;
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/payments/checkout-session',
      data: {
        'orderId': orderId,
        'items': items,
        'discountUsd': discountUsd,
      },
    );
    final data = res.data?['data'] as Map<String, dynamic>?;
    return data?['checkoutUrl'] as String?;
  }
}
