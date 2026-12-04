import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';

// Una opción del selector
class OpcionSelector<T> {
  const OpcionSelector(this.valor, this.texto, {this.icono});

  final T valor;
  final String texto;
  final IconData? icono;
}

// Selector de opciones en una canaleta hundida: la elegida sale como una
// pieza 3D del color del tono.
class SelectorJuguete<T> extends StatelessWidget {
  const SelectorJuguete({
    super.key,
    required this.opciones,
    required this.valor,
    required this.onCambio,
    this.tono = Paleta.violeta,
  });

  final List<OpcionSelector<T>> opciones;
  final T valor;
  final ValueChanged<T> onCambio;
  final Tono tono;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.sombraSuperficie,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final opcion in opciones)
            Expanded(
              child: _Segmento(
                opcion: opcion,
                elegida: opcion.valor == valor,
                tono: tono,
                onTap: () {
                  if (opcion.valor == valor) return;
                  HapticFeedback.selectionClick();
                  onCambio(opcion.valor);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Segmento extends StatelessWidget {
  const _Segmento({
    required this.opcion,
    required this.elegida,
    required this.tono,
    required this.onTap,
  });

  final OpcionSelector opcion;
  final bool elegida;
  final Tono tono;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final colorTexto = elegida ? tono.sobre : c.textoSuave;

    return Semantics(
      button: true,
      selected: elegida,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          height: 40,
          margin:
              EdgeInsets.only(bottom: elegida ? 3 : 0, top: elegida ? 0 : 3),
          decoration: BoxDecoration(
            color: elegida ? tono.color : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: elegida
                ? [BoxShadow(color: tono.sombra, offset: const Offset(0, 3))]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (opcion.icono != null) ...[
                Icon(opcion.icono, size: 18, color: colorTexto),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  opcion.texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colorTexto,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
