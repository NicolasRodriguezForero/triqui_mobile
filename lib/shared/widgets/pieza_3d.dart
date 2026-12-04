import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';

// Base del estilo "Juguete 3D": una pieza con una sombra inferior del mismo
// color más oscuro. Si se puede tocar, se hunde al presionarla.
class Pieza3D extends StatefulWidget {
  const Pieza3D({
    super.key,
    required this.tono,
    required this.child,
    this.onTap,
    this.radio = 20,
    this.profundidad = 5,
    this.padding = EdgeInsets.zero,
    this.vibrar = true,
    this.semantica,
  });

  final Tono tono;
  final Widget child;
  final VoidCallback? onTap;
  final double radio;
  final double profundidad;
  final EdgeInsetsGeometry padding;
  final bool vibrar;
  // Texto para lectores de pantalla cuando la pieza es un botón
  final String? semantica;

  @override
  State<Pieza3D> createState() => _Pieza3DState();
}

class _Pieza3DState extends State<Pieza3D> {
  bool _hundida = false;

  bool get _tocable => widget.onTap != null;

  void _cambiar(bool hundida) {
    if (_hundida != hundida) setState(() => _hundida = hundida);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profundidad;
    final hundida = _hundida && _tocable;
    final radio = BorderRadius.circular(widget.radio);

    final pieza = AnimatedContainer(
      duration: const Duration(milliseconds: 70),
      curve: Curves.easeOut,
      // La pieza baja lo mismo que mide la sombra, así no se mueve lo de alrededor
      margin: EdgeInsets.only(top: hundida ? p : 0, bottom: hundida ? 0 : p),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.tono.color,
        borderRadius: radio,
        boxShadow: [
          BoxShadow(
            color: widget.tono.sombra,
            offset: Offset(0, hundida ? 0 : p),
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: widget.tono.sobre),
        child: IconTheme.merge(
          data: IconThemeData(color: widget.tono.sobre),
          child: widget.child,
        ),
      ),
    );

    if (!_tocable) return pieza;

    return Semantics(
      button: true,
      label: widget.semantica,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _cambiar(true),
        onTapUp: (_) => _cambiar(false),
        onTapCancel: () => _cambiar(false),
        onTap: () {
          if (widget.vibrar) HapticFeedback.lightImpact();
          widget.onTap!();
        },
        child: pieza,
      ),
    );
  }
}

// Botón grueso del estilo "Juguete 3D". Sin onPressed se ve apagado.
class Boton3D extends StatelessWidget {
  const Boton3D({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
    this.tono,
    this.alto = 54,
  });

  final String texto;
  final VoidCallback? onPressed;
  final IconData? icono;
  // Sin tono, usa el neutro de la superficie
  final Tono? tono;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final activo = onPressed != null;
    final tonoFinal = activo
        ? (tono ?? c.neutro)
        : Tono(c.superficie, c.sombraSuperficie, c.textoSuave);

    return Pieza3D(
      tono: tonoFinal,
      onTap: onPressed,
      radio: 18,
      child: SizedBox(
        height: alto,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 22),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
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
