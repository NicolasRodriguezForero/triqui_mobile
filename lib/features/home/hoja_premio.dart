import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import '../../core/progreso/jugador.dart';
import '../../shared/widgets/celebracion.dart';
import '../../shared/widgets/pieza_3d.dart';

// Hoja del premio diario: calendario de 7 días y botón para reclamar el de hoy.
// [onReclamar] guarda el premio y devuelve el estado nuevo y las monedas.
Future<void> mostrarHojaPremio(
  BuildContext context, {
  required EstadoJugador jugador,
  required Future<(EstadoJugador, int)> Function() onReclamar,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _HojaPremio(jugador: jugador, onReclamar: onReclamar),
  );
}

class _HojaPremio extends StatefulWidget {
  const _HojaPremio({required this.jugador, required this.onReclamar});

  final EstadoJugador jugador;
  final Future<(EstadoJugador, int)> Function() onReclamar;

  @override
  State<_HojaPremio> createState() => _HojaPremioState();
}

class _HojaPremioState extends State<_HojaPremio> {
  late EstadoJugador _jugador = widget.jugador;
  int _ganadas = 0;
  bool _reclamando = false;

  Future<void> _reclamar() async {
    if (_reclamando) return;
    setState(() => _reclamando = true);
    final (nuevo, monedas) = await widget.onReclamar();
    if (!mounted) return;
    setState(() {
      _jugador = nuevo;
      _ganadas = monedas;
      _reclamando = false;
    });
    if (monedas > 0) Celebracion.vibrar();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final ahora = DateTime.now();
    final disponible = _jugador.premioDisponible(ahora);
    final reclamados = _jugador.diasReclamados(ahora);
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final contenido = Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Premio diario',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Vuelve cada día: si te saltas uno, empiezas en el día 1',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textoSuave),
          ),
          const SizedBox(height: 18),
          // Días 1 a 6 en dos filas de tres y el día 7, el más grande, abajo
          for (final fila in const [
            [1, 2, 3],
            [4, 5, 6],
          ]) ...[
            Row(
              children: [
                for (final d in fila)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: _Dia(
                        dia: d,
                        reclamado: d <= reclamados,
                        hoy: d == disponible,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          // A lo ancho: el día 7 es el premio grande
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: SizedBox(
              width: double.infinity,
              child: _Dia(
                dia: 7,
                reclamado: 7 <= reclamados,
                hoy: disponible == 7,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (disponible != null)
            Boton3D(
              texto: 'Reclamar +${PremioDiario.monedas[disponible - 1]}',
              icono: Icons.redeem_rounded,
              tono: Paleta.ambar,
              onPressed: _reclamando ? null : _reclamar,
            )
          else
            Text(
              _ganadas > 0
                  ? '¡Ganaste $_ganadas monedas! Vuelve mañana'
                  : 'Ya reclamaste el premio de hoy. Vuelve mañana',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: fuenteTitulos,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        child: Stack(
          children: [
            contenido,
            if (_ganadas > 0 && !sinAnimaciones)
              const Positioned.fill(
                child: IgnorePointer(child: ConfetiAnimado(cantidad: 70)),
              ),
          ],
        ),
      ),
    );
  }
}

// Un día del calendario: reclamado (turquesa con visto), hoy (ámbar) o pendiente
class _Dia extends StatelessWidget {
  const _Dia({required this.dia, required this.reclamado, required this.hoy});

  final int dia;
  final bool reclamado;
  final bool hoy;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final tono = reclamado
        ? Paleta.turquesa
        : hoy
            ? Paleta.ambar
            : c.plano;
    final monedas = PremioDiario.monedas[dia - 1];
    final estado = reclamado
        ? 'reclamado'
        : hoy
            ? 'disponible hoy'
            : 'pendiente';

    return Semantics(
      label: 'Día $dia, $monedas monedas, $estado',
      excludeSemantics: true,
      child: Pieza3D(
        tono: tono,
        radio: 18,
        profundidad: 4,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text('Día $dia',
                style: TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: reclamado || hoy ? tono.sobre : c.textoSuave)),
            const SizedBox(height: 2),
            Icon(
              reclamado ? Icons.check_circle_rounded : Icons.paid_rounded,
              size: dia == 7 ? 34 : 26,
              color: reclamado || hoy ? tono.sobre : Paleta.ambar.color,
            ),
            Text('$monedas',
                style: const TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
