# Secrets and bugs

## Unreadable on a European MSX

![the same line on two MSX](imagenes/letra_europea.png)

*Kyoto. Above, with the letters of a Japanese MSX: `きよみず でら`, the Kiyomizu-dera temple. Below, with those of a European one.*

The names of the prefectures are drawings in the cartridge, but what each one is famous for is written with the computer's letters. A European MSX has different ones at those numbers. The game works just the same; only that line is lost.

## Arriving and crashing at once

If an eagle touches Karamaru **in the same frame** in which it enters the prefecture, both things happen. The prefecture counts as visited, but the life is lost and the destination is repeated. On arriving again, **it counts once more**.

The program notes the visit in `que_hay_debajo` (0x8CD0) and then, in the same frame, looks at the hits (`golpes`, 0x8D31) without checking whether it had already arrived. With one too many in the count, the round is declared complete when there is still a prefecture left to visit.

Checked by placing an eagle on top in memory at the moment of arrival: a single prefecture, and the counter at 2. In a normal game it takes a lot of bad luck.

## The spins you only see when you die

On arriving at a prefecture, Karamaru should spin over it for a while. The routine is there (`golpe_vueltas`, 0x8994), but on arrival you do not see it.

The culprit is `deja_byte` (0x898A), which hands X and Y back to BASIC. It is used twice in a row, and at the end of each it moves on to the next step. That is two steps instead of one, and the skipped one is the spinning. It only appears when an eagle hits, which takes another path. That it was an oversight is a guess: the waiting time it leaves set, 48, is used afterwards.

## The voice that does not end

The tune for the 47 prefectures has three voices of 13, 11 and 9 commands. The first one has been given a length of **231** (0x978A). When it runs out of notes it goes on reading those of other tunes. If nothing stopped it, it would end up playing the records of the first prefectures.

You cannot hear it. The first thing it finds is three rests, and by then the game is already drawing the next map, which silences everything. Checked: it gets to command 16.

## A trackball in port 2

The game tells you to use the joystick or the cursor keys. But at start-up it checks whether there is a trackball in port 2 (`hay_bola`, 0x94AA). If there is, it stops looking at the keyboard and joystick 1, and only listens to that port. It is not mentioned anywhere.

Tried in our emulator with what the program expects from it: it detects it and moves the dot. It has not been tried with a real one.

## 128 beeps

At start-up it adds up the 16,384 bytes of the ROM (`c_prgtop`, 0x80B1). They have to come to 0, and that is why the last one is C3. If not, it gives 128 beeps and carries on. Checked by changing a byte.

## The hardest part is in the middle

There are eight levels and they change every four prefectures. After 32 they run out, and the game goes back to the first: slow eagles, no angry clouds and the name in plain sight.

## The clue that is not hidden

At the high levels the destination's name is covered by clouds, but the capital's is still there underneath. If you know that Matsue is in Shimane, that is enough.

## Round ten is round zero

The round number has a single digit: after 9 comes 0. It is not a limit, it just looks wrong.

## What was left inside

- **A date.** The BASIC program starts with `REM "20TH-APR-84"`, and ends with `REM "BOTTOM"`.
- **`1 PLAY ONLY`** (0x95CE). No instruction writes it. The title screen says `1 PLAYER ONLY`.
- **`OR CURSOL`**, for *cursor*. That one does show.
- **Six invisible people.** Sixteen people wave, but six have an address on the other screen (`t_gente`, 0x970C), where you cannot see them.
- **A garbage sprite.** It copies 32 bytes of Karamaru's drawings without decompressing them (0x82EE). That sprite is not used.
- **96 colours** that it decompresses and does not copy to the screen (0x82B6).
- **Eight more steps**, one point longer than the ones it uses (0x966A), and **a repeated chunk** of the tone table (0xBC31).
