---
estado: aceptada
fecha: 2026-12-02
autor: Nicolás Rodríguez
---

# Estructura por juegos y lógica separada

## Contexto

La app nació como un solo Triqui, con todo el juego y su interfaz en `lib/main.dart`. El plan es convertirla en una colección de juegos rápidos (Triqui, Fusión, Torre, Memoria…). Con la estructura anterior, cada juego nuevo haría crecer el mismo archivo, y la lógica no se podía probar sin levantar la interfaz.

## Decisión

- Código organizado en `app/`, `core/`, `features/` y `games/<juego>/`.
- Cada juego separa `logica/` (Dart puro, con tests) de `ui/`.
- La versión se define solo en `pubspec.yaml`; Gradle la lee de ahí.
- Se mantiene `com.gizmodev.triqui` como `applicationId` aunque la app cambie de nombre, para conservar las instalaciones y reseñas en Play Store.

## Consecuencias

- Agregar un juego es crear su carpeta en `games/` y registrarlo, sin tocar los demás.
- La documentación antigua pasa a `docs/archivo/` y deja de ser fuente.
