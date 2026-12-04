import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triqui_flutter/core/progreso/perfil.dart';
import 'package:triqui_flutter/core/progreso/progreso_jugador.dart';

void main() {
  group('Apodo', () {
    test('quita espacios sobrantes', () {
      expect(Perfil.limpiarApodo('  Nico   el  rápido '), 'Nico el rápido');
    });

    test('vacío vuelve a "Jugador"', () {
      expect(Perfil.limpiarApodo('   '), 'Jugador');
    });

    test('se corta en 16 caracteres, contando tildes y emojis como uno', () {
      expect(Perfil.limpiarApodo('Maríaaaaaaaaaaaaaaaa'), 'Maríaaaaaaaaaaaa');
      expect(Perfil.limpiarApodo('Maríaaaaaaaaaaaaaaaa').length, 16);
      expect(Perfil.limpiarApodo('🎮' * 20).runes.length, 16);
    });
  });

  test('un avatar fuera de la lista vuelve al primero', () {
    expect(const Perfil().copyWith(avatar: 99).avatar, 0);
    expect(const Perfil().copyWith(avatar: -1).avatar, 0);
    expect(const Perfil().copyWith(avatar: 5).avatar, 5);
  });

  group('Guardado en el teléfono', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('sin datos, el jugador empieza de cero', () async {
      final j = await ProgresoJugador.cargar();
      expect(j.xpTotal, 0);
      expect(j.monedas, 0);
      final p = await ProgresoJugador.cargarPerfil();
      expect(p.apodo, 'Jugador');
      expect(p.avatar, 0);
    });

    test('la experiencia, las monedas y el perfil se conservan', () async {
      await ProgresoJugador.registrarPartida(xp: 120, retoCompletado: true);
      await ProgresoJugador.reclamarPremio();
      await ProgresoJugador.guardarPerfil(
          const Perfil().copyWith(apodo: 'Gizmo', avatar: 3));

      final j = await ProgresoJugador.cargar();
      expect(j.xpTotal, 120);
      expect(j.nivel, 2);
      // 20 por llegar al nivel 2, 50 del reto y 10 del premio del día 1
      expect(j.monedas, 80);
      expect(j.diaPremio, 1);
      final p = await ProgresoJugador.cargarPerfil();
      expect(p.apodo, 'Gizmo');
      expect(p.avatar, 3);
    });
  });
}
