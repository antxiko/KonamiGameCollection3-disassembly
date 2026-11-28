# Under the hood

## Rebuilding the disk

The disk image is not distributed. Put yours in `disk/vol3.dsk` (sha1 in `disk/SHA1SUMS`) and run:

    make nemesis      # joins banks 0-3 of the Nemesis disassembly (../NEMESIS_DISAM)
    make trace        # cuts each module from the disk and traces its flow
    make listado      # each module's listing, with its notes
    make verify       # reassembles the 26 modules and rebuilds the disk by sha1
    make test

Both Nemesis are compared with the series' Nemesis disassembly, which must sit next to this one (`../NEMESIS_DISAM`, with its `nemesis.rom`); the other games, with their cartridge ROMs (tools/colecciones.py says which).

## The 26 modules

| Module | Sectors | Runs at | What it is |
|---|---|---|---|
| arranque | 0x000 | 0xC000 | the boot sector |
| cargador | 0x001-0x008 | 0xC100 | the loader and the menu |
| graficos | 0x010-0x01F | 0xA000 | the title and the menu |
| gancho_j0, gancho_j1, gancho_j2 | 0x200-0x202 | 0xC800 | the hooks of TwinBee, Super Cobra and Sky Jaguar |
| scc_j0, scc_j1, scc_j2 | 0x060, 0x0B0, 0x120 | 0x4000 | their SCC images |
| juego_j0 to juego_j3 | 0x020, 0x0A0, 0x0F0, 0x150 | 0x4000 | TwinBee, Super Cobra, Sky Jaguar and Time Pilot |
| carga_nemesis | 0x204 | 0xD500 | the loader of the sound-cartridge Nemesis |
| scc_j4 | 0x250-0x28F | 0x4000 | its SCC driver and music, in RAM |
| juego_j5 | 0x210-0x24F | 0x4000 | the sound-cartridge Nemesis, banks 0-3 |
| juego_j4 | 0x300-0x32B | 0x4000 | the disk Nemesis |
| nem_int | 0x440 | 0xD300 | its interrupt and its BIOS |
| nem_sonido | 0x400-0x407 | 0xAC00 | its PSG sound driver |
| nem_390 to nem_3b0 | 0x390-0x3B7 | 0x9800 | its stage code |

What is not a module is data with its place in the Nemesis ROM (banks 6 and 7 and the stage banks of the cartridge Nemesis, the stage graphics, music and scripts of the disk one), measured with tools/nemesis_trozos.py, and the eight sectors at 0x118, read by nobody.

## How it was done

1. **The map** (tools/mapa.py): run the loader with each game, with and without the sound cartridge, and both Nemesis loading their stages. Every sector read has an owner.
2. **The coverage** (tools/cobertura.py): run the menu with keys and each SCC image with all its sounds, noting every instruction executed. It seeds the trace where static tracing does not reach.
3. **The trace** (tools/traza.py) and **the listing** (tools/mkasm.py), with each module's notes.
4. **Inheritance**: whatever equals something already commented is brought from there, instruction by instruction (tools/hereda_notas.py) and by data blocks (tools/hereda_datos.py, tools/hereda_tramos.py, tools/lleva_bloques.py, tools/trozo_de_rom.py): the loader of volumes 1 and 2, the SCC driver of their images, and each cartridge's disassembly.
5. **Each game against its cartridge** (tools/diferencias.py, clasifica_cambios.py and comenta_cambios.py): every byte not coming from the ROM carries its "DISCO:" note.
6. **By hand**: what is new, read and commented.

Two new checkers in this volume: tools/coteja_ordenes.py (the order labels of each SCC driver against its tables: inheritance by shape had them one handler off in two images) and tools/check_notas.py (that every note falls on an instruction).

## The figures

Every module of what is new on the disk has at least 40% of its instructions commented, with no weak routines and no unidentified data (tests/test_densidad.py). The games and the Nemesis code moved elsewhere, no less than their cartridge's listing in the series (tests/test_cambios.py and test_densidad.py).
