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
    required this.color,
    required this.colorTexto,
    this.pantalla,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final IconData icono;
  final Color color;
  final Color colorTexto;
  final WidgetBuilder? pantalla;

  bool get disponible => pantalla != null;
}

final List<JuegoDefinicion> juegos = [
  JuegoDefinicion(
    id: 'triqui',
    nombre: 'Triqui',
    descripcion: '1 vs 1 o contra la IA',
    icono: Icons.grid_3x3_rounded,
    color: Paleta.coral,
    colorTexto: Paleta.sobreCoral,
    pantalla: (_) => const TriquiScreen(),
  ),
  const JuegoDefinicion(
    id: 'fusion',
    nombre: 'Fusión',
    descripcion: 'Une fichas iguales',
    icono: Icons.join_inner_rounded,
    color: Paleta.turquesa,
    colorTexto: Paleta.sobreTurquesa,
  ),
  const JuegoDefinicion(
    id: 'torre',
    nombre: 'Torre',
    descripcion: 'Apila sin fallar',
    icono: Icons.layers_rounded,
    color: Paleta.ambar,
    colorTexto: Paleta.sobreAmbar,
  ),
  const JuegoDefinicion(
    id: 'memoria',
    nombre: 'Memoria',
    descripcion: 'Encuentra las parejas',
    icono: Icons.style_rounded,
    color: Paleta.violeta,
    colorTexto: Paleta.sobreVioleta,
  ),
];
