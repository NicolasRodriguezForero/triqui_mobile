import 'package:flutter/material.dart';

import '../../core/progreso/progreso_diario.dart';
import '../../core/storage/game_stats.dart';
import '../../app/theme/colores.dart';
import '../../games/registro.dart';
import '../../shared/widgets/fondo_juguete.dart';
import '../ajustes/ajustes_tab.dart';
import '../estadisticas/estadisticas_tab.dart';
import 'inicio_tab.dart';

// Pantalla principal con navegación inferior: inicio, estadísticas y ajustes
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _pestana = 0;
  EstadoProgreso _progreso = const EstadoProgreso();
  EstadisticasTriqui _estadisticas = const EstadisticasTriqui();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final progreso = await ProgresoDiario.cargar();
    final estadisticas = await GameStats.cargar();
    if (!mounted) return;
    setState(() {
      _progreso = progreso;
      _estadisticas = estadisticas;
    });
  }

  Future<void> _abrirJuego(JuegoDefinicion juego) async {
    final pantalla = juego.pantalla;
    if (pantalla == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${juego.nombre} llega muy pronto')),
        );
      return;
    }
    await Navigator.push(context, MaterialPageRoute(builder: pantalla));
    // Al volver, refrescar racha, reto y estadísticas
    await _cargarDatos();
  }

  Future<void> _confirmarReinicio() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar estadísticas?'),
        content: const Text(
            'Se borran las victorias, derrotas y empates de Triqui. No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Paleta.coral.color),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    await GameStats.resetStats();
    await _cargarDatos();
  }

  @override
  Widget build(BuildContext context) {
    final pestanas = [
      InicioTab(progreso: _progreso, onAbrirJuego: _abrirJuego),
      EstadisticasTab(
        estadisticas: _estadisticas,
        racha: _progreso.rachaVigente(DateTime.now()),
        onReiniciar: _confirmarReinicio,
      ),
      const AjustesTab(),
    ];

    return Scaffold(
      body: FondoJuguete(
        child: SafeArea(
          child: IndexedStack(index: _pestana, children: pestanas),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Estadísticas',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
