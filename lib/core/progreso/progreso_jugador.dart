import 'package:shared_preferences/shared_preferences.dart';

import 'jugador.dart';
import 'perfil.dart';

// Guarda en el teléfono el progreso del jugador (experiencia, monedas y
// premio diario) y su perfil. "Borrar estadísticas" no toca nada de esto.
class ProgresoJugador {
  static const _xp = 'jugador_xp';
  static const _monedas = 'jugador_monedas';
  static const _diaPremio = 'jugador_dia_premio';
  static const _ultimoPremio = 'jugador_ultimo_premio';
  static const _apodo = 'perfil_apodo';
  static const _avatar = 'perfil_avatar';

  static Future<EstadoJugador> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    return EstadoJugador.desdeMapa({
      'xpTotal': prefs.getInt(_xp),
      'monedas': prefs.getInt(_monedas),
      'diaPremio': prefs.getInt(_diaPremio),
      'ultimoPremio': prefs.getString(_ultimoPremio),
    });
  }

  static Future<void> guardar(EstadoJugador estado) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_xp, estado.xpTotal);
    await prefs.setInt(_monedas, estado.monedas);
    await prefs.setInt(_diaPremio, estado.diaPremio);
    final ultimo = estado.ultimoPremio;
    if (ultimo != null) await prefs.setString(_ultimoPremio, ultimo);
  }

  // Suma una partida y la guarda. Devuelve lo que dejó, para mostrarlo.
  static Future<(EstadoJugador, RecompensaPartida)> registrarPartida({
    required int xp,
    bool retoCompletado = false,
  }) async {
    final (nuevo, recompensa) = (await cargar())
        .registrarPartida(xp: xp, retoCompletado: retoCompletado);
    await guardar(nuevo);
    return (nuevo, recompensa);
  }

  // Reclama el premio diario y lo guarda. Devuelve las monedas ganadas.
  static Future<(EstadoJugador, int)> reclamarPremio() async {
    final (nuevo, monedas) = (await cargar()).reclamarPremio(DateTime.now());
    if (monedas > 0) await guardar(nuevo);
    return (nuevo, monedas);
  }

  static Future<Perfil> cargarPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    return Perfil.desdeMapa({
      'apodo': prefs.getString(_apodo),
      'avatar': prefs.getInt(_avatar),
    });
  }

  static Future<void> guardarPerfil(Perfil perfil) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apodo, perfil.apodo);
    await prefs.setInt(_avatar, perfil.avatar);
  }
}
