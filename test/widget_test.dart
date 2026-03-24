import 'package:calmia_app/app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('app renders home shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalmiaApp()));

    expect(find.text('Calmia'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });
}
