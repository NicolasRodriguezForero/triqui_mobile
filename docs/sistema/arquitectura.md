# Arquitectura

Cómo está organizado el código de Focuzzle hoy.

Actualizado: 2026-12-04

## Capas

```text
lib/
├── main.dart                   # arranque: AdMob, preferencia de sonido, barras del sistema
├── app/
│   ├── app.dart                # MaterialApp (tema, pantalla inicial)
│   └── theme/
│       ├── colores.dart        # Tono, Paleta (acentos) y ColoresApp (superficies y texto)
│       └── tema_app.dart       # construirTema() y la fuente de títulos (Fredoka)
├── core/                       # servicios compartidos por todos los juegos
│   ├── ads/                    # IDs de AdMob y frecuencia del intersticial
│   ├── audio/                  # efectos de sonido (se pueden apagar)
│   ├── progreso/               # racha, reto del día, nivel, monedas, premio diario y perfil
│   └── storage/                # estadísticas en shared_preferences
├── shared/widgets/             # piezas de interfaz comunes (ver Diseño)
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
- **Botones y tarjetas son piezas 3D** (`Boton3D`, `Pieza3D`), no los botones de Material.

## Diseño

Estilo "Juguete 3D" (ver [la decisión](../decisiones/2026-12-02-estilo-juguete-3d.md)).

- **Un solo tema:** fondo morado profundo con un patrón sutil de figuras. No hay modo claro.
- **Colores:** cada acento es un `Tono` con tres colores: el color, su sombra 3D (el mismo, más oscuro) y el color del texto encima. Hay cuatro: coral, turquesa, ámbar y violeta, uno por juego. `ColoresApp.neutro` y `ColoresApp.plano` son los tonos de las piezas sin acento.
- **Fuente:** Fredoka (en `assets/fonts/`, licencia OFL) para títulos, números y botones. El texto corrido usa la fuente del sistema.
- **En Triqui** X es coral y O es turquesa.

Piezas en `lib/shared/widgets/`:

| Pieza | Para qué |
| --- | --- |
| `Pieza3D` | Base: color con sombra inferior; si se puede tocar, se hunde y vibra un poco |
| `Boton3D` | Botón grueso con icono y texto; sin `onPressed` se ve apagado |
| `SelectorJuguete` | Opciones en una canaleta; la elegida sale como pieza 3D |
| `FondoJuguete` | Fondo morado con patrón |
| `LogoFocuzzle` | Logo de texto |
| `AvatarJugador` | Avatar del perfil (lista `avatares`, 12 opciones) |
| `TarjetaJuego` | Tarjeta del catálogo de inicio |
| `HojaResultado` | Resultado de una partida (`mostrarHojaResultado`) |
| `Celebracion`, `ConfetiAnimado`, `Resplandor` | Confeti, destello y vibración de celebración |

**Celebraciones:** solo al ganar (en Triqui, cuando gana una persona, no la IA) y al completar el reto del día, que lleva más confeti y una insignia en la hoja de resultado. Desde la fase 2 también al subir de nivel. Si el teléfono tiene las animaciones desactivadas, solo vibra.

**Icono y arranque:** ver la sección "Icono" de `docs/publicacion/guia.md`.

Capturas de referencia en `docs/capturas/`.

## Triqui

- **Modos:** contra la IA (la persona juega con X) o 2 jugadores en el mismo teléfono.
- **IA** (`logica/triqui_ia.dart`): minimax. Fácil elige la mejor jugada el 25 % de las veces, Normal el 70 % y Difícil siempre (no pierde nunca).
- **Revancha:** alterna quién empieza. Cambiar de modo o de dificultad reinicia el marcador de la sesión.
- **Deshacer:** solo durante la partida. Contra la IA deshace también la jugada de la IA.

## Progreso

- **Racha:** días seguidos con al menos una partida terminada. Se muestra en 0 si ayer y hoy no se jugó.
- **Reto del día:** ganarle 3 partidas de Triqui a la IA. Se reinicia cada día. Completarlo da 50 monedas.
- **Experiencia y nivel** (`core/progreso/jugador.dart`): cada partida suma experiencia; cada juego decide cuánta (Triqui: `games/triqui/logica/experiencia_triqui.dart`). Pasar del nivel *n* al siguiente pide `100 + 50 × (n − 1)` de experiencia. Se guarda la experiencia total y el nivel se calcula.

  | Partida de Triqui | Experiencia |
  | --- | --- |
  | Ganarle a la IA | 20 en Fácil, 30 en Normal, 50 en Difícil |
  | Empatar con la IA | 15 |
  | Perder con la IA | 10 |
  | 2 jugadores, cualquier resultado | 10 |

- **Monedas:** se ganan al subir de nivel (10 × el nivel nuevo), con el reto del día (50) y con el premio diario. Todavía no se gastan; la tienda llega en la fase 8.
- **Premio diario:** calendario de 7 días (10, 15, 20, 25, 30, 40 y 80 monedas). Se reclama a mano desde el inicio. Si se salta un día vuelve al día 1, y después del día 7 empieza otro ciclo.
- **Perfil** (`core/progreso/perfil.dart`): apodo de hasta 16 caracteres ("Jugador" por defecto) y avatar. Se edita tocando la tarjeta del jugador en el inicio.
- **Dónde se ve:** el inicio muestra monedas, racha, la tarjeta del jugador y el aviso del premio diario. La hoja de resultado muestra la experiencia ganada y una insignia al subir de nivel o completar el reto (con confeti).
- **Solo en el teléfono:** se guarda en el teléfono y entra en la copia de seguridad de Android (ver [Android](#android)). Sin esa copia se pierde al desinstalar la app, y en cualquier caso se puede manipular. La fase 5 lo pasa a la nube y la fase 8 valida las monedas en el servidor. "Borrar estadísticas" no toca el nivel, las monedas ni el perfil.

## Anuncios

| Situación | IDs de AdMob |
| --- | --- |
| `flutter run` (debug y profile) | IDs de prueba públicos de Google |
| `flutter build … --release` | IDs reales de la cuenta |
| Otra plataforma que no sea Android (y tests) | No se cargan anuncios |

- **Banner** (`shared/widgets/banner_anuncio.dart`): al pie de la partida, adaptativo grande (`getLargeAnchoredAdaptiveBannerAdSize`) y a todo el ancho. Es el tamaño que recomienda AdMob 9 (el adaptativo normal quedó obsoleto); su alto nunca pasa del 15 % de la pantalla y el tablero se encoge para dejarle sitio (probado hasta 360×640 dp). Su espacio se reserva desde el principio, aunque tarde o no cargue, para que la pantalla no salte y un toque no caiga en otro botón.
- **Intersticial** (`core/ads/intersticial.dart`): se precarga al abrir la app y solo sale en un **descanso**: una pausa que inicia la persona y que no tiene nada especial. Hoy los descansos son:
  - tocar "Revancha" (en la hoja de resultado o en la partida);
  - tocar "Otro juego" o volver al inicio desde un juego.

  Nunca sale durante una partida ni encima de una celebración.
- **Cuándo toca** (`core/ads/regla_descanso.dart`, con tests):
  - Como mucho un anuncio cada 3 minutos. El primero puede salir 3 minutos después de abrir la app.
  - El descanso que sigue a un logro (subir de nivel o completar el reto) no lleva anuncio; se deja para el siguiente.
  - Si toca pero el anuncio no había cargado, se intenta en el siguiente descanso.
- **Juego nuevo:** para que su "Revancha" sea un descanso, debe esperar `Intersticial.descanso()` antes de empezar la partida, y llamar a `Intersticial.marcarLogro()` cuando la partida deje un logro. Volver al inicio ya lo atiende `HomeScreen`.
- El ID de la aplicación de AdMob está en `android/app/src/main/AndroidManifest.xml`.

## Datos guardados (shared_preferences)

| Clave | Qué guarda |
| --- | --- |
| `sonido_activo` | Sonido encendido (por defecto sí) |
| `x_wins`, `o_wins`, `draws` | Partidas de 2 jugadores |
| `ia_victorias`, `ia_derrotas`, `ia_empates` | Partidas contra la IA |
| `progreso_racha`, `progreso_ultimo_dia` | Racha |
| `progreso_dia_reto`, `progreso_victorias_reto` | Reto del día |
| `jugador_xp`, `jugador_monedas` | Experiencia total y monedas |
| `jugador_dia_premio`, `jugador_ultimo_premio` | Premio diario: último día del calendario reclamado y su fecha |
| `perfil_apodo`, `perfil_avatar` | Perfil |

Las instalaciones de antes del 2026-12-04 pueden tener `isDarkMode`, del modo claro que ya no existe; no se usa.

## Versión

La versión se define **solo** en `pubspec.yaml` (`version: nombre+código`). Gradle la toma de ahí (`flutter.versionName` y `flutter.versionCode`). Dart mínimo: 3.5.

## Android

- `applicationId`: `com.gizmodev.triqui`. **No cambiarlo**: Play Store lo trataría como otra app.
- `namespace` y paquete de `MainActivity`: `com.gizmodev.triqui`.
- Compilación: AGP 9.1, Kotlin 2.4, Gradle 9.3 y Java 17, como la plantilla de Flutter 3.47.
- **Release:** R8 minifica, ofusca y quita recursos sin usar (`android/app/build.gradle.kts`). Las reglas propias están en `android/app/proguard-rules.pro`. El código Dart se ofusca aparte (ver `docs/publicacion/guia.md`).
- **Permisos:** la app no pide ninguno en su manifest. Los que aparecen en el release los añaden AdMob y sus librerías: internet, estado de la red, ID de publicidad, WAKE_LOCK y FOREGROUND_SERVICE (de WorkManager).
- **Red:** el tráfico sin cifrar (`http://`) está bloqueado (`usesCleartextTraffic="false"`).
- **Copia de seguridad:** Android respalda solo `FlutterSharedPreferences.xml`, es decir, todo lo de [Datos guardados](#datos-guardados-shared_preferences). Se recupera al reinstalar o al pasar a otro teléfono con la misma cuenta de Google. Reglas en `res/xml/reglas_copia.xml` (Android 12 o más) y `res/xml/copia_respaldo.xml` (Android 11 o menos). Ver la [decisión](../decisiones/2026-12-04-copia-de-seguridad.md).
