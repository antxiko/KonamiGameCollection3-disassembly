# The disk

*Konami Game Collection Vol. 3* (Konami, 1989; RA008, "Shooting Series") is a 720 KB MSX disk with five Konami cartridges: TwinBee, Super Cobra, Sky Jaguar, Time Pilot and Nemesis. It has no MSX-DOS and no files: sector 0 starts Konami's own loader, which reads raw sectors through the Disk BASIC's BDOS.

## How it starts

The Disk BASIC reads sector 0 into 0xC000 and calls 0xC01E twice. The first time, with carry clear, the sector returns at once (`ret nc`), like MSX-DOS's. The second time it sets the stack at 0xD7F0, puts RAM in pages 1 and 2 (the RAMAD1 and RAMAD2 slots) and reads the **loader** (sectors 1-8, at 0xC100) and the **graphics module** (sectors 0x10-0x1F, at 0xA000). If the loader's first byte is 0xE5 (a freshly formatted disk) it stops there.

The start-up is not the one of volumes 1 and 2: those copied a `jp` into the H.STKE hook and started from there, and read the graphics from sector 0x20.

## The loader (0xC100)

It is the same loader as the other volumes, with its differences. It sets up RAM and the VDP, looks for an **SCC sound cartridge with RAM** in the four slots (it writes and reads back its eight banks) and leaves the menu running from the H.KEYI interrupt hook:

1. **The intro**: the "Game Collection" logo is uncovered line by line.
2. **The title**: ©KONAMI 1989, "Game Collection Vol.3" and a blinking **PUSH SPACE KEY** (32 frames on, 32 off).
3. **The menu**: the five games in katakana, with a three-sprite cursor. Space or fire plays sound 2, waits 64 frames, silences the sound and loads the game.

![The title](imagenes/vol3_titulo.png) ![The menu](imagenes/vol3_menu.png)

On an MSX2 the loader also clears bit 5 (TP) of VDP register 8, so colour 0 is transparent as on an MSX1.

### The protection that does not protect

The loader calls a protection routine twice: at start-up and when a game is chosen. It sets up the registers to read **sector 14** with PHYDIO (drive 0, one sector, 720 KB, to 0x8000), but a `jr` skips the place of the call and the routine always returns A = 4: "passed". On this disk sector 14 is **never read**. In Vol. 2 the same routine does read it and looks for the "HPR-0006" signature.

### How each game is loaded

| Game | Game image | Hook (0xC800) | SCC image |
|---|---|---|---|
| TwinBee | 0x020-0x05F, 32 KB at 0x4000-0xBFFF | 0x200 | 0x060-0x09F (32 KB) |
| Super Cobra | 0x0A0-0x0AF, 8 KB at 0x4000 | 0x201 | 0x0B0-0x0EF (32 KB) |
| Sky Jaguar | 0x0F0-0x117, 20 KB at 0x4000-0x8FFF | 0x202 | 0x120-0x13F (16 KB, banks 0 and 1) |
| Time Pilot | 0x150-0x16F, 16 KB at 0x4000 | none (sector 0x203 is unwritten) | none |
| Nemesis | see [The two Nemesis](THE-NEMESIS.html) | 0x204 (only with the sound cartridge) | 0x250-0x28F (in RAM) |

With the sound cartridge, the SCC image is copied to its RAM and left as a Konami cartridge with banks 0-3 at 0x5000, 0x7000, 0x9000 and 0xB000. Before jumping to the game, the loader calls the disk's H.TIMI **256 times** with interrupts disabled. It meant 0x200 (BC = 0x200), but the loop only checks C (`ld a,c / or c`) and exits as soon as C is back to zero.

**Time Pilot has no SCC music**: there is no image or hook for it, and the loader still reads sector 0x203, which is unwritten (0xE5).

## The sector map

Obtained by **running the disk** (tools/mapa.py): the loader with each game chosen, with and without the sound cartridge, and both Nemesis already running, loading their stages. No sector with data is left without an owner.

| Sectors | What it is |
|---|---|
| 0x000 | the boot sector |
| 0x001-0x008 | the loader (0xC100) |
| 0x010-0x01F | the title and menu graphics (0xA000) |
| 0x020-0x05F | TwinBee |
| 0x060-0x09F | TwinBee's SCC image |
| 0x0A0-0x0AF | Super Cobra |
| 0x0B0-0x0EF | Super Cobra's SCC image |
| 0x0F0-0x117 | Sky Jaguar |
| 0x118-0x11F | read by nothing: more Sky Jaguar bytes (205 of its 256 16-byte chunks are in the ROM) |
| 0x120-0x13F | Sky Jaguar's SCC image |
| 0x150-0x16F | Time Pilot |
| 0x200-0x202 | the hooks of TwinBee, Super Cobra and Sky Jaguar |
| 0x203 | Time Pilot's "hook": unwritten |
| 0x204 | the loader of the sound-cartridge Nemesis |
| 0x210-0x24F, 0x2D0-0x2EF | the sound-cartridge Nemesis: its banks 0-3, 6 and 7 |
| 0x250-0x28F | that Nemesis' SCC driver and music, in RAM |
| 0x290-0x2CF, 0x2F0-0x2FF | what that Nemesis reads while playing: its banks 4 and 5 for each stage |
| 0x300-0x32B | the disk Nemesis |
| 0x330-0x450 | what the disk Nemesis reads while playing, stage by stage |

Sectors 0x290-0x2FF were taken as "leftovers" in the first map: the sound-cartridge Nemesis reads them when the stage changes (its routines at 0x408A, 0x40A0 and 0x40C1).
