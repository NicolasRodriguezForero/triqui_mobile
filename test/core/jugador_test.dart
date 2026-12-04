import 'package:flutter_test/flutter_test.dart';
import 'package:triqui_flutter/core/progreso/jugador.dart';

void main() {
  final lunes = DateTime(2026, 12, 7, 10);
  DateTime dia(int n) => DateTime(2026, 12, 7 + n, 10);

  group('Nivel', () {
    test('cada nivel pide 50 de experiencia más que el anterior', () {
      expect(Nivel.xpParaSubir(1), 100);
      expect(Nivel.xpParaSubir(2), 150);
      expect(Nivel.xpParaSubir(3), 200);
    });

    test('el nivel sale de la experiencia total', () {
      expect(Nivel.desdeXp(0), 1);
      expect(Nivel.desdeXp(99), 1);
      expect(Nivel.desdeXp(100), 2);
      expect(Nivel.desdeXp(249), 2);
      expect(Nivel.desdeXp(250), 3);
    });

    test('xpTotalPara es la inversa de desdeXp', () {
      for (var n = 1; n < 30; n++) {
        expect(Nivel.desdeXp(Nivel.xpTotalPara(n)), n);
        expect(Nivel.desdeXp(Nivel.xpTotalPara(n) - 1), n == 1 ? 1 : n - 1);
      }
    });
  });

  group('Experiencia y monedas', () {
    test('un jugador nuevo está en nivel 1 sin monedas', () {
      const j = EstadoJugador();
      expect(j.nivel, 1);
      expect(j.monedas, 0);
      expect(j.xpEnNivel, 0);
      expect(j.xpParaSiguiente, 100);
    });

    test('una partida suma experiencia sin subir de nivel', () {
      final (j, r) = const EstadoJugador().registrarPartida(xp: 30);
      expect(j.xpTotal, 30);
      expect(j.xpEnNivel, 30);
      expect(r.subioNivel, isFalse);
      expect(r.monedas, 0);
    });

    test('subir de nivel da 10 monedas por el nivel nuevo', () {
      final (j, r) = const EstadoJugador(xpTotal: 90).registrarPartida(xp: 30);
      expect(j.nivel, 2);
      expect(j.xpEnNivel, 20);
      expect(r.subioNivel, isTrue);
      expect(r.nivelDespues, 2);
      expect(r.monedasNivel, 20);
      expect(j.monedas, 20);
    });

    test('subir varios niveles de una vez da las monedas de cada uno', () {
      final (j, r) = const EstadoJugador().registrarPartida(xp: 250);
      expect(j.nivel, 3);
      expect(r.monedasNivel, 20 + 30);
    });

    test('completar el reto suma 50 monedas', () {
      final (j, r) = const EstadoJugador(monedas: 5)
          .registrarPartida(xp: 30, retoCompletado: true);
      expect(r.monedasReto, 50);
      expect(j.monedas, 55);
    });
  });

  group('Premio diario', () {
    test('el primer premio es el del día 1', () {
      const j = EstadoJugador();
      expect(j.premioDisponible(lunes), 1);
      final (nuevo, monedas) = j.reclamarPremio(lunes);
      expect(monedas, 10);
      expect(nuevo.monedas, 10);
      expect(nuevo.premioDisponible(lunes), isNull);
    });

    test('no se puede reclamar dos veces el mismo día', () {
      final (j, _) = const EstadoJugador().reclamarPremio(lunes);
      final (otra, monedas) =
          j.reclamarPremio(lunes.add(const Duration(hours: 8)));
      expect(monedas, 0);
      expect(otra.monedas, 10);
    });

    test('días seguidos avanzan el calendario hasta el día 7', () {
      var j = const EstadoJugador();
      final ganadas = <int>[];
      for (var d = 0; d < 7; d++) {
        final (nuevo, monedas) = j.reclamarPremio(dia(d));
        j = nuevo;
        ganadas.add(monedas);
      }
      expect(ganadas, PremioDiario.monedas);
      expect(j.monedas, 220);
    });

    test('después del día 7 empieza otro ciclo', () {
      var j = const EstadoJugador();
      for (var d = 0; d < 7; d++) {
        (j, _) = j.reclamarPremio(dia(d));
      }
      expect(j.premioDisponible(dia(7)), 1);
    });

    test('saltarse un día vuelve al día 1', () {
      var j = const EstadoJugador();
      (j, _) = j.reclamarPremio(dia(0));
      (j, _) = j.reclamarPremio(dia(1));
      expect(j.premioDisponible(dia(2)), 3);
      expect(j.premioDisponible(dia(3)), 1);
      expect(j.diasReclamados(dia(3)), 0);
    });

    test('los días reclamados se ven antes y después de reclamar', () {
      var j = const EstadoJugador();
      (j, _) = j.reclamarPremio(dia(0));
      expect(j.diasReclamados(dia(0)), 1);
      expect(j.diasReclamados(dia(1)), 1);
      (j, _) = j.reclamarPremio(dia(1));
      expect(j.diasReclamados(dia(1)), 2);
    });
  });

  test('el estado se guarda y se recupera igual', () {
    final (j, _) =
        const EstadoJugador(xpTotal: 320, monedas: 75).reclamarPremio(lunes);
    final copia = EstadoJugador.desdeMapa(j.aMapa());
    expect(copia.aMapa(), j.aMapa());
  });
}
