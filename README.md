# Triqui

App Android de juegos rápidos hecha en Flutter. Hoy incluye Triqui (tic-tac-toe) para 2 jugadores en el mismo dispositivo, con estadísticas, tema claro y oscuro, sonidos, vibración y anuncios de AdMob. Está publicada en Play Store como `com.gizmodev.triqui`.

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

- [Arquitectura](docs/sistema/arquitectura.md): cómo está organizado el código.
- [Guía de publicación](docs/publicacion/guia.md): firma, versión y subida a Play Store.
- [Decisiones](docs/decisiones/): decisiones importantes, con fecha.
- [AGENTS.md](AGENTS.md): reglas para agentes de IA que trabajen en el repo.
- [Política de privacidad](privacy-policy.html).
