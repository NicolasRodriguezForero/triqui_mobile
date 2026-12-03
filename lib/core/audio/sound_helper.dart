import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Efectos de sonido de la app. Se pueden apagar desde Ajustes.
class SoundHelper {
  static const _clave = 'sonido_activo';

  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _activo = true;

  static bool get activo => _activo;

  // Carga la preferencia guardada (llamar al arrancar la app)
  static Future<void> cargarPreferencia() async {
    final prefs = await SharedPreferences.getInstance();
    _activo = prefs.getBool(_clave) ?? true;
  }

  static Future<void> cambiarActivo(bool activo) async {
    _activo = activo;
    if (!activo) await stopAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_clave, activo);
  }

  static Future<void> playVictory() => _reproducir('sounds/victory.mp3');
  static Future<void> playDraw() => _reproducir('sounds/draw.mp3');
  static Future<void> playClick() => _reproducir('sounds/click.mp3');

  static Future<void> stopAll() async {
    await _audioPlayer.stop();
  }

  static Future<void> _reproducir(String ruta) async {
    if (!_activo) return;
    try {
      await _audioPlayer.play(AssetSource(ruta));
    } catch (e) {
      debugPrint('Error reproduciendo $ruta: $e');
    }
  }
}
