import 'package:flutter/material.dart';

// Colores de acento, iguales en modo claro y oscuro.
// Cada acento tiene un color de texto oscuro para escribir encima.
class Paleta {
  static const coral = Color(0xFFFF6B5B);
  static const sobreCoral = Color(0xFF3A0F0A);
  static const turquesa = Color(0xFF2DD4BF);
  static const sobreTurquesa = Color(0xFF06302B);
  static const violeta = Color(0xFF8B7CF6);
  static const sobreVioleta = Color(0xFF160F3A);
  static const ambar = Color(0xFFFBBF24);
  static const sobreAmbar = Color(0xFF3A2A05);

  // Fichas de Triqui
  static const fichaX = coral;
  static const fichaO = turquesa;
}

// Colores de superficie y texto, que cambian entre modo claro y oscuro.
@immutable
class ColoresApp extends ThemeExtension<ColoresApp> {
  const ColoresApp({
    required this.fondo,
    required this.superficie,
    required this.superficieAlta,
    required this.borde,
    required this.texto,
    required this.textoSuave,
  });

  final Color fondo;
  final Color superficie;
  final Color superficieAlta;
  final Color borde;
  final Color texto;
  final Color textoSuave;

  static const oscuro = ColoresApp(
    fondo: Color(0xFF0E1116),
    superficie: Color(0xFF171B22),
    superficieAlta: Color(0xFF1F2430),
    borde: Color(0xFF252B35),
    texto: Color(0xFFF2F4F7),
    textoSuave: Color(0xFF8A93A3),
  );

  static const claro = ColoresApp(
    fondo: Color(0xFFF5F6F8),
    superficie: Color(0xFFFFFFFF),
    superficieAlta: Color(0xFFECEEF2),
    borde: Color(0xFFE1E4EA),
    texto: Color(0xFF12151B),
    textoSuave: Color(0xFF5D6676),
  );

  @override
  ColoresApp copyWith({
    Color? fondo,
    Color? superficie,
    Color? superficieAlta,
    Color? borde,
    Color? texto,
    Color? textoSuave,
  }) {
    return ColoresApp(
      fondo: fondo ?? this.fondo,
      superficie: superficie ?? this.superficie,
      superficieAlta: superficieAlta ?? this.superficieAlta,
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
      superficie: Color.lerp(superficie, other.superficie, t)!,
      superficieAlta: Color.lerp(superficieAlta, other.superficieAlta, t)!,
      borde: Color.lerp(borde, other.borde, t)!,
      texto: Color.lerp(texto, other.texto, t)!,
      textoSuave: Color.lerp(textoSuave, other.textoSuave, t)!,
    );
  }
}

extension ColoresContexto on BuildContext {
  ColoresApp get colores => Theme.of(this).extension<ColoresApp>()!;
}
