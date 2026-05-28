import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeMenuScreen extends StatelessWidget {
  const HomeMenuScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: AppTheme.cafeFondo, appBar: AppBar(title: const Text('☕ Menú')), body: const Center(child: Text('Menú de Cafetería 🚧')));
  }
}