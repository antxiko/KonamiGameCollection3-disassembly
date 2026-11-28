#!/usr/bin/env python3
"""Para cada tramo "DATOS sin identificar" de la imagen de un juego cuyos bytes estan TAL CUAL en la ROM
del cartucho (todos seguidos, en un solo sitio): los bloques D del desensamblado del cartucho que caen
alli, llevados con ese desplazamiento (recortados al tramo). Lo que hereda_tramos.py no lleva porque
alrededor el disco no casa con el cartucho.

Uso: lleva_bloques.py <disco> <n>     (las lineas D por la salida)
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from colecciones import cartucho     # noqa: E402
import juegos                        # noqa: E402


def main():
    nombre, i = sys.argv[1], int(sys.argv[2])
    img = juegos.imagen(nombre, i)[0]
    rom = juegos.rom(nombre, i)
    cart = cartucho(nombre, i)
    bloques = []
    for ln in open(cart["notes"], encoding="utf-8"):
        m = re.match(r"^D (0x[0-9A-Fa-f]+) (0x[0-9A-Fa-f]+) (\S+)\s+(.*)$", ln.rstrip("\n"))
        if m:
            bloques.append((int(m.group(1), 16), int(m.group(2), 16), m.group(3), m.group(4)))
    asm = os.path.join(AQUI, "..", "src", "%s_juego_j%d.asm" % (nombre, i))
    for ln in open(asm, encoding="utf-8"):
        m = re.match(r"^; DATOS sin identificar  0x([0-9a-f]+)\.\.0x([0-9a-f]+)", ln)
        if not m:
            continue
        a, b = int(m.group(1), 16), int(m.group(2), 16)
        trozo = img[a - 0x4000:b - 0x4000]
        if len(set(trozo)) < 3 or rom.count(trozo) != 1:
            continue
        c = rom.find(trozo) + 0x4000
        d = c - a
        for x, y, nom, txt in bloques:
            x2, y2 = max(x, c), min(y, c + (b - a))
            if x2 < y2:
                parte = "" if (x2, y2) == (x, y) else " (de 0x%04X a 0x%04X del bloque del cartucho)" % (x2, y2)
                print("D 0x%04X 0x%04X %s  %s; en el cartucho, 0x%04X: los mismos bytes, %+d%s" % (
                    x2 - d, y2 - d, nom, txt, x2, -d, parte))


if __name__ == "__main__":
    main()
