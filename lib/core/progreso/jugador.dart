import 'progreso_diario.dart';

// Progreso del jugador: experiencia, nivel, monedas y premio diario.
// Es lógica pura (sin Flutter ni almacenamiento) y recibe la fecha, para
// poder probarla. Lo guarda ProgresoJugador (progreso_jugador.dart).

class Nivel {
  // Experiencia para pasar del nivel [nivel] al siguiente: 100, 150, 200…
  static int xpParaSubir(int nivel) => 100 + 50 * (nivel - 1);

  // Monedas que da llegar a [nivel]
  static int monedasPorLlegar(int nivel) => 10 * nivel;

  // Nivel que corresponde a una experiencia total (empieza en 1)
  static int desdeXp(int xpTotal) {
    var nivel = 1;
    var restante = xpTotal;
    while (restante >= xpParaSubir(nivel)) {
      restante -= xpParaSubir(nivel);
      nivel++;
    }
    return nivel;
  }

  // Experiencia total necesaria para llegar a [nivel]
  static int xpTotalPara(int nivel) {
    var total = 0;
    for (var n = 1; n < nivel; n++) {
      total += xpParaSubir(n);
    }
    return total;
  }
}

class PremioDiario {
  // Monedas de cada día del calendario (día 1 a 7)
  static const monedas = [10, 15, 20, 25, 30, 40, 80];
  static const dias = 7;
}

// Monedas por completar el reto del día
const monedasReto = 50;

// Lo que dejó una partida, para mostrarlo y celebrarlo
class RecompensaPartida {
  const RecompensaPartida({
    required this.xp,
    required this.nivelAntes,
    required this.nivelDespues,
    required this.monedasNivel,
    required this.monedasReto,
  });

  final int xp;
  final int nivelAntes;
  final int nivelDespues;
  final int monedasNivel;
  final int monedasReto;

  bool get subioNivel => nivelDespues > nivelAntes;
  int get monedas => monedasNivel + monedasReto;
}

class EstadoJugador {
  const EstadoJugador({
    this.xpTotal = 0,
    this.monedas = 0,
    this.diaPremio = 0,
    this.ultimoPremio,
  });

  final int xpTotal;
  final int monedas;
  // Último día del calendario de premios que se reclamó (0 = ninguno, 1 a 7)
  final int diaPremio;
  // Fecha (AAAA-MM-DD) del último premio reclamado
  final String? ultimoPremio;

  int get nivel => Nivel.desdeXp(xpTotal);

  // Experiencia dentro del nivel actual y la que falta para el siguiente
  int get xpEnNivel => xpTotal - Nivel.xpTotalPara(nivel);
  int get xpParaSiguiente => Nivel.xpParaSubir(nivel);

  EstadoJugador copyWith({
    int? xpTotal,
    int? monedas,
    int? diaPremio,
    String? ultimoPremio,
  }) {
    return EstadoJugador(
      xpTotal: xpTotal ?? this.xpTotal,
      monedas: monedas ?? this.monedas,
      diaPremio: diaPremio ?? this.diaPremio,
      ultimoPremio: ultimoPremio ?? this.ultimoPremio,
    );
  }

  // Suma la experiencia de una partida. Si sube de nivel (uno o varios), da
  // las monedas de cada nivel nuevo. [retoCompletado] suma las del reto.
  (EstadoJugador, RecompensaPartida) registrarPartida({
    required int xp,
    bool retoCompletado = false,
  }) {
    final antes = nivel;
    final nuevoXp = xpTotal + xp;
    final despues = Nivel.desdeXp(nuevoXp);

    var monedasNivel = 0;
    for (var n = antes + 1; n <= despues; n++) {
      monedasNivel += Nivel.monedasPorLlegar(n);
    }
    final deReto = retoCompletado ? monedasReto : 0;

    final recompensa = RecompensaPartida(
      xp: xp,
      nivelAntes: antes,
      nivelDespues: despues,
      monedasNivel: monedasNivel,
      monedasReto: deReto,
    );
    return (
      copyWith(xpTotal: nuevoXp, monedas: monedas + monedasNivel + deReto),
      recompensa,
    );
  }

  // Día del calendario (1 a 7) que se puede reclamar hoy, o null si ya se
  // reclamó. Si se saltó un día, se vuelve al día 1; tras el 7 empieza otro ciclo.
  int? premioDisponible(DateTime ahora) {
    if (ultimoPremio == claveDia(ahora)) return null;
    if (ultimoPremio == claveAyer(ahora)) {
      return diaPremio % PremioDiario.dias + 1;
    }
    return 1;
  }

  // Días del calendario que se ven como reclamados hoy (0 a 7)
  int diasReclamados(DateTime ahora) {
    if (ultimoPremio == claveDia(ahora)) return diaPremio;
    final disponible = premioDisponible(ahora)!;
    return disponible - 1;
  }

  // Reclama el premio de hoy. Devuelve el estado nuevo y las monedas ganadas
  // (0 si ya se había reclamado).
  (EstadoJugador, int) reclamarPremio(DateTime ahora) {
    final dia = premioDisponible(ahora);
    if (dia == null) return (this, 0);
    final ganadas = PremioDiario.monedas[dia - 1];
    return (
      copyWith(
        monedas: monedas + ganadas,
        diaPremio: dia,
        ultimoPremio: claveDia(ahora),
      ),
      ganadas,
    );
  }

  // Para guardar (y, en la fase 5, sincronizar con Firestore)
  Map<String, Object?> aMapa() => {
        'xpTotal': xpTotal,
        'monedas': monedas,
        'diaPremio': diaPremio,
        'ultimoPremio': ultimoPremio,
      };

  factory EstadoJugador.desdeMapa(Map<String, Object?> m) => EstadoJugador(
        xpTotal: (m['xpTotal'] as int?) ?? 0,
        monedas: (m['monedas'] as int?) ?? 0,
        diaPremio: (m['diaPremio'] as int?) ?? 0,
        ultimoPremio: m['ultimoPremio'] as String?,
      );
}
