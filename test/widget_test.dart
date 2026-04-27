import 'package:flutter_test/flutter_test.dart';
import 'package:water_management_system/main.dart';

void main() {
  testWidgets('App basic initialization check', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SmartWaterApp());

    // Expect Splash Screen to be building.
    expect(find.text('Smart Water Management'), findsOneWidget);
  });
}
