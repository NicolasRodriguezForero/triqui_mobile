import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/colores.dart';

// Celebraciones del estilo "Juguete 3D": confeti, destello y vibración.
// Se usan solo en momentos especiales (ganar, completar el reto y, desde la
// fase 2, subir de nivel), para que la interfaz no se vea recargada.
class Celebracion {
  // Vibra y lanza confeti sobre toda la pantalla. Con [grande] el confeti es
  // más abundante y la vibración más larga (por ejemplo, al completar el reto).
  static void mostrar(BuildContext context, {bool grande = false}) {
    vibrar(grande: grande);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    late final OverlayEntry entrada;
    entrada = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: ConfetiAnimado(
          cantidad: grande ? 160 : 90,
          onTerminar: () {
            if (entrada.mounted) entrada.remove();
          },
        ),
      ),
    );
    overlay.insert(entrada);
  }

  // Patrón de vibración de celebración: un golpe fuerte y uno o dos suaves
  static Future<void> vibrar({bool grande = false}) async {
    HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 130));
    HapticFeedback.mediumImpact();
    if (!grande) return;
    await Future<void>.delayed(const Duration(milliseconds: 130));
    HapticFeedback.heavyImpact();
  }
}

// Cada papelito sale disparado desde el centro en una dirección al azar
// (un poco hacia arriba) y luego cae por la gravedad.
class _Particula {
  factory _Particula(Random r) {
    final angulo = r.nextDouble() * pi * 2;
    final fuerza = 0.25 + r.nextDouble() * 0.55;
    return _Particula._(
      r,
      velocidadX: cos(angulo) * fuerza * 0.8,
      velocidadY: sin(angulo) * fuerza - 0.55,
    );
  }

  _Particula._(Random r, {required this.velocidadX, required this.velocidadY})
      : x = 0.5 + (r.nextDouble() - 0.5) * 0.1,
        retraso = r.nextDouble() * 0.08,
        giro = (r.nextDouble() - 0.5) * 14,
        fase = r.nextDouble() * pi * 2,
        ancho = 6 + r.nextDouble() * 6,
        alto = 4 + r.nextDouble() * 6,
        redonda = r.nextDouble() < 0.3,
        color = Paleta.celebracion[r.nextInt(Paleta.celebracion.length)];

  final double x;
  final double retraso;
  final double velocidadX;
  final double velocidadY;
  final double giro;
  final double fase;
  final double ancho;
  final double alto;
  final bool redonda;
  final Color color;
}

// Confeti que cae desde arriba con un destello al centro. Ocupa todo el
// espacio que le den; se puede usar en un Stack o en una capa (Overlay).
class ConfetiAnimado extends StatefulWidget {
  const ConfetiAnimado({
    super.key,
    this.cantidad = 90,
    this.duracion = const Duration(milliseconds: 2400),
    this.destello = true,
    this.onTerminar,
  });

  final int cantidad;
  final Duration duracion;
  final bool destello;
  final VoidCallback? onTerminar;

  @override
  State<ConfetiAnimado> createState() => _ConfetiAnimadoState();
}

class _ConfetiAnimadoState extends State<ConfetiAnimado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _control;
  late final List<_Particula> _particulas;

  @override
  void initState() {
    super.initState();
    final r = Random();
    _particulas = List.generate(widget.cantidad, (_) => _Particula(r));
    _control = AnimationController(vsync: this, duration: widget.duracion)
      ..addStatusListener((estado) {
        if (estado == AnimationStatus.completed) widget.onTerminar?.call();
      })
      ..forward();
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfetiPainter(
          progreso: _control,
          particulas: _particulas,
          destello: widget.destello,
        ),
      ),
    );
  }
}

class _ConfetiPainter extends CustomPainter {
  _ConfetiPainter({
    required this.progreso,
    required this.particulas,
    required this.destello,
  }) : super(repaint: progreso);

  final Animation<double> progreso;
  final List<_Particula> particulas;
  final bool destello;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progreso.value;

    // Destello: un resplandor que se abre al centro y se apaga rápido
    if (destello && t < 0.45) {
      final d = t / 0.45;
      final centro = Offset(size.width / 2, size.height * 0.4);
      final radio = size.shortestSide * (0.25 + d * 0.6);
      final opacidad = (1 - d) * 0.55;
      canvas.drawCircle(
        centro,
        radio,
        Paint()
          ..shader = RadialGradient(colors: [
            Paleta.ambar.color.withValues(alpha: opacidad),
            Paleta.violeta.color.withValues(alpha: opacidad * 0.5),
            Colors.transparent,
          ], stops: const [
            0,
            0.45,
            1
          ]).createShader(Rect.fromCircle(center: centro, radius: radio)),
      );
    }

    final pintura = Paint();
    for (final p in particulas) {
      final tp = ((t - p.retraso) / (1 - p.retraso)).clamp(0.0, 1.0);
      if (tp <= 0) continue;
      // Estallido con freno del aire, caída con gravedad y vaivén de papel
      final avance = tp * (1 - 0.45 * tp);
      final y = 0.38 + p.velocidadY * avance + 1.3 * tp * tp;
      final x = p.x + p.velocidadX * avance + sin(tp * 9 + p.fase) * 0.015;
      final opacidad = tp > 0.75 ? (1 - tp) / 0.25 : 1.0;

      pintura.color = p.color.withValues(alpha: opacidad);
      canvas.save();
      canvas.translate(x * size.width, y * size.height);
      canvas.rotate(p.fase + p.giro * tp);
      if (p.redonda) {
        canvas.drawCircle(Offset.zero, p.alto / 2, pintura);
      } else {
        // Se achica en un eje para simular que el papel gira en 3D
        final ancho = p.ancho * cos(tp * 12 + p.fase).abs().clamp(0.2, 1.0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: ancho, height: p.alto),
            const Radius.circular(1.5),
          ),
          pintura,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfetiPainter old) => false;
}

// Resplandor que late detrás de un icono o insignia en una celebración
class Resplandor extends StatefulWidget {
  const Resplandor({
    super.key,
    required this.color,
    required this.child,
    this.tamano = 120,
  });

  final Color color;
  final Widget child;
  final double tamano;

  @override
  State<Resplandor> createState() => _ResplandorState();
}

class _ResplandorState extends State<Resplandor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sinAnimaciones =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (sinAnimaciones) {
      _control.value = 0.5;
    } else if (!_control.isAnimating) {
      _control.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.tamano,
      height: widget.tamano,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _control,
            builder: (context, _) {
              final v = Curves.easeInOut.transform(_control.value);
              return Container(
                width: widget.tamano * (0.75 + v * 0.25),
                height: widget.tamano * (0.75 + v * 0.25),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    widget.color.withValues(alpha: 0.75 + v * 0.25),
                    widget.color.withValues(alpha: 0.3 + v * 0.1),
                    widget.color.withValues(alpha: 0),
                  ], stops: const [
                    0,
                    0.45,
                    1
                  ]),
                ),
              );
            },
          ),
          widget.child,
        ],
      ),
    );
  }
}
