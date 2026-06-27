import 'package:flutter/material.dart';
import 'calculator_screen.dart';

void main() {
  runApp(const CasioApp());
}

class CasioApp extends StatelessWidget {
  const CasioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Casio Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CalculatorScreen(),
    );
  }
}