import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../core/progreso/perfil.dart';
import 'pieza_3d.dart';

// Avatares para elegir en el perfil: un icono sobre una ficha 3D de color.
// El orden importa: el perfil guarda la posición. Para agregar uno, ponerlo al
// final y subir Perfil.cantidadAvatares.
const avatares = <(IconData, Tono)>[
  (Icons.pets_rounded, Paleta.coral),
  (Icons.rocket_launch_rounded, Paleta.violeta),
  (Icons.bolt_rounded, Paleta.ambar),
  (Icons.eco_rounded, Paleta.turquesa),
  (Icons.sports_esports_rounded, Paleta.violeta),
  (Icons.local_pizza_rounded, Paleta.ambar),
  (Icons.music_note_rounded, Paleta.coral),
  (Icons.sailing_rounded, Paleta.turquesa),
  (Icons.auto_awesome_rounded, Paleta.ambar),
  (Icons.favorite_rounded, Paleta.coral),
  (Icons.psychology_rounded, Paleta.turquesa),
  (Icons.emoji_nature_rounded, Paleta.violeta),
];

// Avatar del jugador. Con [onTap] se hunde al tocarlo.
class AvatarJugador extends StatelessWidget {
  const AvatarJugador({
    super.key,
    required this.avatar,
    this.tamano = 56,
    this.onTap,
    this.semantica,
  });

  final int avatar;
  final double tamano;
  final VoidCallback? onTap;
  final String? semantica;

  @override
  Widget build(BuildContext context) {
    assert(avatares.length == Perfil.cantidadAvatares);
    final (icono, tono) = avatares[Perfil.avatarValido(avatar)];
    return Pieza3D(
      tono: tono,
      radio: tamano * 0.3,
      profundidad: tamano * 0.08,
      onTap: onTap,
      semantica: semantica,
      child: SizedBox(
        width: tamano,
        height: tamano,
        child: Icon(icono, size: tamano * 0.58),
      ),
    );
  }
}
