import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_helper.dart';
import 'regla_descanso.dart';

// Anuncio de pantalla completa de toda la app. Se precarga al abrir la app y
// solo se muestra en los descansos (ver ReglaDescanso).
class Intersticial {
  static ReglaDescanso _regla = ReglaDescanso(inicio: DateTime.now());
  static InterstitialAd? _anuncio;
  static bool _cargando = false;
  static bool _mostrando = false;

  // Al abrir la app: empieza a contar los 3 minutos y precarga el anuncio
  static void iniciar() {
    _regla = ReglaDescanso(inicio: DateTime.now());
    _precargar();
  }

  // La partida que acaba de terminar dejó un logro: el próximo descanso va
  // sin anuncio, para no tapar la celebración
  static void marcarLogro() => _regla.marcarLogro();

  // Un descanso: si toca y hay anuncio cargado, lo muestra y termina cuando la
  // persona lo cierra. Si no, termina enseguida. Después se sigue con lo que
  // la persona eligió (revancha, otro juego…).
  static Future<void> descanso() async {
    if (!AdHelper.disponibles || _mostrando) return;
    final ahora = DateTime.now();
    if (!_regla.tocaAnuncio(ahora)) return;

    final anuncio = _anuncio;
    if (anuncio == null) {
      // No cargó a tiempo: se intenta en el próximo descanso
      _precargar();
      return;
    }
    _anuncio = null;
    _mostrando = true;
    final cerrado = Completer<void>();

    void terminar(InterstitialAd ad) {
      ad.dispose();
      _mostrando = false;
      _precargar();
      if (!cerrado.isCompleted) cerrado.complete();
    }

    anuncio.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) =>
          _regla.registrarAnuncio(DateTime.now()),
      onAdDismissedFullScreenContent: terminar,
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Error al mostrar intersticial: $error');
        terminar(ad);
      },
    );
    await anuncio.show();
    return cerrado.future;
  }

  static void _precargar() {
    if (!AdHelper.disponibles || _cargando || _anuncio != null) return;
    _cargando = true;
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _cargando = false;
          _anuncio = ad;
        },
        onAdFailedToLoad: (error) {
          _cargando = false;
          debugPrint('Error al cargar intersticial: $error');
        },
      ),
    );
  }
}
