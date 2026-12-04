import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';

// Fondo morado profundo con un patrón sutil de figuras de juego
// (círculos, cruces y cuadrados), en filas alternadas.
class FondoJuguete extends StatelessWidget {
  const FondoJuguete({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return CustomPaint(
      painter: _PatronPainter(fondo: c.fondo, figura: c.fondoPatron),
      child: child,
    );
  }
}

class _PatronPainter extends CustomPainter {
  _PatronPainter({required this.fondo, required this.figura});

  final Color fondo;
  final Color figura;

  static const _paso = 56.0;
  static const _tam = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fondo);

    final trazo = Paint()
      ..color = figura
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    var fila = 0;
    for (var y = _paso / 2; y < size.height + _paso; y += _paso, fila++) {
      // Cada fila se corre media celda para que el patrón no forme columnas
      final desfase = fila.isOdd ? _paso / 2 : 0.0;
      var col = 0;
      for (var x = desfase; x < size.width + _paso; x += _paso, col++) {
        final centro = Offset(x, y);
        switch ((fila + col) % 3) {
          case 0:
            canvas.drawCircle(centro, _tam, trazo);
          case 1:
            canvas.drawLine(centro.translate(-_tam, -_tam),
                centro.translate(_tam, _tam), trazo);
            canvas.drawLine(centro.translate(_tam, -_tam),
                centro.translate(-_tam, _tam), trazo);
          default:
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                    center: centro, width: _tam * 2, height: _tam * 2),
                const Radius.circular(3),
              ),
              trazo,
            );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PatronPainter old) =>
      old.fondo != fondo || old.figura != figura;
}
