import 'package:flutter_test/flutter_test.dart';
import 'package:triqui_flutter/games/triqui/logica/experiencia_triqui.dart';
import 'package:triqui_flutter/games/triqui/logica/triqui_ia.dart';

void main() {
  test('ganarle a la IA da más experiencia cuanto más difícil', () {
    int ganar(Dificultad d) => experienciaTriqui(
        contraIa: true, resultado: ResultadoTriqui.victoria, dificultad: d);
    expect(ganar(Dificultad.facil), 20);
    expect(ganar(Dificultad.normal), 30);
    expect(ganar(Dificultad.dificil), 50);
  });

  test('empatar o perder contra la IA también da algo', () {
    expect(
        experienciaTriqui(
            contraIa: true,
            resultado: ResultadoTriqui.empate,
            dificultad: Dificultad.dificil),
        15);
    expect(
        experienciaTriqui(contraIa: true, resultado: ResultadoTriqui.derrota),
        10);
  });

  test('en 2 jugadores siempre da 10', () {
    for (final r in ResultadoTriqui.values) {
      expect(experienciaTriqui(contraIa: false, resultado: r), 10);
    }
  });
}
