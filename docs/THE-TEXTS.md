# The texts

There are three kinds of letters. The names and big signs are 16 × 16 drawings in the ROM itself. What is in English uses the MSX's letters. And what each prefecture is famous for does too, but the Japanese ones.

| Address | On screen | Reading | Meaning |
|---|---|---|---|
| 0x94EA | KARA丸 | Karamaru | Karamaru, the crow's name |
| 0x9517 | 珍道中 | chindōchū | a trip full of mishaps |
| 0x9532 | © HAL  1984 |  | © HAL 1984 |
| 0x953D | BY KATSUHIKO.K / NORICO.Y / ISAO.D |  | by Katsuhiko K., Norico Y. and Isao D. |
| 0x9559 | 1 PLAYER ONLY |  | one player only |
| 0x95C8 | TARGET |  | target |
| 0x95CE | 1 PLAY ONLY |  | never shown: no instruction writes it |
| 0x95D9 | START POINT / SELECT |  | choose where to start |
| 0x95EA | USE JOY STICK / OR CURSOL |  | with the joystick or the cursor keys (CURSOL, for CURSOR) |
| 0x95FF | GAME START / ATTACK OR SPACE |  | to start, the fire button or the space bar |
| 0x9618 | PLAYER READY |  | player, get ready |
| 0x9624 | GAME  OVER |  | game over |
| 0xAB6E | 次は | tsugi wa | next is... |
| 0x9D12 | ようこそ | yōkoso | welcome to... |
| 0xABAE | 祝 | shuku | congratulations |
| 0xAC0E | 日本一周 | nihon isshū | all the way around Japan |
| 0x9D15 | 市 都 道 府 県 | shi, to, dō, fu, ken | city, and the four kinds of prefecture |

The names of the 47 prefectures, their capitals and what they are famous for are in [THE PREFECTURES](THE-PREFECTURES.html), in Japanese and translated.

## The title

![the title screen](imagenes/titulo.png)

`KARA` is in Latin letters and `丸` is the kanji for *maru*. It is an ending for boys' names and ships. That *kara* comes from *karasu*, crow, is a guess: the cartridge does not explain it, but the hero is a crow.

*Chindōchū* is written `珍道中`: *odd* and *on the road*. It is a trip where everything happens. The first kanji is very stylised; we read it that way from the whole.

## Who made it

The title screen says `© HAL 1984` and `BY KATSUHIKO.K NORICO.Y ISAO.D`. Nothing else: neither the surnames nor what each one did.

## The big letters

![the letters](imagenes/letras.png)

*The 106 drawings, in order: the kanji of the names, a blank, two clouds and "welcome" in three pieces.*

They are compressed (`letras_grandes`, 0x9D15). Before every eight rows comes a control byte: a 1 brings a new row and a 0 repeats the last one. From 32 bytes they come down to about 26.
