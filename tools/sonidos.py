#!/usr/bin/env python3
"""Los once sonidos de Karamaru Chindou-chuu, sacados ejecutando su propio motor: 0x938C para empezarlos y 0xB9FF, sesenta
veces por segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py. El del vuelo, que el juego repite, va cuatro veces.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)

SONIDOS = {1: "ultimos", 2: "aviso", 3: "vuelo", 5: "salida", 6: "despegue", 7: "llegada", 8: "tierra", 9: "vuelta_completa",
           10: "golpe", 11: "final"}
VECES = {"vuelo": 4}


def llama(g, d):
    g.sp = 0xEB80
    g._push(0xFFF0)
    g.pc = d
    while g.pc != 0xFFF0:
        g.paso()


def captura(n, veces=1):
    """Las escrituras al PSG, cuadro a cuadro, hasta que las voces callan."""
    from cartucho_run import Cartucho
    g = Cartucho()
    m = g.mem
    while m[0xFD9F] != 0xC3 or m[0xE302] != 3:
        g.un_cuadro()
    g.iff = False
    m[0xE00A], m[0xE313] = 1, 0xFF
    out = []

    def acaba():
        """Las tres voces han acabado. La voz C de la 9 tiene mal puesto el largo y no acaba: esa no se espera."""
        return all(m[0xE00E + 14 * v] == m[0xE00F + 14 * v] and not m[0xE018 + 14 * v] for v in range(2 if n == 9 else 3))
    for _ in range(veces):
        m[0xE31E] = n
        llama(g, 0x938C)
        assert m[0xE31E] == 0
        while True:
            g.psg_escr = []
            llama(g, 0xB9FF)
            out.append(g.psg_escr)
            if acaba():
                break
            assert len(out) < 6000, n
    return out


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, nombre in SONIDOS.items():
        k = VECES.get(nombre, 1)
        c = captura(n, k)
        assert not ps.sonido_mudo(c), nombre
        ps.a_mp3(ps.sintetiza(c + [[]] * 12, 60, {7: 0xB8}), os.path.join(carpeta, nombre + ".mp3"))
        print(n, nombre, len(c), "cuadros, %.2f s" % (len(c) / 60), flush=True)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "docs/audio")
