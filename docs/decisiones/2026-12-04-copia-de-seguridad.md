---
estado: aceptada
fecha: 2026-12-04
autor: Nicolás Rodríguez
---

# Copia de seguridad de Android solo del progreso

## Contexto

Desde la fase 2, el nivel, las monedas, el premio diario y el perfil se guardan solo en el teléfono, con `shared_preferences`. Hasta el 2026-12-04 el manifest no decía nada sobre la copia de seguridad, así que Android respaldaba toda la carpeta de datos de la app sin que nadie lo hubiera decidido.

## Decisión

- La copia de seguridad de Android queda activa (`allowBackup="true"`), pero solo incluye `FlutterSharedPreferences.xml`, el archivo de `shared_preferences`.
- Se aplica igual a la copia en la nube y al paso de datos a un teléfono nuevo.
- Las reglas están en `android/app/src/main/res/xml/`.

## Por qué

- Hasta la fase 5 no hay cuentas, así que la copia de Android es la única forma de que el progreso sobreviva a reinstalar la app o a cambiar de teléfono.
- Ese archivo no tiene datos sensibles: progreso, estadísticas, apodo y ajustes.
- Limitarla a ese archivo evita respaldar, sin querer, cosas que se añadan después (cachés, datos de librerías y, en la fase 5, la sesión de Firebase).

## Consecuencias

- Probado en el emulador el 2026-12-04: se respaldó, se borraron los datos de la app y, al restaurar, volvieron las monedas y el premio reclamado.
- Restaurar una copia puede devolver monedas ya gastadas. No importa mientras las monedas no compren nada; la fase 8 las valida en el servidor.
- En la fase 5, la sesión de Firebase no debe entrar en la copia. Si se guarda en `shared_preferences`, hay que revisar estas reglas.
