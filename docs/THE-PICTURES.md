# The pictures

Everything shown here comes from **running the disk**: the loader runs on a Z80 written for this (tools/kgc_run.py), with its interrupt frame by frame, and the video memory is painted in SCREEN 2 with the MSX1 palette (tools/pantallas.py). The title and the menu have been compared with openMSX's video memory on a Philips NMS 8250: colours, patterns and name table are equal byte for byte; in the menu only the cursor's sprite attributes differ, as the interrupt uploads them to VRAM at another moment.

## The intro

The "Game Collection" logo is uncovered line by line, one every two frames: pinta_logotipo (0xC88B) uploads its patterns with zero colour and descubre_linea (0xC8B9) gives them colour, row by row, from the loader's compressed tables (0xC911 and 0xCAC8).

![The intro](imagenes/vol3_portada.gif)

## The title

pinta_titulo (0xA000, in the graphics module) sets the font, the patterns and colours of thirds 0 and 1 (compressed at 0xA33C, 0xA6CE, 0xA9A3 and 0xAE2B) and the name table (0xA03C, as it is). The loader writes and erases the PUSH SPACE KEY.

![The title](imagenes/vol3_titulo.png)

## The menu

pinta_menu (0xC6F5) sets the menu's patterns and colours in the three thirds (compressed at 0xB23B and 0xB5BB), the name table (0xB671) and the cursor: three 16x16 sprites (0xC748) with their attributes from 0xC73C. The interrupt uploads them to VRAM every frame starting from a different one (vuelca_sprites, 0xC845), so that those on the same line take turns instead of vanishing.

![The menu](imagenes/vol3_menu.png)

The cursor's three sprites, one by one and together:

![The cursor](imagenes/vol3_flecha.png)

## The font

43 characters (digits, ©, dash and letters), compressed in the loader (0xCE89). pinta_fuente (0xCE51) puts them from character 0x10 in the three thirds, in white. The PUSH SPACE KEY is written with them. Here, as they stay in third 2 (in the other two the title overwrites them):

![The font](imagenes/vol3_fuente.png)

## In the games

The games' graphics are those of their cartridges (see their disassemblies in the series), with three changes:

- **Sky Jaguar** carries the patterns of the sprites and of the two big enemies **uncompressed** (0x70ED, 0x83C2, 0x85AA, 0x8792 and 0x897A).
- **Super Cobra** brings **another Konami logo** (0x4CC7): 27 characters instead of 26.
- **Time Pilot** redraws the characters of the title sign. Both screens, cartridge and disk:

![Time Pilot, cartridge](imagenes/vol3_timepilot_cartucho.png) ![Time Pilot, disk](imagenes/vol3_timepilot_disco.png)
