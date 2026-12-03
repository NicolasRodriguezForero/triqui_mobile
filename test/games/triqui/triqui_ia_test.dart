import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:triqui_flutter/games/triqui/logica/triqui_ia.dart';
import 'package:triqui_flutter/games/triqui/logica/triqui_logica.dart';

// Convierte un tablero escrito como 'XO.X.....' en la lista que usa la lógica
List<String> tablero(String celdas) =>
    [for (final c in celdas.split('')) c == '.' ? '' : c];

void main() {
  final ia = TriquiIA(random: Random(7));

  group('TriquiIA en difícil', () {
    test('completa la línea cuando puede ganar', () {
      // O tiene 3 y 4: gana en 5
      final t = tablero('XX.OO.X..');
      expect(ia.elegirJugada(t, 'O', Dificultad.dificil), 5);
    });

    test('bloquea la línea del rival', () {
      // X amenaza 0-1-2
      final t = tablero('XX..O....');
      expect(ia.elegirJugada(t, 'O', Dificultad.dificil), 2);
    });

    test('prefiere ganar a bloquear', () {
      // X amenaza en 2 y O gana justo ahí (diagonal 2-4-6)
      final t = tablero('XX..O.OX.');
      expect(ia.elegirJugada(t, 'O', Dificultad.dificil), 2);
    });

    test('nunca pierde contra jugadas al azar', () {
      final azar = Random(42);
      for (var partida = 0; partida < 200; partida++) {
        final logica = TriquiLogica()
          ..reiniciar(empieza: partida.isEven ? 'X' : 'O');
        while (logica.estado == EstadoPartida.enCurso) {
          if (logica.jugadorActual == 'O') {
            logica.jugar(
                ia.elegirJugada(logica.tablero, 'O', Dificultad.dificil));
          } else {
            final libres = [
              for (var i = 0; i < 9; i++)
                if (logica.tablero[i] == '') i,
            ];
            logica.jugar(libres[azar.nextInt(libres.length)]);
          }
        }
        expect(logica.ganador, isNot('X'), reason: 'partida $partida');
      }
    });

    test('dos IA perfectas siempre empatan', () {
      final logica = TriquiLogica();
      while (logica.estado == EstadoPartida.enCurso) {
        logica.jugar(ia.elegirJugada(
            logica.tablero, logica.jugadorActual, Dificultad.dificil));
      }
      expect(logica.estado, EstadoPartida.empate);
    });
  });

  test('cualquier dificultad elige una casilla libre', () {
    final t = tablero('XOXOX.O..');
    for (final dificultad in Dificultad.values) {
      for (var i = 0; i < 20; i++) {
        final jugada = ia.elegirJugada(t, 'X', dificultad);
        expect(t[jugada], '');
      }
    }
  });

  test('falla si no quedan casillas', () {
    expect(
      () => ia.elegirJugada(tablero('XOXXOOOXX'), 'X', Dificultad.facil),
      throwsStateError,
    );
  });
}
