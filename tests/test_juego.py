#!/usr/bin/env python3
"""Lo que se cuenta del juego, contra el cartucho ejecutado en tools/cartucho_run.py. Hace falta una BIOS japonesa de MSX1 con
su BASIC (32 KB)."""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools"))
import formatos as F  # noqa: E402
import pantallas as P  # noqa: E402
from cartucho_run import Cartucho, bios  # noqa: E402
from partida import TECLAS, Partida  # noqa: E402
from vdp import tela  # noqa: E402

if not bios():
    raise RuntimeError("hace falta la ROM de una BIOS japonesa de MSX1 con su BASIC: ponla en la variable MSX_BIOS")


def puntos(v):
    return [[bool(v[(y // 8) * 256 + (x // 8) * 8 + y % 8] & (0x80 >> x % 8)) for x in range(144, 256)] for y in range(192)]


class Arranque(unittest.TestCase):
    def test_portada_mapa_y_dibujos(self):
        """La portada entera, el mapa punto por punto y los dibujos que monta en la RAM, iguales que los de tools/."""
        g = Partida()
        m = g.mem
        g.hasta(lambda: m[0xFD9F] == 0xC3 and g.parte() == 1 and m[0xE30E] == 0xE0)
        self.assertEqual(tela(*P.titulo()), tela(bytes(g.vdp.vram), bytes(g.vdp.regs)))
        g.pulsa("espacio")
        g.hasta(lambda: m[0xE313] == 0xFF)
        g.pulsa()
        g.hasta(lambda: g.parte() == 0)
        g.hasta(lambda: g.parte() == 1)
        g.cuadros(30)
        self.assertEqual(puntos(P.mapa()[0]), puntos(g.vdp.vram))
        s = F.sprites()
        self.assertEqual(b"".join(b"".join(q) for q in s["alas"]), bytes(m[0xE3FF:0xE7FF]))
        self.assertEqual(b"".join([s["nube"], s["nubecilla"], *s["aguila"][0], *s["aguila"][1], *s["rodillo"], *s["avion"], *s["guia"]]),
                         bytes(g.vdp.vram[0x1840:0x1A60]))

    def test_un_byte_cambiado_128_pitidos(self):
        g = Cartucho()
        g.mem[0xBD00] ^= 1
        n = 0
        while g.mem[0xFD9F] != 0xC3:
            if g.pc == 0x00C0:
                n += 1
            if g.ciclos >= 59736:
                g.ciclos -= 59736
                g.cuadro += 1
                g.pend = True
            if g.pend and g.puede():
                g.pend = False
                g.interrumpe()
            g.paso()
            self.assertLess(g.cuadro, 3000)
        self.assertEqual(n, 128)

    def test_el_trackball(self):
        g = Partida(bola=True)
        m = g.mem
        g.hasta(lambda: m[0xFD9F] == 0xC3 and g.parte() == 1 and m[0xE30E] == 0xE0)
        self.assertEqual(m[0xE037], 0xFF)
        g.boton_bola = True
        g.hasta(lambda: m[0xE313] == 0xFF)
        g.boton_bola = False
        g.hasta(lambda: g.parte() == 0)
        g.hasta(lambda: g.parte() == 1)
        g.cuadros(12)
        x = m[0xE38D]
        for _ in range(60):
            g.rueda[0] = -8
            g.un_cuadro()
        self.assertNotEqual(m[0xE38D], x)
        self.assertEqual(g.parte(), 1)


class Juego(unittest.TestCase):
    def vuela(self, desde, hasta, visitadas=0):
        g = Partida()
        g.empieza()
        g.sale_de(desde)
        g.casi_acaba(hasta, visitadas)
        g.hasta(lambda: g.parte() == 4)
        return g

    def test_llega_y_la_pagina_de_tierra(self):
        """De Kioto a Osaka: el tiempo que da, los dos pasos seguidos y la pagina, igual que la de tools/ menos los brazos."""
        g = self.vuela(26, 27)
        m = g.mem
        a, b = F.provincias()[25], F.provincias()[26]
        t = (abs(a["y"] - b["y"]) + abs(a["x"] - b["x"])) // 2 + 10
        self.assertEqual(m[0xE31A] * 100 + m[0xE31B] * 10 + m[0xE31C], t)
        pasos = []
        g.cada = lambda q: pasos.append(m[0xE311]) if q.parte() == 5 else None
        self.assertTrue(g.vuela())
        g.hasta(lambda: m[0xE312] == 2)
        self.assertNotIn(1, pasos)                                     # las vueltas, saltadas
        v, r = P.tierra(27, 4, 1, 1)
        q, z = tela(v, r, False), tela(bytes(g.vdp.vram), bytes(g.vdp.regs), False)
        otras = {(y // 8, x // 8) for y in range(192) for x in range(256) if q[y][x] != z[y][x]}
        brazos = set()
        for i in range(16):
            c = F.W(0x970C + 2 * i) - 0x3C00
            brazos |= {(c // 32, c % 32 - 1), (c // 32, c % 32 + 1)}
        self.assertLessEqual(otras, brazos)
        self.assertNotEqual(m[0xE8CE - 26], 0)

    def test_llegar_y_chocar_a_la_vez_cuenta_dos_veces(self):
        """CAMBIA LA MEMORIA: un aguila encima de Karamaru en el instante en que el programa apunta la visita."""
        g = self.vuela(26, 27)
        m = g.mem
        while True:
            g.pulsa("espacio", *TECLAS[g.rumbo()])
            try:
                g.hasta_pc(0x8CF3, 4)
                break
            except AssertionError:
                self.assertEqual(g.parte(), 4)
        m[0xE396:0xE39A] = bytes([0x57, 0x60, 0x1C, 0x87])
        g.pulsa()
        g.hasta(lambda: g.parte() == 3)
        self.assertEqual((m[0xE302], g.destino(), m[0xE316]), (2, 27, 1))
        self.assertTrue(g.vuela())
        self.assertEqual(m[0xE316], 2)

    def test_las_47(self):
        """CAMBIA LA MEMORIA: 46 visitadas. La ultima: una vida mas, la voz que se pasa de largo y otra vuelta."""
        g = self.vuela(26, 27, 46)
        m = g.mem
        self.assertEqual(m[0xE304:0xE309], F.B(0x94C2 + 15, 5))        # el nivel 4
        self.assertTrue(g.vuela())
        g.hasta(lambda: g.parte() == 2)
        self.assertEqual((m[0xE302], m[0xE02A], m[0xE02B]), (4, 231, 16))
        self.assertEqual(g.maq.psg[10] & 31, 0)                        # y esta callada
        g.hasta(lambda: g.parte() == 0)
        self.assertEqual((m[0xE316], m[0xE302]), (47, 4))
        g.hasta(lambda: g.parte() == 1)
        g.cuadros(30)
        g.sale_de(13)
        self.assertEqual((m[0xE303], m[0xE316]), (2, 0))


if __name__ == "__main__":
    unittest.main()
