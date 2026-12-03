import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triqui_flutter/app/app.dart';
import 'package:triqui_flutter/app/theme/theme_provider.dart';
import 'package:triqui_flutter/games/registro.dart';
import 'package:triqui_flutter/shared/widgets/tarjeta_juego.dart';

// Tarjeta del catálogo de un juego (el nombre "Triqui" también sale en el título)
Finder tarjeta(String nombre) => find.widgetWithText(TarjetaJuego, nombre);

Finder get listaInicio => find.byType(Scrollable).first;

Future<void> abrirApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const FocuzzleApp(),
    ),
  );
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
    expect(find.text('Modo oscuro'), findsOneWidget);
  });
}
