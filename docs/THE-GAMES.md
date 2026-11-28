# The games

Each game on the disk has been compared with its cartridge ROM, the one already disassembled in the series. tools/diferencias.py looks for each stretch of the disk image anywhere in the ROM, so it also finds the code Konami moved around. What does not come from the ROM is a **change**, and each one carries a "DISCO:" note in the listing saying what the cartridge had there; a test checks that none is left unexplained (tests/test_cambios.py).

| Game | Cartridge | Changes | Bytes | Calls to the hook |
|---|---|---|---|---|
| TwinBee | RC-740 | 274 | 2,615 | 28 |
| Super Cobra | RC-705 | 137 | 1,311 | 12 |
| Sky Jaguar | RC-721 | 155 | 6,152 | 21 |
| Time Pilot | RC-703 | 230 | 3,386 | 0 |
| Nemesis, the disk one | RC-742 (banks 0-3) | 482 | 8,801 | - |
| Nemesis, the sound-cartridge one | RC-742 (banks 0-3) | 648 | 11,653 | - |

All five are **reassembled**: the code is the cartridge's, but in another order and with pieces added or removed, so almost every call, jump and pointer points somewhere else. Most changes are just that: the same instruction as in the ROM with its target relocated, checked instruction by instruction (tools/comenta_cambios.py). What the disk does differently in all of them: the cartridge's "AB" header is gone (the loader jumps to 0x4000) and the sound orders go to the hook at 0xC800, which passes them to the SCC image if the cartridge is there, or else to the ROM routine, still inside the game.

The two Nemesis have their own page: [The two Nemesis](THE-NEMESIS.html).

## TwinBee (sectors 0x020-0x05F)

32 KB at 0x4000-0xBFFF. The start-up puts its interrupt in H.KEYI (`jp 0xC800`) and calls the hook to start the SCC image (inicia_scc, from 0x470B). Its two sound doors, pide_un_sonido_si_se_juega and pide_un_sonido, go to the hook through 0xC82B and 0xC877. The pause key also notes the pause at 0xE05F, which the SCC image checks to silence and resume the music: here **all** of TwinBee's sound, music and effects, goes through the SCC driver, on its eight channels (three PSG and five SCC). The tables the inheritance did not match (the mirrored pattern pairs at 0x98DE, the colour ones at 0x9EF8, the map stretches at 0x6D7B) are the cartridge's with their pointers relocated. The end of the image has 68 bytes of the boss speeds and then zeros: the cartridge's Konami mark (0xBFF7) is not there.

## Super Cobra (sectors 0x0A0-0x0AF)

8 KB at 0x4000. A single sound door, SUENA_ESTO, goes to the hook through 0xC82C. The biggest change shows: the **Konami logo** of the intro (PINTA_LOGOTIPO, 0x4CC7) is **a different one**: decompressed it gives 27 characters (216 bytes) where the cartridge's gives 26 (208), and that is why it gets 0xD8 bytes of colour instead of 0xD0. The sound data at the end is moved 0x31 bytes, with its pointers relocated.

## Sky Jaguar (sectors 0x0F0-0x117)

16 KB of cartridge that take **20 KB** on the disk: the sprite patterns (1,536 bytes) and those of the two big enemies (488 bytes of patterns and 488 of colour each) are **already decompressed**. It has been checked by decompressing the cartridge's scripts here with its own format (DESC_VRAM): they come out byte for byte. CARGA_SPRITES and CARGA_GIGANTE copy them as they are to VRAM. The VRAM routines are the cartridge's plus two new ones (fill and copy), all without the BIOS: they write to the VDP ports. Its two sound orders go to the hook through 0xC82B and 0xC87F; the SCC image is never started (the game does not call its 0x4000), and the hook carries an unused start-up at 0xC8FA.

## Time Pilot (sectors 0x150-0x16F)

16 KB at 0x4000, **with no SCC sound and no hook**: it plays through the PSG as on the cartridge. What changes is the title screen: the TIME PILOT sign is **redrawn** and the menu goes from four options (one or two players, with joystick or keyboard) to two, with a hand as cursor (0x4A10). Both screens, from openMSX's video memory, the cartridge on the left and the disk on the right:

![Time Pilot, cartridge](imagenes/vol3_timepilot_cartucho.png) ![Time Pilot, disk](imagenes/vol3_timepilot_disco.png)

The graphics of the big enemies of eras 3 to 5 and the second half of era 5 are the cartridge's as they are, moved 0x13 bytes; the characters of the title text change in the middle (0x784C-0x7960).
