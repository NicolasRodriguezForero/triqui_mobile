// Decide cuándo mostrar un anuncio de pantalla completa: uno cada
// [cadaPartidas] partidas terminadas en la sesión, para no cansar a la gente.
class FrecuenciaIntersticial {
  static const cadaPartidas = 3;
  static int _terminadas = 0;

  // Registra una partida terminada y dice si toca mostrar anuncio
  static bool registrarPartida() {
    _terminadas++;
    return _terminadas % cadaPartidas == 0;
  }
}
