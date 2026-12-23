#!/usr/bin/env python3
"""EL CONTENIDO de la web de este cartucho: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui.
CODIGO y DATOS los imprime tools/presupuesto.py (make sanity); INSTRUCCIONES, COMENTARIOS y RUTINAS, tools/densidad.py.
"""

NOMBRE = "Karamaru Chindou-chuu"
EDITOR = "HAL Laboratory"
ANIO = 1984
REPOSITORIO = "https://github.com/antxiko/KaramaruChindouchuu-disassembly"
SHA1 = "223337db25c942ece732214aba5dd624b574e9c4"          # karamaru.rom

CODIGO = 5564
DATOS = 10820
RUTINAS = 336
INSTRUCCIONES = 3020
COMENTARIOS = 1623


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Karamaru Chindou-chuu</em> es un juego de HAL Laboratory de 1984 para MSX. Todos los derechos sobre el juego siguen "
          "siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen de la "
          "ROM no se distribuye.",
    "en": "<em>Karamaru Chindou-chuu</em> is a 1984 HAL Laboratory game for the MSX. All rights in the game remain with their "
          "holders. This is preservation, study and documentation work, and the ROM image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Karamaru Chindou-chuu - desensamblado comentado",
        claim="Un cuervo da la vuelta a Jap&oacute;n: <b>47 provincias</b>, y el juego no dice d&oacute;nde est&aacute;n. Aqu&iacute; "
              "est&aacute;n todas, con su nombre, su capital y <b>lo que las hace famosas, le&iacute;do y traducido</b>. Y sus secretos: "
              "una visita que cuenta dos veces, una m&uacute;sica con una voz que no sabe acabar y <b>una l&iacute;nea que en un "
              "MSX europeo no se entiende</b>.",
        ficha=["HAL Laboratory - <b>(c) 1984</b>", "por <b>Katsuhiko K., Norico Y. e Isao D.</b>", "<b>16 KB</b>", "<b>MSX</b>",
               "Volcado <b>223337db...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de "
              "<b>ejecutarla</b> en un Z80 escrito en Python, y las partidas est&aacute;n jugadas con las teclas.",
    ),
    "en": dict(
        titulo="Karamaru Chindou-chuu - commented disassembly",
        claim="A crow goes all the way around Japan: <b>47 prefectures</b>, and the game does not say where they are. Here they all "
              "are, with their name, their capital and <b>what they are famous for, read and translated</b>. And its secrets: a visit "
              "that counts twice, a tune with a voice that does not know how to end and <b>a line that makes no sense on a European "
              "MSX</b>.",
        ficha=["HAL Laboratory - <b>(c) 1984</b>", "by <b>Katsuhiko K., Norico Y. and Isao D.</b>", "<b>16 KB</b>", "<b>MSX</b>",
               "Dump <b>223337db...</b>"],
        aviso="<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or "
              "<b>running it</b> on a Z80 written in Python, and the games are played with the keys.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "EL-JUEGO.html", "The game", "El juego",
      "how to fly, the eagles, the clouds and the eight levels", "c&oacute;mo se vuela, las &aacute;guilas, las nubes y los ocho niveles"),
     ("THE-PREFECTURES.html", "LAS-PROVINCIAS.html", "The prefectures", "Las provincias",
      "all 47, with their screen, their capital and what they are famous for",
      "las 47, con su pantalla, su capital y lo que las hace famosas"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "everything it writes, translated, and the names", "todo lo que escribe, traducido, y los nombres"),
     ("THE-DRAWINGS.html", "LOS-DIBUJOS.html", "The drawings", "Los dibujos",
      "the crow, the eagles and the four landscapes", "el cuervo, las &aacute;guilas y los cuatro paisajes"),
     ("THE-SOUND.html", "EL-SONIDO.html", "The sound", "El sonido",
      "the ten sounds, in MP3", "los diez sonidos, en MP3")],
    [("SECRETS-AND-BUGS.html", "SECRETOS-Y-FALLOS.html", "Secrets and bugs", "Secretos y fallos",
      "the visit that counts twice, the voice that does not end and the trackball",
      "la visita que cuenta dos veces, la voz que no acaba y el trackball")],
    [("THE-PROGRAM.html", "EL-PROGRAMA.html", "The BASIC program", "El programa en BASIC",
      "all 22 lines, and the four new commands", "las 22 l&iacute;neas, y las cuatro &oacute;rdenes nuevas"),
     ("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the ROM, the memory and the tools", "rehacer la ROM, la memoria y las herramientas")],
]

VIEJAS = {}

LOGOTIPO = "titulo.png"
