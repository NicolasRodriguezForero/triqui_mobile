import 'package:flutter/material.dart';

import '../../../app/theme/colores.dart';
import '../../../app/theme/tema_app.dart';
import '../../../shared/widgets/pieza_3d.dart';

// Tablero 3x3 de Triqui con animación al colocar fichas y al ganar
class TableroTriqui extends StatelessWidget {
  const TableroTriqui({
    super.key,
    required this.tablero,
    required this.combinacionGanadora,
    required this.terminada,
    required this.onTocar,
  });

  final List<String> tablero;
  final List<int>? combinacionGanadora;
  final bool terminada;
  final ValueChanged<int> onTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    // El tablero es una bandeja hundida y cada casilla una pieza 3D
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.sombraSuperficie,
        borderRadius: BorderRadius.circular(28),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < 9; i++)
            _Casilla(
              valor: tablero[i],
              ganadora: combinacionGanadora?.contains(i) ?? false,
              // Al terminar, las fichas que no forman la línea se atenúan
              atenuada: terminada &&
                  combinacionGanadora != null &&
                  !combinacionGanadora!.contains(i),
              // Solo las casillas libres se pueden tocar (y se hunden)
              onTap: tablero[i].isEmpty && !terminada ? () => onTocar(i) : null,
            ),
        ],
      ),
    );
  }
}

class _Casilla extends StatelessWidget {
  const _Casilla({
    required this.valor,
    required this.ganadora,
    required this.atenuada,
    required this.onTap,
  });

  final String valor;
  final bool ganadora;
  final bool atenuada;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final ficha = valor == 'X' ? Paleta.fichaX : Paleta.fichaO;
    // La casilla ganadora se pinta del color de la ficha, con la letra encima
    final tono = ganadora ? ficha : c.neutro;
    final colorLetra = ganadora ? ficha.sobre : ficha.color;

    return Semantics(
      label: valor.isEmpty ? 'Casilla vacía' : 'Casilla con $valor',
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: atenuada ? 0.35 : 1,
        child: Pieza3D(
          tono: tono,
          radio: 18,
          profundidad: 6,
          onTap: onTap,
          // La pantalla ya vibra al jugar
          vibrar: false,
          child: LayoutBuilder(
            builder: (context, restricciones) => Center(
              child: valor.isEmpty
                  ? null
                  : TweenAnimationBuilder<double>(
                      key: ValueKey(valor),
                      tween: Tween(begin: 0.3, end: 1),
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.elasticOut,
                      builder: (context, escala, child) =>
                          Transform.scale(scale: escala, child: child),
                      child: Text(
                        valor,
                        style: TextStyle(
                          fontFamily: fuenteTitulos,
                          fontSize: restricciones.maxHeight * 0.62,
                          fontWeight: FontWeight.w700,
                          color: colorLetra,
                          height: 1,
                          shadows: [
                            Shadow(
                              color:
                                  ganadora ? ficha.sombra : c.sombraSuperficie,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
