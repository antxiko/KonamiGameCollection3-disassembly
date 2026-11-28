# Konami Game Collection Vol. 3 - disassembly

*(También [en castellano](README.es.md).)*

The disassembly of **Konami Game Collection Vol. 3** (Konami, 1989; RA008, "Shooting Series") for the MSX: one
720 KB disk with Konami's own loader and no MSX-DOS, and five cartridges: TwinBee, Super Cobra, Sky Jaguar, Time
Pilot and Nemesis. Nemesis comes twice: whole in the SCC sound cartridge's RAM, or without the BIOS in 64 KB of RAM,
reading each stage from the disk.

- The **26 modules** reassemble byte for byte and rebuild **the whole disk** (`make verify`, sha1).
- **53,524 instructions**, 34.5% commented; what is new on the disk, 40% or more per module, with no weak routines
  and no unidentified data; the games and the Nemesis code moved elsewhere, no less than their cartridge's listing
  in the series.
- Every game compared with its cartridge: every byte that changes, explained.
- The title and the menu, drawn by running the disk itself and compared byte for byte with openMSX's video memory;
  the 35 SCC tunes, played by the disk's own driver.

## The pages

- [The disk](docs/THE-DISK.md) · [The games](docs/THE-GAMES.md) · [The two Nemesis](docs/THE-NEMESIS.md) ·
  [The music](docs/THE-MUSIC.md) · [The texts](docs/THE-TEXTS.md) · [The pictures](docs/THE-PICTURES.md)
- [Curiosities](docs/CURIOSITIES.md)
- [Under the hood](docs/UNDER-THE-HOOD.md)

## Reproducing it

The disk image is not distributed. Put yours in `disk/vol3.dsk` (sha1 in `disk/SHA1SUMS`), the series' Nemesis
disassembly next to this one (`../NEMESIS_DISAM`) and run `make trace listado verify`. The details, in
[Under the hood](docs/UNDER-THE-HOOD.md).

## Legal

The games belong to Konami and their rights holders. The licence in `LICENSE` covers only the tools, comments,
analysis and documentation here.
