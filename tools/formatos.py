#!/usr/bin/env python3
"""Los formatos de los datos de Karamaru Chindou-chuu, leidos de la ROM con las mismas reglas que el juego."""
import os
import unicodedata

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORG = 0x8000


class ROM:
    b = open(os.path.join(RAIZ, "karamaru.rom"), "rb").read()


def B(a, n=1):
    return ROM.b[a - ORG:a - ORG + n]


def W(a):
    return ROM.b[a - ORG] | ROM.b[a - ORG + 1] << 8


def grupos(a, n, antes=0):
    """0x915D: n grupos de ocho bytes. Delante de cada uno, un byte de control: un 1 trae un byte nuevo, un 0 repite el anterior."""
    o = []
    for _ in range(n):
        c = B(a)[0]
        for i in range(8):
            if c & (0x80 >> i):
                a += 1
                antes = B(a)[0]
            o.append(antes)
        a += 1
    return bytes(o), a


def veces(a, fondo=None):
    """0x9175, 0x817D y 0x900B: cuantas veces y que byte, hasta un 0. Con fondo, al color de fondo 0 le pone ese (0x9012)."""
    o = b""
    while B(a)[0]:
        n, v = B(a, 2)
        if fondo is not None and not v & 15:
            v |= fondo
        o += bytes([v]) * n
        a += 2
    return o, a + 1


LARGOS = 0xA7E4
LETRAS = 0x9D15
N_LETRAS = 0x6A


def letra(n):
    """0x91D8: el dibujo n, de 16 x 16: columna izquierda y columna derecha."""
    return grupos(LETRAS + sum(B(LARGOS, n + 1)), 4)[0]


# que es cada dibujo: de 65 a 69 ya no son letras sueltas (dos nubes, y "ようこそ" repartido en tres)
KANJI = ("市都道府県北海青森岩手宮城秋田山形福島茨栃木群馬埼玉千葉東京神奈川新潟富石井梨長野岐阜静岡愛知三重滋賀大阪兵庫良和歌鳥取"
         "根広口徳香媛高佐崎熊本分鹿児沖縄札幌盛仙台水戸宇前橋浦横浜金沢甲名古屋津松江那覇　")


KANA = dict(zip(range(0x86, 0xA0), "をぁぃぅぇぉゃゅょっ?あいうえおかきくけこさしすせそ"))
KANA.update(zip(range(0xE0, 0xFE), "たちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわん"))
KANA.update({0: " ", 0xDE: "\u3099", 0xDF: "\u309a"})


def kana(d):
    return unicodedata.normalize("NFC", "".join(KANA[c] for c in d)).rstrip()


def nombre(d):
    """Tres dibujos y el que cierra: 0x91C0. Si el primero es 0, 1, 2 o 3 es el cierre (市 都 道 府); si no, 県 (4) o 市 (0)."""
    if d[0] < 4:
        return "".join(KANJI[c] for c in d[1:]) + KANJI[d[0]]
    return "".join(KANJI[c] for c in d if c != 0x64)


def provincias():
    """0x9934: 47 fichas de 21 bytes."""
    r = []
    for i in range(47):
        a = 0x9934 + 21 * i
        b = B(a, 21)
        r.append(dict(n=i + 1, dir=a, y=b[0], x=b[1], dy=b[2] >> 4, dx=b[2] & 15, nombre=b[3:6], capital=b[6:9], kana=kana(b[9:19]),
                      icono=b[19], paisaje=b[20]))
    return r


def contorno():
    """0xAC8E: los puntos (x, y) del mapa; (0, 0) levanta el lapiz y (1, 0) acaba."""
    a, lineas, u = 0xAC8E, [], []
    while True:
        x, y = B(a, 2)
        a += 2
        if x < 2:
            lineas.append(u)
            u = []
            if x == 1:
                return lineas, a
        else:
            u.append((x, y))


def volteado(s):
    """0x9186: el sprite de 32 bytes, del reves de arriba abajo."""
    return s[15::-1] + s[31:15:-1]


def espejo(s):
    """0x919D: el sprite de 32 bytes, de derecha a izquierda."""
    g = [int("{:08b}".format(v)[::-1], 2) for v in s]
    return bytes(g[16:] + g[:16])


def sprites():
    """Los dibujos que monta 0x82DB en 0xE3FF, con sus giros. alas[0] y [1]: el cuerpo en sus dos posturas; [2] y [3], lo blanco."""
    a, r = 0xA875, {"alas": [], "aguila": []}
    for _ in range(4):
        d, a = grupos(a, 12)
        q = [d[32 * i:32 * i + 32] for i in range(3)]                  # arriba, arriba a la derecha y a la izquierda
        r["alas"].append(q)
    o, a = grupos(a, 24)
    o = [o[32 * i:32 * i + 32] for i in range(6)]
    for _ in range(2):
        arriba, izq = B(a, 32), B(a + 32, 32)
        r["aguila"].append([arriba, izq, volteado(arriba), espejo(izq)])
        a += 64
    z, a = grupos(a, 28)
    z = [z[32 * i:32 * i + 32] for i in range(7)]
    r["fin"] = a
    r.update(posado=(o[0], o[1]), estrellado=(o[2], o[3]), nube=o[4], nubecilla=o[5], rodillo=z[:3], avion=z[3:5], guia=z[5:7])
    r["alas"] = [gira(q) for q in r["alas"]]
    return r


def gira(q):
    """Los ocho, en el orden que quedan en la memoria."""
    a, b, c = q
    v, w = volteado(b), volteado(a)
    return [a, b, c, v, w, espejo(v), espejo(c), espejo(b)]
