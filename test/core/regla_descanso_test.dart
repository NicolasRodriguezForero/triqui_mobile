import 'package:flutter_test/flutter_test.dart';
import 'package:triqui_flutter/core/ads/regla_descanso.dart';

void main() {
  final inicio = DateTime(2026, 12, 7, 10);
  DateTime mas(int segundos) => inicio.add(Duration(seconds: segundos));

  test('no hay anuncio en los primeros 3 minutos de uso', () {
    final regla = ReglaDescanso(inicio: inicio);
    expect(regla.tocaAnuncio(mas(30)), isFalse);
    expect(regla.tocaAnuncio(mas(179)), isFalse);
  });

  test('a los 3 minutos el descanso ya lleva anuncio', () {
    final regla = ReglaDescanso(inicio: inicio);
    expect(regla.tocaAnuncio(mas(180)), isTrue);
  });

  test('después de un anuncio hay que esperar otros 3 minutos', () {
    final regla = ReglaDescanso(inicio: inicio);
    regla.registrarAnuncio(mas(200));
    expect(regla.tocaAnuncio(mas(260)), isFalse);
    expect(regla.tocaAnuncio(mas(379)), isFalse);
    expect(regla.tocaAnuncio(mas(380)), isTrue);
  });

  test('si el anuncio no se mostró, el siguiente descanso lo vuelve a intentar',
      () {
    final regla = ReglaDescanso(inicio: inicio);
    expect(regla.tocaAnuncio(mas(200)), isTrue);
    // No se llamó a registrarAnuncio (por ejemplo, no había cargado)
    expect(regla.tocaAnuncio(mas(230)), isTrue);
  });

  test('el descanso después de un logro va sin anuncio', () {
    final regla = ReglaDescanso(inicio: inicio);
    regla.marcarLogro();
    expect(regla.tocaAnuncio(mas(400)), isFalse);
    // El siguiente descanso sí
    expect(regla.tocaAnuncio(mas(420)), isTrue);
  });

  test('el logro se respeta aunque aún no hayan pasado los 3 minutos', () {
    final regla = ReglaDescanso(inicio: inicio);
    regla.marcarLogro();
    expect(regla.tocaAnuncio(mas(60)), isFalse);
    expect(regla.tocaAnuncio(mas(200)), isTrue);
  });
}
