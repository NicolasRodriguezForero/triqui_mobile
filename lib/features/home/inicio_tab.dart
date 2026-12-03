import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../core/progreso/progreso_diario.dart';
import '../../games/registro.dart';
import '../../shared/widgets/tarjeta_juego.dart';

// Pestaña de inicio: racha, reto del día y catálogo de juegos
class InicioTab extends StatelessWidget {
  const InicioTab({
    super.key,
    required this.progreso,
    required this.onAbrirJuego,
  });

  final EstadoProgreso progreso;
  final void Function(JuegoDefinicion juego) onAbrirJuego;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final ahora = DateTime.now();
    final racha = progreso.rachaVigente(ahora);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Juegos rápidos',
                            style: TextStyle(color: c.textoSuave, fontSize: 13)),
                        Text('Mind-Rush',
                            style: Theme.of(context).textTheme.headlineMedium),
                      ],
                    ),
                  ),
                  _ChipRacha(racha: racha),
                ],
              ),
              const SizedBox(height: 20),
              _TarjetaReto(progreso: progreso, ahora: ahora),
              const SizedBox(height: 28),
              Text('Juegos', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            itemCount: juegos.length,
            itemBuilder: (context, i) => TarjetaJuego(
              juego: juegos[i],
              onTap: () => onAbrirJuego(juegos[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChipRacha extends StatelessWidget {
  const _ChipRacha({required this.racha});

  final int racha;

  @override
  Widget build(BuildContext context) {
    final activa = racha > 0;
    final c = context.colores;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    // En modo claro el ámbar puro se lee mal sobre fondo claro
    final ambar = oscuro ? Paleta.ambar : const Color(0xFFB45309);
    final color = activa ? ambar : c.textoSuave;

    return Tooltip(
      message: 'Días seguidos jugando',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: activa ? Paleta.ambar.withValues(alpha: 0.14) : c.superficie,
          borderRadius: BorderRadius.circular(99),
          border: activa ? null : Border.all(color: c.borde),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department_rounded, size: 18, color: color),
            const SizedBox(width: 4),
            Text(
              racha == 1 ? '1 día' : '$racha días',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaReto extends StatelessWidget {
  const _TarjetaReto({required this.progreso, required this.ahora});

  final EstadoProgreso progreso;
  final DateTime ahora;

  @override
  Widget build(BuildContext context) {
    const meta = EstadoProgreso.metaReto;
    final hechas = progreso.victoriasRetoHoy(ahora);
    final completo = progreso.retoCompletado(ahora);
    const texto = Paleta.sobreVioleta;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Paleta.violeta,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Reto del día',
                  style: TextStyle(
                      color: texto.withValues(alpha: 0.8), fontSize: 13)),
              const Spacer(),
              if (completo)
                const Icon(Icons.check_circle_rounded, color: texto, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Gánale $meta partidas de Triqui a la IA',
            style: TextStyle(
                color: texto, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: hechas / meta,
              minHeight: 8,
              backgroundColor: texto.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation(texto),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            completo ? '¡Reto completado!' : '$hechas de $meta',
            style: const TextStyle(color: texto, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
