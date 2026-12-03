# Guía de publicación

Cómo compilar y subir una versión nueva a Play Store.

Actualizado: 2026-12-02

## Una sola vez: keystore de firma

La app se firma con `android/app/upload-keystore.jks`, y las contraseñas están en `android/key.properties`. Ninguno de los dos se sube a git.

**Si se pierde el keystore, no se puede volver a actualizar la app.** Guarda una copia y la contraseña fuera del equipo.

Si hay que crearlo de nuevo:

```powershell
keytool -genkey -v -keystore android/app/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Contenido de `android/key.properties` (`storeFile` es relativo a `android/app/`, así no se rompe si mueves la carpeta):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks
```

Sin `key.properties`, la versión de release se firma con la clave de debug, y Play Store la rechaza.

## Cada versión

1. Sube la versión en `pubspec.yaml`, por ejemplo de `1.2.0+3` a `1.3.0+4`. El número después del `+` tiene que subir siempre.
2. Verifica:

   ```powershell
   flutter analyze
   ```

   ```powershell
   flutter test
   ```

3. Compila el bundle:

   ```powershell
   flutter build appbundle --release
   ```

   Sale en `build/app/outputs/bundle/release/app-release.aab`.
4. Antes de subirlo, pruébalo en un teléfono:

   ```powershell
   flutter build apk --release
   ```

   ```powershell
   flutter install
   ```

5. Sube el `.aab` en Play Console, en una prueba interna primero y después en producción.

## Icono

El icono sale de `assets/icon/triqui_icon.png`. Para regenerarlo:

```powershell
dart run flutter_launcher_icons
```

## Referencias

- Textos de la ficha de Play Store: `docs/archivo/publicacion/PLAY_STORE_CONTENT.md`.
- Política de privacidad: `privacy-policy.html`.
