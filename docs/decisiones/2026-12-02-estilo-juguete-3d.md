---
estado: aceptada
fecha: 2026-12-02
autor: Nicolás Rodríguez
---

# Estilo visual "Juguete 3D" con toques de arcade

## Contexto

La interfaz de 2026-12-02 (oscura, plana y sobria) se ve ordenada pero sencilla y poco llamativa para una colección de juegos casuales. Se compararon tres direcciones: arcade neón, juguete 3D y bento premium.

## Decisión

Base **Juguete 3D**:

- Botones y tarjetas gruesos, con una sombra inferior del mismo color más oscuro, que se "hunden" al tocarlos.
- Colores vivos y saturados, uno por juego, sobre un fondo morado profundo con patrón sutil.
- Tipografía redondeada y gruesa (por ejemplo, Fredoka) para títulos y números.
- Nivel, monedas y racha siempre visibles arriba en el inicio.

Toques de **Arcade neón**, solo en momentos de celebración:

- Brillo y confeti al ganar, al subir de nivel y al completar el reto del día.
- Degradados y resplandor en esos momentos, no en toda la interfaz.

## Por qué

- Encaja con juegos rápidos y casuales, y destaca en Play Store.
- Da sentido visual a monedas, niveles y premios (fase 1 de la hoja de ruta).
- Reservar el brillo para las celebraciones evita que la interfaz se vea recargada.

## Consecuencias

- Se reemplazan `Paleta` y `ColoresApp` y se agrega una fuente al proyecto.
- Hace falta un icono y una pantalla de arranque nuevos, acordes al estilo.
- Hay que cuidar que no se vea infantil: tipografía bien espaciada y textos breves.
