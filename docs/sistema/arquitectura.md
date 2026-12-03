# Arquitectura

Cómo está organizado el código de Mind-Rush hoy.

Actualizado: 2026-12-02

## Capas

```text
lib/
├── main.dart                   # arranque: AdMob, preferencia de sonido, Provider
├── app/
│   ├── app.dart                # MaterialApp (tema, pantalla inicial)
│   └── theme/
│       ├── colores.dart        # Paleta (acentos) y ColoresApp (superficies y texto)
│       ├── tema_app.dart       # construirTema(): ThemeData claro y oscuro
│       └── theme_provider.dart # modo claro u oscuro guardado (oscuro por defecto)
├── core/                       # servicios compartidos por todos los juegos
│   ├── ads/                    # IDs de AdMob y frecuencia del intersticial
│   ├── audio/                  # efectos de sonido (se pueden apagar)
│   ├── progreso/               # racha de días y reto del día
│   └── storage/                # estadísticas en shared_preferences
├── shared/widgets/             # piezas de interfaz comunes (tarjeta de juego, hoja de resultado)
├── features/
│   ├── home/                   # pantalla principal con navegación inferior y pestaña de inicio
│   ├── estadisticas/
│   └── ajustes/
└── games/
    ├── registro.dart           # catálogo de juegos que muestra el inicio
    └── triqui/
        ├── logica/             # reglas e IA en Dart puro (sin Flutter)
        └── ui/                 # pantalla de partida y tablero
test/                           # misma estructura que lib/
```

## Reglas

- **Cada juego vive en `lib/games/<juego>/`**, con `logica/` y `ui/` separados.
- **La lógica no importa Flutter.** Así se prueba con tests rápidos y la UI solo pinta el estado y llama a la lógica.
- **Un juego nuevo se registra en `games/registro.dart`.** Sin `pantalla`, aparece en el inicio como "Pronto".
- **Lo que comparten varios juegos va en `core/`** (servicios) o en `shared/widgets/` (interfaz).
- **Un juego no importa archivos de otro juego.**
- **Los colores salen del tema:** `context.colores` para superficies y texto, `Paleta` para los acentos. Nada de colores sueltos en las pantallas.

## Diseño

- Oscuro por defecto, con modo claro en Ajustes.
- Cada juego tiene un color de acento (`Paleta`) y su color de texto oscuro para escribir encima.
- En Triqui, X es coral y O es turquesa.

Capturas de referencia en `docs/capturas/`.

## Triqui

- **Modos:** contra la IA (la persona juega con X) o 2 jugadores en el mismo teléfono.
- **IA** (`logica/triqui_ia.dart`): minimax. Fácil elige la mejor jugada el 25 % de las veces, Normal el 70 % y Difícil siempre (no pierde nunca).
- **Revancha:** alterna quién empieza. Cambiar de modo o de dificultad reinicia el marcador de la sesión.
- **Deshacer:** solo durante la partida. Contra la IA deshace también la jugada de la IA.

## Progreso

- **Racha:** días seguidos con al menos una partida terminada. Se muestra en 0 si ayer y hoy no se jugó.
- **Reto del día:** ganarle 3 partidas de Triqui a la IA. Se reinicia cada día.

## Anuncios

| Situación | IDs de AdMob |
| --- | --- |
| `flutter run` (debug y profile) | IDs de prueba públicos de Google |
| `flutter build … --release` | IDs reales de la cuenta |
| Otra plataforma que no sea Android (y tests) | No se cargan anuncios |

- El banner va al pie de la partida.
- El intersticial sale **una vez cada 3 partidas terminadas** (`FrecuenciaIntersticial`), antes de la hoja de resultado.
- El ID de la aplicación de AdMob está en `android/app/src/main/AndroidManifest.xml`.

## Datos guardados (shared_preferences)

| Clave | Qué guarda |
| --- | --- |
| `isDarkMode` | Tema (por defecto oscuro) |
| `sonido_activo` | Sonido encendido (por defecto sí) |
| `x_wins`, `o_wins`, `draws` | Partidas de 2 jugadores |
| `ia_victorias`, `ia_derrotas`, `ia_empates` | Partidas contra la IA |
| `progreso_racha`, `progreso_ultimo_dia` | Racha |
| `progreso_dia_reto`, `progreso_victorias_reto` | Reto del día |

## Versión

La versión se define **solo** en `pubspec.yaml` (`version: nombre+código`). Gradle la toma de ahí (`flutter.versionName` y `flutter.versionCode`). Dart mínimo: 3.5.

## Android

- `applicationId`: `com.gizmodev.triqui`. **No cambiarlo**: Play Store lo trataría como otra app.
- `namespace` y paquete de `MainActivity`: `com.gizmodev.triqui`.
