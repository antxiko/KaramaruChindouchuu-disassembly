#!/usr/bin/env python3
"""Un jugador para grabar partidas de verdad con las teclas. Lo que mira, del listado:

  0xE310   en que parte va el juego: 1 elegir la salida, 3 el despegue, 4 el vuelo, 5 la llegada o el golpe, 6 el final
  0xE32A, 0xE32C   donde esta en el mapa; 0xE32D, 0xE32E, el centro de la provincia de destino
  0xE396   las seis aguilas y las diez nubes: Y, X, dibujo y color
Vuela derecho al destino con el boton pulsado y, si el choque se ve venir, elige otra de las ocho direcciones.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cartucho_run import Cartucho  # noqa: E402
import formatos as F  # noqa: E402

TECLAS = {0: (), 1: ("arriba",), 2: ("arriba", "der"), 3: ("der",), 4: ("abajo", "der"), 5: ("abajo",), 6: ("abajo", "izq"),
          7: ("izq",), 8: ("arriba", "izq")}


def signo(v):
    return v - 256 if v > 127 else v


PASOS = {d: tuple(signo(v) for v in F.B(0x9658 + 2 * d, 2)) for d in range(1, 9)}      # (baja, a la derecha)


class Partida(Cartucho):
    def __init__(self, bola=False, cada=None):
        super().__init__(bola=bola)
        self.cada = cada

    def un_cuadro(self):
        super().un_cuadro()
        if self.cada:
            self.cada(self)

    def hasta(self, cond, tope=20000):
        while not cond():
            self.un_cuadro()
            tope -= 1
            assert tope, "no llega: pc %04X parte %d" % (self.pc, self.mem[0xE310])

    def parte(self):
        return self.mem[0xE310]

    def empieza(self):
        """Arranca, y en la portada pulsa la barra: hasta poder elegir la salida."""
        m = self.mem
        self.hasta(lambda: m[0xFD9F] == 0xC3 and self.parte() == 1 and m[0xE30E] == 0xE0)
        self.pulsa("espacio")
        self.hasta(lambda: m[0xE313] == 0xFF)
        self.pulsa()
        self.hasta(lambda: self.parte() == 0)
        self.hasta(lambda: self.parte() == 1)
        self.cuadros(12)

    def sale_de(self, n=13):
        """Lleva el punto hasta el centro de la provincia n y pulsa."""
        p = F.provincias()[n - 1]
        m = self.mem

        def lejos():
            return p["y"] - m[0xE38C], p["x"] - m[0xE38D]
        while True:
            y, x = lejos()
            v, h = (y > 2) - (y < -2), (x > 2) - (x < -2)
            if not v and not h:
                break
            self.pulsa(*(("arriba",) if v < 0 else ("abajo",) if v else ()), *(("izq",) if h < 0 else ("der",) if h else ()))
            self.un_cuadro()
        self.pulsa()
        self.cuadros(24)
        self.pulsa("espacio")
        self.hasta(lambda: self.parte() > 1)
        self.pulsa()

    def riesgo(self, d, cuadros=80, nubes=True):
        """Cuantos cuadros faltan para tocar un aguila (o una nube enfadada) si vuela hacia d; None si ninguno."""
        m = self.mem
        py, px = PASOS[d]
        r = max(4, m[0xE327])
        mejor = None
        for i in range(16):
            y, x, dib, col = m[0xE396 + 4 * i:0xE39A + 4 * i]
            if y & 0xF0 == 0xD0 or (i >= 6 and (col != 0x8E or not nubes)):
                continue
            y = y - 256 if y >= 0xE0 else y
            vy = vx = 0
            if i < 6:
                v = ((2 if col == 0x87 else 3) + (m[0xE306] & 1)) / 8
                v = v if dib & 8 else -v
                if dib & 4:
                    vx = v
                else:
                    vy = v
            vy -= py / (2 * r)
            vx -= px / (2 * r)
            for t in range(0, cuadros, 2):
                if -10 <= y + vy * t - 0x57 <= 11 and -11 <= x + vx * t - 0x60 <= 10:
                    if i < 6:
                        t -= 10
                    mejor = t if mejor is None else min(mejor, t)
                    break
        return mejor

    def rumbo(self):
        m = self.mem
        y, x = m[0xE32D] - m[0xE32A], m[0xE32E] - m[0xE32C]
        v = 0 if abs(y) < 1 else y
        h = 0 if abs(x) < 1 else x
        largo = max(1, (v * v + h * h) ** 0.5)
        notas = []
        for d, (py, px) in PASOS.items():
            q = (py * v + px * h) / largo / 3
            t = self.riesgo(d)
            notas.append((q - (0 if t is None else 6 * (1 - max(t, 0) / 80) + 0.6), d))
        return max(notas)[1]

    def vuela(self, choca=False):
        """Hasta que llega o le dan. True si ha llegado."""
        m = self.mem
        self.hasta(lambda: self.parte() == 4)
        while self.parte() == 4:
            if choca:
                self.pulsa()
            elif self.cuadro % 4 == 0:
                self.pulsa("espacio", *TECLAS[self.rumbo()])
            self.un_cuadro()
        self.pulsa()
        self.un_cuadro()                                               # el cuadro puede haberse partido antes de mirar los golpes
        return not m[0xE332]

    def casi_acaba(self, queda, cuantas=46):
        """CAMBIA LA MEMORIA: da por visitadas todas menos una, justo antes de sortear el primer destino. Con cuantas=0 solo sirve
        para elegir el destino."""
        m = self.mem
        assert self.parte() == 2, self.parte()
        for i in range(47):
            m[0xE8CE - i] = 0 if i == queda - 1 else 0xFF
        m[0xE316], m[0xE317], m[0xE318] = cuantas, cuantas // 10, cuantas % 10

    def pon_visitadas(self, cuantas):
        """CAMBIA LA MEMORIA: el contador de visitadas, que decide el nivel, justo antes de sortear el primer destino."""
        m = self.mem
        assert self.parte() == 2, self.parte()
        m[0xE316], m[0xE317], m[0xE318] = cuantas, cuantas // 10, cuantas % 10

    def hasta_pc(self, pc, tope=4000):
        """Hasta que el programa pasa por esa direccion; se queda ahi, a mitad de cuadro."""
        n = self.cuadro
        while self.pc != pc:
            if self.ciclos >= 59736:
                self.ciclos -= 59736
                self.cuadro += 1
                self.pend = True
                self.psg_escr = []
                assert self.cuadro - n < tope, "no pasa por %04X" % pc
            if self.pend and self.puede():
                self.pend = False
                self.interrumpe()
                continue
            self.paso()

    def destino(self):
        """Que provincia es el destino."""
        a = self.mem[0xE320] | self.mem[0xE321] << 8
        return (a - 0x9936) // 21 + 1


if __name__ == "__main__":
    g = Partida()
    g.empieza()
    g.sale_de(int(sys.argv[1]) if len(sys.argv) > 1 else 13)
    for _ in range(int(sys.argv[2]) if len(sys.argv) > 2 else 6):
        g.hasta(lambda: g.parte() == 4)
        q = F.provincias()[g.destino() - 1]
        t = g.mem[0xE31A:0xE31D]
        a = g.cuadro
        ok = g.vuela()
        print("cuadro", a, F.nombre(q["nombre"]), "tiempo", list(t), "tarda %.1f s" % ((g.cuadro - a) / 60), "llega" if ok else "golpe",
              "vidas", g.mem[0xE302], "visitadas", g.mem[0xE316], flush=True)
        g.cuadros(100)
        g.hasta(lambda: g.parte() in (2, 3, 6))
        if g.parte() == 6:
            break
