import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:doughmate/core/providers/auth_provider.dart';
import 'package:doughmate/main.dart';

void main() {
  testWidgets('DoughMate app smoke test', (WidgetTester tester) async {
    // Build our app with the AuthProvider wrapper and trigger a frame.
    // Firebase is not initialized in unit tests; AuthProvider will
    // gracefully handle the missing Firebase app (user will be null).
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const DoughMateApp(),
      ),
    );

    // Verify that the splash screen shows the app name.
    expect(find.text('DoughMate'), findsOneWidget);

    // Advance the pending splash-screen timer so it completes before dispose.
    await tester.pump(const Duration(seconds: 2));
  });
}
