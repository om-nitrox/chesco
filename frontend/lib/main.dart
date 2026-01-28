import 'package:flutter/material.dart';
import 'package:frontend/features/onboarding/username_screen.dart';
import 'package:frontend/core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,

      // ✅ REAL APP ENTRY POINT
      home: const UsernameScreen(),
    );
  }
}
