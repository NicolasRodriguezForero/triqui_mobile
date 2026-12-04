import 'package:shared_preferences/shared_preferences.dart';

// Racha de días jugados y reto del día.
// La lógica (EstadoProgreso) es pura y recibe la fecha, para poder probarla.

String claveDia(DateTime fecha) {
  final f = DateTime(fecha.year, fecha.month, fecha.day);
  final mes = f.month.toString().padLeft(2, '0');
  final dia = f.day.toString().padLeft(2, '0');
  return '${f.year}-$mes-$dia';
}

String _claveAyer(DateTime fecha) =>
    claveDia(DateTime(fecha.year, fecha.month, fecha.day - 1));

class EstadoProgreso {
  const EstadoProgreso({
    this.racha = 0,
    this.ultimoDia,
    this.diaReto,
    this.victoriasReto = 0,
  });

  // Reto del día: ganarle a la IA esta cantidad de veces
  static const metaReto = 3;

  final int racha;
  final String? ultimoDia; // último día con al menos una partida terminada
  final String? diaReto;
  final int victoriasReto;

  // Registra una partida terminada. [victoria] cuenta para el reto del día.
  EstadoProgreso registrarPartida(DateTime ahora, {required bool victoria}) {
    final hoy = claveDia(ahora);

    final int nuevaRacha;
    if (ultimoDia == hoy) {
      nuevaRacha = racha;
    } else if (ultimoDia == _claveAyer(ahora)) {
      nuevaRacha = racha + 1;
    } else {
      nuevaRacha = 1;
    }

    final victoriasHoy = diaReto == hoy ? victoriasReto : 0;

    return EstadoProgreso(
      racha: nuevaRacha,
      ultimoDia: hoy,
      diaReto: hoy,
      victoriasReto: victoria ? victoriasHoy + 1 : victoriasHoy,
    );
  }

  // Racha que se muestra: se pierde si ayer y hoy no se jugó
  int rachaVigente(DateTime ahora) {
    if (ultimoDia == claveDia(ahora) || ultimoDia == _claveAyer(ahora)) {
      return racha;
    }
    return 0;
  }

  int victoriasRetoHoy(DateTime ahora) {
    final victorias = diaReto == claveDia(ahora) ? victoriasReto : 0;
    return victorias > metaReto ? metaReto : victorias;
  }

  bool retoCompletado(DateTime ahora) => victoriasRetoHoy(ahora) >= metaReto;
}

// Guarda el progreso en el dispositivo
class ProgresoDiario {
  static const _racha = 'progreso_racha';
  static const _ultimoDia = 'progreso_ultimo_dia';
  static const _diaReto = 'progreso_dia_reto';
  static const _victoriasReto = 'progreso_victorias_reto';

  static Future<EstadoProgreso> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    return EstadoProgreso(
      racha: prefs.getInt(_racha) ?? 0,
      ultimoDia: prefs.getString(_ultimoDia),
      diaReto: prefs.getString(_diaReto),
      victoriasReto: prefs.getInt(_victoriasReto) ?? 0,
    );
  }

  static Future<EstadoProgreso> registrarPartida(
      {required bool victoria}) async {
    final nuevo =
        (await cargar()).registrarPartida(DateTime.now(), victoria: victoria);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_racha, nuevo.racha);
    await prefs.setString(_ultimoDia, nuevo.ultimoDia!);
    await prefs.setString(_diaReto, nuevo.diaReto!);
    await prefs.setInt(_victoriasReto, nuevo.victoriasReto);
    return nuevo;
  }
}
