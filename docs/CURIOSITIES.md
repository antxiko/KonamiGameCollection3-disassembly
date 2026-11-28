# Curiosities

## Sky Jaguar takes more room on the disk than on its cartridge

The cartridge is 16 KB; on the disk, 20. The patterns of the sprites and of the two big enemies are **already decompressed**: 1,536 bytes of sprites and 4 x 488 of the enemies, where the cartridge carried their compressed scripts (1,049 bytes for the sprites). Decompressed here with the cartridge's own format they come out byte for byte. The disk uploads them to VRAM with a plain copy that was not on the cartridge.

## The protection that always passes

The loader sets up the read of sector 14 for PHYDIO, the disk BIOS's, but a `jr` skips the call and the routine returns A = 4, "passed". In Vol. 2 the same routine reads the sector and looks for the "HPR-0006" signature. On this disk it is never read.

## A loop that stops halfway

Before jumping to each game, the loader calls the disk's H.TIMI with BC = 0x200: 512 times. But the end of the loop only looks at C (`ld a,c / or c`, where `or b` should be) and exits as soon as C is back to zero: after **256**.

## Time Pilot loses two options

The cartridge's menu lets you choose one or two players with joystick or keyboard: four lines. The disk's only asks for one or two players, with a hand as cursor, and redraws the TIME PILOT sign. It is the only game on the disk without SCC sound: the loader still reads its "hook", sector 0x203, which is unwritten.

## Super Cobra changes its logo

The Konami logo of its intro is not the cartridge's: it has 27 characters instead of 26 and different drawings.

## Nemesis without the BIOS

The disk Nemesis removes the BIOS from page 0 to have 64 KB of RAM, and carries in one sector (0x440, at 0xD300) the fourteen BIOS routines it uses, written again against the VDP, PSG and PPI ports. Even RDVRM and its CALSLT, which nobody calls.

## Leftovers

- In the loader, a second "PUSH SPACE KEY" (0xC87A) nobody uses, as in Vol. 1, and the VRAM and pattern-mirroring routines nobody calls either.
- Menu step 3 (0xC801) is Vol. 1's wait for disk B: with space, `jp 0x0000`. Here nothing takes the menu to that step.
- Sky Jaguar's hook carries a start-up for the SCC image (0xC8FA) the game does not call: Sky Jaguar's SCC image is never started.
- Both Nemesis keep, like the cartridge, twelve bytes of dead code between two keyword routines (trozo_muerto).
- Sectors 0x118-0x11F are read by nobody: they are more Sky Jaguar bytes.

## What is still not known

- Piece 0x98 of Nemesis' SCC driver does not loop within four minutes and has not been identified.
- Who requests each of TwinBee's background tunes: the game passes the number in a register, not with an `ld a,N` before the hook.
- Sky Jaguar's SCC driver could not be compared with openMSX: no SCC tune plays in the demo's 25 seconds.
