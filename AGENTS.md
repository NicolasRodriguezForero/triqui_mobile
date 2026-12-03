# AGENTS.md

Guía para agentes de IA que trabajan en este repo. Léela antes de empezar.

Actualizado: 2026-12-02

## El proyecto

**Focuzzle**: colección de juegos rápidos en Flutter que empezó como un Triqui (tic-tac-toe). Se publica en Play Store (`com.gizmodev.triqui`); por ahora solo Android. Los nombres internos (`triqui_flutter`, `triqui_mobile`, el `applicationId`) se mantienen a propósito: ver `docs/decisiones/2026-12-03-nombre-focuzzle.md`.

| Ruta | Qué hay |
| --- | --- |
| `lib/app/` | App raíz y tema (`colores.dart`, `tema_app.dart`) |
| `lib/core/` | Anuncios, audio, progreso y almacenamiento (compartidos) |
| `lib/shared/widgets/` | Piezas de interfaz comunes a varios juegos |
| `lib/features/` | Pantallas que no son juegos (inicio, estadísticas, ajustes) |
| `lib/games/registro.dart` | Catálogo de juegos del inicio |
| `lib/games/<juego>/` | Cada juego: `logica/` (Dart puro) y `ui/` |
| `test/` | Tests, con la misma estructura que `lib/` |
| `docs/hoja-de-ruta.md` | Qué viene y en qué orden |
| `docs/sistema/` | Cómo funciona todo hoy (empieza por `arquitectura.md`) |
| `docs/publicacion/` | Cómo compilar y publicar |
| `docs/decisiones/` | Decisiones importantes, una por archivo |
| `docs/archivo/` | Documentación antigua; no es fuente |
| `legal/` | Política de privacidad, publicada en Vercel (`gizmodev-legal`) |

## Cómo trabajar

- Ve al grano: respuestas cortas y concretas.
- Diseña antes de construir: para algo más grande que un arreglo, propón el plan primero.
- Verifica contra la fuente real (código, logs, el emulador) antes de concluir. No supongas.
- Busca la causa raíz; no parches síntomas.
- Pide aprobación antes de lo irreversible: publicar, subir a Play Store, hacer push, borrar o cambiar el keystore.
- Si falta información clave, pregunta. No inventes datos.

## Control de versiones

- **No se trabaja sobre `main`.** Todo cambio va en una rama: `mejoras/<slug>`, `fix/<slug>`, `docs/<slug>` o `release/<versión>` (ver los pasos de release en `docs/hoja-de-ruta.md`). Se integra a `main` por PR o merge cuando está probado.
- Commits pequeños, uno por cambio lógico, con prefijo en inglés y frase en español: `Add: …`, `Fix: …`, `Change: …`, `Remove: …`, `Docs: …`.
- Nunca versionar secretos: `android/key.properties`, `*.jks`, `*.keystore` ya están en `.gitignore`.
- La versión se cambia solo en `pubspec.yaml`; Gradle la lee de ahí.

## Tests y verificación

Antes de dar algo por terminado:

```powershell
flutter analyze
flutter test
```

- Si cambias la lógica de un juego, añade o ajusta su test. La lógica no importa Flutter, para poder probarla sola.
- Si algo no se puede cubrir con tests (anuncios, sonido, vibración), dilo y verifica a mano en el emulador o el dispositivo.
- `AdHelper` ya usa los IDs de prueba de AdMob fuera de release; no lo cambies.
- Usa los colores del tema (`context.colores` y `Paleta`), no colores sueltos.

## Orden y documentación

- La documentación va en `docs/`, en Markdown, dentro de la carpeta que corresponda. Archivos nuevos en minúsculas y con guiones (ej.: `docs/sistema/anuncios.md`).
- Fechas absolutas (`AAAA-MM-DD`), nunca "la semana pasada".
- Si una decisión importante cambia algo que otra persona daría por hecho, déjala en `docs/decisiones/AAAA-MM-DD-slug.md` con el porqué.
- Si cambias cómo funciona algo, actualiza `docs/sistema/` en el mismo cambio.
- Si un documento contradice al código, gana el código y se corrige el documento.
- Imita el estilo del archivo que editas. Código, comentarios y textos de la interfaz en español.

## Herramientas y tecnologías

Lo que usa hoy el repo (Flutter, `provider`, `shared_preferences`, `audioplayers`, `google_mobile_ads`) es el punto de partida, no una regla. Si otra librería o enfoque es claramente mejor para lo que se va a hacer, propónlo explicando por qué; para cambios grandes de stack, pregunta antes.
