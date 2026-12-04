"""Genera el icono, el primer plano adaptativo y la imagen de arranque de Focuzzle.

Uso: python tool/generar_icono.py .
Después: dart run flutter_launcher_icons
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

raiz = Path(sys.argv[1])
fuente = str(raiz / "assets/fonts/Fredoka-Bold.ttf")

FONDO = (28, 17, 64)        # ColoresApp.morado.fondo
FONDO_CLARO = (59, 40, 120)  # superficieAlta
CORAL = (255, 90, 100)
CORAL_SOMBRA = (196, 48, 63)
TURQ = (46, 221, 198)
TURQ_SOMBRA = (14, 156, 138)
AMBAR = (255, 201, 60)
AMBAR_SOMBRA = (214, 146, 0)
VIOLETA = (148, 102, 255)
VIOLETA_SOMBRA = (98, 54, 214)
BLANCO = (255, 255, 255)

ESCALA = 4  # se dibuja grande y se reduce para suavizar bordes


def pieza(d, x, y, ancho, alto, radio, color, sombra, prof):
    d.rounded_rectangle([x, y + prof, x + ancho, y + alto + prof], radio, fill=sombra)
    d.rounded_rectangle([x, y, x + ancho, y + alto], radio, fill=color)


def dibujar_marca(lado, con_fondo):
    """Ficha 3D coral con una F, y fichas pequeñas de los otros juegos."""
    L = lado * ESCALA
    img = Image.new("RGBA", (L, L), FONDO + (255,) if con_fondo else (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if con_fondo:
        # Resplandor suave detrás de la ficha
        capa = Image.new("RGBA", (L, L), (0, 0, 0, 0))
        dc = ImageDraw.Draw(capa)
        for i in range(30, 0, -1):
            r = L * 0.48 * i / 30
            dc.ellipse([L / 2 - r, L * 0.5 - r, L / 2 + r, L * 0.5 + r],
                       fill=FONDO_CLARO + (14,))
        img = Image.alpha_composite(img, capa)
        d = ImageDraw.Draw(img)

    u = L / 100  # unidad: 1 % del lado
    # Fichas pequeñas detrás (turquesa arriba a la derecha, ámbar abajo a la izquierda)
    pieza(d, 62 * u, 18 * u, 18 * u, 18 * u, 5 * u, TURQ, TURQ_SOMBRA, 3 * u)
    pieza(d, 18 * u, 64 * u, 16 * u, 16 * u, 5 * u, AMBAR, AMBAR_SOMBRA, 3 * u)
    pieza(d, 70 * u, 66 * u, 11 * u, 11 * u, 3.5 * u, VIOLETA, VIOLETA_SOMBRA, 2.5 * u)
    # Ficha principal
    x, y, t = 27 * u, 24 * u, 46 * u
    pieza(d, x, y, t, t, 12 * u, CORAL, CORAL_SOMBRA, 6 * u)
    # Letra F con volumen
    f = ImageFont.truetype(fuente, int(40 * u))
    caja = d.textbbox((0, 0), "F", font=f)
    tx = x + (t - (caja[2] - caja[0])) / 2 - caja[0]
    ty = y + (t - (caja[3] - caja[1])) / 2 - caja[1]
    d.text((tx, ty + 3 * u), "F", font=f, fill=CORAL_SOMBRA)
    d.text((tx, ty), "F", font=f, fill=BLANCO)
    return img.resize((lado, lado), Image.LANCZOS)


salida = raiz / "assets/icon"
# Icono completo (Play Store y versiones viejas de Android)
dibujar_marca(1024, con_fondo=True).convert("RGB").save(salida / "focuzzle_icon.png")

# Primer plano adaptativo: la marca debe caber en el 66 % central (zona segura)
lado = 1024
fg = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
marca = dibujar_marca(int(lado * 0.62), con_fondo=False)
fg.paste(marca, ((lado - marca.width) // 2, (lado - marca.height) // 2), marca)
fg.save(salida / "focuzzle_icon_frente.png")

# Imagen de arranque: la marca sin fondo (el fondo lo pone Android)
res = raiz / "android/app/src/main/res/drawable-nodpi"
dibujar_marca(432, con_fondo=False).save(res / "arranque.png")

# Arranque de Android 12+: el sistema recorta el icono en un círculo de 2/3 del lienzo
lado = 1152
a12 = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
marca = dibujar_marca(int(lado * 0.62), con_fondo=False)
a12.paste(marca, ((lado - marca.width) // 2, (lado - marca.height) // 2), marca)
a12.save(res / "arranque_v31.png")
print("listo")
