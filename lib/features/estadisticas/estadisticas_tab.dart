import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../core/storage/game_stats.dart';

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
                color: Paleta.ambar,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Metrica(
                etiqueta: 'Victorias vs IA',
                valor: '${e.porcentajeVictoriasIa}%',
                icono: Icons.emoji_events_rounded,
                color: Paleta.violeta,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _Seccion(
          titulo: 'Contra la IA',
          subtitulo: '${e.partidasIa} partidas',
          valores: [
            ('Ganadas', e.victoriasIa, Paleta.turquesa),
            ('Perdidas', e.derrotasIa, Paleta.coral),
            ('Empates', e.empatesIa, null),
          ],
        ),
        const SizedBox(height: 16),
        _Seccion(
          titulo: '2 jugadores',
          subtitulo: '${e.partidasDosJugadores} partidas',
          valores: [
            ('Gana X', e.victoriasX, Paleta.fichaX),
            ('Gana O', e.victoriasO, Paleta.fichaO),
            ('Empates', e.empates, null),
          ],
        ),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: onReiniciar,
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('Borrar estadísticas'),
        ),
      ],
    );
  }
}

class _Metrica extends StatelessWidget {
  const _Metrica({
    required this.etiqueta,
    required this.valor,
    required this.icono,
    required this.color,
  });

  final String etiqueta;
  final String valor;
  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.superficie,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color),
          const SizedBox(height: 12),
          Text(valor,
              style:
                  const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          Text(etiqueta, style: TextStyle(fontSize: 12, color: c.textoSuave)),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.superficie,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(titulo,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(subtitulo,
                  style: TextStyle(fontSize: 12, color: c.textoSuave)),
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
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: color ?? c.texto,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(etiqueta,
                          style:
                              TextStyle(fontSize: 12, color: c.textoSuave)),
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
