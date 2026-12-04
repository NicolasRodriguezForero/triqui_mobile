import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triqui_flutter/app/theme/colores.dart';
import 'package:triqui_flutter/app/theme/tema_app.dart';
import 'package:triqui_flutter/shared/widgets/celebracion.dart';
import 'package:triqui_flutter/shared/widgets/hoja_resultado.dart';
import 'package:triqui_flutter/shared/widgets/pieza_3d.dart';

Widget conTema(Widget hijo) =>
    MaterialApp(theme: construirTema(), home: Scaffold(body: hijo));

void main() {
  testWidgets('Boton3D llama a onPressed al tocarlo', (tester) async {
    var toques = 0;
    await tester.pumpWidget(conTema(
      Boton3D(texto: 'Jugar', onPressed: () => toques++),
    ));

    await tester.tap(find.text('Jugar'));
    expect(toques, 1);
  });

  testWidgets('Boton3D sin onPressed no responde', (tester) async {
    await tester.pumpWidget(conTema(
      const Boton3D(texto: 'Deshacer', onPressed: null),
    ));

    await tester.tap(find.text('Deshacer'), warnIfMissed: false);
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('Deshacer'), findsOneWidget);
  });

  testWidgets('la hoja de resultado celebra y muestra el logro sin desbordarse',
      (tester) async {
    // Pantalla de teléfono (la de prueba por defecto es 800x600)
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    AccionResultado? accion;
    await tester.pumpWidget(conTema(Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          accion = await mostrarHojaResultado(
            context,
            titulo: '¡Ganaste!',
            subtitulo: 'Le ganaste a la IA',
            icono: Icons.emoji_events_rounded,
            tono: Paleta.coral,
            metricas: const [('Racha', '2'), ('Reto', '3/3')],
            celebrar: true,
            experiencia: 30,
            logros: const [
              '¡Reto del día completado!',
              '¡Nivel 2! +20 monedas'
            ],
          );
        },
        child: const Text('abrir'),
      ),
    )));

    await tester.tap(find.text('abrir'));
    // Esperar a que la hoja termine de subir
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('¡Ganaste!'), findsOneWidget);
    expect(find.text('¡Reto del día completado!'), findsOneWidget);
    expect(find.text('¡Nivel 2! +20 monedas'), findsOneWidget);
    expect(find.text('+30 XP'), findsOneWidget);
    expect(find.byType(Resplandor), findsOneWidget);
    expect(find.byType(ConfetiAnimado), findsOneWidget);

    // La fuente de los tests es más ancha: la hoja puede necesitar scroll
    await tester.ensureVisible(find.text('Revancha'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Revancha'));
    // El resplandor late sin parar: no se puede esperar a que todo se detenga
    await tester.pump(const Duration(seconds: 3));
    expect(accion, AccionResultado.revancha);
  });
}
