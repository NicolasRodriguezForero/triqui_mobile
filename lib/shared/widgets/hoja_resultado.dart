import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';
import '../../app/theme/tema_app.dart';
import 'celebracion.dart';
import 'pieza_3d.dart';

enum AccionResultado { revancha, salir }

// Hoja inferior con el resultado de una partida. La pueden usar todos los juegos.
// Con [celebrar] el icono brilla y cae confeti dentro de la hoja; [logro] es
// un mensaje destacado extra (por ejemplo, "¡Reto del día completado!").
Future<AccionResultado?> mostrarHojaResultado(
  BuildContext context, {
  required String titulo,
  required String subtitulo,
  required IconData icono,
  required Tono tono,
  List<(String, String)> metricas = const [],
  bool celebrar = false,
  String? logro,
}) {
  return showModalBottomSheet<AccionResultado>(
    context: context,
    // Deja crecer la hoja más allá de 9/16 de la pantalla cuando hay celebración
    isScrollControlled: true,
    builder: (context) {
      final c = context.colores;
      final sinAnimaciones =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;

      final iconoPieza = Pieza3D(
        tono: tono,
        radio: 24,
        profundidad: 6,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Icon(icono, size: 40),
        ),
      );

      final contenido = Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            celebrar
                ? Resplandor(color: tono.color, tamano: 170, child: iconoPieza)
                : iconoPieza,
            const SizedBox(height: 12),
            Text(titulo,
                style: const TextStyle(
                    fontFamily: fuenteTitulos,
                    fontSize: 30,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(subtitulo,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textoSuave, fontSize: 15)),
            if (logro != null) ...[
              const SizedBox(height: 14),
              Pieza3D(
                tono: Paleta.ambar,
                radio: 99,
                profundidad: 3,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded, size: 20),
                    const SizedBox(width: 6),
                    // Flexible: con letra grande el texto pasa a otra línea
                    Flexible(
                      child: Text(logro,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontFamily: fuenteTitulos,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ],
            if (metricas.isNotEmpty) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  for (final (etiqueta, valor) in metricas)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: c.sombraSuperficie,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Text(valor,
                                style: const TextStyle(
                                    fontFamily: fuenteTitulos,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700)),
                            Text(etiqueta,
                                style: TextStyle(
                                    fontSize: 12.5, color: c.textoSuave)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Boton3D(
              texto: 'Revancha',
              icono: Icons.replay_rounded,
              tono: tono,
              onPressed: () => Navigator.pop(context, AccionResultado.revancha),
            ),
            const SizedBox(height: 10),
            Boton3D(
              texto: 'Otro juego',
              icono: Icons.grid_view_rounded,
              alto: 48,
              onPressed: () => Navigator.pop(context, AccionResultado.salir),
            ),
          ],
        ),
      );

      // Con scroll por si la pantalla es muy baja
      return SafeArea(
        child: SingleChildScrollView(
          child: Stack(
            children: [
              contenido,
              if (celebrar && !sinAnimaciones)
                const Positioned.fill(
                  child: IgnorePointer(
                    child: ConfetiAnimado(cantidad: 60, destello: false),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
