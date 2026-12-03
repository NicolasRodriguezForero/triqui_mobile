import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/theme/theme_provider.dart';
import 'core/audio/sound_helper.dart';

// Punto de entrada de la aplicación
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  await SoundHelper.cargarPreferencia();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const FocuzzleApp(),
    ),
  );
}
