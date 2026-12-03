# Hoja de ruta

Qué se va a construir en Mind-Rush y en qué orden.

Actualizado: 2026-12-02

## Visión

Mind-Rush es una colección de juegos rápidos para pasar el rato: partidas de 30 segundos a 5 minutos, con progreso (nivel, racha, monedas) que da motivos para volver cada día. Los juegos se inspiran en géneros populares, con nombre y estilo propios; ninguno copia un juego concreto.

## Hecho

| Versión | Qué incluyó |
| --- | --- |
| 1.2 (publicada) | Triqui para 2 jugadores, estadísticas, tema claro y oscuro, sonidos, AdMob |
| `main` 2026-12-02 | Reestructuración por juegos, interfaz nueva, Triqui contra la IA (3 niveles), racha, reto del día, ajustes, intersticial cada 3 partidas |

## Fases

Cada punto va en su propia rama y se fusiona con `main` cuando está probado.

### Fase 1 · Identidad Mind-Rush

| Tarea | Notas | Estado |
| --- | --- | --- |
| Nombre visible Mind-Rush | El `applicationId` sigue siendo `com.gizmodev.triqui` | Hecho en `mejoras/mind-rush` |
| Estilo visual "Juguete 3D" | Ver `decisiones/2026-12-02-estilo-juguete-3d.md` | Pendiente |
| Celebraciones al ganar | Confeti, brillo y vibración, tomados del estilo arcade | Pendiente |
| Icono y pantalla de arranque nuevos | El icono actual (tablero de madera) no combina con el estilo nuevo | Pendiente |
| Perfil local | Avatar (de una lista) y apodo, guardados en el teléfono | Pendiente |
| Nivel y experiencia | Cada partida suma experiencia; el nivel se ve en el inicio | Pendiente |
| Monedas y premio diario | Calendario de 7 días; monedas por reto del día | Pendiente |
| Actualizar `google_mobile_ads` | El SDK está desactualizado y la barra de la app se ve sobre el intersticial | Pendiente |

### Fase 2 · Fusión

Primer juego nuevo: unir fichas iguales para subir de número. 3 a 5 minutos por partida.

### Fase 3 · Más juegos cortos

| Juego | Género | Duración |
| --- | --- | --- |
| Torre | Apilar bloques en el momento justo | 1-2 min |
| Memoria | Encontrar parejas | 1-2 min |

### Fase 4 · Google Play Juegos

| Tarea | Notas |
| --- | --- |
| Inicio de sesión | Automático, sin formularios. Opcional: la app funciona sin sesión |
| Guardado en la nube | Sincroniza el progreso local (perfil, nivel, monedas) entre teléfonos |
| Logros y medallas | Metas a largo plazo por juego |
| Ranking semanal | Tablas de clasificación por juego |
| Política de privacidad | Actualizarla, y también el formulario de "Seguridad de los datos" de Play Console |

### Fase 5 · Tienda de estilos

| Tarea | Notas |
| --- | --- |
| Tienda | Fichas, tableros y colores que se compran con monedas |
| Anuncio con recompensa | "Mira un video y gana monedas". Lo elige el jugador; puede reemplazar parte de los intersticiales |

### Más adelante

| Idea | Notas |
| --- | --- |
| Reflejos | Tiempo de reacción, 30 s |
| 4 en línea | Local y contra la IA |
| Culebrita | La serpiente que crece |
| Palabra del día | Adivinar una palabra en español en 6 intentos |
| Campo minado | Despejar casillas sin tocar minas |
| Partida rápida aleatoria | Un juego al azar; tiene sentido cuando haya varios |
| Multijugador en línea | Esfuerzo alto: necesita servidor, emparejamiento y moderación |

## Cómo se guardan los datos

Hoy la app no tiene servidor propio (backend): todo se guarda en el teléfono con `shared_preferences`. Los únicos servicios externos son los anuncios de AdMob.

- El perfil, el nivel y las monedas de la fase 1 también se guardan en el teléfono, sin cuenta.
- Si se desinstala la app o se cambia de teléfono, ese progreso puede perderse. La copia de seguridad automática de Android a veces lo restaura, pero no está garantizado.
- Google Play Juegos (fase 4) resuelve eso con su guardado en la nube, sin que haga falta un servidor propio.
