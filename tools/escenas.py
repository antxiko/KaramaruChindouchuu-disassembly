#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado y jugado con las teclas (tools/partida.py). No se cambia nada en la memoria, salvo en la de la nube
enfadada, que pone el contador de visitadas en 16. La gira entera
por las 47 provincias tarda cosa de una hora; las demas escenas, minutos.

Uso: escenas.py <carpeta> [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from partida import TECLAS, Partida  # noqa: E402
from vdp import Gif  # noqa: E402

CADA = 3


class Camara:
    """Un fotograma cuando cambia lo que se ve, como mucho uno cada tres cuadros."""
    def __init__(self, cada=CADA):
        self.v, self.clave, self.n, self.graba, self.cada = [], None, 0, True, cada

    def __call__(self, g):
        if not self.graba:
            return
        self.n += 1
        if self.n % self.cada:
            return
        c = bytes(g.vdp.vram) + bytes(g.vdp.regs)
        if c == self.clave:
            self.v[-1][1] += self.cada
        else:
            self.clave = c
            self.v.append([g.foto(1), self.cada])

    def guarda(self, ruta):
        gf = Gif()
        for im, n in self.v:
            gf.pon(im, n)
        gf.guarda(ruta)
        print(os.path.basename(ruta), len(gf), "fotogramas, %.1f s" % (sum(gf.durs) / 1000), flush=True)


def demostracion(d):
    cam = Camara(6)
    g = Partida()
    g.hasta(lambda: g.mem[0xFD9F] == 0xC3 and g.parte() == 1 and g.mem[0xE30E] == 30)
    g.cada = cam
    g.hasta(lambda: g.parte() == 4)
    g.cuadros(720)
    cam.guarda(d + "demostracion.gif")


def salida(d):
    """El BASIC dibuja el mapa, se elige Kioto y pasa el avion con el destino."""
    cam = Camara(4)
    g = Partida(cada=cam)
    cam.graba = False
    m = g.mem
    g.hasta(lambda: m[0xFD9F] == 0xC3 and g.parte() == 1 and m[0xE30E] == 0xE0)
    g.pulsa("espacio")
    g.hasta(lambda: m[0xE313] == 0xFF)
    g.pulsa()
    g.hasta(lambda: g.parte() == 0)
    g.cuadros(20)
    cam.graba = True
    g.hasta(lambda: g.parte() == 1)
    g.cuadros(60)
    g.sale_de(26)
    cam.guarda(d + "salida.gif")
    cam = Camara(3)
    g.cada = cam
    g.hasta(lambda: g.parte() == 4)
    g.cuadros(6)
    cam.guarda(d + "despegue.gif")


def hasta_vuelo(n=13, visitadas=0):
    g = Partida()
    g.empieza()
    g.sale_de(n)
    if visitadas:
        g.pon_visitadas(visitadas)
    g.hasta(lambda: g.parte() == 4)
    return g


def vuelo(d):
    """El final de un vuelo, la provincia que se colorea y la pagina de tierra."""
    g = hasta_vuelo()
    cam = Camara(3)
    m = g.mem
    cam.graba = False

    def cada(q):
        if not cam.graba and abs(m[0xE32A] - m[0xE32D]) + abs(m[0xE32C] - m[0xE32E]) < 34:
            cam.graba = True
        cam(q)
    g.cada = cada
    assert g.vuela()
    g.hasta(lambda: m[0xE311] == 3)
    cam.guarda(d + "vuelo.gif")
    cam = Camara(3)
    g.cada = cam
    g.hasta(lambda: g.parte() == 2)
    cam.guarda(d + "llegada.gif")


def golpe(d):
    """Sin tocar nada hasta que le da un aguila; y sin vidas, el final. La tercera vez."""
    g = hasta_vuelo()
    cam = Camara(3)
    m = g.mem
    for k in range(3):
        g.hasta(lambda: g.parte() == 4)
        g.pulsa()
        antes = []
        while g.parte() == 4:
            g.un_cuadro()
            if g.cuadro % 3 == 0:
                antes.append(g.foto(1))
                antes = antes[-40:]
        assert m[0xE332]
        if k == 2:
            cam.v = [[i, 3] for i in antes]
            g.cada = cam
        g.hasta(lambda: g.parte() in (2, 3, 6))
    g.hasta(lambda: g.parte() == 0)
    cam.guarda(d + "golpe.gif")


def busca_nube(g, color, tope=40000):
    """Vuela hacia la primera nube de ese color que aparezca, hasta tocarla. Entre tanto da vueltas sin llegar a ningun sitio."""
    m = g.mem
    for _ in range(tope):
        if g.parte() != 4:
            if g.parte() in (0, 1, 6):
                return False
            g.pulsa()
            g.un_cuadro()
            continue
        v = [(m[0xE3AE + 4 * i], m[0xE3AF + 4 * i]) for i in range(10)
             if m[0xE3B1 + 4 * i] == color and m[0xE3AE + 4 * i] & 0xF0 != 0xD0]
        if g.cuadro % 4 == 0:
            r = None
            if v:
                y, x = min(v, key=lambda p: abs((p[0] if p[0] < 224 else p[0] - 256) - 0x57) + abs(p[1] - 0x60))
                y = y - 256 if y >= 224 else y
                a, b = y - 0x57, x - 0x60
                r = {(-1, 0): 1, (-1, 1): 2, (0, 1): 3, (1, 1): 4, (1, 0): 5, (1, -1): 6, (0, -1): 7, (-1, -1): 8}.get(
                    ((a > 3) - (a < -3), (b > 3) - (b < -3)))
                t = r and g.riesgo(r, 40, nubes=False)
                if t is not None and t:
                    r = g.rumbo()
            g.pulsa("espacio", *TECLAS[r or g.rumbo()])
        g.un_cuadro()
        if color == 0x8D and m[0xE322]:
            return True
        if color == 0x8E and m[0xE327] >= 0x1E:
            return True
    return False


def con_nube(d, color, nombre, despues, visitadas=0):
    ult = []

    def cada(q):
        if q.cuadro % 3 == 0:
            ult.append(q.foto(1))
            del ult[:-50]
    for n in (13, 26, 20, 40, 4):                                      # si se queda sin vidas, otra partida desde otra provincia
        g = hasta_vuelo(n, visitadas)
        g.cada = cada
        if busca_nube(g, color):
            break
    else:
        raise RuntimeError("no sale")
    cam = Camara(3)
    cam.v = [[i, 3] for i in ult]
    g.cada = cam
    for _ in range(despues):
        if g.cuadro % 4 == 0:
            g.pulsa("espacio", *TECLAS[g.rumbo()])
        g.un_cuadro()
    cam.guarda(d + nombre)


def guia(d):
    con_nube(d, 0x8D, "guia.gif", 420)


def enfadada(d):
    """Solo salen desde el nivel 5: el contador de visitadas se pone a 16, el quinto, para no jugar una hora antes."""
    con_nube(d, 0x8E, "enfadada.gif", 300, 16)


def gira(d, w=None):
    """Las 47 provincias de una vez, con las tres vidas. Deja en w lo que se ve en cada una, y en d los niveles y el final."""
    w = w or os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "work", "gira") + "/"
    os.makedirs(w, exist_ok=True)
    P = F.provincias()
    g = hasta_vuelo()
    m = g.mem
    niveles = set()
    cam = Camara(3)
    while True:
        n, k = g.destino(), m[0xE316]
        t = m[0xE31A] * 100 + m[0xE31B] * 10 + m[0xE31C]
        a = g.cuadro
        if k // 4 not in niveles:
            niveles.add(k // 4)
            for _ in range(900):
                if g.parte() != 4:
                    break
                if g.cuadro % 4 == 0:
                    g.pulsa("espacio", *TECLAS[g.rumbo()])
                g.un_cuadro()
                if m[0xE322] == 0 and sum(m[0xE396 + 4 * i] & 0xF0 != 0xD0 for i in range(6)) >= 4:
                    break
            if k < 32:
                g.foto(1).save(d + "nivel_%02d.png" % (k // 4 + 1))
        ok = g.vuela() if g.parte() == 4 else not m[0xE332]
        print(k, n, F.nombre(P[n - 1]["nombre"]), "tiempo", t, "tarda %.1f" % ((g.cuadro - a) / 60), "llega" if ok else "GOLPE",
              "vidas", m[0xE302], flush=True)
        if ok:
            g.hasta(lambda: m[0xE311] == 2)
            g.cuadros(10)
            g.foto(1).save(w + "mapa_%02d.png" % (k + 1))
            if k == 46:
                g.foto(1).save(d + "mapa_pintado.png")
                g.cada = cam
            g.hasta(lambda: m[0xE312] == 2)
            g.foto(1).save(w + "tierra_%02d.png" % n)
            if k == 46:
                g.hasta(lambda: g.parte() == 0)
                cam.guarda(d + "vuelta_completa.gif")
                g.cada = None
                g.hasta(lambda: g.parte() == 1)
                g.cuadros(5)
                g.foto(1).save(w + "otra_vuelta.png")
                print("vidas", m[0xE302], "vuelta", m[0xE303], "visitadas", m[0xE316])
                return
        g.hasta(lambda: g.parte() in (0, 2, 3, 6))
        assert g.parte() != 6, "se acabo"
        g.hasta(lambda: g.parte() == 4)


ESCENAS = {"demostracion": demostracion, "salida": salida, "vuelo": vuelo, "golpe": golpe, "guia": guia, "enfadada": enfadada,
           "gira": gira}

if __name__ == "__main__":
    d = (sys.argv[1] if len(sys.argv) > 1 else "docs/imagenes").rstrip("/") + "/"
    os.makedirs(d, exist_ok=True)
    for e in sys.argv[2:] or ESCENAS:
        ESCENAS[e](d)
