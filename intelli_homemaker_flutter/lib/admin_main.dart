import 'package:flutter/material.dart';
import 'client.dart';
import 'features/admin/admin_screen.dart';
import 'screens/sign_in_screen.dart';
import 'shared/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeClient();
  } catch (_) {
    debugPrint('Serverpod client initialization failed.');
  }
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Intelli Homemaker Admin',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    home: isClientReady
        ? const SignInScreen(child: AdminScreen())
        : const AdminScreen(),
  );
}
