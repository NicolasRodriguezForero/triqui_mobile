import 'package:flutter/material.dart';

import '../app/theme/colores.dart';
import 'triqui/ui/triqui_screen.dart';

// Catálogo de juegos. Para agregar uno: crear su carpeta en games/ y
// añadir su definición aquí. Sin pantalla, se muestra como "Pronto".
class JuegoDefinicion {
  const JuegoDefinicion({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.icono,
    required this.tono,
    this.pantalla,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final IconData icono;
  // Color del juego, con su sombra 3D y el color del texto encima
  final Tono tono;
  final WidgetBuilder? pantalla;

  bool get disponible => pantalla != null;
}

final List<JuegoDefinicion> juegos = [
  JuegoDefinicion(
    id: 'triqui',
    nombre: 'Triqui',
    descripcion: '1 vs 1 o contra la IA',
    icono: Icons.grid_3x3_rounded,
    tono: Paleta.coral,
    pantalla: (_) => const TriquiScreen(),
  ),
  const JuegoDefinicion(
    id: 'fusion',
    nombre: 'Fusión',
    descripcion: 'Une fichas iguales',
    icono: Icons.join_inner_rounded,
    tono: Paleta.turquesa,
  ),
  const JuegoDefinicion(
    id: 'torre',
    nombre: 'Torre',
    descripcion: 'Apila sin fallar',
    icono: Icons.layers_rounded,
    tono: Paleta.ambar,
  ),
  const JuegoDefinicion(
    id: 'memoria',
    nombre: 'Memoria',
    descripcion: 'Encuentra las parejas',
    icono: Icons.style_rounded,
    tono: Paleta.violeta,
  ),
];
