# Hoja de ruta

Qué se va a construir en la app, en qué orden, cuándo se da por terminada cada fase y cuándo sale cada versión a Play Store.

Actualizado: 2026-12-11

El seguimiento día a día (tareas, estados y fechas) está en Jira, proyecto **Focuzzle (FCZ)** en `niquimiqui.atlassian.net`. Este documento guarda el porqué y el orden; las fechas de aquí y de Jira deben coincidir.

## Visión

Una colección de juegos rápidos para pasar el rato: partidas de 30 segundos a 5 minutos, con progreso (nivel, racha, monedas) que da motivos para volver cada día. Los juegos se inspiran en géneros populares, con nombre y estilo propios; ninguno copia un juego concreto.

**Nombre:** **Focuzzle** (ver [decisión de nombre](decisiones/2026-12-03-nombre-focuzzle.md)). En Play Store sigue publicada como "Triqui" hasta el R1.

## Resumen

| Fase | Objetivo | Depende de | Release | Estado |
| --- | --- | --- | --- | --- |
| [0](#fase-0--base) | Base: estructura, interfaz y Triqui con IA | | | Hecha |
| [1](#fase-1--identidad-visual) | Identidad visual "Juguete 3D" y nombre Focuzzle | 0 | R1 | Hecha |
| [2](#fase-2--progreso-local) | Perfil, nivel, monedas y premio diario, guardados en el teléfono | 1 | R1 | Hecha |
| [3](#fase-3--seguridad-base) | Endurecer la app antes de conectarla a internet | | R1 | Hecha (falta revisar la firma en Play Console) |
| [4a](#fase-4a--portada-y-sonidos) | Portada de entrada y sonidos modernos | 1 | R2 | Pendiente |
| [4](#fase-4--fusión) | Primer juego nuevo: Fusión | 4a | R2 | Pendiente |
| [5](#fase-5--backend-con-firebase) | Cuentas y progreso en la nube con Firebase | 2, 3 | R3 | Pendiente |
| [6](#fase-6--más-juegos) | Torre y Memoria | 4 | R4 | Pendiente |
| [7](#fase-7--competencia) | Ranking, logros y puntajes validados en el servidor | 5 | R5 | Pendiente |
| [8](#fase-8--tienda-y-recompensas) | Tienda de estilos y anuncio con recompensa | 5 | R6 | Pendiente |
| [9](#fase-9--colección-completa) | Cinco juegos más y partida rápida aleatoria | 4 | R7 en adelante | Pendiente |

Los releases (R1, R2…) están en [Releases a Play Store](#releases-a-play-store).

Reglas para todas las fases:

- Cada tarea va en su propia rama y se fusiona con `main` cuando está probada.
- Al cerrar una fase se actualizan `docs/sistema/`, esta hoja de ruta y la versión en `pubspec.yaml`.
- Una fase está terminada cuando cumple su **criterio de terminado**, no cuando se acaba el código.

---

## Fase 0 · Base

**Estado:** hecha (2026-12-02).

| Entregable | Detalle |
| --- | --- |
| Reestructuración | Código por capas (`app`, `core`, `features`, `games`), lógica separada de la interfaz, 35 tests |
| Interfaz nueva | Tema oscuro y claro, inicio con catálogo, estadísticas y ajustes |
| Triqui | Contra la IA en 3 niveles o 2 jugadores, deshacer, revancha |
| Progreso | Racha de días y reto del día |
| Anuncios | Banner en partida e intersticial cada 3 partidas; IDs de prueba fuera de release |

---

## Fase 1 · Identidad visual

**Estado:** hecha (2026-12-04), en la rama `mejoras/estilo-juguete-3d`.

**Objetivo:** que la app se vea moderna y llamativa, con el estilo decidido en [estilo Juguete 3D](decisiones/2026-12-02-estilo-juguete-3d.md).

| Tarea | Detalle |
| --- | --- |
| Sistema visual nuevo | Botones y tarjetas 3D que se hunden al tocarlos, colores vivos, fuente redondeada |
| Celebraciones | Confeti, brillo y vibración al ganar, subir de nivel y completar el reto |
| Icono y pantalla de arranque | Acordes al estilo nuevo; el icono actual es un tablero de madera |
| Nombre Focuzzle | Ya cambiado en la app. Falta el logo con el estilo nuevo, y al publicar el R1: ficha de Play Store y política de privacidad |

**Criterio de terminado:** todas las pantallas usan el estilo nuevo; capturas actualizadas en `docs/capturas/`; probada en emulador.

**Resultado:**

- Un solo tema morado; se quitó el modo claro.
- Fuente Fredoka.
- Piezas 3D compartidas, descritas en `docs/sistema/arquitectura.md`.
- Confeti, destello y vibración al ganar y al completar el reto.
- Icono, pantalla de arranque y logo de texto nuevos.
- Capturas nuevas en `docs/capturas/`.

**Queda para otras fases:**

- La celebración al subir de nivel y el nivel y las monedas en la barra del inicio: fase 2 (hecho).
- La ficha de Play Store y la política de privacidad: R1.

---

## Fase 2 · Progreso local

**Estado:** hecha (2026-12-04), en la rama `mejoras/progreso-local`.

**Objetivo:** dar motivos para volver cada día, sin necesidad de cuenta. Todo se guarda en el teléfono.

| Tarea | Detalle |
| --- | --- |
| Perfil | Avatar (de una lista) y apodo |
| Nivel y experiencia | Cada partida suma experiencia; el nivel se ve en el inicio |
| Monedas | Se ganan con el reto del día y al subir de nivel |
| Premio diario | Calendario de 7 días; se reinicia si se salta un día |

**Criterio de terminado:** la lógica de experiencia, monedas y premio diario tiene tests; el progreso sobrevive a cerrar y abrir la app.

**Resultado:** los números (experiencia, monedas y premio diario) están en `docs/sistema/arquitectura.md`, sección "Progreso". Probado en el emulador cerrando y abriendo la app y subiendo al nivel 2. Las partidas jugadas antes de esta versión no dan experiencia: todos empiezan en el nivel 1.

**Limitación conocida:** si se desinstala la app o se cambia de teléfono, este progreso puede perderse. La fase 5 lo resuelve.

---

## Fase 3 · Seguridad base

**Objetivo:** reducir riesgos antes de que la app hable con un servidor. No depende de otras fases y se puede hacer en cualquier momento.

| Tarea | Detalle |
| --- | --- |
| Ofuscar y minificar el release | R8 y `--obfuscate --split-debug-info`; guardar los símbolos para leer errores |
| Actualizar dependencias | `google_mobile_ads` (SDK desactualizado; la barra de la app se ve sobre el intersticial) y el resto |
| Firma de apps de Google Play | Confirmar que Google guarda la clave de firma y que el keystore local es solo de subida, con copia de seguridad |
| Revisar permisos y red | Solo los permisos necesarios; sin tráfico sin cifrar |
| Revisar la copia de seguridad de Android | Decidir qué datos se respaldan (`allowBackup`) |

**Criterio de terminado:** el release compila ofuscado y funciona en el emulador; ninguna dependencia con avisos de versión obsoleta; checklist de esta fase revisado en `docs/publicacion/guia.md`.

**Estado (2026-12-10):** hecho en el código y fusionado con `main`. Solo falta el checklist de firma de apps en Play Console, que lo hace Nicolás (ver `docs/publicacion/guia.md`, sección "Firma de apps de Google Play").

- R8 y ofuscación de Dart: el release ofuscado compila y funciona en el emulador. El arreglo de R8 que hizo falta está en `android/app/proguard-rules.pro`.
- Dependencias: `google_mobile_ads` 9.2, `audioplayers` 6.8, `flutter_lints` 6, AGP 9.1, Kotlin 2.4 y Gradle 9.3. Se quitó `cupertino_icons`, que no se usaba.
- Permisos: la app no pide ninguno propio; los de AdMob son los estándar. El tráfico sin cifrar está bloqueado.
- Copia de seguridad: solo del progreso ([decisión](decisiones/2026-12-04-copia-de-seguridad.md)).
- Por confirmar en un teléfono: si con `google_mobile_ads` 9 ya no se ve la barra de la app sobre el intersticial.

---

## Fase 4a · Portada y sonidos

**Objetivo:** que abrir la app se sienta como entrar a un juego y que suene moderno. Hoy la app entra directo al inicio (solo está la pantalla de arranque nativa de Android) y usa 3 sonidos básicos (`click`, `victory`, `draw`) con un solo reproductor.

Va antes de Fusión para que Fusión ya use el paquete de sonidos nuevo.

| Tarea | Detalle |
| --- | --- |
| Portada | Pantalla animada con el logo y un botón "Jugar" antes del inicio; rápida, sin alargar el arranque |
| Paquete de sonidos | Reemplazar los 3 actuales y añadir colocar ficha, perder, subir de nivel, premio diario y monedas; mismo estilo y licencia libre para uso comercial (anotar fuente y licencia) |
| Reproductor | Que varios sonidos puedan sonar a la vez sin cortarse; documentarlo en `docs/sistema/` |

**Criterio de terminado:** al abrir la app se ve la portada antes del inicio; todos los eventos usan los sonidos nuevos; el interruptor de sonido de Ajustes sigue funcionando; probado en el emulador y en un teléfono.

---

## Fase 4 · Fusión

**Objetivo:** primer juego nuevo, para que la app sea de verdad una colección.

| Tarea | Detalle |
| --- | --- |
| Lógica | Tablero, unir fichas iguales, puntaje, fin de partida; en Dart puro y con tests |
| Interfaz | Con el estilo de la fase 1 y la hoja de resultado compartida |
| Integración | Registrado en el catálogo, con estadísticas propias y su color |

**Criterio de terminado:** se puede jugar de principio a fin; la lógica tiene tests; deja de salir como "Pronto" en el inicio.

---

## Fase 5 · Backend con Firebase

**Objetivo:** que el progreso no se pierda y preparar la app para funciones en línea, con seguridad desde el diseño. Decisión en [backend con Firebase](decisiones/2026-12-02-backend-firebase.md).

| Tarea | Detalle |
| --- | --- |
| Proyecto de Firebase | Proyectos separados para desarrollo y producción |
| Cuentas | Sesión anónima automática al abrir la app; opción de vincular una cuenta de Google para no perder el progreso |
| Progreso en la nube | Perfil, nivel, monedas y estadísticas en Firestore, sincronizados con lo local; la app sigue funcionando sin internet |
| Reglas de seguridad | Cada usuario solo lee y escribe sus propios datos; reglas probadas con el emulador de Firebase |
| App Check | Solo la app original (verificada con Play Integrity) puede usar el backend |
| Privacidad | Política de privacidad y formulario de "Seguridad de los datos" de Play Console actualizados; opción para borrar la cuenta y sus datos desde la app |

**Criterio de terminado:** el progreso se recupera al reinstalar o cambiar de teléfono con la misma cuenta; las reglas de seguridad tienen tests; una petición sin App Check es rechazada.

---

## Fase 6 · Más juegos

| Juego | Género | Duración |
| --- | --- | --- |
| Torre | Apilar bloques en el momento justo | 1-2 min |
| Memoria | Encontrar parejas | 1-2 min |

**Criterio de terminado:** igual que la fase 4, para cada juego.

---

## Fase 7 · Competencia

**Objetivo:** competir con otros jugadores sin que las trampas arruinen la experiencia.

| Tarea | Detalle |
| --- | --- |
| Ranking semanal | Por juego; los puntajes los valida una Cloud Function antes de guardarlos |
| Logros y medallas | Metas por juego, guardadas en la cuenta |
| Límites | Límite de envíos por usuario para evitar abuso |

**Criterio de terminado:** un puntaje imposible enviado a mano es rechazado; el ranking se reinicia cada semana.

---

## Fase 8 · Tienda y recompensas

| Tarea | Detalle |
| --- | --- |
| Tienda de estilos | Fichas, tableros y colores que se compran con monedas |
| Monedas en el servidor | El saldo y las compras se validan en Cloud Functions para que no se puedan inventar monedas |
| Anuncio con recompensa | "Mira un video y gana monedas". Lo elige el jugador; puede reemplazar parte de los intersticiales |

**Criterio de terminado:** una compra solo se aplica si el servidor la aprueba; el anuncio con recompensa usa IDs de prueba fuera de release.

---

## Fase 9 · Colección completa

**Objetivo:** completar la colección con el resto de juegos propuestos. Cada juego es su propia rama y su propio release, en este orden sugerido (de menos a más esfuerzo):

| Juego | Género | Duración | Esfuerzo | Notas |
| --- | --- | --- | --- | --- |
| Reflejos | Tiempo de reacción | 30 s | Bajo | Ideal para el ranking: un número, fácil de validar |
| 4 en línea | Conectar 4 fichas | 2-3 min | Medio | Local y contra la IA; reutiliza la idea de la IA de Triqui |
| Campo minado | Despejar casillas sin tocar minas | 2-5 min | Medio | Tres tamaños de tablero |
| Culebrita | La serpiente que crece | 1-3 min | Medio | Controles táctiles por deslizamiento |
| Palabra del día | Adivinar una palabra en español en 6 intentos | 2 min | Medio | Necesita una lista de palabras en español; misma palabra para todos cada día |
| Partida rápida aleatoria | Un juego al azar desde el inicio | | Bajo | Cuando ya haya al menos 5 juegos |

**Criterio de terminado:** igual que la fase 4, para cada juego. Si la fase 7 ya está hecha, cada juego nuevo entra también al ranking.

---

## Más adelante

| Idea | Notas |
| --- | --- |
| Multijugador en línea | Esfuerzo alto: emparejamiento, partidas en tiempo real y moderación |
| Google Play Juegos | Opcional, si se quieren sus logros y su ranking además de los propios |

---

## Releases a Play Store

**En producción:** el release "Versión 1.3" de Play Console, publicado el 2026-04-02. Su bundle es `versionCode` 3 con `versionName` 1.2, lo mismo que dice `pubspec.yaml` (`1.2.0+3`).

El nombre del release en Play Console (1.3) y el `versionName` de la app (1.2) no coincidían. Desde el R1 se usa el mismo número en los dos: el R1 es `1.4.0+4` y el release de Play Console se llama "1.4.0". Cada release sube el número después del `+` en uno.

| Release | Versión | Sale cuando terminen | Qué estrena | Trabajo | Al 100 % en producción | Cuidados especiales |
| --- | --- | --- | --- | --- | --- | --- |
| R1 | 1.4.0 | Fases 1, 2 y 3 | Imagen y nombre nuevos, perfil, nivel, monedas, premio diario, Triqui contra la IA | Pendientes hasta 2026-12-18 | 2026-12-28 | Cambiar nombre, icono, capturas y descripción de la ficha; política de privacidad actualizada |
| R2 | 1.5.0 | Fases 4a y 4 | Portada, sonidos nuevos y Fusión | 2027-01-04 → 2027-02-05 | 2027-02-12 | Capturas nuevas |
| R3 | 2.0.0 | Fase 5 | Cuentas y progreso en la nube | 2027-02-15 → 2027-04-09 | 2027-04-30 | El más delicado: formulario de "Seguridad de los datos", política de privacidad, borrado de cuenta, proyecto de Firebase de producción. Prueba cerrada de 2 semanas |
| R4 | 2.1.0 | Fase 6 | Torre y Memoria | 2027-05-03 → 2027-05-28 | 2027-06-04 | |
| R5 | 2.2.0 | Fase 7 | Ranking y logros | 2027-06-07 → 2027-07-02 | 2027-07-09 | Probar que los puntajes falsos se rechazan en producción |
| R6 | 2.3.0 | Fase 8 | Tienda y anuncio con recompensa | 2027-07-12 → 2027-08-13 | 2027-08-20 | Bloque de anuncio con recompensa creado en AdMob; política de privacidad si cambia |
| R7 | 2.4.0 | Fase 9 | Reflejos | 2027-08-23 → 2027-09-03 | 2027-09-10 | |
| R8 | 2.5.0 | Fase 9 | 4 en línea y partida rápida aleatoria | 2027-09-13 → 2027-10-01 | 2027-10-08 | |
| R9 | 2.6.0 | Fase 9 | Campo minado | 2027-10-11 → 2027-10-29 | 2027-11-05 | |
| R10 | 2.7.0 | Fase 9 | Culebrita | 2027-11-08 → 2027-11-26 | 2027-12-03 | |
| R11 | 2.8.0 | Fase 9 | Palabra del día | 2028-01-10 → 2028-01-28 | 2028-02-04 | |

Las fechas son estimaciones (2026-12-11) para una persona a medio tiempo. Dejan libres del 2026-12-24 al 2027-01-03 y diciembre de 2027, y una semana por release para revisión de Play Store y lanzamiento escalonado. Si una fase se atrasa, se mueven las siguientes en Jira y aquí.

Se puede sacar un release de corrección (por ejemplo 1.4.1) en cualquier momento si aparece un error importante.

### Pasos de cada release

1. Rama `release/<versión>` desde `main`; subir la versión en `pubspec.yaml`.
2. `flutter analyze` y `flutter test` sin errores.
3. Compilar el bundle de release ofuscado (ver `docs/publicacion/guia.md`) y probar el APK de release en un teléfono real: anuncios reales solo se ven ahí, así que no tocarlos.
4. Actualizar en Play Console lo que cambió: capturas, descripción, notas de la versión ("Novedades") y, si aplica, política de privacidad y "Seguridad de los datos".
5. Subir a **prueba interna**; revisar el informe previo al lanzamiento (errores y accesibilidad).
6. Pasar a **prueba cerrada** con algunos testers durante unos días.
7. Pasar a **producción** con lanzamiento escalonado (por ejemplo 20 %, luego 100 %) y vigilar fallos en Play Console.
8. Fusionar la rama de release con `main`, etiquetar el commit (`v1.4.0`) y actualizar esta hoja de ruta.

**Nota:** como la app ya está en producción, las actualizaciones pueden ir directo de prueba interna a producción; la prueba cerrada es recomendable, sobre todo en el R3.

---

## Pendientes externos

Cosas que no se hacen en el código.

| Pendiente | Quién | Cuándo |
| --- | --- | --- |
| Verificar "Focuzzle" en Play Store y en el registro de marcas (SIC, OMPI) | Nicolás | Hecho (2026-12-10): no existe |
| Registrar la marca Focuzzle, si se quiere proteger | Nicolás | Opcional |
| Cambiar el nombre de la ficha a "Focuzzle" en Play Console | Nicolás | Al publicar el R1 |
| Poner la URL de la política de privacidad en Play Console: `https://gizmodev-legal.vercel.app/privacidad` | Nicolás | Ya |
| Volver a publicar la política (ver `docs/publicacion/guia.md`) | Quien la cambie | Cada vez que cambie |
| Crear los proyectos de Firebase y activar Play Integrity | Nicolás, con ayuda | Al empezar la fase 5 |

## Decisiones relacionadas

- [Estructura por juegos](decisiones/2026-12-02-estructura-por-juegos.md)
- [Nombre Focuzzle](decisiones/2026-12-03-nombre-focuzzle.md) (reemplaza a [Mind-Rush](decisiones/2026-12-02-nombre-mind-rush.md))
- [Estilo Juguete 3D](decisiones/2026-12-02-estilo-juguete-3d.md)
- [Backend con Firebase](decisiones/2026-12-02-backend-firebase.md)
- [Anuncios en descansos](decisiones/2026-12-04-anuncios-en-descansos.md)
- [Copia de seguridad solo del progreso](decisiones/2026-12-04-copia-de-seguridad.md)
