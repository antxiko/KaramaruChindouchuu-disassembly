#!/usr/bin/env python3
"""Lo que hace cada linea del programa en BASIC, en castellano y en ingles. El texto de las lineas sale de tools/basic.py."""

LINEAS = {
    10: ("La fecha que dejó puesta quien hizo el cartucho: 20 de abril de 1984", "The date left by whoever made the cartridge: 20 April 1984"),
    20: ("Letras blancas, fondo azul y borde azul claro. Aquí se vuelve cuando se acaba la partida", "White letters, blue background and light blue border. It comes back here when the game is over"),
    30: ("Comprueba la ROM, prepara la pantalla y borra la memoria del juego", "Checks the ROM, sets up the screen and clears the game's memory"),
    40: ("A, B, C y D son números enteros: JPGET e IDLE dejan en ellas dos bytes", "A, B, C and D are integers: JPGET and IDLE leave two bytes in them"),
    50: ("La pantalla de gráficos, en blanco", "The graphics screen, blank"),
    60: ("La portada. Vuelve cuando se pulsa el botón o cuando se acaba el tiempo", "The title screen. It returns when the button is pressed or when time runs out"),
    70: ("Ahora el fondo es azul claro: el mar", "Now the background is light blue: the sea"),
    80: ("Pantalla limpia para el mapa", "A clean screen for the map"),
    90: ("El primer punto de una línea", "The first point of a line"),
    100: ("Y el siguiente", "And the next one"),
    110: ("Si no es un punto, ha acabado la línea", "If it is not a point, the line is finished"),
    120: ("Une los dos", "Joins the two"),
    130: ("El segundo pasa a ser el primero", "The second becomes the first"),
    140: ("y también su altura", "and its height too"),
    150: ("A por otro", "On to another"),
    160: ("Con un 0 empieza otra línea; con un 1 está el mapa entero", "With a 0 another line starts; with a 1 the whole map is done"),
    170: ("El juego. Vuelve con un punto dentro de la provincia que se acaba de visitar, o con un 0 o un 1 en A", "The game. It returns with a point inside the prefecture just visited, or with a 0 or a 1 in A"),
    180: ("1: se acabó la partida, o la demostración. A la portada", "1: the game, or the demo, is over. To the title screen"),
    190: ("0: visitadas las 47. Un mapa en blanco y otra vuelta", "0: all 47 visited. A blank map and another round"),
    200: ("Colorea la provincia visitada, hasta donde llegan las líneas", "Colours the visited prefecture in, up to its lines"),
    210: ("Y sigue el juego donde estaba", "And the game goes on where it was"),
    220: ("El final del programa", "The end of the program"),
}
