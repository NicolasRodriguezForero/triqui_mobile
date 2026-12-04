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

1. Sube la versión en `pubspec.yaml`, por ejemplo de `1.2.0+3` a `1.4.0+4`. El número después del `+` (`versionCode`) tiene que ser mayor que el de producción (en Play Console: *Producción › versión › Paquetes de aplicación*). Ponle al release de Play Console el mismo nombre que la versión (`1.4.0`).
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

El icono se dibuja con `tool/generar_icono.py` (necesita Python con Pillow). El script crea:

- `assets/icon/focuzzle_icon.png` y `assets/icon/focuzzle_icon_frente.png`: icono completo y primer plano del icono adaptativo.
- `android/app/src/main/res/drawable-nodpi/arranque.png` y `arranque_v31.png`: marca de la pantalla de arranque (Android 11 y anteriores, y Android 12 en adelante).

Para regenerarlo todo:

```powershell
python tool/generar_icono.py .
```

```powershell
dart run flutter_launcher_icons
```

El fondo del icono adaptativo y de la pantalla de arranque es el morado de la app (`#1C1140`).

## Referencias

- Textos de la ficha de Play Store: `docs/archivo/publicacion/PLAY_STORE_CONTENT.md`.
- Política de privacidad: `legal/privacidad/index.html`, publicada en https://gizmodev-legal.vercel.app/privacidad (proyecto de Vercel `gizmodev-legal`).

## Publicar la política de privacidad

Después de editar `legal/privacidad/index.html` (y actualizar su fecha):

```powershell
cd legal
```

```powershell
vercel deploy --prod
```

La URL no cambia, así que no hay que tocar Play Console. Si cambian los datos que usa la app, actualiza también el formulario de "Seguridad de los datos" en Play Console.
