# Focuzzle

Colección de juegos rápidos para Android, hecha en Flutter (antes se llamaba Triqui). Hoy incluye Triqui (tic-tac-toe) contra la IA o para 2 jugadores, con racha de días, reto del día, estadísticas, tema claro y oscuro, sonidos y anuncios de AdMob. Está publicada en Play Store como `com.gizmodev.triqui`.

## Requisitos

- Flutter estable (probado con 3.47) y Android SDK.
- Un dispositivo o emulador Android.

## Arrancar

```powershell
flutter pub get
```

```powershell
flutter run
```

En debug la app muestra anuncios de prueba de Google; los reales solo se usan en release.

## Tests

```powershell
flutter analyze
```

```powershell
flutter test
```

## Documentación

- [Hoja de ruta](docs/hoja-de-ruta.md): qué viene y en qué orden.
- [Arquitectura](docs/sistema/arquitectura.md): cómo está organizado el código.
- [Guía de publicación](docs/publicacion/guia.md): firma, versión y subida a Play Store.
- [Decisiones](docs/decisiones/): decisiones importantes, con fecha.
- [AGENTS.md](AGENTS.md): reglas para agentes de IA que trabajen en el repo.
- [Política de privacidad](https://gizmodev-legal.vercel.app/privacidad) (fuente en `legal/privacidad/index.html`).
