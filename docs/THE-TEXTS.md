# The texts

Almost none of the disk's text is in ASCII. The loader's store each letter as its ASCII minus 0x20, in text scripts with the screen address in front; the title and menu ones are drawings in the name table. This table lists the texts the disk puts on screen or keeps, apart from those the games already had on their cartridges, plus the ones that change in Time Pilot.

## The loader and the menu

| Text | Translation | Where | Who writes it |
|---|---|---|---|
| ©KONAMI 1989 | | title graphics (0xA03C, name table) | pinta_titulo (0xA000) |
| Game Collection Vol.3 | | title graphics | pinta_titulo (0xA000) |
| PUSH SPACE KEY | | loader 0xC249 | parpadea_pulsa (0xC23B), at 0x3A48: 32 frames on and 32 off |
| PUSH SPACE KEY | | loader 0xC87A, for 0x3A29 | nobody: no instruction names it |
| -MENU- | | menu graphics (0xB671) | pinta_menu (0xC6F5) |
| ツインビー | TwinBee | menu graphics | pinta_menu |
| スーパーコブラ | Super Cobra | menu graphics | pinta_menu |
| スカイジャガー | Sky Jaguar | menu graphics | pinta_menu |
| タイム・パイロット | Time Pilot | menu graphics | pinta_menu |
| ネメシス | Nemesis | menu graphics | pinta_menu |

## Time Pilot

The disk's title changes its texts (see [The games](THE-GAMES.html)). The letters are read through those of the cartridge's PLAYER sign (0xDE-0xE3).

| Text | Translation | Where | Who writes it |
|---|---|---|---|
| TIME PILOT | | redrawn title characters (0x777F) | PINTA_LA_PANTALLA_FIJA (0x4A8C) |
| ©KONAMI 1983 | | pantalla_fija (0x4EE7) | PINTA_LA_PANTALLA_FIJA |
| PLAY SELECT | | pantalla_fija, up to 0x4F2B | PINTA_LA_PANTALLA_FIJA |
| 1 PLAYER / 2 PLAYERS | | 0x4F2B and 0x4F37 | 0x435E, by the number of players |
| SOFTWARE | | 0x4F8B, under a line | ESCRIBE_ROTULO from 0x42F6 |

In that place the cartridge wrote "1-key 1PLAYER with JOYSTICK", "2-key 2PLAYERS with JOYSTICK", "3-key 1PLAYER with KEYBOARD" and "4-key 2PLAYERS with KEYBOARD".
