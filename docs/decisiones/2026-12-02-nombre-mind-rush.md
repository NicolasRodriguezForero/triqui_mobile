---
estado: reemplazada por 2026-12-03-nombre-focuzzle.md
fecha: 2026-12-02
autor: Nicolás Rodríguez
---

# La app se llama Mind-Rush

## Contexto

La app nació como "Triqui", pero se está convirtiendo en una colección de juegos rápidos. El nombre de un solo juego ya no describe la app.

## Decisión

- El nombre visible pasa a ser **Mind-Rush**: icono del teléfono, título de la app, pantalla de inicio y política de privacidad.
- Triqui sigue existiendo como uno de los juegos de la colección.
- **No cambian** el `applicationId` (`com.gizmodev.triqui`), el nombre del paquete de Dart (`triqui_flutter`) ni el repositorio de GitHub (`triqui_mobile`).

## Por qué no se cambia el identificador

Play Store identifica la app por su `applicationId`. Cambiarlo publicaría una app nueva y se perderían las instalaciones, las reseñas y las actualizaciones automáticas. Los nombres internos no los ve nadie fuera del código y cambiarlos solo agrega riesgo.

## Consecuencias

- El nombre de la ficha de Play Store se cambia a mano en Play Console.
- La política de privacidad publicada debe actualizarse con el nombre nuevo.
