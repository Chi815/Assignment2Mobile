import 'package:flutter_test/flutter_test.dart';

import 'package:doughmate/main.dart';

void main() {
  testWidgets('DoughMate app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DoughMateApp());

    // Verify that the splash screen shows the app name.
    expect(find.text('DoughMate'), findsOneWidget);

    // Advance the pending splash-screen timer so it completes before dispose.
    await tester.pump(const Duration(seconds: 2));
  });
}
