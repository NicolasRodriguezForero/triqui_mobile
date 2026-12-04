import 'package:flutter/material.dart';

import '../../core/ads/intersticial.dart';
import '../../core/progreso/jugador.dart';
import '../../core/progreso/perfil.dart';
import '../../core/progreso/progreso_diario.dart';
import '../../core/progreso/progreso_jugador.dart';
import '../../core/storage/game_stats.dart';
import '../../app/theme/colores.dart';
import '../../games/registro.dart';
import '../../shared/widgets/fondo_juguete.dart';
import '../ajustes/ajustes_tab.dart';
import '../estadisticas/estadisticas_tab.dart';
import '../perfil/hoja_perfil.dart';
import 'hoja_premio.dart';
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
  EstadoJugador _jugador = const EstadoJugador();
  Perfil _perfil = const Perfil();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final progreso = await ProgresoDiario.cargar();
    final estadisticas = await GameStats.cargar();
    final jugador = await ProgresoJugador.cargar();
    final perfil = await ProgresoJugador.cargarPerfil();
    if (!mounted) return;
    setState(() {
      _progreso = progreso;
      _estadisticas = estadisticas;
      _jugador = jugador;
      _perfil = perfil;
    });
  }

  Future<void> _editarPerfil() async {
    final nuevo = await mostrarHojaPerfil(context, _perfil);
    if (nuevo == null || !mounted) return;
    await ProgresoJugador.guardarPerfil(nuevo);
    if (mounted) setState(() => _perfil = nuevo);
  }

  Future<void> _abrirPremio() async {
    await mostrarHojaPremio(
      context,
      jugador: _jugador,
      onReclamar: () async {
        final resultado = await ProgresoJugador.reclamarPremio();
        if (mounted) setState(() => _jugador = resultado.$1);
        return resultado;
      },
    );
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
    // Volver de un juego ("Otro juego" o la flecha atrás) es un descanso
    await Intersticial.descanso();
    // Al volver, refrescar racha, reto, nivel y estadísticas
    await _cargarDatos();
  }

  Future<void> _confirmarReinicio() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar estadísticas?'),
        content: const Text(
            'Se borran las victorias, derrotas y empates de Triqui. Tu nivel y tus monedas se conservan. No se puede deshacer.'),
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
      InicioTab(
        progreso: _progreso,
        jugador: _jugador,
        perfil: _perfil,
        onAbrirJuego: _abrirJuego,
        onEditarPerfil: _editarPerfil,
        onAbrirPremio: _abrirPremio,
      ),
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
