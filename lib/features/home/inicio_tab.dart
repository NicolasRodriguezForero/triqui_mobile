import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import '../../core/progreso/jugador.dart';
import '../../core/progreso/perfil.dart';
import '../../core/progreso/progreso_diario.dart';
import '../../games/registro.dart';
import '../../shared/widgets/avatar.dart';
import '../../shared/widgets/logo_focuzzle.dart';
import '../../shared/widgets/pieza_3d.dart';
import '../../shared/widgets/tarjeta_juego.dart';

// Pestaña de inicio: logo con monedas y racha, tarjeta del jugador (avatar,
// apodo y nivel), premio diario, reto del día y catálogo de juegos
class InicioTab extends StatelessWidget {
  const InicioTab({
    super.key,
    required this.progreso,
    required this.jugador,
    required this.perfil,
    required this.onAbrirJuego,
    required this.onEditarPerfil,
    required this.onAbrirPremio,
  });

  final EstadoProgreso progreso;
  final EstadoJugador jugador;
  final Perfil perfil;
  final void Function(JuegoDefinicion juego) onAbrirJuego;
  final VoidCallback onEditarPerfil;
  final VoidCallback onAbrirPremio;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final ahora = DateTime.now();
    final racha = progreso.rachaVigente(ahora);
    final premio = jugador.premioDisponible(ahora);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: LogoFocuzzle(tamano: 30),
                    ),
                  ),
                  ChipEstado(
                    icono: Icons.paid_rounded,
                    texto: '${jugador.monedas}',
                    tono: Paleta.ambar,
                    descripcion: jugador.monedas == 1
                        ? '1 moneda'
                        : '${jugador.monedas} monedas',
                  ),
                  const SizedBox(width: 8),
                  ChipEstado(
                    icono: Icons.local_fire_department_rounded,
                    texto: '$racha',
                    tono: racha > 0 ? Paleta.coral : c.neutro,
                    descripcion: racha == 1
                        ? 'Racha: 1 día seguido jugando'
                        : 'Racha: $racha días seguidos jugando',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _TarjetaJugador(
                  jugador: jugador, perfil: perfil, onTap: onEditarPerfil),
              if (premio != null) ...[
                const SizedBox(height: 14),
                _TarjetaPremio(dia: premio, onTap: onAbrirPremio),
              ],
              const SizedBox(height: 14),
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
        // Nodo propio: que el lector de pantalla no lo junte con el logo
        container: true,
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
          _BarraProgreso(valor: hechas / meta, fondo: tono.sombra),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                completo ? '¡Reto completado!' : '$hechas de $meta',
                style: TextStyle(
                    fontFamily: fuenteTitulos,
                    color: texto,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Icon(Icons.paid_rounded, size: 18, color: Paleta.ambar.color),
              const SizedBox(width: 3),
              Text(
                '$monedasReto',
                style: TextStyle(
                    fontFamily: fuenteTitulos,
                    color: texto,
                    fontSize: 14,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Barra de progreso gruesa: canaleta hundida con relleno ámbar
class _BarraProgreso extends StatelessWidget {
  const _BarraProgreso({
    required this.valor,
    required this.fondo,
    this.relleno = Paleta.ambar,
    this.alto = 16,
  });

  final double valor;
  final Color fondo;
  final Tono relleno;
  final double alto;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: alto,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: fondo,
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

// Tarjeta del jugador: avatar, apodo, nivel y barra de experiencia.
// Al tocarla se edita el perfil.
class _TarjetaJugador extends StatelessWidget {
  const _TarjetaJugador({
    required this.jugador,
    required this.perfil,
    required this.onTap,
  });

  final EstadoJugador jugador;
  final Perfil perfil;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final xp = jugador.xpEnNivel;
    final meta = jugador.xpParaSiguiente;

    return Pieza3D(
      tono: c.plano,
      radio: 24,
      onTap: onTap,
      semantica: '${perfil.apodo}, nivel ${jugador.nivel}, '
          '$xp de $meta de experiencia. Editar perfil',
      padding: const EdgeInsets.all(12),
      child: ExcludeSemantics(
        child: Row(
          children: [
            AvatarJugador(avatar: perfil.avatar, tamano: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          perfil.apodo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontFamily: fuenteTitulos,
                              fontSize: 20,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.edit_rounded, size: 16, color: c.textoSuave),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        'Nivel ${jugador.nivel}',
                        style: TextStyle(
                            fontFamily: fuenteTitulos,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Paleta.turquesa.color),
                      ),
                      const Spacer(),
                      Text('$xp / $meta XP',
                          style:
                              TextStyle(fontSize: 12.5, color: c.textoSuave)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _BarraProgreso(
                    valor: xp / meta,
                    fondo: c.sombraSuperficie,
                    relleno: Paleta.turquesa,
                    alto: 14,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Aviso de premio diario disponible; abre el calendario
class _TarjetaPremio extends StatelessWidget {
  const _TarjetaPremio({required this.dia, required this.onTap});

  final int dia;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final monedas = PremioDiario.monedas[dia - 1];
    return Pieza3D(
      tono: Paleta.ambar,
      radio: 22,
      onTap: onTap,
      semantica: 'Premio diario disponible: día $dia, $monedas monedas',
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ExcludeSemantics(
        child: Row(
          children: [
            const Icon(Icons.redeem_rounded, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Premio diario',
                      style: TextStyle(
                          fontFamily: fuenteTitulos,
                          fontSize: 18,
                          fontWeight: FontWeight.w700)),
                  Text('Día $dia de ${PremioDiario.dias} · toca para reclamar',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Text('+$monedas',
                style: const TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 22,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
