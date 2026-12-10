import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voltbook_2026/main.dart';

void main() {
  testWidgets('VoltBook app launches with primary navigation', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoltBookApp()));
    await tester.pumpAndSettle();
    expect(find.text('VOLTBOOK'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('AI Advisor'), findsOneWidget);
  });
}
