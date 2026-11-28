#!/usr/bin/env python3
"""La musica de una imagen del cartucho de sonido (SCC), ejecutando su propio motor
(tools/motor_musica.py, el de Nemesis 3 con el cartucho SCC+ con RAM).

La imagen (work/<disco>_<modulo>.bin) va en 0x4000-0xBFFF del cartucho de sonido. Su tabla de
entradas: 0x4000 arranca, 0x4003 pide el sonido A, 0x4006 un cuadro. El gancho de cada juego
llama a 0x4003 con el numero que pide el juego; con el bit 7 (y en j0 tambien el 0x2B) se pide
ademas la musica SCC numero A and 0x7F, que empieza en el cuadro siguiente. La RAM del motor:
0xD000-0xD2BF (8 canales de 0x40 bytes y el estado comun) y 0xE010-0xE02E (los efectos PSG).

Uso:  musica.py <disco> <modulo> [--pide=0x4009] registros 0x8A [cuadros] | mp3 0x8A f.mp3 | barrido 0x80 0xFF
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import motor_musica  # noqa: E402


def cfg(disco, modulo, piezas=()):
    return dict(rom="work/%s_%s.bin" % (disco, modulo), org=0x4000, mapper="scc_ram",
                init=[(0x4000, {})], frame=0x4006, pide=0x4003, ram=(0xD000, 0xE030),
                hz=60, psg0={7: 0xB8}, max_s=240, piezas=list(piezas), sp=0xF380,
                pon=PON.get((disco, modulo), {})) | OTRA.get((disco, modulo), {})


# lo que la imagen mira de la RAM del juego: la de TwinBee (Vol. 3) solo hace sonar casi nada si el bit 6 de
# 0xE002 (jugando) no esta puesto
PON = {("vol3", "scc_j0"): {0xE002: 0x40}}

# el motor SCC del Nemesis del cartucho del Vol. 3 (en la RAM) tiene otras entradas: sin arranque; cada cuadro,
# 0x4003 y luego 0x4000 (la salida al SCC: lo que hace la interrupcion de carga_nemesis, 0xD649); 0x4006 pide
OTRA = {("vol3", "scc_j4"): dict(init=[], frame=[(0x4003, {}), (0x4000, {})], pide=0x4006)}


if __name__ == "__main__":
    disco, modulo = sys.argv[1:3]
    c, resto = cfg(disco, modulo), sys.argv[3:]
    if resto and resto[0].startswith("--pide="):     # otra entrada de la imagen (0x4009)
        c["pide"] = int(resto.pop(0)[7:], 0)
    sys.exit(motor_musica.main(c, resto))
