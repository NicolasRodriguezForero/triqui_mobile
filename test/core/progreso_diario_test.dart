import 'package:flutter_test/flutter_test.dart';
import 'package:triqui_flutter/core/progreso/progreso_diario.dart';

void main() {
  final lunes = DateTime(2026, 12, 7, 10);
  final martes = DateTime(2026, 12, 8, 9);
  final jueves = DateTime(2026, 12, 10, 20);

  group('Racha', () {
    test('la primera partida empieza la racha en 1', () {
      final e = const EstadoProgreso().registrarPartida(lunes, victoria: false);
      expect(e.racha, 1);
      expect(e.rachaVigente(lunes), 1);
    });

    test('varias partidas el mismo día no suben la racha', () {
      final e = const EstadoProgreso()
          .registrarPartida(lunes, victoria: false)
          .registrarPartida(lunes.add(const Duration(hours: 5)),
              victoria: true);
      expect(e.racha, 1);
    });

    test('jugar al día siguiente suma un día', () {
      final e = const EstadoProgreso()
          .registrarPartida(lunes, victoria: false)
          .registrarPartida(martes, victoria: false);
      expect(e.racha, 2);
    });

    test('saltarse un día reinicia la racha', () {
      final e = const EstadoProgreso()
          .registrarPartida(lunes, victoria: false)
          .registrarPartida(martes, victoria: false)
          .registrarPartida(jueves, victoria: false);
      expect(e.racha, 1);
    });

    test('la racha se muestra en 0 si ayer y hoy no se jugó', () {
      final e = const EstadoProgreso()
          .registrarPartida(lunes, victoria: false)
          .registrarPartida(martes, victoria: false);
      expect(e.rachaVigente(martes.add(const Duration(days: 1))), 2);
      expect(e.rachaVigente(jueves), 0);
    });

    test('funciona al cambiar de mes', () {
      final e = const EstadoProgreso()
          .registrarPartida(DateTime(2026, 11, 30), victoria: false)
          .registrarPartida(DateTime(2026, 12, 1), victoria: false);
      expect(e.racha, 2);
    });
  });

  group('Reto del día', () {
    test('cuenta solo las victorias', () {
      final e = const EstadoProgreso()
          .registrarPartida(lunes, victoria: true)
          .registrarPartida(lunes, victoria: false)
          .registrarPartida(lunes, victoria: true);
      expect(e.victoriasRetoHoy(lunes), 2);
      expect(e.retoCompletado(lunes), isFalse);
    });

    test('se completa con la meta y no pasa de ella', () {
      var e = const EstadoProgreso();
      for (var i = 0; i < EstadoProgreso.metaReto + 2; i++) {
        e = e.registrarPartida(lunes, victoria: true);
      }
      expect(e.retoCompletado(lunes), isTrue);
      expect(e.victoriasRetoHoy(lunes), EstadoProgreso.metaReto);
    });

    test('se reinicia al día siguiente', () {
      final e = const EstadoProgreso()
          .registrarPartida(lunes, victoria: true)
          .registrarPartida(lunes, victoria: true);
      expect(e.victoriasRetoHoy(martes), 0);
      final hoy = e.registrarPartida(martes, victoria: true);
      expect(hoy.victoriasRetoHoy(martes), 1);
    });
  });

  test('claveDia usa el formato AAAA-MM-DD', () {
    expect(claveDia(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
  });
}
