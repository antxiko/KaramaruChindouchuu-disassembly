"""Lo que se afirma del cartucho, comprobado contra sus bytes y su listado."""

import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import basic  # noqa: E402
import formatos as F  # noqa: E402
import traduce as T  # noqa: E402
from programa import LINEAS  # noqa: E402

INS, ASM = {}, ""
with open(os.path.join(RAIZ, "src", "karamaru.asm"), encoding="utf-8") as _f:
    ASM = _f.read()
for _ln in ASM.splitlines():
    _g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", _ln)
    if _g and not _g.group(1).startswith("def"):
        INS[int(_g.group(2), 16)] = re.sub(r"\s+", " ", _g.group(1)).strip()

PROGRAMA = {n: s for _, _, n, s in basic.lineas(F.B)}


def quien(texto):
    return sorted(a for a, i in INS.items() if texto in i)


class Cartucho(unittest.TestCase):
    def test_cabecera(self):
        self.assertEqual(F.B(0x8000, 16), b"AB\0\0\x10\x80\0\0\x00\xBE" + bytes(6))
        self.assertEqual((len(F.ROM.b), sum(F.ROM.b) & 255), (16384, 0))

    def test_ordenes(self):
        self.assertEqual(F.B(0x8091, 24).split(b"\0")[:4], [b"PRGTOP", b"JPGET", b"TITLE", b"IDLE"])
        self.assertEqual([F.W(0x80A9 + 2 * i) for i in range(4)], [0x80B1, 0x810D, 0x8129, 0x81F5])

    def test_tablas_detras_de_la_llamada(self):
        self.assertEqual([a + 3 for a in quien("call salta") if "tabla" not in INS[a]], [0x814D, 0x8219, 0x857D, 0x894E, 0x8AF1])

    def test_lo_que_no_se_usa(self):
        usado = " ".join(INS.values())
        for a in ("0966ah", "095ceh", "0bc31h", "0bc32h"):
            self.assertNotIn(a, usado)
        self.assertEqual(sum(F.W(0x970C + 2 * i) == 0x3801 for i in range(16)), 6)
        self.assertEqual(F.B(0xBC31, 78), F.B(0xBBB1, 78))
        self.assertEqual(F.B(0xBC00, 0x400).count(0xFD), 581)

    def test_deja_byte_dos_veces(self):
        self.assertEqual(quien("deja_byte"), [0x8984])
        self.assertEqual(INS[0x8990], "call paso_siguiente")

    def test_la_voz_de_231(self):
        self.assertEqual([F.B(0x9788 + 4 * i, 4) for i in range(3)], [b"\xA8\x98\xE7\0", b"\xC5\x98\x0B\0", b"\xE0\x98\x09\0"])
        self.assertEqual(0x98A8 + 13, 0x98B5)                          # donde empieza la voz B de la llegada
        self.assertEqual(F.W(0x9774), 0x98B5)
        self.assertGreater(0x98A8 + 231, 0x9934)


class Basic(unittest.TestCase):
    def test_el_programa_entero(self):
        ls = basic.lineas(F.B)
        self.assertEqual([n for _, _, n, _ in ls], list(range(10, 221, 10)))
        self.assertEqual((ls[0][0], ls[-1][1], ls[-1][1] - ls[0][0]), (0xBE01, 0xBF30, 303))
        self.assertEqual(sorted(LINEAS), sorted(PROGRAMA))
        self.assertEqual((PROGRAMA[10], PROGRAMA[220]), ('REM "20TH-APR-84"', 'REM "BOTTOM"'))

    def test_esta_en_el_asm(self):
        for n, s in PROGRAMA.items():
            self.assertIn("DATOS basic_%d: %d %s  --  " % (n, n, s), ASM)


class Datos(unittest.TestCase):
    def test_acaban_donde_deben(self):
        a = F.LETRAS
        for i in range(F.N_LETRAS):
            a += F.B(F.LARGOS + i)[0]
            d, fin = F.grupos(a, 4)
            self.assertEqual(len(d), 32)
        self.assertEqual(fin, F.LARGOS)
        self.assertEqual(F.sprites()["fin"], 0xAB0E)
        lineas, fin = F.contorno()
        self.assertEqual((len(lineas), fin), (30, 0xAE70))
        self.assertEqual(F.veces(F.veces(0xAF70)[1])[1], 0xAF9E)

    def test_provincias(self):
        p = F.provincias()
        self.assertEqual((len(p), 0x9934 + 47 * 21, len(T.PROVINCIAS)), (47, 0x9D0F, 47))
        for q in p:                                                    # el centro de cada una es suyo, y no de otra
            self.assertEqual(next(r["n"] for r in p if abs(r["y"] - q["y"]) <= r["dy"] and abs(r["x"] - q["x"]) <= r["dx"]), q["n"])
        self.assertEqual([(T.marca(n), T.capital(n), p[n - 1]["kana"]) for n in (1, 9, 13, 26, 30, 47)],
                         [("北海道", "札幌市", "ゆき まつり"), ("栃木県", "宇都宮市", "とうしょうぐう"), ("東京都", "東京都", "こうきょ"),
                          ("京都府", "京都市", "きよみず でら"), ("和歌山県", "和歌山市", "こうや さん"), ("沖縄県", "那覇市", "しゅれい もん")])
        self.assertEqual([q["n"] for q in p if q["paisaje"] == 3], [13, 27])

    def test_niveles(self):
        self.assertEqual([F.B(0x94C2 + 5 * n, 5).hex() for n in range(8)],
                         ["0000020044", "1000022099", "3000022011", "3000026011", "1010016044", "3010016044", "303001e099", "307001e011"])

    def test_textos(self):
        def lee(a, n):
            return "".join(chr(0x30 + c - 0xA0) if 0xA0 <= c < 0xB0 else chr(0x40 + c - 0xC0) if 0xC0 <= c < 0xD0 else
                           chr(0x50 + c - 0xE0) if 0xE0 <= c < 0xEB else {0xEC: "©", 0xED: ".", 0xEB: ">"}.get(c, " ") for c in F.B(a, n))
        self.assertEqual(lee(0x9532, 54), "© HAL  1984BY KATSUHIKO.KNORICO.YISAO.D> 1 PLAYER ONLY")
        self.assertEqual(lee(0x95C8, 80), "TARGET1 PLAY ONLYSTART POINTSELECTUSEJOY STICKOR CURSOLGAME STARTATTACK OR SPACE")
        self.assertEqual(lee(0x9618, 24), "PLAYER READYGAME  OVER  ")


if __name__ == "__main__":
    unittest.main()
