#!/usr/bin/env python3
"""Las imagenes fijas y las animaciones sueltas, dibujadas desde la ROM con tools/formatos.py y tools/pantallas.py.

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pantallas as P  # noqa: E402
from vdp import PALETA, Gif, imagen  # noqa: E402
from PIL import Image  # noqa: E402

Z = 3


def puntos(im, s, x, y, color, z=Z):
    """Un sprite de 16 x 16 (32 bytes, por columnas)."""
    for k in range(2):
        for f in range(16):
            for b in range(8):
                if s[16 * k + f] & (0x80 >> b):
                    im.paste(color, (x + z * (8 * k + b), y + z * f, x + z * (8 * k + b) + z, y + z * f + z))


def capas(*cs, ancho=16, fondo=4, z=Z):
    """Sprites en su sitio: (32 bytes, color, x, y)."""
    im = Image.new("P", (ancho * z, 16 * z), fondo)
    im.putpalette([v for c in PALETA for v in c] + [0] * 720)
    for s, c, x, y in cs:
        puntos(im, s, x * z, y * z, c, z)
    return im


def casilla(d, c, z=Z):
    im = Image.new("P", (8 * z, 8 * z), 0)
    im.putpalette([v for q in PALETA for v in q] + [0] * 720)
    for f in range(8):
        for b in range(8):
            k = c[f] >> 4 if d[f] & (0x80 >> b) else c[f] & 15
            im.paste(k, (z * b, z * f, z * b + z, z * f + z))
    return im


def hoja(ims, col, hueco=6, fondo=(40, 40, 40)):
    w, h = ims[0].size
    n = (len(ims) + col - 1) // col
    im = Image.new("RGB", (col * (w + hueco) + hueco, n * (h + hueco) + hueco), fondo)
    for i, x in enumerate(ims):
        im.paste(x.convert("RGB"), (hueco + i % col * (w + hueco), hueco + i // col * (h + hueco)))
    return im


def gif(ruta, ims, cuadros):
    g = Gif()
    for i, im in enumerate(ims):
        g.pon(im, cuadros[i] if isinstance(cuadros, list) else cuadros)
    g.guarda(ruta)


def karamaru(s, d, k):
    """Volando hacia d (1 a 8) con la postura k: el cuerpo negro son casillas y la capa blanca un sprite."""
    return capas((s["alas"][k][d - 1], 1, 0, 0), (s["alas"][k + 2][d - 1], 15, 0, 0))


def main(d):
    d = d.rstrip("/") + "/"
    os.makedirs(d, exist_ok=True)
    s = F.sprites()
    imagen(*P.titulo(), 1).save(d + "titulo.png")
    v, r = P.mapa()
    imagen(v, r, 2).crop((288, 0, 512, 384)).save(d + "mapa.png")
    hoja([capas((F.letra(i), 15, 0, 0), fondo=1, z=2) for i in range(F.N_LETRAS)], 16).save(d + "letras.png")
    for n, k in enumerate(("montes", "puerto", "ciudad", "gran_ciudad")):
        imagen(*P.paisaje(n, 4), 1).crop((0, 88, 256, 192)).save(d + "paisaje_%s.png" % k)
    for n, k in ((1, "sitio"), (2, "fiesta"), (3, "producto")):
        a = 0xA841 + 13 * n
        casilla(F.B(a, 8), F.veces(a + 8, 4)[0]).save(d + "icono_%s.png" % k)
    hoja([capas((F.B(0xB8BF + 32 * i, 32), 15, 0, 0), fondo=4) for i in range(10)], 10).save(d + "cifras.png")
    hoja([karamaru(s, k, p) for p in (0, 1) for k in range(1, 9)], 8).save(d + "karamaru.png")
    gif(d + "karamaru.gif", [karamaru(s, 1 + i // 4 % 8, i % 2) for i in range(32)], 10)
    capas((s["posado"][0], 1, 0, 0), (s["posado"][1], 15, 0, 0)).save(d + "posado.png")
    capas((s["estrellado"][0], 1, 0, 0), (s["estrellado"][1], 15, 0, 0)).save(d + "estrellado.png")
    a = [F.B(0xB85F + 32 * i, 32) for i in range(3)]
    im = Image.new("P", (48, 108), 4)
    im.putpalette([v for c in PALETA for v in c] + [0] * 720)
    puntos(im, a[0], 0, 0, 15)
    puntos(im, a[1], 0, 60, 1)
    puntos(im, a[2], 0, 60, 15)
    im.save(d + "alma.png")
    for c, k in ((7, "lenta"), (15, "rapida")):
        gif(d + "aguila_%s.gif" % k, [capas((s["aguila"][p][3], c, 0, 0)) for p in (0, 1)], 8)
    hoja([capas((s["aguila"][p][k], 15, 0, 0)) for p in (0, 1) for k in range(4)], 4).save(d + "aguilas.png")
    capas((s["nube"], 15, 0, 0)).save(d + "nube.png")
    capas((s["nubecilla"], 15, 0, 0)).save(d + "nubecilla.png")
    capas((s["nubecilla"], 13, 0, 0)).save(d + "nube_rosa.png")
    gif(d + "nube_enfadada.gif", [capas((F.B(0xAB2E + 32 * p, 32), 14, 0, 0)) for p in (0, 1)], 12)
    gif(d + "pajaro.gif", [capas((s["guia"][p], c, 0, 0), fondo=5) for c in (9, 15) for p in (0, 1)], 4)
    capas((s["avion"][0], 12, 0, 0), (s["avion"][1], 15, 0, 0)).save(d + "avion.png")
    capas((s["rodillo"][0], 10, 0, 0), (s["rodillo"][1], 10, 16, 0), (s["rodillo"][2], 6, 0, 0), ancho=32).save(d + "rodillo.png")
    # los ocho colores por los que pasa un fuego, y la persona que saluda
    gif(d + "fuego.gif", [capas((F.B(0xAB0E, 32), c, 0, 0), fondo=1) for c in range(15, 1, -1)], 3)
    c4, br = F.veces(0x902C, 1)[0], F.veces(0x9037, 1)[0]
    gen = []
    for izq, der in ((0, 0), (1, 0), (1, 1), (0, 1)):
        im = Image.new("P", (24 * Z, 16 * Z), 1)
        im.putpalette([v for c in PALETA for v in c] + [0] * 720)
        im.paste(casilla(F.B(0xAF9E, 8), c4[:8]), (8 * Z, 0))
        im.paste(casilla(F.B(0xAFA6, 8), c4[8:16]), (8 * Z, 8 * Z))
        if izq:
            im.paste(casilla(F.B(0xAFBE, 8), br[:8]), (0, 0))
        if der:
            im.paste(casilla(F.B(0xAFC6, 8), br[8:16]), (16 * Z, 0))
        gen.append(im)
    gif(d + "persona.gif", gen, 18)
    casilla(F.B(0xAFF6, 8), bytes([0x15] * 8)).save(d + "vida.png")
    for n in range(1, 48):
        imagen(*P.tierra(n), 1).save(d + "tierra_%02d.png" % n)
    from cartucho_run import EUROPEA
    im = Image.new("RGB", (512, 24 * 4 + 6), (40, 40, 40))
    for i, c in enumerate((None, EUROPEA)):
        x = imagen(*P.tierra(26, cual=c), 1).crop((72, 52, 200, 64)).convert("RGB").resize((512, 48), 0)
        im.paste(x, (0, i * 54))
    im.save(d + "letra_europea.png")
    print("imagenes:", len(os.listdir(d)))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "docs/imagenes")
