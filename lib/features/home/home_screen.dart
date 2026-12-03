import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/theme_provider.dart';
import '../../games/triqui/ui/triqui_screen.dart';
import 'stats_widget.dart';

// Pantalla de inicio
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Clave para forzar reconstrucción del widget de estadísticas
  Key _statsKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Triqui'),
        centerTitle: true,
        actions: [
          // Botón de cambio de tema
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              themeProvider.toggleTheme();
            },
            tooltip: isDark ? 'Modo Claro' : 'Modo Oscuro',
          ),
        ],
      ),
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A0E27),
                    Color(0xFF1a1a3e),
                  ],
                ),
              )
            : null,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Título del juego con efecto neón si está en modo oscuro
              Text(
                'TRIQUI',
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFF00FFFF) : Colors.blue,
                  shadows: isDark
                      ? const [
                          Shadow(
                            blurRadius: 20,
                            color: Color(0xFF00FFFF),
                          ),
                          Shadow(
                            blurRadius: 40,
                            color: Color(0xFF00FFFF),
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(height: 10),

              // Subtítulo
              Text(
                'El clásico juego de estrategia',
                style: TextStyle(
                  fontSize: 18,
                  color: isDark ? const Color(0xFFFF006E) : Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),

              const SizedBox(height: 60),

              // Botón principal de jugar
              ElevatedButton(
                onPressed: () async {
                  // Navegar y esperar a que regrese
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const TriquiScreen()),
                  );
                  if (!mounted) return;
                  // Cuando regrese, actualizar las estadísticas
                  setState(() {
                    _statsKey = UniqueKey(); // Forzar reconstrucción
                  });
                },
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: isDark ? 0 : 5,
                  backgroundColor:
                      isDark ? const Color(0xFFFF006E) : Colors.blue,
                  shadowColor: isDark ? const Color(0xFFFF006E) : Colors.blue,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.people, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Jugar 2 Personas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 80),

              // Estadísticas con key única para forzar reconstrucción
              StatsWidget(key: _statsKey),
            ],
          ),
        ),
      ),
    );
  }
}
