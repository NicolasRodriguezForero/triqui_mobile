import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app/app.dart';
import 'app/theme/colores.dart';
import 'core/ads/ad_helper.dart';
import 'core/ads/intersticial.dart';
import 'core/audio/sound_helper.dart';

// Punto de entrada de la aplicación
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Barras del sistema transparentes, con iconos claros sobre el fondo morado
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: ColoresApp.morado.superficie,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  if (AdHelper.disponibles) {
    // Sin esperar, para no atrasar el arranque. Cuando AdMob está listo se
    // precarga el anuncio de pantalla completa para los descansos.
    MobileAds.instance.initialize().then((_) => Intersticial.iniciar());
  }
  await SoundHelper.cargarPreferencia();
  runApp(const FocuzzleApp());
}
