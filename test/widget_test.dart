import 'package:flutter_test/flutter_test.dart';
import 'package:tradingapp/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app title is present
    expect(find.text('PSX QuantAnalyst Pro'), findsOneWidget);
  });
}
