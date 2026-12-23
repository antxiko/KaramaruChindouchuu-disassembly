#!/usr/bin/env python3
"""Pantallas enteras de Karamaru Chindou-chuu montadas desde la ROM, sin ejecutar nada: devuelven la VRAM y los registros que
tools/vdp.py sabe pintar. La letra es la de la BIOS del MSX (el juego la copia de alli), asi que hace falta una (MSX_BIOS)."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

REGS = bytes([2, 0xE2, 14, 0xFF, 3, 0x76, 3, 0xF7])


def fuente(cual=None):
    from cartucho_run import bios
    b = bios(cual) if cual else bios()
    a = b[4] | b[5] << 8
    return b[a:a + 0x800]


def tres(v, d, datos, veces=3):
    """0x926A: lo mismo en los tres tercios de la pantalla."""
    for k in range(veces):
        v[d + k * 0x800:d + k * 0x800 + len(datos)] = datos


def rectangulo(v, d, datos, ancho, alto):
    """0x92B4."""
    for y in range(alto):
        v[d + 32 * y:d + 32 * y + ancho] = datos[ancho * y:ancho * (y + 1)]


def letra_bios(v, color):
    """0x9200: 48 letras de la BIOS en las casillas A0, C0 y E0, y tres propias en EB."""
    for d in range(0x2200, 0x2200 + 0x600, 0x100):
        tres(v, d, bytes([color]) * 0x80)
    f = fuente()
    for k in range(3):
        tres(v, 0x500 + 0x100 * k, f[0x180 + 0x80 * k:0x200 + 0x80 * k])
    tres(v, 0x758, F.B(0xB83C, 0x18))
    tres(v, 0x2758, bytes([color & 15 | 0x80]) * 8)


TITULO = [(0x38C8, 15, 3), (0x394E, 9, 3), (0x39CA, 11, 1), (0x3A10, 3, 1), (0x3A13, 11, 1), (0x3A33, 8, 1), (0x3A53, 6, 1), (0x3A88, 15, 1)]


def titulo():
    v = bytearray(0x4000)
    v[0x2000:0x3800] = bytes([0xF4]) * 0x1800                           # COLOR 15,4,7 y SCREEN 2
    letra_bios(v, 0xF4)
    tres(v, 0x0008, F.B(0xB684, 0x1D0))
    tres(v, 0x2008, F.veces(0xB854)[0][:0x1D8])
    a = 0x94EA
    for d, an, al in TITULO:
        rectangulo(v, d, F.B(a, an * al), an, al)
        a += an * al
    r = bytearray(REGS)
    r[7] = 0x07
    v[0x3B00] = 0xD0
    return bytes(v), bytes(r)


def paisaje(n, fondo):
    """0x8F4C-0x8F9B: el paisaje n (0 a 3) solo, sin las nubes, el edificio ni las letras."""
    v = bytearray(0x4000)
    p = 0xAFFE + 12 * n
    pat, c1, c2, largo, donde, casillas = (F.W(p + 2 * i) for i in range(6))
    v[0x3C00:0x3F00] = bytes([0x10]) * 0x300                             # cielo
    tres(v, 0x2008, F.veces(0xAF70)[0])
    tres(v, 0x2080, bytes([fondo]) * 8)
    tres(v, 0x0020, F.B(0xAF9E, 0x60))
    for k in range(1, 3):
        v[0x120 + 0x800 * k:0x178 + 0x800 * k] = F.B(pat, 0x58)
        v[0x500 + 0x800 * k:0x580 + 0x800 * k] = F.B(pat + 0x58, 0x80)
        v[0x2120 + 0x800 * k:0x2180 + 0x800 * k] = F.veces(c1, fondo)[0][:0x60].ljust(0x60, b"\0")
        v[0x2500 + 0x800 * k:0x2580 + 0x800 * k] = F.veces(c2, fondo)[0][:0x80].ljust(0x80, b"\0")
    v[donde:donde + largo] = F.B(casillas, largo)
    r = bytearray(REGS)
    r[2] = 15
    v[0x3B00] = 0xD0
    return bytes(v), bytes(r)


def linea(v, a, b, color=15):
    """El LINE del BASIC del MSX en SCREEN 2: siempre de arriba abajo, y un paso de lado cada vez que la cuenta baja de 1."""
    (x0, y0), (x1, y1) = sorted((a, b), key=lambda p: p[1])
    dx, dy = abs(x1 - x0), abs(y1 - y0)
    largo, corto = max(dx, dy), min(dx, dy)
    sx, sy = (x1 > x0) - (x1 < x0), (y1 > y0) - (y1 < y0)
    e, x, y = (largo + 1) // 2, x0, y0
    for _ in range(largo + 1):
        d = (y // 8) * 256 + (x // 8) * 8 + y % 8
        v[d] |= 0x80 >> (x % 8)
        v[0x2000 + d] = v[0x2000 + d] & 15 | color << 4
        e -= corto
        salta = e <= 0
        if salta:
            e += largo
        if dx >= dy:
            x += sx
            y += sy if salta else 0
        else:
            y += sy
            x += sx if salta else 0


def mapa():
    """Lo que dibujan las lineas 80 a 160 del programa en BASIC."""
    v = bytearray(0x4000)
    v[0x2000:0x3800] = bytes([0x05]) * 0x1800
    v[0x3800:0x3B00] = bytes(range(256)) * 3
    v[0x3B00] = 0xD0
    for ln in F.contorno()[0]:
        for a, b in zip(ln, ln[1:]):
            linea(v, a, b)
    r = bytearray(REGS)
    r[7] = 0x07
    return bytes(v), bytes(r)


def nombre(v, d, tres_letras, cierre):
    """0x91C3: tres letras y la que cierra, en las 16 casillas que empiezan en d."""
    c = list(tres_letras)
    if c[0] < 4:
        cierre, c[0] = c[0], 0x64
    for i, k in enumerate(c + [cierre]):
        tres(v, d + 32 * i, F.letra(k))


def tierra(n, cielo=4, vuelta=1, visitadas=None, cual=None):
    """La pagina de tierra de la provincia n, con todo ya escrito y nadie saludando. Da la VRAM y los registros."""
    p = F.provincias()[n - 1]
    v = bytearray(paisaje(p["paisaje"], cielo)[0])
    color = 0xF0 | cielo
    for d in range(0x2500, 0x2800, 0x100):
        tres(v, d, bytes([color]) * 0x80) if d == 0x2700 else tres(v, d, bytes([color]) * 0x80, 1)
    for d in (0x2200, 0x2300):
        tres(v, d, bytes([color]) * 0x80)
    tres(v, 0x2400, bytes([0x1F]) * 0x80)
    tres(v, 0x2000, bytes([0xF5]) * 8)                                  # las ventanas: la casilla 0, como la dejo el SCREEN 2
    v[0x2280:0x22E0] = bytes([color]) * 0x60
    nombre(v, 0x200, F.B(0x9D12, 3), 0x66)
    nombre(v, 0x300, p["nombre"], 4)
    nombre(v, 0x400, p["capital"], 0)
    v[0x2010:0x2060] = bytes([color]) * 0x50
    f = fuente(cual)
    for i, c in enumerate(F.B(p["dir"] + 9, 10)):
        v[0x10 + 8 * i:0x18 + 8 * i] = f[8 * c:8 * c + 8]
    a = 0xA841 + 13 * p["icono"]
    v[0x780:0x788] = F.B(a, 8)
    v[0x2780:0x2788] = F.veces(a + 8, cielo)[0]
    for i, c in enumerate("%d%02d" % (vuelta, visitadas if visitadas is not None else n)):
        v[0x280 + 32 * i:0x2A0 + 32 * i] = F.B(0xB8BF + 32 * int(c), 32)
    for k in (1, 2):
        v[0x2020 + 0x800 * k:0x2030 + 0x800 * k] = F.veces(0x902C, cielo)[0]
    rectangulo(v, 0x3C01, F.B(0x9568, 4), 2, 2)
    rectangulo(v, 0x3C04, F.B(0x956C, 8), 4, 2)
    for i in range(5):
        rectangulo(v, F.W(0x9734 + 2 * i), F.B(0x9730, 4), 2, 2)
    # el edificio
    d = 0x3D6A
    for _ in range(5):
        v[d:d + 11] = bytes([0x2F]) * 11
        v[d + 32:d + 43] = bytes([0x2F, 0] * 6)[:11]
        d += 64
    v[d:d + 11] = v[d + 32:d + 43] = bytes([0x2F]) * 11
    rectangulo(v, 0x3EAE, F.B(0x8E43, 6), 3, 2)
    rectangulo(v, 0x3D6A, F.B(0x8E4A, 8), 2, 4)
    rectangulo(v, 0x3D73, F.B(0x8E4A, 8), 2, 4)
    for i in range(16):
        g = F.W(0x970C + 2 * i)
        if g >= 0x3C00:
            v[g] = 4 if i < 4 or i >= 10 else 6
            if i < 10:
                v[g + 32] = 5 if i < 4 else 7
    # lo que escriben el avion y el rodillo
    for i in range(7):
        rectangulo(v, F.W(0x96DC + 2 * i), F.B(0x96F0 + 4 * i, 4), 2, 2)
    v[0x3CEA:0x3CF6] = F.B(0x9644, 12)
    rectangulo(v, 0x3D6F, F.B(0x9630, 18), 2, 9)
    s = F.sprites()
    v[0x1A80:0x1AC0] = b"".join(s["posado"])
    v[0x1980:0x19E0] = b"".join(s["rodillo"])
    b = F.B(0x9696, 12)
    v[0x3B00:0x3B08] = bytes([0x48, 0x78, 0x50, 1, 0x48, 0x78, 0x54, 15])
    v[0x3B08:0x3B14] = b"".join(bytes([b[4 * i] + 72]) + b[4 * i + 1:4 * i + 4] for i in range(3))
    v[0x3B14] = 0xD0
    r = bytearray(REGS)
    r[2], r[7] = 15, 7
    return bytes(v), bytes(r)
