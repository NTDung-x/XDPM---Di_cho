import 'package:flutter/material.dart';
import 'features/admin/admin_screen.dart';
import 'shared/theme/app_theme.dart';

void main() => runApp(const AdminApp());

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Intelli Homemaker Admin',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    home: const AdminScreen(),
  );
}
