# Karamaru Chindou-chuu - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Karamaru Chindou-chuu** (`KARA丸 珍道中`, HAL Laboratory, 1984) for the MSX, a 16 KB cartridge: a crow goes all the way around Japan, prefecture by prefecture.

- **100 %** of the binary explained: 5,564 bytes of code and 10,820 of named data; not one byte unassigned.
- **53.7 %** of the instructions commented (in Spanish), 336 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The 47 prefectures, with their screens and their texts translated: [THE PREFECTURES](docs/THE-PREFECTURES.md). The BASIC program that draws the map, line by line: [THE PROGRAM](docs/THE-PROGRAM.md).
- The visit that counts twice, the voice that does not end and other finds are in [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on a Z80 written in Python.

The site: <https://antxiko.github.io/KaramaruChindouchuu-disassembly/>
(in Spanish: <https://antxiko.github.io/KaramaruChindouchuu-disassembly/es/>).

## Rebuilding it

The ROM image is not distributed. Put yours in the root as `karamaru.rom` (sha1 `223337db...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to HAL Laboratory and its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
