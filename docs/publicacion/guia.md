# Guía de publicación

Cómo compilar y subir una versión nueva a Play Store.

Actualizado: 2026-12-04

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

3. Compila el bundle ofuscado:

   ```powershell
   flutter build appbundle --release --obfuscate --split-debug-info=build/simbolos
   ```

   Sale en `build/app/outputs/bundle/release/app-release.aab`. Ver [Ofuscación](#ofuscación) para guardar los símbolos.
4. Antes de subirlo, pruébalo en un teléfono. Compila el APK igual de ofuscado, para probar lo mismo que se publica:

   ```powershell
   flutter build apk --release --obfuscate --split-debug-info=build/simbolos
   ```

   ```powershell
   flutter install
   ```

   La versión de release usa los anuncios reales: no los toques.
5. Sube el `.aab` en Play Console, en una prueba interna primero y después en producción.

## Ofuscación

El release se ofusca en dos partes:

- **Java y Kotlin:** R8, activado en `android/app/build.gradle.kts`. Gradle deja el mapa para leer los errores en `build/app/outputs/mapping/release/mapping.txt`, y el `.aab` ya lo incluye, así que Play Console lo usa solo.
- **Dart:** `--obfuscate --split-debug-info=build/simbolos`. Los símbolos quedan en `build/simbolos/` (un archivo por arquitectura).

`build/` no se sube a git y se borra con `flutter clean`. **Guarda `build/simbolos/` de cada versión publicada** fuera del repo, por ejemplo en una carpeta `simbolos-1.4.0`. Sin ellos, los errores de Dart que reporte Play Console son ilegibles. Para leer uno:

```powershell
flutter symbolize -i error.txt -d simbolos-1.4.0/app.android-arm64.symbols
```

Si el release falla y en debug no, casi siempre es R8 quitando algo que se usa por reflexión. La regla para conservarlo va en `android/app/proguard-rules.pro`, con un comentario del porqué.

## Firma de apps de Google Play

Hay dos claves:

- **Clave de firma:** la que firma lo que reciben los teléfonos. La guarda Google.
- **Clave de subida:** `upload-keystore.jks`. Solo sirve para que Google acepte lo que subes. Si se pierde, Google la puede cambiar.

Checklist, en Play Console › *Prueba y lanzamiento › Configuración › Integridad de la aplicación › Firma de apps*:

- [ ] Dice que la firma de apps de Google Play está activada.
- [ ] La huella SHA-1 de la clave de subida coincide con la del keystore local:

  ```powershell
  keytool -list -v -keystore android/app/upload-keystore.jks -alias upload
  ```

- [ ] Hay una copia del keystore y de `key.properties` fuera del equipo, por ejemplo en un gestor de contraseñas.

Si la firma de apps **no** estuviera activada, el keystore local sería la única clave de la app, y perderlo impediría volver a actualizarla. En ese caso, actívala antes del R1.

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
