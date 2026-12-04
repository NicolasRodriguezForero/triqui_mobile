import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triqui_flutter/app/app.dart';
import 'package:triqui_flutter/core/progreso/progreso_jugador.dart';
import 'package:triqui_flutter/games/registro.dart';
import 'package:triqui_flutter/shared/widgets/tarjeta_juego.dart';

// Tarjeta del catálogo de un juego (el nombre "Triqui" también sale en el título)
Finder tarjeta(String nombre) => find.widgetWithText(TarjetaJuego, nombre);

Finder get listaInicio => find.byType(Scrollable).first;

Future<void> abrirApp(WidgetTester tester) async {
  // Pantalla de teléfono (la de prueba por defecto es 800x600, muy baja)
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const FocuzzleApp());
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('el inicio muestra el reto y todos los juegos', (tester) async {
    await abrirApp(tester);

    expect(find.text('Reto del día'), findsOneWidget);
    for (final juego in juegos) {
      await tester.scrollUntilVisible(tarjeta(juego.nombre), 100,
          scrollable: listaInicio);
      expect(tarjeta(juego.nombre), findsOneWidget);
    }
  });

  testWidgets('un juego que no está listo avisa que llega pronto',
      (tester) async {
    await abrirApp(tester);
    final proximo = juegos.firstWhere((j) => !j.disponible);

    await tester.scrollUntilVisible(tarjeta(proximo.nombre), 100,
        scrollable: listaInicio);
    await tester.tap(tarjeta(proximo.nombre));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('${proximo.nombre} llega muy pronto'), findsOneWidget);
  });

  testWidgets('la navegación inferior abre estadísticas y ajustes',
      (tester) async {
    await abrirApp(tester);

    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Contra la IA'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Sonido'), findsOneWidget);
  });

  testWidgets('el inicio muestra al jugador en nivel 1 sin monedas',
      (tester) async {
    await abrirApp(tester);

    expect(find.text('Jugador'), findsOneWidget);
    expect(find.text('Nivel 1'), findsOneWidget);
    expect(find.text('0 / 100 XP'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^0 monedas')), findsOneWidget);
  });

  testWidgets('reclamar el premio diario suma monedas y lo oculta',
      (tester) async {
    await abrirApp(tester);
    expect(find.text('Premio diario'), findsOneWidget);

    await tester.tap(find.text('Premio diario'));
    // Un cuadro para empezar a subir la hoja y otro para terminar
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Reclamar +10'));
    // Guardar el premio es asíncrono: un cuadro para guardarlo y otro para pintarlo
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Ganaste 10 monedas'), findsOneWidget);

    // Cerrar la hoja: la tarjeta del premio ya no está y hay 10 monedas
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Premio diario'), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'^10 monedas')), findsOneWidget);
    expect((await ProgresoJugador.cargar()).monedas, 10);
  });

  testWidgets('el perfil cambia de apodo y avatar y se guarda', (tester) async {
    await abrirApp(tester);

    await tester.tap(find.text('Jugador'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Gizmo  ');
    await tester.tap(find.bySemanticsLabel('Avatar 4'));
    await tester.pump();
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Gizmo'), findsOneWidget);
    final perfil = await ProgresoJugador.cargarPerfil();
    expect(perfil.apodo, 'Gizmo');
    expect(perfil.avatar, 3);
  });
}
