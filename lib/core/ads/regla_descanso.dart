// Decide si en un descanso toca mostrar un anuncio de pantalla completa.
//
// Un descanso es una pausa que la persona inicia y que no tiene nada especial:
// tocar "Revancha", tocar "Otro juego" o volver al inicio desde un juego.
// Nunca se interrumpe una partida ni una celebración.
//
// Reglas:
// - Como mucho un anuncio cada [intervalo] (3 minutos). El primero puede
//   salir 3 minutos después de abrir la app.
// - El descanso que sigue a un logro (subir de nivel, completar el reto) no
//   lleva anuncio: se deja para el siguiente.
//
// Lógica pura (sin Flutter ni AdMob) y recibe la hora, para poder probarla.
class ReglaDescanso {
  ReglaDescanso({required DateTime inicio}) : _ultimoAnuncio = inicio;

  static const intervalo = Duration(minutes: 3);

  // Hora del último anuncio mostrado (al empezar, la de abrir la app)
  DateTime _ultimoAnuncio;
  bool _logroPendiente = false;

  // La última partida dejó un logro: el próximo descanso va sin anuncio
  void marcarLogro() => _logroPendiente = true;

  // Se llama en cada descanso. Dice si toca anuncio; si hay un logro
  // pendiente, lo da por atendido y responde que no.
  bool tocaAnuncio(DateTime ahora) {
    if (_logroPendiente) {
      _logroPendiente = false;
      return false;
    }
    return !ahora.isBefore(_ultimoAnuncio.add(intervalo));
  }

  // Se llama cuando el anuncio de verdad se mostró
  void registrarAnuncio(DateTime ahora) => _ultimoAnuncio = ahora;
}
