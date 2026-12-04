import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import '../../core/storage/game_stats.dart';
import '../../shared/widgets/pieza_3d.dart';

// Pestaña de estadísticas de Triqui
class EstadisticasTab extends StatelessWidget {
  const EstadisticasTab({
    super.key,
    required this.estadisticas,
    required this.racha,
    required this.onReiniciar,
  });

  final EstadisticasTriqui estadisticas;
  final int racha;
  final VoidCallback onReiniciar;

  @override
  Widget build(BuildContext context) {
    final e = estadisticas;
    final textos = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text('Estadísticas', style: textos.headlineMedium),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _Metrica(
                etiqueta: 'Racha',
                valor: '$racha',
                icono: Icons.local_fire_department_rounded,
                tono: Paleta.ambar,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _Metrica(
                etiqueta: 'Victorias vs IA',
                valor: '${e.porcentajeVictoriasIa}%',
                icono: Icons.emoji_events_rounded,
                tono: Paleta.violeta,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _Seccion(
          titulo: 'Contra la IA',
          subtitulo: _partidas(e.partidasIa),
          valores: [
            ('Ganadas', e.victoriasIa, Paleta.turquesa.color),
            ('Perdidas', e.derrotasIa, Paleta.coral.color),
            ('Empates', e.empatesIa, null),
          ],
        ),
        const SizedBox(height: 16),
        _Seccion(
          titulo: '2 jugadores',
          subtitulo: _partidas(e.partidasDosJugadores),
          valores: [
            ('Gana X', e.victoriasX, Paleta.fichaX.color),
            ('Gana O', e.victoriasO, Paleta.fichaO.color),
            ('Empates', e.empates, null),
          ],
        ),
        const SizedBox(height: 28),
        Boton3D(
          texto: 'Borrar estadísticas',
          icono: Icons.restart_alt_rounded,
          onPressed: onReiniciar,
        ),
      ],
    );
  }
}

String _partidas(int n) => n == 1 ? '1 partida' : '$n partidas';

// Métrica destacada: tarjeta 3D del color del dato
class _Metrica extends StatelessWidget {
  const _Metrica({
    required this.etiqueta,
    required this.valor,
    required this.icono,
    required this.tono,
  });

  final String etiqueta;
  final String valor;
  final IconData icono;
  final Tono tono;

  @override
  Widget build(BuildContext context) {
    return Pieza3D(
      tono: tono,
      radio: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 26),
          const SizedBox(height: 10),
          Text(valor,
              style: const TextStyle(
                  fontFamily: fuenteTitulos,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  height: 1.1)),
          Text(etiqueta,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: tono.sobre.withValues(alpha: 0.85))),
        ],
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion({
    required this.titulo,
    required this.subtitulo,
    required this.valores,
  });

  final String titulo;
  final String subtitulo;
  final List<(String, int, Color?)> valores;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Pieza3D(
      tono: c.plano,
      radio: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Con letra grande, el título se corta antes que desbordarse
              Expanded(
                child: Text(titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              const SizedBox(width: 8),
              Text(subtitulo,
                  style: TextStyle(fontSize: 12.5, color: c.textoSuave)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (etiqueta, valor, color) in valores)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$valor',
                        style: TextStyle(
                          fontFamily: fuenteTitulos,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: color ?? c.texto,
                        ),
                      ),
                      Text(etiqueta,
                          style:
                              TextStyle(fontSize: 12.5, color: c.textoSuave)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
