// Lógica pura del Triqui: sin Flutter, para poder probarla con tests.

enum EstadoPartida { enCurso, victoria, empate }

class TriquiLogica {
  // Combinaciones ganadoras
  static const List<List<int>> combinacionesGanadoras = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // Filas
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columnas
    [0, 4, 8], [2, 4, 6], // Diagonales
  ];

  List<String> _tablero = List.filled(9, '');
  String _jugadorActual = 'X';
  EstadoPartida _estado = EstadoPartida.enCurso;
  List<int>? _combinacionGanadora;

  List<String> get tablero => List.unmodifiable(_tablero);
  String get jugadorActual => _jugadorActual;
  EstadoPartida get estado => _estado;
  List<int>? get combinacionGanadora => _combinacionGanadora;

  // Jugador que ganó, o null si nadie ha ganado
  String? get ganador =>
      _estado == EstadoPartida.victoria ? _jugadorActual : null;

  // Coloca la ficha del jugador actual. Devuelve false si la jugada no vale.
  bool jugar(int indice) {
    if (indice < 0 || indice >= _tablero.length) return false;
    if (_estado != EstadoPartida.enCurso || _tablero[indice] != '') {
      return false;
    }

    _tablero[indice] = _jugadorActual;

    final combinacion = _buscarCombinacionGanadora();
    if (combinacion != null) {
      _estado = EstadoPartida.victoria;
      _combinacionGanadora = combinacion;
      return true;
    }

    if (_tablero.every((celda) => celda != '')) {
      _estado = EstadoPartida.empate;
      return true;
    }

    _jugadorActual = _jugadorActual == 'X' ? 'O' : 'X';
    return true;
  }

  void reiniciar() {
    _tablero = List.filled(9, '');
    _jugadorActual = 'X';
    _estado = EstadoPartida.enCurso;
    _combinacionGanadora = null;
  }

  List<int>? _buscarCombinacionGanadora() {
    for (final combinacion in combinacionesGanadoras) {
      final primera = _tablero[combinacion[0]];
      if (primera != '' &&
          primera == _tablero[combinacion[1]] &&
          primera == _tablero[combinacion[2]]) {
        return combinacion;
      }
    }
    return null;
  }
}
