import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';

// Logo de texto de Focuzzle: letras redondeadas con volumen 3D.
// La "o" va en ámbar como guiño a las fichas de los juegos.
class LogoFocuzzle extends StatelessWidget {
  const LogoFocuzzle({super.key, this.tamano = 34});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final profundidad = tamano * 0.09;

    TextStyle estilo(Color color) => TextStyle(
          fontFamily: fuenteTitulos,
          fontSize: tamano,
          fontWeight: FontWeight.w700,
          height: 1.1,
          letterSpacing: -0.3,
          color: color,
          shadows: [
            Shadow(
                color: Paleta.violeta.sombra, offset: Offset(0, profundidad)),
          ],
        );

    return Semantics(
      label: 'Focuzzle',
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            style: estilo(c.texto),
            children: [
              const TextSpan(text: 'F'),
              TextSpan(text: 'o', style: estilo(Paleta.ambar.color)),
              const TextSpan(text: 'cuzzle'),
            ],
          ),
        ),
      ),
    );
  }
}
