import 'package:flutter_test/flutter_test.dart';
import 'package:triqui_flutter/games/triqui/logica/triqui_logica.dart';

// Juega una secuencia de casillas en orden (X, O, X, O…)
TriquiLogica jugarSecuencia(List<int> casillas) {
  final logica = TriquiLogica();
  for (final casilla in casillas) {
    logica.jugar(casilla);
  }
  return logica;
}

void main() {
  group('TriquiLogica', () {
    test('empieza vacía, en curso y con turno de X', () {
      final logica = TriquiLogica();
      expect(logica.tablero, everyElement(''));
      expect(logica.estado, EstadoPartida.enCurso);
      expect(logica.jugadorActual, 'X');
      expect(logica.ganador, isNull);
    });

    test('alterna turnos entre X y O', () {
      final logica = TriquiLogica();
      logica.jugar(0);
      expect(logica.tablero[0], 'X');
      expect(logica.jugadorActual, 'O');
      logica.jugar(1);
      expect(logica.tablero[1], 'O');
      expect(logica.jugadorActual, 'X');
    });

    test('rechaza jugar en una casilla ocupada', () {
      final logica = TriquiLogica();
      logica.jugar(4);
      expect(logica.jugar(4), isFalse);
      expect(logica.tablero[4], 'X');
      expect(logica.jugadorActual, 'O');
    });

    test('rechaza índices fuera del tablero', () {
      final logica = TriquiLogica();
      expect(logica.jugar(-1), isFalse);
      expect(logica.jugar(9), isFalse);
    });

    test('detecta victoria en fila', () {
      // X: 0, 1, 2 · O: 3, 4
      final logica = jugarSecuencia([0, 3, 1, 4, 2]);
      expect(logica.estado, EstadoPartida.victoria);
      expect(logica.ganador, 'X');
      expect(logica.combinacionGanadora, [0, 1, 2]);
    });

    test('detecta victoria en columna de O', () {
      // X: 0, 1, 4 · O: 2, 5, 8
      final logica = jugarSecuencia([0, 2, 1, 5, 4, 8]);
      expect(logica.estado, EstadoPartida.victoria);
      expect(logica.ganador, 'O');
      expect(logica.combinacionGanadora, [2, 5, 8]);
    });

    test('detecta victoria en diagonal', () {
      // X: 0, 4, 8 · O: 1, 2
      final logica = jugarSecuencia([0, 1, 4, 2, 8]);
      expect(logica.ganador, 'X');
      expect(logica.combinacionGanadora, [0, 4, 8]);
    });

    test('ganar con la novena jugada cuenta como victoria, no empate', () {
      // X O X
      // O X O
      // O X X   (X gana en diagonal al llenar el tablero)
      final logica = jugarSecuencia([0, 1, 2, 3, 4, 5, 7, 6, 8]);
      expect(logica.estado, EstadoPartida.victoria);
      expect(logica.ganador, 'X');
      expect(logica.combinacionGanadora, [0, 4, 8]);
    });

    test('detecta empate con el tablero lleno y sin ganador', () {
      // X O X
      // X O O
      // O X X
      final logica = jugarSecuencia([0, 1, 2, 4, 3, 5, 7, 6, 8]);
      expect(logica.estado, EstadoPartida.empate);
      expect(logica.ganador, isNull);
      expect(logica.combinacionGanadora, isNull);
    });

    test('no permite jugar después de terminar', () {
      final logica = jugarSecuencia([0, 3, 1, 4, 2]);
      expect(logica.jugar(8), isFalse);
      expect(logica.tablero[8], '');
    });

    test('reiniciar deja la partida como nueva', () {
      final logica = jugarSecuencia([0, 3, 1, 4, 2]);
      logica.reiniciar();
      expect(logica.tablero, everyElement(''));
      expect(logica.estado, EstadoPartida.enCurso);
      expect(logica.jugadorActual, 'X');
      expect(logica.combinacionGanadora, isNull);
    });

    test('deshacer quita la última jugada y devuelve el turno', () {
      final logica = jugarSecuencia([4, 0]);
      expect(logica.deshacer(), isTrue);
      expect(logica.tablero[0], '');
      expect(logica.tablero[4], 'X');
      expect(logica.jugadorActual, 'O');
      expect(logica.jugadas, 1);
    });

    test('no se puede deshacer sin jugadas ni con la partida terminada', () {
      expect(TriquiLogica().deshacer(), isFalse);
      final terminada = jugarSecuencia([0, 3, 1, 4, 2]);
      expect(terminada.puedeDeshacer, isFalse);
      expect(terminada.deshacer(), isFalse);
    });

    test('reiniciar puede hacer empezar a O', () {
      final logica = TriquiLogica()..reiniciar(empieza: 'O');
      expect(logica.jugadorActual, 'O');
      logica.jugar(0);
      expect(logica.tablero[0], 'O');
    });

    test('el tablero expuesto no se puede modificar desde fuera', () {
      final logica = TriquiLogica();
      expect(() => logica.tablero[0] = 'O', throwsUnsupportedError);
    });
  });
}
