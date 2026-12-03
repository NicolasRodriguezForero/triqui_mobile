import 'package:flutter/material.dart';

import '../../../app/theme/colores.dart';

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
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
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
            onTap: () => onTocar(i),
          ),
      ],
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final color = valor == 'X' ? Paleta.fichaX : Paleta.fichaO;

    return Semantics(
      button: valor.isEmpty,
      label: valor.isEmpty ? 'Casilla vacía' : 'Casilla con $valor',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: ganadora ? color.withValues(alpha: 0.18) : c.superficie,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: ganadora ? color : c.borde,
              width: ganadora ? 2 : 1,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, restricciones) => AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: atenuada ? 0.3 : 1,
              child: Center(
                child: valor.isEmpty
                    ? null
                    : TweenAnimationBuilder<double>(
                        key: ValueKey(valor),
                        tween: Tween(begin: 0.4, end: 1),
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        builder: (context, escala, child) =>
                            Transform.scale(scale: escala, child: child),
                        child: Text(
                          valor,
                          style: TextStyle(
                            fontSize: restricciones.maxWidth * 0.5,
                            fontWeight: FontWeight.w800,
                            color: color,
                            height: 1,
                          ),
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
