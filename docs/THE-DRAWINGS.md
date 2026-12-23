# The drawings

Everything is drawn from the ROM, in its own colours.

## Karamaru

![Karamaru flying](imagenes/karamaru.gif)

*The eight directions, with the two positions of the wings.*

![all the poses](imagenes/karamaru.png)

There are only three directions in the ROM: up, diagonal and sideways. The other five are made at start-up by flipping them (`del_reves`, 0x9186, and `en_espejo`, 0x919D).

The black body is not a sprite, but four background tiles. The sprite is only the white part: the beak, the legs and the tips. That way the hero uses up one of the four that fit on a line, and leaves room for the eagles.

![perched](imagenes/posado.png)

![crashed](imagenes/estrellado.png)

![to heaven](imagenes/alma.png)

![the lives](imagenes/vida.png)

*Perched, crashed, on the way to heaven and the one for the lives.*

## The eagles

![the eagles](imagenes/aguilas.png)

*Four directions and two positions. Down and right also come from flipping them.*

## The rest

![the plane](imagenes/avion.png)

![the roller](imagenes/rodillo.png)

![a firework](imagenes/fuego.gif)

![a person](imagenes/persona.gif)

*The plane that writes the destination, the roller that paints the capital, a firework and the people who wave.*

![the digits](imagenes/cifras.png)

## The four landscapes

![hills](imagenes/paisaje_montes.png)

*Hills. It is also the one for the first take-off and for the hits.*

![a harbour](imagenes/paisaje_puerto.png)

*A harbour: 22 prefectures.*

![a town](imagenes/paisaje_ciudad.png)

*A town: 9.*

![the big city](imagenes/paisaje_gran_ciudad.png)

*The big city: only Tokyo and Osaka.*

The sky changes with the level: blue, light red or black, as if at night. The landscape colours are stored without the background one, which is added when drawing (`color_comprimido`, 0x9004).
