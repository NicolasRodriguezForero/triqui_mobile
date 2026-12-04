---
estado: aceptada
fecha: 2026-12-04
autor: Nicolás Rodríguez
---

# Anuncios de pantalla completa solo en descansos, cada 3 minutos

## Contexto

Hasta el 2026-12-04 el intersticial salía una vez cada 3 partidas, 0,9 segundos después de terminar la partida y antes de la hoja de resultado. Al probar la fase 2 en el emulador se vieron dos problemas:

- El anuncio tapaba las celebraciones: subir de nivel y completar el reto.
- Salía mientras la persona seguía tocando el tablero, así que era fácil tocarlo sin querer. Google recomienda mostrar los intersticiales en pausas naturales y no de sorpresa, y los clics accidentales pueden traer problemas con la cuenta de AdMob.

Además, el banner aparecía cuando terminaba de cargar y movía toda la pantalla de la partida unos 50 px.

## Decisión

- El intersticial solo sale en un **descanso**: una pausa que inicia la persona y que no tiene nada especial. Por ahora son tocar "Revancha", tocar "Otro juego" y volver al inicio desde un juego.
- Sale **como mucho una vez cada 3 minutos**. El primero puede salir 3 minutos después de abrir la app.
- El descanso que sigue a un logro (subir de nivel o completar el reto) no lleva anuncio.
- El banner es adaptativo y su espacio se reserva desde que se abre la pantalla.

Los detalles están en `docs/sistema/arquitectura.md`, sección "Anuncios".

## Por qué

- La persona ve completo el resultado y las recompensas, que es lo que la hace volver.
- El anuncio aparece cuando la persona espera un cambio de pantalla, no en medio de una jugada.
- Medir por tiempo y no por partidas evita que alguien que juega rápido vea anuncios seguidos.

## Consecuencias

- Puede haber algo menos de anuncios que antes, por ejemplo con partidas muy cortas o tras un logro. En la fase 8 el anuncio con recompensa puede compensarlo.
- Cada juego nuevo debe tratar su "Revancha" como descanso (ver `docs/sistema/arquitectura.md`).
