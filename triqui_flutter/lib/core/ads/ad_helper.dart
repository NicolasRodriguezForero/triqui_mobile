import 'dart:io';

import 'package:flutter/foundation.dart';

// IDs de bloques de anuncios de AdMob.
// En debug se usan los IDs de prueba públicos de Google, para no servir
// anuncios reales mientras se desarrolla (tocarlos puede sancionar la cuenta).
class AdHelper {
  static const String _bannerPrueba = 'ca-app-pub-3940256099942544/6300978111';
  static const String _intersticialPrueba =
      'ca-app-pub-3940256099942544/1033173712';

  static const String _bannerReal = 'ca-app-pub-3677224488014449/2576284102';
  static const String _intersticialReal =
      'ca-app-pub-3677224488014449/2141988074';

  static String get bannerAdUnitId {
    _verificarPlataforma();
    return kReleaseMode ? _bannerReal : _bannerPrueba;
  }

  static String get interstitialAdUnitId {
    _verificarPlataforma();
    return kReleaseMode ? _intersticialReal : _intersticialPrueba;
  }

  static void _verificarPlataforma() {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Plataforma no soportada');
    }
  }
}
