import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';
import 'theme/tema_app.dart';

// Widget raíz de la aplicación
class FocuzzleApp extends StatelessWidget {
  const FocuzzleApp({super.key});

  static final _tema = construirTema();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Focuzzle',
      theme: _tema,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
