import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../games/registro.dart';

// Tarjeta de un juego en el catálogo de inicio
class TarjetaJuego extends StatelessWidget {
  const TarjetaJuego({super.key, required this.juego, required this.onTap});

  final JuegoDefinicion juego;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final disponible = juego.disponible;
    final fondo = disponible ? juego.color : c.superficie;
    final texto = disponible ? juego.colorTexto : c.textoSuave;

    return Material(
      color: fondo,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: disponible ? null : Border.all(color: c.borde),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(juego.icono,
                      size: 30, color: disponible ? texto : juego.color),
                  if (!disponible)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.superficieAlta,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text('Pronto',
                          style: TextStyle(fontSize: 11, color: c.textoSuave)),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                juego.nombre,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: disponible ? texto : c.texto,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                juego.descripcion,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: disponible ? texto.withValues(alpha: 0.8) : c.textoSuave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
