import 'package:flutter/material.dart';
import 'app/app_shell.dart';
import 'app/app_theme.dart';
import 'client.dart';
import 'features/fridge/data/mock_fridge_repository.dart';
import 'screens/sign_in_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Intelli Homemaker',
      theme: AppTheme.lightTheme,
      home: SignInScreen(
        child: AppShell(
          repository: MockFridgeRepository(),
        ),
      ),
    );
  }
}
