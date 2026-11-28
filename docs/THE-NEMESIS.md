# The two Nemesis

Nemesis is a 128 KB MegaROM and an MSX1 with 64 KB of RAM cannot load it whole. The disk carries **two versions** and the loader picks one depending on whether there is an SCC sound cartridge with RAM (0xD514). Both have been compared with the series' Nemesis disassembly: its banks 0-3 (the code, 32 KB at 0x4000-0xBFFF) joined into a single listing (tools/nemesis_0_3.py) and the rest by blocks (tools/nemesis_trozos.py and tools/trozo_de_rom.py).

## With the sound cartridge: the whole of Nemesis in the cartridge's RAM

The loader reads sector **0x204** into 0xC800 and jumps there. That sector copies itself to 0xD500 and goes on there (module carga_nemesis):

1. It puts RAM in pages 1 and 2 and reads the **SCC driver with the music** (sectors 0x250-0x28F, 32 KB) into 0x4000-0xBFFF of the computer's RAM.
2. It puts the sound cartridge in pages 1 and 2 and writes the **game** into its RAM, bank by bank through the 0x8000 window: banks 0-3 from 0x210, 0x220, 0x230 and 0x240, bank 6 from 0x2D0 and bank 7 from 0x2E0.
3. It leaves banks 0-3 in view, as in a Konami cartridge, and jumps to 0x401A.

While playing, the game lives in the cartridge and the sound driver in RAM. The interrupt (0xD610) does the round trip every frame: RAM in pages 1 and 2, one frame of the driver (0x4003); the cartridge in page 2 and the SCC output (0x4000, the driver still in RAM); and the game's banks back in place. The game requests tunes with its own copy of the table and headers (0x5186), and calls the driver through CALSLT (0xD67D) for the rest.

**Banks 4 and 5** change with the stage: three routines in bank 0 (0x408A, 0x40A0 and 0x40C1) read them from the disk, from sectors 0x290-0x2FF. While the disk is being read (0xD702) the interrupt only calls the disk's H.TIMI.

This Nemesis is the cartridge one **reassembled**: 22,083 of its 32,768 bytes match banks 0-3 of the ROM, and 648 stretches are changes (11,653 bytes), each one explained in the listing (juego_j5). Besides the sound and the stage loads, bank 0 carries the request layer of the SCC sound, with its pause.

## Without the cartridge: Nemesis in 64 KB of RAM, stage by stage

The loader reads 22 KB (sectors 0x300-0x32B) into 0x4000-0x97FF and jumps to 0x4000. This Nemesis **removes the BIOS from page 0** and puts RAM there: it writes a `jp` at 0x0200 of page 0's RAM with WRSLT, jumps there through CALSLT and carries on without the BIOS. Its interrupt goes to 0x0038 = `jp 0xD300`.

As it has no BIOS, sector **0x440** (at 0xD300, module nem_int) brings hand-made versions of the routines it uses: the interrupt, WRTVDP, SETWRT, SETRD, LDIRVM, LDIRMV, FILVRM, WRTVRM, RDVRM, RDVDP, WRTPSG, RDPSG, SNSMAT and DCOMPR, through the VDP ports the loader left at 0xD1F6 (BIOS byte 6). Where the cartridge called the BIOS, the game calls these.

And as it does not fit, it **reads each stage's material from the disk** when the stage changes (the routines from 0x40A3 to 0x41EA; the stage at 0xC061):

| Sectors | Where to | What it is |
|---|---|---|
| 0x330-0x34A, 0x354-0x357, 0x358-0x368, 0x370-0x387 | 0x0200 | graphics and data from the ROM (banks 4, 9, 10 and 11) |
| 0x390, 0x394, 0x398, 0x39C, 0x3A4, 0x3AC, 0x3B0 | 0x9800 | **stage code**: ROM routines (banks 0-3) only needed in some stages (bosses, the intro) |
| 0x400-0x407 | 0xAC00 | the **PSG sound driver** from ROM bank 7 (module nem_sonido), which here writes to the PSG without the BIOS |
| 0x408-0x41D (two sectors each time) | 0xBC00 | each stage's music (bank 7 data): 0x408-0x419 through the table at 0x4188, and 0x41A and 0x41C from two other loads |
| 0x440 | 0xD300 | the interrupt and the BIOS routines |
| 0x448-0x450 (one per stage) | 0x3800 | each stage's scripts (bank 12) |

The stage code (sectors 0x394-0x3B0) is chosen by a table at 0x4152 (sector and count, for stages 3 to 8); the music, by another at 0x4188 (stages 1 to 9). The seven pieces of code at 0x9800 are disassembled separately (nem_390 to nem_3b0), with what the Nemesis disassembly says about each routine.

This Nemesis is reassembled too: 14,305 bytes match banks 0-3 of the ROM and 482 stretches are changes (8,801 bytes), explained in the listing (juego_j4). Many are BIOS calls replaced by the ones at 0xD300.

## The figures of each piece

What each piece read while playing has in common with the Nemesis ROM (tools/nemesis_trozos.py: the most common offset of its 16-byte chunks and the bytes equal with it):

| Nemesis | Sectors | Where to | Bytes | From the ROM |
|---|---|---|---|---|
| cartridge | 0x290-0x29F | bank 4 | 8,192 | 0x08000 (bank 4): 8,192 equal |
| cartridge | 0x2A0-0x2AF | bank 5 | 8,192 | 0x0A000 (bank 5): 4,997 equal |
| cartridge | 0x2B0-0x2BF | bank 4 | 8,192 | 0x12000 (bank 9): 8,192 equal |
| cartridge | 0x2C0-0x2CF | bank 5 | 8,192 | 0x1467D (bank 10): 1,848 equal |
| cartridge | 0x2F0-0x2FF | bank 5 | 8,192 | 0x140DB (bank 10): 2,322 equal |
| disk | 0x330-0x34A | 0x0200 | 13,824 | 0x08000 (bank 4): 9,310 equal |
| disk | 0x358-0x368 | 0x0200 | 8,704 | 0x12000 (bank 9): 7,238 equal |
| disk | 0x370-0x387 | 0x0200 | 12,288 | 0x16000 (bank 11): 10,423 equal |
| disk | 0x400-0x407 | 0xAC00 | 4,096 | 0x0F3F2 (bank 7): 1,506 equal |
| disk | 0x440 | 0xD300 | 512 | nothing: it is new |

ROM banks 6, 13, 14 and 15 (8 KB of 0xFF each, unused by the cartridge) are not on the disk.
