# AGENTS.md

Guía para agentes de IA que trabajan en este repo. Léela antes de empezar.

Actualizado: 2026-12-02

## El proyecto

Triqui (tic-tac-toe) para 2 jugadores en el mismo dispositivo, hecho en Flutter. Se publica en Play Store (`com.gizmodev.triqui`); por ahora solo Android.

| Ruta | Qué hay |
| --- | --- |
| `lib/main.dart` | App, pantalla de inicio y partida |
| `lib/game_stats.dart` | Estadísticas en `shared_preferences` |
| `lib/sound_helper.dart` | Sonidos (`audioplayers`) |
| `lib/theme_provider.dart` | Tema claro y oscuro (`provider`) |
| `lib/ad_helper.dart` | IDs de AdMob |
| `assets/` | Icono y sonidos |
| `test/` | Tests |
| `docs/` | Documentación (desarrollo, explicación, publicación) |

## Cómo trabajar

- Ve al grano: respuestas cortas y concretas.
- Diseña antes de construir: para algo más grande que un arreglo, propón el plan primero.
- Verifica contra la fuente real (código, logs, el emulador) antes de concluir. No supongas.
- Busca la causa raíz; no parches síntomas.
- Pide aprobación antes de lo irreversible: publicar, subir a Play Store, hacer push, borrar o cambiar el keystore.
- Si falta información clave, pregunta. No inventes datos.

## Control de versiones

- **No se trabaja sobre `main`.** Todo cambio va en una rama: `mejoras/<slug>`, `fix/<slug>` o `docs/<slug>`. Se integra a `main` por PR o merge cuando está probado.
- Commits pequeños, uno por cambio lógico, con prefijo en inglés y frase en español: `Add: …`, `Fix: …`, `Change: …`, `Remove: …`, `Docs: …`.
- Nunca versionar secretos: `android/key.properties`, `*.jks`, `*.keystore` ya están en `.gitignore`.
- Al publicar una versión, actualiza la versión en **los dos sitios**: `version` en `pubspec.yaml` y `versionCode` / `versionName` en `android/app/build.gradle.kts` (están fijados a mano ahí).

## Tests y verificación

Antes de dar algo por terminado:

```powershell
flutter analyze
flutter test
```

- Si cambias lógica del juego (ganador, empate, estadísticas), añade o ajusta un test.
- Si algo no se puede cubrir con tests (anuncios, sonido, vibración), dilo y verifica a mano en el emulador o el dispositivo.
- En debug usa los IDs de prueba de AdMob, nunca los reales.

## Orden y documentación

- La documentación va en `docs/`, en Markdown, dentro de la carpeta que corresponda. Archivos nuevos en minúsculas y con guiones (ej.: `docs/desarrollo/modo-un-jugador.md`).
- Fechas absolutas (`AAAA-MM-DD`), nunca "la semana pasada".
- Si una decisión importante cambia algo que otra persona daría por hecho, déjala anotada en `docs/desarrollo/` con fecha y el porqué.
- Si un documento contradice al código, gana el código y se corrige el documento.
- Imita el estilo del archivo que editas. Código, comentarios y textos de la interfaz en español.

## Herramientas y tecnologías

Lo que usa hoy el repo (Flutter, `provider`, `shared_preferences`, `audioplayers`, `google_mobile_ads`) es el punto de partida, no una regla. Si otra librería o enfoque es claramente mejor para lo que se va a hacer, propónlo explicando por qué; para cambios grandes de stack, pregunta antes.
