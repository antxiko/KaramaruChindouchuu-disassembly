# The BASIC program

The cartridge starts a **BASIC program** of 22 lines. It draws the map of Japan, colours in the prefectures and decides when to go back to the title screen. The rest is machine code, behind four new commands.

<style>pre{white-space:pre-wrap;overflow-wrap:anywhere;color:var(--oro);margin:1.6rem 0 .3rem}pre code{white-space:pre-wrap}</style>

This is the whole program, just as it comes out of the ROM (`tools/basic.py`), with what each line does.

    10 REM "20TH-APR-84"

The date left by whoever made the cartridge: 20 April 1984.

    20 COLOR 15,4,7

White letters, blue background and light blue border. It comes back here when the game is over.

    30 CALL PRGTOP

Checks the ROM, sets up the screen and clears the game's memory.

    40 DEFINT A,B,C,D

A, B, C and D are integers: JPGET and IDLE leave two bytes in them.

    50 SCREEN 2

The graphics screen, blank.

    60 CALL TITLE

The title screen. It returns when the button is pressed or when time runs out.

    70 COLOR 15,5,7

Now the background is light blue: the sea.

    80 SCREEN 2

A clean screen for the map.

    90 CALL JPGET (;A,B)

The first point of a line.

    100 CALL JPGET (;C,D)

And the next one.

    110 IF C<2 THEN 160

If it is not a point, the line is finished.

    120 LINE (A,B)-(C,D)

Joins the two.

    130 A=C

The second becomes the first.

    140 B=D

and its height too.

    150 GOTO 100

On to another.

    160 IF C<>1 THEN 90

With a 0 another line starts; with a 1 the whole map is done.

    170 CALL IDLE (;A,B)

The game. It returns with a point inside the prefecture just visited, or with a 0 or a 1 in A.

    180 IF A=1 THEN 20

1: the game, or the demo, is over. To the title screen.

    190 IF A=0 THEN 80

0: all 47 visited. A blank map and another round.

    200 PAINT (A,B)

Colours the visited prefecture in, up to its lines.

    210 GOTO 170

And the game goes on where it was.

    220 REM "BOTTOM"

The end of the program.


## The four commands

| command | address | |
|---|---|---|
| `CALL PRGTOP` | 0x80B1 | checks the ROM and gets everything ready |
| `CALL TITLE` | 0x8129 | the title screen |
| `CALL JPGET (;X,Y)` | 0x810D | the next point of the map |
| `CALL IDLE (;A,B)` | 0x81F5 | the game |

When BASIC finds a CALL, it asks the cartridge whether it is one of its own (`llamada`, 0x8010). What comes after the semicolon are the variables where it leaves the result.

`IDLE` is the whole game, but it cannot colour in a prefecture. When Karamaru gets to one, it **returns to BASIC** with a point inside it, BASIC does the `PAINT` and calls `IDLE` again, which goes on where it was.

## The map

![the map](imagenes/mapa.png)

It is 30 polylines, stored as pairs of X and Y (`contorno`, 0xAC8E). A `0,0` pair lifts the pencil and a `1,0` ends it. In all, 482 bytes.

BASIC's LINE is rewritten in `tools/pantallas.py`, and the map that comes out is the same, point by point, as the one the cartridge draws. The tests check it.
