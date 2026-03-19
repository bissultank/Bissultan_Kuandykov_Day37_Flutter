// lib/main.dart

import 'package:flutter/material.dart';
import 'di/service_locator.dart';
import 'features/home/home_screen.dart';

void main() {
  // Регистрируем зависимости в composition root
  setupDependencies(isOnline: true);

  runApp(const PatternsApp());
}

class PatternsApp extends StatelessWidget {
  const PatternsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Patterns Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const HomeScreen(),
    );
  }
}
