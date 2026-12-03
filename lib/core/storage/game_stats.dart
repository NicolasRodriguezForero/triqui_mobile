import 'package:shared_preferences/shared_preferences.dart';

// Estadísticas de Triqui guardadas en el dispositivo.
// Las claves de 2 jugadores son las de siempre, para no perder datos antiguos.
class EstadisticasTriqui {
  const EstadisticasTriqui({
    this.victoriasX = 0,
    this.victoriasO = 0,
    this.empates = 0,
    this.victoriasIa = 0,
    this.derrotasIa = 0,
    this.empatesIa = 0,
  });

  // 2 jugadores
  final int victoriasX;
  final int victoriasO;
  final int empates;

  // Contra la IA (desde el punto de vista de la persona)
  final int victoriasIa;
  final int derrotasIa;
  final int empatesIa;

  int get partidasIa => victoriasIa + derrotasIa + empatesIa;
  int get partidasDosJugadores => victoriasX + victoriasO + empates;

  // Porcentaje de victorias contra la IA, de 0 a 100
  int get porcentajeVictoriasIa =>
      partidasIa == 0 ? 0 : (victoriasIa * 100 / partidasIa).round();
}

enum ResultadoIa { victoria, derrota, empate }

class GameStats {
  static const String _xWinsKey = 'x_wins';
  static const String _oWinsKey = 'o_wins';
  static const String _drawsKey = 'draws';
  static const String _iaVictoriasKey = 'ia_victorias';
  static const String _iaDerrotasKey = 'ia_derrotas';
  static const String _iaEmpatesKey = 'ia_empates';

  static const _todas = [
    _xWinsKey,
    _oWinsKey,
    _drawsKey,
    _iaVictoriasKey,
    _iaDerrotasKey,
    _iaEmpatesKey,
  ];

  static Future<EstadisticasTriqui> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    int leer(String clave) => prefs.getInt(clave) ?? 0;
    return EstadisticasTriqui(
      victoriasX: leer(_xWinsKey),
      victoriasO: leer(_oWinsKey),
      empates: leer(_drawsKey),
      victoriasIa: leer(_iaVictoriasKey),
      derrotasIa: leer(_iaDerrotasKey),
      empatesIa: leer(_iaEmpatesKey),
    );
  }

  // Partida de 2 jugadores: ganador 'X', 'O' o null si fue empate
  static Future<void> registrarDosJugadores(String? ganador) => _incrementar(
        switch (ganador) {
          'X' => _xWinsKey,
          'O' => _oWinsKey,
          _ => _drawsKey,
        },
      );

  static Future<void> registrarContraIa(ResultadoIa resultado) => _incrementar(
        switch (resultado) {
          ResultadoIa.victoria => _iaVictoriasKey,
          ResultadoIa.derrota => _iaDerrotasKey,
          ResultadoIa.empate => _iaEmpatesKey,
        },
      );

  static Future<void> resetStats() async {
    final prefs = await SharedPreferences.getInstance();
    for (final clave in _todas) {
      await prefs.setInt(clave, 0);
    }
  }

  static Future<void> _incrementar(String clave) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(clave, (prefs.getInt(clave) ?? 0) + 1);
  }
}
