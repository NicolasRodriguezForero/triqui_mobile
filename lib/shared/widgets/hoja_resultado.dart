import 'package:flutter/material.dart';

import '../../app/theme/colores.dart';

enum AccionResultado { revancha, salir }

// Hoja inferior con el resultado de una partida. La pueden usar todos los juegos.
Future<AccionResultado?> mostrarHojaResultado(
  BuildContext context, {
  required String titulo,
  required String subtitulo,
  required IconData icono,
  required Color color,
  required Color colorTexto,
  List<(String, String)> metricas = const [],
}) {
  return showModalBottomSheet<AccionResultado>(
    context: context,
    builder: (context) {
      final c = context.colores;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, color: color, size: 32),
              ),
              const SizedBox(height: 14),
              Text(titulo,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(subtitulo, style: TextStyle(color: c.textoSuave)),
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
                            color: c.fondo,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(valor,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700)),
                              Text(etiqueta,
                                  style: TextStyle(
                                      fontSize: 12, color: c.textoSuave)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: colorTexto,
                ),
                onPressed: () =>
                    Navigator.pop(context, AccionResultado.revancha),
                child: const Text('Revancha'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, AccionResultado.salir),
                child: const Text('Otro juego'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
