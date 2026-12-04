import 'dart:math';

import 'triqui_logica.dart';

enum Dificultad { facil, normal, dificil }

extension NombreDificultad on Dificultad {
  String get nombre => switch (this) {
        Dificultad.facil => 'Fácil',
        Dificultad.normal => 'Normal',
        Dificultad.dificil => 'Difícil',
      };

  // Probabilidad de elegir la mejor jugada en vez de una al azar
  double get precision => switch (this) {
        Dificultad.facil => 0.25,
        Dificultad.normal => 0.7,
        Dificultad.dificil => 1.0,
      };
}

// Rival de Triqui. En difícil juega perfecto (minimax) y no pierde nunca.
class TriquiIA {
  TriquiIA({Random? random}) : _random = random ?? Random();

  final Random _random;

  int elegirJugada(
      List<String> tablero, String jugador, Dificultad dificultad) {
    final libres = _libres(tablero);
    if (libres.isEmpty) {
      throw StateError('No quedan casillas libres');
    }
    if (_random.nextDouble() >= dificultad.precision) {
      return libres[_random.nextInt(libres.length)];
    }
    return mejorJugada(tablero, jugador);
  }

  // Mejor jugada según minimax; si hay empate entre varias, elige una al azar
  int mejorJugada(List<String> tablero, String jugador) {
    final copia = List<String>.of(tablero);
    var mejorPuntaje = -1000;
    final mejores = <int>[];

    for (final casilla in _libres(copia)) {
      copia[casilla] = jugador;
      final puntaje = -_negamax(copia, TriquiLogica.rival(jugador), 1);
      copia[casilla] = '';

      if (puntaje > mejorPuntaje) {
        mejorPuntaje = puntaje;
        mejores
          ..clear()
          ..add(casilla);
      } else if (puntaje == mejorPuntaje) {
        mejores.add(casilla);
      }
    }
    return mejores[_random.nextInt(mejores.length)];
  }

  // Puntaje desde el punto de vista de [jugador], al que le toca mover.
  // Ganar antes vale más que ganar después.
  int _negamax(List<String> tablero, String jugador, int profundidad) {
    if (TriquiLogica.combinacionGanadoraDe(tablero) != null) {
      // Ganó quien movió antes: el rival de [jugador]
      return profundidad - 10;
    }
    final libres = _libres(tablero);
    if (libres.isEmpty) return 0;

    var mejor = -1000;
    for (final casilla in libres) {
      tablero[casilla] = jugador;
      final puntaje =
          -_negamax(tablero, TriquiLogica.rival(jugador), profundidad + 1);
      tablero[casilla] = '';
      if (puntaje > mejor) mejor = puntaje;
    }
    return mejor;
  }

  List<int> _libres(List<String> tablero) => [
        for (var i = 0; i < tablero.length; i++)
          if (tablero[i] == '') i,
      ];
}
