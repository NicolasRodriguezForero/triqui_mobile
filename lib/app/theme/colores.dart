import 'package:flutter/material.dart';

// Un color de acento con su sombra 3D (el mismo color, más oscuro) y el
// color del texto o icono que va encima.
@immutable
class Tono {
  const Tono(this.color, this.sombra, this.sobre);

  final Color color;
  final Color sombra;
  final Color sobre;
}

// Colores de acento del estilo "Juguete 3D": vivos y saturados, uno por juego.
class Paleta {
  static const coral = Tono(
    Color(0xFFFF5A64),
    Color(0xFFC4303F),
    Colors.white,
  );
  static const turquesa = Tono(
    Color(0xFF2EDDC6),
    Color(0xFF0E9C8A),
    Color(0xFF04332D),
  );
  static const ambar = Tono(
    Color(0xFFFFC93C),
    Color(0xFFD69200),
    Color(0xFF452B00),
  );
  static const violeta = Tono(
    Color(0xFF9466FF),
    Color(0xFF6236D6),
    Colors.white,
  );

  // Fichas de Triqui
  static const fichaX = coral;
  static const fichaO = turquesa;

  // Para el confeti y los brillos de las celebraciones
  static const celebracion = [
    Color(0xFFFF5A64),
    Color(0xFF2EDDC6),
    Color(0xFFFFC93C),
    Color(0xFF9466FF),
    Colors.white,
  ];
}

// Colores de superficie y texto. La app tiene un solo tema: fondo morado
// profundo (ver docs/decisiones/2026-12-02-estilo-juguete-3d.md).
@immutable
class ColoresApp extends ThemeExtension<ColoresApp> {
  const ColoresApp({
    required this.fondo,
    required this.fondoPatron,
    required this.superficie,
    required this.superficieAlta,
    required this.sombraSuperficie,
    required this.borde,
    required this.texto,
    required this.textoSuave,
  });

  final Color fondo;
  // Figuras del patrón sutil del fondo
  final Color fondoPatron;
  final Color superficie;
  final Color superficieAlta;
  // Sombra 3D de las tarjetas y botones neutros
  final Color sombraSuperficie;
  final Color borde;
  final Color texto;
  final Color textoSuave;

  // Tono de los botones y tarjetas que no llevan color de acento
  Tono get neutro => Tono(superficieAlta, sombraSuperficie, texto);
  Tono get plano => Tono(superficie, sombraSuperficie, texto);

  static const morado = ColoresApp(
    fondo: Color(0xFF1C1140),
    fondoPatron: Color(0x0FFFFFFF),
    superficie: Color(0xFF2B1B5E),
    superficieAlta: Color(0xFF3B2878),
    sombraSuperficie: Color(0xFF120A2C),
    borde: Color(0xFF45338A),
    texto: Color(0xFFFFFFFF),
    textoSuave: Color(0xFFB9AEE0),
  );

  @override
  ColoresApp copyWith({
    Color? fondo,
    Color? fondoPatron,
    Color? superficie,
    Color? superficieAlta,
    Color? sombraSuperficie,
    Color? borde,
    Color? texto,
    Color? textoSuave,
  }) {
    return ColoresApp(
      fondo: fondo ?? this.fondo,
      fondoPatron: fondoPatron ?? this.fondoPatron,
      superficie: superficie ?? this.superficie,
      superficieAlta: superficieAlta ?? this.superficieAlta,
      sombraSuperficie: sombraSuperficie ?? this.sombraSuperficie,
      borde: borde ?? this.borde,
      texto: texto ?? this.texto,
      textoSuave: textoSuave ?? this.textoSuave,
    );
  }

  @override
  ColoresApp lerp(ThemeExtension<ColoresApp>? other, double t) {
    if (other is! ColoresApp) return this;
    return ColoresApp(
      fondo: Color.lerp(fondo, other.fondo, t)!,
      fondoPatron: Color.lerp(fondoPatron, other.fondoPatron, t)!,
      superficie: Color.lerp(superficie, other.superficie, t)!,
      superficieAlta: Color.lerp(superficieAlta, other.superficieAlta, t)!,
      sombraSuperficie:
          Color.lerp(sombraSuperficie, other.sombraSuperficie, t)!,
      borde: Color.lerp(borde, other.borde, t)!,
      texto: Color.lerp(texto, other.texto, t)!,
      textoSuave: Color.lerp(textoSuave, other.textoSuave, t)!,
    );
  }
}

extension ColoresContexto on BuildContext {
  ColoresApp get colores => Theme.of(this).extension<ColoresApp>()!;
}
