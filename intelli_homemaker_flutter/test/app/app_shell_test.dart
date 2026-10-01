import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_shell.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';

void main() {
  testWidgets(
    'AppShell renders with theme and switches between Fridge and Reminders',
    (tester) async {
      final repository = MockFridgeRepository();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AppShell(repository: repository),
        ),
      );

      // Initial destination is Fridge
      expect(find.text('Tủ lạnh'), findsWidgets);
      expect(find.text('Nhắc nhở'), findsWidgets);

      // Switch to Reminders tab
      await tester.tap(find.byIcon(Icons.notifications_none_outlined));
      await tester.pumpAndSettle();

      // Verify Reminders destination is displayed
      expect(find.byIcon(Icons.notifications), findsOneWidget);
    },
  );
}
