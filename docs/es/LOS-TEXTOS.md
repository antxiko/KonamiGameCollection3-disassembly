# Los textos

Casi ningún texto del disco va en ASCII. Los del cargador guardan cada letra como su ASCII menos 0x20, en guiones de texto con la dirección de la pantalla delante; los del título y el menú son dibujos de la tabla de nombres. Esta tabla recoge los textos que el disco pone en pantalla o guarda, fuera de los que los juegos ya traían en su cartucho, más los que cambian en Time Pilot.

## El cargador y el menú

| Texto | Traducción | Dónde está | Quién lo escribe |
|---|---|---|---|
| ©KONAMI 1989 | | gráficos del título (0xA03C, tabla de nombres) | pinta_titulo (0xA000) |
| Game Collection Vol.3 | | gráficos del título | pinta_titulo (0xA000) |
| PUSH SPACE KEY | PULSA LA BARRA ESPACIADORA | cargador 0xC249 | parpadea_pulsa (0xC23B), en 0x3A48: 32 cuadros sí y 32 no |
| PUSH SPACE KEY | PULSA LA BARRA ESPACIADORA | cargador 0xC87A, para 0x3A29 | nadie: ninguna instrucción lo nombra |
| -MENU- | -MENÚ- | gráficos del menú (0xB671) | pinta_menu (0xC6F5) |
| ツインビー | TwinBee | gráficos del menú | pinta_menu |
| スーパーコブラ | Super Cobra | gráficos del menú | pinta_menu |
| スカイジャガー | Sky Jaguar | gráficos del menú | pinta_menu |
| タイム・パイロット | Time Pilot | gráficos del menú | pinta_menu |
| ネメシス | Nemesis | gráficos del menú | pinta_menu |

## Time Pilot

El título del disco cambia sus textos (ver [Los juegos](LOS-JUEGOS.html)). Las letras se leen por las del rótulo PLAYER del cartucho (0xDE-0xE3).

| Texto | Traducción | Dónde está | Quién lo escribe |
|---|---|---|---|
| TIME PILOT | | caracteres del título redibujados (0x777F) | PINTA_LA_PANTALLA_FIJA (0x4A8C) |
| ©KONAMI 1983 | | pantalla_fija (0x4EE7) | PINTA_LA_PANTALLA_FIJA |
| PLAY SELECT | ELIGE LA PARTIDA | pantalla_fija, hasta 0x4F2B | PINTA_LA_PANTALLA_FIJA |
| 1 PLAYER / 2 PLAYERS | 1 JUGADOR / 2 JUGADORES | 0x4F2B y 0x4F37 | 0x435E, según los jugadores |
| SOFTWARE | | 0x4F8B, bajo una raya | ESCRIBE_ROTULO desde 0x42F6 |

El cartucho, en ese sitio, escribía "1-key 1PLAYER with JOYSTICK", "2-key 2PLAYERS with JOYSTICK", "3-key 1PLAYER with KEYBOARD" y "4-key 2PLAYERS with KEYBOARD".
