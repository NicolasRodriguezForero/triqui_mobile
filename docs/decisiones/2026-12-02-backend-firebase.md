---
estado: aceptada
fecha: 2026-12-02
autor: Nicolás Rodríguez
---

# Backend con Firebase

## Contexto

Hoy la app no tiene backend: todo se guarda en el teléfono y el único servicio externo es AdMob. La hoja de ruta incluye cuentas, progreso en la nube, ranking y una tienda con monedas. Para eso hace falta un backend.

Un backend no hace la app más segura por sí solo: agrega una API, una base de datos y credenciales que hay que proteger. Lo que sí permite es **validar en el servidor** lo que el teléfono no puede garantizar (puntajes, monedas, compras) y **verificar que quien llama es la app original**.

Se compararon dos opciones:

| | Firebase | Backend propio (FastAPI + PostgreSQL) |
| --- | --- | --- |
| Servidores que mantener | Ninguno | Todos: sistema, parches, base de datos, certificados |
| Seguridad incluida | Reglas de seguridad, App Check con Play Integrity, cuentas de Google | Hay que construirla |
| Costo inicial | Gratis en el plan Spark; Cloud Functions necesita el plan Blaze (pago por uso, con cuota gratis) | Hosting desde el primer día |
| Encaje con Flutter | Paquetes oficiales (FlutterFire) | Cliente HTTP propio |

## Decisión

Usar **Firebase** como backend:

- **Authentication:** sesión anónima automática y opción de vincular una cuenta de Google.
- **Firestore:** perfil, progreso y estadísticas por usuario.
- **Reglas de seguridad:** cada usuario solo accede a sus propios datos; se prueban con el emulador de Firebase.
- **App Check con Play Integrity:** rechaza peticiones que no vengan de la app original.
- **Cloud Functions:** valida puntajes del ranking y movimientos de monedas.
- **Dos proyectos:** desarrollo y producción, para no probar con datos reales.

La app sigue funcionando sin internet: lo local es la fuente mientras no hay conexión y se sincroniza después.

## Por qué

- Da la seguridad que importa aquí (reglas, App Check, validación en servidor) sin tener que mantener servidores.
- Es gratis para empezar y escala solo.
- Un backend propio sería más trabajo y más superficie de ataque sin un beneficio claro para esta app.

## Consecuencias

- Se agrega una dependencia de Google (Firebase), además de AdMob.
- Hay que actualizar la política de privacidad y el formulario de "Seguridad de los datos", y permitir borrar la cuenta y sus datos desde la app.
- Las reglas de seguridad son código: se versionan en el repo y se prueban como el resto.
- Si un día se necesita lógica que Firebase no cubre, se puede agregar un servicio propio detrás de Cloud Functions sin rehacer lo demás.
