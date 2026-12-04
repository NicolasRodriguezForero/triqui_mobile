// Perfil del jugador: apodo y avatar (de una lista fija que está en
// shared/widgets/avatar.dart). Lógica pura, sin Flutter.
class Perfil {
  const Perfil({this.apodo = apodoInicial, this.avatar = 0});

  static const apodoInicial = 'Jugador';
  static const largoMaximo = 16;
  static const cantidadAvatares = 12;

  final String apodo;
  // Posición en la lista de avatares (0 a cantidadAvatares - 1)
  final int avatar;

  // Limpia un apodo escrito por la persona: sin espacios sobrantes, con el
  // largo máximo, y "Jugador" si queda vacío.
  static String limpiarApodo(String texto) {
    final limpio = texto.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpio.isEmpty) return apodoInicial;
    final letras = limpio.runes.toList();
    if (letras.length <= largoMaximo) return limpio;
    return String.fromCharCodes(letras.take(largoMaximo)).trim();
  }

  // Un avatar fuera de la lista (por ejemplo, de una versión futura) vuelve al primero
  static int avatarValido(int avatar) =>
      avatar >= 0 && avatar < cantidadAvatares ? avatar : 0;

  Perfil copyWith({String? apodo, int? avatar}) => Perfil(
        apodo: apodo == null ? this.apodo : limpiarApodo(apodo),
        avatar: avatar == null ? this.avatar : avatarValido(avatar),
      );

  Map<String, Object?> aMapa() => {'apodo': apodo, 'avatar': avatar};

  factory Perfil.desdeMapa(Map<String, Object?> m) => Perfil(
        apodo: limpiarApodo((m['apodo'] as String?) ?? apodoInicial),
        avatar: avatarValido((m['avatar'] as int?) ?? 0),
      );
}
