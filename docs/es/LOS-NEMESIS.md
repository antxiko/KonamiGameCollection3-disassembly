# Los dos Nemesis

Nemesis es un MegaROM de 128 KB y un MSX1 con 64 KB de RAM no lo puede cargar entero. El disco trae **dos versiones** y el cargador elige una según haya o no cartucho de sonido SCC con RAM (0xD514). Las dos se han comparado con el desensamblado de Nemesis de la serie: sus bancos 0-3 (el código, 32 KB en 0x4000-0xBFFF) juntos en un solo listado (tools/nemesis_0_3.py) y el resto por bloques (tools/nemesis_trozos.py y tools/trozo_de_rom.py).

## Con el cartucho de sonido: Nemesis entero en la RAM del cartucho

El cargador lee el sector **0x204** en 0xC800 y salta a él. Ese sector se copia a 0xD500 y sigue allí (módulo carga_nemesis):

1. Pone la RAM en las páginas 1 y 2 y lee el **motor SCC con las músicas** (sectores 0x250-0x28F, 32 KB) en 0x4000-0xBFFF de la RAM del ordenador.
2. Pone el cartucho de sonido en las páginas 1 y 2 y escribe en su RAM, banco a banco y por la ventana de 0x8000, el **juego**: los bancos 0-3 desde 0x210, 0x220, 0x230 y 0x240, el 6 desde 0x2D0 y el 7 desde 0x2E0.
3. Deja los bancos 0-3 a la vista, como en un cartucho de Konami, y salta a 0x401A.

Ya jugando, el juego vive en el cartucho y el motor de sonido en la RAM. La interrupción (0xD610) hace la ida y vuelta en cada cuadro: la RAM en las páginas 1 y 2, un cuadro del motor (0x4003); el cartucho en la página 2 y la salida al SCC (0x4000, el motor aún en la RAM); y los bancos que tenía el juego otra vez en su sitio. El juego pide las músicas con su propia copia de la tabla y de las cabeceras (0x5186), y llama al motor por CALSLT (0xD67D) para lo demás.

Los **bancos 4 y 5** cambian con la fase: tres rutinas del banco 0 (0x408A, 0x40A0 y 0x40C1) los leen del disco, de los sectores 0x290-0x2FF. Mientras se lee el disco (0xD702) la interrupción solo llama al H.TIMI del disco.

Este Nemesis es el del cartucho **vuelto a ensamblar**: 22.083 de sus 32.768 bytes casan con los bancos 0-3 de la ROM, y 648 tramos son cambios (11.653 bytes), cada uno explicado en el listado (juego_j5). Además del sonido y de las cargas de fase, el banco 0 lleva la capa de peticiones del sonido SCC, con su pausa.

## Sin cartucho: Nemesis en 64 KB de RAM, fase a fase

El cargador lee 22 KB (sectores 0x300-0x32B) en 0x4000-0x97FF y salta a 0x4000. Este Nemesis **quita la BIOS de la página 0** y pone allí RAM: escribe un `jp` en 0x0200 de la RAM de la página 0 con WRSLT, salta allí por CALSLT y sigue ya sin la BIOS. Su interrupción va a 0x0038 = `jp 0xD300`.

Como no tiene la BIOS, el sector **0x440** (en 0xD300, módulo nem_int) trae hechas a mano las rutinas que usa: la interrupción, WRTVDP, SETWRT, SETRD, LDIRVM, LDIRMV, FILVRM, WRTVRM, RDVRM, RDVDP, WRTPSG, RDPSG, SNSMAT y DCOMPR, por los puertos del VDP que el cargador le dejó en 0xD1F6 (el byte 6 de la BIOS). El juego, donde el cartucho llamaba a la BIOS, llama a estas.

Y como no cabe, **lee del disco lo de cada fase** al cambiar de fase (las rutinas de 0x40A3 a 0x41EA; la fase en 0xC061):

| Sectores | A dónde | Qué es |
|---|---|---|
| 0x330-0x34A, 0x354-0x357, 0x358-0x368, 0x370-0x387 | 0x0200 | gráficos y datos de la ROM (bancos 4, 9, 10 y 11) |
| 0x390, 0x394, 0x398, 0x39C, 0x3A4, 0x3AC, 0x3B0 | 0x9800 | **código de fase**: rutinas de la ROM (bancos 0-3) que solo hacen falta en unas fases (jefes, la presentación) |
| 0x400-0x407 | 0xAC00 | el **motor de sonido por el PSG** del banco 7 de la ROM (módulo nem_sonido), que aquí escribe en el PSG sin la BIOS |
| 0x408-0x41D (dos sectores cada vez) | 0xBC00 | la música de cada fase (datos del banco 7): 0x408-0x419 por la tabla de 0x4188, y 0x41A y 0x41C desde otras dos cargas |
| 0x440 | 0xD300 | la interrupción y las rutinas de la BIOS |
| 0x448-0x450 (uno por fase) | 0x3800 | los guiones de cada fase (banco 12) |

El código de cada fase (sectores 0x394-0x3B0) lo elige una tabla de 0x4152 (sector y cuántos, para las fases 3 a 8); la música, otra de 0x4188 (fases 1 a 9). Los siete trozos de código de 0x9800 están desensamblados aparte (nem_390 a nem_3b0), con lo que dice el desensamblado de Nemesis de cada rutina.

Este Nemesis también está vuelto a ensamblar: 14.305 bytes casan con los bancos 0-3 de la ROM y 482 tramos son cambios (8.801 bytes), explicados en el listado (juego_j4). Muchos son las llamadas a la BIOS cambiadas por las de 0xD300.

## Las cifras de cada trozo

Lo que cada trozo leído ya jugando tiene en común con la ROM de Nemesis (tools/nemesis_trozos.py: el desplazamiento más común de sus trozos de 16 bytes y los bytes iguales con él):

| Nemesis | Sectores | A dónde | Bytes | Sale de la ROM |
|---|---|---|---|---|
| cartucho | 0x290-0x29F | banco 4 | 8.192 | 0x08000 (banco 4): 8.192 iguales |
| cartucho | 0x2A0-0x2AF | banco 5 | 8.192 | 0x0A000 (banco 5): 4.997 iguales |
| cartucho | 0x2B0-0x2BF | banco 4 | 8.192 | 0x12000 (banco 9): 8.192 iguales |
| cartucho | 0x2C0-0x2CF | banco 5 | 8.192 | 0x1467D (banco 10): 1.848 iguales |
| cartucho | 0x2F0-0x2FF | banco 5 | 8.192 | 0x140DB (banco 10): 2.322 iguales |
| disco | 0x330-0x34A | 0x0200 | 13.824 | 0x08000 (banco 4): 9.310 iguales |
| disco | 0x358-0x368 | 0x0200 | 8.704 | 0x12000 (banco 9): 7.238 iguales |
| disco | 0x370-0x387 | 0x0200 | 12.288 | 0x16000 (banco 11): 10.423 iguales |
| disco | 0x400-0x407 | 0xAC00 | 4.096 | 0x0F3F2 (banco 7): 1.506 iguales |
| disco | 0x440 | 0xD300 | 512 | nada: es nuevo |

Los bancos 6, 13, 14 y 15 de la ROM (8 KB de 0xFF cada uno, que el cartucho no usa) no están en el disco.
