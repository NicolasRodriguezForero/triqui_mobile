# Arquitectura

Cómo está organizado el código de la app hoy.

Actualizado: 2026-12-02

## Capas

```text
lib/
├── main.dart                 # arranque: AdMob, Provider y la app
├── app/
│   ├── app.dart              # MaterialApp (tema, pantalla inicial)
│   └── theme/                # ThemeProvider: tema claro y oscuro
├── core/                     # servicios compartidos por todos los juegos
│   ├── ads/ad_helper.dart    # IDs de AdMob (prueba en debug, reales en release)
│   ├── audio/                # efectos de sonido
│   └── storage/              # estadísticas en shared_preferences
├── features/
│   └── home/                 # pantalla de inicio y estadísticas
└── games/
    └── triqui/
        ├── logica/           # reglas en Dart puro (sin Flutter)
        └── ui/               # pantalla de la partida
test/
└── games/triqui/             # tests de la lógica
```

## Reglas

- **Cada juego vive en `lib/games/<juego>/`**, con `logica/` y `ui/` separados.
- **La lógica no importa Flutter.** Así se prueba con tests rápidos y la UI solo pinta el estado y llama a la lógica.
- **Lo que comparten varios juegos va en `core/`** (anuncios, audio, almacenamiento) o, si es interfaz, en `lib/shared/widgets/`.
- **Un juego no importa archivos de otro juego.**

## Anuncios

| Situación | IDs de AdMob |
| --- | --- |
| `flutter run` (debug y profile) | IDs de prueba públicos de Google |
| `flutter build … --release` | IDs reales de la cuenta |

El ID de la aplicación de AdMob está en `android/app/src/main/AndroidManifest.xml`.

Al terminar una partida se espera 1 segundo y se muestra un intersticial. Esa espera se cancela si se reinicia la partida o se sale de la pantalla.

## Versión

La versión se define **solo** en `pubspec.yaml` (`version: nombre+código`). Gradle la toma de ahí (`flutter.versionName` y `flutter.versionCode`).

## Android

- `applicationId`: `com.gizmodev.triqui`. **No cambiarlo**: Play Store lo trataría como otra app.
- `namespace` y paquete de `MainActivity`: `com.gizmodev.triqui`.
