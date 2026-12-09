import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voltbook_mobile/main.dart';

void main() {
  testWidgets('VoltBookApp renders storefront title', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoltBookApp()));
    expect(find.text('VoltBook PK'), findsOneWidget);
  });
}
