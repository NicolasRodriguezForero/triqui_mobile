import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import '../../games/registro.dart';
import 'pieza_3d.dart';

// Tarjeta 3D de un juego en el catálogo de inicio. Los juegos que aún no están
// listos se ven en superficie neutra con la etiqueta "Pronto".
class TarjetaJuego extends StatelessWidget {
  const TarjetaJuego({super.key, required this.juego, required this.onTap});

  final JuegoDefinicion juego;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final disponible = juego.disponible;
    final tono = disponible ? juego.tono : c.plano;

    return Pieza3D(
      tono: tono,
      onTap: onTap,
      radio: 24,
      profundidad: 6,
      semantica:
          disponible ? 'Jugar ${juego.nombre}' : '${juego.nombre}, pronto',
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icono en una pastilla del color del juego (o de su sombra)
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: disponible
                      ? juego.tono.sombra.withValues(alpha: 0.45)
                      : c.superficieAlta,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(juego.icono,
                    size: 28,
                    color: disponible ? juego.tono.sobre : juego.tono.color),
              ),
              if (!disponible) ...[
                const SizedBox(width: 6),
                // En pantallas angostas o con letra grande, la etiqueta se achica
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.sombraSuperficie,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text('Pronto',
                          style: TextStyle(
                              fontFamily: fuenteTitulos,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: c.textoSuave)),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const Spacer(),
          Text(
            juego.nombre,
            style: TextStyle(
              fontFamily: fuenteTitulos,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: disponible ? juego.tono.sobre : c.texto,
            ),
          ),
          Text(
            juego.descripcion,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: disponible
                  ? juego.tono.sobre.withValues(alpha: 0.85)
                  : c.textoSuave,
            ),
          ),
        ],
      ),
    );
  }
}
