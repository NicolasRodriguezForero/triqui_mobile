import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import '../../core/progreso/progreso_diario.dart';
import '../../games/registro.dart';
import '../../shared/widgets/logo_focuzzle.dart';
import '../../shared/widgets/pieza_3d.dart';
import '../../shared/widgets/tarjeta_juego.dart';

// Pestaña de inicio: logo con la barra de estado (racha; nivel y monedas
// llegan en la fase 2), reto del día y catálogo de juegos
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
                            style: TextStyle(
                                color: c.textoSuave,
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                        const LogoFocuzzle(),
                      ],
                    ),
                  ),
                  ChipEstado(
                    icono: Icons.local_fire_department_rounded,
                    texto: '$racha',
                    tono: racha > 0 ? Paleta.ambar : c.neutro,
                    descripcion: racha == 1
                        ? 'Racha: 1 día seguido jugando'
                        : 'Racha: $racha días seguidos jugando',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _TarjetaReto(progreso: progreso, ahora: ahora),
              const SizedBox(height: 28),
              Text('Juegos', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.0,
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

// Pastilla 3D de la barra de estado del inicio (racha, y luego nivel y monedas)
class ChipEstado extends StatelessWidget {
  const ChipEstado({
    super.key,
    required this.icono,
    required this.texto,
    required this.tono,
    required this.descripcion,
  });

  final IconData icono;
  final String texto;
  final Tono tono;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: descripcion,
      child: Semantics(
        label: descripcion,
        excludeSemantics: true,
        child: Pieza3D(
          tono: tono,
          radio: 99,
          profundidad: 3,
          padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, size: 20),
              const SizedBox(width: 4),
              Text(
                texto,
                style: const TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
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
    const tono = Paleta.violeta;
    final texto = tono.sobre;

    return Pieza3D(
      tono: tono,
      radio: 24,
      profundidad: 6,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Reto del día',
                  style: TextStyle(
                      fontFamily: fuenteTitulos,
                      color: texto.withValues(alpha: 0.85),
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              if (completo)
                Icon(Icons.verified_rounded,
                    color: Paleta.ambar.color, size: 24),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Gánale $meta partidas de Triqui a la IA',
            style: TextStyle(
                fontFamily: fuenteTitulos,
                color: texto,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.15),
          ),
          const SizedBox(height: 14),
          _BarraProgreso(valor: hechas / meta, tono: tono),
          const SizedBox(height: 8),
          Text(
            completo ? '¡Reto completado!' : '$hechas de $meta',
            style: TextStyle(
                fontFamily: fuenteTitulos,
                color: texto,
                fontSize: 14,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// Barra de progreso gruesa: canaleta hundida con relleno ámbar
class _BarraProgreso extends StatelessWidget {
  const _BarraProgreso({required this.valor, required this.tono});

  final double valor;
  final Tono tono;

  @override
  Widget build(BuildContext context) {
    const relleno = Paleta.ambar;
    return Container(
      height: 16,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tono.sombra,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
          widthFactor: valor.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              // Franja inferior más oscura para darle volumen al relleno
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  relleno.color,
                  relleno.color,
                  relleno.sombra,
                  relleno.sombra,
                ],
                stops: const [0, 0.65, 0.65, 1],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
